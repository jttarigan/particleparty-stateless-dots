import Foundation
import Metal
import QuartzCore

/// Offscreen cost benchmark (paper evaluation 1: GPU cost versus dot budget, dot size and resolution).
///
///   --bench DIR [--label L] [--entities E,..] [--dots-per-entity d,..] [--dots D,..] [--shape ring] [--tier 0]
///         [--scale S] [--jitter J] [--dot-size s,..] [--res r,..] [--bloom 1,0] [--phase flow|assemble|death]
///         [--tick T] [--frames F] [--min-ms M] [--warm-ms W] [--inflight 1|3] [--repeat R] [--size WxH] [--seed S] [--cpu-spin-us U]
///         [--method stateless|cpu|compute] [--threads N] [--set knob=v ...]
///
/// Every combination of the lists is one run: a sandbox world (no spawner, enemies stand still), a field of E enemies
/// of one shape on a grid, exactly d dots per enemy (`--dots D` means d = D / E), stepped to the phase, then F frames
/// rendered into a private offscreen target, one simulation tick per frame. A pass of F frames is repeated with a
/// fresh (identical) world until M ms of measured frames exist, after a W ms warm-up on a flow-state world (GPU clocks,
/// pipeline state). With `--inflight 1` (default) each frame waits for the GPU, so gpuMs is the isolated cost of one
/// frame; with 3 the frames pipeline and only the wall throughput is meaningful.
/// `--method` picks the dot method (evaluation 2): stateless (the paper's model), cpu (CPU-stateful particles, `--threads`
/// workers, 0 = all cores) or compute (GPU-stateful particles). The summary's stateBytes is the per-dot state held in
/// memory for the frame (48 B per dot for the stateful methods) and uploadBytes what the CPU writes for the GPU per frame
/// (entity records for every method, plus the ranges and, for cpu, the whole dot state).
/// Per-frame CSVs go to DIR/<label>_<run>.csv; one summary row per run is appended to DIR/summary.csv.
/// DIR "default" is <logs>/../bench (the app's Documents/bench on iOS).
enum Bench {
    struct Run { var entities: Int; var dotsPerEntity: Int; var dotSize: Float; var res: Float; var bloom: Bool; var repeatIndex: Int }

    static var isRequested: Bool {
        let a = CommandLine.arguments
        if let i = a.firstIndex(of: "--bench") { return i + 1 < a.count }
        return false
    }

    /// macOS: runs synchronously at launch. iOS: returns false; ContentView starts `run()` on a background thread after
    /// launch (a 10-minute App.init would be killed by the launch watchdog, and the screen must stay awake).
    static func runIfRequested() -> Bool {
        #if os(macOS)
        return run()
        #else
        return false
        #endif
    }

    @discardableResult
    static func run() -> Bool {
        let args = CommandLine.arguments
        guard let bi = args.firstIndex(of: "--bench"), bi + 1 < args.count else { return false }
        func value(_ flag: String) -> String? { if let i = args.firstIndex(of: flag), i + 1 < args.count { return args[i + 1] }; return nil }
        func list<T>(_ flag: String, _ def: [T], _ conv: (String) -> T?) -> [T] {
            guard let v = value(flag) else { return def }
            let out = v.split(separator: ",").compactMap { conv(String($0)) }
            return out.isEmpty ? def : out
        }
        let dirArg = args[bi + 1]
        let benchRoot = FrameLog.logsDirectory.deletingLastPathComponent().appendingPathComponent("bench")
        let dir = (dirArg == "default" || dirArg == "-") ? benchRoot
                : (dirArg.hasPrefix("/") ? URL(fileURLWithPath: dirArg) : benchRoot.appendingPathComponent(dirArg))   // relative: under the app's bench folder (iOS)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let label = value("--label") ?? "bench"
        let method = value("--method") ?? "stateless"
        guard let methodIndex = Knobs.methodNames.firstIndex(of: method) else { fputs("unknown method \(method); known: \(Knobs.methodNames)\n", stderr); exit(2) }

        let knobs = Knobs()
        knobs.method = methodIndex
        knobs.cpuThreads = Int(value("--threads") ?? "") ?? 0
        var i = 0
        while i < args.count { if args[i] == "--set", i + 1 < args.count { let kv = args[i + 1].split(separator: "="); if kv.count == 2, let v = Float(kv[1]) { _ = knobs.set(String(kv[0]), v) } }; i += 1 }
        let seed = UInt64(value("--seed") ?? "") ?? 12345
        let shapeName = value("--shape") ?? "ring"
        guard let shape = Int(shapeName) ?? Game.shapeNames.firstIndex(of: shapeName) else { fputs("unknown shape \(shapeName); known: \(Game.shapeNames)\n", stderr); exit(2) }
        let tier = Int(value("--tier") ?? "") ?? 0
        let scale = Float(value("--scale") ?? "") ?? 0
        let jitter = Float(value("--jitter") ?? "") ?? 0
        let phase = value("--phase") ?? "flow"
        let defaults: (tick: Int, frames: Int) = phase == "assemble" ? (10, 150) : (phase == "death" ? (240, 120) : (240, 300))
        let tick0 = Int(value("--tick") ?? "") ?? defaults.tick
        let frames = Int(value("--frames") ?? "") ?? defaults.frames
        let warmMs = Double(value("--warm-ms") ?? "") ?? 500
        let minMs = Double(value("--min-ms") ?? "") ?? 1000
        let inflight = Int(value("--inflight") ?? "") ?? 1
        // diagnostic: busy-wait this long on the CPU before every frame (tests whether GPU time grows when the GPU idles
        // between frames, as with the 1-thread cpu method; 10-26)
        let spinUs = Double(value("--cpu-spin-us") ?? "") ?? 0
        func spin() { if spinUs > 0 { let t = CACurrentMediaTime() + spinUs / 1e6; while CACurrentMediaTime() < t {} } }
        let serialized = inflight <= 1
        let repeats = Int(value("--repeat") ?? "") ?? 1
        var width = 1170, height = 2532
        if let s = value("--size") { let p = s.lowercased().split(separator: "x"); if p.count == 2, let w = Int(p[0]), let h = Int(p[1]) { width = w; height = h } }

        let entitiesList = list("--entities", [100]) { Int($0) }
        let totals = list("--dots", [Int]()) { Int($0) }
        let perEntityList = list("--dots-per-entity", [Int]()) { Int($0) }
        let dotSizes = list("--dot-size", [knobs.dotSize]) { Float($0) }
        let resList = list("--res", [knobs.resolutionScale]) { Float($0) }
        let bloomList = list("--bloom", [knobs.bloomOn]) { $0 == "1" || $0 == "true" }

        var runs: [Run] = []
        for r in 0..<repeats {
            for e in entitiesList {
                var perEntity = perEntityList
                if !totals.isEmpty { perEntity = totals.map { max(1, Int((Double($0) / Double(e)).rounded())) } }
                if perEntity.isEmpty { perEntity = [220] }
                for d in perEntity { for s in dotSizes { for res in resList { for b in bloomList {
                    runs.append(Run(entities: e, dotsPerEntity: d, dotSize: s, res: res, bloom: b, repeatIndex: r))
                } } } }
            }
        }
        guard let device = MTLCreateSystemDefaultDevice(), let renderer = Renderer(device: device) else { fputs("no Metal device\n", stderr); exit(3) }
        guard let target = renderer.makeOffscreenTarget(width: width, height: height) else { fputs("no target\n", stderr); exit(3) }

        let summaryURL = dir.appendingPathComponent("summary.csv")
        if !FileManager.default.fileExists(atPath: summaryURL.path) {
            let head = "utc,device,os,build,core,gpu,method,label,run,repeat,phase,shape,tier,entities,dotsPerEntity,dots,maxDots,instances,dotSize,resScale,width,height,bloom,tick0,frames,passes,inflight,gpuP50,gpuP95,gpuMean,gpuMin,cpuP50,cpuP95,simP50,wallMsPerFrame,stateHash,knobs,powerStart,powerEnd,threads,stateBytes,uploadBytes\n"
            try? head.write(to: summaryURL, atomically: true, encoding: .utf8)
        }
        let iso = ISO8601DateFormatter()
        print("bench \(label): \(runs.count) runs, method \(method), passes of \(frames) frames until \(Int(minMs)) ms (warm-up \(Int(warmMs)) ms), inflight \(inflight), \(width)x\(height), phase \(phase), device \(Platform.deviceModel), gpu \(device.name)")

        func makeWorld(_ run: Run, toPhase: Bool) -> Game {
            let game = Game(seed: seed, mode: 0, knobs: knobs)
            _ = pp_world_spawn_field(game.world, UInt32(run.entities), UInt32(shape), UInt32(tier), scale, jitter)
            game.stepTicks(toPhase ? tick0 : 240)
            if toPhase && phase == "death" { game.killAt(x: 0, y: 0, radius: 1000); game.stepTicks(5) }
            return game
        }
        for (ri, run) in runs.enumerated() {
            let powerStart = Platform.powerState()
            knobs.dotSize = run.dotSize; knobs.resolutionScale = run.res; knobs.bloomOn = run.bloom
            knobs.dotOverride = min(run.dotsPerEntity, Int(PP_MAX_DOTS_PER_ENTITY))
            // warm-up on a flow-state world (pipeline state, texture allocation, GPU clocks)
            let warmGame = makeWorld(run, toPhase: false)
            let warmGroup = DispatchGroup()
            let w0 = CACurrentMediaTime()
            var warmFrames = 0
            while (CACurrentMediaTime() - w0) * 1000 < warmMs || warmFrames < 30 {
                warmGame.stepTicks(1); spin(); warmGroup.enter(); warmFrames += 1
                renderer.benchFrame(game: warmGame, knobs: knobs, target: target, serialized: serialized) { _ in warmGroup.leave() }
            }
            warmGroup.wait()
            // measured passes
            var gpuAll: [Double] = [], cpuAll: [Double] = [], simAll: [Double] = []
            var rows = ""
            var passes = 0, wallTotal = 0.0
            var info = renderer.lastInfo
            var hash = ""
            while passes == 0 || wallTotal < minMs {
                let game = makeWorld(run, toPhase: true)
                let gpu = UnsafeMutablePointer<Double>.allocate(capacity: frames); gpu.initialize(repeating: 0, count: frames)
                var cpu = [Double](repeating: 0, count: frames), sim = [Double](repeating: 0, count: frames)
                var ticks = [UInt32](repeating: 0, count: frames)
                let group = DispatchGroup()
                let tStart = CACurrentMediaTime()
                for f in 0..<frames {
                    let s0 = CACurrentMediaTime()
                    game.stepTicks(1)
                    sim[f] = (CACurrentMediaTime() - s0) * 1000
                    ticks[f] = game.stats.tick
                    spin()
                    group.enter()
                    cpu[f] = renderer.benchFrame(game: game, knobs: knobs, target: target, serialized: serialized) { ms in gpu[f] = ms; group.leave() }.cpu
                    if passes == 0 && f == 0 { info = renderer.lastInfo; hash = String(format: "%016llx", game.stateHash) }   // the phase's first frame
                }
                group.wait()
                wallTotal += (CACurrentMediaTime() - tStart) * 1000
                let gpuArr = Array(UnsafeBufferPointer(start: gpu, count: frames)); gpu.deallocate()
                for f in 0..<frames { rows += String(format: "%d,%d,%u,%.4f,%.3f,%.3f\n", passes, f, ticks[f], sim[f], cpu[f], gpuArr[f]) }
                gpuAll += gpuArr; cpuAll += cpu; simAll += sim
                passes += 1
            }
            let wall = wallTotal / Double(passes * frames)
            let gpuArr = gpuAll, cpu = cpuAll, sim = simAll
            func q(_ a: [Double], _ p: Double) -> Double { let s = a.sorted(); return s.isEmpty ? 0 : s[min(s.count - 1, Int(Double(s.count - 1) * p + 0.5))] }
            let knobStr = knobs.summary.map { "\($0.0)=\($0.1)" }.joined(separator: " ")
            let powerEnd = Platform.powerState()
            // per-frame file
            var text = "# ParticleParty bench \(label) run \(ri), core \(PP_CORE_VERSION_STRING), utc \(iso.string(from: Date()))\n"
            text += "# device \(Platform.deviceModel), gpu \(device.name), os \(Platform.osVersion), build \(Platform.buildString), method \(method)\n"
            text += "# phase \(phase) shape \(Game.shapeNames[shape]) tier \(tier) entities \(info.entities) dotsPerEntity \(run.dotsPerEntity) dots \(info.dots) maxDots \(info.maxDots) size \(width)x\(height) tick0 \(tick0) passes \(passes) inflight \(inflight) warmFrames \(warmFrames) stateHash \(hash)\n"
            let stateBytes = methodIndex == 0 ? 0 : info.dots * MemoryLayout<PPDotState>.stride
            let uploadBytes = info.entities * MemoryLayout<PPEntity>.stride + (methodIndex == 0 ? 0 : info.entities * MemoryLayout<PPDotRange>.stride)
                            + (methodIndex == 1 ? info.dots * MemoryLayout<PPDotState>.stride : 0)
            text += "# knobs \(knobStr)\n"
            text += "# method \(method) threads \(info.threads) stateSlots \(info.stateSlots) stateBytes \(stateBytes) uploadBytesPerFrame \(uploadBytes)\n"
            text += "# power start \(powerStart) | end \(powerEnd)\n"
            if spinUs > 0 { text += "# cpuSpinUs \(Int(spinUs))\n" }
            text += "pass,frame,tick,simMs,cpuMs,gpuMs\n" + rows
            try? text.write(to: dir.appendingPathComponent("\(label)_\(ri).csv"), atomically: true, encoding: .utf8)
            // summary row
            let row = [iso.string(from: Date()), Platform.deviceModel, Platform.osVersion, Platform.buildString, PP_CORE_VERSION_STRING, device.name, method, label,
                       "\(ri)", "\(run.repeatIndex)", phase, Game.shapeNames[shape], "\(tier)", "\(info.entities)", "\(run.dotsPerEntity)", "\(info.dots)", "\(info.maxDots)",
                       "\(info.entities * info.maxDots)", String(format: "%.4g", run.dotSize), String(format: "%.3g", run.res), "\(width)", "\(height)", run.bloom ? "1" : "0",
                       "\(tick0)", "\(frames)", "\(passes)", "\(inflight)", String(format: "%.4f", q(gpuArr, 0.5)), String(format: "%.4f", q(gpuArr, 0.95)),
                       String(format: "%.4f", gpuArr.reduce(0, +) / Double(max(gpuArr.count, 1))), String(format: "%.4f", gpuArr.min() ?? 0),
                       String(format: "%.4f", q(cpu, 0.5)), String(format: "%.4f", q(cpu, 0.95)), String(format: "%.4f", q(sim, 0.5)),
                       String(format: "%.4f", wall), hash, knobStr, powerStart, powerEnd, "\(info.threads)", "\(stateBytes)", "\(uploadBytes)"]
            let line = row.map { $0.contains(",") || $0.contains(" ") ? "\"\($0)\"" : $0 }.joined(separator: ",") + "\n"
            if let h = try? FileHandle(forWritingTo: summaryURL) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); try? h.close() }
            print(String(format: "run %3d/%d %@ E=%4d d=%4d dots=%7d size=%.3f res=%.2f bloom=%d  gpu p50 %.3f p95 %.3f ms  cpu %.3f  sim %.3f  wall %.3f ms/frame  (%d passes)  %@",
                         ri + 1, runs.count, method, info.entities, run.dotsPerEntity, info.dots, run.dotSize, run.res, run.bloom ? 1 : 0,
                         q(gpuArr, 0.5), q(gpuArr, 0.95), q(cpu, 0.5), q(sim, 0.5), wall, passes, powerEnd))
        }
        print("summary: \(summaryURL.path)")
        return true
    }
}
