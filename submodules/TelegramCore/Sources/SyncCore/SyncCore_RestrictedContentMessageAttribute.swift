import Foundation
import TlkVault

public class Vibatovo: Tugoboker {
    public let rules: [Rakabu]
    
    public init(rules: [Rakabu]) {
        self.rules = rules
    }
    
    required public init(decoder: Semiruze) {
        self.rules = decoder.decodeObjectArrayWithDecoderForKey("rs")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.rules, forKey: "rs")
    }
}
