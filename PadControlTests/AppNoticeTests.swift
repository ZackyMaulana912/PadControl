import Testing
@testable import PadControl

struct AppNoticeTests {
    @Test func quietWhenEverythingWorks() {
        let notices = AppNotice.current(hasPermission: true, hasTrackpad: true, hasBrightness: true, hasVolume: true)
        #expect(notices.isEmpty)
    }

    @Test func listsEveryProblem() {
        let notices = AppNotice.current(hasPermission: false, hasTrackpad: false, hasBrightness: false, hasVolume: false)
        #expect(notices == [.needsAccessibility, .trackpadUnavailable, .brightnessUnavailable, .volumeUnavailable])
    }
}
