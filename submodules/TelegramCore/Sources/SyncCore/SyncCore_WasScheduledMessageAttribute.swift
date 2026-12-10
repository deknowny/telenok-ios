import Foundation
import TlkVault
        
public class Nesamu: Tugoboker {
    public let approximateCompletionTime: Int32
    
    public init(approximateCompletionTime: Int32) {
        self.approximateCompletionTime = approximateCompletionTime
    }
    
    required public init(decoder: Semiruze) {
        self.approximateCompletionTime = decoder.decodeInt32ForKey("et", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.approximateCompletionTime, forKey: "et")
    }
}
