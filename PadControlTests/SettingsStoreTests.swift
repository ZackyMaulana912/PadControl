import Foundation
import Testing
@testable import PadControl

@MainActor
struct SettingsStoreTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) throws {
        let name = "padcontrol.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test func startsWithDefaults() throws {
        try withDefaults { defaults in
            let store = SettingsStore(defaults: defaults)
            #expect(store.isEnabled)
            #expect(store.modifierKey == .right)
            #expect(store.screenshotTarget == .clipboard)
            #expect(store.isHapticOn)
        }
    }

    @Test func remembersChanges() throws {
        try withDefaults { defaults in
            let store = SettingsStore(defaults: defaults)
            store.isEnabled = false
            store.modifierKey = .either
            store.screenshotTarget = .file
            store.isHapticOn = false

            let reloaded = SettingsStore(defaults: defaults)
            #expect(!reloaded.isEnabled)
            #expect(reloaded.modifierKey == .either)
            #expect(reloaded.screenshotTarget == .file)
            #expect(!reloaded.isHapticOn)
        }
    }

    @Test func unknownValuesFallBackToDefaults() throws {
        try withDefaults { defaults in
            defaults.set("banana", forKey: "modifierKey")
            #expect(SettingsStore(defaults: defaults).modifierKey == .right)
        }
    }

    @Test func loginSetupHappensOnce() throws {
        try withDefaults { defaults in
            #expect(SettingsStore(defaults: defaults).claimLoginSetup())
            #expect(!SettingsStore(defaults: defaults).claimLoginSetup())
        }
    }

    @Test func reportsChanges() throws {
        try withDefaults { defaults in
            let store = SettingsStore(defaults: defaults)
            var changes = 0
            store.onChange = { changes += 1 }
            store.modifierKey = .left
            #expect(changes == 1)
        }
    }
}
