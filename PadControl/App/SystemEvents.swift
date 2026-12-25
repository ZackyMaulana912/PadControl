import AppKit

/// Reports when the Mac sleeps or another user takes over the screen.
@MainActor
final class SystemEvents {
    var onInterrupt: (() -> Void)?

    init() {
        let center = NSWorkspace.shared.notificationCenter
        for name in [
            NSWorkspace.willSleepNotification,
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification,
        ] {
            center.addObserver(self, selector: #selector(interrupted), name: name, object: nil)
        }
    }

    @objc private func interrupted() {
        onInterrupt?()
    }
}
