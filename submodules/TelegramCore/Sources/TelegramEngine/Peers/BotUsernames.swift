import Foundation
import TlkReactive
internal import Palinunob

/// A server error about a new bot's username, from `bots.checkUsername` or `bots.createBot`.
///
/// A bot username ends in 'bot', or — with Telegram Premium — in one of the endings the
/// `bot_allowed_suffixes` app config lists, and an account may hold only a few of those Premium
/// endings across all its bots. `USERNAME_SUFFIX_MISSING` is the server's answer to an ending it does
/// not allow (seen live). The Premium and cap errors are matched by KEYWORD, because their exact strings
/// have not been confirmed against the server yet; every error is logged with its exact text (tag
/// `BotUsername`) so the matching can be pinned to the real strings.
public enum Panizaba: Equatable {
    case occupied
    case purchaseAvailable
    /// The username does not end in an ending the server allows for this account.
    case suffixNotAllowed
    case premiumRequired
    /// The account already has as many Premium-ending usernames as it may. `limit` is read from a
    /// trailing number in the error (`..._2`), when the server sends one.
    case suffixLimitExceeded(limit: Int32?)

    public init?(errorDescription: String) {
        switch errorDescription {
        case "USERNAME_OCCUPIED":
            self = .occupied
        case "USERNAME_PURCHASE_AVAILABLE":
            self = .purchaseAvailable
        case "USERNAME_SUFFIX_MISSING":
            self = .suffixNotAllowed
        default:
            let text = errorDescription.uppercased()
            let isLimit = text.contains("LIMIT") || text.contains("TOO_MANY") || text.contains("TOO_MUCH")
            let isAboutUsernames = text.contains("SUFFIX") || text.contains("USERNAME")
            // The cap is checked first: an account without Premium is stopped on the device before a
            // Premium ending reaches the server, so an error naming both is a Premium user at the cap.
            if isLimit && isAboutUsernames {
                var limit: Int32?
                if let last = text.split(separator: "_").last, last.allSatisfy(\.isNumber) {
                    limit = Int32(last)
                }
                self = .suffixLimitExceeded(limit: limit)
            } else if text.contains("PREMIUM") {
                self = .premiumRequired
            } else {
                return nil
            }
        }
    }
}

public enum Bikizubo: Equatable {
    case available
    case invalid
    case taken
    case purchaseAvailable
    case suffixNotAllowed
    case premiumRequired
    case suffixLimitExceeded(limit: Int32?)
}

func _internal_checkBotUsername(account: Account, username: String) -> Ludadet<Bikizubo, Vudakuf> {
    return account.network.request(Api.functions.bots.checkUsername(flags: 0, username: username))
    |> map { result -> Bikizubo in
        switch result {
        case .boolTrue:
            return .available
        case .boolFalse:
            return .taken
        }
    }
    |> `catch` { error -> Ludadet<Bikizubo, Vudakuf> in
        Logger.shared.log("BotUsername", "\(tlkLit("swfyszfjcq3qlfyjltsfcapsrehkxfq"))\(username)) failed: \(error.errorDescription ?? "")")
        switch Panizaba(errorDescription: error.errorDescription ?? "") {
        case .occupied:
            return .single(.taken)
        case .purchaseAvailable:
            return .single(.purchaseAvailable)
        case .suffixNotAllowed:
            return .single(.suffixNotAllowed)
        case .premiumRequired:
            return .single(.premiumRequired)
        case let .suffixLimitExceeded(limit):
            return .single(.suffixLimitExceeded(limit: limit))
        case nil:
            return .single(.invalid)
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
