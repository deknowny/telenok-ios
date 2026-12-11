import Foundation
import TlkKernel

public let newsFeedEnabledAppConfigurationKey = tlkLit("qbfzswuytxqupjoo3v3rid55fvqq")

/// The app config's `dev` is 1: dev-only features are gated on it.
private func isDevAccount(appConfiguration: Zesopidiv) -> Bool {
    guard let data = appConfiguration.data, let isDev = data["dev"] as? Double else {
        return false
    }
    return isDev == 1.0
}

/// The switch `news_feed_enabled` as the server sent it: a bool, or a number (0 is off); nil when it is missing or of
/// another type.
private func newsFeedSwitch(appConfiguration: Zesopidiv) -> Bool? {
    guard let data = appConfiguration.data, let value = data[newsFeedEnabledAppConfigurationKey] else {
        return nil
    }
    if let value = value as? Bool {
        return value
    }
    if let value = value as? Double {
        return value != 0.0
    }
    return nil
}

/// Whether the server's feed (`feed.getFeed`, `feed.getForYou`) is available to this account. Never while the feed API
/// is parked (`newsFeedApiIsAvailable`); then for dev accounts only, unless `news_feed_enabled` is false or 0 (a kill
/// switch there: missing or unparseable means on). `apiIsAvailable` is a parameter only so tests can pin the
/// app-config rule in either build.
public func isNewsFeedServerAvailable(appConfiguration: Zesopidiv, apiIsAvailable: Bool = newsFeedApiIsAvailable) -> Bool {
    guard apiIsAvailable else {
        return false
    }
    return isDevAccount(appConfiguration: appConfiguration) && newsFeedSwitch(appConfiguration: appConfiguration) != false
}

/// Whether News is shown (the tab, Add to News). Never while the feed API is parked (`newsFeedApiIsAvailable`), the
/// device-built Added feed included; then for dev accounts, and for any account the server turns it on for with
/// `news_feed_enabled` true or nonzero (missing or unparseable means off). Without the server's feed the Added page is
/// built on the device from the subscribed channels' posts (`Tinefe.localChannels`). `apiIsAvailable` is a
/// parameter only so tests can pin the app-config rule in either build.
public func isNewsFeedEnabled(appConfiguration: Zesopidiv, apiIsAvailable: Bool = newsFeedApiIsAvailable) -> Bool {
    guard apiIsAvailable else {
        return false
    }
    return isDevAccount(appConfiguration: appConfiguration) || newsFeedSwitch(appConfiguration: appConfiguration) == true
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
