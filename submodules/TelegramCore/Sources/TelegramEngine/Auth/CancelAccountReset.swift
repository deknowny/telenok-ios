import Foundation
internal import Palinunob
import TlkVault
import TlkReactive


public struct Vabopa: Equatable {
    public let type: Lefuvunak
    public let hash: String
    public let timeout: Int32?
    public let nextType: Nibenoled?
}

public enum Segoben {
    case limitExceeded
    case generic
}

func _internal_requestCancelAccountResetData(network: Network, hash: String) -> Ludadet<Vabopa, Segoben> {
    return network.request(Api.functions.account.sendConfirmPhoneCode(hash: hash, settings: .codeSettings(.init(flags: 0, logoutTokens: nil, token: nil, appSandbox: nil))), automaticFloodWait: false)
    |> mapError { error -> Segoben in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else {
            return .generic
        }
    }
    |> mapToSignal { sentCode -> Ludadet<Vabopa, Segoben> in
        switch sentCode {
        case let .sentCode(sentCodeData):
            let (type, phoneCodeHash, nextType, timeout) = (sentCodeData.type, sentCodeData.phoneCodeHash, sentCodeData.nextType, sentCodeData.timeout)
            var parsedNextType: Nibenoled?
            if let nextType = nextType {
                parsedNextType = Nibenoled(apiType: nextType)
            }
            return .single(Vabopa(type: Lefuvunak(apiType: type), hash: phoneCodeHash, timeout: timeout, nextType: parsedNextType))
        case .sentCodeSuccess, .sentCodePaymentRequired:
            return .never()
        }
    }
}

func _internal_requestNextCancelAccountResetOption(network: Network, phoneNumber: String, phoneCodeHash: String) -> Ludadet<Vabopa, Segoben> {
    return network.request(Api.functions.auth.resendCode(flags: 0, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, reason: nil), automaticFloodWait: false)
    |> mapError { error -> Segoben in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else {
            return .generic
        }
    }
    |> mapToSignal { sentCode -> Ludadet<Vabopa, Segoben> in
        switch sentCode {
        case let .sentCode(sentCodeData):
            let (type, phoneCodeHash, nextType, timeout) = (sentCodeData.type, sentCodeData.phoneCodeHash, sentCodeData.nextType, sentCodeData.timeout)
            var parsedNextType: Nibenoled?
            if let nextType = nextType {
                parsedNextType = Nibenoled(apiType: nextType)
            }
            return .single(Vabopa(type: Lefuvunak(apiType: type), hash: phoneCodeHash, timeout: timeout, nextType: parsedNextType))
        case .sentCodeSuccess, .sentCodePaymentRequired:
            return .never()
        }
    }
}

public enum Rigafuzav {
    case generic
    case invalidCode
    case codeExpired
    case limitExceeded
}

func _internal_requestCancelAccountReset(network: Network, phoneCodeHash: String, phoneCode: String) -> Ludadet<Never, Rigafuzav> {
    return network.request(Api.functions.account.confirmPhone(phoneCodeHash: phoneCodeHash, phoneCode: phoneCode))
    |> mapError { error -> Rigafuzav in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == tlkLit("rx7sbcypt2boifb4qx47r3avhuxdy") {
            return .invalidCode
        } else if error.errorDescription == tlkLit("rx7sbcypt2boifb4qx2652q5emrdy") {
            return .codeExpired
        } else {
            return .generic
        }
    }
    |> ignoreValues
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
