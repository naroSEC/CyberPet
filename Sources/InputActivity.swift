import AppKit

/// One animation tick. Pointer coordinates use AppKit's global, bottom-left origin.
struct InputSample {
    var pointer: CGPoint = .zero
    var keyPresses = 0
    var leftClicks = 0
    var rightClicks = 0
    var otherClicks = 0
    var scrollEvents = 0
    var leftDown = false
    var rightDown = false
    var otherDown = false
}

/// Main-thread sampler. No event tap, keyboard contents or per-key state.
final class InputActivity {
    private var previous = ActivityCounters.current()

    /// Rebase after a pause so the next frame never replays old activity.
    func reset() {
        previous = .current()
    }

    func sample() -> InputSample {
        let latest = ActivityCounters.current()
        defer { previous = latest }
        return latest.changes(since: previous, pointer: NSEvent.mouseLocation,
                              buttons: NSEvent.pressedMouseButtons)
    }
}

/// Quartz's cumulative counts include brief taps that end between two frames.
/// Keeping only one snapshot also bounds memory use regardless of typing speed.
struct ActivityCounters {
    var keys: UInt32 = 0
    var flagChanges: UInt32 = 0
    var heldModifiers = 0
    var left: UInt32 = 0
    var right: UInt32 = 0
    var other: UInt32 = 0
    var scroll: UInt32 = 0

    static func current() -> Self {
        let session = CGEventSourceStateID.combinedSessionState
        func count(_ type: CGEventType) -> UInt32 {
            CGEventSource.counterForEventType(session, eventType: type)
        }
        let modifiers: CGEventFlags = [.maskCommand, .maskShift, .maskAlternate,
                                       .maskControl, .maskSecondaryFn, .maskAlphaShift]
        let flags = CGEventSource.flagsState(session).intersection(modifiers)
        return Self(keys: count(.keyDown), flagChanges: count(.flagsChanged),
                    heldModifiers: flags.rawValue.nonzeroBitCount,
                    left: count(.leftMouseDown), right: count(.rightMouseDown),
                    other: count(.otherMouseDown), scroll: count(.scrollWheel))
    }

    func changes(since old: Self, pointer: CGPoint, buttons: Int) -> InputSample {
        func delta(_ current: UInt32, _ previous: UInt32) -> Int {
            // Permit UInt32 rollover but discard resets or a discontinuous session.
            let difference = current &- previous
            return difference < 4096 ? Int(difference) : 0
        }

        // Modifier transitions count both down and up. A tap completed in one
        // tick has two transitions and zero net change. A release alone has none
        // to animate. This is approximate when both sides of one modifier overlap.
        let changes = delta(flagChanges, old.flagChanges)
        let presses = min(changes, max(0, (changes + heldModifiers - old.heldModifiers) / 2))
        return InputSample(
            pointer: pointer, keyPresses: delta(keys, old.keys) + presses,
            leftClicks: delta(left, old.left), rightClicks: delta(right, old.right),
            otherClicks: delta(other, old.other), scrollEvents: delta(scroll, old.scroll),
            leftDown: buttons & 1 != 0, rightDown: buttons & 2 != 0, otherDown: buttons & ~3 != 0
        )
    }
}
