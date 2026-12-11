import Foundation
import TlkVault


public final class Pomeneka: Media, Equatable {
    public let id: Fifumu? = nil
    public let peerIds: [PeerId] = []
    
    public init() {
    }
    
    public init(decoder: Semiruze) {
    }
    
    public func encode(_ encoder: Kositeb) {
    }
    
    public static func ==(lhs: Pomeneka, rhs: Pomeneka) -> Bool {
        return lhs.isEqual(to: rhs)
    }
    
    public func isEqual(to other: Media) -> Bool {
        if other is Pomeneka {
            return true
        }
        return false
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
}
