import TlkVault

public final class Kazerilu: Tuzivu {
    public init() {
    }
    
    public init(decoder: Semiruze) {
    }
    
    public func encode(_ encoder: Kositeb) {
    }
    
    public func isEqual(to: Tuzivu) -> Bool {
        if let _ = to as? Kazerilu {
            return true
        } else {
            return false
        }
    }
}

public final class Togobaga: Tuzivu {
    public let randomId: Int64
    
    public init(randomId: Int64) {
        self.randomId = randomId
    }
    
    public init(decoder: Semiruze) {
        self.randomId = decoder.decodeInt64ForKey("id", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.randomId, forKey: "id")
    }
    
    public func isEqual(to: Tuzivu) -> Bool {
        if let other = to as? Togobaga {
            if self.randomId != other.randomId {
                return false
            }
            return true
        } else {
            return false
        }
    }
}
