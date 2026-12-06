import SwiftUI

/// Developer overlay for the sandbox: scenes, spawn settings, every knob, logging and snapshots.
/// (The game's own HUD will be drawn in-engine; this panel is a tool, hidden by default.)
struct SandboxPanel: View {
    @EnvironmentObject var knobs: Knobs
    let controller: GameController
    @State private var lastSnapshot = ""
    @State private var tick = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                statsLine
                HStack(spacing: 4) {
                    ForEach(Array(["sandbox", "shooter", "game"].enumerated()), id: \.offset) { i, name in
                        Button(action: { knobs.mode = i }) {
                            Text(name).font(.system(size: 10)).padding(.horizontal, 6).padding(.vertical, 3)
                                .background(knobs.mode == i ? Color.white.opacity(0.35) : Color.white.opacity(0.1)).cornerRadius(5)
                        }.buttonStyle(.plain)
                    }
                    Spacer()
                    toggleRow("Pause", $knobs.paused)
                }
                HStack(spacing: 4) {
                    Text("dots:").font(.system(size: 10))
                    ForEach(Array(Knobs.methodNames.enumerated()), id: \.offset) { i, name in
                        Button(action: { knobs.method = i }) {
                            Text(name).font(.system(size: 10)).padding(.horizontal, 6).padding(.vertical, 3)
                                .background(knobs.method == i ? Color.white.opacity(0.35) : Color.white.opacity(0.1)).cornerRadius(5)
                        }.buttonStyle(.plain)
                    }
                }
                HStack(spacing: 6) {
                    button("Restart") { controller.restart() }
                    button("Clear") { controller.clear() }
                }
                HStack(spacing: 6) {
                    ForEach(Array(Game.sceneNames.enumerated()), id: \.offset) { i, name in
                        button(name) { controller.runScene(i) }
                    }
                }
                HStack(spacing: 4) {
                    Text("spawn:").font(.system(size: 10))
                    Menu {
                        ForEach(3..<Game.shapeNames.count, id: \.self) { i in Button(Game.shapeNames[i]) { knobs.selectedShape = i } }
                    } label: { Text(Game.shapeNames[knobs.selectedShape]).font(.system(size: 10)).padding(.horizontal, 6).padding(.vertical, 3).background(.white.opacity(0.15)).cornerRadius(5) }
                    .menuStyle(.button).buttonStyle(.plain)
                    Spacer()
                }
                HStack(spacing: 4) {
                    ForEach(Array(["bronze", "silver", "gold", "white"].enumerated()), id: \.offset) { i, name in
                        Button(action: { knobs.selectedTier = i }) {
                            Text(name).font(.system(size: 10)).padding(.horizontal, 6).padding(.vertical, 3)
                                .background(knobs.selectedTier == i ? Color.white.opacity(0.35) : Color.white.opacity(0.1)).cornerRadius(5)
                        }.buttonStyle(.plain)
                    }
                }
                slider("spawn scale", $knobs.spawnScale, 0.3...3)
                Group {
                    Text("Dots").font(.caption.bold())
                    slider("dot scale", $knobs.dotScale, 0.1...4)
                    slider("dot size", $knobs.dotSize, 0.01...0.2)
                    slider("intensity", $knobs.intensity, 0.2...6)
                    slider("trail", $knobs.trailScale, 0...4)
                    toggleRow("blue accents", $knobs.accent)
                }
                Group {
                    Text("Assembly").font(.caption.bold())
                    slider("scatter radius", $knobs.scatterRadius, 0...8)
                    slider("duration", $knobs.assembleDuration, 0.1...4)
                    slider("delay spread", $knobs.delaySpread, 0...2)
                    slider("swirl", $knobs.swirl, 0...2)
                }
                Group {
                    Text("Flow").font(.caption.bold())
                    slider("speed", $knobs.flowMul, 0...4)
                    slider("deviation", $knobs.deviation, 0...1)
                    slider("helix", $knobs.helixMul, 0...4)
                    slider("helix speed", $knobs.helixSpeedMul, 0...4)
                    slider("stray", $knobs.stray, 0...1)
                    slider("stray dist", $knobs.strayDist, 0...2)
                }
                Group {
                    Text("Damage / death").font(.caption.bold())
                    slider("hit radius", $knobs.hitRadius, 0.1...3)
                    slider("hit push", $knobs.hitPush, 0...3)
                    slider("along shot", $knobs.hitDirMix, 0...1)
                    slider("flinch", $knobs.hitFlinch, 0...1)
                    slider("flash", $knobs.hitFlash, 0...4)
                    slider("burst speed", $knobs.burstSpeed, 0...12)
                    slider("death spread", $knobs.deathSpread, 0...3)
                    slider("slow-down", $knobs.deathDecay, 0.2...8)
                    slider("linger", $knobs.deathLinger, 0.2...5)
                    slider("wander", $knobs.wander, 0...3)
                    slider("shot bias", $knobs.shotBias, 0...2)
                }
                Group {
                    Text("Game").font(.caption.bold())
                    slider("pull range", $knobs.absorbRange, 0.5...6)
                    slider("stray pull/s", $knobs.absorbRate, 0...40)
                    slider("destroy at", $knobs.destroyFraction, 0...0.9)
                    slider("mote speed", $knobs.moteSpeed, 2...30)
                    slider("mote life", $knobs.moteLife, 1...15)
                    slider("hit knock", $knobs.hitKnock, 1...30)
                    slider("fire rate", $knobs.fireRate, 1...20)
                    slider("enemy speed", $knobs.enemySpeedMul, 0.2...3)
                }
                Group {
                    Text("Post").font(.caption.bold())
                    slider("bloom", $knobs.bloomStrength, 0...4)
                    slider("exposure", $knobs.exposure, 0.2...4)
                    slider("vignette", $knobs.vignette, 0...1)
                    slider("resolution", $knobs.resolutionScale, 0.25...2)
                    HStack(spacing: 4) {
                        ForEach(Array(["metals", "reference gold"].enumerated()), id: \.offset) { i, name in
                            Button(action: { knobs.palette = i }) {
                                Text(name).font(.system(size: 10)).padding(.horizontal, 6).padding(.vertical, 3)
                                    .background(knobs.palette == i ? Color.white.opacity(0.35) : Color.white.opacity(0.1)).cornerRadius(5)
                            }.buttonStyle(.plain)
                        }
                    }
                }
                Group {
                    Text("Research").font(.caption.bold())
                    toggleRow("frame log (CSV)", $knobs.logging)
                    button("Snapshot PNG") { lastSnapshot = controller.snapshot()?.lastPathComponent ?? "failed" }
                    if !lastSnapshot.isEmpty { Text(lastSnapshot).font(.system(size: 9)).lineLimit(1) }
                    Text(FrameLog.logsDirectory.path).font(.system(size: 8)).lineLimit(2)
                }
            }
            .padding(8)
        }
        .font(.system(size: 11))
        .frame(width: 236, alignment: .leading)
        .clipped()
        .background(.black.opacity(0.75))
        .foregroundColor(.white)
        .cornerRadius(10)
    }

    private var statsLine: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            let s = controller.game.stats
            let i = controller.renderer.lastInfo
            Text(String(format: "%.0f fps gpu %.2f cpu %.2f ms\n%u ent %d dots t=%.0f\nscore %u ammo %u got %u motes %u hp %.0f%%",
                        controller.fps, controller.renderer.lastGpuMs, i.cpuMs, s.entityCount, i.dots, s.time, s.score, s.ammo, s.absorbed, s.motes, s.playerHp * 100))
                .font(.system(size: 9, design: .monospaced)).lineLimit(3).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func toggleRow(_ name: String, _ b: Binding<Bool>) -> some View {
        HStack(spacing: 4) {
            Text(name).font(.system(size: 10))
            Toggle("", isOn: b).labelsHidden().toggleStyle(.switch).scaleEffect(0.65).frame(width: 36, height: 20)
        }
    }
    private func button(_ name: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(name).font(.system(size: 10)).fixedSize() }
            .buttonStyle(.bordered).controlSize(.small)
    }

    private func slider(_ name: String, _ v: Binding<Float>, _ range: ClosedRange<Float>) -> some View {
        HStack(spacing: 6) {
            Text(name).font(.system(size: 10)).frame(width: 74, alignment: .leading).lineLimit(1)
            Slider(value: v, in: range)
            Text(String(format: "%.3g", v.wrappedValue)).font(.system(size: 9, design: .monospaced)).frame(width: 36, alignment: .trailing).lineLimit(1)
        }
    }
}
