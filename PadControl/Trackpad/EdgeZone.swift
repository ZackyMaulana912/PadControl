/// The trackpad edges that react to a slide.
enum EdgeZone: Equatable, Sendable {
    case left
    case right

    init?(x: Float) {
        if x < GestureTuning.leftEdge {
            self = .left
        } else if x > GestureTuning.rightEdge {
            self = .right
        } else {
            return nil
        }
    }
}
