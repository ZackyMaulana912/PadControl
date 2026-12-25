import CoreGraphics
import Testing
@testable import PadControl

@MainActor
struct PointerLockTests {
    private final class Recorder {
        var connected: [Bool] = []
        var position = CGPoint(x: 100, y: 100)
        var moves: [CGPoint] = []
    }

    private let recorder = Recorder()

    private func makeLock() -> PointerLock {
        PointerLock(system: PointerSystem(
            setConnected: { [recorder] in recorder.connected.append($0) },
            position: { [recorder] in recorder.position },
            move: { [recorder] in recorder.moves.append($0) }
        ))
    }

    @Test func locksOnce() {
        let lock = makeLock()
        lock.lock()
        lock.lock()
        #expect(lock.isLocked)
        #expect(recorder.connected == [false])
    }

    @Test func unlockReconnectsThePointer() {
        let lock = makeLock()
        lock.lock()
        lock.unlock()
        lock.unlock()
        #expect(!lock.isLocked)
        #expect(recorder.connected == [false, true])
    }

    @Test func unlockWithoutLockDoesNothing() {
        makeLock().unlock()
        #expect(recorder.connected.isEmpty)
    }
}
