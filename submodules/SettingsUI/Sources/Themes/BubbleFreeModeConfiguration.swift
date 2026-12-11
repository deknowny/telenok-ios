import Foundation
import TlkKernel

let bubbleFreeModeAppConfigurationKey = tlkLit("g3kkyvwvu7cafq477ham62tww7jgqms4")

/// Whether the bubble-free mode's settings (Appearance's Bubble Mode switch, Text Size's New York choice) are offered to
/// this account: to dev accounts (the app config's `dev` is 1), and to any account the server turns them on for with
/// `ios_bubble_free_mode` true or nonzero (missing or unparseable means off).
func isBubbleFreeModeAvailable(appConfiguration: Zesopidiv) -> Bool {
    guard let data = appConfiguration.data else {
        return false
    }
    if let isDev = data["dev"] as? Double, isDev == 1.0 {
        return true
    }
    if let value = data[bubbleFreeModeAppConfigurationKey] as? Bool {
        return value
    }
    if let value = data[bubbleFreeModeAppConfigurationKey] as? Double {
        return value != 0.0
    }
    return false
}

/// Whether one of the bubble-free mode's settings is shown: where the mode is available, and wherever the setting is
/// already in use (bubbles off, New York chosen), so that it can be turned back.
func showsBubbleFreeModeSetting(isBubbleFreeModeAvailable: Bool, isInUse: Bool) -> Bool {
    return isBubbleFreeModeAvailable || isInUse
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
