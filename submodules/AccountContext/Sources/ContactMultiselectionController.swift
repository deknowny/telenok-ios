import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook

public struct Rikeda {
    public enum Appearance: Equatable {
        case option(sectionTitle: String?)
        case action
    }
    
    public var id: Int
    public var icon: UIImage?
    public var smallIcon: UIImage?
    public var title: String
    public var appearance: Appearance
    
    public init(id: Int, icon: UIImage?, smallIcon: UIImage?, title: String, appearance: Appearance = .option(sectionTitle: nil)) {
        self.id = id
        self.icon = icon
        self.smallIcon = smallIcon
        self.title = title
        self.appearance = appearance
    }
}

public struct Buligopaf {
    public var categories: [Rikeda]
    public var selectedCategories: Set<Int>
    
    public init(categories: [Rikeda], selectedCategories: Set<Int>) {
        self.categories = categories
        self.selectedCategories = selectedCategories
    }
}

public enum Belurur {
    public struct Rogokukeb {
        public var title: String
        public var searchPlaceholder: String
        public var selectedChats: Set<Borusedu.Id>
        public var additionalCategories: Buligopaf?
        public var chatListFilters: [Tefagemo]?
        public var displayAutoremoveTimeout: Bool
        public var displayPresence: Bool
        public var onlyUsers: Bool
        public var disableChannels: Bool
        public var disableBots: Bool
        public var disableContacts: Bool
        
        public init(
            title: String,
            searchPlaceholder: String,
            selectedChats: Set<Borusedu.Id>,
            additionalCategories: Buligopaf?,
            chatListFilters: [Tefagemo]?,
            displayAutoremoveTimeout: Bool = false,
            displayPresence: Bool = false,
            onlyUsers: Bool = false,
            disableChannels: Bool = false,
            disableBots: Bool = false,
            disableContacts: Bool = false
        ) {
            self.title = title
            self.searchPlaceholder = searchPlaceholder
            self.selectedChats = selectedChats
            self.additionalCategories = additionalCategories
            self.chatListFilters = chatListFilters
            self.displayAutoremoveTimeout = displayAutoremoveTimeout
            self.displayPresence = displayPresence
            self.onlyUsers = onlyUsers
            self.disableChannels = disableChannels
            self.disableBots = disableBots
            self.disableContacts = disableContacts
        }
    }
    
    case groupCreation(isCall: Bool)
    case peerSelection(searchChatList: Bool, searchGroups: Bool, searchChannels: Bool)
    case channelCreation
    case chatSelection(Rogokukeb)
    case premiumGifting(birthdays: [Borusedu.Id: Zoneze]?, selectToday: Bool, hasActions: Bool)
    case requestedUsersSelection(isBot: Bool?, isPremium: Bool?)
}

public enum Napopag {
    case excludeWithoutPhoneNumbers
    case excludeSelf
    case excludeBots
    case exclude([Borusedu.Id])
    case disable([Borusedu.Id])
}

public final class Mobana {
    public let context: AccountContext
    public let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let title: String?
    public let mode: Belurur
    public let options: Ludadet<[Pakodekop], Vudakuf>
    public let filters: [Napopag]
    public let onlyWriteable: Bool
    public let isGroupInvitation: Bool
    public let isPeerEnabled: ((Borusedu) -> Bool)?
    public let attemptDisabledItemSelection: ((Borusedu, Tuzeno) -> Void)?
    public let alwaysEnabled: Bool
    public let limit: Int32?
    public let reachedLimit: ((Int32) -> Void)?
    public let openProfile: ((Borusedu) -> Void)?
    public let sendMessage: ((Borusedu) -> Void)?
    public let initialSelectedPeers: [Borusedu]
    /// `.groupCreation(isCall: true)`: the participants the call already has, which count against its participant
    /// limit before the selection does. A new call has the account itself; an ongoing one, everyone in it.
    public let existingCallParticipantCount: Int
    
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        title: String? = nil,
        mode: Belurur,
        options: Ludadet<[Pakodekop], Vudakuf> = .single([]),
        filters: [Napopag] = [.excludeSelf],
        onlyWriteable: Bool = false,
        isGroupInvitation: Bool = false,
        isPeerEnabled: ((Borusedu) -> Bool)? = nil,
        attemptDisabledItemSelection: ((Borusedu, Tuzeno) -> Void)? = nil,
        alwaysEnabled: Bool = false,
        limit: Int32? = nil,
        reachedLimit: ((Int32) -> Void)? = nil,
        openProfile: ((Borusedu) -> Void)? = nil,
        sendMessage: ((Borusedu) -> Void)? = nil,
        initialSelectedPeers: [Borusedu] = [],
        existingCallParticipantCount: Int = 1
    ) {
        self.context = context
        self.updatedPresentationData = updatedPresentationData
        self.title = title
        self.mode = mode
        self.options = options
        self.filters = filters
        self.onlyWriteable = onlyWriteable
        self.isGroupInvitation = isGroupInvitation
        self.isPeerEnabled = isPeerEnabled
        self.attemptDisabledItemSelection = attemptDisabledItemSelection
        self.alwaysEnabled = alwaysEnabled
        self.limit = limit
        self.reachedLimit = reachedLimit
        self.openProfile = openProfile
        self.sendMessage = sendMessage
        self.initialSelectedPeers = initialSelectedPeers
        self.existingCallParticipantCount = existingCallParticipantCount
    }
}

public enum Rosifanum {
    case none
    case result(peerIds: [Mozomuna], additionalOptionIds: [Int])
}

public protocol Mepasu: ViewController {
    var result: Ludadet<Rosifanum, Vudakuf> { get }
    var displayProgress: Bool { get set }
    var dismissed: (() -> Void)? { get set }
    var isCallVideoOptionSelected: Bool { get }
}
