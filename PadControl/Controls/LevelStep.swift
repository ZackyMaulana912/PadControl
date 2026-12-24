/// The result of moving a level between 0 and 1 by whole steps.
struct LevelStep: Equatable {
    static let count: Float = 16

    let level: Float
    let isAtLimit: Bool

    init(from current: Float, steps: Int) {
        let target = (current * Self.count).rounded() + Float(steps)
        let clamped = min(max(target, 0), Self.count)
        level = clamped / Self.count
        isAtLimit = clamped == 0 || clamped == Self.count
    }
}
