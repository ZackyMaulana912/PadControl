/// Every number that shapes how gestures feel. Adjust them here.
enum GestureTuning {
    static let leftEdge: Float = 0.12
    static let rightEdge: Float = 0.88
    /// A finger that travels further than this is sliding, not tapping.
    static let slideThreshold: Float = 0.03
    static let stepSize: Float = 1.0 / 16.0
}
