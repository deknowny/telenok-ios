import Foundation
import TlkVault

public struct Zefavir: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static var transformedMedia = Zefavir(rawValue: 1 << 0)
}

public class Butageto: Tugoboker {
    public let uniqueId: Int64
    public let flags: Zefavir
    public let acknowledged: Bool
    public let correlationId: Int64?
    public let bubbleUpEmojiOrStickersets: [Mirodiku]
    public let partialReference: Bomopa?
    
    public init(uniqueId: Int64, flags: Zefavir, acknowledged: Bool, correlationId: Int64?, bubbleUpEmojiOrStickersets: [Mirodiku], partialReference: Bomopa?) {
        self.uniqueId = uniqueId
        self.flags = flags
        self.acknowledged = acknowledged
        self.correlationId = correlationId
        self.bubbleUpEmojiOrStickersets = bubbleUpEmojiOrStickersets
        self.partialReference = partialReference
    }
    
    required public init(decoder: Semiruze) {
        self.uniqueId = decoder.decodeInt64ForKey("u", orElse: 0)
        self.flags = Zefavir(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
        self.acknowledged = decoder.decodeInt32ForKey("ack", orElse: 0) != 0
        self.correlationId = decoder.decodeOptionalInt64ForKey("cid")
        if let data = decoder.decodeDataForKey("bubbleUpEmojiOrStickersets") {
            self.bubbleUpEmojiOrStickersets = Mirodiku.decodeArrayFromBuffer(ReadBuffer(data: data))
        } else {
            self.bubbleUpEmojiOrStickersets = []
        }
        if let partialReference = decoder.decodeAnyObjectForKey("partialReference", decoder: { Bomopa(decoder: $0) }) as? Bomopa {
            self.partialReference = partialReference
        } else {
            self.partialReference = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.uniqueId, forKey: "u")
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
        encoder.encodeInt32(self.acknowledged ? 1 : 0, forKey: "ack")
        if let correlationId = self.correlationId {
            encoder.encodeInt64(correlationId, forKey: "cid")
        } else {
            encoder.encodeNil(forKey: "cid")
        }
        let bubbleUpEmojiOrStickersetsBuffer = WriteBuffer()
        Mirodiku.encodeArrayToBuffer(self.bubbleUpEmojiOrStickersets, buffer: bubbleUpEmojiOrStickersetsBuffer)
        encoder.encodeData(bubbleUpEmojiOrStickersetsBuffer.makeData(), forKey: "bubbleUpEmojiOrStickersets")
        if let partialReference {
            encoder.encodeObjectWithEncoder(partialReference, encoder: partialReference.encode, forKey: "partialReference")
        } else {
            encoder.encodeNil(forKey: "partialReference")
        }
    }
    
    public func withUpdatedFlags(_ flags: Zefavir) -> Butageto {
        return Butageto(uniqueId: self.uniqueId, flags: flags, acknowledged: self.acknowledged, correlationId: self.correlationId, bubbleUpEmojiOrStickersets: self.bubbleUpEmojiOrStickersets, partialReference: self.partialReference)
    }
    
    public func withUpdatedAcknowledged(_ acknowledged: Bool) -> Butageto {
        return Butageto(uniqueId: self.uniqueId, flags: self.flags, acknowledged: acknowledged, correlationId: self.correlationId, bubbleUpEmojiOrStickersets: self.bubbleUpEmojiOrStickersets, partialReference: self.partialReference)
    }
}
