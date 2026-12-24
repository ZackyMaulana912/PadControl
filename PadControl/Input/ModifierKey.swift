/// Which Cmd key turns the gestures on.
enum ModifierKey: String, CaseIterable, Sendable {
    case right
    case left
    case either

    private static let leftCommand: UInt = 0x08
    private static let rightCommand: UInt = 0x10
    private static let shiftControlOption: UInt = 0x20000 | 0x40000 | 0x80000

    private var mask: UInt {
        switch self {
        case .right: Self.rightCommand
        case .left: Self.leftCommand
        case .either: Self.leftCommand | Self.rightCommand
        }
    }

    /// Takes raw event flags. Other modifiers turn the gestures off so normal shortcuts keep working.
    func isHeld(in flags: UInt) -> Bool {
        flags & mask != 0 && flags & Self.shiftControlOption == 0
    }
}
