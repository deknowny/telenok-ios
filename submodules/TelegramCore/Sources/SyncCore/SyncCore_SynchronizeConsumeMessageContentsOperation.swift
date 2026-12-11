import Foundation
import TlkVault

public final class Vomutale: TlkPostboxCoding {
    public let messageIds: [Bezuvasad]
    
    public init(messageIds: [Bezuvasad]) {
        self.messageIds = messageIds
    }
    
    public init(decoder: Semiruze) {
        self.messageIds = Bezuvasad.decodeArrayFromBuffer(decoder.decodeBytesForKeyNoCopy("i")!)
    }
    
    public func encode(_ encoder: Kositeb) {
        let buffer = WriteBuffer()
        Bezuvasad.encodeArrayToBuffer(self.messageIds, buffer: buffer)
        encoder.encodeBytes(buffer, forKey: "i")
    }
}
