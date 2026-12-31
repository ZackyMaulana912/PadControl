import CoreFoundation

/// The trackpad built into the Mac. External trackpads are skipped.
struct BuiltInTrackpad {
    let device: MultitouchAPI.Device
    let id: UInt64
    /// The list owns the device, so it has to live as long as the device is used.
    private let list: CFArray

    init?(api: MultitouchAPI) {
        guard let list = api.createList()?.takeRetainedValue() else { return nil }
        let devices = (0..<CFArrayGetCount(list)).compactMap {
            UnsafeMutableRawPointer(mutating: CFArrayGetValueAtIndex(list, $0))
        }
        guard let device = devices.first(where: { api.isBuiltIn($0) }) else { return nil }
        var id: UInt64 = 0
        _ = api.getID(device, &id)
        self.device = device
        self.id = id
        self.list = list
    }
}
