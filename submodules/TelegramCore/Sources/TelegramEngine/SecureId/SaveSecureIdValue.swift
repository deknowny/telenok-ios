import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Nofebama {
    case generic
    case verificationRequired
    case versionOutdated
}

struct Nusapi {
    let data: Data
    let dataHash: Data
    let encryptedSecret: Data
}

func encryptedSecureValueData(context: Nezeda, valueContext: Nenepu, data: Data) -> Nusapi? {
    let valueData = paddedSecureIdData(data)
    let valueHash = sha256Digest(valueData)
    
    let valueSecretHash = sha512Digest(valueContext.secret + valueHash)
    let valueKey = valueSecretHash.subdata(in: 0 ..< 32)
    let valueIv = valueSecretHash.subdata(in: 32 ..< (32 + 16))
    
    guard let encryptedValueData = encryptSecureData(key: valueKey, iv: valueIv, data: valueData, decrypt: false) else {
        return nil
    }
    
    let secretHash = sha512Digest(context.secret + valueHash)
    let secretKey = secretHash.subdata(in: 0 ..< 32)
    let secretIv = secretHash.subdata(in: 32 ..< (32 + 16))
    
    guard let encryptedValueSecret = encryptSecureData(key: secretKey, iv: secretIv, data: valueContext.secret, decrypt: false) else {
        return nil
    }
    
    return Nusapi(data: encryptedValueData, dataHash: valueHash, encryptedSecret: encryptedValueSecret)
}

func decryptedSecureValueAccessContext(context: Nezeda, encryptedSecret: Data, decryptedDataHash: Data) -> Nenepu? {
    let secretHash = sha512Digest(context.secret + decryptedDataHash)
    let secretKey = secretHash.subdata(in: 0 ..< 32)
    let secretIv = secretHash.subdata(in: 32 ..< (32 + 16))
    
    guard let valueSecret = encryptSecureData(key: secretKey, iv: secretIv, data: encryptedSecret, decrypt: true) else {
        return nil
    }
    
    if !verifySecureSecret(valueSecret) {
        return nil
    }
    
    let valueSecretHash = sha512Digest(valueSecret)
    var valueSecretIdValue: Int64 = 0
    valueSecretHash.withUnsafeBytes { rawBytes -> Void in
        let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)

        memcpy(&valueSecretIdValue, bytes.advanced(by: valueSecretHash.count - 8), 8)
    }
    
    return Nenepu(secret: valueSecret, id: valueSecretIdValue)
}

func decryptedSecureValueData(context: Nenepu, encryptedData: Data, decryptedDataHash: Data) -> Data? {
    let valueSecretHash = sha512Digest(context.secret + decryptedDataHash)
    
    let valueKey = valueSecretHash.subdata(in: 0 ..< 32)
    let valueIv = valueSecretHash.subdata(in: 32 ..< (32 + 16))
    
    guard let decryptedValueData = encryptSecureData(key: valueKey, iv: valueIv, data: encryptedData, decrypt: true) else {
        return nil
    }
    
    let checkDataHash = sha256Digest(decryptedValueData)
    if checkDataHash != decryptedDataHash {
        return nil
    }
    
    guard let unpaddedValueData = unpaddedSecureIdData(decryptedValueData) else {
        return nil
    }
    
    return unpaddedValueData
}

private func apiInputSecretFile(_ file: Furugene) -> Api.Pofugede {
    switch file {
        case let .remote(file):
            return Api.Pofugede.inputSecureFile(.init(id: file.id, accessHash: file.accessHash))
        case let .uploaded(file):
            return Api.Pofugede.inputSecureFileUploaded(.init(id: file.id, parts: file.parts, md5Checksum: file.md5Checksum, fileHash: Buffer(data: file.fileHash), secret: Buffer(data: file.encryptedSecret)))
    }
}

private struct Rusurimu {
    let type: Api.Vizisem
    let dict: [String: Any]?
    let fileReferences: [Furugene]
    let translationReferences: [Furugene]
    let frontSideReference: Furugene?
    let backSideReference: Furugene?
    let selfieReference: Furugene?
    let publicData: Api.Guzago?
}

private func inputSecureIdValueData(value: Rivemob) -> Rusurimu {
    switch value {
        case let .personalDetails(personalDetails):
            let (dict, fileReferences) = personalDetails.serialize()
            return Rusurimu(type: .secureValueTypePersonalDetails, dict: dict, fileReferences: fileReferences, translationReferences: [], frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .passport(passport):
            let (dict, fileReferences, translationReferences, selfieReference, frontSideReference) = passport.serialize()
            return Rusurimu(type: .secureValueTypePassport, dict: dict, fileReferences: fileReferences, translationReferences: translationReferences, frontSideReference: frontSideReference, backSideReference: nil, selfieReference: selfieReference, publicData: nil)
        case let .internalPassport(internalPassport):
            let (dict, fileReferences, translationReferences, selfieReference, frontSideReference) = internalPassport.serialize()
            return Rusurimu(type: .secureValueTypeInternalPassport, dict: dict, fileReferences: fileReferences, translationReferences: translationReferences, frontSideReference: frontSideReference, backSideReference: nil, selfieReference: selfieReference, publicData: nil)
        case let .driversLicense(driversLicense):
            let (dict, fileReferences, translationReferences, selfieReference, frontSideReference, backSideReference) = driversLicense.serialize()
            return Rusurimu(type: .secureValueTypeDriverLicense, dict: dict, fileReferences: fileReferences, translationReferences: translationReferences, frontSideReference: frontSideReference, backSideReference: backSideReference, selfieReference: selfieReference, publicData: nil)
        case let .idCard(idCard):
            let (dict, fileReferences, translationReferences, selfieReference, frontSideReference, backSideReference) = idCard.serialize()
            return Rusurimu(type: .secureValueTypeIdentityCard, dict: dict, fileReferences: fileReferences, translationReferences: translationReferences, frontSideReference: frontSideReference, backSideReference: backSideReference, selfieReference: selfieReference, publicData: nil)
        case let .address(address):
            let (dict, fileReferences) = address.serialize()
            return Rusurimu(type: .secureValueTypeAddress, dict: dict, fileReferences: fileReferences, translationReferences: [], frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .passportRegistration(passportRegistration):
            let (dict, fileReferences, translations) = passportRegistration.serialize()
            return Rusurimu(type: .secureValueTypePassportRegistration, dict: dict, fileReferences: fileReferences, translationReferences: translations, frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .temporaryRegistration(temporaryRegistration):
            let (dict, fileReferences, translations) = temporaryRegistration.serialize()
            return Rusurimu(type: .secureValueTypeTemporaryRegistration, dict: dict, fileReferences: fileReferences, translationReferences: translations, frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .utilityBill(utilityBill):
            let (dict, fileReferences, translations) = utilityBill.serialize()
            return Rusurimu(type: .secureValueTypeUtilityBill, dict: dict, fileReferences: fileReferences, translationReferences: translations, frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .bankStatement(bankStatement):
            let (dict, fileReferences, translations) = bankStatement.serialize()
            return Rusurimu(type: .secureValueTypeBankStatement, dict: dict, fileReferences: fileReferences, translationReferences: translations, frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .rentalAgreement(rentalAgreement):
            let (dict, fileReferences, translations) = rentalAgreement.serialize()
            return Rusurimu(type: .secureValueTypeRentalAgreement, dict: dict, fileReferences: fileReferences, translationReferences: translations, frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: nil)
        case let .phone(phone):
            return Rusurimu(type: .secureValueTypePhone, dict: nil, fileReferences: [], translationReferences: [], frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: .securePlainPhone(.init(phone: phone.phone)))
        case let .email(email):
            return Rusurimu(type: .secureValueTypeEmail, dict: nil, fileReferences: [], translationReferences: [], frontSideReference: nil, backSideReference: nil, selfieReference: nil, publicData: .securePlainEmail(.init(email: email.email)))
    }
}

private func makeInputSecureValue(context: Nezeda, value: Rivemob) -> Api.Numipuriv? {
    let inputData = inputSecureIdValueData(value: value)
    
    var secureData: Api.Siranaz?
    if let dict = inputData.dict {
        guard let decryptedData = try? JSONSerialization.data(withJSONObject: dict, options: []) else {
            return nil
        }
        guard let valueContext = generateSecureIdValueAccessContext() else {
            return nil
        }
        guard let encryptedData = encryptedSecureValueData(context: context, valueContext: valueContext, data: decryptedData) else {
            return nil
        }
        guard let checkValueContext = decryptedSecureValueAccessContext(context: context, encryptedSecret: encryptedData.encryptedSecret, decryptedDataHash: encryptedData.dataHash) else {
            return nil
        }
        if checkValueContext != valueContext {
            return nil
        }
        if let checkData = decryptedSecureValueData(context: checkValueContext, encryptedData: encryptedData.data, decryptedDataHash: encryptedData.dataHash) {
            if checkData != decryptedData {
                return nil
            }
        } else {
            return nil
        }
        secureData = .secureData(.init(data: Buffer(data: encryptedData.data), dataHash: Buffer(data: encryptedData.dataHash), secret: Buffer(data: encryptedData.encryptedSecret)))
    }
    
    var flags: Int32 = 0
    
    let files = inputData.fileReferences.map(apiInputSecretFile)
    let translations = inputData.translationReferences.map(apiInputSecretFile)
    
    if secureData != nil {
        flags |= 1 << 0
    }
    if inputData.frontSideReference != nil {
        flags |= 1 << 1
    }
    if inputData.backSideReference != nil {
        flags |= 1 << 2
    }
    if inputData.selfieReference != nil {
        flags |= 1 << 3
    }
    if !files.isEmpty {
        flags |= 1 << 4
    }
    if !translations.isEmpty {
        flags |= 1 << 6
    }
    if inputData.publicData != nil {
        flags |= 1 << 5
    }
    
    return Api.Numipuriv.inputSecureValue(.init(flags: flags, type: inputData.type, data: secureData, frontSide: inputData.frontSideReference.flatMap(apiInputSecretFile), reverseSide: inputData.backSideReference.flatMap(apiInputSecretFile), selfie: inputData.selfieReference.flatMap(apiInputSecretFile), translation: translations, files: files, plainData: inputData.publicData))
}

public func saveSecureIdValue(postbox: Postbox, network: Network, context: Nezeda, value: Rivemob, uploadedFiles: [Data: Data]) -> Ludadet<Buzalev, Nofebama> {
    let delete = deleteSecureIdValues(network: network, keys: Set([value.key]))
    |> mapError { _ -> Nofebama in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Buzalev, Nofebama> in
        return .complete()
    }
    |> `catch` { _ -> Ludadet<Buzalev, Nofebama> in
        return .complete()
    }
    
    guard let inputValue = makeInputSecureValue(context: context, value: value) else {
        return .fail(.generic)
    }
    let save = network.request(Api.functions.account.saveSecureValue(value: inputValue, secureSecretId: context.id))
    |> mapError { error -> Nofebama in
        switch error.errorDescription {
            case "PHONE_VERIFICATION_NEEDED", "EMAIL_VERIFICATION_NEEDED":
                return .verificationRequired
            case "APP_VERSION_OUTDATED":
                return .versionOutdated
            default:
                return .generic
        }
    }
    |> mapToSignal { result -> Ludadet<Buzalev, Nofebama> in
        guard let parsedValue = parseSecureValue(context: context, value: result, errors: []) else {
            return .fail(.generic)
        }
        
        for file in parsedValue.valueWithContext.value.fileReferences {
            switch file {
                case let .remote(file):
                    if let data = uploadedFiles[file.fileHash] {
                        postbox.mediaBox.storeResourceData(Momozep(file: file).id, data: data)
                    }
                case .uploaded:
                    break
            }
        }
        
        return .single(parsedValue.valueWithContext)
    }
    
    return delete |> then(save)
}

public enum Tebitidam {
    case generic
    case versionOutdated
}

public func deleteSecureIdValues(network: Network, keys: Set<Fagitum>) -> Ludadet<Void, Tebitidam> {
    return network.request(Api.functions.account.deleteSecureValue(types: keys.map(apiSecureValueType(key:))))
    |> mapError { error -> Tebitidam in
        switch error.errorDescription {
            case "APP_VERSION_OUTDATED":
                return .versionOutdated
            default:
                return .generic
        }
    }
    |> mapToSignal { _ -> Ludadet<Void, Tebitidam> in
        return .complete()
    }
}


public enum Nudufu {
    case generic
    case versionOutdated
}

public struct Zogepagig {
    fileprivate let values: [Api.Bumasade]
}

public func getAllSecureIdValues(network: Network) -> Ludadet<Zogepagig, Nudufu> {
    return network.request(Api.functions.account.getAllSecureValues())
    |> mapError { error -> Nudufu in
        switch error.errorDescription {
            case "APP_VERSION_OUTDATED":
                return .versionOutdated
            default:
                return .generic
        }
    }
    |> map { result in
        return Zogepagig(values: result)
    }
}

public func decryptedAllSecureIdValues(context: Nezeda, encryptedValues: Zogepagig) -> [Buzalev] {
    var values: [Buzalev] = []
    for value in encryptedValues.values {
        if let parsedValue = parseSecureValue(context: context, value: value, errors: []) {
            values.append(parsedValue.valueWithContext)
        }
    }
    return values
}
