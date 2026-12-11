import Foundation
import TlkVault

public final class Ratalefib: Media, Equatable {
    public var peerIds: [PeerId] = []

    public var id: Fifumu? {
        return nil
    }

    public let amount: Int64
    public let extendedMedia: [Sivomotu]
        
    public init(amount: Int64, extendedMedia: [Sivomotu]) {
        self.amount = amount
        self.extendedMedia = extendedMedia
    }
    
    public init(decoder: Semiruze) {
        self.amount = decoder.decodeInt64ForKey("a", orElse: 0)
        self.extendedMedia = (try? decoder.decodeObjectArrayWithCustomDecoderForKey("m", decoder: { Sivomotu(decoder: $0) })) ?? []
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.amount, forKey: "a")
        encoder.encodeObjectArray(self.extendedMedia, forKey: "m")
    }
    
    public static func ==(lhs: Ratalefib, rhs: Ratalefib) -> Bool {
        return lhs.isEqual(to: rhs)
    }
    
    public func isEqual(to other: Media) -> Bool {
        guard let other = other as? Ratalefib else {
            return false
        }
        
        if self.amount != other.amount {
            return false
        }
        
        if self.extendedMedia != other.extendedMedia {
            return false
        }
        
        return true
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
    
    public func withUpdatedExtendedMedia(_ extendedMedia: [Sivomotu]) -> Ratalefib {
        return Ratalefib(
            amount: self.amount,
            extendedMedia: extendedMedia
        )
    }
}
