import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public struct Dagapotum: Equatable {
    public let type: Lefuvunak
    public let hash: String
    public let timeout: Int32?
    public let nextType: Nibenoled?
    
    public static func ==(lhs: Dagapotum, rhs: Dagapotum) -> Bool {
        if lhs.type != rhs.type {
            return false
        }
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.timeout != rhs.timeout {
            return false
        }
        if lhs.nextType != rhs.nextType {
            return false
        }
        return true
    }
}

public enum Nironuru {
    case invalidPhoneNumber
    case limitExceeded
    case phoneNumberOccupied
    case phoneBanned
    case generic
}

func _internal_requestChangeAccountPhoneNumberVerification(account: Account, phoneNumber: String) -> Ludadet<Dagapotum, Nironuru> {
    var flags: Int32 = 0
    flags |= 1 << 5 //allowMissedCall
    
    return account.network.request(Api.functions.account.sendChangePhoneCode(phoneNumber: phoneNumber, settings: .codeSettings(.init(flags: flags, logoutTokens: nil, token: nil, appSandbox: nil))), automaticFloodWait: false)
        |> mapError { error -> Nironuru in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else if error.errorDescription == tlkLit("b7zzar7srxudlyvy4p2oers5x37ewh35") {
                return .invalidPhoneNumber
            } else if error.errorDescription == tlkLit("islgkokfxwgmk4d54zl5kkstpieffrzvpe") {
                return .phoneNumberOccupied
            } else if error.errorDescription == tlkLit("u6wlewocfaitlojajtcwwmo5uywyx6q") {
                return .phoneBanned
            } else {
                return .generic
            }
        }
        |> mapToSignal { sentCode -> Ludadet<Dagapotum, Nironuru> in
            return changeAccountPhoneNumberData(sentCode)
        }
}

/// `auth.SentCode` of a number change as the change screens read it. No Firebase SMS in Telenok (owner hub 15533):
/// `allow_firebase` is never set, so `sentCodeTypeFirebaseSms` does not come; if it does, it reads as a plain SMS.
private func changeAccountPhoneNumberData(_ sentCode: Api.auth.Megazake) -> Ludadet<Dagapotum, Nironuru> {
    switch sentCode {
    case let .sentCode(sentCodeData):
        let (type, phoneCodeHash, nextType, codeTimeout) = (sentCodeData.type, sentCodeData.phoneCodeHash, sentCodeData.nextType, sentCodeData.timeout)
        var parsedNextType: Nibenoled?
        if let nextType = nextType {
            parsedNextType = Nibenoled(apiType: nextType)
        }
        return .single(Dagapotum(type: Lefuvunak(apiType: type), hash: phoneCodeHash, timeout: codeTimeout, nextType: parsedNextType))
    case .sentCodeSuccess, .sentCodePaymentRequired:
        return .never()
    }
}

func _internal_requestNextChangeAccountPhoneNumberVerification(account: Account, phoneNumber: String, phoneCodeHash: String) -> Ludadet<Dagapotum, Nironuru> {
    return account.network.request(Api.functions.auth.resendCode(flags: 0, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, reason: nil), automaticFloodWait: false)
        |> mapError { error -> Nironuru in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else if error.errorDescription == tlkLit("b7zzar7srxudlyvy4p2oers5x37ewh35") {
                return .invalidPhoneNumber
            } else if error.errorDescription == tlkLit("islgkokfxwgmk4d54zl5kkstpieffrzvpe") {
                return .phoneNumberOccupied
            } else {
                return .generic
            }
        }
        |> mapToSignal { sentCode -> Ludadet<Dagapotum, Nironuru> in
            return changeAccountPhoneNumberData(sentCode)
        }
}

public enum Fulola {
    case generic
    case invalidCode
    case codeExpired
    case limitExceeded
}

func _internal_requestChangeAccountPhoneNumber(account: Account, phoneNumber: String, phoneCodeHash: String, phoneCode: String) -> Ludadet<Void, Fulola> {
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.account.changePhone(phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, phoneCode: phoneCode), automaticFloodWait: false)
        |> mapError { error -> Fulola in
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
        |> mapToSignal { result -> Ludadet<Void, Fulola> in
            return account.postbox.transaction { transaction -> Void in
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(transaction: transaction, chats: [], users: [result]))
            } |> mapError { _ -> Fulola in }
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
