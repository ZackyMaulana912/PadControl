/// Carries out what the recognizer reports.
@MainActor
final class GestureSession {
    private let brightness: any LevelControl
    private let volume: any LevelControl
    private let haptic: any HapticFeedback
    private let pointer: PointerLock
    private let onCornerTouch: (Bool) -> Void
    private let onScreenshot: () -> Void
    private let watchdog = Watchdog(timeout: 1)

    private var recognizer = GestureRecognizer()
    /// Keeps the limit tap from repeating while the finger keeps pushing.
    private var didSignalLimit = false
    private var level: Float?

    init(
        brightness: any LevelControl,
        volume: any LevelControl,
        haptic: any HapticFeedback,
        pointer: PointerLock,
        onCornerTouch: @escaping (Bool) -> Void,
        onScreenshot: @escaping () -> Void
    ) {
        self.brightness = brightness
        self.volume = volume
        self.haptic = haptic
        self.pointer = pointer
        self.onCornerTouch = onCornerTouch
        self.onScreenshot = onScreenshot
    }

    var isIdle: Bool {
        recognizer.isIdle
    }

    func handle(_ frame: TouchFrame) {
        recognizer.handle(frame).forEach(perform)
        pointer.hold()
        watchdog.checkIn()
    }

    func cancel() {
        recognizer.cancel().forEach(perform)
    }

    private func perform(_ event: GestureEvent) {
        switch event {
        case .slideBegan:
            didSignalLimit = false
            level = nil
            pointer.lock()
            watchdog.start { [weak self] in self?.cancel() }
        case .slideMoved(let zone, let steps):
            move(zone == .left ? brightness : volume, by: steps)
        case .slideEnded:
            pointer.unlock()
            watchdog.stop()
        case .cornerTouchBegan:
            onCornerTouch(true)
        case .cornerTouchEnded:
            onCornerTouch(false)
        case .cornerDoubleTapped:
            haptic.confirm()
            onScreenshot()
        }
    }

    private func move(_ control: any LevelControl, by steps: Int) {
        // macOS applies steps a moment later, so the slide keeps its own count after the first read.
        guard let current = level ?? control.read() else { return }
        let next = LevelStep(from: current, steps: steps)
        level = next.level
        guard !(next.isAtLimit && didSignalLimit) else { return }

        for _ in 0..<max(next.distance, 1) {
            control.step(up: steps > 0)
        }
        next.isAtLimit ? haptic.limit() : haptic.step()
        didSignalLimit = next.isAtLimit
    }
}
