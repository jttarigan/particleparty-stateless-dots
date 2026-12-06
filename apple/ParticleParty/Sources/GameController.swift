import Foundation
import MetalKit
import QuartzCore

/// Drives one MTKView: fixed-step simulation, rendering, input mapping and logging. Platform views forward events here.
final class GameController: NSObject, MTKViewDelegate {
    let game: Game
    let renderer: Renderer
    let knobs: Knobs
    let log = FrameLog()
    private var lastTime: CFTimeInterval = 0
    private var lastMode = 0
    private(set) var fps: Double = 0
    private var fpsAccum = 0.0, fpsCount = 0
    var viewPointSize = CGSize(width: 390, height: 844)

    // joystick
    private var stickOrigin: CGPoint?
    private var keys = Set<String>()

    init?(knobs: Knobs) {
        guard let device = MTLCreateSystemDefaultDevice(), let r = Renderer(device: device) else { return nil }
        self.knobs = knobs
        renderer = r
        game = Game(seed: 12345, mode: knobs.mode, knobs: knobs)
        lastMode = knobs.mode
        super.init()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        let now = CACurrentMediaTime()
        let realDt = lastTime == 0 ? 1.0 / 60.0 : now - lastTime
        lastTime = now
        if knobs.mode != lastMode { lastMode = knobs.mode; game.setMode(knobs.mode) }
        if knobs.logging && !log.isRunning { log.start(knobs: knobs, mode: ["sandbox", "shooter", "game"][min(knobs.mode, 2)]) }
        if !knobs.logging && log.isRunning { log.stop() }
        applyKeys()
        game.setAssembly(duration: knobs.assembleDuration, delaySpread: knobs.delaySpread)
        game.setDeath(spread: knobs.deathSpread, linger: knobs.deathLinger)
        game.setHarvest(range: knobs.absorbRange, rate: knobs.absorbRate, fraction: knobs.destroyFraction, moteSpeed: knobs.moteSpeed)
        game.setCombat(hitKnock: knobs.hitKnock, moteLife: knobs.moteLife, fireRate: knobs.fireRate, enemySpeedMul: knobs.enemySpeedMul)
        game.advance(realDt: realDt, paused: knobs.paused)
        let tick = game.stats.tick, simTime = game.stats.time
        renderer.draw(in: view, game: game, knobs: knobs) { [weak self] gpuMs in
            guard let self = self else { return }
            let info = self.renderer.lastInfo
            self.log.record(tick: tick, simTime: simTime, intervalMs: realDt * 1000, cpuMs: info.cpuMs, gpuMs: gpuMs,
                            entities: info.entities, dots: info.dots, maxDots: Int(PP_MAX_DOTS_PER_ENTITY))
        }
        fpsAccum += realDt; fpsCount += 1
        if fpsAccum >= 0.5 { fps = Double(fpsCount) / fpsAccum; fpsAccum = 0; fpsCount = 0 }
    }

    // MARK: input (view points, origin top-left)
    func worldPoint(_ p: CGPoint) -> (Float, Float) {
        let w = Float(viewPointSize.width), h = Float(viewPointSize.height)
        let ppu = min(w / game.arenaW, h / game.arenaH)
        return ((Float(p.x) - w / 2) / ppu, (h / 2 - Float(p.y)) / ppu)
    }
    func pointerDown(_ p: CGPoint) { stickOrigin = p }
    func pointerMoved(_ p: CGPoint) {
        guard knobs.survival, let o = stickOrigin else { return }
        let r: CGFloat = 60
        var dx = Float((p.x - o.x) / r), dy = Float(-(p.y - o.y) / r)
        let len = (dx * dx + dy * dy).squareRoot()
        if len > 1 { dx /= len; dy /= len }
        game.input = PPInput(moveX: dx, moveY: dy)
    }
    func pointerUp(_ p: CGPoint, wasTap: Bool) {
        stickOrigin = nil
        if knobs.survival { game.input = PPInput(moveX: 0, moveY: 0); return }
        guard wasTap else { return }
        let (x, y) = worldPoint(p)
        if game.enemyAt(x: x, y: y) { game.hitAt(x: x, y: y) }
        else { game.spawn(shape: knobs.selectedShape, tier: knobs.selectedTier, x: x, y: y, scale: knobs.spawnScale) }
    }
    func longPress(_ p: CGPoint) {
        guard !knobs.survival else { return }
        let (x, y) = worldPoint(p)
        game.killAt(x: x, y: y)
    }
    func keyDown(_ k: String) { keys.insert(k) }
    func keyUp(_ k: String) { keys.remove(k) }
    private func applyKeys() {
        guard knobs.survival, stickOrigin == nil else { return }
        var x: Float = 0, y: Float = 0
        if keys.contains("a") || keys.contains("left") { x -= 1 }
        if keys.contains("d") || keys.contains("right") { x += 1 }
        if keys.contains("w") || keys.contains("up") { y += 1 }
        if keys.contains("s") || keys.contains("down") { y -= 1 }
        game.input = PPInput(moveX: x, moveY: y)
    }

    // sandbox actions
    func runScene(_ id: Int) { game.runScene(id) }
    func runScene(named s: String) {
        if let id = Int(s) { game.runScene(id) } else if let id = Game.sceneNames.firstIndex(of: s) { game.runScene(id) }
    }
    func clear() { game.clear() }
    func restart() {
        game.reset(seed: UInt64(Date().timeIntervalSince1970), mode: knobs.mode)
        game.setHarvest(range: knobs.absorbRange, rate: knobs.absorbRate, fraction: knobs.destroyFraction, moteSpeed: knobs.moteSpeed)
        game.setCombat(hitKnock: knobs.hitKnock, moteLife: knobs.moteLife, fireRate: knobs.fireRate, enemySpeedMul: knobs.enemySpeedMul)
    }
    func snapshot() -> URL? {
        let w = Int(viewPointSize.width * 2), h = Int(viewPointSize.height * 2)
        guard let bytes = renderer.capture(game: game, knobs: knobs, width: w, height: h) else { return nil }
        let f = DateFormatter(); f.dateFormat = "yyyyMMdd-HHmmss"
        let url = Capture.capturesDirectory().appendingPathComponent("snap-\(f.string(from: Date()))-t\(game.stats.tick).png")
        return Capture.writePNG(bgra: bytes, width: w, height: h, to: url) ? url : nil
    }
}
