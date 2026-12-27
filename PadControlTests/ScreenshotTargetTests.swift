import Testing
@testable import PadControl

struct ScreenshotTargetTests {
    @Test func clipboardAddsControl() {
        #expect(ScreenshotTarget.clipboard.flags == [.maskCommand, .maskShift, .maskControl])
    }

    @Test func fileLeavesControlOut() {
        #expect(ScreenshotTarget.file.flags == [.maskCommand, .maskShift])
    }
}
