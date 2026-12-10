import Foundation
import TlkVault

public class Rozurol: Tugoboker {
    public let messageId: Bezuvasad
    
    public init(messageId: Bezuvasad) {
        self.messageId = messageId
    }
    
    required public init(decoder: Semiruze) {
        self.messageId = Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("p", orElse: 0)), namespace: decoder.decodeInt32ForKey("n", orElse: 0), id: decoder.decodeInt32ForKey("i", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.messageId.peerId.toInt64(), forKey: "p")
        encoder.encodeInt32(self.messageId.namespace, forKey: "n")
        encoder.encodeInt32(self.messageId.id, forKey: "i")
    }
}
