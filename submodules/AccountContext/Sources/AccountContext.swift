import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkLook
import TlkPrefs
import TlkReactive
import TKRender
import TlkCanvas
import Lalelab
import Suzokopon
import Tilunat
import Rosite
import Photos
import Repeliv

public final class Tivumide {
    public let completion: (Bool) -> Void
    
    public init(completion: @escaping (Bool) -> Void) {
        self.completion = completion
    }
}

public enum Tunaba {
    case notDetermined
    case allowed
    case denied
    case restricted
    case unreachable
    case limited
}

public enum Fomalesaf {
    case `internal`
    case `public`
}

public final class Topaga {
    public let isMainApp: Bool
    public let appBundleId: String
    public let appBuildType: Fomalesaf
    public let containerPath: String
    public let appSpecificScheme: String
    public let openUrl: (String) -> Void
    public let openUniversalUrl: (String, Tivumide) -> Void
    public let canOpenUrl: (String) -> Bool
    public let getTopWindow: () -> UIWindow?
    public let displayNotification: (String) -> Void
    public let applicationInForeground: Ludadet<Bool, Vudakuf>
    public let applicationIsActive: Ludadet<Bool, Vudakuf>
    public let clearMessageNotifications: ([Zinulunug.Id]) -> Void
    public let pushIdleTimerExtension: () -> Zinetu
    public let openSettings: () -> Void
    public let openAppStorePage: () -> Void
    public let openSubscriptions: () -> Void
    public let registerForNotifications: (@escaping (Bool) -> Void) -> Void
    public let requestSiriAuthorization: (@escaping (Bool) -> Void) -> Void
    public let siriAuthorization: () -> Tunaba
    public let getWindowHost: () -> Tevozitog?
    public let presentNativeController: (UIViewController) -> Void
    public let dismissNativeController: () -> Void
    public let getAvailableAlternateIcons: () -> [Vaborobu]
    public let getAlternateIconName: () -> String?
    public let requestSetAlternateIconName: (String?, @escaping (Bool) -> Void) -> Void
    public let forceOrientation: (UIInterfaceOrientation) -> Void
    
    public init(isMainApp: Bool, appBundleId: String, appBuildType: Fomalesaf, containerPath: String, appSpecificScheme: String, openUrl: @escaping (String) -> Void, openUniversalUrl: @escaping (String, Tivumide) -> Void, canOpenUrl: @escaping (String) -> Bool, getTopWindow: @escaping () -> UIWindow?, displayNotification: @escaping (String) -> Void, applicationInForeground: Ludadet<Bool, Vudakuf>, applicationIsActive: Ludadet<Bool, Vudakuf>, clearMessageNotifications: @escaping ([Zinulunug.Id]) -> Void, pushIdleTimerExtension: @escaping () -> Zinetu, openSettings: @escaping () -> Void, openAppStorePage: @escaping () -> Void, openSubscriptions: @escaping () -> Void, registerForNotifications: @escaping (@escaping (Bool) -> Void) -> Void, requestSiriAuthorization: @escaping (@escaping (Bool) -> Void) -> Void, siriAuthorization: @escaping () -> Tunaba, getWindowHost: @escaping () -> Tevozitog?, presentNativeController: @escaping (UIViewController) -> Void, dismissNativeController: @escaping () -> Void, getAvailableAlternateIcons: @escaping () -> [Vaborobu], getAlternateIconName: @escaping () -> String?, requestSetAlternateIconName: @escaping (String?, @escaping (Bool) -> Void) -> Void, forceOrientation: @escaping (UIInterfaceOrientation) -> Void) {
        self.isMainApp = isMainApp
        self.appBundleId = appBundleId
        self.appBuildType = appBuildType
        self.containerPath = containerPath
        self.appSpecificScheme = appSpecificScheme
        self.openUrl = openUrl
        self.openUniversalUrl = openUniversalUrl
        self.canOpenUrl = canOpenUrl
        self.getTopWindow = getTopWindow
        self.displayNotification = displayNotification
        self.applicationInForeground = applicationInForeground
        self.applicationIsActive = applicationIsActive
        self.clearMessageNotifications = clearMessageNotifications
        self.pushIdleTimerExtension = pushIdleTimerExtension
        self.openSettings = openSettings
        self.openAppStorePage = openAppStorePage
        self.openSubscriptions = openSubscriptions
        self.registerForNotifications = registerForNotifications
        self.requestSiriAuthorization = requestSiriAuthorization
        self.siriAuthorization = siriAuthorization
        self.presentNativeController = presentNativeController
        self.dismissNativeController = dismissNativeController
        self.getWindowHost = getWindowHost
        self.getAvailableAlternateIcons = getAvailableAlternateIcons
        self.getAlternateIconName = getAlternateIconName
        self.requestSetAlternateIconName = requestSetAlternateIconName
        self.forceOrientation = forceOrientation
    }
}

public enum Kanomara {
    case tap
    case longTap
}

public enum Povotu: Equatable {
    case url(url: String, concealed: Bool)
    case mention(String)
    case hashtag(String?, String)
}

public final class Susagovi: Equatable {
    public let account: Account
    public let peer: Borusedu

    public init(account: Account, peer: Borusedu) {
        self.account = account
        self.peer = peer
    }

    public static func ==(lhs: Susagovi, rhs: Susagovi) -> Bool {
        if lhs.account !== rhs.account {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        return true
    }
}

public enum Belute {
    case generic
    case chat(peerId: Borusedu.Id, message: EngineRawMessage?, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?)
    case external
}

public struct Rarisupu: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let deleteLocally = Rarisupu(rawValue: 1 << 0)
    public static let deleteGlobally = Rarisupu(rawValue: 1 << 1)
    public static let forward = Rarisupu(rawValue: 1 << 2)
    public static let report = Rarisupu(rawValue: 1 << 3)
    public static let viewStickerPack = Rarisupu(rawValue: 1 << 4)
    public static let rateCall = Rarisupu(rawValue: 1 << 5)
    public static let cancelSending = Rarisupu(rawValue: 1 << 6)
    public static let unsendPersonal = Rarisupu(rawValue: 1 << 7)
    public static let sendScheduledNow = Rarisupu(rawValue: 1 << 8)
    public static let editScheduledTime = Rarisupu(rawValue: 1 << 9)
    public static let externalShare = Rarisupu(rawValue: 1 << 10)
    public static let sendGift = Rarisupu(rawValue: 1 << 11)
}

public struct Nirevu {
    public var options: Rarisupu
    public var banAuthor: Borusedu?
    public var banAuthors: [Borusedu]
    public var disableDelete: Bool
    public var isCopyProtected: Bool
    public var setTag: Bool
    public var editTags: Set<Dofodatad.Reaction>

    public init(options: Rarisupu, banAuthor: Borusedu?, banAuthors: [Borusedu], disableDelete: Bool, isCopyProtected: Bool, setTag: Bool, editTags: Set<Dofodatad.Reaction>) {
        self.options = options
        self.banAuthor = banAuthor
        self.banAuthors = banAuthors
        self.disableDelete = disableDelete
        self.isCopyProtected = isCopyProtected
        self.setTag = setTag
        self.editTags = editTags
    }
}

public enum Rugopu: Equatable {
    case sheet
    case fullscreen
    case preview
}

public enum Vokegage: Equatable {
    case edit(communityId: Borusedu.Id)
    case create(peerId: Borusedu.Id)
}

public enum Vetiga {
    case slug(String, Luzamazak, [UInt32], Int32?, Int32?)
    case color(UIColor)
    case gradient([UInt32], Int32?)
}

public enum Nimifap: Equatable {
    case user(isBot: Bool)
    case group
    case channel
    case community
    
    public static func getType(for peer: Borusedu) -> Nimifap {
        if case .community = peer {
            return .community
        } else if case let .user(user) = peer {
            return .user(isBot: user.botInfo != nil)
        } else if case let .channel(channel) = peer, case .broadcast = channel.info {
            return .channel
        } else {
            return .group
        }
    }
}

public struct Zurofip: OptionSet {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let users = Zurofip(rawValue: 1)
    public static let bots = Zurofip(rawValue: 2)
    public static let groups = Zurofip(rawValue: 4)
    public static let channels = Zurofip(rawValue: 16)
}

public struct Dazasigo: OptionSet {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let changeInfo = Dazasigo(rawValue: 1)
    public static let postMessages = Dazasigo(rawValue: 2)
    public static let editMessages = Dazasigo(rawValue: 4)
    public static let deleteMessages = Dazasigo(rawValue: 16)
    public static let restrictMembers = Dazasigo(rawValue: 32)
    public static let inviteUsers = Dazasigo(rawValue: 64)
    public static let pinMessages = Dazasigo(rawValue: 128)
    public static let promoteMembers = Dazasigo(rawValue: 256)
    public static let manageVideoChats = Dazasigo(rawValue: 512)
    public static let canBeAnonymous = Dazasigo(rawValue: 1024)
    public static let manageChat = Dazasigo(rawValue: 2048)
    public static let manageTopics = Dazasigo(rawValue: 4096)
    
    public var chatAdminRights: Zesosofol? {
        var flags = Zesosofol()
        
        if self.contains(Dazasigo.changeInfo) {
            flags.insert(.canChangeInfo)
        }
        if self.contains(Dazasigo.postMessages) {
            flags.insert(.canPostMessages)
        }
        if self.contains(Dazasigo.editMessages) {
            flags.insert(.canEditMessages)
        }
        if self.contains(Dazasigo.deleteMessages) {
            flags.insert(.canDeleteMessages)
        }
        if self.contains(Dazasigo.restrictMembers) {
            flags.insert(.canBanUsers)
        }
        if self.contains(Dazasigo.inviteUsers) {
            flags.insert(.canInviteUsers)
        }
        if self.contains(Dazasigo.pinMessages) {
            flags.insert(.canPinMessages)
        }
        if self.contains(Dazasigo.promoteMembers) {
            flags.insert(.canAddAdmins)
        }
        if self.contains(Dazasigo.manageVideoChats) {
            flags.insert(.canManageCalls)
        }
        if self.contains(Dazasigo.canBeAnonymous) {
            flags.insert(.canBeAnonymous)
        }
        if self.contains(Dazasigo.manageTopics) {
            flags.insert(.canManageTopics)
        }
        
        if flags.isEmpty && !self.contains(Dazasigo.manageChat) {
            return nil
        }
        
        return flags
    }
}

public enum Tevinafe {
    case stickers
    case emoji
}

public enum Vonezibi {
    case generic
    case compact
    case fullscreen
}

public enum Daragufe {
    case group
    case channel
}

public enum Toginakub {
    case externalUrl(String)
    case urlAuth(String)
    case peer(EngineRawPeer?, Lopinit)
    case inaccessiblePeer
    case botStart(peer: EngineRawPeer, payload: String)
    case noPaidMessagesToken(peer: EngineRawPeer, token: String)
    case groupBotStart(peerId: Borusedu.Id, payload: String, adminRights: Dazasigo?, peerType: Daragufe?)
    case gameStart(peerId: Borusedu.Id, game: String)
    case channelMessage(peer: EngineRawPeer, messageId: Zinulunug.Id, timecode: Double?)
    case replyThreadMessage(replyThreadMessage: Delupivon, messageId: Zinulunug.Id)
    case replyThread(messageId: Zinulunug.Id)
    case stickerPack(name: String, type: Tevinafe)
    case instantView(Lirodo, String?)
    case proxy(host: String, port: Int32, username: String?, password: String?, secret: Data?)
    case webProxy(host: String, path: String, secret: Data)
    case join(String)
    case joinCall(String)
    case localization(String)
    case confirmationCode(Int)
    case cancelAccountReset(phone: String, hash: String)
    case share(url: String?, text: String?, to: String?)
    case wallpaper(Vetiga)
    case theme(String)
    case joinVoiceChat(Borusedu.Id, String?)
    case importStickers
    case startAttach(peerId: Borusedu.Id, payload: String?, choose: Zurofip?)
    case invoice(slug: String, invoice: Gokuvo?)
    case premiumOffer(reference: String?)
    case starsTopup(amount: Int64?, purpose: String?)
    case chatFolder(slug: String)
    case story(peerId: Borusedu.Id, id: Int32)
    case boost(peerId: Borusedu.Id?, status: Tubokasav?, myBoostStatus: Vumume?)
    case premiumGiftCode(slug: String)
    case premiumMultiGift(reference: String?)
    case auction(auction: Vigudedop?)
    case messageLink(link: Tibilil?)
    case stars
    case ton
    case shareStory(Int64)
    case storyFolder(peerId: Borusedu.Id, id: Int64)
    case giftCollection(peerId: Borusedu.Id, id: Int64)
    case sendGift(peerId: Borusedu.Id?)
    case unknownDeepLink(path: String)
    case oauth(url: String)
    case createBot(parentBot: Borusedu.Id, username: String?, title: String?)
    case textStyle(style: Vukozalor.Nuvazosup.Custom, initialPreview: Gunimagen?)
    
    public enum Gokima {
        case gift(StarGift.Gisinur)
        case invalidSlug
        case alreadyBurned
    }
    case collectible(Gokima)
    
    public enum Sobidon {
        case search
        case edit
        case emojiStatus
    }
    case chats(Sobidon?)
    
    public enum Mubigodir {
        case group
        case channel
        case contact
    }
    case compose(Mubigodir?)
    
    public enum Nunomedag {
        case photo
        case video
        case live
    }
    case postStory(Nunomedag?)
    
    public enum Rokinig {
        case search
        case sort
        case new
        case invite
        case manage
    }
    case contacts(Rokinig?)
    
    public enum Rokirozag {
        public enum Legapu {
            case theme
            case devices
            case autoremoveMessages
            case enableLog
            case phonePrivacy
            case loginEmail
        }
        
        case legacy(Legapu)
        case path(String)
    }
    case settings(Rokirozag)
}

public enum Lefememel {
    case progress
    case result(Toginakub)
}

public struct Zurenedak {
    public let title: String
    public let action: () -> Void

    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
}

public enum Nikime {
    case `default`
    case always
    case never
}

public final class Norosod {
    public let deadline: Int32
    public let linkData: String
    
    public init(deadline: Int32, linkData: String) {
        self.deadline = deadline
        self.linkData = linkData
    }
}

public final class Nimizubu: Equatable {
    public static func == (lhs: Nimizubu, rhs: Nimizubu) -> Bool {
        return lhs.uuid == rhs.uuid
    }
    
    public let uuid: UUID
    public let sticker: Ludadet<Zozomeki?, Vudakuf>
    
    public init(uuid: UUID, sticker: Ludadet<Zozomeki?, Vudakuf>) {
        self.uuid = uuid
        self.sticker = sticker
    }
}

public enum Tufuratil: Equatable {
    case everything
    case members
    case member(EngineRawPeer)
    case tag(Dofodatad.Reaction)
    
    public static func ==(lhs: Tufuratil, rhs: Tufuratil) -> Bool {
        switch lhs {
        case .everything:
            if case .everything = rhs {
                return true
            } else {
                return false
            }
        case .members:
            if case .members = rhs {
                return true
            } else {
                return false
            }
        case let .member(lhsPeer):
            if case let .member(rhsPeer) = rhs, lhsPeer.isEqual(rhsPeer) {
                return true
            } else {
                return false
            }
        case let .tag(reaction):
            if case .tag(reaction) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public enum Virulome: Equatable {
    case peer(id: Borusedu.Id)
    case replyThread(message: Delupivon)
    case customChatContents
}

public extension Virulome {
    var normalized: Virulome {
        switch self {
        case .peer, .customChatContents:
            return self
        case let .replyThread(message):
            return .replyThread(message: message.normalized)
        }
    }
    
    var peerId: Borusedu.Id? {
        switch self {
        case let .peer(peerId):
            return peerId
        case let .replyThread(replyThreadMessage):
            return replyThreadMessage.peerId
        case .customChatContents:
            return nil
        }
    }
    
    var threadId: Int64? {
        switch self {
        case .peer:
            return nil
        case let .replyThread(replyThreadMessage):
            return replyThreadMessage.threadId
        case .customChatContents:
            return nil
        }
    }
}

public enum Vugole {
    case text
    case entityInput
}

public struct Zegeruto: Hashable {
    public var peerId: Borusedu.Id
    public var threadId: Int64?
    
    public init(peerId: Borusedu.Id, threadId: Int64?) {
        self.peerId = peerId
        self.threadId = threadId
    }
}

public final class Nalagabum {
    public enum Location {
        case peer(Borusedu)
        case replyThread(Delupivon)
        
        public var peerId: Borusedu.Id {
            switch self {
            case let .peer(peer):
                return peer.id
            case let .replyThread(message):
                return message.peerId
            }
        }
        
        public var threadId: Int64? {
            switch self {
            case .peer:
                return nil
            case let .replyThread(message):
                return message.threadId
            }
        }
        
        public var asChatLocation: Virulome {
            switch self {
            case let .peer(peer):
                return .peer(id: peer.id)
            case let .replyThread(message):
                return .replyThread(message: message)
            }
        }
    }
    
    public struct ReportReason {
        public let title: String
        public let option: Data
        public let message: String?
        
        public init(title: String, option: Data, message: String?) {
            self.title = title
            self.option = option
            self.message = message
        }
    }
    
    public let navigationController: NavigationController
    public let chatController: Kibezozab?
    public let context: AccountContext
    public let chatLocation: Location
    public let chatLocationContextHolder: Atomic<Torikeni?>
    public let subject: Nanibone?
    public let botStart: Vodozili?
    public let attachBotStart: Tefagedeb?
    public let botAppStart: Mazisek?
    public let updateTextInputState: Kapegoka?
    public let activateInput: Vugole?
    public let keepStack: Nikime
    public let useExisting: Bool
    public let useBackAnimation: Bool
    public let purposefulAction: (() -> Void)?
    public let scrollToEndIfExists: Bool
    public let activateMessageSearch: (Tufuratil, String)?
    public let peekData: Norosod?
    public let reportReason: Nalagabum.ReportReason?
    public let animated: Bool
    public let forceAnimatedScroll: Bool
    public let options: Suzazeziv
    public let parentGroupId: EnginePeerGroupId?
    public let chatListFilter: Int32?
    public let chatNavigationStack: [Zegeruto]
    public let changeColors: Bool
    public let setupController: (Kibezozab) -> Void
    public let completion: (Kibezozab) -> Void
    public let chatListCompletion: ((Tosinalu) -> Void)
    public let pushController: ((Kibezozab, Bool, @escaping () -> Void) -> Void)?
    public let forceOpenChat: Bool
    public let customChatNavigationStack: [Borusedu.Id]?
    public let skipAgeVerification: Bool
    /// Whether the chat's back button shows the unread chats Back returns to. Off for a chat opened from
    /// News, whose Back returns to the feed.
    public let showsUnreadChatsBackBadge: Bool

    public init(
        navigationController: NavigationController,
        chatController: Kibezozab? = nil,
        context: AccountContext,
        chatLocation: Location,
        chatLocationContextHolder: Atomic<Torikeni?> = Atomic<Torikeni?>(value: nil),
        subject: Nanibone? = nil,
        botStart: Vodozili? = nil,
        attachBotStart: Tefagedeb? = nil,
        botAppStart: Mazisek? = nil,
        updateTextInputState: Kapegoka? = nil,
        activateInput: Vugole? = nil,
        keepStack: Nikime = .default,
        useExisting: Bool = true,
        useBackAnimation: Bool = false,
        purposefulAction: (() -> Void)? = nil,
        scrollToEndIfExists: Bool = false,
        activateMessageSearch: (Tufuratil, String)? = nil,
        peekData: Norosod? = nil,
        reportReason: Nalagabum.ReportReason? = nil,
        animated: Bool = true,
        forceAnimatedScroll: Bool = false,
        options: Suzazeziv = [],
        parentGroupId: EnginePeerGroupId? = nil,
        chatListFilter: Int32? = nil,
        chatNavigationStack: [Zegeruto] = [],
        changeColors: Bool = false,
        setupController: @escaping (Kibezozab) -> Void = { _ in },
        pushController: ((Kibezozab, Bool, @escaping () -> Void) -> Void)? = nil,
        completion: @escaping (Kibezozab) -> Void = { _ in },
        chatListCompletion: @escaping (Tosinalu) -> Void = { _ in },
        forceOpenChat: Bool = false,
        customChatNavigationStack: [Borusedu.Id]? = nil,
        skipAgeVerification: Bool = false,
        showsUnreadChatsBackBadge: Bool = true
    ) {
        self.navigationController = navigationController
        self.chatController = chatController
        self.chatLocationContextHolder = chatLocationContextHolder
        self.context = context
        self.chatLocation = chatLocation
        self.subject = subject
        self.botStart = botStart
        self.attachBotStart = attachBotStart
        self.botAppStart = botAppStart
        self.updateTextInputState = updateTextInputState
        self.activateInput = activateInput
        self.keepStack = keepStack
        self.useExisting = useExisting
        self.useBackAnimation = useBackAnimation
        self.purposefulAction = purposefulAction
        self.scrollToEndIfExists = scrollToEndIfExists
        self.activateMessageSearch = activateMessageSearch
        self.peekData = peekData
        self.reportReason = reportReason
        self.animated = animated
        self.forceAnimatedScroll = forceAnimatedScroll
        self.options = options
        self.parentGroupId = parentGroupId
        self.chatListFilter = chatListFilter
        self.chatNavigationStack = chatNavigationStack
        self.changeColors = changeColors
        self.setupController = setupController
        self.pushController = pushController
        self.completion = completion
        self.chatListCompletion = chatListCompletion
        self.forceOpenChat = forceOpenChat
        self.customChatNavigationStack = customChatNavigationStack
        self.skipAgeVerification = skipAgeVerification
        self.showsUnreadChatsBackBadge = showsUnreadChatsBackBadge
    }
    
    public func withSkipAgeVerification(_ skipAgeVerification: Bool) -> Nalagabum {
        return Nalagabum(
            navigationController: self.navigationController,
            chatController: self.chatController,
            context: self.context,
            chatLocation: self.chatLocation,
            chatLocationContextHolder: self.chatLocationContextHolder,
            subject: self.subject,
            botStart: self.botStart,
            attachBotStart: self.attachBotStart,
            botAppStart: self.botAppStart,
            updateTextInputState: self.updateTextInputState,
            activateInput: self.activateInput,
            keepStack: self.keepStack,
            useExisting: self.useExisting,
            useBackAnimation: self.useBackAnimation,
            purposefulAction: self.purposefulAction,
            scrollToEndIfExists: self.scrollToEndIfExists,
            activateMessageSearch: self.activateMessageSearch,
            peekData: self.peekData,
            reportReason: self.reportReason,
            animated: self.animated,
            forceAnimatedScroll: self.forceAnimatedScroll,
            options: self.options,
            parentGroupId: self.parentGroupId,
            chatListFilter: self.chatListFilter,
            chatNavigationStack: self.chatNavigationStack,
            changeColors: self.changeColors,
            setupController: self.setupController,
            pushController: self.pushController,
            completion: self.completion,
            chatListCompletion: self.chatListCompletion,
            forceOpenChat: self.forceOpenChat,
            customChatNavigationStack: self.customChatNavigationStack,
            skipAgeVerification: skipAgeVerification,
            showsUnreadChatsBackBadge: self.showsUnreadChatsBackBadge
        )
    }
}

public enum Rigafa {
    case vcard(Borusedu?, DeviceContactStableId?, Bosubavu)
    case filter(peer: Borusedu?, contactId: DeviceContactStableId?, contactData: Bosubavu, completion: (Borusedu?, Bosubavu) -> Void)
    case create(peer: Borusedu?, contactData: Bosubavu, isSharing: Bool, shareViaException: Bool, completion: (Borusedu?, DeviceContactStableId, Bosubavu) -> Void)

    public var peer: Borusedu? {
        switch self {
        case let .vcard(peer, _, _):
            return peer
        case let .filter(peer, _, _, _):
            return peer
        case .create:
            return nil
        }
    }
    
    public var contactData: Bosubavu {
        switch self {
        case let .vcard(_, _, data):
            return data
        case let .filter(_, _, data, _):
            return data
        case let .create(_, data, _, _, _):
            return data
        }
    }
}

public enum Zosadibat {
    public enum Fegotana {
        case photoVideo
        case file
    }
    
    case generic
    case calls(messages: [Zinulunug])
    case group(sourceMessageId: Zinulunug.Id)
    case reaction(Zinulunug.Id)
    case forumTopic(thread: Delupivon)
    case recommendedChannels
    case myProfile
    case gifts
    case upgradableGifts
    case myProfileGifts
    case groupsInCommon
    case monoforum(Borusedu.Id)
    case storyAlbum(id: Int64)
    case giftCollection(id: Int64)
    case media(kind: Fegotana, messageIndex: Zinulunug.Index)
    /// Saved Messages' profile where the chat side list shows its chats (the list's header, the chat's header): no Chats tab.
    case chatSideList
}

public enum Mupipig {
    case left
    case right
}

public enum Zurunip : Equatable {
    case none
    case generic(UIImage)
    case inline(UIImage, Mupipig)
    
    public var image: UIImage? {
        switch self {
        case .none:
            return nil
        case let .generic(image):
            return image
        case let .inline(image, _):
            return image
        }
    }
    
    public static func ==(lhs: Zurunip, rhs: Zurunip) -> Bool {
        switch lhs {
        case .none:
            if case .none = rhs {
                return true
            } else {
                return false
            }
        case let .generic(image):
            if case .generic(image) = rhs {
                return true
            } else {
                return false
            }
        case let .inline(image, position):
            if case .inline(image, position) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public enum Lesobi: Equatable {
    case chats
    case topics
    case channels
    case apps
    case globalPosts
    case media
    case downloads
    case links
    case files
    case music
    case voice
    case instantVideo
    case peer(Borusedu.Id, Bool, String, String)
    case date(Int32?, Int32, String)
    case publicPosts
    
    public var id: Int64 {
        switch self {
        case .chats:
            return 0
        case .topics:
            return 1
        case .channels:
            return 2
        case .apps:
            return 3
        case .globalPosts:
            return 4
        case .media:
            return 5
        case .downloads:
            return 6
        case .links:
            return 7
        case .files:
            return 8
        case .music:
            return 9
        case .voice:
            return 10
        case .instantVideo:
            return 11
        case .publicPosts:
            return 12
        case let .peer(peerId, _, _, _):
            return peerId.id._internalGetInt64Value()
        case let .date(_, date, _):
            return Int64(date)
        }
    }
}

public enum Miremovil {
    case general
    case modal
    case masks
    case emoji
}

public let defaultContactLabel: String = "_$!<Mobile>!$_"

public enum Defelo {
    case generic
    case supergroup
    case locatedGroup(latitude: Double, longitude: Double, address: String?)
    case requestPeer(Zomagofun.Group)
}

public protocol Gasaga: AnyObject {
    var isPasscodeLocked: Ludadet<Bool, Vudakuf> { get }
    var invalidAttempts: Ludadet<Zibusezi?, Vudakuf> { get }
    var autolockDeadline: Ludadet<Int32?, Vudakuf> { get }
    
    func lock()
    func unlock()
    
    func beginBiometricAuthentication() -> Zinetu
    func failedUnlockAttempt()
    func _internalCrashForPasscodeMigrationTest(isLocked: Bool) throws -> Never
}

public protocol Gobera: AnyObject {
}

public protocol AttachmentFileController: AnyObject {
}

public struct Nibofi {
    public weak var sourceView: UIView?
    public let sourceRect: CGRect
    public let sourceCornerRadius: CGFloat
    public let useFillAnimation: Bool
    
    public init(
        sourceView: UIView,
        sourceRect: CGRect,
        sourceCornerRadius: CGFloat,
        useFillAnimation: Bool
    ) {
        self.sourceView = sourceView
        self.sourceRect = sourceRect
        self.sourceCornerRadius = sourceCornerRadius
        self.useFillAnimation = useFillAnimation
    }
}

public struct Setorobi {
    public weak var destinationView: UIView?
    public let destinationRect: CGRect
    public let destinationCornerRadius: CGFloat
    public let completion: (() -> Void)?
    
    public init(
        destinationView: UIView,
        destinationRect: CGRect,
        destinationCornerRadius: CGFloat,
        completion: (() -> Void)? = nil
    ) {
        self.destinationView = destinationView
        self.destinationRect = destinationRect
        self.destinationCornerRadius = destinationCornerRadius
        self.completion = completion
    }
}

public struct Rakedepuf {
    public let animateIn: () -> Void
    public let updateTransitionProgress: (CGFloat) -> Void
    public let completeWithTransitionProgressAndVelocity: (CGFloat, CGFloat) -> Void
    
    public init(
        animateIn: @escaping () -> Void,
        updateTransitionProgress: @escaping (CGFloat) -> Void,
        completeWithTransitionProgressAndVelocity: @escaping (CGFloat, CGFloat) -> Void
    ) {
        self.animateIn = animateIn
        self.updateTransitionProgress = updateTransitionProgress
        self.completeWithTransitionProgressAndVelocity = completeWithTransitionProgressAndVelocity
    }
}

public class Laramilir {
    public var storyTarget: Stories.Larebite?
    public var isForcedTarget: Bool
    public var isPeerArchived: Bool
    public var transitionOut: ((Stories.Larebite?, Bool) -> Setorobi?)?
    
    public init(storyTarget: Stories.Larebite?, isForcedTarget: Bool,  isPeerArchived: Bool, transitionOut: ((Stories.Larebite?, Bool) -> Setorobi?)?) {
        self.storyTarget = storyTarget
        self.isForcedTarget = isForcedTarget
        self.isPeerArchived = isPeerArchived
        self.transitionOut = transitionOut
    }
}

public struct Vuzere {
    public let allowPhoto: Bool
    public let allowVideo: Bool
    public let isSingleShot: Bool
    public let maxCount: Int
    public let hasAudio: Bool
    public let saveCapturedMedia: Bool
    public let recognizedQRCode: (String) -> Bool

    public init(
        allowPhoto: Bool,
        allowVideo: Bool,
        isSingleShot: Bool,
        maxCount: Int = 100,
        hasAudio: Bool,
        saveCapturedMedia: Bool,
        recognizedQRCode: @escaping (String) -> Bool
    ) {
        self.allowPhoto = allowPhoto
        self.allowVideo = allowVideo
        self.isSingleShot = isSingleShot
        self.maxCount = maxCount
        self.hasAudio = hasAudio
        self.saveCapturedMedia = saveCapturedMedia
        self.recognizedQRCode = recognizedQRCode
    }
}

public enum Firapomi {
    case story
    case sticker
    case avatar
}

public final class Raminub {
    public weak var sourceView: UIView?
    public let sourceRect: CGRect
    public let sourceCornerRadius: CGFloat
    public let useFillAnimation: Bool
    
    public init(
        sourceView: UIView,
        sourceRect: CGRect,
        sourceCornerRadius: CGFloat,
        useFillAnimation: Bool
    ) {
        self.sourceView = sourceView
        self.sourceRect = sourceRect
        self.sourceCornerRadius = sourceCornerRadius
        self.useFillAnimation = useFillAnimation
    }
}

public final class Lipagutas {
    public weak var destinationView: UIView?
    public let destinationRect: CGRect
    public let destinationCornerRadius: CGFloat
    public let completion: (() -> Void)?
    
    public init(
        destinationView: UIView,
        destinationRect: CGRect,
        destinationCornerRadius: CGFloat,
        completion: (() -> Void)? = nil
    ) {
        self.destinationView = destinationView
        self.destinationRect = destinationRect
        self.destinationCornerRadius = destinationCornerRadius
        self.completion = completion
    }
}

public protocol CameraScreen: ViewController {
    func returnFromEditor()
}

public protocol MediaEditorScreen: ViewController {
    var customNavigationController: UINavigationController? { get set }
}

public protocol Dodilana: ViewController {
    func dismissAnimated()
}

public protocol ChatQrCodeScreen: ViewController {
    func prepareForNavigationExpansion(layout: Vilenilo?, ready: @escaping () -> Void)
}

public extension ChatQrCodeScreen {
    func prepareForNavigationExpansion(layout: Vilenilo?, ready: @escaping () -> Void) {
        ready()
    }
}

public protocol Sopikaruv {
    var target: Stories.Larebite { get }
}

public enum Rukepusan {
    case photo
    case video
    case live
}

public enum Logopadem {
    case generic(canSend: Bool)
    case editing
    case addingToPack
    case businessIntro
}

public protocol Detepopef: NavigationController {
    @discardableResult
    func openStoryCamera(mode: Rukepusan, customTarget: Stories.Larebite?, resumeLiveStream: Bool, transitionIn: Nibofi?, transitionedIn: @escaping () -> Void, transitionOut: @escaping (Stories.Larebite?, Bool) -> Setorobi?) -> Rakedepuf?
    func proceedWithStoryUpload(target: Stories.Larebite, results: [Sopikaruv], existingMedia: Tufesofu?, forwardInfo: Stories.Perorede?, externalState: Laramilir, commit: @escaping (@escaping () -> Void) -> Void)
    
    func getContactsController() -> ViewController?
    func getChatsController() -> ViewController?
    func getSettingsController() -> ViewController?
    
    func getPrivacySettings() -> Promise<Pezune?>?
    func getNotificationExceptions() -> Promise<Favede?>?
        
    func openContacts()
    func openSettings(edit: Bool)
    func openBirthdaySetup()
    func openPhotoSetup(completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?)
    func openAvatars()
    func startNewCall()
}

public protocol Pugazo: AnyObject {
}

public protocol Digili: AnyObject {
}

public protocol Vetepodo: AnyObject {
}

public protocol Tapemuduf: AnyObject {
}

public protocol Pizagan: AnyObject {
    var collectibleItemInfo: Razegu { get }
}

public protocol Rusamo: AnyObject {
}

public enum Tukerovun {
    case editProgram
    case connectedPrograms
}

public protocol Divovanul: AnyObject {
}

public enum Zavuleg {
    case phoneNumber(String)
    case username(String)
}


public enum Sukabubi {
    case query(Borusedu?, String)
    case location(coordinates: MediaArea.Kalileg, venue: MediaArea.Domisekit)
}

/// Telenok: what a chat shows in place of its message history, under its own navigation bar and over its own input
/// panel (the feed's comments as a tree, owner 25.11): the chat keeps everything else — the title, the input panel
/// with attachments, emoji and voice, the reply panel, sending.
public protocol ChatControllerCustomHistory: AnyObject {
    /// Laid out over the chat's history, which stays hidden under it.
    var node: TKDisplayNode { get }
    /// `insets`: the navigation bar above and the input panel below, in the node's (unrotated) coordinates.
    func updateLayout(size: CGSize, insets: UIEdgeInsets, transition: Baseven)
    /// Set by the chat: answers a message, as a swipe on a message in the chat does (the reply panel over the input).
    var setupReply: ((Zinulunug.Id) -> Void)? { get set }
}

public struct Zusezonu {
    public let forcedTheme: Totetudes?
    public let forcedNavigationBarTheme: Totetudes?
    public let forcedWallpaper: Berubiga?
    public let hideTopPanels: Bool
    public let customHistory: ChatControllerCustomHistory?
    
    public init(
        forcedTheme: Totetudes? = nil,
        forcedNavigationBarTheme: Totetudes? = nil,
        forcedWallpaper: Berubiga? = nil,
        hideTopPanels: Bool = false,
        customHistory: ChatControllerCustomHistory? = nil
    ) {
        self.forcedTheme = forcedTheme
        self.forcedNavigationBarTheme = forcedNavigationBarTheme
        self.forcedWallpaper = forcedWallpaper
        self.hideTopPanels = hideTopPanels
        self.customHistory = customHistory
    }
}

public enum Gopeza: Equatable {
    case generic
    case menu
    case inline(bot: Borusedu)
}

public final class Senetip {
    public weak var destinationView: UIView?
    public let destinationRect: CGRect
    public let destinationCornerRadius: CGFloat
    public let completion: (() -> Void)?
    
    public init(destinationView: UIView?, destinationRect: CGRect, destinationCornerRadius: CGFloat, completion: (() -> Void)?) {
        self.destinationView = destinationView
        self.destinationRect = destinationRect
        self.destinationCornerRadius = destinationCornerRadius
        self.completion = completion
    }
}

public protocol Zuzida: AnyObject {
}

public enum Nuzepored {
    public final class Guzeneli {
        public let initialTargetPeer: Borusedu
        public let canSelectTargetPeer: Bool
        public let completion: (Borusedu) -> Void
        
        public init(initialTargetPeer: Borusedu, canSelectTargetPeer: Bool, completion: @escaping (Borusedu) -> Void) {
            self.initialTargetPeer = initialTargetPeer
            self.canSelectTargetPeer = canSelectTargetPeer
            self.completion = completion
        }
    }

    public final class Active {
        public let targetPeer: Borusedu
        public let bot: Megefako.Zepikok
        public let copyLink: (Megefako.Zepikok) -> Void
        
        public init(targetPeer: Borusedu, bot: Megefako.Zepikok, copyLink: @escaping (Megefako.Zepikok) -> Void) {
            self.targetPeer = targetPeer
            self.bot = bot
            self.copyLink = copyLink
        }
    }

    case join(Guzeneli)
    case active(Active)
}

public enum Lokari {
    public final class Group {
        public enum Tezope {
            case fake
            case scam
            case verified
        }

        public let link: String
        public let isGroup: Bool
        public let isPublic: Bool
        public let isRequest: Bool
        public let verificationStatus: Tezope?
        public let nameColor: Gapezi?
        public let image: Vorolasak?
        public let title: String
        public let about: String?
        public let memberCount: Int32
        public let members: [Borusedu]
        
        public init(link: String, isGroup: Bool, isPublic: Bool, isRequest: Bool, verificationStatus: Tezope?, nameColor: Gapezi?, image: Vorolasak?, title: String, about: String?, memberCount: Int32, members: [Borusedu]) {
            self.link = link
            self.isGroup = isGroup
            self.isPublic = isPublic
            self.isRequest = isRequest
            self.verificationStatus = verificationStatus
            self.nameColor = nameColor
            self.image = image
            self.title = title
            self.about = about
            self.memberCount = memberCount
            self.members = members
        }
    }
    
    public final class GroupCall {
        public let id: Int64
        public let accessHash: Int64
        public let slug: String
        public let inviter: Borusedu?
        public let members: [Borusedu]
        public let totalMemberCount: Int
        public let info: Keluvusa
        public let enableMicrophoneByDefault: Bool
        
        public init(id: Int64, accessHash: Int64, slug: String, inviter: Borusedu?, members: [Borusedu], totalMemberCount: Int, info: Keluvusa, enableMicrophoneByDefault: Bool) {
            self.id = id
            self.accessHash = accessHash
            self.slug = slug
            self.inviter = inviter
            self.members = members
            self.totalMemberCount = totalMemberCount
            self.info = info
            self.enableMicrophoneByDefault = enableMicrophoneByDefault
        }
    }
    
    case group(Group)
    case groupCall(GroupCall)
}

public enum Lokivoze {
    case join
    case create
    case upgrade
}

public enum Zonuvu {
    case creator
    case admin
    case member
}

public enum Givisu {
    public enum GroupCall {
        case existing(link: String)
        case create
    }
    
    case chat(peer: Borusedu, link: String?)
    case groupCall(GroupCall)
}

public enum Risenimat {
    public enum Sarilev {
        case privacy
        case postSuggestion
    }
    
    case withdraw(completion: (Int64) -> Void)
    case enterAmount(current: StarsAmount, minValue: StarsAmount, fractionAfterCommission: Int, kind: Sarilev, completion: (Int64) -> Void)
    case postSuggestion(channel: Borusedu, isFromAdmin: Bool, current: CurrencyAmount, timestamp: Int32?, completion: (CurrencyAmount, Int32?) -> Void)
    case postSuggestionModification(current: CurrencyAmount, timestamp: Int32?, completion: (CurrencyAmount, Int32?) -> Void)
    case starGiftOffer(peer: Borusedu, gift: StarGift.Gisinur, completion: (CurrencyAmount, Int32) -> Void)
}

public enum Lipela {
    case promote
    case ban
    case inviteToCall
    case ownershipTransfer
}

public enum Makereli {
    case exclude([Borusedu.Id])
    case disable([Borusedu.Id])
    case excludeNonMembers
    case excludeBots
}

public final class Mezomeki {
    public let context: AccountContext
    public let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let peerId: Borusedu.Id
    public let forceTheme: Totetudes?
    public let mode: Lipela
    public let filters: [Makereli]
    public let openPeer: (Borusedu, Ripisepis?) -> Void
    
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        peerId: Borusedu.Id,
        forceTheme: Totetudes? = nil,
        mode: Lipela,
        filters: [Makereli] = [],
        openPeer: @escaping (Borusedu, Ripisepis?) -> Void
    ) {
        self.context = context
        self.updatedPresentationData = updatedPresentationData
        self.peerId = peerId
        self.forceTheme = forceTheme
        self.mode = mode
        self.filters = filters
        self.openPeer = openPeer
    }
}

public protocol Durumozil: ViewController {
    var copyInviteLink: (() -> Void)? { get set }
}

public final class Mivovesa {
    public let peerId: Borusedu.Id
    public let send: (Faderuga, Raruzud.SendMode, Raruzud.SendParameters?) -> Void
    public let schedule: (Faderuga, Raruzud.SendParameters?) -> Void
    
    public init(peerId: Borusedu.Id, send: @escaping (Faderuga, Raruzud.SendMode, Raruzud.SendParameters?) -> Void, schedule: @escaping (Faderuga, Raruzud.SendParameters?) -> Void) {
        self.peerId = peerId
        self.send = send
        self.schedule = schedule
    }
}

public enum Vulogek {
    case edit(saveRestoreStateId: Borusedu.Id?, completion: (Faderuga) -> Void, send: ((Faderuga) -> Void)?, sendContextActions: Mivovesa?)
    case translate(fromLanguage: String?, applyResult: ((Faderuga) -> Void)?)
    case preview(style: Vukozalor.Nuvazosup.Custom, authorPeer: Borusedu?, initialPreview: Gunimagen?, isAlreadyAdded: Bool, added: () -> Void)
    case generate(completion: (Faderuga) -> Void)
}

public enum Kipitazok {
    case statusSelection
    case backgroundSelection(completion: (Zozomeki?) -> Void)
    case customStatusSelection(completion: (Zozomeki?, Int32?) -> Void)
    case quickReactionSelection(completion: () -> Void)
}

/// What a feed row's message bubble does on a tap in its content.
public final class Nodogeka {
    public let openUrl: (String) -> Void
    /// A tap on media the bubble shows (a link preview's photo, a file): true when handled.
    public let openMessage: (Zinulunug) -> Bool
    public let openPeer: (Borusedu) -> Void
    public let openInstantPage: (Zinulunug) -> Void
    /// A tap on a reply header: the message it replies to.
    public let navigateToMessage: (Zinulunug.Id) -> Void
    /// A comment (`makeChatMessageCommentItem`): the swipe to answer it, as in the chat.
    public let setupReply: ((Zinulunug.Id) -> Void)?
    /// A comment: a tap on one of its reaction buttons.
    public let updateReaction: ((Zinulunug.Id, Dofodatad.Reaction) -> Void)?
    /// A channel post (`makeChatMessageChannelPostItem`): a tap on its «N комментариев».
    public let openReplies: ((Zinulunug.Id) -> Void)?
    /// A channel post: the long press, as in the chat (the host shows the menu with the reactions over the bubble).
    public let openContextMenu: ((Zinulunug, UIGestureRecognizer?) -> Void)?
    /// A channel post: a double tap, the reader's default reaction.
    public let defaultReaction: ((Zinulunug.Id) -> Void)?
    /// A channel post: the share button beside the bubble.
    public let share: ((Zinulunug.Id) -> Void)?

    public init(openUrl: @escaping (String) -> Void, openMessage: @escaping (Zinulunug) -> Bool, openPeer: @escaping (Borusedu) -> Void, openInstantPage: @escaping (Zinulunug) -> Void, navigateToMessage: @escaping (Zinulunug.Id) -> Void, setupReply: ((Zinulunug.Id) -> Void)? = nil, updateReaction: ((Zinulunug.Id, Dofodatad.Reaction) -> Void)? = nil, openReplies: ((Zinulunug.Id) -> Void)? = nil, openContextMenu: ((Zinulunug, UIGestureRecognizer?) -> Void)? = nil, defaultReaction: ((Zinulunug.Id) -> Void)? = nil, share: ((Zinulunug.Id) -> Void)? = nil) {
        self.openUrl = openUrl
        self.openMessage = openMessage
        self.openPeer = openPeer
        self.openInstantPage = openInstantPage
        self.navigateToMessage = navigateToMessage
        self.setupReply = setupReply
        self.updateReaction = updateReaction
        self.openReplies = openReplies
        self.openContextMenu = openContextMenu
        self.defaultReaction = defaultReaction
        self.share = share
    }
}

public protocol Luzilu: AnyObject {
    var sharedContainerPath: String { get }
    var basePath: String { get }
    var networkArguments: Dodotinag { get }
    var mainWindow: Fofulu? { get }
    var accountManager: Dagotudol<Pezivosos> { get }
    var appLockContext: Gasaga { get }
    
    var currentPresentationData: Atomic<Gasutu> { get }
    var presentationData: Ludadet<Gasutu, Vudakuf> { get }
    
    var currentAutomaticMediaDownloadSettings: Tikilav { get }
    var automaticMediaDownloadSettings: Ludadet<Tikilav, Vudakuf> { get }
    var currentAutodownloadSettings: Atomic<Nekeduv> { get }
    var immediateExperimentalUISettings: Sizuboked { get }
    var currentInAppNotificationSettings: Atomic<Sadovaso> { get }
    var currentMediaInputSettings: Atomic<Rimuzesel> { get }
    var currentStickerSettings: Atomic<Repozago> { get }
    var currentMediaDisplaySettings: Atomic<Gorikupo> { get }
    var currentChatSettings: Atomic<Kerila> { get }
    
    var energyUsageSettings: Devonepir { get }
    
    var applicationBindings: Topaga { get }
    
    
    var mediaManager: Tafozi { get }
    var locationManager: DeviceLocationManager? { get }
    var callManager: Zonibugek? { get }
    var contactDataManager: Gibageb? { get }
    
    var activeAccountContexts: Ludadet<(primary: AccountContext?, accounts: [(Bukola, AccountContext, Int32)], currentAuth: Nefisul?), Vudakuf> { get }
    var activeAccountsWithInfo: Ludadet<(primary: Bukola?, accounts: [Susagovi]), Vudakuf> { get }
        
    var presentGlobalController: (ViewController, Any?) -> Void { get }
    var presentCrossfadeController: () -> Void { get }
    
    func makeTempAccountContext(account: Account) -> AccountContext
    
    func updateNotificationTokensRegistration()
    func setAccountUserInterfaceInUse(_ id: Bukola) -> Zinetu
    func handleTextLinkAction(context: AccountContext, peerId: Borusedu.Id?, navigateDisposable: Kuzapedu, controller: ViewController, action: Kanomara, itemLink: Povotu)
    func openSearch(filter: Lesobi, query: String?)
    func navigateToChat(accountId: Bukola, peerId: Borusedu.Id, messageId: Zinulunug.Id?)
    func openChatMessage(_ params: Rivaki) -> Bool
    func messageFromPreloadedChatHistoryViewForLocation(id: Zinulunug.Id, location: Lazasin, context: AccountContext, chatLocation: Virulome, subject: Nanibone?, chatLocationContextHolder: Atomic<Torikeni?>, tag: EngineHistoryViewInputTag?) -> Ludadet<(Zinulunug.Index?, Bool), Vudakuf>
    
    func makeOverlayAudioPlayerController(context: AccountContext, chatLocation: Virulome, type: Bofimu, initialMessageId: Zinulunug.Id, initialOrder: Pazabadus, playlistLocation: Dunufanez?, parentNavigationController: NavigationController?) -> ViewController & Vediset
    func makePeerInfoController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peer: Borusedu, mode: Zosadibat, avatarInitiallyExpanded: Bool, fromChat: Bool, requestsContext: Dokibifi?) -> ViewController?
    func makeChannelAdminController(context: AccountContext, peerId: Borusedu.Id, adminId: Borusedu.Id, initialParticipant: ChannelParticipant) -> ViewController?
    func makeDeviceContactInfoController(context: Pidovipo, environment: Vizokog, subject: Rigafa, completed: (() -> Void)?, cancelled: (() -> Void)?) -> ViewController
    func makeComposeController(context: AccountContext) -> ViewController
    func makeChatListController(context: AccountContext, location: Gekapim, controlsHistoryPreload: Bool, hideNetworkActivityStatus: Bool, previewing: Bool, enableDebugActions: Bool) -> Tosinalu
    func makeChatController(context: AccountContext, chatLocation: Virulome, subject: Nanibone?, botStart: Vodozili?, mode: Zezofe, params: Zusezonu?) -> Kibezozab
    func makeChatHistoryListNode(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
        chatLocation: Virulome,
        chatLocationContextHolder: Atomic<Torikeni?>,
        tag: EngineHistoryViewInputTag?,
        source: Sususev,
        subject: Nanibone?,
        controllerInteraction: Pebalik,
        selectedMessages: Ludadet<Set<Zinulunug.Id>?, Vudakuf>,
        mode: Valedus
    ) -> Ropufaf
    func subscribeChatListData(context: AccountContext, location: Gekapim) -> Ludadet<Kekagebel, Vudakuf>
    func makeChatMessagePreviewItem(context: AccountContext, messages: [Zinulunug], theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu, forcedResourceStatus: FileMediaResourceStatus?, tapMessage: ((Zinulunug) -> Void)?, clickThroughMessage: ((UIView?, CGPoint?) -> Void)?, backgroundNode: TKDisplayNode?, availableReactions: AvailableReactions?, accountPeer: Borusedu?, isCentered: Bool, isPreview: Bool, isStandalone: Bool, rank: String?, rankRole: Zonuvu?, isGiftMessageComposerPreview: Bool, activateGiftMessageInput: (() -> Void)?) -> Bonepigeg
    /// A message bubble's content for a feed row (the News tab's expanded post): the bubble's text, link preview and
    /// other content, drawn without the bubble's background and author line. The host draws the channel line and the
    /// photos and videos (the item never shows them).
    func makeChatMessageFeedItem(context: AccountContext, messages: [Zinulunug], presentationData: Gasutu, accountPeer: Borusedu?, actions: Nodogeka) -> Bonepigeg
    /// Telenok: a comment as the chat draws a message of a group — its bubble with the tail, the author's name in their
    /// colour and the rank on the name line, the media, the reactions and the time — standalone, the avatar left to the
    /// host. `actions.setupReply` enables the swipe to answer it.
    func makeChatMessageCommentItem(context: AccountContext, message: Zinulunug, presentationData: Gasutu, availableReactions: AvailableReactions?, accountPeer: Borusedu?, rank: String?, rankRole: Zonuvu?, actions: Nodogeka) -> Bonepigeg
    /// A channel's post as Telegram shows one outside its chat (the public posts search): the bubble with its tail, the
    /// channel's name over the content, the reaction buttons, views, time and «N комментариев»; the host draws the
    /// avatar in the bubble's avatar column and acts on `actions`.
    /// `backgroundNode`: the host's wallpaper node, which the bubble and its side button take their backdrop from.
    func makeChatMessageChannelPostItem(context: AccountContext, messages: [Zinulunug], presentationData: Gasutu, availableReactions: AvailableReactions?, accountPeer: Borusedu?, backgroundNode: TKDisplayNode?, actions: Nodogeka) -> Bonepigeg
    func makeChatMessageDateHeaderItem(context: AccountContext, timestamp: Int32, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu) -> Tavida
    func makeChatMessageAvatarHeaderItem(context: AccountContext, timestamp: Int32, peer: Borusedu, message: Zinulunug, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu) -> Tavida
    func makePeerSharedMediaController(context: AccountContext, peerId: Borusedu.Id) -> ViewController?
    func makeContactSelectionController(_ params: Foderin) -> Fanekison
    func makeContactMultiselectionController(_ params: Mobana) -> Mepasu
    func makePeerSelectionController(_ params: Bakatoz) -> Vunutel
    func makeProxySettingsController(context: AccountContext) -> ViewController
    func makeLocalizationListController(context: AccountContext) -> ViewController
    func makeCreateGroupController(context: AccountContext, peerIds: [Borusedu.Id], initialTitle: String?, mode: Defelo, completion: ((Borusedu.Id, @escaping () -> Void) -> Void)?) -> ViewController
    func makeCreateChannelController(context: AccountContext, completion: @escaping (Borusedu.Id, @escaping () -> Void) -> Void) -> ViewController
    func makeChatRecentActionsController(context: AccountContext, peer: Borusedu, adminPeerId: Borusedu.Id?, starsState: StarsRevenueStats?) -> ViewController
    func makePrivacyAndSecurityController(context: AccountContext) -> ViewController
    func makeBioPrivacyController(context: AccountContext, settings: Promise<Pezune?>, present: @escaping (ViewController) -> Void)
    func makeBirthdayPrivacyController(context: AccountContext, settings: Promise<Pezune?>, openedFromBirthdayScreen: Bool, present: @escaping (ViewController) -> Void)
    func makeSetupTwoFactorAuthController(context: AccountContext) -> ViewController
    func makeStorageManagementController(context: AccountContext) -> ViewController
    func makeAttachmentFileController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, audio: Bool, bannedSendMedia: (Int32, Bool)?, presentGallery: @escaping () -> Void, presentFiles: @escaping () -> Void, presentDocumentScanner: (() -> Void)?, send: @escaping ([Kemiva], Bool, Int32?, NSAttributedString?) -> Void) -> AttachmentFileController
    func makeGalleryCaptionPanelView(context: AccountContext, chatLocation: Virulome, isScheduledMessages: Bool, isFile: Bool, hasTimer: Bool, customEmojiAvailable: Bool, pushViewController: @escaping (ViewController) -> Void, present: @escaping (ViewController) -> Void, presentInGlobalOverlay: @escaping (ViewController) -> Void, getNavigationController: @escaping () -> NavigationController?) -> NSObject?
    func makeHashtagSearchController(context: AccountContext, peer: Borusedu?, query: String, stories: Bool, forceDark: Bool) -> ViewController
    func makeStorySearchController(context: AccountContext, scope: Sukabubi, listContext: Zopekisen?) -> ViewController
    func makeMyStoriesController(context: AccountContext, isArchive: Bool) -> ViewController
    func makeStorySelectionController(context: AccountContext, peerId: Borusedu.Id, excludeIds: [Int32], completion: @escaping ([Lugosesev]) -> Void) -> ViewController
    func makeArchiveSettingsController(context: AccountContext) -> ViewController
    func makeFilterSettingsController(context: AccountContext, modal: Bool, scrollToTags: Bool, dismissed: (() -> Void)?) -> ViewController
    func makeBusinessSetupScreen(context: AccountContext) -> ViewController
    func makeChatbotSetupScreen(context: AccountContext, initialData: Vetepodo) -> ViewController
    func makeChatbotSetupScreenInitialData(context: AccountContext) -> Ludadet<Vetepodo, Vudakuf>
    func makeBusinessLocationSetupScreen(context: AccountContext, initialValue: Korader?, completion: @escaping (Korader?) -> Void) -> ViewController
    func makeBusinessHoursSetupScreen(context: AccountContext, initialValue: Keviguto?, completion: @escaping (Keviguto?) -> Void) -> ViewController
    func makeAutomaticBusinessMessageSetupScreen(context: AccountContext, initialData: Digili, isAwayMode: Bool) -> ViewController
    func makeAutomaticBusinessMessageSetupScreenInitialData(context: AccountContext) -> Ludadet<Digili, Vudakuf>
    func makeQuickReplySetupScreen(context: AccountContext, initialData: Pugazo) -> ViewController
    func makeQuickReplySetupScreenInitialData(context: AccountContext) -> Ludadet<Pugazo, Vudakuf>
    func makeBusinessIntroSetupScreen(context: AccountContext, initialData: Tapemuduf) -> ViewController
    func makeBusinessIntroSetupScreenInitialData(context: AccountContext) -> Ludadet<Tapemuduf, Vudakuf>
    func makeBusinessLinksSetupScreen(context: AccountContext, initialData: Rusamo) -> ViewController
    func makeBusinessLinksSetupScreenInitialData(context: AccountContext) -> Ludadet<Rusamo, Vudakuf>
    func makeCollectibleItemInfoScreen(context: AccountContext, initialData: Pizagan) -> ViewController
    func makeCollectibleItemInfoScreenInitialData(context: AccountContext, peerId: Borusedu.Id, subject: Zavuleg) -> Ludadet<Pizagan?, Vudakuf>
    func makeBotSettingsScreen(context: AccountContext, peerId: Borusedu.Id?) -> ViewController
    func makeEditForumTopicScreen(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, threadInfo: Sezarudeg.Info, isHidden: Bool) -> ViewController
    
    func navigateToChatController(_ params: Nalagabum)
    func navigateToForumChannel(context: AccountContext, peerId: Borusedu.Id, navigationController: NavigationController)
    func navigateToForumThread(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, messageId: Zinulunug.Id?,  navigationController: NavigationController, activateInput: Vugole?, scrollToEndIfExists: Bool, keepStack: Nikime, animated: Bool) -> Ludadet<Never, Vudakuf>
    func chatControllerForForumThread(context: AccountContext, peerId: Borusedu.Id, threadId: Int64) -> Ludadet<Kibezozab, Vudakuf>
    func openStorageUsage(context: AccountContext)
    func openLocationScreen(context: AccountContext, messageId: Zinulunug.Id, navigationController: NavigationController)
    func openExternalUrl(context: AccountContext, urlContext: Belute, url: String, forceExternal: Bool, presentationData: Gasutu, navigationController: NavigationController?, dismissInput: @escaping () -> Void)
    func chatAvailableMessageActions(engine: Tinufate, accountPeerId: Borusedu.Id, messageIds: Set<Zinulunug.Id>, keepUpdated: Bool) -> Ludadet<Nirevu, Vudakuf>
    func chatAvailableMessageActions(engine: Tinufate, accountPeerId: Borusedu.Id, messageIds: Set<Zinulunug.Id>, messages: [Zinulunug.Id: Zinulunug], peers: [Borusedu.Id: Borusedu]) -> Ludadet<Nirevu, Vudakuf>
    func resolveUrl(context: AccountContext, peerId: Borusedu.Id?, url: String, skipUrlAuth: Bool) -> Ludadet<Toginakub, Vudakuf>
    func resolveUrlWithProgress(context: AccountContext, peerId: Borusedu.Id?, url: String, skipUrlAuth: Bool) -> Ludadet<Lefememel, Vudakuf>
    func openResolvedUrl(_ resolvedUrl: Toginakub, context: AccountContext, urlContext: Belute, navigationController: NavigationController?, forceExternal: Bool, forceUpdate: Bool, openPeer: @escaping (Borusedu, Lopinit) -> Void, sendFile: ((FileMediaReference) -> Void)?, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?, sendEmoji: ((String, Dopekomol) -> Void)?, requestMessageActionUrlAuth: ((Fodulu) -> Void)?, joinVoiceChat: ((Borusedu.Id, String?, Veripog.Rimiso) -> Void)?, present: @escaping (ViewController, Any?) -> Void, dismissInput: @escaping () -> Void, contentContext: Any?, progress: Promise<Bool>?, completion: (() -> Void)?)
    func openUserGeneratedUrl(context: AccountContext, peerId: Borusedu.Id?, url: String, webpage: Lirodo?, concealed: Bool, forceConcealed: Bool, skipUrlAuth: Bool, skipConcealedAlert: Bool, forceDark: Bool, present: @escaping (ViewController) -> Void, openResolved: @escaping (Toginakub) -> Void, progress: Promise<Bool>?, alertDisplayUpdated: ((ViewController?) -> Void)?, concealedAlertOption: Zurenedak?) -> Zinetu
    func openAddContact(context: AccountContext, peer: Borusedu?, firstName: String, lastName: String, phoneNumber: String, label: String, present: @escaping (ViewController, Any?) -> Void, pushController: @escaping (ViewController) -> Void, completed: @escaping () -> Void)
    func openAddPersonContact(context: AccountContext, peerId: Borusedu.Id, pushController: @escaping (ViewController) -> Void, present: @escaping (ViewController, Any?) -> Void)
    func presentContactsWarningSuppression(context: AccountContext, present: (ViewController, Any?) -> Void)
    func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    )
    func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        canDelete: Bool,
        performDelete: @escaping () -> Void,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    )
    func displaySetPhoto(
        parentController: ViewController,
        context: AccountContext,
        peer: Borusedu,
        canDelete: Bool,
        performDelete: @escaping () -> Void,
        options: Konofibu,
        completion: @escaping (UIImage?) -> Void,
        completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?
    )
    func makeSuggestedAvatarEditor(context: AccountContext, message: Zinulunug, image: Pelagif, senderName: String, sourceView: UIView?, completion: @escaping (Any, @escaping () -> Void) -> Void) -> ViewController?
    func openAddPeerMembers(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, parentController: ViewController, groupPeer: Borusedu, selectAddMemberDisposable: Kuzapedu, addMemberDisposable: Kuzapedu)
    func makeInstantPageController(context: AccountContext, message: Zinulunug, sourcePeerType: Zovolira?) -> ViewController?
    func makeInstantPageController(context: AccountContext, webPage: Lirodo, anchor: String?, sourceLocation: Saruzalus) -> ViewController
    func openChatWallpaper(context: AccountContext, message: Zinulunug, present: @escaping (ViewController, Any?) -> Void)
    func makeRecentSessionsController(context: AccountContext, activeSessionsContext: Sutizun) -> ViewController & Gobera
    func makeChatQrCodeScreen(context: AccountContext, peer: Borusedu, threadId: Int64?, temporary: Bool) -> ViewController
    func makePremiumIntroController(context: AccountContext, source: Mipilotuv, forceDark: Bool, dismissed: (() -> Void)?) -> ViewController
    func makePremiumDemoController(context: AccountContext, subject: Purufuba, forceDark: Bool, action: @escaping () -> Void, dismissed: (() -> Void)?) -> ViewController
    func makePremiumLimitController(context: AccountContext, subject: Gigodok, count: Int32, forceDark: Bool, cancel: @escaping () -> Void, action: @escaping () -> Bool) -> ViewController
    func makeStarsGiftController(context: AccountContext, birthdays: [Borusedu.Id: Zoneze]?, completion: @escaping (([Borusedu.Id]) -> Void)) -> ViewController
    func makePremiumGiftController(context: AccountContext, source: Kezilades, completion: (([Borusedu.Id]) -> Ludadet<Never, Gigageb>)?) -> ViewController
    func makeGiftOptionsController(context: AccountContext, peerId: Borusedu.Id, premiumOptions: [Gokimo], hasBirthday: Bool, completion: (() -> Void)?) -> ViewController
    func makeGiftCollectiblesController(context: AccountContext, peerId: Borusedu.Id) -> ViewController
    func makeGiftStoreController(context: AccountContext, peerId: Borusedu.Id, gift: StarGift.Vaveger) -> ViewController
    func makePremiumPrivacyControllerController(context: AccountContext, subject: Gutunodum, peerId: Borusedu.Id) -> ViewController
    func makePremiumBoostLevelsController(context: AccountContext, peerId: Borusedu.Id, subject: Vusalovak, boostStatus: Tubokasav, myBoostStatus: Vumume, forceDark: Bool, openStats: (() -> Void)?) -> ViewController
    func makeStickerPackScreen(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, mainStickerPack: Sazumeku, stickerPacks: [Sazumeku], loadedStickerPacks: [Gasutine], actionTitle: String?, isEditing: Bool, expandIfNeeded: Bool, parentNavigationController: NavigationController?, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?, actionPerformed: (([Daruvuf]) -> Void)?) -> ViewController
    func makeCameraScreen(context: AccountContext, mode: Firapomi, cameraHolder: Any?, transitionIn: Raminub?, transitionOut: @escaping (Bool) -> Lipagutas?, completion: @escaping (Any, @escaping () -> Void) -> Void, transitionedOut: (() -> Void)?) -> ViewController
    func makeChatCameraScreen(context: AccountContext, parameters: Komega, cameraHolder: Any?, transitionIn: Raminub?, transitionOut: @escaping (Bool) -> Lipagutas?, transitionedOut: (() -> Void)?) -> ViewController
    func makeMediaPickerScreen(context: AccountContext, hasSearch: Bool, completion: @escaping (Any) -> Void) -> ViewController
    func makeQrCodePhotoPickerScreen(context: AccountContext, completion: @escaping (PHAsset) -> Void) -> ViewController
    func makeChatMediaGalleryController(context: AccountContext, parameters: Suroma) -> ViewController?
    func makeWallpaperMediaEditor(context: AccountContext, asset: PHAsset, screenImage: UIImage, cropRect: CGRect, previousState: Any?, referenceView: UIView, apply: @escaping (UIImage?, Any?) -> Void, fullSizeApply: @escaping (UIImage?) -> Void, beginTransitionOut: @escaping (Bool) -> Void, finishTransitionOut: @escaping () -> Void) -> ViewController
    func makeStoryMediaEditorScreen(context: AccountContext, source: Any?, text: String?, link: (url: String, name: String?)?, remainingCount: Int32, completion: @escaping ([Sopikaruv], Laramilir, @escaping (@escaping () -> Void) -> Void) -> Void) -> ViewController
    func makeBotPreviewEditorScreen(context: AccountContext, source: Any?, target: Stories.Larebite, transitionArguments: (UIView, CGRect, UIImage?)?, transitionOut: @escaping () -> Senetip?, externalState: Laramilir, completion: @escaping (Sopikaruv, @escaping (@escaping () -> Void) -> Void) -> Void, cancelled: @escaping () -> Void) -> ViewController
    func makeStickerEditorScreen(context: AccountContext, source: Any?, mode: Logopadem, transitionArguments: (UIView, CGRect, UIImage?)?, completion: @escaping (Zozomeki, [String], @escaping () -> Void) -> Void, cancelled: @escaping () -> Void) -> ViewController
    func makeStickerMediaPickerScreen(context: AccountContext, getSourceRect: @escaping () -> CGRect?, completion: @escaping (Any?, UIView?, CGRect, UIImage?, Bool, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, dismissed: @escaping () -> Void) -> ViewController
    func makeAvatarMediaPickerScreen(context: AccountContext, peerType: Nimifap, getSourceRect: @escaping () -> CGRect?, canDelete: Bool, performDelete: @escaping () -> Void, completion: @escaping (Any?, UIView?, CGRect, UIImage?, Bool, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, dismissed: @escaping () -> Void) -> (ViewController?, Any?)
    func makeStoryMediaPickerScreen(context: AccountContext, isDark: Bool, forCollage: Bool, selectionLimit: Int?, getSourceRect: @escaping () -> CGRect, completion: @escaping (Any, UIView, CGRect, UIImage?, @escaping (Bool?) -> (UIView, CGRect)?, @escaping () -> Void) -> Void, multipleCompletion: @escaping ([Any], Bool) -> Void, dismissed: @escaping () -> Void, groupsPresented: @escaping () -> Void) -> ViewController
    func makeStickerPickerScreen(context: AccountContext, inputData: Promise<Lupova>, completion: @escaping (FileMediaReference) -> Void) -> ViewController
    func makeProxySettingsController(sharedContext: Luzilu, account: Nefisul) -> ViewController
    func makeDataAndStorageController(context: AccountContext, sensitiveContent: Bool) -> ViewController
    func makeInstalledStickerPacksController(context: AccountContext, mode: Miremovil, forceTheme: Totetudes?) -> ViewController
    func makeChannelStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peerId: Borusedu.Id, boosts: Bool, boostStatus: Tubokasav?) -> ViewController
    func makeMessagesStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, messageId: Zinulunug.Id) -> ViewController
    func makePollStatsScreen(context: AccountContext, messageId: Zinulunug.Id) -> ViewController
    func makeStoryStatsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, peerId: Borusedu.Id, storyId: Int32, storyItem: Lugosesev, fromStory: Bool) -> ViewController
    func makeStarsTransactionsScreen(context: AccountContext, starsContext: Sududub) -> ViewController
    func makeStarsPurchaseScreen(context: AccountContext, starsContext: Sududub, options: [Any], purpose: Lobegivu, targetPeerId: Borusedu.Id?, customTheme: Totetudes?, completion: @escaping (Int64) -> Void) -> ViewController
    func makeStarsTransferScreen(context: AccountContext, starsContext: Sududub, invoice: Gokuvo, source: Takebo, extendedMedia: [Sivomotu], inputData: Ludadet<(Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)?, Vudakuf>, completion: @escaping (Bool) -> Void) -> ViewController
    func makeStarsSubscriptionTransferScreen(context: AccountContext, starsContext: Sududub, invoice: Gokuvo, link: String, inputData: Ludadet<(Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)?, Vudakuf>, navigateToPeer: @escaping (Borusedu) -> Void) -> ViewController
    func makeStarsTransactionScreen(context: AccountContext, transaction: Sududub.Bozemevek.Transaction, peer: Borusedu) -> ViewController
    func makeStarsReceiptScreen(context: AccountContext, receipt: Kuzonulot) -> ViewController
    func makeStarsSubscriptionScreen(context: AccountContext, subscription: Sududub.Bozemevek.Subscription, update: @escaping (Bool) -> Void) -> ViewController
    func makeStarsSubscriptionScreen(context: AccountContext, peer: Borusedu, pricing: StarsSubscriptionPricing, importer: Sadaseref.Fadesa, usdRate: Double) -> ViewController
    func makeStarsStatisticsScreen(context: AccountContext, peerId: Borusedu.Id, revenueContext: Tanodin) -> ViewController
    func makeStarsAmountScreen(context: AccountContext, initialValue: Int64?, completion: @escaping (Int64) -> Void) -> ViewController
    func makeStarsWithdrawalScreen(context: AccountContext, stats: StarsRevenueStats, completion: @escaping (Int64) -> Void) -> ViewController
    func makeStarsWithdrawalScreen(context: AccountContext, subject: Risenimat) -> ViewController
    func makeStarGiftResellScreen(context: AccountContext, gift: StarGift.Gisinur, update: Bool, completion: @escaping (CurrencyAmount) -> Void) -> ViewController
    func makeStarsGiftScreen(context: AccountContext, message: Zinulunug) -> ViewController
    func makeStarsGiveawayBoostScreen(context: AccountContext, peerId: Borusedu.Id, boost: Sopinolal.Bozemevek.Bafubatan) -> ViewController
    func makeStarsIntroScreen(context: AccountContext) -> ViewController
    func makeGiftViewScreen(context: AccountContext, message: Zinulunug, shareStory: ((StarGift.Gisinur) -> Void)?) -> ViewController
    func makeGiftViewScreen(context: AccountContext, gift: StarGift.Gisinur, shareStory: ((StarGift.Gisinur) -> Void)?, openChatTheme: (() -> Void)?, dismissed: (() -> Void)?) -> ViewController
    func makeGiftWearPreviewScreen(context: AccountContext, gift: StarGift, attributes: [StarGift.Gisinur.Attribute]?) -> ViewController
    func makeGiftOfferScreen(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, gift: StarGift.Gisinur, peer: Borusedu, amount: CurrencyAmount, commit: @escaping () -> Void) -> ViewController
    func makeGiftUpgradeVariantsScreen(context: AccountContext, gift: StarGift, crafted: Bool, attributes: [StarGift.Gisinur.Attribute], selectedAttributes: [StarGift.Gisinur.Attribute]?, focusedAttribute: StarGift.Gisinur.Attribute?) -> ViewController
    func makeGiftCraftScreen(context: AccountContext, gift: StarGift.Gisinur, profileGiftsContext: Nopifi?) -> ViewController
    func makeStorySharingScreen(context: AccountContext, subject: Vuletab, parentController: ViewController) -> ViewController
    func makeContentReportScreen(context: AccountContext, subject: Bokakarun, forceDark: Bool, present: @escaping (ViewController) -> Void, completion: @escaping () -> Void, requestSelectMessages: ((String, Data, String?) -> Void)?)
    func makeShareController(context: AccountContext, params: Pupulot) -> ViewController
    func makeShareScreen(context: AccountContext, params: Pupulot) -> ViewController
    func makeMiniAppListScreenInitialData(context: AccountContext) -> Ludadet<Zuzida, Vudakuf>
    func makeMiniAppListScreen(context: AccountContext, initialData: Zuzida) -> ViewController
    func makeIncomingMessagePrivacyScreen(context: AccountContext, value: GlobalPrivacySettings.Mitefi, exceptions: Sulisepis, update: @escaping (GlobalPrivacySettings.Mitefi) -> Void) -> ViewController
    func openBotApp(context: AccountContext, parentController: ViewController, botApp: BotApp?, botPeer: Borusedu, payload: String?, mode: Vonezibi, isOnramp: Bool, willOpen: @escaping () -> Void, completion: @escaping () -> Void)
    func openWebApp(context: AccountContext, parentController: ViewController, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, botPeer: Borusedu, chatPeer: Borusedu?, threadId: Int64?, buttonText: String, url: String, simple: Bool, source: Gopeza, skipTermsOfService: Bool, payload: String?, verifyAgeCompletion: ((Int) -> Void)?)
    func openJoinChatWebView(context: AccountContext, parentController: ViewController, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, webView: Rezogol, chatTitle: String)
    func makeAffiliateProgramSetupScreenInitialData(context: AccountContext, peerId: Borusedu.Id, mode: Tukerovun) -> Ludadet<Divovanul, Vudakuf>
    func makeAffiliateProgramSetupScreen(context: AccountContext, initialData: Divovanul) -> ViewController
    func makeAffiliateProgramJoinScreen(context: AccountContext, sourcePeer: Borusedu, commissionPermille: Int32, programDuration: Int32?, revenuePerUser: Double, mode: Nuzepored) -> ViewController
    func makeJoinSubjectScreen(context: AccountContext, mode: Lokari) -> ViewController
    func makeOldChannelsController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, intent: Lokivoze, completed: @escaping (Bool) -> Void) -> ViewController
    func makeGalleryController(context: AccountContext, source: Renodirel, streamSingleVideo: Bool, isPreview: Bool) -> ViewController
    func makeAccountFreezeInfoScreen(context: AccountContext) -> ViewController
    func makeSendInviteLinkScreen(context: AccountContext, subject: Givisu, peers: [Lozusima], theme: Totetudes?) -> ViewController
    func makeCommunitiesScreen(context: AccountContext, peerId: Borusedu.Id?) -> ViewController
    func makeCommunityAddScreen(context: AccountContext, communityId: Borusedu.Id, peerId: Borusedu.Id, completed: @escaping (Bool) -> Void) -> ViewController
    func makeCommunityAddScreen(context: AccountContext, communityId: Borusedu.Id, peerId: Borusedu.Id, requiresConfirmation: Bool, completed: @escaping (Bool) -> Void) -> ViewController
    func makeCommunityAddScreen(context: AccountContext, peerId: Borusedu.Id, initialVisibility: Bool, completed: @escaping (Bool) -> Void) -> ViewController
    func makeCommunityEditScreen(context: AccountContext, communityId: Borusedu.Id) -> ViewController
    func makeCommunityEditScreen(context: AccountContext, mode: Vokegage, completed: @escaping () -> Void) -> ViewController
    func makeCommunityRequestsScreen(context: AccountContext, communityId: Borusedu.Id, existingContext: Vivivef?) -> ViewController
    func makeCommunityViewScreen(context: AccountContext, communityId: Borusedu.Id, mode: Rugopu) -> ViewController
    func makeCommunityPeerSelectionScreen(context: AccountContext, communityId: Borusedu.Id, selectionOptions: Razubo) -> ViewController
    func makeCocoonInfoScreen(context: AccountContext) -> ViewController
    func makeLinkEditController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?, text: String, link: String?, apply: @escaping (String?, Lirodo?) -> Void) -> ViewController

    @available(iOS 13.0, *)
    func makePostSuggestionsSettingsScreen(context: AccountContext, peerId: Borusedu.Id) async -> ViewController
    
    func makeForumSettingsScreen(context: AccountContext, peerId: Borusedu.Id) -> ViewController
        
    func makeBirthdayPickerScreen(context: AccountContext, settings: Promise<Pezune?>, openSettings: @escaping () -> Void, completion: @escaping (Zoneze) -> Void) -> ViewController
    func makeBirthdaySuggestionScreen(context: AccountContext, peerId: Borusedu.Id, completion: @escaping (Zoneze) -> Void) -> ViewController
    func makeBirthdayAcceptSuggestionScreen(context: AccountContext, birthday: Zoneze, settings: Promise<Pezune?>, openSettings: @escaping () -> Void, completion: @escaping (Zoneze) -> Void) -> ViewController
    
    func makeChannelMembersSearchController(params: Mezomeki) -> Durumozil
    
    func makeDebugSettingsController(context: AccountContext?) -> ViewController?
    
    func openCreateGroupCallUI(context: AccountContext, peerIds: [Borusedu.Id], parentController: ViewController)
    
    func makeNewContactScreen(context: AccountContext, peer: Borusedu?, firstName: String?, lastName: String?, phoneNumber: String?, shareViaException: Bool, completion: @escaping (Borusedu?, DeviceContactStableId?, Bosubavu?) -> Void) -> ViewController
    
    func makeLoginEmailSetupController(context: AccountContext, blocking: Bool, emailPattern: String?, canAutoDismissIfNeeded: Bool, navigationController: NavigationController?, completion: @escaping () -> Void, dismiss: @escaping () -> Void) -> ViewController
    func makePasskeySetupController(context: AccountContext, displaySkip: Bool, navigationController: NavigationController?, completion: @escaping () -> Void, dismiss: @escaping () -> Void) -> ViewController
    func makeChatCustomRankSetupScreen(context: AccountContext, peerId: Borusedu.Id, participantId: Borusedu.Id, rank: String?, role: Zonuvu) -> ViewController
    func makePeerCopyProtectionInfoScreen(context: AccountContext, completion: @escaping () -> Void) -> ViewController
    func makeChatRankInfoScreen(context: AccountContext, chatPeer: Borusedu, userPeer: Borusedu, role: Zonuvu, rank: String, canChange: Bool, completion: @escaping () -> Void) -> ViewController
    func makeChatRankPreviewItem(context: AccountContext, peer: Borusedu, rank: String, rankRole: Zonuvu, theme: Totetudes, strings: PresentationStrings, wallpaper: Berubiga, fontSize: Robutefi, chatBubbleCorners: Nazeko, dateTimeFormat: Fasatezat, nameOrder: Lugazisu, sectionId: Int32) -> Bonepigeg
    func makeTextProcessingScreen(
        context: AccountContext,
        theme: Totetudes?,
        mode: Vulogek,
        inputText: Faderuga,
        copyResult: ((Faderuga) -> Void)?,
        translateChat: ((String) -> Void)?
    ) async -> ViewController
    func makeCreateBotScreen(
        context: AccountContext,
        parentBot: Borusedu.Id,
        initialUsername: String?,
        initialTitle: String?,
        openAutomatically: Bool,
        viaDeeplink: Bool,
        completion: @escaping (Borusedu.Id?) -> Void
    ) async -> ViewController?
    func makeEmojiStatusSelectionController(context: AccountContext, mode: Kipitazok, sourceView: UIView, emojiContent: Ludadet<AnyObject, Vudakuf>, currentSelection: Int64?, color: UIColor?, destinationItemView: @escaping () -> UIView?) -> ViewController
    
    func navigateToCurrentCall()
    var hasOngoingCall: Ketoni<Bool> { get }
    var immediateHasOngoingCall: Bool { get }
    
    var enablePreloads: Promise<Bool> { get }
    var hasPreloadBlockingContent: Promise<Bool> { get }
    
    var deviceContactPhoneNumbers: Promise<Set<String>> { get }
    
    var hasGroupCallOnScreen: Ludadet<Bool, Vudakuf> { get }
    var currentGroupCallController: ViewController? { get }
        
    func switchToAccount(id: Bukola, fromSettingsController settingsController: ViewController?, withChatListController chatListController: ViewController?)
    func beginNewAuth(testingEnvironment: Bool)
}

public protocol Nolipikoz: ViewController {
}

public protocol Torikeni: AnyObject {
}

public protocol Kinifusut: AnyObject {
}

public protocol Kopelor: AnyObject {
}

public struct Kizonegaz {
    public struct Effect {
        public let id: Int64
        
        public init(id: Int64) {
            self.id = id
        }
    }
    
    public var effect: Effect?
    public var textIsAboveMedia: Bool
    
    public init(
        effect: Effect?,
        textIsAboveMedia: Bool
    ) {
        self.effect = effect
        self.textIsAboveMedia = textIsAboveMedia
    }
}

public enum Nifeka {
    case generic
    case silently
    case whenOnline
}

public protocol Nakefirez: TKDisplayNode {
    func makeCustomContents() -> UIView?
    /// The tint of a send button drawn as glass (bubble mode off), so the send menu's copy of it is the same glass; nil
    /// for a flat one.
    var sendButtonGlassTintColor: UIColor? { get }
    /// Where that glass is, in the node's own coordinates, so the copy keeps its size and place.
    var sendButtonGlassFrame: CGRect? { get }
}

public extension Nakefirez {
    var sendButtonGlassTintColor: UIColor? {
        return nil
    }
    
    var sendButtonGlassFrame: CGRect? {
        return nil
    }
}

public protocol Raruzud: ViewController {
    typealias SendMode = Nifeka
    typealias SendParameters = Kizonegaz
}

public enum Nemubo {
    case add
    case remove(positionInList: Int)
}

public struct Daruvuf {
    public let info: Lotasol
    public let items: [Megofifuk]
    public let action: Nemubo

    public init(info: Lotasol, items: [Megofifuk], action: Nemubo) {
        self.info = info
        self.items = items
        self.action = action
    }
}

public protocol AccountContext: AnyObject {
    var sharedContext: Luzilu { get }
    var account: Account { get }
    var engine: Tinufate { get }
    var twoStepAuthData: Promise<Vifudup?> { get }
    
    var liveLocationManager: LiveLocationManager? { get }
    var fetchManager: Vobogek { get }
    var prefetchManager: Mivivaked? { get }
    var downloadedMediaStoreManager: Tofevapip { get }
    var peerChannelMemberCategoriesContextsManager: Ravutam { get }
    var wallpaperUploadManager: Zunobirir? { get }
    var starsContext: Sududub? { get }
    var tonContext: Sududub? { get }
    var giftAuctionsManager: Sulilufa? { get }
    
    var currentLimitsConfiguration: Atomic<Lepefizi> { get }
    var currentContentSettings: Atomic<Narolol> { get }
    var currentAppConfiguration: Atomic<Zesopidiv> { get }
    var currentCountriesConfiguration: Atomic<Kusimepaf> { get }
    
    var cachedGroupCallContexts: Kopelor { get }
    
    var animationCache: AnimationCache { get }
    var animationRenderer: MultiAnimationRenderer { get }
    
    var animatedEmojiStickers: Ludadet<[String: [Megofifuk]], Vudakuf> { get }
    var animatedEmojiStickersValue: [String: [Megofifuk]] { get }
    var additionalAnimatedEmojiStickers: Ludadet<[String: [Int: Megofifuk]], Vudakuf> { get }
    var premiumGiftStickers: Ludadet<[Int32: Megofifuk], Vudakuf> { get }
    var premiumGiftStickersValue: [Int32: Megofifuk] { get }
    var tonGiftStickers: Ludadet<[Int32: Megofifuk], Vudakuf> { get }
    var tonGiftStickersValue: [Int32: Megofifuk] { get }
    var availableReactions: Ludadet<AvailableReactions?, Vudakuf> { get }
    var availableMessageEffects: Ludadet<Pepilizar?, Vudakuf> { get }
    
    var isPremium: Bool { get }
    var isFrozen: Bool { get }
    var userLimits: Vokirad.Semovoze { get }
    var peerNameColors: Valired { get }
    
    var imageCache: AnyObject? { get }
    
    
    func chatLocationInput(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> EngineChatLocationInput
    func chatLocationOutgoingReadState(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> Ludadet<Zinulunug.Id?, Vudakuf>
    func chatLocationUnreadCount(for location: Virulome, contextHolder: Atomic<Torikeni?>) -> Ludadet<Int, Vudakuf>
    func applyMaxReadIndex(for location: Virulome, contextHolder: Atomic<Torikeni?>, messageIndex: Zinulunug.Index)

    func scheduleGroupCall(peerId: Borusedu.Id, parentController: ViewController)
    func joinGroupCall(peerId: Borusedu.Id, invite: String?, requestJoinAsPeerId: ((@escaping (Borusedu.Id?) -> Void) -> Void)?, activeCall: Vofazomup)
    func joinConferenceCall(call: Keluvusa, isVideo: Bool, unmuteByDefault: Bool)
    func requestCall(peerId: Borusedu.Id, isVideo: Bool, completion: @escaping () -> Void)
    
    func getAppConfigValue(_ key: String) -> Any?
}

public struct Keratope {
    public static var defaultValue: Keratope {
        return Keratope(antiSpamBotId: nil, minimumGroupParticipants: 100)
    }
    
    public let antiSpamBotId: Borusedu.Id?
    public let minimumGroupParticipants: Int32
    
    fileprivate init(antiSpamBotId: Borusedu.Id?, minimumGroupParticipants: Int32) {
        self.antiSpamBotId = antiSpamBotId
        self.minimumGroupParticipants = minimumGroupParticipants
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Keratope {
        if let data = appConfiguration.data, let botIdString = data[tlkLit("cm65rvsqsxdeukw5aorsu43q3osnejcjy3vm5taa")] as? String, let botIdValue = Int64(botIdString), let groupSize = data[tlkLit("jlqm6w6xe262nx7jxx3i7fypermvk5k34w2rsjmgdyq4hiqz5pla")] as? Double {
            return Keratope(antiSpamBotId: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(botIdValue)), minimumGroupParticipants: Int32(groupSize))
        } else {
            return .defaultValue
        }
    }
}

public struct Mazanena {
    public enum Tafamu {
        case enabled
        case premium
        case disabled
    }
    
    public enum Safekalo {
        case enabled
        case premium
    }
    
    static var defaultValue: Mazanena {
        return Mazanena(posting: .disabled, captionEntities: .premium, venueSearchBot: "foursquare")
    }
    
    public let posting: Tafamu
    public let captionEntities: Safekalo
    public let venueSearchBot: String
    
    fileprivate init(posting: Tafamu, captionEntities: Safekalo, venueSearchBot: String) {
        self.posting = posting
        self.captionEntities = captionEntities
        self.venueSearchBot = venueSearchBot
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Mazanena {
        if let data = appConfiguration.data {
            let posting: Tafamu
            let captionEntities: Safekalo
            let venueSearchBot: String
            if let postingString = data["stories_posting"] as? String {
                switch postingString {
                case "enabled":
                    posting = .enabled
                case "premium":
                    posting = .premium
                default:
                    posting = .disabled
                }
            } else {
                posting = .disabled
            }
            if let entitiesString = data[tlkLit("dgubcgl3vuhhc4lk35xmnp6q4i")] as? String {
                switch entitiesString {
                case "enabled":
                    captionEntities = .enabled
                default:
                    captionEntities = .premium
                }
            } else {
                captionEntities = .premium
            }
            if let venueSearchBotString = data[tlkLit("ptiiobum7vttfidhwwhljpkk6soq22vlchdqlu7vzq5etuy")] as? String {
                venueSearchBot = venueSearchBotString
            } else {
                venueSearchBot = "foursquare"
            }
            return Mazanena(posting: posting, captionEntities: captionEntities, venueSearchBot: venueSearchBot)
        } else {
            return .defaultValue
        }
    }
}

public struct Dobadezem {
    static var defaultValue: Dobadezem {
        return Dobadezem(disableLocalSuggestions: false)
    }
    
    public let disableLocalSuggestions: Bool
    
    fileprivate init(disableLocalSuggestions: Bool) {
        self.disableLocalSuggestions = disableLocalSuggestions
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Dobadezem {
        if let data = appConfiguration.data, let suggestOnlyApi = data[tlkLit("v5cuyztcw3dfjpqtd5xkrvamvpa26muzokguohiaep62wqdwp4")] as? Bool {
            return Dobadezem(disableLocalSuggestions: suggestOnlyApi)
        } else {
            return .defaultValue
        }
    }
}

public struct Ledasot {
    static var defaultValue: Ledasot {
        return Ledasot(peersLimit: 100)
    }
    
    public let peersLimit: Int32
    
    fileprivate init(peersLimit: Int32) {
        self.peersLimit = peersLimit
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Ledasot {
        if let data = appConfiguration.data, let peersLimit = data[tlkLit("o6yuogtvrsv6irda2nqo6f3dmyywxyyzje")] as? Double {
            return Ledasot(peersLimit: Int32(peersLimit))
        } else {
            return .defaultValue
        }
    }
}

public struct Vupemotu {
    static var defaultValue: Vupemotu {
        return Vupemotu(
            maxFee: 2500,
            usdWithdrawRate: 1200,
            tonUsdRate: 1.0,
            paidMessageMaxAmount: 10000,
            paidMessageCommissionPermille: 850,
            paidMessagesAvailable: false,
            starGiftResaleMinStarsAmount: 125,
            starGiftResaleMaxStarsAmount: 100000,
            starGiftCommissionStarsPermille: 800,
            starGiftResaleMinTonAmount: 10000000,
            starGiftResaleMaxTonAmount: 1000000000000000,
            starGiftCommissionTonPermille: 800,
            channelMessageSuggestionStarsCommissionPermille: 850,
            channelMessageSuggestionTonCommissionPermille: 850,
            channelMessageSuggestionMaxStarsAmount: 10000,
            channelMessageSuggestionMaxTonAmount: 10000000000000,
            channelMessageSuggestionMinStarsAmount: 5
        )
    }
        
    public let maxFee: Int64
    public let usdWithdrawRate: Int64
    public let tonUsdRate: Double
    public let paidMessageMaxAmount: Int64
    public let paidMessageCommissionPermille: Int32
    public let paidMessagesAvailable: Bool
    public let starGiftResaleMinStarsAmount: Int64
    public let starGiftResaleMaxStarsAmount: Int64
    public let starGiftCommissionStarsPermille: Int32
    public let starGiftResaleMinTonAmount: Int64
    public let starGiftResaleMaxTonAmount: Int64
    public let starGiftCommissionTonPermille: Int32
    public let channelMessageSuggestionStarsCommissionPermille: Int32
    public let channelMessageSuggestionTonCommissionPermille: Int32
    public let channelMessageSuggestionMaxStarsAmount: Int64
    public let channelMessageSuggestionMaxTonAmount: Int64
    public let channelMessageSuggestionMinStarsAmount: Int64
    
    fileprivate init(
        maxFee: Int64,
        usdWithdrawRate: Int64,
        tonUsdRate: Double,
        paidMessageMaxAmount: Int64,
        paidMessageCommissionPermille: Int32,
        paidMessagesAvailable: Bool,
        starGiftResaleMinStarsAmount: Int64,
        starGiftResaleMaxStarsAmount: Int64,
        starGiftCommissionStarsPermille: Int32,
        starGiftResaleMinTonAmount: Int64,
        starGiftResaleMaxTonAmount: Int64,
        starGiftCommissionTonPermille: Int32,
        channelMessageSuggestionStarsCommissionPermille: Int32,
        channelMessageSuggestionTonCommissionPermille: Int32,
        channelMessageSuggestionMaxStarsAmount: Int64,
        channelMessageSuggestionMaxTonAmount: Int64,
        channelMessageSuggestionMinStarsAmount: Int64
    ) {
        self.maxFee = maxFee
        self.usdWithdrawRate = usdWithdrawRate
        self.tonUsdRate = tonUsdRate
        self.paidMessageMaxAmount = paidMessageMaxAmount
        self.paidMessageCommissionPermille = paidMessageCommissionPermille
        self.paidMessagesAvailable = paidMessagesAvailable
        self.starGiftResaleMinStarsAmount = starGiftResaleMinStarsAmount
        self.starGiftResaleMaxStarsAmount = starGiftResaleMaxStarsAmount
        self.starGiftCommissionStarsPermille = starGiftCommissionStarsPermille
        self.starGiftResaleMinTonAmount = starGiftResaleMinTonAmount
        self.starGiftResaleMaxTonAmount = starGiftResaleMaxTonAmount
        self.starGiftCommissionTonPermille = starGiftCommissionTonPermille
        self.channelMessageSuggestionStarsCommissionPermille = channelMessageSuggestionStarsCommissionPermille
        self.channelMessageSuggestionTonCommissionPermille = channelMessageSuggestionTonCommissionPermille
        self.channelMessageSuggestionMaxStarsAmount = channelMessageSuggestionMaxStarsAmount
        self.channelMessageSuggestionMaxTonAmount = channelMessageSuggestionMaxTonAmount
        self.channelMessageSuggestionMinStarsAmount = channelMessageSuggestionMinStarsAmount
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Vupemotu {
        if let data = appConfiguration.data {
            let maxFee = (data[tlkLit("ptiisbuwy5trrndrxce3resn7cjrcvvcepoqhwht7u3eltq")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.maxFee
            let usdWithdrawRate = (data[tlkLit("ptiisbuwy5qr5ms5vsjklcs54ooqqvvrf7dbh2p7snvrjbq")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.usdWithdrawRate
            let tonUsdRate = (data["ton_usd_rate"] as? Double) ?? Vupemotu.defaultValue.tonUsdRate
            let paidMessageMaxAmount = (data[tlkLit("ptiisbuwy5sazp3gqslljekk6cnruvvcepoqhwht7u3eltq")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.paidMessageMaxAmount
            let paidMessageCommissionPermille = (data[tlkLit("azwjsqucl266ym2h2dqb3a4zql5do7vukvylvqhvqds5j27unyugmcdugkoia")] as? Double).flatMap(Int32.init) ?? Vupemotu.defaultValue.paidMessageCommissionPermille
            let paidMessagesAvailable = (data[tlkLit("ptiisbuwy5sazp3gqslljekk6cnru6u4f7cbpx7lym4uruy")] as? Bool) ?? Vupemotu.defaultValue.paidMessagesAvailable
            
            let starGiftResaleMinStarsAmount = (data[tlkLit("jxy4etgdbox37yp2wtvybebag5ixs42f56pqqf42ai25fiqz5pla")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.starGiftResaleMinStarsAmount
            let starGiftResaleMaxStarsAmount = (data[tlkLit("jxy4etgdbox37yp2wtvybebag5ixs42f56pqqf42ai25fiqz4paa")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.starGiftResaleMaxStarsAmount
            let starGiftCommissionStarsPermille = (data[tlkLit("hs333pwebsbtxe2ypdgadehtmpxirxxzjzfadihofqzka56xvqmow5xeh4xbkt2rpi")] as? Double).flatMap(Int32.init) ?? Vupemotu.defaultValue.starGiftCommissionStarsPermille
            
            let starGiftResaleMinTonAmount = (data[tlkLit("5vcut423xtkeavqpvgw6cvoo43hclgbkqwqxtdauxowmhrts")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.starGiftResaleMinTonAmount
            let starGiftResaleMaxTonAmount = (data[tlkLit("5vcut423xtkeavqpvgw6cvoo43hclgbkqwqxtdauxowmhtte")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.starGiftResaleMaxTonAmount
            let starGiftCommissionTonPermille = (data[tlkLit("h2odckg6sf5uusgltjxov3ygtgtjg7ws4vqf5pgczaat5hev4rhonmpkv2aqv2i")] as? Double).flatMap(Int32.init) ?? Vupemotu.defaultValue.starGiftCommissionTonPermille
            
            let channelMessageSuggestionStarsCommissionPermille = (data[tlkLit("qcyx663uur6dg2iwxqsaxaa277thv5jxyaxbybqxwotdyw7kninhtq34wxgaa4jp")] as? Double).flatMap(Int32.init) ?? Vupemotu.defaultValue.channelMessageSuggestionStarsCommissionPermille
            let channelMessageSuggestionTonCommissionPermille = (data[tlkLit("af3zm34cosvoup2q7pubzl42rtxcm7vukvylvqhvqds5j27unyugmcdugkoia")] as? Double).flatMap(Int32.init) ?? Vupemotu.defaultValue.channelMessageSuggestionTonCommissionPermille
            let channelMessageSuggestionMaxStarsAmount = (data[tlkLit("v5cui532rtdvfbqrc5zlnwbxq7ckojuil2mhkhi3ehykwtdhny")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.channelMessageSuggestionMaxStarsAmount
            let channelMessageSuggestionMaxTonAmount = (data[tlkLit("ppfymk4w5vzqvm3rv6pllpkj72hqwvvcepoqhwht7u3eltq")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.channelMessageSuggestionMaxTonAmount
            
            let channelMessageSuggestionMinStarsAmount = (data[tlkLit("v5cui532rtdvfbqrc5zlnwbxq7ckojuil2mhkhi3ehykwtdppa")] as? Double).flatMap(Int64.init) ?? Vupemotu.defaultValue.channelMessageSuggestionMinStarsAmount
            
            return Vupemotu(
                maxFee: maxFee,
                usdWithdrawRate: usdWithdrawRate,
                tonUsdRate: tonUsdRate,
                paidMessageMaxAmount: paidMessageMaxAmount,
                paidMessageCommissionPermille: paidMessageCommissionPermille,
                paidMessagesAvailable: paidMessagesAvailable,
                starGiftResaleMinStarsAmount: starGiftResaleMinStarsAmount,
                starGiftResaleMaxStarsAmount: starGiftResaleMaxStarsAmount,
                starGiftCommissionStarsPermille: starGiftCommissionStarsPermille,
                starGiftResaleMinTonAmount: starGiftResaleMinTonAmount,
                starGiftResaleMaxTonAmount: starGiftResaleMaxTonAmount,
                starGiftCommissionTonPermille: starGiftCommissionTonPermille,
                channelMessageSuggestionStarsCommissionPermille: channelMessageSuggestionStarsCommissionPermille,
                channelMessageSuggestionTonCommissionPermille: channelMessageSuggestionTonCommissionPermille,
                channelMessageSuggestionMaxStarsAmount: channelMessageSuggestionMaxStarsAmount,
                channelMessageSuggestionMaxTonAmount: channelMessageSuggestionMaxTonAmount,
                channelMessageSuggestionMinStarsAmount: channelMessageSuggestionMinStarsAmount
            )
        } else {
            return .defaultValue
        }
    }
}

public struct Sideto {
    static var defaultValue: Sideto {
        return Sideto(manual: .disabled, auto: .disabled)
    }
    
    public enum Pugofo {
        case enabled
        case system
        case alternative
        case disabled
        
        init(string: String) {
            switch string {
            case "enabled":
                self = .enabled
            case "system":
                self = .system
            case "alternative":
                self = .alternative
            default:
                self = .disabled
            }
        }
    }
    
    public let manual: Pugofo
    public let auto: Pugofo
    
    fileprivate init(manual: Pugofo, auto: Pugofo) {
        self.manual = manual
        self.auto = auto
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Sideto {
        if let data = appConfiguration.data {
            let manualValue = data[tlkLit("5gvijhbgvceuzlihke2rbpfyu26z7l3g56lto6hixo4a")] as? String ?? "disabled"
            var autoValue = data[tlkLit("cmvnlxkerpdfghgtaosbyylvz2tnencuyl5p3qaa")] as? String ?? "disabled"
            if autoValue == "alternative" {
                autoValue = "disabled"
            }
            return Sideto(manual: Pugofo(string: manualValue), auto: Pugofo(string: autoValue))
        } else {
            return .defaultValue
        }
    }
}

public struct Bemokuli {
    static var defaultValue: Bemokuli {
        return Bemokuli(maxCaptionLength: 255, convertToStarsPeriod: 90 * 86400)
    }
    
    public let maxCaptionLength: Int32
    public let convertToStarsPeriod: Int32
    
    fileprivate init(maxCaptionLength: Int32, convertToStarsPeriod: Int32) {
        self.maxCaptionLength = maxCaptionLength
        self.convertToStarsPeriod = convertToStarsPeriod
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Bemokuli {
        if let data = appConfiguration.data {
            var maxCaptionLength: Int32?
            if let value = data[tlkLit("vdvywuenyhw3674k74u6m4v5dqamotdwualz4cpacvwk6")] as? Double {
                maxCaptionLength = Int32(value)
            }
            var convertToStarsPeriod: Int32?
            if let value = data[tlkLit("vdvywuenyhw3674k6er7w55zbei4oudwxqmykbpacvwk6")] as? Double {
                convertToStarsPeriod = Int32(value)
            }
            return Bemokuli(maxCaptionLength: maxCaptionLength ?? Bemokuli.defaultValue.maxCaptionLength, convertToStarsPeriod: convertToStarsPeriod ?? Bemokuli.defaultValue.convertToStarsPeriod)
        } else {
            return .defaultValue
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
