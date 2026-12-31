import CoreGraphics

/// Brightness of the built-in display, through the private DisplayServices framework.
@MainActor
struct BrightnessController: LevelControl {
    private typealias Get = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias Set = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private let get: Get?
    private let set: Set?

    init() {
        let library = DynamicLibrary(path: "/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices")
        get = library?.function("DisplayServicesGetBrightness", as: Get.self)
        set = library?.function("DisplayServicesSetBrightness", as: Set.self)
    }

    func read() -> Float? {
        guard let get, set != nil, let display = BuiltInDisplay.find() else { return nil }
        var level: Float = 0
        return get(display, &level) == 0 ? level : nil
    }

    func step(up: Bool) {
        guard let set, let current = read(), let display = BuiltInDisplay.find() else { return }
        _ = set(display, LevelStep(from: current, steps: up ? 1 : -1).level)
    }
}
