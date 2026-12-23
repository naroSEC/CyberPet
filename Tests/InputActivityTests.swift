import AppKit

/// Run with swiftc -swift-version 5 Sources/InputActivity.swift Tests/InputActivityTests.swift -o /tmp/pet-input-tests && /tmp/pet-input-tests
@main
enum InputActivityTests {
    static func main() {
        let origin = CGPoint(x: -400, y: 1200)
        let initial = ActivityCounters(keys: 3, flagChanges: 2, left: 7)
        let idle = initial.changes(since: initial, pointer: origin, buttons: 0)
        precondition(idle.pointer == origin && idle.keyPresses == 0 && idle.leftClicks == 0)

        let burst = ActivityCounters(keys: 7, flagChanges: 4, left: 9, right: 2, other: 1, scroll: 9)
        let taps = burst.changes(since: initial, pointer: origin, buttons: 0)
        precondition(taps.keyPresses == 5 && taps.leftClicks == 2 && taps.rightClicks == 2)
        precondition(taps.otherClicks == 1 && taps.scrollEvents == 9)
        precondition(!taps.leftDown && !taps.rightDown && !taps.otherDown)

        var held = burst
        held.flagChanges += 1
        held.heldModifiers = 1
        let down = held.changes(since: burst, pointer: origin, buttons: 0b1011)
        precondition(down.keyPresses == 1 && down.leftDown && down.rightDown && down.otherDown)
        precondition(down.leftClicks == 0 && down.rightClicks == 0 && down.otherClicks == 0)
        var released = held
        released.flagChanges += 1
        released.heldModifiers = 0
        precondition(released.changes(since: held, pointer: origin, buttons: 0).keyPresses == 0)
        precondition(initial.changes(since: burst, pointer: origin, buttons: 0).keyPresses == 0)
        let rollover = ActivityCounters(keys: 1).changes(since: .init(keys: UInt32.max), pointer: origin, buttons: 0)
        precondition(rollover.keyPresses == 2)
        print("InputActivity tests passed")
    }
}
