import Testing
@testable import PadControl

struct LevelStepTests {
    @Test func movesOneStep() {
        #expect(LevelStep(from: 0.5, steps: 1).level == 0.5625)
        #expect(LevelStep(from: 0.5, steps: -1).level == 0.4375)
    }

    @Test func snapsToTheNearestStep() {
        #expect(LevelStep(from: 0.51, steps: 1).level == 0.5625)
    }

    @Test func stopsAtBothEnds() {
        let top = LevelStep(from: 0.95, steps: 4)
        #expect(top.level == 1)
        #expect(top.isAtLimit)

        let bottom = LevelStep(from: 0.1, steps: -9)
        #expect(bottom.level == 0)
        #expect(bottom.isAtLimit)
    }

    @Test func middleIsNotALimit() {
        #expect(!LevelStep(from: 0.5, steps: 1).isAtLimit)
    }
}
