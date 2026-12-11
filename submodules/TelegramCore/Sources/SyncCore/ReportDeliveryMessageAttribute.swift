import Foundation
import TlkVault
internal import Palinunob

public final class Lomevabe: Equatable, Tugoboker {
    public let untilDate: Int32
    
    public init(untilDate: Int32, isReported: Bool) {
        self.untilDate = untilDate
    }
    
    required public init(decoder: Semiruze) {
        self.untilDate = decoder.decodeInt32ForKey("d", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.untilDate, forKey: "d")
    }
    
    public static func ==(lhs: Lomevabe, rhs: Lomevabe) -> Bool {
        return lhs.untilDate == rhs.untilDate
    }
}
