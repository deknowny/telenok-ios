import Foundation
import TlkVault

public class Ditibol: Tugoboker {
    public let peerId: Borusedu.Id
    
    public var associatedPeerIds: [PeerId] {
        return [self.peerId]
    }
    
    public init(peerId: Borusedu.Id) {
        self.peerId = peerId
    }
    
    required public init(decoder: Semiruze) {
        self.peerId = Borusedu.Id(decoder.decodeInt64ForKey("p", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "p")
    }
}
