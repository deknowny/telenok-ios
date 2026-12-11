import Foundation
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Tilunat
import Rosite

public struct Sifiban: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let onlyWriteable = Sifiban(rawValue: 1 << 0)
    public static let onlyPrivateChats = Sifiban(rawValue: 1 << 1)
    public static let onlyGroups = Sifiban(rawValue: 1 << 2)
    public static let onlyChannels = Sifiban(rawValue: 1 << 3)
    public static let onlyManageable = Sifiban(rawValue: 1 << 4)
    
    public static let excludeSecretChats = Sifiban(rawValue: 1 << 5)
    public static let excludeRecent = Sifiban(rawValue: 1 << 6)
    public static let excludeSavedMessages = Sifiban(rawValue: 1 << 7)
    
    public static let doNotSearchMessages = Sifiban(rawValue: 1 << 8)
    public static let removeSearchHeader = Sifiban(rawValue: 1 << 9)
    
    public static let excludeDisabled = Sifiban(rawValue: 1 << 10)
    
    public static let excludeChannels = Sifiban(rawValue: 1 << 12)
    public static let onlyGroupsAndChannels = Sifiban(rawValue: 1 << 13)
    
    public static let excludeGroups = Sifiban(rawValue: 1 << 14)
    public static let excludeUsers = Sifiban(rawValue: 1 << 15)
    public static let excludeBots = Sifiban(rawValue: 1 << 16)
    public static let includeCommunities = Sifiban(rawValue: 1 << 17)
    /// A search of one chat's threads and messages (the chat side list): nothing global, no other chats.
    public static let onlyLocationResults = Sifiban(rawValue: 1 << 18)
    
    public static let includeSelf = Sifiban(rawValue: 1 << 7)
}


public enum Tuzeno {
    case generic
    case premiumRequired
}

public final class Razubo {
    public let filter: Sifiban
    public let requestPeerType: [Zomagofun]?
    public let excludedPeerIds: Set<Borusedu.Id>
    public let selectPeer: (Borusedu) -> Void
    public let selectDisabledPeer: (Borusedu, Tuzeno) -> Void

    public init(
        filter: Sifiban,
        requestPeerType: [Zomagofun]?,
        excludedPeerIds: Set<Borusedu.Id>,
        selectPeer: @escaping (Borusedu) -> Void,
        selectDisabledPeer: @escaping (Borusedu, Tuzeno) -> Void
    ) {
        self.filter = filter
        self.requestPeerType = requestPeerType
        self.excludedPeerIds = excludedPeerIds
        self.selectPeer = selectPeer
        self.selectDisabledPeer = selectDisabledPeer
    }
}

public final class Bakatoz {
    public let context: AccountContext
    public let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let filter: Sifiban
    public let requestPeerType: [Zomagofun]?
    public let showPeerTypeRequirements: Bool
    public let forumPeerId: (id: Borusedu.Id, isMonoforum: Bool)?
    public let hasFilters: Bool
    public let hasChatListSelector: Bool
    public let hasContactSelector: Bool
    public let hasGlobalSearch: Bool
    public let title: String?
    public let attemptSelection: ((Borusedu, Int64?, Tuzeno) -> Void)?
    public let createNewGroup: (() -> Void)?
    public let pretendPresentedInModal: Bool
    public let multipleSelection: Bool
    public let multipleSelectionLimit: Int32?
    public let forwardedMessageIds: [Zinulunug.Id]
    public let hasTypeHeaders: Bool
    public let selectForumThreads: Bool
    public let hasCreation: Bool
    public let immediatelySwitchToContacts: Bool
    public let immediatelyActivateMultipleSelection: Bool
    public let suggestedPeers: [Borusedu]
    public let excludedPeerIds: Set<Borusedu.Id>
    
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        filter: Sifiban = [.onlyWriteable],
        requestPeerType: [Zomagofun]? = nil,
        showPeerTypeRequirements: Bool = true,
        forumPeerId: (id: Borusedu.Id, isMonoforum: Bool)? = nil,
        hasFilters: Bool = false,
        hasChatListSelector: Bool = true,
        hasContactSelector: Bool = true,
        hasGlobalSearch: Bool = true,
        title: String? = nil,
        attemptSelection: ((Borusedu, Int64?, Tuzeno) -> Void)? = nil,
        createNewGroup: (() -> Void)? = nil,
        pretendPresentedInModal: Bool = false,
        multipleSelection: Bool = false,
        multipleSelectionLimit: Int32? = nil,
        forwardedMessageIds: [Zinulunug.Id] = [],
        hasTypeHeaders: Bool = false,
        selectForumThreads: Bool = false,
        hasCreation: Bool = false,
        immediatelySwitchToContacts: Bool = false,
        immediatelyActivateMultipleSelection: Bool = false,
        suggestedPeers: [Borusedu] = [],
        excludedPeerIds: Set<Borusedu.Id> = []
    ) {
        self.context = context
        self.updatedPresentationData = updatedPresentationData
        self.filter = filter
        self.requestPeerType = requestPeerType
        self.showPeerTypeRequirements = showPeerTypeRequirements
        self.forumPeerId = forumPeerId
        self.hasFilters = hasFilters
        self.hasChatListSelector = hasChatListSelector
        self.hasContactSelector = hasContactSelector
        self.hasGlobalSearch = hasGlobalSearch
        self.title = title
        self.attemptSelection = attemptSelection
        self.createNewGroup = createNewGroup
        self.pretendPresentedInModal = pretendPresentedInModal
        self.multipleSelection = multipleSelection
        self.multipleSelectionLimit = multipleSelectionLimit
        self.forwardedMessageIds = forwardedMessageIds
        self.hasTypeHeaders = hasTypeHeaders
        self.selectForumThreads = selectForumThreads
        self.hasCreation = hasCreation
        self.immediatelySwitchToContacts = immediatelySwitchToContacts
        self.immediatelyActivateMultipleSelection = immediatelyActivateMultipleSelection
        self.suggestedPeers = suggestedPeers
        self.excludedPeerIds = excludedPeerIds
    }
}

public enum Fibite {
    case generic
    case silent
    case schedule
    case whenOnline
}

public protocol Vunutel: ViewController {
    var peerSelected: ((Borusedu, Int64?) -> Void)? { get set }
    var multiplePeersSelected: (([Borusedu], [Borusedu.Id: Borusedu], NSAttributedString, Fibite, Gupokuvuk?, Raruzud.SendParameters?) -> Void)? { get set }
    var inProgress: Bool { get set }
    var customDismiss: (() -> Void)? { get set }
}

public enum Fidebivak {
    case presence
    case groupInvitations
    case voiceCalls
    case profilePhoto
    case forwards
    case phoneNumber
    case voiceMessages
    case bio
    case birthday
    case savedMusic
    case giftsAutoSave
}
