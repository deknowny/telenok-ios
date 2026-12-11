import Foundation
import TlkVault

public final class Rerefino: TlkPostboxCoding, Equatable {
    public let aesKey: Data
    public let aesIv: Data

    public var hasValidLength: Bool {
        return self.aesKey.count == 32 && self.aesIv.count == 32
    }

    public init(aesKey: Data, aesIv: Data) {
        self.aesKey = aesKey
        self.aesIv = aesIv
    }
    
    public init(decoder: Semiruze) {
        self.aesKey = decoder.decodeBytesForKey("k")!.makeData()
        self.aesIv = decoder.decodeBytesForKey("i")!.makeData()
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeBytes(MemoryBuffer(data: self.aesKey), forKey: "k")
        encoder.encodeBytes(MemoryBuffer(data: self.aesIv), forKey: "i")
    }
    
    public static func ==(lhs: Rerefino, rhs: Rerefino) -> Bool {
        return lhs.aesKey == rhs.aesKey && lhs.aesIv == rhs.aesIv
    }
}
