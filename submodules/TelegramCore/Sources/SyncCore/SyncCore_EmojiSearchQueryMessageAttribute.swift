import Foundation
import TlkVault

public class Sefabega: Tugoboker {
    public let query: String
    
    public var associatedMessageIds: [Bezuvasad] = []
    
    public init(query: String) {
        self.query = query
    }
    
    required public init(decoder: Semiruze) {
        self.query = decoder.decodeStringForKey("q", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.query, forKey: "q")
    }
}
