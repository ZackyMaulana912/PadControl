@testable import PadControl

@MainActor
final class FakeLevel: LevelControl {
    var level: Float?
    private(set) var writes: [Float] = []

    init(_ level: Float?) {
        self.level = level
    }

    func read() -> Float? {
        level
    }

    func write(_ level: Float) {
        self.level = level
        writes.append(level)
    }
}

@MainActor
final class FakeHaptic: HapticFeedback {
    private(set) var played: [String] = []

    func step() {
        played.append("step")
    }

    func limit() {
        played.append("limit")
    }
}
