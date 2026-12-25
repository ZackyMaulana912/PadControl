/// Keeps the pointer still while a finger slides.
@MainActor
final class PointerLock {
    private(set) var isLocked = false
    private let system: PointerSystem

    init(system: PointerSystem = .live) {
        self.system = system
    }

    func lock() {
        guard !isLocked else { return }
        isLocked = true
        system.setConnected(false)
    }

    func unlock() {
        guard isLocked else { return }
        isLocked = false
        system.setConnected(true)
    }
}
