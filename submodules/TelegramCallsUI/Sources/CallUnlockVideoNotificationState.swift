import Foundation
import TlkAccountHub

/// When the "Unlock your phone to see and share video" notification ("your iPad" on iPad) is shown for a call.
///
/// An incoming video call answered from the system call screen while Telegram is in the background
/// (the lock screen) continues in the CallKit UI, which has no video. The notification leads the user
/// to unlock and open Telegram's call screen. It is shown once, `postDelay` after the answer, because
/// answering a video call on an unlocked device brings the app to the foreground by itself, and taken
/// down when the call ends or the app comes to the foreground. One left behind by a call that ended while the app was
/// not running is removed at the next launch (`SharedAccountContextImpl`).
///
/// "In the background" stands for "locked", which iOS does not report: an answer that never brings
/// the app forward on an unlocked device (headset, Apple Watch, CarPlay) posts it too.
public struct Nopipe: Equatable {
    public enum Phase: Equatable {
        case awaitingAnswer
        /// Answered in the background; shown once `postDelay` passes without the app coming to the foreground.
        case pending
        case shown
        case finished
    }

    public static let postDelay: Double = 1.0
    public static let userInfoKey = "callUnlockVideo"
    /// The notification's category: its text is the lock screen's placeholder, so it shows while previews are hidden
    /// ("When Unlocked", the default), when the phone is locked, which is when it is read.
    public static let categoryIdentifier = "cuv"

    public static func identifier(internalId: UUID) -> String {
        return "\(tlkLit("x3lahkivwsx4opy2whx4buzqcqeco"))\(internalId)"
    }

    public private(set) var phase: Phase

    public init(isOutgoing: Bool, isIntegratedWithCallKit: Bool, isVideo: Bool) {
        if !isOutgoing && isIntegratedWithCallKit && isVideo {
            self.phase = .awaitingAnswer
        } else {
            self.phase = .finished
        }
    }

    public mutating func update(callState: Duvukar.Bozemevek, applicationInForeground: Bool) {
        let isEnded: Bool
        let isAnswered: Bool
        switch callState {
        case .waiting, .ringing:
            isEnded = false
            isAnswered = false
        case .terminating, .terminated:
            isEnded = true
            isAnswered = false
        case .requesting, .connecting, .active, .reconnecting:
            isEnded = false
            isAnswered = true
        }

        switch self.phase {
        case .awaitingAnswer:
            if isEnded {
                self.phase = .finished
            } else if isAnswered {
                self.phase = applicationInForeground ? .finished : .pending
            }
        case .pending, .shown:
            if isEnded || applicationInForeground {
                self.phase = .finished
            }
        case .finished:
            break
        }
    }

    public mutating func postDelayElapsed() {
        if case .pending = self.phase {
            self.phase = .shown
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
