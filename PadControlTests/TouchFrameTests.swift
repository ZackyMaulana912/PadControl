import Testing
@testable import PadControl

struct TouchFrameTests {
    private func touch(_ id: Int32, _ phase: TouchPhase) -> TouchPoint {
        TouchPoint(id: id, phase: phase, x: 0.5, y: 0.5)
    }

    @Test func emptyFrameHasNoSingleTouch() {
        #expect(TouchFrame(timestamp: 0, touches: []).singleTouch == nil)
    }

    @Test func oneFingerIsSingleTouch() {
        let finger = touch(1, .touching)
        #expect(TouchFrame(timestamp: 0, touches: [finger]).singleTouch == finger)
    }

    @Test func twoFingersAreIgnored() {
        let frame = TouchFrame(timestamp: 0, touches: [touch(1, .touching), touch(2, .touching)])
        #expect(frame.singleTouch == nil)
    }

    @Test func hoveringFingerDoesNotCount() {
        let finger = touch(1, .touching)
        let frame = TouchFrame(timestamp: 0, touches: [finger, touch(2, .hoverInRange)])
        #expect(frame.singleTouch == finger)
    }
}
