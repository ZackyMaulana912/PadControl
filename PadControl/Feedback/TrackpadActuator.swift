import CoreFoundation

/// Plays taps on the trackpad motor, stronger than the public haptic API allows.
@MainActor
final class TrackpadActuator {
    private struct Connection {
        let api: ActuatorAPI
        let actuator: CFTypeRef
    }

    private var connection: Connection?

    /// Opening takes a few milliseconds, so do it before the first tap is needed.
    func prepare() {
        guard connection == nil else { return }
        guard
            let api = ActuatorAPI(),
            let trackpad = MultitouchAPI().flatMap(BuiltInTrackpad.init),
            let actuator = api.create(trackpad.id)?.takeRetainedValue(),
            api.open(actuator) == 0
        else { return }
        connection = Connection(api: api, actuator: actuator)
    }

    /// Returns false when the motor cannot be reached.
    func play(_ pattern: Int32) -> Bool {
        prepare()
        guard let connection else { return false }
        if connection.api.actuate(connection.actuator, pattern, 0, 0, 0) == 0 { return true }
        disconnect()
        return false
    }

    func disconnect() {
        if let connection { _ = connection.api.close(connection.actuator) }
        connection = nil
    }
}
