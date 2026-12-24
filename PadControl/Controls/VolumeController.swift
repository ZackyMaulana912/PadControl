/// Volume of the default output device.
@MainActor
struct VolumeController: LevelControl {
    func read() -> Float? {
        AudioOutput.current()?.volume
    }

    func write(_ level: Float) {
        AudioOutput.current()?.setVolume(level)
    }
}
