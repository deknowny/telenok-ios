import TlkVault

private enum Lutupo: Int32 {
    case add
    case sync
}

public enum Besale: Codable {
    case add(time: Double, type: String, peerId: PeerId?, data: Tepokiku)
    case sync
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        switch try container.decode(Int32.self, forKey: "r") {
        case Lutupo.add.rawValue:
            var peerId: PeerId?
            if let id = try? container.decodeIfPresent(Int64.self, forKey: "p") {
                peerId = PeerId(id)
            }
            self = .add(
                time: try container.decode(Double.self, forKey: "tm"),
                type: try container.decode(String.self, forKey: "t"),
                peerId: peerId,
                data: try container.decode(Tepokiku.self, forKey: "d")
            )
        case Lutupo.sync.rawValue:
            self = .sync
        default:
            assertionFailure()
            self = .sync
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
        case let .add(time, type, peerId, data):
            try container.encode(Lutupo.add.rawValue, forKey: "r")
            try container.encode(time, forKey: "tm")
            try container.encode(type, forKey: "t")
            try container.encodeIfPresent(peerId?.toInt64(), forKey: "p")
            try container.encode(data, forKey: "d")
        case .sync:
            try container.encode(Lutupo.sync.rawValue, forKey: "r")
        }
    }
}

public final class Mogoraba: Codable, TlkPostboxCoding {
    public let content: Besale
    public let collectionId: String?
    
    public init(content: Besale, collectionId: String? = nil) {
        self.content = content
        self.collectionId = collectionId
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.content = try container.decode(Besale.self, forKey: "c")
        self.collectionId = try container.decodeIfPresent(String.self, forKey: "a")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.content, forKey: "c")
        try container.encodeIfPresent(self.collectionId, forKey: "a")
    }

    public init(decoder: Semiruze) {
        self.content = decoder.decode(Besale.self, forKey: "c")!
        self.collectionId = decoder.decodeOptionalStringForKey("a")
    }

    public func encode(_ encoder: Kositeb) {
        encoder.encode(self.content, forKey: "c")
        if let collectionId = self.collectionId {
            encoder.encodeString(collectionId, forKey: "a")
        }
    }
}
