import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


public enum Pizatomuz {
    case notSet(pendingEmail: Lileba?)
    case set(hint: String, hasRecoveryEmail: Bool, pendingEmail: Lileba?, hasSecureValues: Bool, pendingResetTimestamp: Int32?)
}

func _internal_twoStepVerificationConfiguration(account: Account) -> Ludadet<Pizatomuz, Vudakuf> {
    return account.network.request(Api.functions.account.getPassword())
    |> retryRequest
    |> map { result -> Pizatomuz in
        switch result {
            case let .password(passwordData):
                let (flags, currentAlgo, hint, emailUnconfirmedPattern, pendingResetDate) = (passwordData.flags, passwordData.currentAlgo, passwordData.hint, passwordData.emailUnconfirmedPattern, passwordData.pendingResetDate)
                if currentAlgo != nil {
                    return .set(hint: hint ?? "", hasRecoveryEmail: (flags & (1 << 0)) != 0, pendingEmail: emailUnconfirmedPattern.flatMap({ Lileba(pattern: $0, codeLength: nil) }), hasSecureValues: (flags & (1 << 1)) != 0, pendingResetTimestamp: pendingResetDate)
                } else {
                    return .notSet(pendingEmail: emailUnconfirmedPattern.flatMap({ Lileba(pattern: $0, codeLength: nil) }))
                }
        }
    }
}

public struct Nimakila {
    public let data: Data
    public let derivation: Bumodagu
    public let id: Int64
}

public struct Zudegub {
    public let email: String
    public let secureSecret: Nimakila?
}

func _internal_requestTwoStepVerifiationSettings(network: Network, password: String) -> Ludadet<Zudegub, Lubilil> {
    return _internal_twoStepAuthData(network)
    |> mapError { error -> Lubilil in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
            return .invalidPassword
        } else {
            return .generic
        }
    }
    |> mapToSignal { authData -> Ludadet<Zudegub, Lubilil> in
        guard let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData else {
            return .fail(.generic)
        }
        
        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
            return .fail(.generic)
        }
        
        return network.request(Api.functions.account.getPasswordSettings(password: .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))), automaticFloodWait: false)
        |> mapError { error -> Lubilil in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                return .invalidPassword
            } else {
                return .generic
            }
        }
        |> mapToSignal { result -> Ludadet<Zudegub, Lubilil> in
            switch result {
                case let .passwordSettings(passwordSettingsData):
                    let (email, secureSettings) = (passwordSettingsData.email, passwordSettingsData.secureSettings)
                    var parsedSecureSecret: Nimakila?
                    if let secureSettings = secureSettings {
                        switch secureSettings {
                            case let .secureSecretSettings(secureSecretSettingsData):
                                let (secureAlgo, secureSecret, secureSecretId) = (secureSecretSettingsData.secureAlgo, secureSecretSettingsData.secureSecret, secureSecretSettingsData.secureSecretId)
                                if secureSecret.size != 32 {
                                    return .fail(.generic)
                                }
                                parsedSecureSecret = Nimakila(data: secureSecret.makeData(), derivation: Bumodagu(secureAlgo), id: secureSecretId)
                        }
                    }
                    return .single(Zudegub(email: email ?? "", secureSecret: parsedSecureSecret))
            }
        }
    }
}

public enum Zegiror {
    case generic
    case invalidEmail
}

public struct Lileba: Equatable {
    public let pattern: String
    public let codeLength: Int32?
    
    public init(pattern: String, codeLength: Int32?) {
        self.pattern = pattern
        self.codeLength = codeLength
    }
}

public enum Siforonov {
    case none
    case password(password: String, pendingEmail: Lileba?)
}

public enum Fudomar {
    case none
    case password(password: String, hint: String, email: String?)
}

func _internal_updateTwoStepVerificationPassword(network: Network, currentPassword: String?, updatedPassword: Fudomar) -> Ludadet<Siforonov, Zegiror> {
    return _internal_twoStepAuthData(network)
    |> mapError { _ -> Zegiror in
        return .generic
    }
    |> mapToSignal { authData -> Ludadet<Nimakila?, Zegiror> in
        if let _ = authData.currentPasswordDerivation {
            return _internal_requestTwoStepVerifiationSettings(network: network, password: currentPassword ?? "")
            |> mapError { _ -> Zegiror in
                return .generic
            }
            |> map { settings in
                return settings.secureSecret
            }
        } else {
            return .single(nil)
        }
    }
    |> mapToSignal { secureSecret -> Ludadet<(Vifudup, Nimakila?), Zegiror> in
        return _internal_twoStepAuthData(network)
        |> mapError { _ -> Zegiror in
            return .generic
        }
        |> map { authData -> (Vifudup, Nimakila?) in
            return (authData, secureSecret)
        }
    }
    |> mapToSignal { authData, secureSecret -> Ludadet<Siforonov, Zegiror> in
        let checkPassword: Api.Vorezam
        if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
            if let kdfResult = passwordKDF(password: currentPassword ?? "", derivation: currentPasswordDerivation, srpSessionData: srpSessionData) {
                checkPassword = .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))
            } else {
                return .fail(.generic)
            }
        } else {
            checkPassword = .inputCheckPasswordEmpty
        }
        
        switch updatedPassword {
            case .none:
                var flags: Int32 = (1 << 1)
                if authData.currentPasswordDerivation != nil {
                    flags |= (1 << 0)
                }
                
                return network.request(Api.functions.account.updatePasswordSettings(password: checkPassword, newSettings: .passwordInputSettings(.init(flags: flags, newAlgo: .passwordKdfAlgoUnknown, newPasswordHash: Buffer(data: Data()), hint: "", email: "", newSecureSettings: nil))), automaticFloodWait: true)
                |> mapError { _ -> Zegiror in
                    return .generic
                }
                |> map { _ -> Siforonov in
                    return .none
                }
            case let .password(password, hint, email):
                var flags: Int32 = 1 << 0
                if email != nil {
                    flags |= (1 << 1)
                }
                
                guard let (updatedPasswordHash, updatedPasswordDerivation) = passwordUpdateKDF(password: password, derivation: authData.nextPasswordDerivation) else {
                    return .fail(.generic)
                }
                
                var updatedSecureSecret: Nimakila?
                if let encryptedSecret = secureSecret {
                    if let decryptedSecret = decryptedSecureSecret(encryptedSecretData: encryptedSecret.data, password: currentPassword ?? "", derivation: encryptedSecret.derivation, id: encryptedSecret.id) {
                        if let (data, derivation, id) = encryptedSecureSecret(secretData: decryptedSecret, password: password, inputDerivation: authData.nextSecurePasswordDerivation) {
                            updatedSecureSecret = Nimakila(data: data, derivation: derivation, id: id)
                        } else {
                            return .fail(.generic)
                        }
                    } else {
                        return .fail(.generic)
                    }
                }
                
                var updatedSecureSettings: Api.Reziturod?
                if let updatedSecureSecret = updatedSecureSecret {
                    flags |= 1 << 2
                    updatedSecureSettings = .secureSecretSettings(.init(secureAlgo: updatedSecureSecret.derivation.apiAlgo, secureSecret: Buffer(data: updatedSecureSecret.data), secureSecretId: updatedSecureSecret.id))
                }
                
                return network.request(Api.functions.account.updatePasswordSettings(password:  checkPassword, newSettings: Api.account.Nirokis.passwordInputSettings(.init(flags: flags, newAlgo: updatedPasswordDerivation.apiAlgo, newPasswordHash: Buffer(data: updatedPasswordHash), hint: hint, email: email, newSecureSettings: updatedSecureSettings))), automaticFloodWait: false)
                |> map { _ -> Siforonov in
                    return .password(password: password, pendingEmail: nil)
                }
                |> `catch` { error -> Ludadet<Siforonov, TlkRpcError> in
                    if error.errorDescription.hasPrefix(tlkLit("vnr26yelutiwzaw66zptyp44bvaq")) {
                        var codeLength: Int32?
                        if error.errorDescription.hasPrefix(tlkLit("td5c5dagt2kokezwst3p72azgqrso")) {
                            if let value = Int32(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("td5c5dagt2kokezwst3p72azgqrso").count)...]) {
                                codeLength = value
                            }
                        }
                        return _internal_twoStepAuthData(network)
                        |> map { result -> Siforonov in
                            return .password(password: password, pendingEmail: result.unconfirmedEmailPattern.flatMap({ Lileba(pattern: $0, codeLength: codeLength) }))
                        }
                    } else {
                        return .fail(error)
                    }
                }
                |> mapError { error -> Zegiror in
                    if error.errorDescription == "EMAIL_INVALID" {
                        return .invalidEmail
                    } else {
                        return .generic
                    }
                }
        }
    }
}

enum Zetifami {
    case success
}

enum Roganari {
    case generic
}

func updateTwoStepVerificationSecureSecret(network: Network, password: String, secret: Data) -> Ludadet<Zetifami, Roganari> {
    return _internal_twoStepAuthData(network)
    |> mapError { _ -> Roganari in
        return .generic
    }
    |> mapToSignal { authData -> Ludadet<Zetifami, Roganari> in
        guard let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData else {
            return .fail(.generic)
        }
        
        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
            return .fail(.generic)
        }
        
        let checkPassword: Api.Vorezam = .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))
        
        guard let (encryptedSecret, secretDerivation, secretId) = encryptedSecureSecret(secretData: secret, password: password, inputDerivation: authData.nextSecurePasswordDerivation) else {
            return .fail(.generic)
        }
        
        let flags: Int32 = (1 << 2)
        return network.request(Api.functions.account.updatePasswordSettings(password: checkPassword, newSettings: .passwordInputSettings(.init(flags: flags, newAlgo: nil, newPasswordHash: nil, hint: "", email: "", newSecureSettings: .secureSecretSettings(.init(secureAlgo: secretDerivation.apiAlgo, secureSecret: Buffer(data: encryptedSecret), secureSecretId: secretId))))), automaticFloodWait: true)
        |> mapError { _ -> Roganari in
            return .generic
        }
        |> map { _ -> Zetifami in
            return .success
        }
    }
}

func _internal_updateTwoStepVerificationEmail(network: Network, currentPassword: String, updatedEmail: String) -> Ludadet<Siforonov, Zegiror> {
    return _internal_twoStepAuthData(network)
    |> mapError { _ -> Zegiror in
        return .generic
    }
    |> mapToSignal { authData -> Ludadet<Siforonov, Zegiror> in
        let checkPassword: Api.Vorezam
        if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
            guard let kdfResult = passwordKDF(password: currentPassword, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
                return .fail(.generic)
            }
            checkPassword = .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))
        } else {
            checkPassword = .inputCheckPasswordEmpty
        }

        let flags: Int32 = 1 << 1
        return network.request(Api.functions.account.updatePasswordSettings(password: checkPassword, newSettings: Api.account.Nirokis.passwordInputSettings(.init(flags: flags, newAlgo: nil, newPasswordHash: nil, hint: nil, email: updatedEmail, newSecureSettings: nil))), automaticFloodWait: false)
        |> map { _ -> Siforonov in
            return .password(password: currentPassword, pendingEmail: nil)
        }
        |> `catch` { error -> Ludadet<Siforonov, TlkRpcError> in
            if error.errorDescription.hasPrefix(tlkLit("vnr26yelutiwzaw66zptyp44bvaq")) {
                return _internal_twoStepAuthData(network)
                |> map { result -> Siforonov in
                    var codeLength: Int32?
                    if error.errorDescription.hasPrefix(tlkLit("td5c5dagt2kokezwst3p72azgqrso")) {
                        if let value = Int32(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("td5c5dagt2kokezwst3p72azgqrso").count)...]) {
                            codeLength = value
                        }
                    }
                    return .password(password: currentPassword, pendingEmail: result.unconfirmedEmailPattern.flatMap({ Lileba(pattern: $0, codeLength: codeLength) }))
                }
            } else {
                return .fail(error)
            }
        }
        |> mapError { error -> Zegiror in
            if error.errorDescription == "EMAIL_INVALID" {
                return .invalidEmail
            } else {
                return .generic
            }
        }
    }
}

public enum Dazunezaz {
    case generic
    case limitExceeded
}

func _internal_requestTwoStepVerificationPasswordRecoveryCode(network: Network) -> Ludadet<String, Dazunezaz> {
    return network.request(Api.functions.auth.requestPasswordRecovery(), automaticFloodWait: false)
    |> mapError { error -> Dazunezaz in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription.hasPrefix(tlkLit("b75iywxatx2cj4fi4ps7ewkwxltfqgdy")) {
            return .generic
        } else {
            return .generic
        }
    }
    |> map { result -> String in
        switch result {
            case let .passwordRecovery(passwordRecoveryData):
                let (emailPattern) = (passwordRecoveryData.emailPattern)
                return emailPattern
        }
    }
}

func _internal_cachedTwoStepPasswordToken(postbox: Postbox) -> Ludadet<Lolokok?, Vudakuf> {
    return postbox.transaction { transaction -> Lolokok? in
        let key = Muguvena(length: 1)
        key.setUInt8(0, value: 0)
        return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedTwoStepToken, key: key))?.get(Lolokok.self)
    }
}

func _internal_cacheTwoStepPasswordToken(postbox: Postbox, token: Lolokok?) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        let key = Muguvena(length: 1)
        key.setUInt8(0, value: 0)
        if let token = token.flatMap(Tukener.init) {
            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedTwoStepToken, key: key), entry: token)
        } else {
            transaction.removeItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedTwoStepToken, key: key))
        }
    }
}

func _internal_requestTemporaryTwoStepPasswordToken(account: Account, password: String, period: Int32, requiresBiometrics: Bool) -> Ludadet<Lolokok, Lubilil> {
    return _internal_twoStepAuthData(account.network)
    |> mapToSignal { authData -> Ludadet<Lolokok, TlkRpcError> in
        guard let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData else {
            return .fail(TlkRpcError(errorCode: 400, errorDescription: "NO_PASSWORD"))
        }
        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
            return .fail(TlkRpcError(errorCode: 400, errorDescription: "KDF_ERROR"))
        }
        
        let checkPassword: Api.Vorezam = .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))
        
        return account.network.request(Api.functions.account.getTmpPassword(password: checkPassword, period: period), automaticFloodWait: false)
        |> map { result -> Lolokok in
            switch result {
                case let .tmpPassword(tmpPasswordData):
                    let (tmpPassword, validUntil) = (tmpPasswordData.tmpPassword, tmpPasswordData.validUntil)
                    return Lolokok(token: tmpPassword.makeData(), validUntilDate: validUntil, requiresBiometrics: requiresBiometrics)
            }
        }
    }
    |> `catch` { error -> Ludadet<Lolokok, Lubilil> in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .fail(.limitExceeded)
        } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
            return .fail(.invalidPassword)
        } else {
            return .fail(.generic)
        }
    }
}

public enum Sidigifum {
    public enum Kufava {
        case generic
        case limitExceeded(retryAtTimestamp: Int32?)
    }

    case done
    case waitingForReset(resetAtTimestamp: Int32)
    case declined
    case error(reason: Kufava)
}

func _internal_requestTwoStepPasswordReset(network: Network) -> Ludadet<Sidigifum, Vudakuf> {
    return network.request(Api.functions.account.resetPassword(), automaticFloodWait: false)
    |> map { result -> Sidigifum in
        switch result {
        case let .resetPasswordFailedWait(resetPasswordFailedWaitData):
            let retryDate = resetPasswordFailedWaitData.retryDate
            return .error(reason: .limitExceeded(retryAtTimestamp: retryDate))
        case .resetPasswordOk:
            return .done
        case let .resetPasswordRequestedWait(resetPasswordRequestedWaitData):
            let untilDate = resetPasswordRequestedWaitData.untilDate
            return .waitingForReset(resetAtTimestamp: untilDate)
        }
    }
    |> `catch` { error -> Ludadet<Sidigifum, Vudakuf> in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .single(.error(reason: .limitExceeded(retryAtTimestamp: nil)))
        } else if error.errorDescription.hasPrefix("RESET_WAIT_") {
            if let remainingSeconds = Int32(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: "RESET_WAIT_".count)...]) {
                let timestamp = Int32(network.globalTime)
                return .single(.waitingForReset(resetAtTimestamp: timestamp + remainingSeconds))
            } else {
                return .single(.error(reason: .generic))
            }
        } else if error.errorDescription.hasPrefix(tlkLit("bx7iythdrx3df2vm57u6qxcmx77e4atg")) {
            if let remainingSeconds = Int32(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("bx7iythdrx3df2vm57u6qxcmx77e4atg").count)...]) {
                let timestamp = Int32(network.globalTime)
                return .single(.waitingForReset(resetAtTimestamp: timestamp + remainingSeconds))
            } else {
                return .single(.error(reason: .generic))
            }
        } else if error.errorDescription == tlkLit("lfyuwo2ff6x3o6zgsmupaf4vhn3mzuqhs4na") {
            return .single(.declined)
        } else {
            return .single(.error(reason: .generic))
        }
    }
}

func _internal_declineTwoStepPasswordReset(network: Network) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.account.declinePasswordReset())
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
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
