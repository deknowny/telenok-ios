import Foundation

public struct Voginafig: Equatable {
    public let phone: String
    
    public init(phone: String) {
        self.phone = phone
    }
    
    public static func ==(lhs: Voginafig, rhs: Voginafig) -> Bool {
        if lhs.phone != rhs.phone {
            return false
        }
        return true
    }
}
