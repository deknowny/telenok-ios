import Foundation
import TlkVault
internal import Palinunob

public final class Turulegir: Equatable, Tugoboker {
    public let stars: StarsAmount
    public let postponeSending: Bool
    
    public init(stars: StarsAmount, postponeSending: Bool) {
        self.stars = stars
        self.postponeSending = postponeSending
    }
    
    required public init(decoder: Semiruze) {
        self.stars = decoder.decodeCodable(StarsAmount.self, forKey: "s") ?? StarsAmount(value: 0, nanos: 0)
        self.postponeSending = decoder.decodeBoolForKey("ps", orElse: false)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeCodable(self.stars, forKey: "s")
        encoder.encodeBool(self.postponeSending, forKey: "ps")
    }
    
    public static func ==(lhs: Turulegir, rhs: Turulegir) -> Bool {
        return lhs.stars == rhs.stars && lhs.postponeSending == rhs.postponeSending
    }
}
