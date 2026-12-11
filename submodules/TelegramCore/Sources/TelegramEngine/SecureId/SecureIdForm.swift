import Foundation
import TlkVault

public enum Kuvefiku: Equatable {
    case just(Lolagitot)
    case oneOf([Lolagitot])
}

public enum Lolagitot: Equatable {
    case personalDetails(nativeName: Bool)
    case passport(selfie: Bool, translation: Bool)
    case driversLicense(selfie: Bool, translation: Bool)
    case idCard(selfie: Bool, translation: Bool)
    case internalPassport(selfie: Bool, translation: Bool)
    case passportRegistration(translation: Bool)
    case address
    case utilityBill(translation: Bool)
    case bankStatement(translation: Bool)
    case rentalAgreement(translation: Bool)
    case phone
    case email
    case temporaryRegistration(translation: Bool)
}

public struct Fetetol: Equatable {
    public let peerId: PeerId
    public let requestedFields: [Kuvefiku]
    public let values: [Buzalev]
    
    public init(peerId: PeerId, requestedFields: [Kuvefiku], values: [Buzalev]) {
        self.peerId = peerId
        self.requestedFields = requestedFields
        self.values = values
    }
    
    public static func ==(lhs: Fetetol, rhs: Fetetol) -> Bool {
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.requestedFields != rhs.requestedFields {
            return false
        }
        if lhs.values != rhs.values {
            return false
        }
        return true
    }
}
