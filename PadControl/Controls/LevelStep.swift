/// The result of moving a level between 0 and 1 by whole steps.
struct LevelStep: Equatable {
    static let count: Float = 16

    let level: Float
    let isAtLimit: Bool
    /// How many steps the level really moved. Smaller than asked near a limit.
    let distance: Int

    init(from current: Float, steps: Int) {
        let start = (current * Self.count).rounded()
        let target = start + Float(steps)
        let clamped = min(max(target, 0), Self.count)
        distance = Int(abs(clamped - start))
        level = clamped / Self.count
        isAtLimit = clamped == 0 || clamped == Self.count
    }
}
