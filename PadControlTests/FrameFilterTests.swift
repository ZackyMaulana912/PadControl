import Testing
@testable import PadControl

struct FrameFilterTests {
    private let empty = TouchFrame(timestamp: 0, touches: [])

    private func finger(_ phase: TouchPhase) -> TouchFrame {
        TouchFrame(timestamp: 0, touches: [TouchPoint(id: 1, phase: phase, x: 0.5, y: 0.5)])
    }

    private func passed(_ frames: [TouchFrame]) -> [Bool] {
        var filter = FrameFilter()
        return frames.map { filter.passes($0) }
    }

    @Test func onlyTheFirstEmptyFramePasses() {
        #expect(passed([empty, finger(.touching), empty, empty]) == [false, true, true, false])
    }

    @Test func hoveringCountsAsEmpty() {
        #expect(passed([finger(.touching), finger(.lingerInRange), empty]) == [true, true, false])
    }
}
