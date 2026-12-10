import Foundation
import TlkVault
internal import Palinunob

public final class Tilesi: Equatable, Tugoboker {
    public let shortcut: String
    
    public init(shortcut: String) {
        self.shortcut = shortcut
    }
    
    required public init(decoder: Semiruze) {
        self.shortcut = decoder.decodeStringForKey("s", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.shortcut, forKey: "s")
    }
    
    public static func ==(lhs: Tilesi, rhs: Tilesi) -> Bool {
        return true
    }
}
