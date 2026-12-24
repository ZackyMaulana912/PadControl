/// Contact states reported by MultitouchSupport.
enum TouchPhase: Int32, Sendable {
    case notTracking = 0
    case startInRange = 1
    case hoverInRange = 2
    case makeTouch = 3
    case touching = 4
    case breakTouch = 5
    case lingerInRange = 6
    case outOfRange = 7

    /// True only while the finger rests on the surface.
    var isOnSurface: Bool {
        self == .makeTouch || self == .touching
    }
}
