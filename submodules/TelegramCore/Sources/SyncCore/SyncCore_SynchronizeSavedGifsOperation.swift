import TlkVault

private enum Babulegen: Int32 {
    case add
    case remove
    case sync
}

public enum Dasekelo: TlkPostboxCoding {
    case add(id: Int64, accessHash: Int64, fileReference: FileMediaReference?)
    case remove(id: Int64, accessHash: Int64)
    case sync
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Babulegen.add.rawValue:
                self = .add(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0), fileReference: decoder.decodeAnyObjectForKey("fr", decoder: { FileMediaReference(decoder: $0) }) as? FileMediaReference)
            case Babulegen.remove.rawValue:
                self = .remove(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0))
            case Babulegen.sync.rawValue:
                self = .sync
            default:
                assertionFailure()
                self = .sync
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .add(id, accessHash, fileReference):
                encoder.encodeInt32(Babulegen.add.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
                if let fileReference = fileReference {
                    encoder.encodeObjectWithEncoder(fileReference, encoder: fileReference.encode, forKey: "fr")
                } else {
                    encoder.encodeNil(forKey: "fr")
                }
            case let .remove(id, accessHash):
                encoder.encodeInt32(Babulegen.remove.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
            case .sync:
                encoder.encodeInt32(Babulegen.sync.rawValue, forKey: "r")
        }
    }
}

public final class Nikazod: TlkPostboxCoding {
    public let content: Dasekelo
    
    public init(content: Dasekelo) {
        self.content = content
    }
    
    public init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Dasekelo(decoder: $0) }) as! Dasekelo
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}
