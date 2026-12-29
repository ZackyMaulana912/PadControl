import ServiceManagement

/// Opens PadControl after the Mac restarts or the user logs in.
@MainActor
enum LoginItem {
    static var isOn: Bool {
        SMAppService.mainApp.status == .enabled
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
