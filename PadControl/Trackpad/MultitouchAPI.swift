import CoreFoundation

/// The MultitouchSupport functions PadControl needs. Nil when any of them is missing.
struct MultitouchAPI {
    static let path = "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport"

    typealias Device = UnsafeMutableRawPointer
    typealias FrameCallback = @convention(c) (Device?, UnsafeRawPointer?, Int32, Double, Int32) -> Int32

    typealias CreateList = @convention(c) () -> Unmanaged<CFArray>?
    typealias IsBuiltIn = @convention(c) (Device) -> Bool
    typealias GetID = @convention(c) (Device, UnsafeMutablePointer<UInt64>) -> Int32
    typealias SetCallback = @convention(c) (Device, FrameCallback) -> Void
    typealias Start = @convention(c) (Device, Int32) -> Int32
    typealias Stop = @convention(c) (Device) -> Int32

    let createList: CreateList
    let isBuiltIn: IsBuiltIn
    let getID: GetID
    let registerCallback: SetCallback
    let unregisterCallback: SetCallback
    let start: Start
    let stop: Stop

    init?() {
        guard
            let library = DynamicLibrary(path: Self.path),
            let createList = library.function("MTDeviceCreateList", as: CreateList.self),
            let isBuiltIn = library.function("MTDeviceIsBuiltIn", as: IsBuiltIn.self),
            let getID = library.function("MTDeviceGetDeviceID", as: GetID.self),
            let register = library.function("MTRegisterContactFrameCallback", as: SetCallback.self),
            let unregister = library.function("MTUnregisterContactFrameCallback", as: SetCallback.self),
            let start = library.function("MTDeviceStart", as: Start.self),
            let stop = library.function("MTDeviceStop", as: Stop.self)
        else { return nil }

        self.createList = createList
        self.isBuiltIn = isBuiltIn
        self.getID = getID
        self.registerCallback = register
        self.unregisterCallback = unregister
        self.start = start
        self.stop = stop
    }
}
