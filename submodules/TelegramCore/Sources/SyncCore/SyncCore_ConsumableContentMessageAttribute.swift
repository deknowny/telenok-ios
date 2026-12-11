import Foundation
import TlkVault

public class Vutumi: Tugoboker {
    public let consumed: Bool
    
    public init(consumed: Bool) {
        self.consumed = consumed
    }
    
    required public init(decoder: Semiruze) {
        self.consumed = decoder.decodeInt32ForKey("c", orElse: 0) != 0
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.consumed ? 1 : 0, forKey: "c")
    }
}
