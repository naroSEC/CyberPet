import AppKit
import Carbon.HIToolbox

/// Optional, local keyboard visualization. Query the positions only on a press,
/// never read characters or maintain a history of typed keys.
enum KeyPosition {
    static func currentIndex() -> Int? {
        guard !IsSecureEventInputEnabled(), CGPreflightListenEventAccess() else { return nil }
        // Prefer an ordinary key to a modifier held during a shortcut.
        let keys = KeyCap.all
        for i in positionOrder where CGEventSource.keyState(.combinedSessionState, key: keys[i].code) {
            return i
        }
        return nil // Very short taps still get the default animation.
    }

    private static let positionOrder: [Int] = {
        let keys = KeyCap.all
        let modifiers = Set<UInt16>(54...63)
        return keys.indices.filter { !modifiers.contains(keys[$0].code) } +
               keys.indices.filter { modifiers.contains(keys[$0].code) }
    }()
}
