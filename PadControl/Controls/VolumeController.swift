/// Volume of the default output device.
@MainActor
struct VolumeController: LevelControl {
    func read() -> Float? {
        AudioOutput.current()?.volume
    }

    func step(up: Bool) {
        guard let output = AudioOutput.current(), let current = output.volume else { return }
        let level = LevelStep(from: current, steps: up ? 1 : -1).level
        output.setVolume(level)
        output.setMuted(level == 0)
    }
}
