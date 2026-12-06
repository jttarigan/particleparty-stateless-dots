import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Per-frame CSV log: one header block with device, build and knob values, then one row per frame.
final class FrameLog {
    private var handle: FileHandle?
    private var buffer = ""
    private(set) var path: URL?
    private(set) var frames = 0

    static var logsDirectory: URL {
        #if os(iOS)
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        #else
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("ParticleParty")
        #endif
        let dir = base.appendingPathComponent("logs")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func start(knobs: Knobs, mode: String) {
        stop()
        let f = DateFormatter(); f.dateFormat = "yyyyMMdd-HHmmss"; f.timeZone = TimeZone(identifier: "UTC")
        let url = FrameLog.logsDirectory.appendingPathComponent("frames-\(f.string(from: Date())).csv")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        handle = try? FileHandle(forWritingTo: url)
        path = url; frames = 0
        var head = "# ParticleParty frame log, core \(PP_CORE_VERSION_STRING), utc \(ISO8601DateFormatter().string(from: Date()))\n"
        head += "# device \(Platform.deviceModel), os \(Platform.osVersion), build \(Platform.buildString), mode \(mode)\n"
        head += "# knobs " + knobs.summary.map { "\($0.0)=\($0.1)" }.joined(separator: " ") + "\n"
        head += "# power start \(Platform.powerState())\n"
        head += "frame,tick,simTime,intervalMs,cpuMs,gpuMs,entities,dots,maxDots\n"
        write(head)
    }

    func record(tick: UInt32, simTime: Float, intervalMs: Double, cpuMs: Double, gpuMs: Double, entities: Int, dots: Int, maxDots: Int) {
        guard handle != nil else { return }
        frames += 1
        write(String(format: "%d,%u,%.4f,%.3f,%.3f,%.3f,%d,%d,%d\n", frames, tick, simTime, intervalMs, cpuMs, gpuMs, entities, dots, maxDots))
        if buffer.utf8.count > 16384 { flush() }
    }

    private func write(_ s: String) { buffer += s }
    private func flush() {
        guard let h = handle, !buffer.isEmpty else { return }
        h.write(buffer.data(using: .utf8)!)
        buffer = ""
    }
    func stop() {
        if handle != nil { write("# power end \(Platform.powerState())\n") }
        flush()
        try? handle?.close()
        handle = nil
    }
    var isRunning: Bool { handle != nil }
}

enum Platform {
    static var deviceModel: String {
        var sys = utsname(); uname(&sys)
        let machine = withUnsafePointer(to: &sys.machine) { $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) } }
        #if os(macOS)
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        var model = [CChar](repeating: 0, count: max(size, 1))
        sysctlbyname("hw.model", &model, &size, nil, 0)
        return String(cString: model) + " (" + machine + ")"
        #else
        return machine
        #endif
    }
    static var osVersion: String {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        #if os(macOS)
        return "macOS \(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
        #else
        return "iOS \(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
        #endif
    }
    /// "thermal=nominal battery=0.73 unplugged lowPower=0" (iOS) or "thermal=nominal" (macOS). Safe from any thread.
    static func powerState() -> String {
        func read() -> String {
            let th = ["nominal", "fair", "serious", "critical"][min(ProcessInfo.processInfo.thermalState.rawValue, 3)]
            #if os(iOS)
            UIDevice.current.isBatteryMonitoringEnabled = true
            let b = UIDevice.current.batteryLevel
            let st = ["unknown", "unplugged", "charging", "full"][min(UIDevice.current.batteryState.rawValue, 3)]
            return "thermal=\(th) battery=\(String(format: "%.2f", b)) \(st) lowPower=\(ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 0)"
            #else
            return "thermal=\(th)"
            #endif
        }
        if Thread.isMainThread { return read() }
        return DispatchQueue.main.sync { read() }
    }
    static var buildString: String {
        let info = Bundle.main.infoDictionary
        let v = info?["CFBundleShortVersionString"] as? String ?? "?"
        let b = info?["CFBundleVersion"] as? String ?? "?"
        #if DEBUG
        return "\(v) (\(b)) debug"
        #else
        return "\(v) (\(b)) release"
        #endif
    }
}
