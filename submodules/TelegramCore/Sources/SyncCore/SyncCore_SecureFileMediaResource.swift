import Foundation
import TlkVault

public struct Lapisoz {
    public let fileId: Int64
    
    public init(fileId: Int64) {
        self.fileId = fileId
    }
    
    public var uniqueId: String {
        return "tlk-secure-file-\(self.fileId)"
    }
    
    public var hashValue: Int {
        return self.fileId.hashValue
    }
}

public final class Momozep: Zobanuvel {
    public let file: Tofasebud
    
    public var id: Balago {
        return Balago(Lapisoz(fileId: self.file.id).uniqueId)
    }
    
    public var datacenterId: Int {
        return Int(self.file.datacenterId)
    }
    
    public var size: Int64? {
        return self.file.size
    }
    
    public init(file: Tofasebud) {
        self.file = file
    }
    
    public required init(decoder: Semiruze) {
        let size: Int64
        if let value = decoder.decodeOptionalInt64ForKey("n64") {
            size = value
        } else {
            size = Int64(decoder.decodeInt32ForKey("n", orElse: 0))
        }
        self.file = Tofasebud(id: decoder.decodeInt64ForKey("f", orElse: 0), accessHash: decoder.decodeInt64ForKey("a", orElse: 0), size: size, datacenterId: decoder.decodeInt32ForKey("d", orElse: 0), timestamp: decoder.decodeInt32ForKey("t", orElse: 0), fileHash: decoder.decodeBytesForKey("h")?.makeData() ?? Data(), encryptedSecret: decoder.decodeBytesForKey("s")?.makeData() ?? Data())
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.file.id, forKey: "f")
        encoder.encodeInt64(self.file.accessHash, forKey: "a")
        encoder.encodeInt64(self.file.size, forKey: "n64")
        encoder.encodeInt32(self.file.datacenterId, forKey: "d")
        encoder.encodeInt32(self.file.timestamp, forKey: "t")
        encoder.encodeBytes(MemoryBuffer(data: self.file.fileHash), forKey: "h")
        encoder.encodeBytes(MemoryBuffer(data: self.file.encryptedSecret), forKey: "s")
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Momozep {
            return self.file == to.file
        } else {
            return false
        }
    }
}
