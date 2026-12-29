import Testing
@testable import PadControl

@MainActor
struct ModifierMonitorTests {
    @Test func reportsEachChangeOnce() {
        var changes: [Bool] = []
        let monitor = ModifierMonitor()
        monitor.start { changes.append($0) }
        monitor.update(flags: 0x100010)
        monitor.update(flags: 0x100010)
        monitor.reset()
        monitor.reset()
        #expect(changes == [true, false])
        monitor.stop()
    }

    @Test func missedReleaseIsNoticed() {
        var changes: [Bool] = []
        let monitor = ModifierMonitor()
        monitor.start { changes.append($0) }
        monitor.update(flags: 0x100010)
        monitor.resetIfReleased(isCommandDown: true)
        #expect(monitor.isHeld)
        monitor.resetIfReleased(isCommandDown: false)
        #expect(changes == [true, false])
        monitor.stop()
    }

    @Test func stopReleasesTheKey() {
        var changes: [Bool] = []
        let monitor = ModifierMonitor()
        monitor.start { changes.append($0) }
        monitor.update(flags: 0x100010)
        monitor.stop()
        #expect(changes == [true, false])
        #expect(!monitor.isHeld)
    }
}
