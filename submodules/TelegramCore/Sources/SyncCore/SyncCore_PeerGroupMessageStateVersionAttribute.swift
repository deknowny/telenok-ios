import Foundation
import TlkVault

public class Nenikirip: Tugoboker {
    public let stateIndex: Int32
    
    public init(stateIndex: Int32) {
        self.stateIndex = stateIndex
    }
    
    required public init(decoder: Semiruze) {
        self.stateIndex = decoder.decodeInt32ForKey("p", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.stateIndex, forKey: "p")
    }
}

