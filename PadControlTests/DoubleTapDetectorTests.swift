import Testing
@testable import PadControl

struct DoubleTapDetectorTests {
    /// Feeds touches in order and returns the detector's answer for each one.
    private func results(_ touches: [(start: Double, end: Double)]) -> [Bool] {
        var detector = DoubleTapDetector()
        return touches.map { detector.touchLifted(startedAt: $0.start, endedAt: $0.end) }
    }

    @Test func twoQuickTapsMatch() {
        #expect(results([(1.0, 1.1), (1.3, 1.4)]) == [false, true])
    }

    @Test func slowSecondTapStartsOver() {
        #expect(results([(1.0, 1.1), (1.5, 1.6), (1.7, 1.8)]) == [false, false, true])
    }

    @Test func longPressIsNotATap() {
        #expect(results([(1.0, 1.1), (1.2, 1.6), (1.7, 1.8)]) == [false, false, false])
    }

    @Test func thirdTapDoesNotMatchAgain() {
        #expect(results([(1.0, 1.1), (1.2, 1.3), (1.4, 1.5)]) == [false, true, false])
    }
}
