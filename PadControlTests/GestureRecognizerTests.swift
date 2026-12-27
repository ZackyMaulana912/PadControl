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

    private var twoFingers: TouchFrame {
        TouchFrame(timestamp: 0, touches: [
            TouchPoint(id: 1, phase: .touching, x: 0.05, y: 0.3),
            TouchPoint(id: 2, phase: .touching, x: 0.3, y: 0.3),
        ])
    }

    @Test func secondFingerEndsTheSlide() {
        #expect(events([frame(0.05, 0.3), frame(0.05, 0.34), twoFingers]) == [.slideBegan(.left), .slideEnded])
    }

    @Test func remainingFingerDoesNotStartASlide() {
        #expect(events([twoFingers, frame(0.05, 0.3), frame(0.05, 0.6)]).isEmpty)
    }

    @Test func slideWorksAgainAfterAllFingersLift() {
        #expect(events([twoFingers, lifted(), frame(0.05, 0.3), frame(0.05, 0.34)]) == [.slideBegan(.left)])
    }

    @Test func doubleTapInTheCorner() {
        let result = events([
            frame(0.9, 0.9, at: 1.0), lifted(at: 1.1),
            frame(0.9, 0.9, at: 1.2, id: 2), lifted(at: 1.3),
        ])
        #expect(result == [
            .cornerTouchBegan, .cornerTouchEnded,
            .cornerTouchBegan, .cornerTouchEnded, .cornerDoubleTapped,
        ])
    }

    @Test func doubleTapElsewhereIsIgnored() {
        let result = events([
            frame(0.5, 0.5, at: 1.0), lifted(at: 1.1),
            frame(0.5, 0.5, at: 1.2), lifted(at: 1.3),
        ])
        #expect(result.isEmpty)
    }

    @Test func releasingCmdBetweenTapsStartsOver() {
        var recognizer = GestureRecognizer()
        var result = recognizer.handle(frame(0.9, 0.9, at: 1.0)) + recognizer.handle(lifted(at: 1.1))
        result += recognizer.cancel()
        result += recognizer.handle(frame(0.9, 0.9, at: 1.2)) + recognizer.handle(lifted(at: 1.3))
        #expect(!result.contains(.cornerDoubleTapped))
    }

    @Test func slideFromTheCornerChangesVolume() {
        let result = events([frame(0.95, 0.95, at: 1.0), frame(0.95, 0.91, at: 1.05), frame(0.95, 0.84, at: 1.1)])
        #expect(result == [
            .cornerTouchBegan, .cornerTouchEnded,
            .slideBegan(.right), .slideMoved(.right, steps: -1),
        ])
    }

    @Test func slideBetweenTapsStartsOver() {
        let result = events([
            frame(0.95, 0.95, at: 1.0), lifted(at: 1.05),
            frame(0.95, 0.95, at: 1.1), frame(0.95, 0.91, at: 1.12), lifted(at: 1.15),
            frame(0.95, 0.95, at: 1.2), lifted(at: 1.25),
        ])
        #expect(!result.contains(.cornerDoubleTapped))
    }

    @Test func cancelEndsTheSlideOnce() {
        var recognizer = GestureRecognizer()
        _ = recognizer.handle(frame(0.05, 0.3))
        _ = recognizer.handle(frame(0.05, 0.34))
        #expect(recognizer.cancel() == [.slideEnded])
        #expect(recognizer.cancel().isEmpty)
    }
}
