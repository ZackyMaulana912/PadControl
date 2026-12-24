import AppKit

/// Taps the trackpad. macOS only plays it while a finger rests on the surface.
@MainActor
struct HapticEngine {
    func step() {
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }
}
