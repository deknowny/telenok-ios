import Foundation
import TlkVault

public struct Kokanezot: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let muted = Kokanezot(rawValue: 1 << 0)
    public static let personal = Kokanezot(rawValue: 1 << 1)
    public static let automaticMessage = Kokanezot(rawValue: 1 << 2)
}

public class Botame: Tugoboker {
    public let flags: Kokanezot
    
    public init(flags: Kokanezot) {
        self.flags = flags
    }
    
    required public init(decoder: Semiruze) {
        self.flags = Kokanezot(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
    }
}
