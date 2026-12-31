import CoreGraphics

/// Brightness of the built-in display, through the private DisplayServices framework.
@MainActor
struct BrightnessController: LevelControl {
    private typealias Get = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32

    private let get: Get?

    init() {
        let library = DynamicLibrary(path: "/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices")
        get = library?.function("DisplayServicesGetBrightness", as: Get.self)
    }

    func read() -> Float? {
        guard let get, let display = BuiltInDisplay.find() else { return nil }
        var level: Float = 0
        return get(display, &level) == 0 ? level : nil
    }

    func step(up: Bool) {
        MediaKeyboard.press(up ? .brightnessUp : .brightnessDown)
    }
}
