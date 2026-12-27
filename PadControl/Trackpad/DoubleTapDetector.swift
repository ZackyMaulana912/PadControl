/// Pairs up two quick taps. Times are in seconds.
struct DoubleTapDetector {
    private var firstTapEnd: Double?

    /// Returns true when this touch completes a double tap.
    mutating func touchLifted(startedAt start: Double, endedAt end: Double) -> Bool {
        guard end - start <= GestureTuning.tapDuration else {
            reset()
            return false
        }
        if let firstTapEnd, start - firstTapEnd <= GestureTuning.doubleTapGap {
            reset()
            return true
        }
        firstTapEnd = end
        return false
    }

    mutating func reset() {
        firstTapEnd = nil
    }
}
