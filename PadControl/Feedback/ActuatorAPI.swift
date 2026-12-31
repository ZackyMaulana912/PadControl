import CoreFoundation

/// The MultitouchSupport functions that drive the trackpad motor. Nil when any of them is missing.
struct ActuatorAPI {
    typealias Create = @convention(c) (UInt64) -> Unmanaged<CFTypeRef>?
    typealias Open = @convention(c) (CFTypeRef) -> Int32
    typealias Close = @convention(c) (CFTypeRef) -> Int32
    typealias Actuate = @convention(c) (CFTypeRef, Int32, UInt32, Float, Float) -> Int32

    let create: Create
    let open: Open
    let close: Close
    let actuate: Actuate

    init?() {
        guard
            let library = DynamicLibrary(path: MultitouchAPI.path),
            let create = library.function("MTActuatorCreateFromDeviceID", as: Create.self),
            let open = library.function("MTActuatorOpen", as: Open.self),
            let close = library.function("MTActuatorClose", as: Close.self),
            let actuate = library.function("MTActuatorActuate", as: Actuate.self)
        else { return nil }

        self.create = create
        self.open = open
        self.close = close
        self.actuate = actuate
    }
}
