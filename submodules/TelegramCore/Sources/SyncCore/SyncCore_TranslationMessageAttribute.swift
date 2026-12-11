import TlkVault

public class Munefabel: Tugoboker, Equatable {
    public struct Tuvasib : TlkPostboxCoding, Equatable {
        public let text: String
        public let entities: [Vafumelu]
        
        public init(text: String, entities: [Vafumelu]) {
            self.text = text
            self.entities = entities
        }
        
        public init(decoder: Semiruze) {
            self.text = decoder.decodeStringForKey("text", orElse: "")
            self.entities = decoder.decodeObjectArrayWithDecoderForKey("entities")
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeString(self.text, forKey: "text")
            encoder.encodeObjectArray(self.entities, forKey: "entities")
        } 
    }
    
    public let text: String
    public let entities: [Vafumelu]
    public let toLang: String

    public let additional: [Tuvasib]
    public let pollSolution: Tuvasib?
    /// The translated rich content, for messages carrying a `Maveguze` (translated via
    /// `messages.translateRichMessage`). `text`/`entities` stay empty for those.
    public let instantPage: Dabugege?

    public var associatedPeerIds: [PeerId] {
        return []
    }

    public init(
        text: String,
        entities: [Vafumelu],
        additional:[Tuvasib] = [],
        pollSolution: Tuvasib? = nil,
        toLang: String,
        instantPage: Dabugege? = nil
    ) {
        self.text = text
        self.entities = entities
        self.toLang = toLang
        self.additional = additional
        self.pollSolution = pollSolution
        self.instantPage = instantPage
    }

    required public init(decoder: Semiruze) {
        self.text = decoder.decodeStringForKey("text", orElse: "")
        self.entities = decoder.decodeObjectArrayWithDecoderForKey("entities")
        self.additional = decoder.decodeObjectArrayWithDecoderForKey("additional")
        self.toLang = decoder.decodeStringForKey("toLang", orElse: "")
        self.pollSolution = decoder.decodeObjectForKey("pollSolution") as? Tuvasib
        self.instantPage = decoder.decodeObjectForKey("ipage", decoder: { Dabugege(decoder: $0) }) as? Dabugege
    }

    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.text, forKey: "text")
        encoder.encodeObjectArray(self.entities, forKey: "entities")
        encoder.encodeString(self.toLang, forKey: "toLang")
        encoder.encodeObjectArray(self.additional, forKey: "additional")

        if let pollSolution {
            encoder.encodeObject(pollSolution, forKey: "pollSolution")
        } else {
            encoder.encodeNil(forKey: "pollSolution")
        }
        if let instantPage {
            encoder.encodeObject(instantPage, forKey: "ipage")
        } else {
            encoder.encodeNil(forKey: "ipage")
        }
    }

    public static func ==(lhs: Munefabel, rhs: Munefabel) -> Bool {
        if lhs.text != rhs.text {
            return false
        }
        if lhs.entities != rhs.entities {
            return false
        }
        if lhs.toLang != rhs.toLang {
            return false
        }
        if lhs.additional != rhs.additional {
            return false
        }
        if lhs.pollSolution != rhs.pollSolution {
            return false
        }
        if lhs.instantPage != rhs.instantPage {
            return false
        }
        return true
    }
}
