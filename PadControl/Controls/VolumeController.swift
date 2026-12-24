/// Volume of the default output device.
@MainActor
struct VolumeController: LevelControl {
    func read() -> Float? {
        AudioOutput.current()?.volume
    }

    func write(_ level: Float) {
        guard let output = AudioOutput.current() else { return }
        output.setVolume(level)
        output.setMuted(level == 0)
    }
}
