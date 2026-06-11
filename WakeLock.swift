import Foundation
import IOKit.pwr_mgt

/// Wraps an IOKit power-management assertion that prevents the display from sleeping.
final class WakeLock {
    private var assertionID: IOPMAssertionID = 0
    private(set) var isActive = false

    /// Creates the NoDisplaySleep assertion. No-op if already active.
    func enable() {
        guard !isActive else { return }

        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "StayAwake is keeping the display awake" as CFString,
            &assertionID
        )
        isActive = (result == kIOReturnSuccess)
    }

    /// Releases the assertion. No-op if not active.
    func disable() {
        guard isActive else { return }

        IOPMAssertionRelease(assertionID)
        assertionID = 0
        isActive = false
    }

    deinit {
        disable()
    }
}
