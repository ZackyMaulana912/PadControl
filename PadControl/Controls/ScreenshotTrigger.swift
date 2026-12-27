import CoreGraphics

/// Presses the macOS screenshot shortcut, so PadControl never needs screen recording permission.
@MainActor
struct ScreenshotTrigger {
    private let digitThree: CGKeyCode = 20

    func fire(_ target: ScreenshotTarget) {
        let source = CGEventSource(stateID: .hidSystemState)
        for isDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: digitThree, keyDown: isDown)
            event?.flags = target.flags
            event?.post(tap: .cghidEventTap)
        }
    }
}
