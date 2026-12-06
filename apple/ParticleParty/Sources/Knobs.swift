import Foundation
import Combine

/// Every tunable of the look and of the sandbox. Mirrors PPFrameParams / PPPostParams for the GPU.
final class Knobs: ObservableObject {
    // dots
    @Published var dotScale: Float = 1.0          // multiplies the core's dotCount (capped at PP_MAX_DOTS_PER_ENTITY)
    @Published var dotSize: Float = 0.034         // world units
    @Published var intensity: Float = 1.5
    @Published var trailDt: Float = 0.03
    @Published var trailScale: Float = 0.25
    @Published var accent: Bool = true
    // assembly
    @Published var scatterRadius: Float = 8.0
    @Published var assembleDuration: Float = 0.9
    @Published var delaySpread: Float = 2.0
    @Published var swirl: Float = 0.6
    // flow
    @Published var flowMul: Float = 1.0
    @Published var deviation: Float = 0.35
    @Published var helixMul: Float = 1.2
    @Published var helixSpeedMul: Float = 1.0
    // damage / death
    @Published var hitRadius: Float = 0.4
    @Published var hitPush: Float = 0.9
    @Published var hitDirMix: Float = 0.7
    @Published var hitFlinch: Float = 0.15
    @Published var hitFlash: Float = 1.5
    @Published var stray: Float = 0.15
    @Published var strayDist: Float = 0.8
    @Published var burstSpeed: Float = 4.0
    @Published var deathSpread: Float = 0.8
    @Published var deathDecay: Float = 2.8
    @Published var deathLinger: Float = 2.0
    @Published var wander: Float = 0.6
    @Published var shotBias: Float = 0.5
    // post
    @Published var bloomStrength: Float = 0.8
    @Published var bloomOn: Bool = true           // false skips the whole bloom chain (cost decomposition)
    @Published var dotOverride: Int = 0           // bench: dots per enemy regardless of the core's count (0 = off); the player keeps its orb only
    @Published var exposure: Float = 1.0
    @Published var vignette: Float = 0.4
    @Published var resolutionScale: Float = 1.0
    @Published var palette: Int = 0               // 0 = metals (bronze/silver/gold/white), 1 = reference gold
    // dot method (paper evaluation 2): 0 stateless (the paper's model), 1 cpu-stateful, 2 gpu-stateful (compute)
    static let methodNames = ["stateless", "cpu", "compute"]
    @Published var method: Int = 0
    @Published var cpuThreads: Int = 0            // cpu method: worker threads for the integration (0 = all cores)
    @Published var springK: Float = 400           // stateful baselines: track spring stiffness (1/s^2) ...
    @Published var springD: Float = 40            // ... and damping (1/s); 2*sqrt(K) is critically damped
    // sandbox
    @Published var selectedShape: Int = 3         // PP_SHAPE_H_RING
    @Published var selectedTier: Int = 0          // PP_TIER_BRONZE
    @Published var spawnScale: Float = 0.8
    @Published var mode: Int = 0                  // 0 sandbox, 1 shooter, 2 game (PPMode)
    var survival: Bool { mode != 0 }
    @Published var absorbRange: Float = 2.6
    @Published var absorbRate: Float = 8
    @Published var hitKnock: Float = 6
    @Published var moteLife: Float = 5
    @Published var fireRate: Float = 8
    @Published var enemySpeedMul: Float = 1.0
    @Published var destroyFraction: Float = 0.3
    @Published var moteSpeed: Float = 11
    @Published var paused: Bool = false
    @Published var logging: Bool = false
    @Published var showPanel: Bool = false

    static let metals: [[Float]] = [
        [0.95, 0.45, 0.16, 1], [0.78, 0.85, 1.00, 1], [1.00, 0.72, 0.22, 1], [1.00, 0.97, 0.90, 1],
    ]
    static let reference: [[Float]] = [
        [1.00, 0.60, 0.20, 1], [1.00, 0.78, 0.35, 1], [1.00, 0.72, 0.22, 1], [1.00, 0.95, 0.85, 1],
    ]

    func frameParams(time: Float, viewW: Float, viewH: Float, ppu: Float, maxDots: UInt32, entityCount: UInt32, deathDuration: Float) -> PPFrameParams {
        var p = PPFrameParams()
        p.time = time; p.trailDt = trailDt; p.dotSize = dotSize; p.intensity = intensity
        p.scatterRadius = scatterRadius; p.assembleDuration = assembleDuration; p.delaySpread = delaySpread; p.swirl = swirl
        p.flowMul = flowMul; p.deviation = deviation; p.helixMul = helixMul; p.helixSpeedMul = helixSpeedMul
        p.hitRadius = hitRadius; p.hitPush = hitPush; p.burstSpeed = burstSpeed; p.deathDuration = deathDuration
        p.viewW = viewW; p.viewH = viewH; p.ppu = ppu; p.trailScale = trailScale
        p.maxDots = maxDots; p.entityCount = entityCount; p.accentOn = accent ? 1 : 0
        p.deathSpread = deathSpread; p.deathDecay = deathDecay; p.deathLinger = deathLinger; p.wander = wander; p.shotBias = shotBias
        p.hitDirMix = hitDirMix; p.hitFlinch = hitFlinch; p.hitFlash = hitFlash; p.stray = stray; p.strayDist = strayDist
        p.method = UInt32(method); p.springK = springK; p.springD = springD; p.dt = 1.0 / 60.0   // the renderer sets the real dt
        let pal = palette == 0 ? Knobs.metals : Knobs.reference
        withUnsafeMutablePointer(to: &p.colors) { raw in
            raw.withMemoryRebound(to: Float.self, capacity: 16) { f in
                for t in 0..<4 { for c in 0..<4 { f[t * 4 + c] = pal[t][c] } }
            }
        }
        return p
    }

    /// name=value pairs for logs and the headless CLI
    var summary: [(String, Float)] {
        [("dotScale", dotScale), ("dotSize", dotSize), ("intensity", intensity), ("trailDt", trailDt), ("trailScale", trailScale),
         ("scatterRadius", scatterRadius), ("assembleDuration", assembleDuration), ("delaySpread", delaySpread), ("swirl", swirl),
         ("flowMul", flowMul), ("deviation", deviation), ("helixMul", helixMul), ("helixSpeedMul", helixSpeedMul),
         ("hitRadius", hitRadius), ("hitPush", hitPush), ("burstSpeed", burstSpeed),
         ("deathSpread", deathSpread), ("deathDecay", deathDecay), ("deathLinger", deathLinger), ("wander", wander), ("shotBias", shotBias),
         ("hitDirMix", hitDirMix), ("hitFlinch", hitFlinch), ("hitFlash", hitFlash), ("stray", stray), ("strayDist", strayDist),
         ("absorbRange", absorbRange), ("absorbRate", absorbRate), ("destroyFraction", destroyFraction), ("moteSpeed", moteSpeed),
         ("hitKnock", hitKnock), ("moteLife", moteLife), ("fireRate", fireRate), ("enemySpeedMul", enemySpeedMul),
         ("bloomStrength", bloomStrength), ("exposure", exposure), ("vignette", vignette), ("resolutionScale", resolutionScale),
         ("palette", Float(palette)), ("accent", accent ? 1 : 0), ("bloom", bloomOn ? 1 : 0), ("dotOverride", Float(dotOverride)),
         ("method", Float(method)), ("cpuThreads", Float(cpuThreads)), ("springK", springK), ("springD", springD)]
    }

    /// Launch arguments: --survival --panel --scene <name|id> --log-seconds N --method stateless|cpu|compute --threads N --set knob=value
    struct Launch { var scene: String? = nil; var logSeconds: Double? = nil }
    func applyLaunchArguments() -> Launch {
        let args = CommandLine.arguments
        var l = Launch()
        var i = 0
        while i < args.count {
            let a = args[i]
            let next: String? = i + 1 < args.count ? args[i + 1] : nil
            switch a {
            case "--survival", "--shooter": mode = 1
            case "--harvest", "--game": mode = 2
            case "--panel": showPanel = true
            case "--scene": l.scene = next; i += 1
            case "--log-seconds": l.logSeconds = Double(next ?? ""); i += 1
            case "--method": if let n = next, let m = Knobs.methodNames.firstIndex(of: n) { method = m }; i += 1
            case "--threads": cpuThreads = Int(next ?? "") ?? 0; i += 1
            case "--set":
                if let kv = next?.split(separator: "="), kv.count == 2, let v = Float(kv[1]) { _ = set(String(kv[0]), v) }
                i += 1
            default: break
            }
            i += 1
        }
        return l
    }

    func set(_ name: String, _ v: Float) -> Bool {
        switch name {
        case "dotScale": dotScale = v; case "dotSize": dotSize = v; case "intensity": intensity = v
        case "trailDt": trailDt = v; case "trailScale": trailScale = v
        case "scatterRadius": scatterRadius = v; case "assembleDuration": assembleDuration = v
        case "delaySpread": delaySpread = v; case "swirl": swirl = v
        case "flowMul": flowMul = v; case "deviation": deviation = v; case "helixMul": helixMul = v; case "helixSpeedMul": helixSpeedMul = v
        case "hitRadius": hitRadius = v; case "hitPush": hitPush = v; case "burstSpeed": burstSpeed = v
        case "deathSpread": deathSpread = v; case "deathDecay": deathDecay = v; case "deathLinger": deathLinger = v
        case "wander": wander = v; case "shotBias": shotBias = v
        case "hitDirMix": hitDirMix = v; case "hitFlinch": hitFlinch = v; case "hitFlash": hitFlash = v
        case "stray": stray = v; case "strayDist": strayDist = v
        case "absorbRange": absorbRange = v; case "absorbRate": absorbRate = v; case "destroyFraction": destroyFraction = v; case "moteSpeed": moteSpeed = v
        case "hitKnock": hitKnock = v; case "moteLife": moteLife = v; case "fireRate": fireRate = v; case "enemySpeedMul": enemySpeedMul = v
        case "bloomStrength": bloomStrength = v; case "exposure": exposure = v; case "vignette": vignette = v
        case "bloom": bloomOn = v != 0; case "dotOverride": dotOverride = Int(v)
        case "resolutionScale": resolutionScale = v; case "palette": palette = Int(v); case "accent": accent = v != 0
        case "method": method = max(0, min(Int(v), 2)); case "cpuThreads": cpuThreads = Int(v)
        case "springK": springK = v; case "springD": springD = v
        default: return false
        }
        return true
    }
}
