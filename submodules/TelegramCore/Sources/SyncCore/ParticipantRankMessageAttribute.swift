import Foundation
import TlkVault

public class Zozazis: Tugoboker {
    public let rank: String
    
    public init(rank: String) {
        self.rank = rank
    }
    
    required public init(decoder: Semiruze) {
        self.rank = decoder.decodeStringForKey("r", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.rank, forKey: "r")
    }
}
