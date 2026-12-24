/// One finger. Coordinates run from 0 to 1 with (0,0) at the bottom left.
struct TouchPoint: Equatable, Sendable {
    let id: Int32
    let phase: TouchPhase
    let x: Float
    let y: Float
}
