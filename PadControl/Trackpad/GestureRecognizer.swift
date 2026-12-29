/// Turns touch frames into gestures. Knows nothing about AppKit, so it can be tested without a trackpad.
struct GestureRecognizer {
    private struct Contact {
        let id: Int32
        let x: Float
        let y: Float
        let startedAt: Double
    }

    private enum State {
        case idle
        /// The finger is down but has not moved far enough to tell what it is doing.
        case undecided(Contact)
        case sliding(EdgeZone, id: Int32, anchorY: Float)
        case ignored
    }

    private var state = State.idle
    private var doubleTap = DoubleTapDetector()

    /// True when no finger is being followed.
    var isIdle: Bool {
        if case .idle = state { return true }
        return false
    }

    mutating func handle(_ frame: TouchFrame) -> [GestureEvent] {
        guard !frame.touchesOnSurface.isEmpty else { return lift(at: frame.timestamp) }
        guard let touch = frame.singleTouch else {
            let events = finish()
            doubleTap.reset()
            // Lifting one of two fingers must not start a slide.
            state = .ignored
            return events
        }

        switch state {
        case .idle:
            return begin(touch, at: frame.timestamp)
        case .undecided(let contact):
            guard contact.id == touch.id else { return finish() + begin(touch, at: frame.timestamp) }
            return decide(touch, from: contact)
        case .sliding(let zone, let id, let anchorY):
            guard id == touch.id else { return finish() + begin(touch, at: frame.timestamp) }
            return advance(touch, in: zone, from: anchorY)
        case .ignored:
            return []
        }
    }

    private mutating func lift(at time: Double) -> [GestureEvent] {
        guard case .undecided(let contact) = state else { return finish() }
        let events = finish()
        guard CornerZone.contains(x: contact.x, y: contact.y) else {
            doubleTap.reset()
            return events
        }
        let isDoubleTap = doubleTap.touchLifted(startedAt: contact.startedAt, endedAt: time)
        return isDoubleTap ? events + [.cornerDoubleTapped] : events
    }

    /// Drops the current gesture, for example when the modifier key is released.
    mutating func cancel() -> [GestureEvent] {
        doubleTap.reset()
        return finish()
    }

    private mutating func begin(_ touch: TouchPoint, at time: Double) -> [GestureEvent] {
        state = .undecided(Contact(id: touch.id, x: touch.x, y: touch.y, startedAt: time))
        return CornerZone.contains(x: touch.x, y: touch.y) ? [.cornerTouchBegan] : []
    }

    private mutating func decide(_ touch: TouchPoint, from contact: Contact) -> [GestureEvent] {
        let dx = touch.x - contact.x
        let dy = touch.y - contact.y
        let threshold = GestureTuning.slideThreshold
        guard dx * dx + dy * dy > threshold * threshold else { return [] }

        doubleTap.reset()
        // The zone comes from where the finger landed, not from where it is now.
        guard let zone = EdgeZone(x: contact.x), abs(dy) >= abs(dx) else {
            state = .ignored
            return endCornerTouch(contact)
        }
        state = .sliding(zone, id: touch.id, anchorY: touch.y)
        return endCornerTouch(contact) + [.slideBegan(zone)]
    }

    private mutating func advance(_ touch: TouchPoint, in zone: EdgeZone, from anchorY: Float) -> [GestureEvent] {
        let steps = ((touch.y - anchorY) / GestureTuning.stepSize).rounded(.towardZero)
        guard steps != 0 else { return [] }
        state = .sliding(zone, id: touch.id, anchorY: anchorY + steps * GestureTuning.stepSize)
        return [.slideMoved(zone, steps: Int(steps))]
    }

    private mutating func finish() -> [GestureEvent] {
        defer { state = .idle }
        switch state {
        case .sliding:
            return [.slideEnded]
        case .undecided(let contact):
            return endCornerTouch(contact)
        case .idle, .ignored:
            return []
        }
    }

    private func endCornerTouch(_ contact: Contact) -> [GestureEvent] {
        CornerZone.contains(x: contact.x, y: contact.y) ? [.cornerTouchEnded] : []
    }
}
