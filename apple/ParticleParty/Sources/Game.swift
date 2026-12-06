import Foundation

/// Owns the simulation core (PPWorld) and the fixed-step clock.
final class Game {
    private(set) var world: OpaquePointer?
    private(set) var config = PPConfig()
    private(set) var stats = PPStats()
    var input = PPInput(moveX: 0, moveY: 0)
    private var accumulator: Double = 0
    private var scratch: [PPEntity] = Array(repeating: PPEntity(), count: 1024)
    /// Bumped by `reset`, so renderer-side caches (the stateful dot pool) know the world changed.
    private(set) var generation = 0
    var dt: Double { Double(config.fixedDt) }
    var arenaW: Float { config.arenaHalfW * 2 }
    var arenaH: Float { config.arenaHalfH * 2 }

    init(seed: UInt64 = 12345, mode: Int = 0, knobs: Knobs? = nil) {
        pp_config_default(&config)
        config.seed = seed
        config.mode = UInt32(mode)
        if let k = knobs {
            config.assembleDuration = k.assembleDuration; config.delaySpread = k.delaySpread
            config.deathDuration = k.deathSpread + k.deathLinger
            config.absorbRange = k.absorbRange; config.absorbRate = k.absorbRate
            config.destroyFraction = k.destroyFraction; config.moteSpeed = k.moteSpeed
            config.hitKnock = k.hitKnock; config.moteLife = k.moteLife; config.fireRate = k.fireRate; config.enemySpeedMul = k.enemySpeedMul
        }
        world = pp_world_create(&config)
        pp_world_stats(world, &stats)
    }
    deinit { pp_world_destroy(world) }

    func reset(seed: UInt64, mode: Int) {
        pp_world_destroy(world)
        config.seed = seed; config.mode = UInt32(mode)
        world = pp_world_create(&config)
        accumulator = 0
        generation += 1
        pp_world_stats(world, &stats)
    }

    /// Advances by real time; returns the number of ticks run. Clamped so a stall never runs away.
    @discardableResult
    func advance(realDt: Double, paused: Bool) -> Int {
        if paused { return 0 }
        accumulator += min(realDt, 0.25)
        var steps = 0
        while accumulator >= dt && steps < 4 { pp_world_step(world, &input); accumulator -= dt; steps += 1 }
        if steps == 4 { accumulator = 0 }
        pp_world_stats(world, &stats)
        return steps
    }
    /// Headless figure captures only (`--kite`): scripted steering per tick, standing in for a player's input. Nil in
    /// the game, the benchmarks and the legibility captures, so their behaviour and state hashes are unchanged.
    var autoMove: ((Int) -> (Float, Float))?
    private var autoTick = 0
    func stepTicks(_ n: Int) {
        for _ in 0..<n {
            if let f = autoMove { let (x, y) = f(autoTick); input = PPInput(moveX: x, moveY: y); autoTick += 1 }
            pp_world_step(world, &input)
        }
        pp_world_stats(world, &stats)
    }
    /// Continuous time for the renderer (ticks are 60 Hz; the dots flow smoothly between them).
    var renderTime: Float { stats.time + Float(accumulator) }
    var stateHash: UInt64 { pp_world_state_hash(world) }

    /// Copies the entity records into a GPU buffer, applying the dot-count scale. Returns (entities, total dots).
    /// `dotOverride` > 0 (benchmarks) gives every enemy exactly that many dots and the player only its orb, so the
    /// total on screen is known; bullets, pickups and motes keep their scaled core count.
    func fill(_ buf: UnsafeMutablePointer<PPEntity>, cap: Int, dotScale: Float, dotOverride: Int = 0) -> (count: Int, dots: Int) {
        let n = Int(pp_world_entities(world, buf, UInt32(cap)))
        var dots = 0
        let enemy = UInt32(PP_KIND_ENEMY.rawValue), player = UInt32(PP_KIND_PLAYER.rawValue)
        for i in 0..<n {
            let c: UInt32
            if dotOverride > 0 && buf[i].kind == enemy { c = UInt32(max(1, min(dotOverride, Int(PP_MAX_DOTS_PER_ENTITY)))) }
            else if dotOverride > 0 && buf[i].kind == player { c = 1 }
            else { c = UInt32(max(2, min(Float(buf[i].dotCount) * dotScale, Float(PP_MAX_DOTS_PER_ENTITY)))) }
            buf[i].dotCount = c
            dots += Int(c)
        }
        return (n, dots)
    }

    // sandbox
    func setMode(_ m: Int) { config.mode = UInt32(m); pp_world_set_mode(world, config.mode) }
    func setCombat(hitKnock: Float, moteLife: Float, fireRate: Float, enemySpeedMul: Float) {
        if config.hitKnock == hitKnock && config.moteLife == moteLife && config.fireRate == fireRate && config.enemySpeedMul == enemySpeedMul { return }
        config.hitKnock = hitKnock; config.moteLife = moteLife; config.fireRate = fireRate; config.enemySpeedMul = enemySpeedMul
        pp_world_set_combat(world, hitKnock, moteLife, fireRate, enemySpeedMul)
    }
    func setHarvest(range: Float, rate: Float, fraction: Float, moteSpeed: Float) {
        if config.absorbRange == range && config.absorbRate == rate && config.destroyFraction == fraction && config.moteSpeed == moteSpeed { return }
        config.absorbRange = range; config.absorbRate = rate; config.destroyFraction = fraction; config.moteSpeed = moteSpeed
        pp_world_set_harvest(world, range, rate, fraction, moteSpeed)
    }
    func setDeath(spread: Float, linger: Float) {
        let d = spread + linger
        if config.deathDuration == d { return }
        config.deathDuration = d
        pp_world_set_death(world, spread, linger)
    }
    func setAssembly(duration: Float, delaySpread: Float) {
        if config.assembleDuration == duration && config.delaySpread == delaySpread { return }
        config.assembleDuration = duration; config.delaySpread = delaySpread
        pp_world_set_assembly(world, duration, delaySpread)
    }
    func spawn(shape: Int, tier: Int, x: Float, y: Float, scale: Float) {
        _ = pp_world_spawn(world, UInt32(PP_KIND_ENEMY.rawValue), UInt32(shape), UInt32(tier), x, y, scale)
    }
    func hitAt(x: Float, y: Float, radius: Float = 0.15, damage: Float = 1) { pp_world_hit_at(world, x, y, radius, damage) }
    func killAt(x: Float, y: Float, radius: Float = 0.15) { pp_world_kill_at(world, x, y, radius) }
    func clear() { pp_world_clear(world) }
    func runScene(_ id: Int) { _ = pp_world_run_scene(world, UInt32(id)) }
    static var sceneNames: [String] { (0..<Int(pp_scene_count())).map { String(cString: pp_scene_name(UInt32($0))) } }
    static var shapeNames: [String] { (0..<Int(PP_SHAPE_COUNT.rawValue)).map { String(cString: pp_shape_name(UInt32($0))) } }

    /// Is there a live enemy under the world point?
    func enemyAt(x: Float, y: Float) -> Bool {
        let n = scratch.withUnsafeMutableBufferPointer { Int(pp_world_entities(world, $0.baseAddress, UInt32($0.count))) }
        for i in 1..<max(n, 1) {
            let e = scratch[i]
            if e.kind != UInt32(PP_KIND_ENEMY.rawValue) || e.deathTime >= 0 { continue }
            let dx = e.x - x, dy = e.y - y
            if dx * dx + dy * dy <= e.radius * e.radius { return true }
        }
        return false
    }
}
