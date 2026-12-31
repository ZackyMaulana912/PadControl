/// Volume of the default output device.
@MainActor
struct VolumeController: LevelControl {
    func read() -> Float? {
        AudioOutput.current()?.volume
    }

    func step(up: Bool) {
        MediaKeyboard.press(up ? .volumeUp : .volumeDown)
    }
}
