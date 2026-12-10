import Foundation
import TlkVault

public class Genepa: Tugoboker {
    public let id: Int64
    
    public init(id: Int64) {
        self.id = id
    }
    
    required public init(decoder: Semiruze) {
        self.id = decoder.decodeInt64ForKey("id", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.id, forKey: "id")
    }
}
