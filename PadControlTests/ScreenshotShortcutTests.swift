import Testing
@testable import PadControl

struct ScreenshotShortcutTests {
    @Test func missingEntryMeansOn() {
        #expect(ScreenshotShortcut.isOn(for: .clipboard, in: [:]))
    }

    @Test func eachTargetHasItsOwnShortcut() {
        let hotKeys: [String: Any] = ["29": ["enabled": false], "28": ["enabled": true]]
        #expect(!ScreenshotShortcut.isOn(for: .clipboard, in: hotKeys))
        #expect(ScreenshotShortcut.isOn(for: .file, in: hotKeys))
    }
}
