import CoreGraphics
@testable import PadControl

extension PointerSystem {
    /// Leaves the real pointer alone.
    static let inert = PointerSystem(setConnected: { _ in }, position: { nil }, move: { _ in })
}

@MainActor
final class FakeLevel: LevelControl {
    var level: Float?
    private(set) var steps: [Int] = []

    init(_ level: Float?) {
        self.level = level
    }

    func read() -> Float? {
        level
    }

    func step(up: Bool) {
        steps.append(up ? 1 : -1)
        level = level.map { LevelStep(from: $0, steps: up ? 1 : -1).level }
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
