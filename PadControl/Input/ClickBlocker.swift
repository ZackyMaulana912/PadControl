import AppKit

/// Stops corner taps from reaching other apps as Cmd+click, which could open a new tab.
/// Listens for clicks only while a corner touch is in progress.
@MainActor
final class ClickBlocker {
    private var filter = ClickFilter()
    private var tap: CFMachPort?

    func touchBegan() {
        filter.touchBegan()
        if tap == nil { tap = makeTap() }
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
    }

    func touchEnded() {
        filter.touchEnded(at: now)
        DispatchQueue.main.asyncAfter(deadline: .now() + ClickFilter.grace + 0.05) { [weak self] in
            self?.disableIfDone()
        }
    }

    fileprivate func swallows(_ type: CGEventType) -> Bool {
        switch type {
        case .leftMouseDown:
            return filter.swallowsMouseDown(at: now)
        case .leftMouseUp:
            let swallows = filter.swallowsMouseUp()
            disableIfDone()
            return swallows
        case .tapDisabledByTimeout:
            // macOS turns a tap off when the app answers too slowly.
            if let tap, !filter.isDone(at: now) { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        default:
            return false
        }
    }

    private var now: Double {
        ProcessInfo.processInfo.systemUptime
    }

    private func disableIfDone() {
        guard let tap, filter.isDone(at: now) else { return }
        CGEvent.tapEnable(tap: tap, enable: false)
    }

    private func makeTap() -> CFMachPort? {
        let mask = 1 << CGEventType.leftMouseDown.rawValue | 1 << CGEventType.leftMouseUp.rawValue
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: filterClick,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            Log.app.error("could not listen for clicks")
            return nil
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        return tap
    }
}

/// Runs on the main run loop, where the tap was added.
private func filterClick(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let address = UInt(bitPattern: userInfo)
    let swallows = MainActor.assumeIsolated {
        guard let pointer = UnsafeRawPointer(bitPattern: address) else { return false }
        return Unmanaged<ClickBlocker>.fromOpaque(pointer).takeUnretainedValue().swallows(type)
    }
    return swallows ? nil : Unmanaged.passUnretained(event)
}
