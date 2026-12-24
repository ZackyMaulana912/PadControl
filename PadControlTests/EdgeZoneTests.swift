import Testing
@testable import PadControl

struct EdgeZoneTests {
    @Test(arguments: [Float(0), 0.05, 0.119])
    func leftEdge(x: Float) {
        #expect(EdgeZone(x: x) == .left)
    }

    @Test(arguments: [Float(0.881), 0.95, 1])
    func rightEdge(x: Float) {
        #expect(EdgeZone(x: x) == .right)
    }

    @Test(arguments: [Float(0.12), 0.5, 0.88])
    func middleIsNotAnEdge(x: Float) {
        #expect(EdgeZone(x: x) == nil)
    }
}
