import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import Metal
import QuartzCore

enum Capture {
    /// Writes sRGB BGRA bytes as a PNG.
    static func writePNG(bgra: Data, width: Int, height: Int, to url: URL) -> Bool {
        guard let provider = CGDataProvider(data: bgra as CFData) else { return false }
        let info = CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipFirst.rawValue)
        guard let img = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: info, provider: provider,
                                decode: nil, shouldInterpolate: false, intent: .defaultIntent) else { return false }
        guard let dst = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { return false }
        CGImageDestinationAddImage(dst, img, nil)
        return CGImageDestinationFinalize(dst)
    }

    static func capturesDirectory() -> URL {
        let dir = FrameLog.logsDirectory.deletingLastPathComponent().appendingPathComponent("captures")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
}

/// Headless mode (macOS, also usable on iOS through launch arguments):
///   --capture out.png [--scene grid|boss|swarm|N] [--tick T] [--shooter|--game] [--seed S] [--size WxH] [--method M] [--warm F]
///             [--hit T[:damage]] [--kill T] [--evade R[:C]]
///             [--set knob=value ...] [--field N --shape S [--tier T] [--scale X] [--dots-per-entity D]]
/// Renders the scene at tick T offscreen and writes the PNG plus a sidecar .txt with the state hash and timing.
/// `--field` (evaluation 4, legibility) spawns N enemies of one shape on the bench grid at tick 0 instead of a scene,
/// optionally with exactly D dots each, and adds a sidecar .json with the view (size, pixels per unit) and every
/// enemy's record (position, rotation, scale, dots, spawn time) so each shape can be cropped and scored.
/// `--warm F` renders the F frames before tick T as well (one tick each), which the stateful methods need to settle.
enum Headless {
    static func runIfRequested() -> Bool {
        let args = CommandLine.arguments
        guard let ci = args.firstIndex(of: "--capture"), ci + 1 < args.count else { return false }
        let out = URL(fileURLWithPath: args[ci + 1])
        func value(_ flag: String) -> String? { if let i = args.firstIndex(of: flag), i + 1 < args.count { return args[i + 1] }; return nil }
        let knobs = Knobs()
        var i = 0
        while i < args.count { if args[i] == "--set", i + 1 < args.count { let kv = args[i + 1].split(separator: "="); if kv.count == 2, let v = Float(kv[1]) { _ = knobs.set(String(kv[0]), v) } }; i += 1 }
        let seed = UInt64(value("--seed") ?? "") ?? 12345
        let mode = (args.contains("--harvest") || args.contains("--game")) ? 2 : (args.contains("--survival") || args.contains("--shooter") ? 1 : 0)
        let tick = Int(value("--tick") ?? "") ?? 120
        let warm = min(Int(value("--warm") ?? "") ?? 0, tick)
        if let m = value("--method") { guard let mi = Knobs.methodNames.firstIndex(of: m) else { fputs("unknown method \(m); known: \(Knobs.methodNames)\n", stderr); exit(2) }; knobs.method = mi }
        var width = 1170, height = 2532
        if let s = value("--size") { let p = s.lowercased().split(separator: "x"); if p.count == 2, let w = Int(p[0]), let h = Int(p[1]) { width = w; height = h } }
        let game = Game(seed: seed, mode: mode, knobs: knobs)
        // `--evade R[:C]` (figure captures only): a scripted player that steers away from enemies within R units (weighted
        // 1/d^2) with a pull C (default 0.08) toward the centre, standing in for a person dodging, so the game reaches its later waves.
        if let ev = value("--evade"), let r = Float(ev.split(separator: ":")[0]) {
            let pull = ev.contains(":") ? Float(ev.split(separator: ":")[1]) ?? 0.08 : 0.08
            let ebuf = UnsafeMutablePointer<PPEntity>.allocate(capacity: Renderer.maxEntities)
            game.autoMove = { [unowned game] _ in
                let n = game.fill(ebuf, cap: Renderer.maxEntities, dotScale: knobs.dotScale, dotOverride: knobs.dotOverride).count
                guard n > 0 else { return (0, 0) }
                let px = ebuf[0].x, py = ebuf[0].y
                var fx = -px * pull, fy = -py * pull
                for i in 1..<n where ebuf[i].kind == UInt32(PP_KIND_ENEMY.rawValue) && ebuf[i].deathTime < 0 {
                    let dx = px - ebuf[i].x, dy = py - ebuf[i].y, d2 = dx * dx + dy * dy + 0.01
                    if d2 < r * r { fx += dx / d2; fy += dy / d2 }
                }
                let l = (fx * fx + fy * fy).squareRoot()
                return l > 1 ? (fx / l, fy / l) : (fx, fy)
            }
        }
        var fieldShape = -1
        if let n = Int(value("--field") ?? "") {
            let sn = value("--shape") ?? "ring"
            guard let sh = Int(sn) ?? Game.shapeNames.firstIndex(of: sn) else { fputs("unknown shape \(sn); known: \(Game.shapeNames)\n", stderr); exit(2) }
            fieldShape = sh
            _ = pp_world_spawn_field(game.world, UInt32(n), UInt32(sh), UInt32(Int(value("--tier") ?? "") ?? 0), Float(value("--scale") ?? "") ?? 0, 0)
            if let d = Int(value("--dots-per-entity") ?? "") { knobs.dotOverride = min(max(d, 1), Int(PP_MAX_DOTS_PER_ENTITY)) }
        } else if let s = value("--scene") {
            let names = Game.sceneNames
            if let id = Int(s) { game.runScene(id) } else if let id = names.firstIndex(of: s) { game.runScene(id) } else { fputs("unknown scene \(s); known: \(names)\n", stderr); exit(2) }
        }
        guard let device = MTLCreateSystemDefaultDevice(), let renderer = Renderer(device: device) else { fputs("no Metal device\n", stderr); exit(3) }
        // Scripted hits and kills (paper Fig. 1, an enemy's life strip): `--hit T[:damage]` and `--kill T`, repeatable.
        // Both hit every enemy; the hit comes from 0.5 units to the left of the first enemy, so it pushes it to the right.
        var events: [(Int, Float?)] = []
        var j = 0
        while j + 1 < args.count {
            if args[j] == "--hit" { let p = args[j + 1].split(separator: ":"); if let t = Int(p[0]) { events.append((t, p.count > 1 ? Float(p[1]) ?? 1 : 1)) } }
            if args[j] == "--kill", let t = Int(args[j + 1]) { events.append((t, nil)) }
            j += 1
        }
        events.sort { $0.0 < $1.0 }
        func firstEnemy() -> (Float, Float) {
            let buf = UnsafeMutablePointer<PPEntity>.allocate(capacity: Renderer.maxEntities); defer { buf.deallocate() }
            let n = game.fill(buf, cap: Renderer.maxEntities, dotScale: knobs.dotScale, dotOverride: knobs.dotOverride).count
            for i in 0..<n where buf[i].kind == UInt32(PP_KIND_ENEMY.rawValue) { return (buf[i].x, buf[i].y) }
            return (0, 0)
        }
        let t0 = CACurrentMediaTime()
        var at = 0
        for (t, dmg) in events where t <= tick - warm {
            game.stepTicks(t - at); at = t
            let (ex, ey) = firstEnemy()
            if let dmg { pp_world_hit_at(game.world, ex - 0.5, ey, 1e6, dmg) } else { pp_world_kill_at(game.world, ex, ey, 1e6) }
        }
        game.stepTicks(tick - warm - at)
        if warm > 0, let target = renderer.makeOffscreenTarget(width: width, height: height) {
            for _ in 0..<warm { game.stepTicks(1); renderer.benchFrame(game: game, knobs: knobs, target: target, serialized: true) { _ in } }
        }
        let simMs = (CACurrentMediaTime() - t0) * 1000
        guard let bytes = renderer.capture(game: game, knobs: knobs, width: width, height: height) else { fputs("capture failed\n", stderr); exit(4) }
        let ok = Capture.writePNG(bgra: bytes, width: width, height: height, to: out)
        let info = """
        capture \(out.lastPathComponent)
        core \(PP_CORE_VERSION_STRING) device \(Platform.deviceModel) os \(Platform.osVersion)
        seed \(seed) mode \(mode) tick \(tick) warm \(warm) method \(Knobs.methodNames[knobs.method]) simTime \(game.stats.time) size \(width)x\(height)
        entities \(renderer.lastInfo.entities) dots \(renderer.lastInfo.dots) stateHash \(String(format: "%016llx", game.stateHash))
        score \(game.stats.score) absorbed \(game.stats.absorbed) ammo \(game.stats.ammo) motes \(game.stats.motes) enemies \(game.stats.enemiesAlive) hp \(game.stats.playerHp)
        simMs \(String(format: "%.2f", simMs)) gpuMs \(String(format: "%.3f", renderer.lastGpuMs))
        knobs \(knobs.summary.map { "\($0.0)=\($0.1)" }.joined(separator: " "))
        """
        try? info.write(to: out.deletingPathExtension().appendingPathExtension("txt"), atomically: true, encoding: .utf8)
        if fieldShape >= 0 {
            let buf = UnsafeMutablePointer<PPEntity>.allocate(capacity: Renderer.maxEntities); defer { buf.deallocate() }
            let n = game.fill(buf, cap: Renderer.maxEntities, dotScale: knobs.dotScale, dotOverride: knobs.dotOverride).count
            let ppu = min(Float(width) / game.arenaW, Float(height) / game.arenaH)
            var ents: [String] = []
            for i in 0..<n where buf[i].kind == UInt32(PP_KIND_ENEMY.rawValue) {
                let e = buf[i]
                ents.append(String(format: "{\"x\":%.6f,\"y\":%.6f,\"rot\":%.6f,\"scale\":%.6f,\"shape\":%u,\"dots\":%u,\"spawnTime\":%.4f,\"deathTime\":%.4f}",
                                   e.x, e.y, e.rot, e.scale, e.shape, e.dotCount, e.spawnTime, e.deathTime))
            }
            let json = String(format: "{\"width\":%d,\"height\":%d,\"ppu\":%.6f,\"time\":%.6f,\"tick\":%d,\"shape\":\"%@\",\"dotSize\":%.6f,\"method\":\"%@\",\"entities\":[",
                              width, height, ppu, game.renderTime, tick, Game.shapeNames[fieldShape], knobs.dotSize, Knobs.methodNames[knobs.method])
                + ents.joined(separator: ",") + "]}\n"
            try? json.write(to: out.deletingPathExtension().appendingPathExtension("json"), atomically: true, encoding: .utf8)
        }
        print(info)
        if !ok { fputs("png write failed\n", stderr); exit(5) }
        return true
    }
}
