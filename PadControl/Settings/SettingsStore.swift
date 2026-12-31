import Foundation
import Observation

/// The user's choices, saved in UserDefaults.
@MainActor
@Observable
final class SettingsStore {
    private enum Key {
        static let isEnabled = "isEnabled"
        static let modifierKey = "modifierKey"
        static let screenshotTarget = "screenshotTarget"
        static let isHapticOn = "isHapticOn"
        static let didSetUpLogin = "didSetUpLogin"
    }

    @ObservationIgnored private let defaults: UserDefaults
    /// Called after any setting changes.
    @ObservationIgnored var onChange: (() -> Void)?

    var isEnabled: Bool { didSet { save(isEnabled, Key.isEnabled) } }
    var modifierKey: ModifierKey { didSet { save(modifierKey.rawValue, Key.modifierKey) } }
    var screenshotTarget: ScreenshotTarget { didSet { save(screenshotTarget.rawValue, Key.screenshotTarget) } }
    var isHapticOn: Bool { didSet { save(isHapticOn, Key.isHapticOn) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        modifierKey = defaults.string(forKey: Key.modifierKey).flatMap(ModifierKey.init) ?? .either
        screenshotTarget = defaults.string(forKey: Key.screenshotTarget).flatMap(ScreenshotTarget.init) ?? .clipboard
        isHapticOn = defaults.object(forKey: Key.isHapticOn) as? Bool ?? true
    }

    /// Returns true only the first time it is called.
    func claimLoginSetup() -> Bool {
        guard !defaults.bool(forKey: Key.didSetUpLogin) else { return false }
        defaults.set(true, forKey: Key.didSetUpLogin)
        return true
    }

    private func save(_ value: Any, _ key: String) {
        defaults.set(value, forKey: key)
        onChange?()
    }
}
