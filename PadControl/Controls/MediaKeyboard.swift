import AppKit

/// Presses media keys, so macOS changes the level and shows its own indicator.
@MainActor
enum MediaKeyboard {
    static func press(_ key: MediaKey) {
        for isDown in [true, false] {
            let event = NSEvent.otherEvent(
                with: .systemDefined,
                location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: key.eventFlags(isDown: isDown)),
                timestamp: 0,
                windowNumber: 0,
                context: nil,
                subtype: MediaKey.eventSubtype,
                data1: key.eventData(isDown: isDown),
                data2: -1
            )
            event?.cgEvent?.post(tap: .cghidEventTap)
        }
    }
}
