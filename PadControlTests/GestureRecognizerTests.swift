import Testing
@testable import PadControl

struct GestureRecognizerTests {
    private func frame(_ x: Float, _ y: Float, at time: Double = 0, id: Int32 = 1) -> TouchFrame {
        TouchFrame(timestamp: time, touches: [TouchPoint(id: id, phase: .touching, x: x, y: y)])
    }

    private func lifted(at time: Double = 0) -> TouchFrame {
        TouchFrame(timestamp: time, touches: [])
    }

    private func events(_ frames: [TouchFrame]) -> [GestureEvent] {
        var recognizer = GestureRecognizer()
        return frames.flatMap { recognizer.handle($0) }
    }

    @Test func slideUpOnLeftEdge() {
        let result = events([frame(0.05, 0.3), frame(0.05, 0.34), frame(0.05, 0.41), lifted()])
        #expect(result == [.slideBegan(.left), .slideMoved(.left, steps: 1), .slideEnded])
    }

    @Test func slideDownOnRightEdge() {
        let result = events([frame(0.95, 0.6), frame(0.95, 0.56), frame(0.95, 0.43)])
        #expect(result == [.slideBegan(.right), .slideMoved(.right, steps: -2)])
    }

    @Test func smallMovementIsNotASlide() {
        #expect(events([frame(0.05, 0.3), frame(0.05, 0.32), lifted()]).isEmpty)
    }

    @Test func slideFromTheMiddleIsIgnored() {
        #expect(events([frame(0.5, 0.3), frame(0.5, 0.6), frame(0.05, 0.9)]).isEmpty)
    }

    @Test func sidewaysMovementIsIgnored() {
        #expect(events([frame(0.05, 0.3), frame(0.2, 0.31), frame(0.2, 0.7)]).isEmpty)
    }

    @Test func zoneStaysLockedWhenTheFingerDrifts() {
        let result = events([frame(0.05, 0.3), frame(0.05, 0.34), frame(0.3, 0.41)])
        #expect(result == [.slideBegan(.left), .slideMoved(.left, steps: 1)])
    }

    @Test func cancelEndsTheSlideOnce() {
        var recognizer = GestureRecognizer()
        _ = recognizer.handle(frame(0.05, 0.3))
        _ = recognizer.handle(frame(0.05, 0.34))
        #expect(recognizer.cancel() == [.slideEnded])
        #expect(recognizer.cancel().isEmpty)
    }
}
