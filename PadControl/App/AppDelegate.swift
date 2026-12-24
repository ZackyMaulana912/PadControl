import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let reader = TrackpadReader()
    private let touchLogger = TouchLogger()
    private let prototype = EdgeSlidePrototype()

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            try reader.start { [touchLogger, prototype] frame in
                touchLogger.log(frame)
                prototype.handle(frame)
            }
            Log.app.notice("trackpad reader started")
        } catch {
            Log.app.error("trackpad reader failed: \(String(describing: error), privacy: .public)")
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        reader.stop()
    }
}
