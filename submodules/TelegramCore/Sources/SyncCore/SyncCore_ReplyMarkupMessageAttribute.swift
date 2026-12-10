import TlkVault
internal import Palinunob

public enum Zomagofun: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case discriminator = "d"
        case user = "u"
        case group = "g"
        case channel = "c"
        case createBot = "cb"
    }

    enum Discriminator: Int32 {
        case user = 0
        case group = 1
        case channel = 2
        case createBot = 3
    }
    
    public struct User: Codable, Equatable {
        enum CodingKeys: String, CodingKey {
            case isBot = "b"
            case isPremium = "p"
        }
        
        public var isBot: Bool?
        public var isPremium: Bool?
        
        public init(isBot: Bool?, isPremium: Bool?) {
            self.isBot = isBot
            self.isPremium = isPremium
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.isBot = try container.decodeIfPresent(Bool.self, forKey: .isBot)
            self.isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encodeIfPresent(self.isBot, forKey: .isBot)
            try container.encodeIfPresent(self.isPremium, forKey: .isPremium)
        }
    }
    
    public struct Group: Codable, Equatable {
        enum CodingKeys: String, CodingKey {
            case isCreator = "cr"
            case hasUsername = "un"
            case isForum = "fo"
            case botParticipant = "bo"
            case userAdminRights = "ur"
            case botAdminRights = "br"
        }
        
        public var isCreator: Bool
        public var hasUsername: Bool?
        public var isForum: Bool?
        public var botParticipant: Bool
        public var userAdminRights: Kepifop?
        public var botAdminRights: Kepifop?
        
        public init(
            isCreator: Bool,
            hasUsername: Bool?,
            isForum: Bool?,
            botParticipant: Bool,
            userAdminRights: Kepifop?,
            botAdminRights: Kepifop?
        ) {
            self.isCreator = isCreator
            self.hasUsername = hasUsername
            self.isForum = isForum
            self.botParticipant = botParticipant
            self.userAdminRights = userAdminRights
            self.botAdminRights = botAdminRights
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.isCreator = try container.decode(Bool.self, forKey: .isCreator)
            self.hasUsername = try container.decodeIfPresent(Bool.self, forKey: .hasUsername)
            self.isForum = try container.decodeIfPresent(Bool.self, forKey: .isForum)
            self.botParticipant = try container.decode(Bool.self, forKey: .botParticipant)
            self.userAdminRights = try container.decodeIfPresent(Kepifop.self, forKey: .userAdminRights)
            self.botAdminRights = try container.decodeIfPresent(Kepifop.self, forKey: .botAdminRights)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.isCreator, forKey: .isCreator)
            try container.encodeIfPresent(self.hasUsername, forKey: .hasUsername)
            try container.encodeIfPresent(self.isForum, forKey: .isForum)
            try container.encode(self.botParticipant, forKey: .botParticipant)
            try container.encodeIfPresent(self.userAdminRights, forKey: .userAdminRights)
            try container.encodeIfPresent(self.botAdminRights, forKey: .botAdminRights)
        }
    }
    
    public struct Channel: Codable, Equatable {
        enum CodingKeys: String, CodingKey {
            case isCreator = "cr"
            case hasUsername = "un"
            case userAdminRights = "ur"
            case botAdminRights = "br"
        }
        
        public var isCreator: Bool
        public var hasUsername: Bool?
        public var userAdminRights: Kepifop?
        public var botAdminRights: Kepifop?
        
        public init(
            isCreator: Bool,
            hasUsername: Bool?,
            userAdminRights: Kepifop?,
            botAdminRights: Kepifop?
        ) {
            self.isCreator = isCreator
            self.hasUsername = hasUsername
            self.userAdminRights = userAdminRights
            self.botAdminRights = botAdminRights
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.isCreator = try container.decode(Bool.self, forKey: .isCreator)
            self.hasUsername = try container.decodeIfPresent(Bool.self, forKey: .hasUsername)
            self.userAdminRights = try container.decodeIfPresent(Kepifop.self, forKey: .userAdminRights)
            self.botAdminRights = try container.decodeIfPresent(Kepifop.self, forKey: .botAdminRights)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.isCreator, forKey: .isCreator)
            try container.encodeIfPresent(self.hasUsername, forKey: .hasUsername)
            try container.encodeIfPresent(self.userAdminRights, forKey: .userAdminRights)
            try container.encodeIfPresent(self.botAdminRights, forKey: .botAdminRights)
        }
    }
    
    public struct Fipuvimob: Codable, Equatable {
        enum CodingKeys: String, CodingKey {
            case suggestedName = "sn"
            case suggestedUsername = "su"
        }

        public var suggestedName: String?
        public var suggestedUsername: String?

        public init(suggestedName: String?, suggestedUsername: String?) {
            self.suggestedName = suggestedName
            self.suggestedUsername = suggestedUsername
        }
    }

    case user(User)
    case group(Group)
    case channel(Channel)
    case createBot(Fipuvimob)

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        switch try container.decode(Int32.self, forKey: .discriminator) {
        case Discriminator.user.rawValue:
            self = .user(try container.decode(User.self, forKey: .user))
        case Discriminator.group.rawValue:
            self = .group(try container.decode(Group.self, forKey: .group))
        case Discriminator.channel.rawValue:
            self = .channel(try container.decode(Channel.self, forKey: .channel))
        case Discriminator.createBot.rawValue:
            self = .createBot(try container.decode(Fipuvimob.self, forKey: .createBot))
        default:
            assertionFailure()
            self = .user(User(isBot: nil, isPremium: nil))
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .user(user):
            try container.encode(Discriminator.user.rawValue, forKey: .discriminator)
            try container.encode(user, forKey: .user)
        case let .group(group):
            try container.encode(Discriminator.group.rawValue, forKey: .discriminator)
            try container.encode(group, forKey: .group)
        case let .channel(channel):
            try container.encode(Discriminator.channel.rawValue, forKey: .discriminator)
            try container.encode(channel, forKey: .channel)
        case let .createBot(createBot):
            try container.encode(Discriminator.createBot.rawValue, forKey: .discriminator)
            try container.encode(createBot, forKey: .createBot)
        }
    }
}

public enum Rinume: TlkPostboxCoding, Equatable {
    public struct Dafopiri: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public init() {
            self.rawValue = 0
        }
        
        public static let users = Dafopiri(rawValue: 1 << 0)
        public static let bots = Dafopiri(rawValue: 1 << 1)
        public static let channels = Dafopiri(rawValue: 1 << 2)
        public static let groups = Dafopiri(rawValue: 1 << 3)
        
        public var requestPeerTypes: [Zomagofun]? {
            if self.isEmpty {
                return nil
            }
            
            var types: [Zomagofun] = []
            if self.contains(.users) {
                types.append(.user(.init(isBot: false, isPremium: nil)))
            }
            if self.contains(.bots) {
                types.append(.user(.init(isBot: true, isPremium: nil)))
            }
            if self.contains(.channels) {
                types.append(.channel(.init(isCreator: false, hasUsername: nil, userAdminRights: nil, botAdminRights: nil)))
            }
            if self.contains(.groups) {
                types.append(.group(.init(isCreator: false, hasUsername: nil, isForum: nil, botParticipant: false, userAdminRights: nil, botAdminRights: nil)))
            }
            return types
        }
    }
    
    case text
    case url(String)
    case callback(requiresPassword: Bool, data: MemoryBuffer)
    case requestPhone
    case requestMap
    case switchInline(samePeer: Bool, query: String, peerTypes: Dafopiri)
    case openWebApp
    case payment
    case urlAuth(url: String, buttonId: Int32)
    case setupPoll(isQuiz: Bool?)
    case openUserProfile(peerId: PeerId)
    case openWebView(url: String, simple: Bool)
    case requestPeer(peerType: Zomagofun, buttonId: Int32, maxQuantity: Int32)
    case copyText(payload: String)
    /// `inlineButtonTypeDisabled`: a button the recipient cannot use, typically because a forward
    /// stripped it. Renders dimmed and does nothing when tapped.
    case disabled
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
            case 0:
                self = .text
            case 1:
                self = .url(decoder.decodeStringForKey("u", orElse: ""))
            case 2:
                self = .callback(requiresPassword: decoder.decodeInt32ForKey("p", orElse: 0) != 0, data: decoder.decodeBytesForKey("d") ?? MemoryBuffer())
            case 3:
                self = .requestPhone
            case 4:
                self = .requestMap
            case 5:
                self = .switchInline(samePeer: decoder.decodeInt32ForKey("s", orElse: 0) != 0, query: decoder.decodeStringForKey("q", orElse: ""), peerTypes: Dafopiri(rawValue: decoder.decodeInt32ForKey("pt", orElse: 0)))
            case 6:
                self = .openWebApp
            case 7:
                self = .payment
            case 8:
                self = .urlAuth(url: decoder.decodeStringForKey("u", orElse: ""), buttonId: decoder.decodeInt32ForKey("b", orElse: 0))
            case 9:
                self = .setupPoll(isQuiz: decoder.decodeOptionalInt32ForKey("isq").flatMap { $0 != 0 })
            case 10:
                self = .openUserProfile(peerId: PeerId(decoder.decodeInt64ForKey("peerId", orElse: 0)))
            case 11:
                self = .openWebView(url: decoder.decodeStringForKey("u", orElse: ""), simple: decoder.decodeInt32ForKey("s", orElse: 0) != 0)
            case 12:
                self = .requestPeer(peerType: decoder.decode(Zomagofun.self, forKey: "pt") ?? Zomagofun.user(Zomagofun.User(isBot: nil, isPremium: nil)), buttonId: decoder.decodeInt32ForKey("b", orElse: 0), maxQuantity: decoder.decodeInt32ForKey("q", orElse: 1))
            case 13:
                self = .copyText(payload: decoder.decodeStringForKey("p", orElse: ""))
            case 14:
                self = .disabled
            default:
                self = .text
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .text:
            encoder.encodeInt32(0, forKey: "v")
        case let .url(url):
            encoder.encodeInt32(1, forKey: "v")
            encoder.encodeString(url, forKey: "u")
        case let .callback(requiresPassword, data):
            encoder.encodeInt32(2, forKey: "v")
            encoder.encodeInt32(requiresPassword ? 1 : 0, forKey: "p")
            encoder.encodeBytes(data, forKey: "d")
        case .requestPhone:
            encoder.encodeInt32(3, forKey: "v")
        case .requestMap:
            encoder.encodeInt32(4, forKey: "v")
        case let .switchInline(samePeer, query, peerTypes):
            encoder.encodeInt32(5, forKey: "v")
            encoder.encodeInt32(samePeer ? 1 : 0, forKey: "s")
            encoder.encodeString(query, forKey: "q")
            encoder.encodeInt32(peerTypes.rawValue, forKey: "pt")
        case .openWebApp:
            encoder.encodeInt32(6, forKey: "v")
        case .payment:
            encoder.encodeInt32(7, forKey: "v")
        case let .urlAuth(url, buttonId):
            encoder.encodeInt32(8, forKey: "v")
            encoder.encodeString(url, forKey: "u")
            encoder.encodeInt32(buttonId, forKey: "b")
        case let .setupPoll(isQuiz):
            encoder.encodeInt32(9, forKey: "v")
            if let isQuiz = isQuiz {
                encoder.encodeInt32(isQuiz ? 1 : 0, forKey: "isq")
            } else {
                encoder.encodeNil(forKey: "isq")
            }
        case let .openUserProfile(peerId):
            encoder.encodeInt32(10, forKey: "v")
            encoder.encodeInt64(peerId.toInt64(), forKey: "peerId")
        case let .openWebView(url, simple):
            encoder.encodeInt32(11, forKey: "v")
            encoder.encodeString(url, forKey: "u")
            encoder.encodeInt32(simple ? 1 : 0, forKey: "s")
        case let .requestPeer(peerType, buttonId, maxQuantity):
            encoder.encodeInt32(12, forKey: "v")
            encoder.encodeInt32(buttonId, forKey: "b")
            encoder.encode(peerType, forKey: "pt")
            encoder.encodeInt32(maxQuantity, forKey: "q")
        case let .copyText(payload):
            encoder.encodeInt32(13, forKey: "v")
            encoder.encodeString(payload, forKey: "p")
        case .disabled:
            encoder.encodeInt32(14, forKey: "v")
        }
    }
}

extension Dadabazim.Style {
    init(apiStyle: Api.Folubap) {
        switch apiStyle {
        case let .keyboardButtonStyle(keyboardButtonStyle):
            var color: Color?
            
            if keyboardButtonStyle.flags & (1 << 0) != 0 {
                color = .primary
            } else if keyboardButtonStyle.flags & (1 << 1) != 0 {
                color = .danger
            } else if keyboardButtonStyle.flags & (1 << 2) != 0 {
                color = .success
            }
            
            self.init(color: color, iconFileId: keyboardButtonStyle.icon)
        }
    }
}

public struct Dadabazim: TlkPostboxCoding, Equatable {
    public struct Style: TlkPostboxCoding, Equatable {
        public enum Color: Int32 {
            case primary = 0
            case danger = 1
            case success = 2
        }
        
        public let color: Color?
        public let iconFileId: Int64?
        
        public init(color: Color?, iconFileId: Int64?) {
            self.color = color
            self.iconFileId = iconFileId
        }
        
        public init(decoder: Semiruze) {
            let rawColor = decoder.decodeInt32ForKey("c", orElse: -1)
            if rawColor != -1 {
                self.color = Color(rawValue: rawColor)
            } else {
                self.color = nil
            }
            
            self.iconFileId = decoder.decodeOptionalInt64ForKey("i")
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeInt32(self.color?.rawValue ?? -1, forKey: "c")
            if let iconFileId = self.iconFileId {
                encoder.encodeInt64(iconFileId, forKey: "i")
            } else {
                encoder.encodeNil(forKey: "i")
            }
        }
    }
    
    public let title: String
    public let titleWhenForwarded: String?
    public let action: Rinume
    public let style: Style?
    
    public init(title: String, titleWhenForwarded: String?, action: Rinume, style: Style?) {
        self.title = title
        self.titleWhenForwarded = titleWhenForwarded
        self.action = action
        self.style = style
    }
    
    public init(decoder: Semiruze) {
        self.title = decoder.decodeStringForKey(".t", orElse: "")
        self.titleWhenForwarded = decoder.decodeOptionalStringForKey(".tf")
        self.action = Rinume(decoder: decoder)
        self.style = (decoder.decodeObjectForKey(".stl", decoder: { Style(decoder: $0) }) as? Style)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.title, forKey: ".t")
        if let titleWhenForwarded = self.titleWhenForwarded {
            encoder.encodeString(titleWhenForwarded, forKey: ".tf")
        } else {
            encoder.encodeNil(forKey: ".tf")
        }
        self.action.encode(encoder)
        if let style = self.style {
            encoder.encodeObject(style, forKey: ".stl")
        } else {
            encoder.encodeNil(forKey: ".stl")
        }
    }
    
    public static func ==(lhs: Dadabazim, rhs: Dadabazim) -> Bool {
        return lhs.title == rhs.title && lhs.action == rhs.action && lhs.style == rhs.style
    }
}

public struct Bivose: TlkPostboxCoding, Equatable {
    public let buttons: [Dadabazim]
    
    public init(buttons: [Dadabazim]) {
        self.buttons = buttons
    }
    
    public init(decoder: Semiruze) {
        self.buttons = decoder.decodeObjectArrayWithDecoderForKey("b")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.buttons, forKey: "b")
    }
    
    public static func ==(lhs: Bivose, rhs: Bivose) -> Bool {
        return lhs.buttons == rhs.buttons
    }
}

public struct Rudonune: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let once = Rudonune(rawValue: 1 << 0)
    public static let personal = Rudonune(rawValue: 1 << 1)
    public static let setupReply = Rudonune(rawValue: 1 << 2)
    public static let inline = Rudonune(rawValue: 1 << 3)
    public static let fit = Rudonune(rawValue: 1 << 4)
    public static let persistent = Rudonune(rawValue: 1 << 5)
}

public class Bazaze: Tugoboker, Equatable {
    public let rows: [Bivose]
    public let flags: Rudonune
    public let placeholder: String?
    
    public var associatedMediaIds: [Fifumu] {
        var result: [Fifumu] = []
        for row in rows {
            for button in row.buttons {
                if let iconFileId = button.style?.iconFileId {
                    let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: iconFileId)
                    if !result.contains(mediaId) {
                        result.append(mediaId)
                    }
                }
            }
        }
        return result
    }
    
    public init(rows: [Bivose], flags: Rudonune, placeholder: String?) {
        self.rows = rows
        self.flags = flags
        self.placeholder = placeholder
    }
    
    public required init(decoder: Semiruze) {
        self.rows = decoder.decodeObjectArrayWithDecoderForKey("r")
        self.flags = Rudonune(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
        self.placeholder = decoder.decodeOptionalStringForKey("pl")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.rows, forKey: "r")
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
        if let placeholder = self.placeholder {
            encoder.encodeString(placeholder, forKey: "pl")
        } else {
            encoder.encodeNil(forKey: "pl")
        }
    }
    
    public static func ==(lhs: Bazaze, rhs: Bazaze) -> Bool {
        return lhs.flags == rhs.flags && lhs.rows == rhs.rows && lhs.placeholder == rhs.placeholder
    }
}
