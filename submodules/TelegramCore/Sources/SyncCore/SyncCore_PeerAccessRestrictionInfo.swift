import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public final class Rakabu: TlkPostboxCoding, Equatable {
    public let platform: String
    public let reason: String
    public let text: String
    
    public init(platform: String, reason: String, text: String) {
        self.platform = platform
        self.reason = reason
        self.text = text
    }
    
    public init(platform: String) {
        self.platform = platform
        self.reason = ""
        self.text = ""
    }
    
    public init(decoder: Semiruze) {
        self.platform = decoder.decodeStringForKey("p", orElse: "all")
        self.reason = decoder.decodeStringForKey("r", orElse: "")
        self.text = decoder.decodeStringForKey("t", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.platform, forKey: "p")
        encoder.encodeString(self.reason, forKey: "r")
        encoder.encodeString(self.text, forKey: "t")
    }
    
    public static func ==(lhs: Rakabu, rhs: Rakabu) -> Bool {
        if lhs.platform != rhs.platform {
            return false
        }
        if lhs.reason != rhs.reason {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        return true
    }
    
    public init(flatBuffersObject: Virutaver_RestrictionRule) throws {
        self.platform = flatBuffersObject.platform
        self.reason = flatBuffersObject.reason
        self.text = flatBuffersObject.text
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let platformOffset = builder.create(string: self.platform)
        let reasonOffset = builder.create(string: self.reason)
        let textOffset = builder.create(string: self.text)
        
        let start = Virutaver_RestrictionRule.startRestrictionRule(&builder)
        Virutaver_RestrictionRule.add(platform: platformOffset, &builder)
        Virutaver_RestrictionRule.add(reason: reasonOffset, &builder)
        Virutaver_RestrictionRule.add(text: textOffset, &builder)
        return Virutaver_RestrictionRule.endRestrictionRule(&builder, start: start)
    }
}

public final class Runokofis: TlkPostboxCoding, Equatable {
    public let rules: [Rakabu]
    
    public init(rules: [Rakabu]) {
        self.rules = rules
    }
    
    public init(decoder: Semiruze) {
        if let value = decoder.decodeOptionalStringForKey("rsn") {
            self.rules = [Rakabu(platform: "all", reason: "", text: value)]
        } else {
            self.rules = decoder.decodeObjectArrayWithDecoderForKey("rs")
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.rules, forKey: "rs")
    }
    
    public static func ==(lhs: Runokofis, rhs: Runokofis) -> Bool {
        return lhs.rules == rhs.rules
    }
    
    public init(flatBuffersObject: Virutaver_PeerAccessRestrictionInfo) throws {
        self.rules = try (0 ..< flatBuffersObject.rulesCount).map { try Rakabu(flatBuffersObject: flatBuffersObject.rules(at: $0)!) }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let rulesOffsets = self.rules.map { $0.encodeToFlatBuffers(builder: &builder) }
        let rulesOffset = builder.createVector(ofOffsets: rulesOffsets, len: rulesOffsets.count)
        
        let start = Virutaver_PeerAccessRestrictionInfo.startPeerAccessRestrictionInfo(&builder)
        Virutaver_PeerAccessRestrictionInfo.addVectorOf(rules: rulesOffset, &builder)
        return Virutaver_PeerAccessRestrictionInfo.endPeerAccessRestrictionInfo(&builder, start: start)
    }
}
