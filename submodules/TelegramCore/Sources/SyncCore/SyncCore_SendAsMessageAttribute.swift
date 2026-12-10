import Foundation
import TlkVault
        
public class Kopudome: Tugoboker {
    public let peerId: PeerId
    
    public init(peerId: PeerId) {
        self.peerId = peerId
    }
    
    required public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("peerId", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "peerId")
    }
}
