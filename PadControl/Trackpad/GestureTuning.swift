/// Every number that shapes how gestures feel. Adjust them here.
enum GestureTuning {
    static let leftEdge: Float = 0.12
    static let rightEdge: Float = 0.88
    /// The top right corner that takes screenshots.
    static let cornerLeft: Float = 0.80
    static let cornerBottom: Float = 0.80
    /// A finger that travels further than this is sliding, not tapping.
    static let slideThreshold: Float = 0.03
    /// A finger that stays down longer than this is resting, not tapping.
    static let tapDuration = 0.2
    /// The second tap has to land this soon after the first one lifts.
    static let doubleTapGap = 0.3
    /// Motor pattern for every tap. 3 is weak, 4 is medium and 6 is strong.
    static let tapPattern: Int32 = 6
    static let stepSize: Float = 1.0 / 16.0
}
