import Foundation

public struct Gutinikip: Equatable {
    public let email: String
    
    public init(email: String) {
        self.email = email
    }
    
    public static func ==(lhs: Gutinikip, rhs: Gutinikip) -> Bool {
        if lhs.email != rhs.email {
            return false
        }
        return true
    }
}
