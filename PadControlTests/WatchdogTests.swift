import Testing
@testable import PadControl

@MainActor
struct WatchdogTests {
    @Test func firesWhenNothingChecksIn() async throws {
        var fired = 0
        let watchdog = Watchdog(timeout: 0.05)
        watchdog.start { fired += 1 }
        try await Task.sleep(for: .seconds(0.4))
        #expect(fired == 1)
    }

    @Test func staysQuietAfterStop() async throws {
        var fired = 0
        let watchdog = Watchdog(timeout: 0.05)
        watchdog.start { fired += 1 }
        watchdog.stop()
        try await Task.sleep(for: .seconds(0.2))
        #expect(fired == 0)
    }
}
