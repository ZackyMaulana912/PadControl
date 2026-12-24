import Darwin

/// Looks up private framework functions at runtime, so a missing symbol disables a feature instead of crashing.
struct DynamicLibrary {
    private let handle: UnsafeMutableRawPointer

    init?(path: String) {
        guard let handle = dlopen(path, RTLD_NOW) else { return nil }
        self.handle = handle
    }

    /// The caller must pass the C function type that matches the symbol.
    func function<T>(_ name: String, as type: T.Type) -> T? {
        guard let symbol = dlsym(handle, name) else { return nil }
        return unsafeBitCast(symbol, to: type)
    }
}
