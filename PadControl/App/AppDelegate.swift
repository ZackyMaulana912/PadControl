import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = PadController()
    private var statusItem: StatusItemController?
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
        if !AccessibilityPermission.isGranted {
            AccessibilityPermission.request()
        }
        terminationSignal = TerminationSignal()
        statusItem = StatusItemController()
        controller.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.stop()
    }
}
