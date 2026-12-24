/// Copies touches out of the memory MultitouchSupport owns, which is only valid during the callback.
/// Apple does not document this layout.
enum RawTouchDecoder {
    static let stride = 96

    enum Offset {
        static let id = 16
        static let phase = 20
        static let x = 32
        static let y = 36
    }

    static func decode(_ base: UnsafeRawPointer?, count: Int, timestamp: Double) -> TouchFrame {
        guard let base, count > 0 else {
            return TouchFrame(timestamp: timestamp, touches: [])
        }
        let touches = (0..<count).compactMap { index -> TouchPoint? in
            let raw = base + index * stride
            guard let phase = TouchPhase(rawValue: raw.load(fromByteOffset: Offset.phase, as: Int32.self)) else {
                return nil
            }
            return TouchPoint(
                id: raw.load(fromByteOffset: Offset.id, as: Int32.self),
                phase: phase,
                x: raw.load(fromByteOffset: Offset.x, as: Float.self),
                y: raw.load(fromByteOffset: Offset.y, as: Float.self)
            )
        }
        return TouchFrame(timestamp: timestamp, touches: touches)
    }
}
