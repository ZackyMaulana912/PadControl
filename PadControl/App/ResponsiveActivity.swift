import Foundation

/// Keeps macOS from slowing the app down in the background. Ends with the gesture to save power.
@MainActor
final class ResponsiveActivity {
    private var token: (any NSObjectProtocol)?

    func begin() {
        guard token == nil else { return }
        token = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Trackpad gesture"
        )
    }

    func end() {
        token.map(ProcessInfo.processInfo.endActivity)
        token = nil
    }
}
