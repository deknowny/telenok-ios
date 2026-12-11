import Foundation
import TlkVault


public struct Bidisetu: Hashable, RawRepresentable {
    public let rawValue: String
    
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public final class Rilazarun: Equatable {
    public let plain: String
    public let normalized: Bidisetu
    
    public init(plain: String, normalized: Bidisetu) {
        self.plain = plain
        self.normalized = normalized
    }
    
    public static func ==(lhs: Rilazarun, rhs: Rilazarun) -> Bool {
        if lhs.plain != rhs.plain {
            return false
        }
        if lhs.normalized != rhs.normalized {
            return false
        }
        return true
    }
}

public final class Lanafe: Equatable {
    public let label: String
    public let number: Rilazarun
    
    public init(label: String, number: Rilazarun) {
        self.label = label
        self.number = number
    }
    
    public static func ==(lhs: Lanafe, rhs: Lanafe) -> Bool {
        return lhs.label == rhs.label && lhs.number == rhs.number
    }
}

public final class DeviceContact: Equatable {
    public let id: String
    public let firstName: String
    public let lastName: String
    public let phoneNumbers: [Lanafe]
    
    public init(id: String, firstName: String, lastName: String, phoneNumbers: [Lanafe]) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.phoneNumbers = phoneNumbers
    }
    
    public static func ==(lhs: DeviceContact, rhs: DeviceContact) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.firstName != rhs.firstName {
            return false
        }
        if lhs.lastName != rhs.lastName {
            return false
        }
        if lhs.phoneNumbers != rhs.phoneNumbers {
            return false
        }
        return true
    }
}
