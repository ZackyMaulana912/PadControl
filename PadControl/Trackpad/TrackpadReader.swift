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

    private var api: MultitouchAPI?
    private var trackpad: BuiltInTrackpad?

    /// False when the private framework or the trackpad is missing.
    var isAvailable: Bool {
        trackpad != nil || MultitouchAPI().flatMap(BuiltInTrackpad.init) != nil
    }

    func start(onFrame: @escaping @MainActor (TouchFrame) -> Void) throws(StartError) {
        guard trackpad == nil else { return }
        guard let api = MultitouchAPI() else { throw .frameworkUnavailable }
        guard let trackpad = BuiltInTrackpad(api: api) else { throw .trackpadNotFound }

        frameHandler.withLock { $0 = onFrame }
        api.registerCallback(trackpad.device, receiveFrame)
        let status = api.start(trackpad.device, 0)
        guard status == 0 else {
            api.unregisterCallback(trackpad.device, receiveFrame)
            frameHandler.withLock { $0 = nil }
            throw .deviceFailed(status)
        }
        self.api = api
        self.trackpad = trackpad
    }

    func stop() {
        guard let api, let trackpad else { return }
        api.unregisterCallback(trackpad.device, receiveFrame)
        _ = api.stop(trackpad.device)
        frameHandler.withLock { $0 = nil }
        self.api = nil
        self.trackpad = nil
    }
}

/// The C callback cannot capture context, so the handler lives here.
private let frameHandler = Mutex<(@MainActor (TouchFrame) -> Void)?>(nil)

/// Runs on a MultitouchSupport thread. Copies the data before leaving it.
private func receiveFrame(
    device: MultitouchAPI.Device?,
    touches: UnsafeRawPointer?,
    count: Int32,
    timestamp: Double,
    frameNumber: Int32
) -> Int32 {
    let frame = RawTouchDecoder.decode(touches, count: Int(count), timestamp: timestamp)
    // The main queue keeps frames in order, which separate tasks would not guarantee.
    DispatchQueue.main.async {
        frameHandler.withLock { $0 }?(frame)
    }
    return 0
}
