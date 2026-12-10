import Foundation

/// Whether the app is active, for every message widget at once: a widget runs its timers and frames only while
/// it is, as an app in the background stays alive during a call or audio playback. The host app feeds it from one
/// place (its own active-state signal), so the module never reads `UIApplication`. Active until told otherwise.
/// Main thread only.
public final class MessageWidgetApplicationState {
    public static let shared = MessageWidgetApplicationState()

    static let didChangeNotification = Notification.Name(tlkLit("hb6ywq4qm2unum2h5duazmm2spytwqvwjz2lrr6vq7w47yhpo4uvodl4gclya"))

    public var isActive: Bool = true {
        didSet {
            assert(Thread.isMainThread, tlkLit("yl2huwo76lxfsvvzztasc3zywtdl5f6ehowwlgzjrc6aak2mmwv73pwi4yo6tlsegp54mr3jkotktsa"))
            if oldValue != self.isActive {
                NotificationCenter.default.post(name: MessageWidgetApplicationState.didChangeNotification, object: self)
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
