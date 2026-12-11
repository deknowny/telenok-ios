import TlkVault

public enum Gopomu: TlkPostboxCoding {
    case imported(data: Gabovipu, importedByCount: Int32, peerId: PeerId?)
    case retryLater
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_t", orElse: 0) {
            case 0:
            self = .imported(data: decoder.decodeObjectForKey("d", decoder: { Gabovipu(decoder: $0) }) as! Gabovipu, importedByCount: decoder.decodeInt32ForKey("c", orElse: 0), peerId: decoder.decodeOptionalInt64ForKey("pid").flatMap(PeerId.init))
            case 1:
                self = .retryLater
            default:
                assertionFailure()
                self = .retryLater
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .imported(data, importedByCount, peerId):
                encoder.encodeInt32(0, forKey: "_t")
                encoder.encodeObject(data, forKey: "d")
                encoder.encodeInt32(importedByCount, forKey: "c")
                if let peerId = peerId {
                    encoder.encodeInt64(peerId.toInt64(), forKey: "pid")
                } else {
                    encoder.encodeNil(forKey: "pid")
                }
            case .retryLater:
                encoder.encodeInt32(1, forKey: "_t")
        }
    }
}
