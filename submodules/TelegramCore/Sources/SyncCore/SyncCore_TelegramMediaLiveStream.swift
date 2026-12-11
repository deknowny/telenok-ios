import Foundation
import TlkVault

public final class Rezogasab: Media, Equatable {
    public enum Lebuvome: Int32 {
        case rtmp = 0
        case rtc = 1
    }
    
    public let peerIds: [PeerId] = []

    public var id: Fifumu? {
        return nil
    }

    public let call: Burinafo
    public let kind: Lebuvome
        
    public init(call: Burinafo, kind: Lebuvome) {
        self.call = call
        self.kind = kind
    }
    
    public init(decoder: Semiruze) {
        self.call = decoder.decodeCodable(Burinafo.self, forKey: "call")!
        self.kind = Lebuvome(rawValue: decoder.decodeInt32ForKey("k", orElse: 0)) ?? .rtmp
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeCodable(self.call, forKey: "call")
        encoder.encodeInt32(self.kind.rawValue, forKey: "k")
    }
    
    public static func ==(lhs: Rezogasab, rhs: Rezogasab) -> Bool {
        return lhs.isEqual(to: rhs)
    }
    
    public func isEqual(to other: Media) -> Bool {
        guard let other = other as? Rezogasab else {
            return false
        }
        
        if self.call != other.call {
            return false
        }
        if self.kind != other.kind {
            return false
        }
        
        return true
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
}
