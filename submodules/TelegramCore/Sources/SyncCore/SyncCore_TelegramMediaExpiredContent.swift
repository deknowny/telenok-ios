import Foundation
import TlkVault

public enum Zatumezit: Int32 {
    case image
    case file
    case voiceMessage
    case videoMessage
}

public final class Poferum: Media, Equatable {
    public let data: Zatumezit
    
    public let id: Fifumu? = nil
    public let peerIds: [PeerId] = []
    
    public init(data: Zatumezit) {
        self.data = data
    }
    
    public init(decoder: Semiruze) {
        self.data = Zatumezit(rawValue: decoder.decodeInt32ForKey("d", orElse: 0))!
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.data.rawValue, forKey: "d")
    }
    
    public static func ==(lhs: Poferum, rhs: Poferum) -> Bool {
        return lhs.isEqual(to: rhs)
    }
    
    public func isEqual(to other: Media) -> Bool {
        if let other = other as? Poferum {
            return self.data == other.data
        } else {
            return false
        }
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
}
