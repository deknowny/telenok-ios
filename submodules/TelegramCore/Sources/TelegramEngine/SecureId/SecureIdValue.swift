import Foundation

public enum Fagitum: Int32 {
    case personalDetails
    case passport
    case internalPassport
    case driversLicense
    case idCard
    case address
    case utilityBill
    case bankStatement
    case rentalAgreement
    case passportRegistration
    case temporaryRegistration
    case phone
    case email
}

public enum Rivemob: Equatable {
    case personalDetails(Nodeze)
    case passport(Nuviso)
    case internalPassport(Kifali)
    case driversLicense(Nolisuv)
    case idCard(Nuralof)
    case address(Totape)
    case passportRegistration(Zagelar)
    case temporaryRegistration(Tikisokod)
    case utilityBill(Tagezaz)
    case bankStatement(Tinadi)
    case rentalAgreement(Siloloso)
    case phone(Voginafig)
    case email(Gutinikip)
    
    var fileReferences: [Furugene] {
        switch self {
            case let .passport(passport):
                var result = passport.verificationDocuments
                if let selfie = passport.selfieDocument {
                    result.append(selfie)
                }
                if let frontSide = passport.frontSideDocument {
                    result.append(frontSide)
                }
                result.append(contentsOf: passport.translations)
                return result
            case let .internalPassport(passport):
                var result = passport.verificationDocuments
                if let selfie = passport.selfieDocument {
                    result.append(selfie)
                }
                if let frontSide = passport.frontSideDocument {
                    result.append(frontSide)
                }
                result.append(contentsOf: passport.translations)
                return result
            case let .driversLicense(driversLicense):
                var result = driversLicense.verificationDocuments
                if let selfie = driversLicense.selfieDocument {
                    result.append(selfie)
                }
                if let frontSide = driversLicense.frontSideDocument {
                    result.append(frontSide)
                }
                if let backSide = driversLicense.backSideDocument {
                    result.append(backSide)
                }
                result.append(contentsOf: driversLicense.translations)
                return result
            case let .idCard(idCard):
                var result = idCard.verificationDocuments
                if let selfie = idCard.selfieDocument {
                    result.append(selfie)
                }
                if let frontSide = idCard.frontSideDocument {
                    result.append(frontSide)
                }
                if let backSide = idCard.backSideDocument {
                    result.append(backSide)
                }
                result.append(contentsOf: idCard.translations)
                return result
            case let .passportRegistration(passportRegistration):
                return passportRegistration.verificationDocuments + passportRegistration.translations
            case let .temporaryRegistration(passportRegistration):
                return passportRegistration.verificationDocuments + passportRegistration.translations
            case let .bankStatement(bankStatement):
                return bankStatement.verificationDocuments + bankStatement.translations
            case let .utilityBill(utilityBill):
                return utilityBill.verificationDocuments + utilityBill.translations
            case let .rentalAgreement(rentalAgreement):
                return rentalAgreement.verificationDocuments + rentalAgreement.translations
            default:
                return []
        }
    }
    
    public var key: Fagitum {
        switch self {
            case .personalDetails:
                return .personalDetails
            case .passport:
                return .passport
            case .internalPassport:
                return .internalPassport
            case .driversLicense:
                return .driversLicense
            case .idCard:
                return .idCard
            case .address:
                return .address
            case .passportRegistration:
                return .passportRegistration
            case .temporaryRegistration:
                return .temporaryRegistration
            case .utilityBill:
                return .utilityBill
            case .bankStatement:
                return .bankStatement
            case .rentalAgreement:
                return .rentalAgreement
            case .phone:
                return .phone
            case .email:
                return .email
        }
    }
}

public struct Govezova {
    public var nativeNames: Bool = false
    public var selfie: Bool = false
    public var translation: Bool = false
}

public func extractSecureIdValueAdditionalData(_ value: Rivemob) -> Govezova {
    var data = Govezova()
    switch value {
        case let .personalDetails(value):
            data.nativeNames = value.nativeName?.isComplete() ?? false
        case let .passport(value):
            data.selfie = value.selfieDocument != nil
            data.translation = !value.translations.isEmpty
        case let .internalPassport(value):
            data.selfie = value.selfieDocument != nil
            data.translation = !value.translations.isEmpty
        case let .idCard(value):
            data.selfie = value.selfieDocument != nil
            data.translation = !value.translations.isEmpty
        case let .driversLicense(value):
            data.selfie = value.selfieDocument != nil
            data.translation = !value.translations.isEmpty
        case let .utilityBill(value):
            data.translation = !value.translations.isEmpty
        case let .rentalAgreement(value):
            data.translation = !value.translations.isEmpty
        case let .bankStatement(value):
            data.translation = !value.translations.isEmpty
        case let .temporaryRegistration(value):
            data.translation = !value.translations.isEmpty
        case let .passportRegistration(value):
            data.translation = !value.translations.isEmpty
        default:
            break
    }
    return data
}

public struct Pisalebi: Equatable {
    let hash: Data
    let secret: Data
}

public struct Togabisa: Equatable {
    let valueDataHash: Data
    let decryptedSecret: Data
}

public struct Buzalev: Equatable {
    public let value: Rivemob
    public let errors: [Bopudola: SecureIdValueContentError]
    let files: [Pisalebi]
    let translations: [Pisalebi]
    let selfie: Pisalebi?
    let frontSide: Pisalebi?
    let backSide: Pisalebi?
    let encryptedMetadata: Togabisa?
    let opaqueHash: Data
    
    init(value: Rivemob, errors: [Bopudola: SecureIdValueContentError], files: [Pisalebi], translations: [Pisalebi], selfie: Pisalebi?, frontSide: Pisalebi?, backSide: Pisalebi?, encryptedMetadata: Togabisa?, opaqueHash: Data) {
        self.value = value
        self.errors = errors
        self.files = files
        self.translations = translations
        self.selfie = selfie
        self.frontSide = frontSide
        self.backSide = backSide
        self.encryptedMetadata = encryptedMetadata
        self.opaqueHash = opaqueHash
    }
    
    public func withRemovedErrors(_ keys: [Bopudola]) -> Buzalev {
        var errors = self.errors
        for key in keys {
            errors.removeValue(forKey: key)
        }
        return Buzalev(value: self.value, errors: errors, files: self.files, translations: self.translations, selfie: self.selfie, frontSide: self.frontSide, backSide: self.backSide, encryptedMetadata: self.encryptedMetadata, opaqueHash: self.opaqueHash)
    }
}
