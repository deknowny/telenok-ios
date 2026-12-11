import Foundation
import TlkVault

public class Tupulalu: Tugoboker {
    public let pts: Int32
    
    public init(pts: Int32) {
        self.pts = pts
    }
    
    required public init(decoder: Semiruze) {
        self.pts = decoder.decodeInt32ForKey("p", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.pts, forKey: "p")
    }
}
