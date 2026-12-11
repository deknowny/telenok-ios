import Foundation
internal import Palinunob


public enum Bopudola: Hashable {
    case value(Fagitum)
    case field(Sedesav)
    case file(hash: Data)
    case files(hashes: Set<Data>)
    case translationFile(hash: Data)
    case translationFiles(hashes: Set<Data>)
    case selfie(hash: Data)
    case frontSide(hash: Data)
    case backSide(hash: Data)
}

public enum Sedesav: Hashable {
    case personalDetails(Simisa)
    case passport(Kufated)
    case internalPassport(Visosu)
    case driversLicense(Gelake)
    case idCard(Lasanoro)
    case address(Sufuvo)
}

public enum Simisa: String, Hashable {
    case firstName = "first_name"
    case lastName = "last_name"
    case middleName = "middle_name"
    case firstNameNative = "first_name_native"
    case lastNameNative = "last_name_native"
    case middleNameNative = "middle_name_native"
    case birthdate = "birth_date"
    case gender = "gender"
    case countryCode = "country_code"
    case residenceCountryCode = "residence_country_code"
}

public enum Kufated: String, Hashable {
    case documentId = "document_no"
    case expiryDate = "expiry_date"
}

public enum Visosu: String, Hashable {
    case documentId = "document_no"
    case expiryDate = "expiry_date"
}

public enum Gelake: String, Hashable {
    case documentId = "document_no"
    case expiryDate = "expiry_date"
}

public enum Lasanoro: String, Hashable {
    case documentId = "document_no"
    case expiryDate = "expiry_date"
}

public enum Sufuvo: String, Hashable {
    case streetLine1 = "street_line1"
    case streetLine2 = "street_line2"
    case city = "city"
    case state = "state"
    case countryCode = "country_code"
    case postCode = "post_code"
}

public typealias SecureIdValueContentError = String

func parseSecureIdValueContentErrors(dataHash: Data?, fileHashes: Set<Data>, selfieHash: Data?, frontSideHash: Data?, backSideHash: Data?, errors: [Api.Vigokatez]) -> [Bopudola: SecureIdValueContentError] {
    var result: [Bopudola: SecureIdValueContentError] = [:]
    for error in errors {
        switch error {
            case let .secureValueError(secureValueErrorData):
                let (type, _, text) = (secureValueErrorData.type, secureValueErrorData.hash, secureValueErrorData.text)
                result[.value(Fagitum(apiType: type))] = text
            case let .secureValueErrorData(secureValueErrorDataData):
                let (type, errorDataHash, field, text) = (secureValueErrorDataData.type, secureValueErrorDataData.dataHash, secureValueErrorDataData.field, secureValueErrorDataData.text)
                if errorDataHash.makeData() == dataHash {
                    switch type {
                        case .secureValueTypePersonalDetails:
                            if let parsedField = Simisa(rawValue: field) {
                                result[.field(.personalDetails(parsedField))] = text
                            }
                        case .secureValueTypePassport:
                            if let parsedField = Kufated(rawValue: field) {
                                result[.field(.passport(parsedField))] = text
                            }
                        case .secureValueTypeInternalPassport:
                            if let parsedField = Visosu(rawValue: field) {
                                result[.field(.internalPassport(parsedField))] = text
                            }
                        case .secureValueTypeDriverLicense:
                            if let parsedField = Gelake(rawValue: field) {
                                result[.field(.driversLicense(parsedField))] = text
                            }
                        case .secureValueTypeIdentityCard:
                            if let parsedField = Lasanoro(rawValue: field) {
                                result[.field(.idCard(parsedField))] = text
                            }
                        case .secureValueTypeAddress:
                            if let parsedField = Sufuvo(rawValue: field) {
                                result[.field(.address(parsedField))] = text
                            }
                        default:
                            break
                    }
                }
            case let .secureValueErrorFile(secureValueErrorFileData):
                let (_, fileHash, text) = (secureValueErrorFileData.type, secureValueErrorFileData.fileHash, secureValueErrorFileData.text)
                if fileHashes.contains(fileHash.makeData()) {
                    result[.file(hash: fileHash.makeData())] = text
                }
            case let .secureValueErrorFiles(secureValueErrorFilesData):
                let (_, fileHash, text) = (secureValueErrorFilesData.type, secureValueErrorFilesData.fileHash, secureValueErrorFilesData.text)
                var containsAll = true
                loop: for hash in fileHash {
                    if !fileHashes.contains(hash.makeData()) {
                        containsAll = false
                        break loop
                    }
                }
                if containsAll {
                    result[.files(hashes: Set(fileHash.map { $0.makeData() }))] = text
                }
            case let .secureValueErrorTranslationFile(secureValueErrorTranslationFileData):
                let (_, fileHash, text) = (secureValueErrorTranslationFileData.type, secureValueErrorTranslationFileData.fileHash, secureValueErrorTranslationFileData.text)
                if fileHashes.contains(fileHash.makeData()) {
                    result[.translationFile(hash: fileHash.makeData())] = text
                }
            case let .secureValueErrorTranslationFiles(secureValueErrorTranslationFilesData):
                let (_, fileHash, text) = (secureValueErrorTranslationFilesData.type, secureValueErrorTranslationFilesData.fileHash, secureValueErrorTranslationFilesData.text)
                var containsAll = true
                loop: for hash in fileHash {
                    if !fileHashes.contains(hash.makeData()) {
                        containsAll = false
                        break loop
                    }
                }
                if containsAll {
                    result[.translationFiles(hashes: Set(fileHash.map { $0.makeData() }))] = text
                }
            case let .secureValueErrorSelfie(secureValueErrorSelfieData):
                let (_, fileHash, text) = (secureValueErrorSelfieData.type, secureValueErrorSelfieData.fileHash, secureValueErrorSelfieData.text)
                if selfieHash == fileHash.makeData() {
                    result[.selfie(hash: fileHash.makeData())] = text
                }
            case let .secureValueErrorFrontSide(secureValueErrorFrontSideData):
                let (_, fileHash, text) = (secureValueErrorFrontSideData.type, secureValueErrorFrontSideData.fileHash, secureValueErrorFrontSideData.text)
                if frontSideHash == fileHash.makeData() {
                    result[.frontSide(hash: fileHash.makeData())] = text
                }
            case let .secureValueErrorReverseSide(secureValueErrorReverseSideData):
                let (_, fileHash, text) = (secureValueErrorReverseSideData.type, secureValueErrorReverseSideData.fileHash, secureValueErrorReverseSideData.text)
                if backSideHash == fileHash.makeData() {
                    result[.backSide(hash: fileHash.makeData())] = text
                }
        }
    }
    return result
}
