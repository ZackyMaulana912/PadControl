import Testing
@testable import PadControl

struct AppNoticeTests {
    private func notices(whenAllAre works: Bool) -> [AppNotice] {
        AppNotice.current(
            hasPermission: works,
            hasTrackpad: works,
            hasBrightness: works,
            hasVolume: works,
            hasScreenshotShortcut: works
        )
    }

    @Test func quietWhenEverythingWorks() {
        #expect(notices(whenAllAre: true).isEmpty)
    }

    @Test func listsEveryProblem() {
        #expect(notices(whenAllAre: false) == [
            .needsAccessibility,
            .trackpadUnavailable,
            .brightnessUnavailable,
            .volumeUnavailable,
            .screenshotShortcutOff,
        ])
    }
}
