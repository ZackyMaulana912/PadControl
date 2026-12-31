import AppKit

@MainActor
protocol HapticFeedback {
    /// Every tap feels the same.
    func tap()
}

/// Taps the trackpad.
@MainActor
struct HapticEngine: HapticFeedback {
    let isOn: () -> Bool
    let actuator: TrackpadActuator

    func tap() {
        guard isOn() else { return }
        if !actuator.play(GestureTuning.tapPattern) {
            // Weaker, but does not depend on a private framework.
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        }
    }
}
