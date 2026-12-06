import Foundation
import Metal
import MetalKit

/// Metal renderer: one instanced draw of all dots into an HDR target, a bloom chain, a tone-mapped composite.
/// Three dot methods (paper evaluation 2, `Knobs.method`): stateless (the vertex shader derives every dot from its
/// entity record), cpu (a classic particle system integrated on the CPU and uploaded per frame) and compute (the same
/// per-dot state in a private GPU buffer, integrated by a kernel). The fragment, bloom and composite are shared.
final class Renderer {
    let device: MTLDevice
    let queue: MTLCommandQueue
    let colorFormat: MTLPixelFormat = .bgra8Unorm_srgb
    private let dotPipeline: MTLRenderPipelineState
    private let dotStatePipeline: MTLRenderPipelineState
    private let integratePipeline: MTLComputePipelineState
    private let downPipeline: MTLRenderPipelineState
    private let blurPipeline: MTLRenderPipelineState
    private let compositePipeline: MTLRenderPipelineState
    private let primBuffer: MTLBuffer
    private let shapeBuffer: MTLBuffer
    private let vertexBuffer: MTLBuffer
    private let entityBuffers: [MTLBuffer]
    private let primsPtr: UnsafePointer<PPPrimitive>
    private let shapesPtr: UnsafePointer<PPShapeDesc>
    private let vertsPtr: UnsafePointer<PPVertex>
    // stateful baselines
    private let pool = DotPool(capacity: 16384)
    private var poolOwner: ObjectIdentifier? = nil
    private var poolGeneration = -1
    private var poolMethod = -1
    private var lastRenderTime: Float? = nil
    private let rangeBuffers: [MTLBuffer]            // one PPDotRange per entity, triple-buffered
    private var cpuStateBuffers: [MTLBuffer] = []    // method cpu: 3 shared buffers, the CPU reads frame N-1's and writes frame N's
    private var cpuCursor = 0
    private var cpuCapacity = 0
    private var gpuStateBuffer: MTLBuffer? = nil     // method compute: one private buffer, integrated in place
    private var gpuCapacity = 0
    private let inflight = DispatchSemaphore(value: 3)
    private var frameIndex = 0
    private var hdr: MTLTexture?
    private var half: MTLTexture?
    private var quarterA: MTLTexture?
    private var quarterB: MTLTexture?
    private var targetW = 0, targetH = 0
    static let maxEntities = 1024

    struct FrameInfo { var entities = 0; var dots = 0; var maxDots = 0; var cpuMs = 0.0; var method = 0; var stateSlots = 0; var threads = 0 }
    private(set) var lastInfo = FrameInfo()
    private(set) var lastGpuMs: Double = 0

    init?(device: MTLDevice) {
        self.device = device
        guard let q = device.makeCommandQueue(), let lib = device.makeDefaultLibrary() else { return nil }
        queue = q
        func pipeline(_ v: String, _ f: String, format: MTLPixelFormat, additive: Bool) throws -> MTLRenderPipelineState {
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = lib.makeFunction(name: v)
            d.fragmentFunction = lib.makeFunction(name: f)
            d.colorAttachments[0].pixelFormat = format
            if additive {
                let a = d.colorAttachments[0]!
                a.isBlendingEnabled = true
                a.rgbBlendOperation = .add; a.alphaBlendOperation = .add
                a.sourceRGBBlendFactor = .one; a.destinationRGBBlendFactor = .one
                a.sourceAlphaBlendFactor = .one; a.destinationAlphaBlendFactor = .one
            }
            return try device.makeRenderPipelineState(descriptor: d)
        }
        do {
            dotPipeline = try pipeline("dotVertex", "dotFragment", format: .rgba16Float, additive: true)
            downPipeline = try pipeline("postVertex", "downsampleFragment", format: .rgba16Float, additive: false)
            blurPipeline = try pipeline("postVertex", "blurFragment", format: .rgba16Float, additive: false)
            compositePipeline = try pipeline("postVertex", "compositeFragment", format: colorFormat, additive: false)
            dotStatePipeline = try pipeline("dotVertexState", "dotFragment", format: .rgba16Float, additive: true)
            guard let kf = lib.makeFunction(name: "dotIntegrate") else { print("no dotIntegrate kernel"); return nil }
            integratePipeline = try device.makeComputePipelineState(function: kf)
        } catch {
            print("pipeline error: \(error)"); return nil
        }
        var nPrim: UInt32 = 0, nShape: UInt32 = 0, nVert: UInt32 = 0
        let prims = pp_shape_primitives(&nPrim)!
        let shapes = pp_shape_descs(&nShape)!
        let verts = pp_shape_vertices(&nVert)!
        vertexBuffer = device.makeBuffer(bytes: verts, length: Int(nVert) * MemoryLayout<PPVertex>.stride, options: .storageModeShared)!
        primBuffer = device.makeBuffer(bytes: prims, length: Int(nPrim) * MemoryLayout<PPPrimitive>.stride, options: .storageModeShared)!
        shapeBuffer = device.makeBuffer(bytes: shapes, length: Int(nShape) * MemoryLayout<PPShapeDesc>.stride, options: .storageModeShared)!
        entityBuffers = (0..<3).map { _ in device.makeBuffer(length: Renderer.maxEntities * MemoryLayout<PPEntity>.stride, options: .storageModeShared)! }
        rangeBuffers = (0..<3).map { _ in device.makeBuffer(length: Renderer.maxEntities * MemoryLayout<PPDotRange>.stride, options: .storageModeShared)! }
        primsPtr = prims; shapesPtr = shapes; vertsPtr = verts
    }

    // MARK: stateful baselines

    /// Grows the state buffers of `method` to the pool's capacity, keeping the live state (CPU: copy; GPU: blit in `cb`).
    private func ensureStateCapacity(method: Int, cb: MTLCommandBuffer) {
        let slots = pool.capacity, bytes = slots * MemoryLayout<PPDotState>.stride
        if method == Int(PP_METHOD_CPU.rawValue) {
            if cpuCapacity >= slots { return }
            let fresh = (0..<3).map { _ -> MTLBuffer in
                let b = device.makeBuffer(length: bytes, options: .storageModeShared)!
                memset(b.contents(), 0, bytes)
                return b
            }
            if cpuCapacity > 0 { memcpy(fresh[cpuCursor].contents(), cpuStateBuffers[cpuCursor].contents(), cpuCapacity * MemoryLayout<PPDotState>.stride) }
            cpuStateBuffers = fresh; cpuCapacity = slots
        } else {
            if gpuCapacity >= slots { return }
            let fresh = device.makeBuffer(length: bytes, options: .storageModePrivate)!
            fresh.label = "dot states"
            if let blit = cb.makeBlitCommandEncoder() {
                blit.fill(buffer: fresh, range: 0..<bytes, value: 0)
                if let old = gpuStateBuffer, gpuCapacity > 0 { blit.copy(from: old, sourceOffset: 0, to: fresh, destinationOffset: 0, size: gpuCapacity * MemoryLayout<PPDotState>.stride) }
                blit.endEncoding()
            }
            gpuStateBuffer = fresh; gpuCapacity = slots
        }
    }

    /// Method cpu: integrates every dot on the CPU (pp_dots_cpu_step), from `prev` into `next`. `threads` 0 = all cores.
    /// The entity list is cut into chunks of about equal dot counts, four per worker, taken in turn.
    private func integrateOnCPU(entities: UnsafePointer<PPEntity>, count: Int, ranges: UnsafePointer<PPDotRange>,
                                prev: MTLBuffer, next: MTLBuffer, params: UnsafePointer<PPFrameParams>, threads: Int) -> Int {
        let prevP = prev.contents().assumingMemoryBound(to: PPDotState.self)
        let nextP = next.contents().assumingMemoryBound(to: PPDotState.self)
        let workers = threads > 0 ? threads : ProcessInfo.processInfo.activeProcessorCount
        if workers <= 1 || count < 2 {
            pp_dots_cpu_step(entities, ranges, 0, UInt32(count), prevP, nextP, params, primsPtr, shapesPtr, vertsPtr)
            return 1
        }
        var total = 0
        for i in 0..<count { total += Int(ranges[i].count) }
        let chunkDots = max(total / (workers * 4), 1)
        var bounds = [0]
        var acc = 0
        for i in 0..<count { acc += Int(ranges[i].count); if acc >= chunkDots { bounds.append(i + 1); acc = 0 } }
        if bounds[bounds.count - 1] != count { bounds.append(count) }
        let nChunks = bounds.count - 1
        DispatchQueue.concurrentPerform(iterations: workers) { w in
            var c = w
            while c < nChunks {
                pp_dots_cpu_step(entities, ranges, UInt32(bounds[c]), UInt32(bounds[c + 1]), prevP, nextP, params, primsPtr, shapesPtr, vertsPtr)
                c += workers
            }
        }
        return workers
    }

    private func makeTargets(w: Int, h: Int) {
        if w == targetW && h == targetH && hdr != nil { return }
        targetW = w; targetH = h
        func tex(_ w: Int, _ h: Int) -> MTLTexture {
            let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: max(w, 1), height: max(h, 1), mipmapped: false)
            d.usage = [.renderTarget, .shaderRead]; d.storageMode = .private
            return device.makeTexture(descriptor: d)!
        }
        hdr = tex(w, h); half = tex(w / 2, h / 2); quarterA = tex(w / 4, h / 4); quarterB = tex(w / 4, h / 4)
    }

    /// Encodes a whole frame into `cb`, ending in `output` (the drawable's texture or an offscreen one).
    func encode(cb: MTLCommandBuffer, game: Game, knobs: Knobs, output: MTLTexture, outputW: Int, outputH: Int) {
        let scale = max(0.25, min(knobs.resolutionScale, 2.0))
        let w = max(Int(Float(outputW) * scale), 16), h = max(Int(Float(outputH) * scale), 16)
        makeTargets(w: w, h: h)
        guard let hdr = hdr, let half = half, let qa = quarterA, let qb = quarterB else { return }

        let slot = frameIndex % 3
        let ebuf = entityBuffers[slot]
        frameIndex += 1
        let ptr = ebuf.contents().bindMemory(to: PPEntity.self, capacity: Renderer.maxEntities)
        let (count, dots) = game.fill(ptr, cap: Renderer.maxEntities, dotScale: knobs.dotScale, dotOverride: knobs.dotOverride)
        var maxDots: UInt32 = 1
        for i in 0..<count { maxDots = max(maxDots, ptr[i].dotCount) }
        let method = max(0, min(knobs.method, 2))
        lastInfo.entities = count; lastInfo.dots = dots; lastInfo.maxDots = Int(maxDots)
        lastInfo.method = method; lastInfo.stateSlots = 0; lastInfo.threads = 0

        let ppu = min(Float(w) / game.arenaW, Float(h) / game.arenaH)
        var params = knobs.frameParams(time: game.renderTime, viewW: Float(w), viewH: Float(h), ppu: ppu,
                                       maxDots: maxDots, entityCount: UInt32(count), deathDuration: game.config.deathDuration)

        // 0. stateful baselines: map entities to dot slots, then integrate (CPU now, or a compute pass in this command buffer)
        var stateBuffer: MTLBuffer? = nil
        let rbuf = rangeBuffers[slot]
        if method != Int(PP_METHOD_STATELESS.rawValue) {
            let owner = ObjectIdentifier(game)
            if poolOwner != owner || poolGeneration != game.generation || poolMethod != method {
                pool.reset(); poolOwner = owner; poolGeneration = game.generation; poolMethod = method; lastRenderTime = nil
            }
            let dt = lastRenderTime.map { max(0, min(game.renderTime - $0, 0.1)) } ?? Float(game.dt)
            lastRenderTime = game.renderTime
            params.dt = dt
            let rptr = rbuf.contents().bindMemory(to: PPDotRange.self, capacity: Renderer.maxEntities)
            lastInfo.stateSlots = pool.update(entities: ptr, count: count, ranges: rptr)
            ensureStateCapacity(method: method, cb: cb)
            if method == Int(PP_METHOD_CPU.rawValue) {
                let prev = cpuStateBuffers[cpuCursor], next = cpuStateBuffers[(cpuCursor + 1) % 3]
                cpuCursor = (cpuCursor + 1) % 3
                lastInfo.threads = integrateOnCPU(entities: ptr, count: count, ranges: rptr, prev: prev, next: next, params: &params, threads: knobs.cpuThreads)
                stateBuffer = next
            } else if let states = gpuStateBuffer, count > 0, let enc = cb.makeComputeCommandEncoder() {
                enc.label = "integrate"
                enc.setComputePipelineState(integratePipeline)
                enc.setBuffer(ebuf, offset: 0, index: 0)
                enc.setBuffer(primBuffer, offset: 0, index: 1)
                enc.setBuffer(shapeBuffer, offset: 0, index: 2)
                enc.setBytes(&params, length: MemoryLayout<PPFrameParams>.stride, index: 3)
                enc.setBuffer(vertexBuffer, offset: 0, index: 4)
                enc.setBuffer(states, offset: 0, index: 5)
                enc.setBuffer(rbuf, offset: 0, index: 6)
                let n = count * Int(maxDots)
                let tg = min(integratePipeline.maxTotalThreadsPerThreadgroup, 256)
                enc.dispatchThreads(MTLSize(width: n, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: tg, height: 1, depth: 1))
                enc.endEncoding()
                stateBuffer = states
            }
        }

        // 1. dots -> HDR
        let rp = MTLRenderPassDescriptor()
        rp.colorAttachments[0].texture = hdr
        rp.colorAttachments[0].loadAction = .clear; rp.colorAttachments[0].storeAction = .store
        rp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        if let enc = cb.makeRenderCommandEncoder(descriptor: rp) {
            enc.label = "dots"
            if let states = stateBuffer {
                enc.setRenderPipelineState(dotStatePipeline)
                enc.setVertexBuffer(ebuf, offset: 0, index: 0)
                enc.setVertexBytes(&params, length: MemoryLayout<PPFrameParams>.stride, index: 3)
                enc.setVertexBuffer(states, offset: 0, index: 5)
                enc.setVertexBuffer(rbuf, offset: 0, index: 6)
            } else {
                enc.setRenderPipelineState(dotPipeline)
                enc.setVertexBuffer(ebuf, offset: 0, index: 0)
                enc.setVertexBuffer(primBuffer, offset: 0, index: 1)
                enc.setVertexBuffer(shapeBuffer, offset: 0, index: 2)
                enc.setVertexBytes(&params, length: MemoryLayout<PPFrameParams>.stride, index: 3)
                enc.setVertexBuffer(vertexBuffer, offset: 0, index: 4)
            }
            if count > 0 { enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4, instanceCount: count * Int(maxDots)) }
            enc.endEncoding()
        }
        // 2. bloom chain
        func post(_ pipeline: MTLRenderPipelineState, _ src: [MTLTexture], _ dst: MTLTexture, _ q: PPPostParams, label: String) {
            let d = MTLRenderPassDescriptor()
            d.colorAttachments[0].texture = dst
            d.colorAttachments[0].loadAction = .dontCare; d.colorAttachments[0].storeAction = .store
            guard let enc = cb.makeRenderCommandEncoder(descriptor: d) else { return }
            enc.label = label
            enc.setRenderPipelineState(pipeline)
            for (i, t) in src.enumerated() { enc.setFragmentTexture(t, index: i) }
            var qq = q
            enc.setFragmentBytes(&qq, length: MemoryLayout<PPPostParams>.stride, index: 0)
            enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            enc.endEncoding()
        }
        var c = PPPostParams()
        c.strength = knobs.bloomStrength; c.exposure = knobs.exposure; c.vignette = knobs.vignette
        if knobs.bloomOn {
            var q = PPPostParams()
            q.texelX = 0.5 / Float(hdr.width); q.texelY = 0.5 / Float(hdr.height)
            post(downPipeline, [hdr], half, q, label: "down1")
            q.texelX = 0.5 / Float(half.width); q.texelY = 0.5 / Float(half.height)
            post(downPipeline, [half], qa, q, label: "down2")
            q.texelX = 1.0 / Float(qa.width); q.texelY = 1.0 / Float(qa.height)
            for _ in 0..<2 {
                q.dirX = 1; q.dirY = 0; post(blurPipeline, [qa], qb, q, label: "blurH")
                q.dirX = 0; q.dirY = 1; post(blurPipeline, [qb], qa, q, label: "blurV")
            }
            // 3. composite
            post(compositePipeline, [hdr, half, qa], output, c, label: "composite")
        } else {
            c.strength = 0
            post(compositePipeline, [hdr, hdr, hdr], output, c, label: "composite")
        }
    }

    /// Draws into an MTKView's drawable; `onGpu` receives the command buffer's GPU time in ms.
    func draw(in view: MTKView, game: Game, knobs: Knobs, onGpu: @escaping (Double) -> Void) {
        guard let drawable = view.currentDrawable, let cb = queue.makeCommandBuffer() else { return }
        inflight.wait()
        let t0 = CACurrentMediaTime()
        let w = Int(view.drawableSize.width), h = Int(view.drawableSize.height)
        encode(cb: cb, game: game, knobs: knobs, output: drawable.texture, outputW: w, outputH: h)
        lastInfo.cpuMs = (CACurrentMediaTime() - t0) * 1000
        cb.addCompletedHandler { [weak self] cb in
            let ms = (cb.gpuEndTime - cb.gpuStartTime) * 1000
            self?.lastGpuMs = ms
            self?.inflight.signal()
            onGpu(ms)
        }
        cb.present(drawable)
        cb.commit()
    }

    /// A private render target for back-to-back offscreen benchmark frames (never read back).
    func makeOffscreenTarget(width: Int, height: Int) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: colorFormat, width: width, height: height, mipmapped: false)
        d.usage = [.renderTarget]; d.storageMode = .private
        return device.makeTexture(descriptor: d)
    }

    /// Encodes and commits one frame into `target` (no readback). Returns the CPU encode time in ms and, when
    /// `serialized`, the frame's GPU time in ms measured in isolation (the call waits for the GPU). Pipelined
    /// (`serialized` false, up to 3 in flight) the GPU time arrives through `onGpu` on a Metal thread; consecutive
    /// command buffers then overlap on the GPU (vertex work of one frame beside fragment work of the previous), so
    /// those per-buffer times are inflated and only the wall throughput is meaningful.
    @discardableResult
    func benchFrame(game: Game, knobs: Knobs, target: MTLTexture, serialized: Bool, onGpu: @escaping (Double) -> Void) -> (cpu: Double, gpu: Double) {
        guard let cb = queue.makeCommandBuffer() else { return (0, 0) }
        inflight.wait()
        let t0 = CACurrentMediaTime()
        encode(cb: cb, game: game, knobs: knobs, output: target, outputW: target.width, outputH: target.height)
        let cpu = (CACurrentMediaTime() - t0) * 1000
        lastInfo.cpuMs = cpu
        cb.addCompletedHandler { [weak self] cb in
            self?.inflight.signal()
            if !serialized { onGpu((cb.gpuEndTime - cb.gpuStartTime) * 1000) }
        }
        cb.commit()
        if serialized {
            cb.waitUntilCompleted()
            let gpu = (cb.gpuEndTime - cb.gpuStartTime) * 1000
            onGpu(gpu)
            return (cpu, gpu)
        }
        return (cpu, 0)
    }

    /// Renders one frame offscreen and returns sRGB-encoded BGRA bytes (row-major, 4 bytes per pixel).
    func capture(game: Game, knobs: Knobs, width: Int, height: Int) -> Data? {
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: colorFormat, width: width, height: height, mipmapped: false)
        d.usage = [.renderTarget, .shaderRead]
        #if os(macOS)
        d.storageMode = .managed
        #else
        d.storageMode = .shared
        #endif
        guard let tex = device.makeTexture(descriptor: d), let cb = queue.makeCommandBuffer() else { return nil }
        inflight.wait()
        encode(cb: cb, game: game, knobs: knobs, output: tex, outputW: width, outputH: height)
        #if os(macOS)
        if let blit = cb.makeBlitCommandEncoder() { blit.synchronize(resource: tex); blit.endEncoding() }
        #endif
        cb.addCompletedHandler { [weak self] cb in self?.lastGpuMs = (cb.gpuEndTime - cb.gpuStartTime) * 1000; self?.inflight.signal() }
        cb.commit()
        cb.waitUntilCompleted()
        var data = Data(count: width * height * 4)
        data.withUnsafeMutableBytes { p in
            tex.getBytes(p.baseAddress!, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        }
        return data
    }
}
