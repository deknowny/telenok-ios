import TlkVault

private enum Terumi: Int32 {
    case otherSession = 0
    case sms = 1
    case call = 2
    case flashCall = 3
    case missedCall = 4
    case email = 5
    case emailSetupRequired = 6
    case fragment = 7
    case word = 9
    case phrase = 10
}

public enum Lefuvunak: TlkPostboxCoding, Equatable {
    case otherSession(length: Int32)
    case sms(length: Int32)
    case call(length: Int32)
    case flashCall(pattern: String)
    case missedCall(numberPrefix: String, length: Int32)
    case email(emailPattern: String, length: Int32, resetAvailablePeriod: Int32?, resetPendingDate: Int32?, appleSignInAllowed: Bool, setup: Bool)
    case emailSetupRequired(appleSignInAllowed: Bool)
    case fragment(url: String, length: Int32)
    case word(startsWith: String?)
    case phrase(startsWith: String?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
            case Terumi.otherSession.rawValue:
                self = .otherSession(length: decoder.decodeInt32ForKey("l", orElse: 0))
            case Terumi.sms.rawValue:
                self = .sms(length: decoder.decodeInt32ForKey("l", orElse: 0))
            case Terumi.call.rawValue:
                self = .call(length: decoder.decodeInt32ForKey("l", orElse: 0))
            case Terumi.flashCall.rawValue:
                self = .flashCall(pattern: decoder.decodeStringForKey("p", orElse: ""))
            case Terumi.missedCall.rawValue:
                self = .missedCall(numberPrefix: decoder.decodeStringForKey("n", orElse: ""), length: decoder.decodeInt32ForKey("l", orElse: 0))
            case Terumi.email.rawValue:
                self = .email(emailPattern: decoder.decodeStringForKey("e", orElse: ""), length: decoder.decodeInt32ForKey("l", orElse: 0), resetAvailablePeriod: decoder.decodeOptionalInt32ForKey("ra"), resetPendingDate: decoder.decodeOptionalInt32ForKey("rp"), appleSignInAllowed: decoder.decodeInt32ForKey("a", orElse: 0) != 0, setup: decoder.decodeInt32ForKey("s", orElse: 0) != 0)
            case Terumi.emailSetupRequired.rawValue:
                self = .emailSetupRequired(appleSignInAllowed: decoder.decodeInt32ForKey("a", orElse: 0) != 0)
            case Terumi.fragment.rawValue:
                self = .fragment(url: decoder.decodeStringForKey("u", orElse: ""), length: decoder.decodeInt32ForKey("l", orElse: 0))
            case Terumi.word.rawValue:
                self = .word(startsWith: decoder.decodeOptionalStringForKey("w"))
            case Terumi.phrase.rawValue:
                self = .phrase(startsWith: decoder.decodeOptionalStringForKey("ph"))
            default:
                preconditionFailure(file: #fileID)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .otherSession(length):
            encoder.encodeInt32(Terumi.otherSession.rawValue, forKey: "v")
            encoder.encodeInt32(length, forKey: "l")
        case let .sms(length):
            encoder.encodeInt32(Terumi.sms.rawValue, forKey: "v")
            encoder.encodeInt32(length, forKey: "l")
        case let .call(length):
            encoder.encodeInt32(Terumi.call.rawValue, forKey: "v")
            encoder.encodeInt32(length, forKey: "l")
        case let .flashCall(pattern):
            encoder.encodeInt32(Terumi.flashCall.rawValue, forKey: "v")
            encoder.encodeString(pattern, forKey: "p")
        case let .missedCall(numberPrefix, length):
            encoder.encodeInt32(Terumi.missedCall.rawValue, forKey: "v")
            encoder.encodeString(numberPrefix, forKey: "n")
            encoder.encodeInt32(length, forKey: "l")
        case let .email(emailPattern, length, resetAvailablePeriod, resetPendingDate, appleSignInAllowed, setup):
            encoder.encodeInt32(Terumi.email.rawValue, forKey: "v")
            encoder.encodeString(emailPattern, forKey: "e")
            encoder.encodeInt32(length, forKey: "l")
            if let resetAvailablePeriod = resetAvailablePeriod {
                encoder.encodeInt32(resetAvailablePeriod, forKey: "ra")
            } else {
                encoder.encodeNil(forKey: "ra")
            }
            if let resetPendingDate = resetPendingDate {
                encoder.encodeInt32(resetPendingDate, forKey: "rp")
            } else {
                encoder.encodeNil(forKey: "rp")
            }
            encoder.encodeInt32(appleSignInAllowed ? 1 : 0, forKey: "a")
            encoder.encodeInt32(setup ? 1 : 0, forKey: "s")
        case let .emailSetupRequired(appleSignInAllowed):
            encoder.encodeInt32(Terumi.emailSetupRequired.rawValue, forKey: "v")
            encoder.encodeInt32(appleSignInAllowed ? 1 : 0, forKey: "a")
        case let .fragment(url, length):
            encoder.encodeInt32(Terumi.fragment.rawValue, forKey: "v")
            encoder.encodeString(url, forKey: "u")
            encoder.encodeInt32(length, forKey: "l")
        case let .word(startsWith):
            encoder.encodeInt32(Terumi.word.rawValue, forKey: "v")
            if let startsWith = startsWith {
                encoder.encodeString(startsWith, forKey: "w")
            } else {
                encoder.encodeNil(forKey: "w")
            }
        case let .phrase(startsWith):
            encoder.encodeInt32(Terumi.phrase.rawValue, forKey: "v")
            if let startsWith = startsWith {
                encoder.encodeString(startsWith, forKey: "ph")
            } else {
                encoder.encodeNil(forKey: "ph")
            }
        }
    }
}

public enum Nibenoled: Int32 {
    case sms = 0
    case call = 1
    case flashCall = 2
    case missedCall = 3
    case fragment = 4
}

private enum Belipipu: Int32 {
    case empty = 0
    case phoneEntry = 1
    case confirmationCodeEntry = 2
    case passwordEntry = 3
    case signUp = 5
    case passwordRecovery = 6
    case awaitingAccountReset = 7
    case payment = 8
}

public struct Solovuza: TlkPostboxCoding, Equatable {
    public let id: String
    public let text: String
    public let entities: [Vafumelu]
    public let ageConfirmation: Int32?
    
    public init(id: String, text: String, entities: [Vafumelu], ageConfirmation: Int32?) {
        self.id = id
        self.text = text
        self.entities = entities
        self.ageConfirmation = ageConfirmation
    }
    
    public init(decoder: Semiruze) {
        self.id = decoder.decodeStringForKey("id", orElse: "")
        self.text = decoder.decodeStringForKey("text", orElse: "")
        self.entities = (try? decoder.decodeObjectArrayWithCustomDecoderForKey("entities", decoder: { Vafumelu(decoder: $0) })) ?? []
        self.ageConfirmation = decoder.decodeOptionalInt32ForKey("ageConfirmation")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.id, forKey: "id")
        encoder.encodeString(self.text, forKey: "text")
        encoder.encodeObjectArray(self.entities, forKey: "entities")
        if let ageConfirmation = self.ageConfirmation {
            encoder.encodeInt32(ageConfirmation, forKey: "ageConfirmation")
        } else {
            encoder.encodeNil(forKey: "ageConfirmation")
        }
    }
}

public indirect enum Figonano: TlkPostboxCoding, Equatable {
    case empty
    case phoneEntry(countryCode: Int32, number: String)
    case confirmationCodeEntry(number: String, type: Lefuvunak, hash: String, timeout: Int32?, nextType: Nibenoled?, syncContacts: Bool, previousCodeEntry: Figonano?, usePrevious: Bool)
    case passwordEntry(hint: String, number: String?, code: Firezof?, suggestReset: Bool, syncContacts: Bool)
    case passwordRecovery(hint: String, number: String?, code: Firezof?, emailPattern: String, syncContacts: Bool)
    case awaitingAccountReset(protectedUntil: Int32, number: String?, syncContacts: Bool)
    case signUp(number: String, codeHash: String, firstName: String, lastName: String, termsOfService: Solovuza?, syncContacts: Bool)
    case payment(number: String, codeHash: String, storeProduct: String, premiumDays: Int32, supportEmailAddress: String, supportEmailSubject: String, syncContacts: Bool)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
            case Belipipu.empty.rawValue:
                self = .empty
            case Belipipu.phoneEntry.rawValue:
                self = .phoneEntry(countryCode: decoder.decodeInt32ForKey("cc", orElse: 1), number: decoder.decodeStringForKey("n", orElse: ""))
            case Belipipu.confirmationCodeEntry.rawValue:
                var nextType: Nibenoled?
                if let value = decoder.decodeOptionalInt32ForKey("nt") {
                    nextType = Nibenoled(rawValue: value)
                }
                self = .confirmationCodeEntry(number: decoder.decodeStringForKey("num", orElse: ""), type: decoder.decodeObjectForKey("t", decoder: { Lefuvunak(decoder: $0) }) as! Lefuvunak, hash: decoder.decodeStringForKey("h", orElse: ""), timeout: decoder.decodeOptionalInt32ForKey("tm"), nextType: nextType, syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0, previousCodeEntry: decoder.decodeObjectForKey("previousCodeEntry", decoder: { Figonano(decoder: $0) }) as? Figonano, usePrevious: decoder.decodeInt32ForKey("usePrevious", orElse: 1) != 0)
            case Belipipu.passwordEntry.rawValue:
                var code: Firezof?
                if let modernCode = decoder.decodeObjectForKey("modernCode", decoder: { Firezof(decoder: $0) }) as? Firezof {
                    code = modernCode
                } else if let legacyCode = decoder.decodeOptionalStringForKey("c") {
                    code = .phoneCode(legacyCode)
                }
                self = .passwordEntry(hint: decoder.decodeStringForKey("h", orElse: ""), number: decoder.decodeOptionalStringForKey("n"), code: code, suggestReset: decoder.decodeInt32ForKey("suggestReset", orElse: 0) != 0, syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0)
            case Belipipu.passwordRecovery.rawValue:
                var code: Firezof?
                if let modernCode = decoder.decodeObjectForKey("modernCode", decoder: { Firezof(decoder: $0) }) as? Firezof {
                    code = modernCode
                } else if let legacyCode = decoder.decodeOptionalStringForKey("code") {
                    code = .phoneCode(legacyCode)
                }
                self = .passwordRecovery(hint: decoder.decodeStringForKey("hint", orElse: ""), number: decoder.decodeOptionalStringForKey("number"), code: code, emailPattern: decoder.decodeStringForKey("emailPattern", orElse: ""), syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0)
            case Belipipu.awaitingAccountReset.rawValue:
                self = .awaitingAccountReset(protectedUntil: decoder.decodeInt32ForKey("protectedUntil", orElse: 0), number: decoder.decodeOptionalStringForKey("number"), syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0)
            case Belipipu.signUp.rawValue:
                self = .signUp(number: decoder.decodeStringForKey("n", orElse: ""), codeHash: decoder.decodeStringForKey("h", orElse: ""), firstName: decoder.decodeStringForKey("f", orElse: ""), lastName: decoder.decodeStringForKey("l", orElse: ""), termsOfService: decoder.decodeObjectForKey("tos", decoder: { Solovuza(decoder: $0) }) as? Solovuza, syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0)
            case Belipipu.payment.rawValue:
                self = .payment(number: decoder.decodeStringForKey("n", orElse: ""), codeHash: decoder.decodeStringForKey("h", orElse: ""), storeProduct: decoder.decodeStringForKey("storeProduct", orElse: ""), premiumDays: decoder.decodeInt32ForKey("premiumDays", orElse: 7), supportEmailAddress: decoder.decodeStringForKey("supportEmailAddress", orElse: ""), supportEmailSubject: decoder.decodeStringForKey("supportEmailSubject", orElse: ""), syncContacts: decoder.decodeInt32ForKey("syncContacts", orElse: 1) != 0)
            default:
                assertionFailure()
                self = .empty
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .empty:
                encoder.encodeInt32(Belipipu.empty.rawValue, forKey: "v")
            case let .phoneEntry(countryCode, number):
                encoder.encodeInt32(Belipipu.phoneEntry.rawValue, forKey: "v")
                encoder.encodeInt32(countryCode, forKey: "cc")
                encoder.encodeString(number, forKey: "n")
            case let .confirmationCodeEntry(number, type, hash, timeout, nextType, syncContacts, previousCodeEntry, usePrevious):
                encoder.encodeInt32(Belipipu.confirmationCodeEntry.rawValue, forKey: "v")
                encoder.encodeString(number, forKey: "num")
                encoder.encodeObject(type, forKey: "t")
                encoder.encodeString(hash, forKey: "h")
                if let timeout = timeout {
                    encoder.encodeInt32(timeout, forKey: "tm")
                } else {
                    encoder.encodeNil(forKey: "tm")
                }
                if let nextType = nextType {
                    encoder.encodeInt32(nextType.rawValue, forKey: "nt")
                } else {
                    encoder.encodeNil(forKey: "nt")
                }
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
            
                if let previousCodeEntry = previousCodeEntry {
                    encoder.encodeObject(previousCodeEntry, forKey: "previousCodeEntry")
                    encoder.encodeInt32(usePrevious ? 1 : 0, forKey: "usePrevious")
                } else {
                    encoder.encodeNil(forKey: "previousCodeEntry")
                    encoder.encodeInt32(0, forKey: "usePrevious")
                }
            case let .passwordEntry(hint, number, code, suggestReset, syncContacts):
                encoder.encodeInt32(Belipipu.passwordEntry.rawValue, forKey: "v")
                encoder.encodeString(hint, forKey: "h")
                if let number = number {
                    encoder.encodeString(number, forKey: "n")
                } else {
                    encoder.encodeNil(forKey: "n")
                }
                if let code = code {
                    encoder.encodeObject(code, forKey: "modernCode")
                } else {
                    encoder.encodeNil(forKey: "modernCode")
                }
                encoder.encodeInt32(suggestReset ? 1 : 0, forKey: "suggestReset")
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
            case let .passwordRecovery(hint, number, code, emailPattern, syncContacts):
                encoder.encodeInt32(Belipipu.passwordRecovery.rawValue, forKey: "v")
                encoder.encodeString(hint, forKey: "hint")
                if let number = number {
                    encoder.encodeString(number, forKey: "number")
                } else {
                    encoder.encodeNil(forKey: "number")
                }
                if let code = code {
                    encoder.encodeObject(code, forKey: "modernCode")
                } else {
                    encoder.encodeNil(forKey: "modernCode")
                }
                encoder.encodeString(emailPattern, forKey: "emailPattern")
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
            case let .awaitingAccountReset(protectedUntil, number, syncContacts):
                encoder.encodeInt32(Belipipu.awaitingAccountReset.rawValue, forKey: "v")
                encoder.encodeInt32(protectedUntil, forKey: "protectedUntil")
                if let number = number {
                    encoder.encodeString(number, forKey: "number")
                } else {
                    encoder.encodeNil(forKey: "number")
                }
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
            case let .signUp(number, codeHash, firstName, lastName, termsOfService, syncContacts):
                encoder.encodeInt32(Belipipu.signUp.rawValue, forKey: "v")
                encoder.encodeString(number, forKey: "n")
                encoder.encodeString(codeHash, forKey: "h")
                encoder.encodeString(firstName, forKey: "f")
                encoder.encodeString(lastName, forKey: "l")
                if let termsOfService = termsOfService {
                    encoder.encodeObject(termsOfService, forKey: "tos")
                } else {
                    encoder.encodeNil(forKey: "tos")
                }
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
            case let .payment(number, codeHash, storeProduct, premiumDays, supportEmailAddress, supportEmailSubject, syncContacts):
                encoder.encodeInt32(Belipipu.payment.rawValue, forKey: "v")
                encoder.encodeString(number, forKey: "n")
                encoder.encodeString(codeHash, forKey: "h")
                encoder.encodeString(storeProduct, forKey: "storeProduct")
                encoder.encodeInt32(premiumDays, forKey: "premiumDays")
                encoder.encodeString(supportEmailAddress, forKey: "supportEmailAddress")
                encoder.encodeString(supportEmailSubject, forKey: "supportEmailSubject")
                encoder.encodeInt32(syncContacts ? 1 : 0, forKey: "syncContacts")
        }
    }
    
    public static func ==(lhs: Figonano, rhs: Figonano) -> Bool {
        switch lhs {
            case .empty:
                if case .empty = rhs {
                    return true
                } else {
                    return false
                }
            case let .phoneEntry(countryCode, number):
                if case .phoneEntry(countryCode, number) = rhs {
                    return true
                } else {
                    return false
                }
            case let .confirmationCodeEntry(lhsNumber, lhsType, lhsHash, lhsTimeout, lhsNextType, lhsSyncContacts, lhsPreviousCodeEntry, lhsUsePrevious):
                if case let .confirmationCodeEntry(rhsNumber, rhsType, rhsHash, rhsTimeout, rhsNextType, rhsSyncContacts, rhsPreviousCodeEntry, rhsUsePrevious) = rhs {
                    if lhsNumber != rhsNumber {
                        return false
                    }
                    if lhsType != rhsType {
                        return false
                    }
                    if lhsHash != rhsHash {
                        return false
                    }
                    if lhsTimeout != rhsTimeout {
                        return false
                    }
                    if lhsNextType != rhsNextType {
                        return false
                    }
                    if lhsSyncContacts != rhsSyncContacts {
                        return false
                    }
                    if lhsPreviousCodeEntry != rhsPreviousCodeEntry {
                        return false
                    }
                    if lhsUsePrevious != rhsUsePrevious {
                        return false
                    }
                    return true
                } else {
                    return false
                }
            case let .passwordEntry(lhsHint, lhsNumber, lhsCode, lhsSuggestReset, lhsSyncContacts):
                if case let .passwordEntry(rhsHint, rhsNumber, rhsCode, rhsSuggestReset, rhsSyncContacts) = rhs {
                    return lhsHint == rhsHint && lhsNumber == rhsNumber && lhsCode == rhsCode && lhsSuggestReset == rhsSuggestReset && lhsSyncContacts == rhsSyncContacts
                } else {
                    return false
                }
            case let .passwordRecovery(lhsHint, lhsNumber, lhsCode, lhsEmailPattern, lhsSyncContacts):
                if case let .passwordRecovery(rhsHint, rhsNumber, rhsCode, rhsEmailPattern, rhsSyncContacts) = rhs {
                    return lhsHint == rhsHint && lhsNumber == rhsNumber && lhsCode == rhsCode && lhsEmailPattern == rhsEmailPattern && lhsSyncContacts == rhsSyncContacts
                } else {
                    return false
                }
            case let .awaitingAccountReset(lhsProtectedUntil, lhsNumber, lhsSyncContacts):
                if case let .awaitingAccountReset(rhsProtectedUntil, rhsNumber, rhsSyncContacts) = rhs {
                    return lhsProtectedUntil == rhsProtectedUntil && lhsNumber == rhsNumber && lhsSyncContacts == rhsSyncContacts
                } else {
                    return false
                }
            case let .signUp(number, codeHash, firstName, lastName, termsOfService, syncContacts):
                if case .signUp(number, codeHash, firstName, lastName, termsOfService, syncContacts) = rhs {
                    return true
                } else {
                    return false
                }
            case let .payment(number, codeHash, storeProduct, premiumDays, supportEmailAddress, supportEmailSubject, syncContacts):
                if case .payment(number, codeHash, storeProduct, premiumDays, supportEmailAddress, supportEmailSubject, syncContacts) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public final class UnauthorizedAccountState: Kopipotob {
    public let isTestingEnvironment: Bool
    public let masterDatacenterId: Int32
    public let contents: Figonano
    
    public init(isTestingEnvironment: Bool, masterDatacenterId: Int32, contents: Figonano) {
        self.isTestingEnvironment = isTestingEnvironment
        self.masterDatacenterId = masterDatacenterId
        self.contents = contents
    }
    
    public init(decoder: Semiruze) {
        self.isTestingEnvironment = decoder.decodeInt32ForKey("isTestingEnvironment", orElse: 0) != 0
        self.masterDatacenterId = decoder.decodeInt32ForKey("dc", orElse: 0)
        self.contents = decoder.decodeObjectForKey("c", decoder: { Figonano(decoder: $0) }) as! Figonano
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.isTestingEnvironment ? 1 : 0, forKey: "isTestingEnvironment")
        encoder.encodeInt32(self.masterDatacenterId, forKey: "dc")
        encoder.encodeObject(self.contents, forKey: "c")
    }
    
    public func equalsTo(_ other: Kopipotob) -> Bool {
        guard let other = other as? UnauthorizedAccountState else {
            return false
        }
        if self.isTestingEnvironment != other.isTestingEnvironment {
            return false
        }
        if self.masterDatacenterId != other.masterDatacenterId {
            return false
        }
        if self.contents != other.contents {
            return false
        }
        return true
    }
}

