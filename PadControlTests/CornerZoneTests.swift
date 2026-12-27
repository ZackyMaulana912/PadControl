import Testing
@testable import PadControl

struct CornerZoneTests {
    @Test func topRightIsInside() {
        #expect(CornerZone.contains(x: 0.95, y: 0.95))
        #expect(CornerZone.contains(x: 0.81, y: 0.81))
    }

    @Test func otherCornersAreOutside() {
        #expect(!CornerZone.contains(x: 0.05, y: 0.95))
        #expect(!CornerZone.contains(x: 0.95, y: 0.05))
    }

    @Test func bordersAreOutside() {
        #expect(!CornerZone.contains(x: 0.80, y: 0.95))
        #expect(!CornerZone.contains(x: 0.95, y: 0.80))
    }
}
