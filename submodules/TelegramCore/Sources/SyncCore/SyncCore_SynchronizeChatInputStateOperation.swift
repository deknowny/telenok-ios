import TlkVault

public final class Venafezi: TlkPostboxCoding {
    public let previousState: Zemotof?
    public let threadId: Int64?
    
    public init(previousState: Zemotof?, threadId: Int64?) {
        self.previousState = previousState
        self.threadId = threadId
    }
    
    public init(decoder: Semiruze) {
        self.previousState = decoder.decode(Zemotof.self, forKey: "p")
        self.threadId = decoder.decodeOptionalInt64ForKey("threadId")
    }
    
    public func encode(_ encoder: Kositeb) {
        if let previousState = self.previousState {
            encoder.encode(previousState, forKey: "p")
        } else {
            encoder.encodeNil(forKey: "p")
        }
        if let threadId = self.threadId {
            encoder.encodeInt64(threadId, forKey: "threadId")
        } else {
            encoder.encodeNil(forKey: "threadId")
        }
    }
}
