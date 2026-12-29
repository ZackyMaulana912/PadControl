import Foundation

/// Reports when an app gains or loses Accessibility permission, without polling.
@MainActor
final class PermissionObserver: NSObject {
    private let onChange: () -> Void

    init(onChange: @escaping () -> Void) {
        self.onChange = onChange
        super.init()
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(changed),
            name: Notification.Name("com.apple.accessibility.api"),
            object: nil
        )
    }

    /// The new state is readable a moment after the notification arrives.
    @objc private func changed() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [onChange] in onChange() }
    }
}
