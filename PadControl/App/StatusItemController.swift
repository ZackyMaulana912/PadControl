import AppKit

/// The menu bar icon and its menu. The menu is built when it opens, so nothing runs in between.
@MainActor
final class StatusItemController: NSObject, NSMenuDelegate {
    private let settings: SettingsStore
    private let settingsWindow: SettingsWindowController
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    init(settings: SettingsStore) {
        self.settings = settings
        settingsWindow = SettingsWindowController(settings: settings)
        super.init()
        let icon = NSImage(named: "MenuBarIcon")
        icon?.isTemplate = true
        item.button?.image = icon
        item.button?.setAccessibilityLabel("PadControl")
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
    }

    func refresh() {
        item.button?.appearsDisabled = !settings.isEnabled
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let toggle = add("Enable Gestures", #selector(toggleEnabled), to: menu)
        toggle.state = settings.isEnabled ? .on : .off
        _ = add("Settings...", #selector(openSettings), key: ",", to: menu)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit PadControl", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    @objc private func toggleEnabled() {
        settings.isEnabled.toggle()
    }

    @objc private func openSettings() {
        settingsWindow.show()
    }

    private func add(_ title: String, _ action: Selector, key: String = "", to menu: NSMenu) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }
}
