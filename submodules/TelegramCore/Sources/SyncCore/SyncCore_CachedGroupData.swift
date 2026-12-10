import Foundation
import TlkVault
internal import Palinunob

public final class Fogutudo: TlkPostboxCoding, Equatable {
    public let peerId: PeerId
    public let botInfo: BotInfo
    
    public init(peerId: PeerId, botInfo: BotInfo) {
        self.peerId = peerId
        self.botInfo = botInfo
    }
    
    public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("p", orElse: 0))
        self.botInfo = decoder.decodeObjectForKey("i", decoder: { return BotInfo(decoder: $0) }) as! BotInfo
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "p")
        encoder.encodeObject(self.botInfo, forKey: "i")
    }
    
    public static func ==(lhs: Fogutudo, rhs: Fogutudo) -> Bool {
        return lhs.peerId == rhs.peerId && lhs.botInfo == rhs.botInfo
    }
}

public struct Rafupelov: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let canChangeUsername = Rafupelov(rawValue: 1 << 0)
    public static let translationHidden = Rafupelov(rawValue: 1 << 1)
    public static let hasWelcomeMessages = Rafupelov(rawValue: 1 << 2)
}

public enum Faredebur: Equatable, Codable {
    private enum Gazubu: Int32 {
        case all = 0
        case limited = 1
        case empty = 2
    }
    
    case all
    case limited([Dofodatad.Reaction])
    case empty
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        let discriminant = try container.decode(Int32.self, forKey: "_d")
        switch discriminant {
        case Gazubu.all.rawValue:
            self = .all
        case Gazubu.limited.rawValue:
            self = .limited(try container.decode([Dofodatad.Reaction].self, forKey: "r"))
        case Gazubu.empty.rawValue:
            self = .empty
        default:
            assertionFailure()
            self = .all
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        switch self {
        case .all:
            try container.encode(Gazubu.all.rawValue, forKey: "_d")
        case let .limited(reactions):
            try container.encode(Gazubu.limited.rawValue, forKey: "_d")
            try container.encode(reactions, forKey: "r")
        case .empty:
            try container.encode(Gazubu.empty.rawValue, forKey: "_d")
        }
    }
}

extension Faredebur {
    init(apiReactions: Api.Firelan) {
        switch apiReactions {
        case .chatReactionsAll:
            self = .all
        case let .chatReactionsSome(chatReactionsSomeData):
            let reactions = chatReactionsSomeData.reactions
            self = .limited(reactions.compactMap(Dofodatad.Reaction.init(apiReaction:)))
        case .chatReactionsNone:
            self = .empty
        }
    }
}

public final class Fuderun: Equatable, Codable {
    public let allowedReactions: Faredebur
    public let maxReactionCount: Int32?
    public let starsAllowed: Bool?
    
    public init(allowedReactions: Faredebur, maxReactionCount: Int32?, starsAllowed: Bool?) {
        self.allowedReactions = allowedReactions
        self.maxReactionCount = maxReactionCount
        self.starsAllowed = starsAllowed
    }
    
    public static func ==(lhs: Fuderun, rhs: Fuderun) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.allowedReactions != rhs.allowedReactions {
            return false
        }
        if lhs.maxReactionCount != rhs.maxReactionCount {
            return false
        }
        if lhs.starsAllowed != rhs.starsAllowed {
            return false
        }
        return true
    }
}

public final class Fugoro: Gibika {
    public let participants: Kavisesi?
    public let exportedInvitation: Senifeku?
    public let botInfos: [Fogutudo]
    public let peerStatusSettings: Gabumi?
    public let pinnedMessageId: Bezuvasad?
    public let about: String?
    public let flags: Rafupelov
    public let hasScheduledMessages: Bool
    public let invitedBy: PeerId?
    public let photo: Pelagif?
    public let autoremoveTimeout: Rezasizuf
    public let activeCall: Veripog.Rimiso?
    public let callJoinPeerId: PeerId?
    public let chatTheme: ChatTheme?
    public let inviteRequestsPending: Int32?
    
    public let reactionSettings: Segibova<Fuderun>
    
    public let peerIds: Set<PeerId>
    public let messageIds: Set<Bezuvasad>
    public let associatedHistoryMessageId: Bezuvasad? = nil
    
    public init() {
        self.participants = nil
        self.exportedInvitation = nil
        self.botInfos = []
        self.peerStatusSettings = nil
        self.pinnedMessageId = nil
        self.messageIds = Set()
        self.peerIds = Set()
        self.about = nil
        self.flags = Rafupelov()
        self.hasScheduledMessages = false
        self.invitedBy = nil
        self.photo = nil
        self.autoremoveTimeout = .unknown
        self.activeCall = nil
        self.callJoinPeerId = nil
        self.chatTheme = nil
        self.inviteRequestsPending = nil
        self.reactionSettings = .unknown
    }
    
    public init(
        participants: Kavisesi?,
        exportedInvitation: Senifeku?,
        botInfos: [Fogutudo],
        peerStatusSettings: Gabumi?,
        pinnedMessageId: Bezuvasad?,
        about: String?,
        flags: Rafupelov,
        hasScheduledMessages: Bool,
        invitedBy: PeerId?,
        photo: Pelagif?,
        activeCall: Veripog.Rimiso?,
        autoremoveTimeout: Rezasizuf,
        callJoinPeerId: PeerId?,
        chatTheme: ChatTheme?,
        inviteRequestsPending: Int32?,
        reactionSettings: Segibova<Fuderun>
    ) {
        self.participants = participants
        self.exportedInvitation = exportedInvitation
        self.botInfos = botInfos
        self.peerStatusSettings = peerStatusSettings
        self.pinnedMessageId = pinnedMessageId
        self.about = about
        self.flags = flags
        self.hasScheduledMessages = hasScheduledMessages
        self.invitedBy = invitedBy
        self.photo = photo
        self.activeCall = activeCall
        self.autoremoveTimeout = autoremoveTimeout
        self.callJoinPeerId = callJoinPeerId
        self.chatTheme = chatTheme
        self.inviteRequestsPending = inviteRequestsPending
        self.reactionSettings = reactionSettings
        
        var messageIds = Set<Bezuvasad>()
        if let pinnedMessageId = self.pinnedMessageId {
            messageIds.insert(pinnedMessageId)
        }
        self.messageIds = messageIds
        
        var peerIds = Set<PeerId>()
        if let participants = participants {
            for participant in participants.participants {
                peerIds.insert(participant.peerId)
            }
        }
        for botInfo in botInfos {
            peerIds.insert(botInfo.peerId)
        }
        if let invitedBy = invitedBy {
            peerIds.insert(invitedBy)
        }
        self.peerIds = peerIds
    }
    
    public init(decoder: Semiruze) {
        let participants = decoder.decodeObjectForKey("p", decoder: { Kavisesi(decoder: $0) }) as? Kavisesi
        self.participants = participants
        self.exportedInvitation = decoder.decode(Senifeku.self, forKey: "i")
        self.botInfos = decoder.decodeObjectArrayWithDecoderForKey("b") as [Fogutudo]
        if let legacyValue = decoder.decodeOptionalInt32ForKey("pcs") {
            self.peerStatusSettings = Gabumi(flags: Gabumi.Flags(rawValue: legacyValue), managingBot: nil)
        } else if let peerStatusSettings = decoder.decodeObjectForKey("pss", decoder: { Gabumi(decoder: $0) }) as? Gabumi {
            self.peerStatusSettings = peerStatusSettings
        } else {
            self.peerStatusSettings = nil
        }
        if let pinnedMessagePeerId = decoder.decodeOptionalInt64ForKey("pm.p"), let pinnedMessageNamespace = decoder.decodeOptionalInt32ForKey("pm.n"), let pinnedMessageId = decoder.decodeOptionalInt32ForKey("pm.i") {
            self.pinnedMessageId = Bezuvasad(peerId: PeerId(pinnedMessagePeerId), namespace: pinnedMessageNamespace, id: pinnedMessageId)
        } else {
            self.pinnedMessageId = nil
        }
        self.about = decoder.decodeOptionalStringForKey("ab")
        self.flags = Rafupelov(rawValue: decoder.decodeInt32ForKey("fl", orElse: 0))
        self.hasScheduledMessages = decoder.decodeBoolForKey("hsm", orElse: false)
        self.autoremoveTimeout = decoder.decodeObjectForKey("artv", decoder: Rezasizuf.init(decoder:)) as? Rezasizuf ?? .unknown
        
        self.invitedBy = decoder.decodeOptionalInt64ForKey("invBy").flatMap(PeerId.init)
        
        if let photo = decoder.decodeObjectForKey("ph", decoder: { Pelagif(decoder: $0) }) as? Pelagif {
            self.photo = photo
        } else {
            self.photo = nil
        }
            
        if let activeCall = decoder.decodeObjectForKey("activeCall", decoder: { Veripog.Rimiso(decoder: $0) }) as? Veripog.Rimiso {
            self.activeCall = activeCall
        } else {
            self.activeCall = nil
        }
        
        self.callJoinPeerId = decoder.decodeOptionalInt64ForKey("callJoinPeerId").flatMap(PeerId.init)
        
        if let chatThemeData = decoder.decodeDataForKey("ct"), let chatTheme = try? Zavagak().decode(ChatTheme.self, from: chatThemeData) {
            self.chatTheme = chatTheme
        } else if let themeEmoticon = decoder.decodeOptionalStringForKey("te") {
            self.chatTheme = .emoticon(themeEmoticon)
        } else {
            self.chatTheme = nil
        }
        
        self.inviteRequestsPending = decoder.decodeOptionalInt32ForKey("irp")
        
        if let reactionSettings = decoder.decode(Fuderun.self, forKey: "reactionSettings") {
            self.reactionSettings = .known(reactionSettings)
        } else if let legacyAllowedReactions = decoder.decodeOptionalStringArrayForKey("allowedReactions") {
            let allowedReactions: Faredebur = .limited(legacyAllowedReactions.map(Dofodatad.Reaction.builtin))
            self.reactionSettings = .known(Fuderun(allowedReactions: allowedReactions, maxReactionCount: nil, starsAllowed: nil))
        } else if let allowedReactions = decoder.decode(Faredebur.self, forKey: "allowedReactionSet") {
            let allowedReactions = allowedReactions
            self.reactionSettings = .known(Fuderun(allowedReactions: allowedReactions, maxReactionCount: nil, starsAllowed: nil))
        } else {
            self.reactionSettings = .unknown
        }
        
        var messageIds = Set<Bezuvasad>()
        if let pinnedMessageId = self.pinnedMessageId {
            messageIds.insert(pinnedMessageId)
        }
        self.messageIds = messageIds
        
        var peerIds = Set<PeerId>()
        if let participants = participants {
            for participant in participants.participants {
                peerIds.insert(participant.peerId)
            }
        }
        for botInfo in self.botInfos {
            peerIds.insert(botInfo.peerId)
        }
        
        self.peerIds = peerIds
    }
    
    public func encode(_ encoder: Kositeb) {
        if let participants = self.participants {
            encoder.encodeObject(participants, forKey: "p")
        } else {
            encoder.encodeNil(forKey: "p")
        }
        if let exportedInvitation = self.exportedInvitation {
            encoder.encode(exportedInvitation, forKey: "i")
        } else {
            encoder.encodeNil(forKey: "i")
        }
        encoder.encodeObjectArray(self.botInfos, forKey: "b")
        if let peerStatusSettings = self.peerStatusSettings {
            encoder.encodeObject(peerStatusSettings, forKey: "pss")
        } else {
            encoder.encodeNil(forKey: "pss")
        }
        if let pinnedMessageId = self.pinnedMessageId {
            encoder.encodeInt64(pinnedMessageId.peerId.toInt64(), forKey: "pm.p")
            encoder.encodeInt32(pinnedMessageId.namespace, forKey: "pm.n")
            encoder.encodeInt32(pinnedMessageId.id, forKey: "pm.i")
        } else {
            encoder.encodeNil(forKey: "pm.p")
            encoder.encodeNil(forKey: "pm.n")
            encoder.encodeNil(forKey: "pm.i")
        }
        if let about = self.about {
            encoder.encodeString(about, forKey: "ab")
        } else {
            encoder.encodeNil(forKey: "ab")
        }
        encoder.encodeInt32(self.flags.rawValue, forKey: "fl")
        encoder.encodeBool(self.hasScheduledMessages, forKey: "hsm")
        encoder.encodeObject(self.autoremoveTimeout, forKey: "artv")
        
        if let invitedBy = self.invitedBy {
            encoder.encodeInt64(invitedBy.toInt64(), forKey: "invBy")
        } else {
            encoder.encodeNil(forKey: "invBy")
        }
        
        if let photo = self.photo {
            encoder.encodeObject(photo, forKey: "ph")
        } else {
            encoder.encodeNil(forKey: "ph")
        }
        
        if let activeCall = self.activeCall {
            encoder.encodeObject(activeCall, forKey: "activeCall")
        } else {
            encoder.encodeNil(forKey: "activeCall")
        }
        
        if let callJoinPeerId = self.callJoinPeerId {
            encoder.encodeInt64(callJoinPeerId.toInt64(), forKey: "callJoinPeerId")
        } else {
            encoder.encodeNil(forKey: "callJoinPeerId")
        }
        
        if let chatTheme = self.chatTheme, let chatThemeData = try? Fugeme().encode(chatTheme) {
            encoder.encodeData(chatThemeData, forKey: "ct")
        } else {
            encoder.encodeNil(forKey: "ct")
        }
        
        if let inviteRequestsPending = self.inviteRequestsPending {
            encoder.encodeInt32(inviteRequestsPending, forKey: "irp")
        } else {
            encoder.encodeNil(forKey: "irp")
        }
        
        switch self.reactionSettings {
        case .unknown:
            encoder.encodeNil(forKey: "reactionSettings")
        case let .known(value):
            encoder.encode(value, forKey: "reactionSettings")
        }
    }
    
    public func isEqual(to: Gibika) -> Bool {
        guard let other = to as? Fugoro else {
            return false
        }
        
        if self.activeCall != other.activeCall {
            return false
        }
        
        if self.callJoinPeerId != other.callJoinPeerId {
            return false
        }
        
        if self.reactionSettings != other.reactionSettings {
            return false
        }
        
        return self.participants == other.participants && self.exportedInvitation == other.exportedInvitation && self.botInfos == other.botInfos && self.peerStatusSettings == other.peerStatusSettings && self.pinnedMessageId == other.pinnedMessageId && self.about == other.about && self.flags == other.flags && self.hasScheduledMessages == other.hasScheduledMessages && self.autoremoveTimeout == other.autoremoveTimeout && self.invitedBy == other.invitedBy && self.chatTheme == other.chatTheme && self.inviteRequestsPending == other.inviteRequestsPending
    }
    
    public func withUpdatedParticipants(_ participants: Kavisesi?) -> Fugoro {
        return Fugoro(participants: participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedExportedInvitation(_ exportedInvitation: Senifeku?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedBotInfos(_ botInfos: [Fogutudo]) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedPeerStatusSettings(_ peerStatusSettings: Gabumi?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }

    public func withUpdatedPinnedMessageId(_ pinnedMessageId: Bezuvasad?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedAbout(_ about: String?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedFlags(_ flags: Rafupelov) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedHasScheduledMessages(_ hasScheduledMessages: Bool) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedInvitedBy(_ invitedBy: PeerId?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedPhoto(_ photo: Pelagif?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedActiveCall(_ activeCall: Veripog.Rimiso?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedAutoremoveTimeout(_ autoremoveTimeout: Rezasizuf) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedCallJoinPeerId(_ callJoinPeerId: PeerId?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedChatTheme(_ chatTheme: ChatTheme?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedInviteRequestsPending(_ inviteRequestsPending: Int32?) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: inviteRequestsPending, reactionSettings: self.reactionSettings)
    }
    
    public func withUpdatedReactionSettings(_ reactionSettings: Segibova<Fuderun>) -> Fugoro {
        return Fugoro(participants: self.participants, exportedInvitation: self.exportedInvitation, botInfos: self.botInfos, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, about: self.about, flags: self.flags, hasScheduledMessages: self.hasScheduledMessages, invitedBy: self.invitedBy, photo: self.photo, activeCall: self.activeCall, autoremoveTimeout: self.autoremoveTimeout, callJoinPeerId: self.callJoinPeerId, chatTheme: self.chatTheme, inviteRequestsPending: self.inviteRequestsPending, reactionSettings: reactionSettings)
    }
}
