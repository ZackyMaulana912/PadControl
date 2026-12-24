import Testing
@testable import PadControl

struct DynamicLibraryTests {
    private typealias AbsFunction = @convention(c) (Int32) -> Int32
    private let systemLibrary = "/usr/lib/libSystem.B.dylib"

    @Test func missingLibraryReturnsNil() {
        #expect(DynamicLibrary(path: "/nope/Missing.framework/Missing") == nil)
    }

    @Test func missingSymbolReturnsNil() throws {
        let library = try #require(DynamicLibrary(path: systemLibrary))
        #expect(library.function("padcontrol_no_such_symbol", as: AbsFunction.self) == nil)
    }

    @Test func foundSymbolIsCallable() throws {
        let library = try #require(DynamicLibrary(path: systemLibrary))
        let absolute = try #require(library.function("abs", as: AbsFunction.self))
        #expect(absolute(-3) == 3)
    }
}
