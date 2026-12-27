import Testing
@testable import PadControl

struct ClickFilterTests {
    /// Clicks once and returns whether the press and the release were swallowed.
    private func click(_ filter: inout ClickFilter, at time: Double) -> [Bool] {
        [filter.swallowsMouseDown(at: time), filter.swallowsMouseUp()]
    }

    @Test func normalClicksPass() {
        var filter = ClickFilter()
        let result = click(&filter, at: 1)
        #expect(result == [false, false])
        #expect(filter.isDone(at: 1))
    }

    @Test func clickDuringTheTouchIsSwallowed() {
        var filter = ClickFilter()
        filter.touchBegan()
        let result = click(&filter, at: 1)
        #expect(result == [true, true])
        #expect(!filter.isDone(at: 1))
    }

    @Test func clickRightAfterTheTouchIsSwallowed() {
        var filter = ClickFilter()
        filter.touchBegan()
        filter.touchEnded(at: 1)
        let result = click(&filter, at: 1.2)
        #expect(result == [true, true])
        #expect(filter.isDone(at: 2))
    }

    @Test func waitsForTheReleaseOfASwallowedPress() {
        var filter = ClickFilter()
        filter.touchBegan()
        filter.touchEnded(at: 1)
        _ = filter.swallowsMouseDown(at: 1.2)
        #expect(!filter.isDone(at: 2))
    }

    @Test func laterClicksPass() {
        var filter = ClickFilter()
        filter.touchBegan()
        filter.touchEnded(at: 1)
        let result = click(&filter, at: 1.6)
        #expect(result == [false, false])
    }
}
