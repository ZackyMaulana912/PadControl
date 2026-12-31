/// Something with a level between 0 and 1.
@MainActor
protocol LevelControl {
    /// Nil when there is nothing to control right now.
    func read() -> Float?
    /// Moves the level by one sixteenth.
    func step(up: Bool)
}
