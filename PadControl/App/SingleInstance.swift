import AppKit

/// Two copies would change the level twice for every step.
@MainActor
enum SingleInstance {
    static var isAlreadyRunning: Bool {
        guard let id = Bundle.main.bundleIdentifier else { return false }
        return NSRunningApplication.runningApplications(withBundleIdentifier: id)
            .contains { $0 != .current && !$0.isTerminated }
    }
}
