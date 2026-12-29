import AppKit

@MainActor
protocol HapticFeedback {
    /// One step of a slide.
    func step()
    /// The level reached 0 or 100 percent.
    func limit()
    /// A screenshot was triggered.
    func confirm()
}

/// Taps the trackpad. macOS only plays it while a finger rests on the surface.
@MainActor
struct HapticEngine: HapticFeedback {
    let isOn: () -> Bool

    func step() {
        perform(.alignment)
    }

    func limit() {
        perform(.levelChange)
    }

    func confirm() {
        perform(.levelChange)
    }

    private func perform(_ pattern: NSHapticFeedbackManager.FeedbackPattern) {
        guard isOn() else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
    }
}
