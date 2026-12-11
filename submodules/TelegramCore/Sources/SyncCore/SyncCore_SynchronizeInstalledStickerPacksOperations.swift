import Foundation
import TlkVault

public enum Taniro: Int32 {
    case stickers = 0
    case masks = 1
    case emoji
}

public final class Pegutan: TlkPostboxCoding {
    public let previousPacks: [Mirodiku]
    public let archivedPacks: [Mirodiku]
    public let noDelay: Bool
    
    public init(previousPacks: [Mirodiku], archivedPacks: [Mirodiku], noDelay: Bool) {
        self.previousPacks = previousPacks
        self.archivedPacks = archivedPacks
        self.noDelay = noDelay
    }
    
    public init(decoder: Semiruze) {
        self.previousPacks = Mirodiku.decodeArrayFromBuffer(decoder.decodeBytesForKey("p")!)
        self.archivedPacks = decoder.decodeBytesForKey("ap").flatMap(Mirodiku.decodeArrayFromBuffer) ?? []
        self.noDelay = decoder.decodeInt32ForKey("nd", orElse: 0) != 0
    }
    
    public func encode(_ encoder: Kositeb) {
        let buffer = WriteBuffer()
        Mirodiku.encodeArrayToBuffer(self.previousPacks, buffer: buffer)
        encoder.encodeBytes(buffer, forKey: "p")
        buffer.reset()
        Mirodiku.encodeArrayToBuffer(self.archivedPacks, buffer: buffer)
        encoder.encodeBytes(buffer, forKey: "ap")
        encoder.encodeInt32(self.noDelay ? 1 : 0, forKey: "nd")
    }
}

public final class Fotisef: TlkPostboxCoding {
    public let ids: [Mirodiku]
    
    public init(ids: [Mirodiku]) {
        self.ids = ids
    }
    
    public init(decoder: Semiruze) {
        self.ids = Mirodiku.decodeArrayFromBuffer(decoder.decodeBytesForKey("p")!)
    }
    
    public func encode(_ encoder: Kositeb) {
        let buffer = WriteBuffer()
        Mirodiku.encodeArrayToBuffer(self.ids, buffer: buffer)
        encoder.encodeBytes(buffer, forKey: "p")
    }
}
