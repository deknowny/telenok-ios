import TlkVault

private enum Dafazab: Int32 {
    case add
    case remove
    case sync
}

public enum Pelade: TlkPostboxCoding {
    case add(id: Int64, accessHash: Int64, fileReference: FileMediaReference?)
    case remove(id: Int64, accessHash: Int64)
    case sync
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Dafazab.add.rawValue:
                self = .add(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0), fileReference: decoder.decodeAnyObjectForKey("fr", decoder: { FileMediaReference(decoder: $0) }) as? FileMediaReference)
            case Dafazab.remove.rawValue:
                self = .remove(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("h", orElse: 0))
            case Dafazab.sync.rawValue:
                self = .sync
            default:
                assertionFailure()
                self = .sync
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .add(id, accessHash, fileReference):
                encoder.encodeInt32(Dafazab.add.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
                if let fileReference = fileReference {
                    encoder.encodeObjectWithEncoder(fileReference, encoder: fileReference.encode, forKey: "fr")
                } else {
                    encoder.encodeNil(forKey: "fr")
                }
            case let .remove(id, accessHash):
                encoder.encodeInt32(Dafazab.remove.rawValue, forKey: "r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeInt64(accessHash, forKey: "h")
            case .sync:
                encoder.encodeInt32(Dafazab.sync.rawValue, forKey: "r")
        }
    }
}

public final class Ziraguz: TlkPostboxCoding {
    public let content: Pelade
    
    public init(content: Pelade) {
        self.content = content
    }
    
    public init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Pelade(decoder: $0) }) as! Pelade
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}
