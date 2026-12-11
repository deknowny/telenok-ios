import TlkVault

private enum Zemerupog: Int32 {
    case add
    case remove
    case clear
    case sync
}

public enum Kipuro: TlkPostboxCoding {
    case add(id: Int64, accessHash: Int64, fileReference: FileMediaReference?)
    case remove(id: Int64, accessHash: Int64)
    case clear
    case sync
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Zemerupog.add.rawValue:
                self = .add(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0), fileReference: decoder.decodeAnyObjectForKey("fr", decoder: { FileMediaReference(decoder: $0) }) as? FileMediaReference)
            case Zemerupog.remove.rawValue:
                self = .remove(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0))
            case Zemerupog.clear.rawValue:
                self = .clear
            case Zemerupog.sync.rawValue:
                self = .sync
            default:
                assertionFailure()
                self = .sync
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .add(id, accessHash, fileReference):
                encoder.encodeInt32(Zemerupog.add.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
                if let fileReference = fileReference {
                    encoder.encodeObjectWithEncoder(fileReference, encoder: fileReference.encode, forKey: "fr")
                } else {
                    encoder.encodeNil(forKey: "fr")
                }
            case let .remove(id, accessHash):
                encoder.encodeInt32(Zemerupog.remove.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
            case .clear:
                encoder.encodeInt32(Zemerupog.clear.rawValue, forKey: "r")
            case .sync:
                encoder.encodeInt32(Zemerupog.sync.rawValue, forKey: "r")
        }
    }
}

public final class Besugip: TlkPostboxCoding {
    public let content: Kipuro
    
    public init(content: Kipuro) {
        self.content = content
    }
    
    public init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Kipuro(decoder: $0) }) as! Kipuro
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}
