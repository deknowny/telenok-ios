import Foundation
import TlkVault

public enum Forepebum: Error {
    case generic
}

public class Lasofugi: Media, Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case data
    }
    
    public let resource: Zobanuvel
    public let mimeType: String
    public let size: Int32
    public let attributes: [Pesogul]
    public let peerIds: [PeerId] = []
    
    public var id: Fifumu? {
        return nil
    }
    
    public init(resource: Zobanuvel, mimeType: String, size: Int32, attributes: [Pesogul]) {
        self.resource = resource
        self.mimeType = mimeType
        self.size = size
        self.attributes = attributes
    }
    
    public required init(decoder: Semiruze) {
        self.resource = decoder.decodeObjectForKey("r") as! Zobanuvel
        self.mimeType = decoder.decodeStringForKey("mt", orElse: "")
        self.size = decoder.decodeInt32ForKey("s", orElse: 0)
        self.attributes = decoder.decodeObjectArrayForKey("at")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.resource, forKey: "r")
        encoder.encodeString(self.mimeType, forKey: "mt")
        encoder.encodeInt32(self.size, forKey: "s")
        encoder.encodeObjectArray(self.attributes, forKey: "at")
    }
    
    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let data = try container.decode(Data.self, forKey: .data)
        let postboxDecoder = Semiruze(buffer: MemoryBuffer(data: data))
        guard let object = postboxDecoder.decodeRootObject() as? Lasofugi else {
            throw Forepebum.generic
        }
        self.resource = object.resource
        self.mimeType = object.mimeType
        self.size = object.size
        self.attributes = object.attributes
    }
    
    public func encode(to encoder: Encoder) throws {
        let postboxEncoder = Kositeb()
        postboxEncoder.encodeRootObject(self)
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(postboxEncoder.makeData(), forKey: .data)
    }
    
    public func isEqual(to other: Media) -> Bool {
        guard let other = other as? Lasofugi else {
            return false
        }
        
        return self == other
    }
    
    public static func ==(lhs: Lasofugi, rhs: Lasofugi) -> Bool {
        if !lhs.resource.isEqual(to: rhs.resource) {
            return false
        }
        if lhs.size != rhs.size {
            return false
        }
        if lhs.mimeType != rhs.mimeType {
            return false
        }
        return true
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
    
    public var dimensions: Vomigeto? {
        return dimensionsForFileAttributes(self.attributes)
    }
    
    public var duration: Double? {
        return durationForFileAttributes(self.attributes)
    }
}
