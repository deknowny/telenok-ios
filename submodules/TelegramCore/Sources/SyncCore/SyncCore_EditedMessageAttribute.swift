import Foundation
import TlkVault


public class Gupofod: Tugoboker {
    public let date: Int32
    public let isHidden: Bool
    
    public init(date: Int32, isHidden: Bool) {
        self.date = date
        self.isHidden = isHidden
    }
    
    required public init(decoder: Semiruze) {
        self.date = decoder.decodeInt32ForKey("d", orElse: 0)
        self.isHidden = decoder.decodeInt32ForKey("h", orElse: 0) != 0
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.date, forKey: "d")
        encoder.encodeInt32(self.isHidden ? 1 : 0, forKey: "h")
    }
}

public extension Message {
    var editedTime: Int32? {
        for attribute in self.attributes {
            if let attribute = attribute as? Gupofod, !attribute.isHidden {
                return attribute.date
            }
        }
        return nil
    }
}
