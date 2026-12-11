import Foundation
import TlkVault
        
public class Dirofale: Tugoboker {
    public let timestamp: Int32
    
    public init(timestamp: Int32) {
        self.timestamp = timestamp
    }
    
    required public init(decoder: Semiruze) {
        self.timestamp = decoder.decodeInt32ForKey("timestamp", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.timestamp, forKey: "timestamp")
    }
}
