/// Decides which clicks belong to a corner tap. Times are in seconds.
struct ClickFilter {
    /// Tap to click arrives a moment after the finger lifts.
    static let grace = 0.5

    private var isTouching = false
    private var deadline = 0.0
    private var isWaitingForMouseUp = false

    mutating func touchBegan() {
        isTouching = true
    }

    mutating func touchEnded(at time: Double) {
        guard isTouching else { return }
        isTouching = false
        deadline = time + Self.grace
    }

    mutating func swallowsMouseDown(at time: Double) -> Bool {
        isWaitingForMouseUp = isTouching || time < deadline
        return isWaitingForMouseUp
    }

    /// A swallowed press also swallows its release, so apps never see half a click.
    mutating func swallowsMouseUp() -> Bool {
        defer { isWaitingForMouseUp = false }
        return isWaitingForMouseUp
    }

    func isDone(at time: Double) -> Bool {
        !isTouching && !isWaitingForMouseUp && time >= deadline
    }
}
