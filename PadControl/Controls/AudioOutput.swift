import AudioToolbox
import CoreAudio

/// The output device macOS plays sound through. Looked up on every use, so it follows device changes.
struct AudioOutput {
    private let id: AudioObjectID

    static func current() -> AudioOutput? {
        let system = AudioOutput(id: AudioObjectID(kAudioObjectSystemObject))
        let device: AudioObjectID? = system.value(
            kAudioHardwarePropertyDefaultOutputDevice,
            scope: kAudioObjectPropertyScopeGlobal,
            initial: kAudioObjectUnknown
        )
        guard let device, device != kAudioObjectUnknown else { return nil }
        return AudioOutput(id: device)
    }

    var volume: Float? {
        value(kAudioHardwareServiceDeviceProperty_VirtualMainVolume, scope: kAudioObjectPropertyScopeOutput, initial: 0)
    }

    func setVolume(_ volume: Float) {
        set(kAudioHardwareServiceDeviceProperty_VirtualMainVolume, to: volume)
    }

    func setMuted(_ isMuted: Bool) {
        set(kAudioDevicePropertyMute, to: UInt32(isMuted ? 1 : 0))
    }

    private func set<T: BitwiseCopyable>(_ selector: AudioObjectPropertySelector, to newValue: T) {
        var address = Self.address(selector, kAudioObjectPropertyScopeOutput)
        guard AudioObjectHasProperty(id, &address) else { return }
        var value = newValue
        AudioObjectSetPropertyData(id, &address, 0, nil, UInt32(MemoryLayout<T>.size), &value)
    }

    private func value<T: BitwiseCopyable>(
        _ selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope,
        initial: T
    ) -> T? {
        var address = Self.address(selector, scope)
        guard AudioObjectHasProperty(id, &address) else { return nil }
        var value = initial
        var size = UInt32(MemoryLayout<T>.size)
        return AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr ? value : nil
    }

    private static func address(
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }
}
