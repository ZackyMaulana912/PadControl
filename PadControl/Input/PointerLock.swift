import CoreGraphics

/// Keeps the pointer still while a finger slides.
@MainActor
final class PointerLock {
    private(set) var isLocked = false
    private let system: PointerSystem
    private var anchor: CGPoint?

    init(system: PointerSystem = .live) {
        self.system = system
    }

    func lock() {
        guard !isLocked else { return }
        isLocked = true
        anchor = system.position()
        system.setConnected(false)
    }

    /// Apple only documents the disconnect for the foreground app, and PadControl runs in the background.
    /// Call this on every frame to undo any movement that still gets through.
    func hold() {
        guard isLocked, let anchor, let position = system.position() else { return }
        guard abs(position.x - anchor.x) > 0.5 || abs(position.y - anchor.y) > 0.5 else { return }
        system.move(anchor)
    }

    func unlock() {
        guard isLocked else { return }
        isLocked = false
        anchor = nil
        system.setConnected(true)
    }
}
