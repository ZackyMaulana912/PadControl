import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore
    @State private var opensAtLogin = LoginItem.isOn

    var body: some View {
        Form {
            Section("Gestures") {
                Toggle("Enable gestures", isOn: $settings.isEnabled)
                Picker("Hold", selection: $settings.modifierKey) {
                    Text("Either Cmd").tag(ModifierKey.either)
                    Text("Right Cmd").tag(ModifierKey.right)
                    Text("Left Cmd").tag(ModifierKey.left)
                }
                Toggle("Tap the trackpad on each step", isOn: $settings.isHapticOn)
            }
            Section("Screenshot") {
                Picker("Save to", selection: $settings.screenshotTarget) {
                    Text("Clipboard").tag(ScreenshotTarget.clipboard)
                    Text("File").tag(ScreenshotTarget.file)
                }
            }
            Section("General") {
                Toggle("Open at login", isOn: $opensAtLogin)
                    .onChange(of: opensAtLogin) { _, isOn in
                        guard isOn != LoginItem.isOn else { return }
                        LoginItem.set(isOn)
                        // macOS can refuse, so show what really happened.
                        opensAtLogin = LoginItem.isOn
                    }
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .fixedSize()
    }
}
