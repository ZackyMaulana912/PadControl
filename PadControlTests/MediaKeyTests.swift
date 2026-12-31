import Testing
@testable import PadControl

struct MediaKeyTests {
    @Test func pressAndReleaseDiffer() {
        #expect(MediaKey.volumeDown.eventData(isDown: true) == 0x10A00)
        #expect(MediaKey.volumeDown.eventData(isDown: false) == 0x10B00)
    }

    @Test func eachKeyHasItsOwnCode() {
        #expect(MediaKey.volumeUp.eventData(isDown: true) == 0x00A00)
        #expect(MediaKey.brightnessUp.eventData(isDown: true) == 0x20A00)
        #expect(MediaKey.brightnessDown.eventData(isDown: true) == 0x30A00)
    }

    @Test func flagsLeaveCmdOut() {
        #expect(MediaKey.brightnessUp.eventFlags(isDown: true) & 0x100000 == 0)
    }
}
