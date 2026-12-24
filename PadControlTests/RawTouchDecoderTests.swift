import Testing
@testable import PadControl

struct RawTouchDecoderTests {
    private func withRawTouches(
        _ touches: [(id: Int32, phase: Int32, x: Float, y: Float)],
        _ body: (UnsafeRawPointer) -> Void
    ) {
        let size = RawTouchDecoder.stride * touches.count
        let memory = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 8)
        defer { memory.deallocate() }
        memory.initializeMemory(as: UInt8.self, repeating: 0, count: size)
        for (index, touch) in touches.enumerated() {
            let raw = memory + index * RawTouchDecoder.stride
            raw.storeBytes(of: touch.id, toByteOffset: RawTouchDecoder.Offset.id, as: Int32.self)
            raw.storeBytes(of: touch.phase, toByteOffset: RawTouchDecoder.Offset.phase, as: Int32.self)
            raw.storeBytes(of: touch.x, toByteOffset: RawTouchDecoder.Offset.x, as: Float.self)
            raw.storeBytes(of: touch.y, toByteOffset: RawTouchDecoder.Offset.y, as: Float.self)
        }
        body(UnsafeRawPointer(memory))
    }

    @Test func missingDataGivesEmptyFrame() {
        #expect(RawTouchDecoder.decode(nil, count: 2, timestamp: 1).touches.isEmpty)
    }

    @Test func decodesEveryTouch() {
        withRawTouches([(1, 4, 0.1, 0.9), (2, 3, 0.8, 0.2)]) { base in
            let frame = RawTouchDecoder.decode(base, count: 2, timestamp: 5)
            #expect(frame.timestamp == 5)
            #expect(frame.touches == [
                TouchPoint(id: 1, phase: .touching, x: 0.1, y: 0.9),
                TouchPoint(id: 2, phase: .makeTouch, x: 0.8, y: 0.2),
            ])
        }
    }

    @Test func skipsUnknownPhase() {
        withRawTouches([(1, 99, 0.1, 0.9)]) { base in
            #expect(RawTouchDecoder.decode(base, count: 1, timestamp: 0).touches.isEmpty)
        }
    }
}
