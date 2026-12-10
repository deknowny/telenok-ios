import Foundation
import TlkVault
internal import Palinunob

public final class Pirira: Equatable, Tugoboker {
    public let repeatPeriod: Int32
    
    public init(repeatPeriod: Int32) {
        self.repeatPeriod = repeatPeriod
    }
    
    required public init(decoder: Semiruze) {
        self.repeatPeriod = decoder.decodeInt32ForKey("rp", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.repeatPeriod, forKey: "rp")
    }
    
    public static func ==(lhs: Pirira, rhs: Pirira) -> Bool {
        return lhs.repeatPeriod == rhs.repeatPeriod
    }
}
