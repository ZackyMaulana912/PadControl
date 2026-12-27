import CoreGraphics
@testable import PadControl

extension PointerSystem {
    /// Leaves the real pointer alone.
    static let inert = PointerSystem(setConnected: { _ in }, position: { nil }, move: { _ in })
}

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

    func confirm() {
        played.append("confirm")
    }
}
