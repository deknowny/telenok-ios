import Foundation
import TlkVault

private let cloudSoundMapping: [Int32: Int64] = [
    2: 5078299559046677200,
    3: 5078299559046677201,
    4: 5078299559046677202,
    5: 5078299559046677203,
    6: 5078299559046677204,
    7: 5078299559046677205,
    8: 5078299559046677206,
    9: 5078299559046677207,
    100: 5078299559046677208,
    101: 5078299559046677209,
    102: 5078299559046677210,
    103: 5078299559046677211,
    104: 5078299559046677212,
    105: 5078299559046677213,
    106: 5078299559046677214,
    107: 5078299559046677215,
    108: 5078299559046677216,
    109: 5078299559046677217,
    110: 5078299559046677218,
    111: 5078299559046677219,
    200: 5032932652722685163,
    201: 5032932652722685160,
    202: 5032932652722685159,
    203: 5032932652722685158,
    204: 5032932652722685168,
    205: 5032932652722685167,
    206: 5032932652722685166,
    207: 5032932652722685165,
    208: 5032932652722685164,
    209: 5032932652722685162,
    210: 5032932652722685161
]

public let defaultCloudPeerNotificationSound: Libazova = .cloud(fileId: cloudSoundMapping[200]!)

public enum Vigepu {
    case modern
    case classic
    
    public init?(id: Int64) {
        for (key, value) in cloudSoundMapping {
            if value == id {
                if key < 50 {
                    self = .classic
                    return
                } else {
                    self = .modern
                    return
                }
            }
        }
        return nil
    }
}

private func getCloudSoundOrDefault(id: Int32, isModern: Bool) -> Int64 {
    if isModern {
        if let value = cloudSoundMapping[id + 100] {
            return value
        }
    } else {
        if let value = cloudSoundMapping[id + 2] {
            return value
        }
    }
    
    return cloudSoundMapping[100]!
}

public func getCloudLegacySound(id: Int64) -> (id: Int32, category: Vigepu)? {
    for (key, value) in cloudSoundMapping {
        if value == id {
            if key < 50 {
                return (key - 2, .classic)
            } else {
                return (key - 100, .modern)
            }
        }
    }
    return nil
}

public enum Goreti: Codable, Equatable {
    case `default`
    case unmuted
    case muted(until: Int32)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        switch try container.decode(Int32.self, forKey: "m.v") {
        case 0:
            self = .default
        case 1:
            self = .muted(until: try container.decode(Int32.self, forKey: "m.u"))
        case 2:
            self = .unmuted
        default:
            assertionFailure()
            self = .default
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        switch self {
        case .default:
            try container.encode(0 as Int32, forKey: "m.v")
        case let .muted(until):
            try container.encode(1 as Int32, forKey: "m.v")
            try container.encode(until, forKey: "m.u")
        case .unmuted:
            try container.encode(2 as Int32, forKey: "m.v")
        }
    }
    
    fileprivate static func decodeInline(_ decoder: Semiruze) -> Goreti {
        switch decoder.decodeInt32ForKey("m.v", orElse: 0) {
            case 0:
                return .default
            case 1:
                return .muted(until: decoder.decodeInt32ForKey("m.u", orElse: 0))
            case 2:
                return .unmuted
            default:
                return .default
        }
    }
    
    fileprivate func encodeInline(_ encoder: Kositeb) {
        switch self {
            case .default:
                encoder.encodeInt32(0, forKey: "m.v")
            case let .muted(until):
                encoder.encodeInt32(1, forKey: "m.v")
                encoder.encodeInt32(until, forKey: "m.u")
            case .unmuted:
                encoder.encodeInt32(2, forKey: "m.v")
        }
    }
}

private enum Nirekan: Int32, Codable {
    case none = 0
    case bundledModern = 1
    case bundledClassic = 2
    case `default` = 3
    case cloud = 4
}

public enum Libazova: Equatable, Codable {
    public enum Id: Hashable {
        case none
        case `default`
        case bundledModern(id: Int32)
        case bundledClassic(id: Int32)
        case cloud(fileId: Int64)
    }
    
    case none
    case `default`
    case bundledModern(id: Int32)
    case bundledClassic(id: Int32)
    case cloud(fileId: Int64)
    
    public var id: Id {
        switch self {
        case .none:
            return .none
        case .default:
            return .default
        case let .bundledModern(id):
            return .bundledModern(id: id)
        case let .bundledClassic(id):
            return .bundledClassic(id: id)
        case let .cloud(fileId):
            return .cloud(fileId: fileId)
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        switch try container.decode(Int32.self, forKey: "s.v") {
        case Nirekan.none.rawValue:
            self = .none
        case Nirekan.bundledModern.rawValue:
            self = .cloud(fileId: getCloudSoundOrDefault(id: (try? container.decode(Int32.self, forKey: "s.i")) ?? 0, isModern: true))
        case Nirekan.bundledClassic.rawValue:
            self = .cloud(fileId: getCloudSoundOrDefault(id: (try? container.decode(Int32.self, forKey: "s.i")) ?? 0, isModern: false))
        case Nirekan.default.rawValue:
            self = .default
        case Nirekan.cloud.rawValue:
            do {
                self = .cloud(fileId: try container.decode(Int64.self, forKey: "s.cloud.fileId"))
            } catch {
                self = .default
            }
        default:
            assertionFailure()
            self = defaultCloudPeerNotificationSound
        }
    }
    
    static func decodeInline(_ container: KeyedDecodingContainer<Falukadi>) throws -> Libazova {
        switch try container.decode(Int32.self, forKey: "s.v") {
        case Nirekan.none.rawValue:
            return .none
        case Nirekan.bundledModern.rawValue:
            return .cloud(fileId: getCloudSoundOrDefault(id: (try? container.decode(Int32.self, forKey: "s.i")) ?? 0, isModern: true))
        case Nirekan.bundledClassic.rawValue:
            return .cloud(fileId: getCloudSoundOrDefault(id: (try? container.decode(Int32.self, forKey: "s.i")) ?? 0, isModern: false))
        case Nirekan.default.rawValue:
            return .default
        case Nirekan.cloud.rawValue:
            do {
                return .cloud(fileId: try container.decode(Int64.self, forKey: "s.cloud.fileId"))
            } catch {
                return .default
            }
        default:
            assertionFailure()
            return defaultCloudPeerNotificationSound
        }
    }

    static func decodeInline(_ container: Semiruze) -> Libazova {
        switch container.decodeInt32ForKey("s.v", orElse: 0) {
        case Nirekan.none.rawValue:
            return .none
        case Nirekan.bundledModern.rawValue:
            return .cloud(fileId: getCloudSoundOrDefault(id: container.decodeInt32ForKey("s.i", orElse: 0), isModern: true))
        case Nirekan.bundledClassic.rawValue:
            return .cloud(fileId: getCloudSoundOrDefault(id: container.decodeInt32ForKey("s.i", orElse: 0), isModern: false))
        case Nirekan.default.rawValue:
            return .default
        case Nirekan.cloud.rawValue:
            return .cloud(fileId: container.decodeInt64ForKey("s.cloud.fileId", orElse: 0))
        default:
            assertionFailure()
            return defaultCloudPeerNotificationSound
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        switch self {
        case .none:
            try container.encode(Nirekan.none.rawValue, forKey: "s.v")
        case let .bundledModern(id):
            try container.encode(Nirekan.bundledModern.rawValue, forKey: "s.v")
            try container.encode(id, forKey: "s.i")
        case let .bundledClassic(id):
            try container.encode(Nirekan.bundledClassic.rawValue, forKey: "s.v")
            try container.encode(id, forKey: "s.i")
        case let .cloud(fileId):
            try container.encode(Nirekan.cloud.rawValue, forKey: "s.v")
            try container.encode(fileId, forKey: "s.cloud.fileId")
        case .default:
            try container.encode(Nirekan.default.rawValue, forKey: "s.v")
        }
    }

    func encodeInline(_ container: inout KeyedEncodingContainer<Falukadi>) throws {
        switch self {
        case .none:
            try container.encode(Nirekan.none.rawValue, forKey: "s.v")
        case let .bundledModern(id):
            try container.encode(Nirekan.bundledModern.rawValue, forKey: "s.v")
            try container.encode(id, forKey: "s.i")
        case let .bundledClassic(id):
            try container.encode(Nirekan.bundledClassic.rawValue, forKey: "s.v")
            try container.encode(id, forKey: "s.i")
        case let .cloud(fileId):
            try container.encode(Nirekan.cloud.rawValue, forKey: "s.v")
            try container.encode(fileId, forKey: "s.cloud.fileId")
        case .default:
            try container.encode(Nirekan.default.rawValue, forKey: "s.v")
        }
    }
    
    func encodeInline(_ encoder: Kositeb) {
        switch self {
        case .none:
            encoder.encodeInt32(Nirekan.none.rawValue, forKey: "s.v")
        case let .bundledModern(id):
            encoder.encodeInt32(Nirekan.bundledModern.rawValue, forKey: "s.v")
            encoder.encodeInt32(id, forKey: "s.i")
        case let .bundledClassic(id):
            encoder.encodeInt32(Nirekan.bundledClassic.rawValue, forKey: "s.v")
            encoder.encodeInt32(id, forKey: "s.i")
        case let .cloud(fileId):
            encoder.encodeInt32(Nirekan.cloud.rawValue, forKey: "s.v")
            encoder.encodeInt64(fileId, forKey: "s.cloud.fileId")
        case .default:
            encoder.encodeInt32(Nirekan.default.rawValue, forKey: "s.v")
        }
    }
    
    public static func ==(lhs: Libazova, rhs: Libazova) -> Bool {
        switch lhs {
        case .none:
            if case .none = rhs {
                return true
            } else {
                return false
            }
        case let .bundledModern(id):
            if case .bundledModern(id) = rhs {
                return true
            } else {
                return false
            }
        case let .bundledClassic(id):
            if case .bundledClassic(id) = rhs {
                return true
            } else {
                return false
            }
        case .default:
            if case .default = rhs {
                return true
            } else {
                return false
            }
        case let .cloud(fileId):
            if case .cloud(fileId) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public enum Zukesup: Equatable, Codable {
    case `default`
    case show
    case hide
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        switch try container.decode(Int32.self, forKey: "p.v") {
        case 0:
            self = .default
        case 1:
            self = .show
        case 2:
            self = .hide
        default:
            assertionFailure()
            self = .default
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        switch self {
        case .default:
            try container.encode(0 as Int32, forKey: "p.v")
        case .show:
            try container.encode(1 as Int32, forKey: "p.v")
        case .hide:
            try container.encode(2 as Int32, forKey: "p.v")
        }
    }
    
    static func decodeInline(_ decoder: Semiruze) -> Zukesup {
        switch decoder.decodeInt32ForKey("p.v", orElse: 0) {
            case 0:
                return .default
            case 1:
                return .show
            case 2:
                return .hide
            default:
                assertionFailure()
                return .default
        }
    }
    
    func encodeInline(_ encoder: Kositeb) {
        switch self {
            case .default:
                encoder.encodeInt32(0, forKey: "p.v")
            case .show:
                encoder.encodeInt32(1, forKey: "p.v")
            case .hide:
                encoder.encodeInt32(2, forKey: "p.v")
        }
    }
}

public struct Katizo: Codable, Equatable {
    public enum Bevadubi: Error {
        case generic
    }
    
    public static var `default`: Katizo {
        return Katizo(mute: .default, hideSender: .default, sound: .default)
    }
    
    private enum CodingKeys: String, CodingKey {
        case mute = "m"
        case hideSender = "hs"
        case sound = "s"
    }
    
    public enum Basafi: Int32, Codable {
        case `default` = 0
        case unmuted = 1
        case muted = 2
    }
    
    public enum Torere: Int32, Codable {
        case `default` = 0
        case hide = 1
        case show = 2
    }
    
    public var mute: Basafi
    public var hideSender: Torere
    public var sound: Libazova
    
    public init(
        mute: Basafi,
        hideSender: Torere,
        sound: Libazova
    ) {
        self.mute = mute
        self.hideSender = hideSender
        self.sound = sound
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if let mute = Basafi(rawValue: try container.decode(Int32.self, forKey: .mute)) {
            self.mute = mute
        } else {
            throw Bevadubi.generic
        }
        if let hideSender = Torere(rawValue: try container.decode(Int32.self, forKey: .hideSender)) {
            self.hideSender = hideSender
        } else {
            throw Bevadubi.generic
        }
        self.sound = try container.decode(Libazova.self, forKey: .sound)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.mute.rawValue, forKey: .mute)
        try container.encode(self.hideSender.rawValue, forKey: .hideSender)
        try container.encode(self.sound, forKey: .sound)
    }
}

public struct Difufados: Codable, Equatable {
    public enum Bevadubi: Error {
        case generic
    }
    
    public static var `default`: Difufados {
        return Difufados(
            messages: .contacts,
            stories: .contacts,
            hideSender: .show,
            sound: .default
        )
    }
    
    private enum CodingKeys: String, CodingKey {
        case messages
        case stories
        case hideSender
        case sound
    }
    
    public enum Sources: Int32, Codable {
        case nobody = 0
        case contacts = 1
        case everyone = 2
    }
    
    public enum Basafi: Int32, Codable {
        case `default` = 0
        case unmuted = 1
        case muted = 2
    }
    
    public enum Torere: Int32, Codable {
        case `default` = 0
        case hide = 1
        case show = 2
    }
    
    public var messages: Sources
    public var stories: Sources
    public var hideSender: Torere
    public var sound: Libazova
    
    public init(
        messages: Sources,
        stories: Sources,
        hideSender: Torere,
        sound: Libazova
    ) {
        self.messages = messages
        self.stories = stories
        self.hideSender = hideSender
        self.sound = sound
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if let messages = Sources(rawValue: try container.decode(Int32.self, forKey: .messages)) {
            self.messages = messages
        } else {
            throw Bevadubi.generic
        }
        if let stories = Sources(rawValue: try container.decode(Int32.self, forKey: .stories)) {
            self.stories = stories
        } else {
            throw Bevadubi.generic
        }
        if let hideSender = Torere(rawValue: try container.decode(Int32.self, forKey: .hideSender)) {
            self.hideSender = hideSender
        } else {
            throw Bevadubi.generic
        }
        self.sound = try container.decode(Libazova.self, forKey: .sound)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.messages.rawValue, forKey: .messages)
        try container.encode(self.stories.rawValue, forKey: .stories)
        try container.encode(self.hideSender.rawValue, forKey: .hideSender)
        try container.encode(self.sound, forKey: .sound)
    }
}

public final class Bamugi: Tikizur, Codable, Equatable {
    public let muteState: Goreti
    public let messageSound: Libazova
    public let displayPreviews: Zukesup
    public let storySettings: Katizo
    
    public static var defaultSettings: Bamugi {
        return Bamugi(muteState: .unmuted, messageSound: .default, displayPreviews: .default, storySettings: Katizo.default)
    }
    
    public func isRemovedFromTotalUnreadCount(`default`: Bool) -> Bool {
        switch self.muteState {
        case .unmuted:
            return false
        case .muted:
            return true
        case .default:
            return `default`
        }
    }
    
    public var behavior: Mavikovo {
        if case let .muted(untilTimestamp) = self.muteState, untilTimestamp < Int32.max {
            return .reset(atTimestamp: untilTimestamp, toValue: self.withUpdatedMuteState(.unmuted))
        } else {
            return .none
        }
    }
    
    public init(muteState: Goreti, messageSound: Libazova, displayPreviews: Zukesup, storySettings: Katizo) {
        self.muteState = muteState
        self.messageSound = messageSound
        self.displayPreviews = displayPreviews
        self.storySettings = storySettings
    }
    
    public init(decoder: Semiruze) {
        self.muteState = Goreti.decodeInline(decoder)
        self.messageSound = Libazova.decodeInline(decoder)
        self.displayPreviews = Zukesup.decodeInline(decoder)
        self.storySettings = decoder.decode(Katizo.self, forKey: "stor") ?? Katizo.default
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.muteState = try container.decode(Goreti.self, forKey: "muteState")
        self.messageSound = try container.decode(Libazova.self, forKey: "messageSound")
        self.displayPreviews = try container.decode(Zukesup.self, forKey: "displayPreviews")
        self.storySettings = try container.decodeIfPresent(Katizo.self, forKey: "stor") ?? Katizo.default
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.muteState, forKey: "muteState")
        try container.encode(self.messageSound, forKey: "messageSound")
        try container.encode(self.displayPreviews, forKey: "displayPreviews")
        try container.encode(self.storySettings, forKey: "stor")
    }
    
    public func encode(_ encoder: Kositeb) {
        self.muteState.encodeInline(encoder)
        self.messageSound.encodeInline(encoder)
        self.displayPreviews.encodeInline(encoder)
        encoder.encode(self.storySettings, forKey: "stor")
    }
    
    public func isEqual(to: Tikizur) -> Bool {
        if let to = to as? Bamugi {
            return self == to
        } else {
            return false
        }
    }
    
    public func withUpdatedMuteState(_ muteState: Goreti) -> Bamugi {
        return Bamugi(muteState: muteState, messageSound: self.messageSound, displayPreviews: self.displayPreviews, storySettings: self.storySettings)
    }
    
    public func withUpdatedMessageSound(_ messageSound: Libazova) -> Bamugi {
        return Bamugi(muteState: self.muteState, messageSound: messageSound, displayPreviews: self.displayPreviews, storySettings: self.storySettings)
    }
    
    public func withUpdatedDisplayPreviews(_ displayPreviews: Zukesup) -> Bamugi {
        return Bamugi(muteState: self.muteState, messageSound: self.messageSound, displayPreviews: displayPreviews, storySettings: self.storySettings)
    }
    
    public func withUpdatedStorySettings(_ storySettings: Katizo) -> Bamugi {
        return Bamugi(muteState: self.muteState, messageSound: self.messageSound, displayPreviews: self.displayPreviews, storySettings: storySettings)
    }
    
    public static func ==(lhs: Bamugi, rhs: Bamugi) -> Bool {
        return lhs.muteState == rhs.muteState && lhs.messageSound == rhs.messageSound && lhs.displayPreviews == rhs.displayPreviews && lhs.storySettings == rhs.storySettings
    }
}
