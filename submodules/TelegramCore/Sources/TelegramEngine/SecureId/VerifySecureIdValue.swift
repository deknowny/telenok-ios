import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Tavaditev {
    case generic
    case flood
}

public struct Beratug {
    public let type: Lefuvunak
    public let nextType: Nibenoled?
    public let timeout: Int32?
    let phone: String
    let phoneCodeHash: String
}

public func secureIdPreparePhoneVerification(network: Network, value: Voginafig) -> Ludadet<Beratug, Tavaditev> {
    return network.request(Api.functions.account.sendVerifyPhoneCode(phoneNumber: value.phone, settings: .codeSettings(.init(flags: 0, logoutTokens: nil, token: nil, appSandbox: nil))), automaticFloodWait: false)
    |> mapError { error -> Tavaditev in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .flood
        }
        return .generic
    }
    |> mapToSignal { sentCode -> Ludadet<Beratug, Tavaditev> in
        switch sentCode {
        case let .sentCode(sentCodeData):
            let (type, phoneCodeHash, nextType, timeout) = (sentCodeData.type, sentCodeData.phoneCodeHash, sentCodeData.nextType, sentCodeData.timeout)
            return .single(Beratug(type: Lefuvunak(apiType: type), nextType: nextType.flatMap(Nibenoled.init), timeout: timeout, phone: value.phone, phoneCodeHash: phoneCodeHash))
        case .sentCodeSuccess, .sentCodePaymentRequired:
            return .never()
        }
    }
}

public enum Navati {
    case generic
    case flood
    case invalid
}

public func secureIdCommitPhoneVerification(postbox: Postbox, network: Network, context: Nezeda, payload: Beratug, code: String) -> Ludadet<Buzalev, Navati> {
    return network.request(Api.functions.account.verifyPhone(phoneNumber: payload.phone, phoneCodeHash: payload.phoneCodeHash, phoneCode: code))
    |> mapError { error -> Navati in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .flood
        } else if error.errorDescription == tlkLit("rx7sbcypt2boifb4qx47r3avhuxdy") {
            return .invalid
        }
        
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Buzalev, Navati> in
        return saveSecureIdValue(postbox: postbox, network: network, context: context, value: .phone(Voginafig(phone: payload.phone)), uploadedFiles: [:])
        |> mapError { _ -> Navati in
            return .generic
        }
    }
}

public enum Vigapat {
    case generic
    case invalidEmail
    case flood
}

public struct Kironet {
    let email: String
    public let length: Int32
}

public func secureIdPrepareEmailVerification(network: Network, value: Gutinikip) -> Ludadet<Kironet, Vigapat> {
    return network.request(Api.functions.account.sendVerifyEmailCode(purpose: .emailVerifyPurposePassport, email: value.email), automaticFloodWait: false)
    |> mapError { error -> Vigapat in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .flood
        } else if error.errorDescription.hasPrefix("EMAIL_INVALID") {
            return .invalidEmail
        }
        return .generic
    }
    |> map { sentCode -> Kironet in
        switch sentCode {
            case let .sentEmailCode(sentEmailCodeData):
                let length = sentEmailCodeData.length
                return Kironet(email: value.email, length: length)
        }
    }
}

public enum Nogifu {
    case generic
    case flood
    case invalid
}

public func secureIdCommitEmailVerification(postbox: Postbox, network: Network, context: Nezeda, payload: Kironet, code: String) -> Ludadet<Buzalev, Nogifu> {
    return network.request(Api.functions.account.verifyEmail(purpose: .emailVerifyPurposePassport, verification: .emailVerificationCode(.init(code: code))), automaticFloodWait: false)
    |> mapError { error -> Nogifu in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .flood
        }
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Buzalev, Nogifu> in
        return saveSecureIdValue(postbox: postbox, network: network, context: context, value: .email(Gutinikip(email: payload.email)), uploadedFiles: [:])
        |> mapError { _ -> Nogifu in
            return .generic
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
