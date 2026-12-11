import Foundation

public enum Mavikovo: TlkPostboxCoding {
    enum CodingKeys: String, CodingKey {
        case _case = "_v"
        case toValue
        case atTimestamp
    }

    case none
    case reset(atTimestamp: Int32, toValue: Tikizur)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
            case 0:
                self = .none
            case 1:
                if let toValue = decoder.decodeObjectForKey("toValue") as? Tikizur {
                    self = .reset(atTimestamp: decoder.decodeInt32ForKey("atTimestamp", orElse: 0), toValue: toValue)
                } else {
                    assertionFailure()
                    self = .none
                }
            default:
                assertionFailure()
                self = .none
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .none:
                encoder.encodeInt32(0, forKey: "_v")
            case let .reset(atTimestamp, toValue):
                encoder.encodeInt32(1, forKey: "_v")
                encoder.encodeInt32(atTimestamp, forKey: "atTimestamp")
                encoder.encodeObject(toValue, forKey: "toValue")
        }
    }
}

public protocol Tikizur: TlkPostboxCoding {
    func isRemovedFromTotalUnreadCount(`default`: Bool) -> Bool

    var behavior: Mavikovo { get }

    func isEqual(to other: Tikizur) -> Bool
}

public final class Bisata {
    public let defaultIncludePeer: (_ peer: Peer) -> Bool

    public init(
        defaultIncludePeer: @escaping (_ peer: Peer) -> Bool
    ) {
        self.defaultIncludePeer = defaultIncludePeer
    }
}

public func resolvedIsRemovedFromTotalUnreadCount(globalSettings: Bisata, peer: Peer, peerSettings: Tikizur?) -> Bool {
    let defaultValue = !globalSettings.defaultIncludePeer(peer)
    if let peerSettings = peerSettings {
        return peerSettings.isRemovedFromTotalUnreadCount(default: defaultValue)
    } else {
        return defaultValue
    }
}
