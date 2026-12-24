/// All fingers reported by the trackpad at one moment.
struct TouchFrame: Equatable, Sendable {
    let timestamp: Double
    let touches: [TouchPoint]

    var touchesOnSurface: [TouchPoint] {
        touches.filter(\.phase.isOnSurface)
    }

    /// The finger on the surface, or nil when there are none or more than one.
    var singleTouch: TouchPoint? {
        let active = touchesOnSurface
        return active.count == 1 ? active[0] : nil
    }
}
