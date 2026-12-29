import AppKit
import CoreGraphics

/// Reports when the chosen Cmd key goes down or up.
@MainActor
final class ModifierMonitor {
    var key = ModifierKey.right
    private(set) var isHeld = false

    private var monitors: [Any] = []
    private var onChange: ((Bool) -> Void)?

    func start(onChange: @escaping (Bool) -> Void) {
        guard monitors.isEmpty else { return }
        self.onChange = onChange
        // The global monitor covers other apps, the local one covers our own windows.
        let global = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.update(flags: event.modifierFlags.rawValue)
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.update(flags: event.modifierFlags.rawValue)
            return event
        }
        monitors = [global, local].compactMap { $0 }
    }

    func stop() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        reset()
        onChange = nil
    }

    /// Forgets a key that may be released while nobody is listening.
    func reset() {
        update(flags: 0)
    }

    /// Password fields can hide key events, so a release may never arrive. Compares with the real keyboard state.
    func resetIfReleased(
        isCommandDown: Bool = CGEventSource.flagsState(.combinedSessionState).contains(.maskCommand)
    ) {
        if isHeld, !isCommandDown { reset() }
    }

    func update(flags: UInt) {
        let held = key.isHeld(in: flags)
        guard held != isHeld else { return }
        isHeld = held
        onChange?(held)
    }
}
