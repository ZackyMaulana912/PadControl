import Foundation

/// Fires once when nothing has checked in for a while. Runs only between start and stop.
@MainActor
final class Watchdog {
    private let timeout: TimeInterval
    private var lastCheckIn: TimeInterval = 0
    private var task: Task<Void, Never>?

    init(timeout: TimeInterval) {
        self.timeout = timeout
    }

    func start(onTimeout: @escaping () -> Void) {
        stop()
        checkIn()
        task = Task { [weak self, timeout] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(timeout))
                guard !Task.isCancelled, let self else { return }
                if ProcessInfo.processInfo.systemUptime - self.lastCheckIn >= timeout {
                    self.task = nil
                    onTimeout()
                    return
                }
            }
        }
    }

    func checkIn() {
        lastCheckIn = ProcessInfo.processInfo.systemUptime
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
