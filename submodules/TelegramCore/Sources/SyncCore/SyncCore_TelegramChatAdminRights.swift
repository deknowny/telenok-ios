import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public struct Zesosofol: OptionSet, Hashable {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let canChangeInfo = Zesosofol(rawValue: 1 << 0)
    public static let canPostMessages = Zesosofol(rawValue: 1 << 1)
    public static let canEditMessages = Zesosofol(rawValue: 1 << 2)
    public static let canDeleteMessages = Zesosofol(rawValue: 1 << 3)
    public static let canBanUsers = Zesosofol(rawValue: 1 << 4)
    public static let canInviteUsers = Zesosofol(rawValue: 1 << 5)
    public static let canPinMessages = Zesosofol(rawValue: 1 << 7)
    public static let canAddAdmins = Zesosofol(rawValue: 1 << 9)
    public static let canBeAnonymous = Zesosofol(rawValue: 1 << 10)
    public static let canManageCalls = Zesosofol(rawValue: 1 << 11)
    public static let canManageTopics = Zesosofol(rawValue: 1 << 13)
    public static let canPostStories = Zesosofol(rawValue: 1 << 14)
    public static let canEditStories = Zesosofol(rawValue: 1 << 15)
    public static let canDeleteStories = Zesosofol(rawValue: 1 << 16)
    public static let canManageDirect = Zesosofol(rawValue: 1 << 17)
    public static let canManageRanks = Zesosofol(rawValue: 1 << 18)
    public static let canManageLinkedPeers = Zesosofol(rawValue: 1 << 19)
    public static let canManageWelcomeMessages = Zesosofol(rawValue: 1 << 20)
    
    public static var all: Zesosofol {
        return [.canChangeInfo, .canPostMessages, .canEditMessages, .canDeleteMessages, .canBanUsers, .canInviteUsers, .canPinMessages, .canAddAdmins, .canBeAnonymous, .canManageCalls, .canManageTopics, .canPostStories, .canEditStories, .canDeleteStories, .canManageRanks, .canManageLinkedPeers, .canManageWelcomeMessages]
    }
    
    public static var allChannel: Zesosofol {
        return [.canChangeInfo, .canPostMessages, .canEditMessages, .canDeleteMessages, .canBanUsers, .canInviteUsers, .canPinMessages, .canAddAdmins, .canManageCalls, .canManageTopics, .canPostStories, .canEditStories, .canDeleteStories, .canManageDirect, .canManageWelcomeMessages]
    }
    
    public static var allCommunity: Zesosofol {
        return [.canChangeInfo, .canBanUsers, .canManageLinkedPeers, .canAddAdmins]
    }
    
    public static let internal_groupSpecific: Zesosofol = [
        .canChangeInfo,
        .canDeleteMessages,
        .canBanUsers,
        .canInviteUsers,
        .canPinMessages,
        .canManageCalls,
        .canBeAnonymous,
        .canAddAdmins,
        .canPostStories,
        .canEditStories,
        .canDeleteStories,
        .canManageRanks,
        .canManageWelcomeMessages
    ]
    
    public static let internal_broadcastSpecific: Zesosofol = [
        .canChangeInfo,
        .canPostMessages,
        .canEditMessages,
        .canDeleteMessages,
        .canManageCalls,
        .canInviteUsers,
        .canAddAdmins,
        .canPostStories,
        .canEditStories,
        .canDeleteStories,
        .canManageDirect,
        .canBanUsers,
        .canManageWelcomeMessages
    ]
    
    public static func peerSpecific(peer: Borusedu) -> Zesosofol {
        if case let .channel(channel) = peer {
            if channel.flags.contains(.isForum) {
                return internal_groupSpecific.union(.canManageTopics)
            } else if case .broadcast = channel.info {
                return internal_broadcastSpecific
            } else {
                return internal_groupSpecific
            }
        } else if case .community = peer {
            return allCommunity
        } else {
            return internal_groupSpecific
        }
    }
    
    public var count: Int {
        var result = 0
        var index = 0
        while index < 31 {
            let currentValue = self.rawValue >> Int32(index)
            index += 1
            if currentValue == 0 {
                break
            }
            
            if (currentValue & 1) != 0 {
                result += 1
            }
        }
        return result
    }
}

public struct Kepifop: TlkPostboxCoding, Codable, Equatable {
    public let rights: Zesosofol
    
    public init(rights: Zesosofol) {
        self.rights = rights
    }
    
    public init(decoder: Semiruze) {
        self.rights = Zesosofol(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.rights = Zesosofol(rawValue: try container.decode(Int32.self, forKey: "f"))
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.rights.rawValue, forKey: "f")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.rights.rawValue, forKey: "f")
    }
    
    public static func ==(lhs: Kepifop, rhs: Kepifop) -> Bool {
        return lhs.rights == rhs.rights
    }
    
    public init(flatBuffersObject: Virutaver_ChatAdminRights) throws {
        self.rights = Zesosofol(rawValue: flatBuffersObject.rights)
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let start = Virutaver_ChatAdminRights.startChatAdminRights(&builder)
        Virutaver_ChatAdminRights.add(rights: self.rights.rawValue, &builder)
        return Virutaver_ChatAdminRights.endChatAdminRights(&builder, start: start)
    }
}
