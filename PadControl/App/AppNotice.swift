/// A reason why some gestures do not work, shown in the menu.
enum AppNotice: Equatable {
    case needsAccessibility
    case trackpadUnavailable
    case brightnessUnavailable
    case volumeUnavailable
    case screenshotShortcutOff

    var title: String {
        switch self {
        case .needsAccessibility: "Allow Accessibility Access..."
        case .trackpadUnavailable: "Built-in trackpad not found"
        case .brightnessUnavailable: "Built-in display brightness is not available"
        case .volumeUnavailable: "This sound output has no volume control"
        case .screenshotShortcutOff: "The macOS screenshot shortcut is turned off"
        }
    }

    static func current(
        hasPermission: Bool,
        hasTrackpad: Bool,
        hasBrightness: Bool,
        hasVolume: Bool,
        hasScreenshotShortcut: Bool
    ) -> [AppNotice] {
        var notices: [AppNotice] = []
        if !hasPermission { notices.append(.needsAccessibility) }
        if !hasTrackpad { notices.append(.trackpadUnavailable) }
        if !hasBrightness { notices.append(.brightnessUnavailable) }
        if !hasVolume { notices.append(.volumeUnavailable) }
        if !hasScreenshotShortcut { notices.append(.screenshotShortcutOff) }
        return notices
    }
}
