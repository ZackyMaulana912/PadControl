/// Connects the modifier key, the trackpad and the gestures.
/// The trackpad is only read while the key is held, so the app does no work the rest of the time.
@MainActor
final class PadController {
    private let settings: SettingsStore
    private let modifier = ModifierMonitor()
    private let reader = TrackpadReader()
    private let actuator = TrackpadActuator()
    private let activity = ResponsiveActivity()
    private let systemEvents = SystemEvents()
    private let clickBlocker = ClickBlocker()
    private let brightness = BrightnessController()
    private let volume = VolumeController()
    private lazy var session = GestureSession(
        brightness: brightness,
        volume: volume,
        haptic: HapticEngine(isOn: { [settings] in settings.isHapticOn }, actuator: actuator),
        pointer: PointerLock(),
        onCornerTouch: { [clickBlocker] isTouching in
            isTouching ? clickBlocker.touchBegan() : clickBlocker.touchEnded()
        },
        onScreenshot: { [settings] in ScreenshotTrigger().fire(settings.screenshotTarget) }
    )

    init(settings: SettingsStore) {
        self.settings = settings
        systemEvents.onInterrupt = { [modifier] in modifier.reset() }
        systemEvents.onResume = { [modifier, reader, actuator] in
            modifier.reset()
            reader.disconnect()
            actuator.disconnect()
        }
    }

    var notices: [AppNotice] {
        AppNotice.current(
            hasPermission: AccessibilityPermission.isGranted,
            hasTrackpad: reader.isAvailable,
            hasBrightness: brightness.read() != nil,
            hasVolume: volume.read() != nil,
            hasScreenshotShortcut: ScreenshotShortcut.isOn(for: settings.screenshotTarget)
        )
    }

    /// Starts or stops listening to match the current settings.
    func refresh() {
        guard settings.isEnabled, AccessibilityPermission.isGranted else { return stop() }
        if modifier.key != settings.modifierKey {
            modifier.reset()
            modifier.key = settings.modifierKey
        }
        modifier.start { [weak self] isHeld in
            isHeld ? self?.beginReading() : self?.endReading()
        }
    }

    func stop() {
        modifier.stop()
        endReading()
    }

    private func beginReading() {
        activity.begin()
        if settings.isHapticOn { actuator.prepare() }
        do {
            try reader.start { [session, modifier] frame in
                if session.isIdle { modifier.resetIfReleased() }
                guard modifier.isHeld else { return }
                session.handle(frame)
            }
        } catch {
            Log.trackpad.error("could not read the trackpad: \(String(describing: error), privacy: .public)")
        }
    }

    private func endReading() {
        reader.stop()
        session.cancel()
        activity.end()
    }
}
