import Foundation

/// Checks whether the user turned the macOS screenshot shortcut off in System Settings.
enum ScreenshotShortcut {
    static func isOn(for target: ScreenshotTarget) -> Bool {
        let domain = "com.apple.symbolichotkeys" as CFString
        let hotKeys = CFPreferencesCopyAppValue("AppleSymbolicHotKeys" as CFString, domain) as? [String: Any]
        return isOn(for: target, in: hotKeys ?? [:])
    }

    /// macOS only lists shortcuts that were changed, so a missing entry means it is on.
    static func isOn(for target: ScreenshotTarget, in hotKeys: [String: Any]) -> Bool {
        let id = target == .file ? "28" : "29"
        let entry = hotKeys[id] as? [String: Any]
        return entry?["enabled"] as? Bool ?? true
    }
}
