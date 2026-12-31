/// The brightness and volume keys at the top of the keyboard.
enum MediaKey: Int, Sendable {
    case volumeUp = 0
    case volumeDown = 1
    case brightnessUp = 2
    case brightnessDown = 3

    /// Marks a system event as a media key.
    static let eventSubtype: Int16 = 8

    private func state(isDown: Bool) -> Int {
        isDown ? 0xA : 0xB
    }

    func eventData(isDown: Bool) -> Int {
        rawValue << 16 | state(isDown: isDown) << 8
    }

    func eventFlags(isDown: Bool) -> UInt {
        UInt(state(isDown: isDown) << 8)
    }
}
