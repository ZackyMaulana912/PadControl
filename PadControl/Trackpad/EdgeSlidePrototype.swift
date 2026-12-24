/// Stage 1 check: vibrates once per step while one finger slides along an edge.
@MainActor
final class EdgeSlidePrototype {
    private struct Slide {
        let touchID: Int32
        let zone: EdgeZone?
        var anchorY: Float
    }

    private let haptic = HapticEngine()
    private var slide: Slide?

    func handle(_ frame: TouchFrame) {
        guard let touch = frame.singleTouch else {
            slide = nil
            return
        }
        guard var current = slide, current.touchID == touch.id else {
            // The zone comes from where the finger lands and stays fixed until it lifts.
            slide = Slide(touchID: touch.id, zone: EdgeZone(x: touch.x), anchorY: touch.y)
            return
        }
        guard let zone = current.zone else { return }

        let steps = ((touch.y - current.anchorY) / GestureTuning.stepSize).rounded(.towardZero)
        guard steps != 0 else { return }
        current.anchorY += steps * GestureTuning.stepSize
        slide = current
        haptic.step()
        Log.haptic.debug("step \(steps > 0 ? "up" : "down", privacy: .public) on \(String(describing: zone), privacy: .public) edge")
    }
}
