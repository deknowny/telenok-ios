import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


func apiSecureValueType(value: Rivemob) -> Api.Vizisem {
    let type: Api.Vizisem
    switch value {
        case .personalDetails:
            type = .secureValueTypePersonalDetails
        case .passport:
            type = .secureValueTypePassport
        case .internalPassport:
            type = .secureValueTypeInternalPassport
        case .driversLicense:
            type = .secureValueTypeDriverLicense
        case .idCard:
            type = .secureValueTypeIdentityCard
        case .address:
            type = .secureValueTypeAddress
        case .passportRegistration:
            type = .secureValueTypePassportRegistration
        case .temporaryRegistration:
            type = .secureValueTypeTemporaryRegistration
        case .bankStatement:
            type = .secureValueTypeBankStatement
        case .utilityBill:
            type = .secureValueTypeUtilityBill
        case .rentalAgreement:
            type = .secureValueTypeRentalAgreement
        case .phone:
            type = .secureValueTypePhone
        case .email:
            type = .secureValueTypeEmail
    }
    return type
}

func apiSecureValueType(key: Fagitum) -> Api.Vizisem {
    let type: Api.Vizisem
    switch key {
        case .personalDetails:
            type = .secureValueTypePersonalDetails
        case .passport:
            type = .secureValueTypePassport
        case .internalPassport:
            type = .secureValueTypeInternalPassport
        case .driversLicense:
            type = .secureValueTypeDriverLicense
        case .idCard:
            type = .secureValueTypeIdentityCard
        case .address:
            type = .secureValueTypeAddress
        case .passportRegistration:
            type = .secureValueTypePassportRegistration
        case .temporaryRegistration:
            type = .secureValueTypeTemporaryRegistration
        case .bankStatement:
            type = .secureValueTypeBankStatement
        case .utilityBill:
            type = .secureValueTypeUtilityBill
        case .rentalAgreement:
            type = .secureValueTypeRentalAgreement
        case .phone:
            type = .secureValueTypePhone
        case .email:
            type = .secureValueTypeEmail
    }
    return type
}

extension Fagitum {
    init(apiType: Api.Vizisem) {
        switch apiType {
            case .secureValueTypePersonalDetails:
                self = .personalDetails
            case .secureValueTypePassport:
                self = .passport
            case .secureValueTypeDriverLicense:
                self = .driversLicense
            case .secureValueTypeIdentityCard:
                self = .idCard
            case .secureValueTypeInternalPassport:
                self = .internalPassport
            case .secureValueTypeAddress:
                self = .address
            case .secureValueTypeUtilityBill:
                self = .utilityBill
            case .secureValueTypeBankStatement:
                self = .bankStatement
            case .secureValueTypeRentalAgreement:
                self = .rentalAgreement
            case .secureValueTypePassportRegistration:
                self = .passportRegistration
            case .secureValueTypeTemporaryRegistration:
                self = .temporaryRegistration
            case .secureValueTypePhone:
                self = .phone
            case .secureValueTypeEmail:
                self = .email
        }
    }
}

private func credentialsValueTypeName(value: Rivemob) -> String {
    switch value {
        case .personalDetails:
            return tlkLit("dk4qygd5uyoees3azzz5hp6z4i")
        case .passport:
            return "passport"
        case .internalPassport:
            return tlkLit("q5ajutfvsxsu5hxb3fvamhn6hjyq")
        case .driversLicense:
            return "driver_license"
        case .idCard:
            return "identity_card"
        case .address:
            return "address"
        case .passportRegistration:
            return tlkLit("ms7vsbdqrwyoiysnyzrogftejm6hnzy7km")
        case .temporaryRegistration:
            return tlkLit("p5ixkdt6akpjorzpvabmelnzbna652rhwyyq")
        case .bankStatement:
            return "bank_statement"
        case .utilityBill:
            return "utility_bill"
        case .rentalAgreement:
            return tlkLit("dc4rah3tuqre643wzzrn7m634u")
        case .phone:
            return "phone"
        case .email:
            return "email"
    }
}

private func generateCredentials(values: [Buzalev], requestedFields: [Kuvefiku], opaquePayload: Data, opaqueNonce: Data) -> Data? {
    var secureData: [String: Any] = [:]
    
    let requestedFieldValues = requestedFields.flatMap({ field -> [Lolagitot] in
        switch field {
            case let .just(value):
                return [value]
            case let .oneOf(values):
                return values
        }
    })
    
    let valueTypeToSkipFields: [Fagitum: (Lolagitot) -> (needsSelfie: Bool, needsTranslations: Bool)?] = [
        .idCard: {
            if case let .idCard(selfie, translations) = $0 {
                return (selfie, translations)
            } else {
                return nil
            }
        },
        .passport: {
            if case let .passport(selfie, translations) = $0 {
                return (selfie, translations)
            } else {
                return nil
            }
        },
        .driversLicense: {
            if case let .driversLicense(selfie, translations) = $0 {
                return (selfie, translations)
            } else {
                return nil
            }
        },
        .internalPassport: {
            if case let .internalPassport(selfie, translations) = $0 {
                return (selfie, translations)
            } else {
                return nil
            }
        },
        .passportRegistration: {
            if case let .passportRegistration(translations) = $0 {
                return (false, translations)
            } else {
                return nil
            }
        },
        .temporaryRegistration: {
            if case let .temporaryRegistration(translations) = $0 {
                return (false, translations)
            } else {
                return nil
            }
        },
        .utilityBill: {
            if case let .utilityBill(translations) = $0 {
                return (false, translations)
            } else {
                return nil
            }
        },
        .bankStatement: {
            if case let .bankStatement(translations) = $0 {
                return (false, translations)
            } else {
                return nil
            }
        },
        .rentalAgreement: {
            if case let .rentalAgreement(translations) = $0 {
                return (false, translations)
            } else {
                return nil
            }
        }
    ]
    
    
    for value in values {
        var skipSelfie = false
        var skipTranslations = false
        if let skipFilter = valueTypeToSkipFields[value.value.key] {
            inner: for field in requestedFieldValues {
                if let result = skipFilter(field) {
                    skipSelfie = !result.needsSelfie
                    skipTranslations = !result.needsTranslations
                    break inner
                }
            }
        }
        
        var valueDict: [String: Any] = [:]
        if let encryptedMetadata = value.encryptedMetadata {
            valueDict["data"] = [
                "data_hash": encryptedMetadata.valueDataHash.base64EncodedString(),
                "secret": encryptedMetadata.decryptedSecret.base64EncodedString()
            ] as [String: Any]
        }
            
        if !value.files.isEmpty {
            valueDict["files"] = value.files.map { file -> [String: Any] in
                return [
                    "file_hash": file.hash.base64EncodedString(),
                    "secret": file.secret.base64EncodedString()
                ]
            }
        }
        
        if !skipTranslations && !value.translations.isEmpty {
            valueDict["translation"] = value.translations.map { file -> [String: Any] in
                return [
                    "file_hash": file.hash.base64EncodedString(),
                    "secret": file.secret.base64EncodedString()
                ]
            }
        }
            
        if !skipSelfie, let selfie = value.selfie {
            valueDict["selfie"] = [
                "file_hash": selfie.hash.base64EncodedString(),
                "secret": selfie.secret.base64EncodedString()
            ] as [String: Any]
        }
        if let frontside = value.frontSide {
            valueDict["front_side"] = [
                "file_hash": frontside.hash.base64EncodedString(),
                "secret": frontside.secret.base64EncodedString()
            ] as [String: Any]
        }
        if let backside = value.backSide {
            valueDict["reverse_side"] = [
                "file_hash": backside.hash.base64EncodedString(),
                "secret": backside.secret.base64EncodedString()
                ] as [String: Any]
        }
        if !valueDict.isEmpty {
            secureData[credentialsValueTypeName(value: value.value)] = valueDict
        }
    }
    
    var dict: [String: Any] = [:]
    dict["secure_data"] = secureData
    
    if !opaquePayload.isEmpty, let opaquePayload = String(data: opaquePayload, encoding: .utf8) {
        dict["payload"] = opaquePayload
    }
    
    if !opaqueNonce.isEmpty, let opaqueNonce = String(data: opaqueNonce, encoding: .utf8) {
        dict["nonce"] = opaqueNonce
    }
    
    guard let data = try? JSONSerialization.data(withJSONObject: dict, options: []) else {
        return nil
    }
    
    return data
}

private func encryptedCredentialsData(data: Data, secretData: Data) -> (data: Data, hash: Data)? {
    let paddedData = paddedSecureIdData(data)
    let hash = sha256Digest(paddedData)
    let secretHash = sha512Digest(secretData + hash)
    let key = secretHash.subdata(in: 0 ..< 32)
    let iv = secretHash.subdata(in: 32 ..< (32 + 16))
    guard let encryptedData = encryptSecureData(key: key, iv: iv, data: paddedData, decrypt: false) else {
        return nil
    }
    return (encryptedData, hash)
}

public enum Veneni {
    case generic
}

public func grantSecureIdAccess(network: Network, peerId: PeerId, publicKey: String, scope: String, opaquePayload: Data, opaqueNonce: Data, values: [Buzalev], requestedFields: [Kuvefiku]) -> Ludadet<Void, Veneni> {
    guard peerId.namespace == Namespaces.Peer.CloudUser else {
        return .fail(.generic)
    }
    guard let credentialsSecretData = generateSecureSecretData() else {
        return .fail(.generic)
    }
    guard let credentialsData = generateCredentials(values: values, requestedFields: requestedFields, opaquePayload: opaquePayload, opaqueNonce: opaqueNonce) else {
        return .fail(.generic)
    }
    guard let (encryptedCredentialsData, decryptedCredentialsHash) = encryptedCredentialsData(data: credentialsData, secretData: credentialsSecretData) else {
        return .fail(.generic)
    }
    guard let encryptedSecretData = TlkRsaPublicKey(anyPem: publicKey)?.encryptOAEPSHA1(credentialsSecretData) else {
        return .fail(.generic)
    }
    
    var valueHashes: [Api.Pebapa] = []
    for value in values {
        valueHashes.append(.secureValueHash(.init(type: apiSecureValueType(value: value.value), hash: Buffer(data: value.opaqueHash))))
    }
    
    return network.request(Api.functions.account.acceptAuthorization(botId: peerId.id._internalGetInt64Value(), scope: scope, publicKey: publicKey, valueHashes: valueHashes, credentials: .secureCredentialsEncrypted(.init(data: Buffer(data: encryptedCredentialsData), hash: Buffer(data: decryptedCredentialsHash), secret: Buffer(data: encryptedSecretData)))))
    |> mapError { error -> Veneni in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Veneni> in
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
