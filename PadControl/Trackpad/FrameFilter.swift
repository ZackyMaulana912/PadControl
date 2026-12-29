/// Lets one empty frame through after a touch, which marks the lift, and drops the rest.
struct FrameFilter: Sendable {
    private var wasEmpty = true

    mutating func passes(_ frame: TouchFrame) -> Bool {
        let isEmpty = frame.touchesOnSurface.isEmpty
        defer { wasEmpty = isEmpty }
        return !(isEmpty && wasEmpty)
    }
}
