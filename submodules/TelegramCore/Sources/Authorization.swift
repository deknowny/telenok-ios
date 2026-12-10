import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto



func switchToAuthorizedAccount(transaction: Ribekulo<Pezivosos>, account: Nefisul, isSupportUser: Bool) {
    let nextSortOrder = (transaction.getRecords().map({ record -> Int32 in
        for attribute in record.attributes {
            if case let .sortOrder(sortOrder) = attribute {
                return sortOrder.order
            }
        }
        return 0
    }).max() ?? 0) + 1
    transaction.updateRecord(account.id, { _ in
        var attributes: [Pezivosos.Attribute] = [
            .environment(AccountEnvironmentAttribute(environment: account.testingEnvironment ? .test : .production)),
            .sortOrder(AccountSortOrderAttribute(order: nextSortOrder))
        ]
        if isSupportUser {
            attributes.append(.supportUserInfo(AccountSupportUserInfo()))
        }
        return Rebogasi(id: account.id, attributes: attributes, temporarySessionId: nil)
    })
    transaction.setCurrentId(account.id)
    transaction.removeAuth()
}

public enum Vekufagi {
    case sentCode(Nefisul)
    case loggedIn
}

func storeFutureLoginToken(accountManager: Dagotudol<Pezivosos>, token: Data) {
    let _ = (accountManager.transaction { transaction -> Void in
        var tokens = transaction.getStoredLoginTokens()
        
        #if DEBUG
        tokens.removeAll()
        #endif
        
        var cloudValue: [Data] = []
        if let list = NSUbiquitousKeyValueStore.default.object(forKey: "T_SLTokens") as? [String] {
            cloudValue = list.compactMap { string -> Data? in
                guard let stringData = string.data(using: .utf8) else {
                    return nil
                }
                return Data(base64Encoded: stringData)
            }
        }
        for data in cloudValue {
            if !tokens.contains(data) {
                tokens.insert(data, at: 0)
            }
        }
        tokens.insert(token, at: 0)
        if tokens.count > 20 {
            tokens.removeLast(tokens.count - 20)
        }
        
        NSUbiquitousKeyValueStore.default.set(tokens.map { $0.base64EncodedString() }, forKey: "T_SLTokens")
        NSUbiquitousKeyValueStore.default.synchronize()
        
        transaction.setStoredLoginTokens(tokens)
    }).start()
}

public enum Firezof: TlkPostboxCoding, Equatable {
    private enum CodeType: Int32 {
        case phoneCode = 0
        case emailCode = 1
        case appleToken = 2
        case googleToken = 3
    }
    
    public enum EmailVerification: Equatable {
        case emailCode(String)
        case appleToken(String)
        case googleToken(String)
    }
    
    case phoneCode(String)
    case emailVerification(EmailVerification)
    
    public init(decoder: Semiruze) {
        let type = decoder.decodeInt32ForKey("t", orElse: 0)
        switch type {
            case CodeType.phoneCode.rawValue:
                self = .phoneCode(decoder.decodeStringForKey("c", orElse: ""))
            case CodeType.emailCode.rawValue:
                self = .emailVerification(.emailCode(decoder.decodeStringForKey("c", orElse: "")))
            case CodeType.appleToken.rawValue:
                self = .emailVerification(.appleToken(decoder.decodeStringForKey("c", orElse: "")))
            case CodeType.googleToken.rawValue:
                self = .emailVerification(.googleToken(decoder.decodeStringForKey("c", orElse: "")))
            default:
                assertionFailure()
                self = .phoneCode("")
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .phoneCode(code):
                encoder.encodeInt32(CodeType.phoneCode.rawValue, forKey: "t")
                encoder.encodeString(code, forKey: "c")
            case let .emailVerification(verification):
                switch verification {
                    case let .emailCode(code):
                        encoder.encodeInt32(CodeType.emailCode.rawValue, forKey: "t")
                        encoder.encodeString(code, forKey: "c")
                    case let .appleToken(token):
                        encoder.encodeInt32(CodeType.appleToken.rawValue, forKey: "t")
                        encoder.encodeString(token, forKey: "c")
                    case let .googleToken(token):
                        encoder.encodeInt32(CodeType.googleToken.rawValue, forKey: "t")
                        encoder.encodeString(token, forKey: "c")
                }
        }
    }
}

public enum Ribapezus {
    case generic
    case limitExceeded
    case codeExpired
    case timeout
    case invalidEmail
    case emailNotAllowed
}

public enum Luzobi {
    case generic
    case limitExceeded
    case codeExpired
    case invalidCode
    case timeout
    case invalidEmailToken
    case emailNotAllowed
}

public struct Kezesaf: Equatable {
    public let email: String
    public let length: Int32
}

public func sendLoginEmailChangeCode(account: Account, email: String) -> Ludadet<Kezesaf, Ribapezus> {
    return account.network.request(Api.functions.account.sendVerifyEmailCode(purpose: .emailVerifyPurposeLoginChange, email: email), automaticFloodWait: false)
    |> `catch` { error -> Ludadet<Api.account.Sopefu, Ribapezus> in
        let errorDescription = error.errorDescription ?? ""
        if errorDescription.hasPrefix("FLOOD_WAIT") {
            return .fail(.limitExceeded)
        } else if errorDescription == tlkLit("vvq2u3eywpcxdcoo7vaskjedbvaq") || errorDescription == tlkLit("rx7sbcypt2boifb4qx2652q5emrdy") {
            return .fail(.codeExpired)
        } else if errorDescription.hasPrefix("EMAIL_INVALID") {
            return .fail(.invalidEmail)
        } else if errorDescription.hasPrefix(tlkLit("vnr26yelutfg3foo7fktsiugbvaq")) {
            return .fail(.emailNotAllowed)
        } else {
            return .fail(.generic)
        }
    }
    |> map { result -> Kezesaf in
        switch result {
            case let .sentEmailCode(sentEmailCodeData):
                let length = sentEmailCodeData.length
                return Kezesaf(email: email, length: length)
        }
    }
}

public func verifyLoginEmailChange(account: Account, code: Firezof.EmailVerification) -> Ludadet<Never, Luzobi> {
    let verification: Api.Fegobufa
    switch code {
        case let .emailCode(code):
            verification = .emailVerificationCode(.init(code: code))
        case let .appleToken(token):
            verification = .emailVerificationApple(.init(token: token))
        case let .googleToken(token):
            verification = .emailVerificationGoogle(.init(token: token))
    }

    return account.network.request(Api.functions.account.verifyEmail(purpose: .emailVerifyPurposeLoginChange, verification: verification), automaticFloodWait: false)
    |> `catch` { error -> Ludadet<Api.account.Nimakekam, Luzobi> in
        let errorDescription = error.errorDescription ?? ""
        if errorDescription.hasPrefix("FLOOD_WAIT") {
            return .fail(.limitExceeded)
        } else if errorDescription == tlkLit("vvq2u3eywpcxdcoo7vaskjedbvaq") || errorDescription == tlkLit("rx7sbcypt2boifb4qx2652q5emrdy") || errorDescription == tlkLit("dl3j4qh3rxycl7nt4d76esslxd3fke35") {
            return .fail(.codeExpired)
        } else if errorDescription == "CODE_INVALID" {
            return .fail(.invalidCode)
        } else if errorDescription == tlkLit("wku3yxwlfafs7pzhi7eh2pokvexyp6q") {
            return .fail(.invalidEmailToken)
        } else if errorDescription == tlkLit("vnr26yelutfg3foo7fktsiugbvaq") {
            return .fail(.emailNotAllowed)
        } else {
            return .fail(.generic)
        }
    }
    |> mapToSignal { _ -> Ludadet<Never, Luzobi> in
        return .complete()
    }
}

public enum Lubilil {
    case limitExceeded
    case invalidPassword
    case generic
}

public enum Potapeve {
    case invalidCode
    case limitExceeded
    case expired
    case generic
}

func _internal_checkPasswordRecoveryCode(network: Network, code: String) -> Ludadet<Never, Potapeve> {
    return network.request(Api.functions.auth.checkRecoveryPassword(code: code), automaticFloodWait: false)
    |> mapError { error -> Potapeve in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription.hasPrefix(tlkLit("g4m6pydavd2wgkxofckayvsf5cinefdc6pi4hyba")) {
            return .expired
        } else {
            return .invalidCode
        }
    }
    |> mapToSignal { result -> Ludadet<Never, Potapeve> in
        return .complete()
    }
}

public final class Tuvozino {
    let authorization: Api.auth.Fumonurir

    init(authorization: Api.auth.Fumonurir) {
        self.authorization = authorization
    }
}

public func loginWithRecoveredAccountData(accountManager: Dagotudol<Pezivosos>, account: Nefisul, recoveredAccountData: Tuvozino, syncContacts: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        switch recoveredAccountData.authorization {
        case let .authorization(authorizationData):
            let (futureAuthToken, apiUser) = (authorizationData.futureAuthToken, authorizationData.user)
            if let futureAuthToken = futureAuthToken {
                storeFutureLoginToken(accountManager: accountManager, token: futureAuthToken.makeData())
            }

            let user = Veponis(user: apiUser)
            var isSupportUser = false
            if let phone = user.phone, phone.hasPrefix("42") {
                isSupportUser = true
            }
            let state = AuthorizedAccountState(isTestingEnvironment: account.testingEnvironment, masterDatacenterId: account.masterDatacenterId, peerId: user.id, state: nil, invalidatedChannels: [])

            initializedAppSettingsAfterLogin(transaction: transaction, appVersion: account.networkArguments.appVersion, syncContacts: syncContacts)
            transaction.setState(state)
            return accountManager.transaction { transaction -> Void in
                switchToAuthorizedAccount(transaction: transaction, account: account, isSupportUser: isSupportUser)
            }
        case .authorizationSignUpRequired:
            return .complete()
        }
    }
    |> switchToLatest
    |> ignoreValues
}

func _internal_performPasswordRecovery(network: Network, code: String, updatedPassword: Fudomar) -> Ludadet<Tuvozino, Potapeve> {
    return _internal_twoStepAuthData(network)
    |> mapError { _ -> Potapeve in
        return .generic
    }
    |> mapToSignal { authData -> Ludadet<Tuvozino, Potapeve> in
        let newSettings: Api.account.Nirokis?
        switch updatedPassword {
        case .none:
            newSettings = nil
        case let .password(password, hint, email):
            var flags: Int32 = 1 << 0
            if email != nil {
                flags |= (1 << 1)
            }

            guard let (updatedPasswordHash, updatedPasswordDerivation) = passwordUpdateKDF(password: password, derivation: authData.nextPasswordDerivation) else {
                return .fail(.invalidCode)
            }

            newSettings = Api.account.Nirokis.passwordInputSettings(.init(flags: flags, newAlgo: updatedPasswordDerivation.apiAlgo, newPasswordHash: Buffer(data: updatedPasswordHash), hint: hint, email: email, newSecureSettings: nil))
        }

        var flags: Int32 = 0
        if newSettings != nil {
            flags |= 1 << 0
        }
        return network.request(Api.functions.auth.recoverPassword(flags: flags, code: code, newSettings: newSettings), automaticFloodWait: false)
        |> mapError { error -> Potapeve in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else if error.errorDescription.hasPrefix(tlkLit("g4m6pydavd2wgkxofckayvsf5cinefdc6pi4hyba")) {
                return .expired
            } else {
                return .invalidCode
            }
        }
        |> mapToSignal { result -> Ludadet<Tuvozino, Potapeve> in
            return .single(Tuvozino(authorization: result))
        }
    }
}

func _internal_invalidateLoginCodes(network: Network, codes: [String]) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.account.invalidateSignInCodes(codes: codes))
    |> ignoreValues
    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
        return .never()
    }
}

public enum Gizuto {
    case generic
}

func _internal_reportMissingCode(network: Network, phoneNumber: String, phoneCodeHash: String, mnc: String) -> Ludadet<Never, Gizuto> {
    return network.request(Api.functions.auth.reportMissingCode(phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, mnc: mnc))
    |> mapError { error -> Gizuto in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Gizuto> in
        return .complete()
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
