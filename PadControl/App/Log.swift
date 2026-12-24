import os

/// Touch data only goes to the debug level, which macOS does not write to disk by default.
enum Log {
    private static let subsystem = "com.zackymaulana.padcontrol"

    static let app = Logger(subsystem: subsystem, category: "app")
    static let trackpad = Logger(subsystem: subsystem, category: "trackpad")
    static let haptic = Logger(subsystem: subsystem, category: "haptic")
}
