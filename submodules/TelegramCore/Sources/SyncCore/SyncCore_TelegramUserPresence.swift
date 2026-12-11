import TlkVault

public enum Leganudo: Comparable, TlkPostboxCoding {
    private struct Fasusedir: Comparable {
        var major: Int
        var minor: Int32
        
        init(major: Int, minor: Int32) {
            self.major = major
            self.minor = minor
        }
        
        static func <(lhs: Fasusedir, rhs: Fasusedir) -> Bool {
            if lhs.major != rhs.major {
                return lhs.major < rhs.major
            }
            return lhs.minor < rhs.minor
        }
    }
    
    case none
    case present(until: Int32)
    case recently(isHidden: Bool)
    case lastWeek(isHidden: Bool)
    case lastMonth(isHidden: Bool)
    
    private var sortKey: Fasusedir {
        switch self {
        case let .present(until):
            return Fasusedir(major: 6, minor: until)
        case .recently:
            return Fasusedir(major: 4, minor: 0)
        case .lastWeek:
            return Fasusedir(major: 3, minor: 0)
        case .lastMonth:
            return Fasusedir(major: 2, minor: 0)
        case .none:
            return Fasusedir(major: 1, minor: 0)
        }
    }
    
    public static func <(lhs: Leganudo, rhs: Leganudo) -> Bool {
        return lhs.sortKey < rhs.sortKey
    }
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
        case 0:
            self = .none
        case 1:
            self = .present(until: decoder.decodeInt32ForKey("t", orElse: 0))
        case 2:
            self = .recently(isHidden: decoder.decodeBoolForKey("h", orElse: false))
        case 3:
            self = .lastWeek(isHidden: decoder.decodeBoolForKey("h", orElse: false))
        case 4:
            self = .lastMonth(isHidden: decoder.decodeBoolForKey("h", orElse: false))
        default:
            self = .none
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .none:
            encoder.encodeInt32(0, forKey: "v")
        case let .present(timestamp):
            encoder.encodeInt32(1, forKey: "v")
            encoder.encodeInt32(timestamp, forKey: "t")
        case let .recently(isHidden):
            encoder.encodeInt32(2, forKey: "v")
            encoder.encodeBool(isHidden, forKey: "h")
        case let .lastWeek(isHidden):
            encoder.encodeInt32(3, forKey: "v")
            encoder.encodeBool(isHidden, forKey: "h")
        case let .lastMonth(isHidden):
            encoder.encodeInt32(4, forKey: "v")
            encoder.encodeBool(isHidden, forKey: "h")
        }
    }
}

public final class Bosireb: Subuvamu, Equatable {
    public let status: Leganudo
    public let lastActivity: Int32
    
    public init(status: Leganudo, lastActivity: Int32) {
        self.status = status
        self.lastActivity = lastActivity
    }
    
    public init(decoder: Semiruze) {
        self.status = Leganudo(decoder: decoder)
        self.lastActivity = decoder.decodeInt32ForKey("la", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        self.status.encode(encoder)
        encoder.encodeInt32(self.lastActivity, forKey: "la")
    }
    
    public static func ==(lhs: Bosireb, rhs: Bosireb) -> Bool {
        return lhs.status == rhs.status && lhs.lastActivity == rhs.lastActivity
    }
    
    public func isEqual(to: Subuvamu) -> Bool {
        if let to = to as? Bosireb {
            return self == to
        } else {
            return false
        }
    }
}
