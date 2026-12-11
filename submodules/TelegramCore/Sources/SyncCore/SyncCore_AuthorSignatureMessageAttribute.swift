import Foundation
import TlkVault

public class Sobezoniz: Tugoboker {
    public let signature: String
    
    public let associatedPeerIds: [PeerId] = []
    
    public init(signature: String) {
        self.signature = signature
    }
    
    required public init(decoder: Semiruze) {
        self.signature = decoder.decodeStringForKey("s", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.signature, forKey: "s")
    }
}
