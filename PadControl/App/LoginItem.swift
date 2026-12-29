import ServiceManagement

/// Opens PadControl after the Mac restarts or the user logs in.
@MainActor
enum LoginItem {
    static var isOn: Bool {
        SMAppService.mainApp.status == .enabled
    }

    /// Turns it on once for an installed copy. After that the user's choice stays.
    static func setUpOnce(_ settings: SettingsStore) {
        let isInstalled = Bundle.main.bundlePath.hasPrefix("/Applications/")
        guard isInstalled, settings.claimLoginSetup() else { return }
        set(true)
    }

    static func set(_ isOn: Bool) {
        do {
            if isOn {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            Log.app.error("could not change the login item: \(error.localizedDescription, privacy: .public)")
        }
    }
}
