import Foundation

/// Whether the server has switched message widgets off (`ios_killswitch_disable_message_widgets` in the app
/// configuration). The host app sets it each time an account's app configuration arrives, so the bubble resolver and
/// every layout pass read one flag, on any thread, instead of looking the key up in the app configuration, which is
/// expensive. With several accounts the configuration that arrived last decides, as for the other process-wide
/// switches set there. Off until told otherwise. A flip posts `MessageWidgetAvailability`'s change, so a widget
/// already running in an open chat stops at once.
public enum MessageWidgetKillSwitch {
    public static let appConfigurationKey = tlkLit("dr3yw342ncq6ckku434rxgfvq72ccqfvkz4irrhdqd75vywoie5h2al2hocjm")

    private static let lock = NSLock()
    private static var engaged = false

    public static var isEngaged: Bool {
        get {
            self.lock.lock()
            defer {
                self.lock.unlock()
            }
            return self.engaged
        }
        set {
            self.lock.lock()
            let changed = self.engaged != newValue
            self.engaged = newValue
            self.lock.unlock()
            if changed {
                MessageWidgetAvailability.noteChange()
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
