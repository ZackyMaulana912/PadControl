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

    /// Nil when the volume cannot be changed, as with many HDMI displays.
    var volume: Float? {
        guard isSettable(kAudioHardwareServiceDeviceProperty_VirtualMainVolume) else { return nil }
        return value(kAudioHardwareServiceDeviceProperty_VirtualMainVolume, scope: kAudioObjectPropertyScopeOutput, initial: 0)
    }

    private func isSettable(_ selector: AudioObjectPropertySelector) -> Bool {
        var address = Self.address(selector, kAudioObjectPropertyScopeOutput)
        var isSettable: DarwinBoolean = false
        let status = AudioObjectIsPropertySettable(id, &address, &isSettable)
        return status == noErr && isSettable.boolValue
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
