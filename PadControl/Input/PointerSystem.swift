import CoreGraphics

/// The system calls behind the pointer lock, kept apart so tests never freeze the real pointer.
@MainActor
struct PointerSystem {
    var setConnected: (Bool) -> Void
    var position: () -> CGPoint?
    var move: (CGPoint) -> Void

    static let live = PointerSystem(
        setConnected: { CGAssociateMouseAndMouseCursorPosition($0 ? 1 : 0) },
        position: { CGEvent(source: nil)?.location },
        move: { CGWarpMouseCursorPosition($0) }
    )
}
