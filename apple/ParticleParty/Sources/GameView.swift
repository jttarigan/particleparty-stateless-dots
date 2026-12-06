import SwiftUI
import MetalKit

#if os(iOS)
import UIKit

final class GameMTKView: MTKView {
    weak var controller: GameController?
    private var downPoint: CGPoint?
    private var downTime: CFTimeInterval = 0
    private var moved = false
    private var longPressTimer: Timer?
    private var consumed = false

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        let p = t.location(in: self)
        downPoint = p; downTime = CACurrentMediaTime(); moved = false; consumed = false
        controller?.pointerDown(p)
        longPressTimer?.invalidate()
        longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            guard let self = self, !self.moved, let p = self.downPoint else { return }
            self.consumed = true
            self.controller?.longPress(p)
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let d = downPoint else { return }
        let p = t.location(in: self)
        if hypot(p.x - d.x, p.y - d.y) > 12 { moved = true }
        controller?.pointerMoved(p)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { finish(touches) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { finish(touches) }
    private func finish(_ touches: Set<UITouch>) {
        longPressTimer?.invalidate(); longPressTimer = nil
        guard let t = touches.first else { return }
        let p = t.location(in: self)
        let tap = !moved && !consumed && CACurrentMediaTime() - downTime < 0.5
        controller?.pointerUp(p, wasTap: tap)
        downPoint = nil
    }
}

struct GameViewRep: UIViewRepresentable {
    let controller: GameController
    func makeUIView(context: Context) -> GameMTKView {
        let v = GameMTKView(frame: .zero, device: controller.renderer.device)
        configure(v)
        return v
    }
    func updateUIView(_ v: GameMTKView, context: Context) { controller.viewPointSize = v.bounds.size }
    private func configure(_ v: GameMTKView) {
        v.controller = controller
        v.delegate = controller
        v.colorPixelFormat = controller.renderer.colorFormat
        v.preferredFramesPerSecond = 60
        v.isMultipleTouchEnabled = false
        v.backgroundColor = .black
    }
}
#else
import AppKit

final class GameMTKView: MTKView {
    weak var controller: GameController?
    private var downPoint: CGPoint?
    private var downTime: CFTimeInterval = 0
    private var moved = false
    override var acceptsFirstResponder: Bool { true }
    override var isFlipped: Bool { true }

    private func point(_ e: NSEvent) -> CGPoint { convert(e.locationInWindow, from: nil) }
    override func mouseDown(with e: NSEvent) {
        window?.makeFirstResponder(self)
        let p = point(e); downPoint = p; downTime = CACurrentMediaTime(); moved = false
        controller?.pointerDown(p)
    }
    override func mouseDragged(with e: NSEvent) {
        let p = point(e)
        if let d = downPoint, hypot(p.x - d.x, p.y - d.y) > 8 { moved = true }
        controller?.pointerMoved(p)
    }
    override func mouseUp(with e: NSEvent) {
        let p = point(e)
        controller?.pointerUp(p, wasTap: !moved && CACurrentMediaTime() - downTime < 0.5)
        downPoint = nil
    }
    override func rightMouseDown(with e: NSEvent) { controller?.longPress(point(e)) }
    private func keyName(_ e: NSEvent) -> String? {
        switch e.keyCode {
        case 123: return "left"; case 124: return "right"; case 125: return "down"; case 126: return "up"
        default: return e.charactersIgnoringModifiers?.lowercased()
        }
    }
    override func keyDown(with e: NSEvent) { if let k = keyName(e) { controller?.keyDown(k) } }
    override func keyUp(with e: NSEvent) { if let k = keyName(e) { controller?.keyUp(k) } }
}

struct GameViewRep: NSViewRepresentable {
    let controller: GameController
    func makeNSView(context: Context) -> GameMTKView {
        let v = GameMTKView(frame: .zero, device: controller.renderer.device)
        v.controller = controller
        v.delegate = controller
        v.colorPixelFormat = controller.renderer.colorFormat
        v.preferredFramesPerSecond = 60
        v.layer?.backgroundColor = NSColor.black.cgColor
        return v
    }
    func updateNSView(_ v: GameMTKView, context: Context) { controller.viewPointSize = v.bounds.size }
}
#endif
