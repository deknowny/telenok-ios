import Foundation
import TlkVault


public struct Fasunefob: TlkPostboxCoding {
    public let topReceivedOperationIndex: Int32
    public let operationIndex: Int32
    
    public init(topReceivedOperationIndex: Int32, operationIndex: Int32) {
        self.topReceivedOperationIndex = topReceivedOperationIndex
        self.operationIndex = operationIndex
    }
    
    public init(decoder: Semiruze) {
        self.topReceivedOperationIndex = decoder.decodeInt32ForKey("r", orElse: 0)
        self.operationIndex = decoder.decodeInt32ForKey("o", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.topReceivedOperationIndex, forKey: "r")
        encoder.encodeInt32(self.operationIndex, forKey: "o")
    }
}

public final class Bazemo: TlkPostboxCoding {
    public let timestamp: Int32
    public let layer: Int32
    public let sequenceInfo: Fasunefob?
    public let contents: MemoryBuffer
    public let file: Melurirom?
    /// Telenok: a post-quantum payload found in the `random_bytes` of the message's layer wrapper
    /// (`TelenokPQMessage`); acted on, in sequence order, when the message is a noop.
    public let telenokPQPayload: Data?
    
    public init(timestamp: Int32, layer: Int32, sequenceInfo: Fasunefob?, contents: MemoryBuffer, file: Melurirom?, telenokPQPayload: Data? = nil) {
        self.timestamp = timestamp
        self.layer = layer
        self.sequenceInfo = sequenceInfo
        self.contents = contents
        self.file = file
        self.telenokPQPayload = telenokPQPayload
    }
    
    public init(decoder: Semiruze) {
        self.timestamp = decoder.decodeInt32ForKey("t", orElse: 0)
        self.layer = decoder.decodeInt32ForKey("l", orElse: 0)
        self.sequenceInfo = decoder.decodeObjectForKey("s", decoder: { Fasunefob(decoder: $0) }) as? Fasunefob
        self.contents = decoder.decodeBytesForKey("c")!
        self.file = decoder.decodeObjectForKey("f", decoder: { Melurirom(decoder: $0) }) as? Melurirom
        self.telenokPQPayload = decoder.decodeDataForKey("tpq")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.timestamp, forKey: "t")
        encoder.encodeInt32(self.layer, forKey: "l")
        if let sequenceInfo = self.sequenceInfo {
            encoder.encodeObject(sequenceInfo, forKey: "s")
        } else {
            encoder.encodeNil(forKey: "s")
        }
        encoder.encodeBytes(self.contents, forKey: "c")
        if let file = self.file {
            encoder.encodeObject(file, forKey: "f")
        } else {
            encoder.encodeNil(forKey: "f")
        }
        if let telenokPQPayload = self.telenokPQPayload {
            encoder.encodeData(telenokPQPayload, forKey: "tpq")
        } else {
            encoder.encodeNil(forKey: "tpq")
        }
    }
}
