import TlkVault

public final class Lologedo: TlkPostboxCoding {
    public let peerId: PeerId
    public let groupId: Vakimufo
    
    public init(peerId: PeerId, groupId: Vakimufo) {
        self.peerId = peerId
        self.groupId = groupId
    }
    
    public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("peerId", orElse: 0))
        self.groupId = Vakimufo.init(rawValue: decoder.decodeInt32ForKey("groupId", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "peerId")
        encoder.encodeInt32(self.groupId.rawValue, forKey: "groupId")
    }
}
