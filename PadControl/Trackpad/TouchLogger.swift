/// Prints finger positions while developing.
@MainActor
final class TouchLogger {
    private let interval = 0.1
    private var lastLogged = -Double.infinity

    func log(_ frame: TouchFrame) {
        let touches = frame.touchesOnSurface
        guard !touches.isEmpty, frame.timestamp - lastLogged >= interval else { return }
        lastLogged = frame.timestamp
        for touch in touches {
            Log.trackpad.debug("finger \(touch.id) x \(touch.x, format: .fixed(precision: 2)) y \(touch.y, format: .fixed(precision: 2))")
        }
    }
}
