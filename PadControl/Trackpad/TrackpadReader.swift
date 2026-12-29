import Foundation
import Synchronization

/// Streams touch frames from the built-in trackpad to the main actor.
@MainActor
final class TrackpadReader {
    enum StartError: Error {
        case frameworkUnavailable
        case trackpadNotFound
        case deviceFailed(Int32)
    }

    private struct Connection {
        let api: MultitouchAPI
        let trackpad: BuiltInTrackpad
    }

    /// Finding the trackpad takes longer than starting it, so the result is kept.
    private var connection: Connection?
    private var isRunning = false

    /// False when the private framework or the trackpad is missing.
    var isAvailable: Bool {
        (try? connect()) != nil
    }

    func start(onFrame: @escaping @MainActor (TouchFrame) -> Void) throws(StartError) {
        guard !isRunning else { return }
        let connection = try connect()
        let device = connection.trackpad.device

        frameHandler.withLock { $0 = onFrame }
        frameFilter.withLock { $0 = FrameFilter() }
        connection.api.registerCallback(device, receiveFrame)
        let status = connection.api.start(device, 0)
        guard status == 0 else {
            connection.api.unregisterCallback(device, receiveFrame)
            frameHandler.withLock { $0 = nil }
            disconnect()
            throw .deviceFailed(status)
        }
        isRunning = true
    }

    func stop() {
        guard isRunning, let connection else { return }
        connection.api.unregisterCallback(connection.trackpad.device, receiveFrame)
        _ = connection.api.stop(connection.trackpad.device)
        frameHandler.withLock { $0 = nil }
        isRunning = false
    }

    /// Forgets the trackpad, so the next start looks for it again.
    func disconnect() {
        stop()
        connection = nil
    }

    private func connect() throws(StartError) -> Connection {
        if let connection { return connection }
        guard let api = MultitouchAPI() else { throw .frameworkUnavailable }
        guard let trackpad = BuiltInTrackpad(api: api) else { throw .trackpadNotFound }
        let connection = Connection(api: api, trackpad: trackpad)
        self.connection = connection
        return connection
    }
}

/// The C callback cannot capture context, so the handler lives here.
private let frameHandler = Mutex<(@MainActor (TouchFrame) -> Void)?>(nil)

private let frameFilter = Mutex(FrameFilter())

/// Runs on a MultitouchSupport thread. Copies the data before leaving it.
private func receiveFrame(
    device: MultitouchAPI.Device?,
    touches: UnsafeRawPointer?,
    count: Int32,
    timestamp: Double,
    frameNumber: Int32
) -> Int32 {
    let frame = RawTouchDecoder.decode(touches, count: Int(count), timestamp: timestamp)
    guard frameFilter.withLock({ $0.passes(frame) }) else { return 0 }
    // The main queue keeps frames in order, which separate tasks would not guarantee.
    DispatchQueue.main.async {
        frameHandler.withLock { $0 }?(frame)
    }
    return 0
}
