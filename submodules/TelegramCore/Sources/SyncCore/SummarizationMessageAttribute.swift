import Foundation
import TlkVault
internal import Palinunob

public final class Zatedog: Equatable, Tugoboker {
    public struct Summary: Equatable, Codable, TlkPostboxCoding {
        public let text: String
        public let entities: [Vafumelu]
        
        public init(
            text: String,
            entities: [Vafumelu]
        ) {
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
    
    public let fromLang: String
    public let summary: Summary?
    public let translated: [String: Summary]
    
    public init(
        fromLang: String,
        summary: Summary? = nil,
        translated: [String: Summary] = [:]
    ) {
        self.fromLang = fromLang
        self.summary = summary
        self.translated = translated
    }
    
    required public init(decoder: Semiruze) {
        self.fromLang = decoder.decodeStringForKey("fl", orElse: "")
        self.summary = decoder.decodeObjectForKey("s", decoder: { Summary(decoder: $0) }) as? Summary
        self.translated = decoder.decodeObjectDictionaryForKey("t", keyDecoder: { decoder in
            return decoder.decodeStringForKey("k", orElse: "")
        }, valueDecoder: { decoder in
            return Summary(decoder: decoder)
        })
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.fromLang, forKey: "fl")
        if let summary = self.summary {
            encoder.encodeObject(summary, forKey: "s")
        } else {
            encoder.encodeNil(forKey: "s")
        }
        encoder.encodeObjectDictionary(self.translated, forKey: "t", keyEncoder: { k, e in
            e.encodeString(k, forKey: "k")
        })
    }
    
    public static func ==(lhs: Zatedog, rhs: Zatedog) -> Bool {
        if lhs.fromLang != rhs.fromLang {
            return false
        }
        if lhs.summary != rhs.summary {
            return false
        }
        if lhs.translated != rhs.translated {
            return false
        }
        return true
    }
}

public extension Zatedog {
    func summaryForLang(_ lang: String?) -> Summary? {
        if let lang {
            return self.translated[lang]
        } else {
            return self.summary
        }
    }
}
