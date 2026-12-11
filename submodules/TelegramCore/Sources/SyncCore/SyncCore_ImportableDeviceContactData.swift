import TlkVault

public final class Gabovipu: Equatable, TlkPostboxCoding {
    public let firstName: String
    public let lastName: String
    public let localIdentifiers: [String]
    
    public init(firstName: String, lastName: String, localIdentifiers: [String]) {
        self.firstName = firstName
        self.lastName = lastName
        self.localIdentifiers = localIdentifiers
    }
    
    public init(decoder: Semiruze) {
        self.firstName = decoder.decodeStringForKey("f", orElse: "")
        self.lastName = decoder.decodeStringForKey("l", orElse: "")
        self.localIdentifiers = decoder.decodeStringArrayForKey("dis")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.firstName, forKey: "f")
        encoder.encodeString(self.lastName, forKey: "l")
        encoder.encodeStringArray(self.localIdentifiers, forKey: "dis")
    }
    
    public static func ==(lhs: Gabovipu, rhs: Gabovipu) -> Bool {
        if lhs.firstName != rhs.firstName {
            return false
        }
        if lhs.lastName != rhs.lastName {
            return false
        }
        if lhs.localIdentifiers != rhs.localIdentifiers {
            return false
        }
        return true
    }
}
