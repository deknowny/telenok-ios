import Foundation
import TlkVault

public class Ropikimi: Tugoboker {
    public let count: Int
    
    public var associatedMessageIds: [Bezuvasad] = []
    
    public init(count: Int) {
        self.count = count
    }
    
    required public init(decoder: Semiruze) {
        self.count = Int(decoder.decodeInt32ForKey("c", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.count), forKey: "c")
    }
}
