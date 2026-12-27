/// What the recognizer reports after reading a frame.
enum GestureEvent: Equatable, Sendable {
    case slideBegan(EdgeZone)
    /// Positive steps go up, negative steps go down.
    case slideMoved(EdgeZone, steps: Int)
    case slideEnded
    case cornerDoubleTapped
}
