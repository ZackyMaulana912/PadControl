import Testing
@testable import PadControl

@MainActor
struct GestureSessionTests {
    private final class Recorder {
        var cornerTouches: [Bool] = []
        var screenshots = 0
    }

    private let recorder = Recorder()
    private let haptic = FakeHaptic()
    private let pointer = PointerLock(system: .inert)

    private func makeSession(brightness: FakeLevel, volume: FakeLevel) -> GestureSession {
        GestureSession(
            brightness: brightness,
            volume: volume,
            haptic: haptic,
            pointer: pointer,
            onCornerTouch: { [recorder] in recorder.cornerTouches.append($0) },
            onScreenshot: { [recorder] in recorder.screenshots += 1 }
        )
    }

    private func slide(_ session: GestureSession, x: Float, through ys: [Float]) {
        for y in ys {
            session.handle(TouchFrame(timestamp: 0, touches: [TouchPoint(id: 1, phase: .touching, x: x, y: y)]))
        }
    }

    @Test func leftEdgeChangesBrightness() {
        let brightness = FakeLevel(0.5), volume = FakeLevel(0.5)
        slide(makeSession(brightness: brightness, volume: volume), x: 0.05, through: [0.3, 0.34, 0.41])
        #expect(brightness.level == 0.5625)
        #expect(volume.steps.isEmpty)
        #expect(haptic.played == ["step"])
    }

    @Test func rightEdgeChangesVolume() {
        let brightness = FakeLevel(0.5), volume = FakeLevel(0.5)
        slide(makeSession(brightness: brightness, volume: volume), x: 0.95, through: [0.6, 0.56, 0.49])
        #expect(volume.level == 0.4375)
        #expect(brightness.steps.isEmpty)
    }

    @Test func limitTapPlaysOnce() {
        let volume = FakeLevel(0.9375)
        slide(makeSession(brightness: FakeLevel(0.5), volume: volume), x: 0.95, through: [0.3, 0.34, 0.41, 0.48, 0.55])
        #expect(volume.level == 1)
        #expect(haptic.played == ["limit"])
    }

    @Test func fastSlideTakesEveryStep() {
        let volume = FakeLevel(0.5)
        slide(makeSession(brightness: FakeLevel(0.5), volume: volume), x: 0.95, through: [0.3, 0.34, 0.54])
        #expect(volume.steps == [1, 1, 1])
        #expect(volume.level == 0.6875)
    }

    @Test func turningBackFromTheLimitWorks() {
        let volume = FakeLevel(0.9375)
        slide(makeSession(brightness: FakeLevel(0.5), volume: volume), x: 0.95, through: [0.3, 0.34, 0.41, 0.33])
        #expect(volume.steps == [1, -1])
    }

    @Test func pushingPastTheLimitStepsOnce() {
        let volume = FakeLevel(1)
        slide(makeSession(brightness: FakeLevel(0.5), volume: volume), x: 0.95, through: [0.3, 0.34, 0.41, 0.48])
        #expect(volume.steps == [1])
        #expect(haptic.played == ["limit"])
    }

    @Test func pointerUnlocksWhenTheFingerLifts() {
        let session = makeSession(brightness: FakeLevel(0.5), volume: FakeLevel(0.5))
        slide(session, x: 0.05, through: [0.3, 0.34])
        #expect(pointer.isLocked)
        session.handle(TouchFrame(timestamp: 0, touches: []))
        #expect(!pointer.isLocked)
    }

    @Test func pointerUnlocksWhenCmdIsReleased() {
        let session = makeSession(brightness: FakeLevel(0.5), volume: FakeLevel(0.5))
        slide(session, x: 0.05, through: [0.3, 0.34])
        session.cancel()
        #expect(!pointer.isLocked)
    }

    @Test func cornerDoubleTapTakesOneScreenshot() {
        let session = makeSession(brightness: FakeLevel(0.5), volume: FakeLevel(0.5))
        let finger = TouchPoint(id: 1, phase: .touching, x: 0.9, y: 0.9)
        for (time, touches) in [(1.0, [finger]), (1.1, []), (1.2, [finger]), (1.3, [])] {
            session.handle(TouchFrame(timestamp: time, touches: touches))
        }
        #expect(recorder.screenshots == 1)
        #expect(recorder.cornerTouches == [true, false, true, false])
        #expect(haptic.played == ["confirm"])
    }

    @Test func nothingHappensWithoutADevice() {
        let volume = FakeLevel(nil)
        slide(makeSession(brightness: FakeLevel(0.5), volume: volume), x: 0.95, through: [0.3, 0.34, 0.41])
        #expect(volume.steps.isEmpty)
        #expect(haptic.played.isEmpty)
    }
}
