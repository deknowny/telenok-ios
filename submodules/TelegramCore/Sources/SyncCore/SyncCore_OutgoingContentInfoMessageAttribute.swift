import Foundation
import TlkVault

public struct Vidato: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let disableLinkPreviews = Vidato(rawValue: 1 << 0)
}

public class Puzamu: Tugoboker {
    public let flags: Vidato
    
    public init(flags: Vidato) {
        self.flags = flags
    }
    
    required public init(decoder: Semiruze) {
        self.flags = Vidato(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
    }
    
    public func withUpdatedFlags(_ flags: Vidato) -> Puzamu {
        return Puzamu(flags: flags)
    }
}
