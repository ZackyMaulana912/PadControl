import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = SettingsStore()
    private lazy var controller = PadController(settings: settings)
    private var statusItem: StatusItemController?
    private var permissionObserver: PermissionObserver?
    private var terminationSignal: TerminationSignal?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Unit tests load the app, but must not touch the real trackpad.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }
        guard !SingleInstance.isAlreadyRunning else {
            Log.app.notice("another copy is already running")
            return NSApplication.shared.terminate(nil)
        }
        if !AccessibilityPermission.isGranted {
            AccessibilityPermission.request()
        }
        terminationSignal = TerminationSignal()
        statusItem = StatusItemController(settings: settings) { [controller] in controller.notices }
        settings.onChange = { [weak self] in self?.applySettings() }
        permissionObserver = PermissionObserver { [weak self] in self?.applySettings() }
        applySettings()
        LoginItem.setUpOnce(settings)
    }

    private func applySettings() {
        controller.refresh()
        statusItem?.refresh()
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.stop()
    }
}
