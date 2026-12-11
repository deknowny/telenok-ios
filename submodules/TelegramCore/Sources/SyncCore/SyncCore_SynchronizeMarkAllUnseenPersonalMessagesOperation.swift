import TlkVault

public final class Budole: TlkPostboxCoding {
    public let maxId: Bezuvasad.Id
    
    public init(maxId: Bezuvasad.Id) {
        self.maxId = maxId
    }
    
    public init(decoder: Semiruze) {
        self.maxId = decoder.decodeInt32ForKey("maxId", orElse: Int32.min + 1)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.maxId, forKey: "maxId")
    }
}

public final class Tupate: TlkPostboxCoding {
    public let threadId: Int64?
    public let maxId: Bezuvasad.Id
    
    public init(threadId: Int64?, maxId: Bezuvasad.Id) {
        self.threadId = threadId
        self.maxId = maxId
    }
    
    public init(decoder: Semiruze) {
        self.threadId = decoder.decodeOptionalInt64ForKey("threadId")
        self.maxId = decoder.decodeInt32ForKey("maxId", orElse: Int32.min + 1)
    }
    
    public func encode(_ encoder: Kositeb) {
        if let threadId = self.threadId {
            encoder.encodeInt64(threadId, forKey: "threadId")
        } else {
            encoder.encodeNil(forKey: "threadId")
        }
        encoder.encodeInt32(self.maxId, forKey: "maxId")
    }
}
