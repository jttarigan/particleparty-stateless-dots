import SwiftUI

@main
struct ParticlePartyApp: App {
    @StateObject private var knobs = Knobs()

    init() {
        if Bench.runIfRequested() { exit(0) }
        if Headless.runIfRequested() { exit(0) }
    }

    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(knobs)
        }
        #if os(macOS)
        .defaultSize(width: 420, height: 910)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}

struct ContentView: View {
    @EnvironmentObject var knobs: Knobs
    @State private var controller: GameController? = nil

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            if let c = controller {
                GameViewRep(controller: c).ignoresSafeArea()
                HStack(alignment: .top, spacing: 6) {
                    if knobs.showPanel { SandboxPanel(controller: c).frame(maxHeight: .infinity, alignment: .top) }
                    Button(action: { knobs.showPanel.toggle() }) {
                        Image(systemName: "slider.horizontal.3").padding(8).background(.black.opacity(0.5)).foregroundColor(.white).cornerRadius(8)
                    }.buttonStyle(.plain)
                }
                .padding(.top, 44).padding(.trailing, 8)
            } else if Bench.isRequested {
                Text("benchmark running").foregroundColor(.gray)
            } else {
                Text("Metal unavailable").foregroundColor(.white)
            }
        }
        .onAppear {
            #if os(iOS)
            UIApplication.shared.isIdleTimerDisabled = true
            if Bench.isRequested {
                DispatchQueue.global(qos: .userInteractive).async { Bench.run(); exit(0) }
                return
            }
            #endif
            if controller == nil, let c = GameController(knobs: knobs) {
                controller = c
                let launch = knobs.applyLaunchArguments()
                if let s = launch.scene { c.runScene(named: s) }
                if let secs = launch.logSeconds {
                    knobs.logging = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + secs) {
                        c.log.stop()
                        print("frame log written: \(c.log.path?.path ?? "?") frames \(c.log.frames)")
                        exit(0)
                    }
                }
            }
        }
        #if os(iOS)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        #endif
    }
}
