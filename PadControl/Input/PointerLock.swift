import CoreGraphics

/// Keeps the pointer still while a finger slides.
@MainActor
final class PointerLock {
    private(set) var isLocked = false

    func lock() {
        guard !isLocked else { return }
        isLocked = true
        CGAssociateMouseAndMouseCursorPosition(0)
    }

    func unlock() {
        guard isLocked else { return }
        isLocked = false
        CGAssociateMouseAndMouseCursorPosition(1)
    }
}
