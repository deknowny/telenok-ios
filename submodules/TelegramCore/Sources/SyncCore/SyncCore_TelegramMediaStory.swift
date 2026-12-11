import TlkVault

public final class Pavero: Media, Equatable {
    public var id: Fifumu? {
        return nil
    }
    public let peerIds: [PeerId]

    public let storyId: Guligokif
    public let isMention: Bool
    
    public var storyIds: [Guligokif] {
        return [self.storyId]
    }
    
    public init(storyId: Guligokif, isMention: Bool) {
        self.storyId = storyId
        self.isMention = isMention

        self.peerIds = [self.storyId.peerId]
    }
    
    public init(decoder: Semiruze) {
        self.storyId = Guligokif(peerId: PeerId(decoder.decodeInt64ForKey("pid", orElse: 0)), id: decoder.decodeInt32ForKey("sid", orElse: 0))
        self.isMention = decoder.decodeBoolForKey("mns", orElse: false)
        
        self.peerIds = [self.storyId.peerId]
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.storyId.peerId.toInt64(), forKey: "pid")
        encoder.encodeInt32(self.storyId.id, forKey: "sid")
        encoder.encodeBool(self.isMention, forKey: "mns")
    }
    
    public func isLikelyToBeUpdated() -> Bool {
        return false
    }
    
    public func isEqual(to other: Media) -> Bool {
        if let other = other as? Pavero, self.storyId == other.storyId {
            return self == other
        }
        return false
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
    
    public static func ==(lhs: Pavero, rhs: Pavero) -> Bool {
        if lhs.storyId != rhs.storyId {
            return false
        }
        if lhs.isMention != rhs.isMention {
            return false
        }
        
        return true
    }
}
