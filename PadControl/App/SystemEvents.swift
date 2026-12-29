import AppKit

/// Reports when the Mac sleeps, wakes, or hands the screen to another user.
@MainActor
final class SystemEvents {
    var onInterrupt: (() -> Void)?
    var onResume: (() -> Void)?

    init() {
        let center = NSWorkspace.shared.notificationCenter
        for name in [
            NSWorkspace.willSleepNotification,
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification,
        ] {
            center.addObserver(self, selector: #selector(interrupted), name: name, object: nil)
        }
        // Plugging in a display moves the pointer, so a slide in progress has to end.
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(interrupted),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            center.addObserver(self, selector: #selector(resumed), name: name, object: nil)
        }
    }

    @objc private func interrupted() {
        onInterrupt?()
    }

    @objc private func resumed() {
        onResume?()
    }
}
