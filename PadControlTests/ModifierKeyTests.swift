import Testing
@testable import PadControl

struct ModifierKeyTests {
    private let left: UInt = 0x100008
    private let right: UInt = 0x100010
    private let shift: UInt = 0x20002

    @Test func rightOnlyReactsToTheRightKey() {
        #expect(ModifierKey.right.isHeld(in: right))
        #expect(!ModifierKey.right.isHeld(in: left))
    }

    @Test func leftOnlyReactsToTheLeftKey() {
        #expect(ModifierKey.left.isHeld(in: left))
        #expect(!ModifierKey.left.isHeld(in: right))
    }

    @Test func eitherReactsToBothKeys() {
        #expect(ModifierKey.either.isHeld(in: left))
        #expect(ModifierKey.either.isHeld(in: right))
        #expect(!ModifierKey.either.isHeld(in: 0))
    }

    @Test func otherModifiersTurnItOff() {
        #expect(!ModifierKey.right.isHeld(in: right | shift))
    }
}
