import CoreGraphics

/// Where a screenshot ends up. Both use shortcuts built into macOS.
enum ScreenshotTarget: String, CaseIterable, Sendable {
    /// Cmd+Ctrl+Shift+3
    case clipboard
    /// Cmd+Shift+3
    case file

    var flags: CGEventFlags {
        switch self {
        case .clipboard: [.maskCommand, .maskShift, .maskControl]
        case .file: [.maskCommand, .maskShift]
        }
    }
}
