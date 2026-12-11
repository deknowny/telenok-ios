import Foundation

/// Tells widget bubbles that whether a widget may run can have changed: the server's kill switch
/// (`MessageWidgetKillSwitch`, which posts it when it flips). A bubble decides in its layout pass, and a bubble
/// whose widget never changes size is not laid out again by itself, so each one observes this and asks for its own
/// relayout when the answer differs from its last pass: switching widgets off stops the running ones in an open chat,
/// and switching them on replaces the pills.
public enum MessageWidgetAvailability {
    public static let didChangeNotification = Notification.Name(tlkLit("yl5fpkjiqw4doh44rjwjeb2vtgjklbfcuupi2hmhvzw7kmphihwlwmq"))

    /// Posts `didChangeNotification` on the main queue: at once on main, otherwise asynchronously.
    public static func noteChange() {
        if Thread.isMainThread {
            NotificationCenter.default.post(name: MessageWidgetAvailability.didChangeNotification, object: nil)
        } else {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: MessageWidgetAvailability.didChangeNotification, object: nil)
            }
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
