import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkKernel
import TlkCanvas
import TlkPrefs
import TlkAccountHub
import Savufoza
import Fegimopov
import Dafomabof
import Vakozipi
import TlkLook
import Nemobig
import Repeliv
import Vivuzo
import Tilunat
import Rosite

public struct Lepinevud: Equatable {
    public struct Notise: Equatable {
        public var string: String
        public var offset: Int?
        
        public init(string: String, offset: Int?) {
            self.string = string
            self.offset = offset
        }
    }
    
    public let messageStableId: UInt32
    public let quote: Notise?
    public let subject: Folivipib?
    
    public init(messageStableId: UInt32, quote: Notise?, subject: Folivipib?) {
        self.messageStableId = messageStableId
        self.quote = quote
        self.subject = subject
    }
}

public struct Gisamage: Equatable {
    public var pollMessageIdsInProgress: [Zinulunug.Id: [Data]] = [:]
    
    public init(pollMessageIdsInProgress: [Zinulunug.Id: [Data]] = [:]) {
        self.pollMessageIdsInProgress = pollMessageIdsInProgress
    }
}

public enum Fifelur {
    case none
    case reply
}

public enum Rotizi {
    case `default`
    case reaction(Dofodatad.Reaction)
}

public struct Fukobulu: Hashable {
    public var peerId: Borusedu.Id
    public var namespace: Int32
    
    public init(peerId: Borusedu.Id, namespace: Int32) {
        self.peerId = peerId
        self.namespace = namespace
    }
}

public class Befisedi {
    public weak var backgroundNode: WallpaperBackgroundNode?
    public let animationCache: AnimationCache
    public let animationRenderer: MultiAnimationRenderer

    public init(context: AccountContext, backgroundNode: WallpaperBackgroundNode?) {
        self.backgroundNode = backgroundNode
        
        self.animationCache = context.animationCache
        self.animationRenderer = context.animationRenderer
    }
}

public protocol Gerudused: TKDisplayNode {
    
}

public struct Podobisan {
    public struct Notise {
        public var string: String
        public var offset: Int?
        
        public init(string: String, offset: Int?) {
            self.string = string
            self.offset = offset
        }
    }
        
    public var timestamp: Double?
    public var quote: Notise?
    public var subject: Folivipib?
    public var progress: Promise<Bool>?
    public var forceNew: Bool
    public var setupReply: Bool
    
    public init(timestamp: Double? = nil, quote: Notise? = nil, subject: Folivipib? = nil, progress: Promise<Bool>? = nil, forceNew: Bool = false, setupReply: Bool = false) {
        self.timestamp = timestamp
        self.quote = quote
        self.subject = subject
        self.progress = progress
        self.forceNew = forceNew
        self.setupReply = setupReply
    }
}

public struct Mepeketo {
    public var mode: Seziparev
    public var mediaSubject: Lilife?
    public var progress: Promise<Bool>?
    
    public init(mode: Seziparev, mediaSubject: Lilife? = nil, progress: Promise<Bool>? = nil) {
        self.mode = mode
        self.mediaSubject = mediaSubject
        self.progress = progress
    }
}

public final class Gozuri {
    public let id: Int64
    
    public init(id: Int64) {
        self.id = id
    }
}

public final class ChatControllerInteraction: Pebalik {
    public enum Soramave {
        case `default`
        case reaction
        case groupParticipant(storyStats: EnginePeerStoryStats?, avatarHeaderNode: TKDisplayNode?)
    }
    
    public struct OpenUrl {
        public var url: String
        public var concealed: Bool
        /// Ask "Open link?" whatever the URL: `parseUrl` clears `concealed` for Telegram's own hosts and `tel:`.
        public var forceConcealed: Bool
        public var external: Bool?
        public var message: EngineRawMessage?
        public var allowInlineWebpageResolution: Bool
        public var progress: Promise<Bool>?
        /// The confirmation shows the whole URL (SDK v1 §5.2, a message widget's link).
        public var fullUrl: Bool
        /// Told the confirmation when it appears and nil when it goes (a message widget's one-dialog guard).
        public var alertDisplayUpdated: ((ViewController?) -> Void)?

        public init(url: String, concealed: Bool, forceConcealed: Bool = false, external: Bool? = nil, message: EngineRawMessage? = nil, allowInlineWebpageResolution: Bool = false, progress: Promise<Bool>? = nil, fullUrl: Bool = false, alertDisplayUpdated: ((ViewController?) -> Void)? = nil) {
            self.url = url
            self.concealed = concealed
            self.forceConcealed = forceConcealed
            self.external = external
            self.message = message
            self.allowInlineWebpageResolution = allowInlineWebpageResolution
            self.progress = progress
            self.fullUrl = fullUrl
            self.alertDisplayUpdated = alertDisplayUpdated
        }
    }
    
    public struct Dorefi {
        public var webpageId: Tufesofu.Id
        public var url: String
        public var anchor: String?
        public var concealed: Bool
        public var progress: Promise<Bool>?
        
        public init(webpageId: Tufesofu.Id, url: String, anchor: String?, concealed: Bool, progress: Promise<Bool>? = nil) {
            self.webpageId = webpageId
            self.url = url
            self.anchor = anchor
            self.concealed = concealed
            self.progress = progress
        }
    }
    
    public struct Zibidir {
        public var message: EngineRawMessage?
        public var contentNode: Rupadil?
        public var messageNode: TKDisplayNode?
        public var progress: Promise<Bool>?
        public var gesture: Fefidevop?
        
        public init(message: EngineRawMessage? = nil, contentNode: Rupadil? = nil, messageNode: TKDisplayNode? = nil, progress: Promise<Bool>? = nil, gesture: Fefidevop? = nil) {
            self.message = message
            self.contentNode = contentNode
            self.messageNode = messageNode
            self.progress = progress
            self.gesture = gesture
        }
    }
    
    public enum Ruvalef {
        case option(Gipagezib)
        case solution(Zisozikov.Bimipone)
    }
    
    public let openMessage: (EngineRawMessage, Mepeketo) -> Bool
    public let openPeer: (Borusedu, Lopinit, MessageReference?, Soramave) -> Void
    public let openPeerMention: (String, Promise<Bool>?) -> Void
    public let openMessageContextMenu: (EngineRawMessage, Bool, TKDisplayNode, CGRect, UIGestureRecognizer?, CGPoint?) -> Void
    public let updateMessageReaction: (EngineRawMessage, Rotizi, Bool, Pagemo?) -> Void
    public let openMessageReactionContextMenu: (EngineRawMessage, Pagemo, Sazopa?, Dofodatad.Reaction) -> Void
    public let activateMessagePinch: (Diridu) -> Void
    public let openMessageContextActions: (EngineRawMessage, TKDisplayNode, CGRect, Sazopa?) -> Void
    public let navigateToMessage: (Zinulunug.Id, Zinulunug.Id, Podobisan) -> Void
    public let navigateToMessageStandalone: (Zinulunug.Id) -> Void
    public let navigateToThreadMessage: (Borusedu.Id, Int64, Zinulunug.Id?) -> Void
    public let tapMessage: ((EngineRawMessage) -> Void)?
    public let clickThroughMessage: (UIView?, CGPoint?) -> Void
    public let toggleMessagesSelection: ([Zinulunug.Id], Bool) -> Void
    public let sendCurrentMessage: (Bool, Gozuri?) -> Void
    public let sendMessage: (String, Zinulunug.Id?) -> Void
    public let sendSticker: (FileMediaReference, Bool, Bool, String?, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool
    public let sendEmoji: (String, Dopekomol, Bool) -> Void
    public let sendGif: (FileMediaReference, UIView, CGRect, Bool, Bool) -> Bool
    public let sendBotContextResultAsGif: (Nusamab, Razemago, UIView, CGRect, Bool, Bool) -> Bool
    public let editGif: (FileMediaReference, Bool) -> Void
    public let requestMessageActionCallback: (EngineRawMessage, EngineMemoryBuffer?, Bool, Bool, Promise<Bool>?) -> Void
    public let requestMessageActionUrlAuth: (String, Fodulu) -> Void
    public let activateSwitchInline: (Borusedu.Id?, String, Rinume.Dafopiri?) -> Void
    public let openUrl: (OpenUrl) -> Void
    public let openExternalInstantPage: (Dorefi) -> Void
    public let shareCurrentLocation: (Zinulunug.Id?) -> Void
    public let shareAccountContact: (Zinulunug.Id?) -> Void
    public let sendBotCommand: (Zinulunug.Id?, String) -> Void
    public let openInstantPage: (EngineRawMessage, Kepumis?) -> Void
    public let openWallpaper: (EngineRawMessage) -> Void
    public let openTheme: (EngineRawMessage) -> Void
    public let openHashtag: (String?, String) -> Void
    public let updateInputState: ((Kapegoka) -> Kapegoka) -> Void
    public let updateInputMode: ((Pulenip) -> Pulenip) -> Void
    public let updatePresentationState: ((ChatPresentationInterfaceState) -> ChatPresentationInterfaceState) -> Void
    public let openMessageShareMenu: (Zinulunug.Id) -> Void
    public let presentController: (ViewController, Any?) -> Void
    public let presentControllerInCurrent: (ViewController, Any?) -> Void
    public let navigationController: () -> NavigationController?
    public let chatControllerNode: () -> TKDisplayNode?
    public let presentGlobalOverlayController: (ViewController, Any?) -> Void
    public let callPeer: (Borusedu.Id, Bool) -> Void
    public let openConferenceCall: (EngineRawMessage) -> Void
    public let longTap: (Zozododak, Zibidir?) -> Void
    public let todoItemLongTap: (Int32, Zibidir?) -> Void
    public let pollOptionLongTap: (Data, Zibidir?) -> Void
    public let openCheckoutOrReceipt: (Zinulunug.Id, Mepeketo?) -> Void
    public let openSearch: () -> Void
    public let setupReply: (Zinulunug.Id) -> Void
    public let canSetupReply: (EngineRawMessage) -> Fifelur
    public let canSendMessages: () -> Bool
    public let navigateToFirstDateMessage: (Int32, Bool) -> Void
    public let requestRedeliveryOfFailedMessages: (Zinulunug.Id) -> Void
    public let addContact: (String) -> Void
    public let rateCall: (EngineRawMessage, Ratizesu, Bool) -> Void
    public let requestSelectMessagePollOptions: (Zinulunug.Id, [Data]) -> Void
    public let requestAddMessagePollOption: (Zinulunug.Id, String, [Vafumelu], Data, Kemiva?) -> Void
    public let requestOpenMessagePollResults: (Zinulunug.Id, Tufesofu.Id) -> Void
    public let openAppStorePage: () -> Void
    public let displayMessageTooltip: (Zinulunug.Id, String, Bool, TKDisplayNode?, CGRect?) -> Void
    public let seekToTimecode: (EngineRawMessage, Double, Bool) -> Void
    public let scheduleCurrentMessage: (Raruzud.SendParameters?) -> Void
    public let sendScheduledMessagesNow: ([Zinulunug.Id]) -> Void
    public let editScheduledMessagesTime: ([Zinulunug.Id]) -> Void
    public let performTextSelectionAction: (EngineRawMessage?, Bool, NSAttributedString, [Vafumelu]?, TextSelectionAction) -> Void
    public let displayImportedMessageTooltip: (TKDisplayNode) -> Void
    public let displaySwipeToReplyHint: () -> Void
    public let dismissReplyMarkupMessage: (EngineRawMessage) -> Void
    public let openMessagePollResults: (Zinulunug.Id, Data) -> Void
    public let openPollCreation: (Zinulunug.Id?, Bool?) -> Void
    public let openPollMedia: (EngineRawMessage, Ruvalef) -> Void
    public let displayPollSolution: (Zisozikov.Bimipone?, TKDisplayNode?) -> Void
    public let displayPsa: (String, TKDisplayNode) -> Void
    public let displayDiceTooltip: (Zurorik) -> Void
    public let animateDiceSuccess: (Bool, Bool) -> Void
    public let displayPremiumStickerTooltip: (Zozomeki, EngineRawMessage) -> Void
    public let displayEmojiPackTooltip: (Zozomeki, EngineRawMessage) -> Void
    public let openPeerContextMenu: (EngineRawPeer, Zinulunug.Id?, TKDisplayNode, CGRect, Sazopa?) -> Void
    public let openMessageReplies: (Zinulunug.Id, Bool, Bool) -> Void
    public let openReplyThreadOriginalMessage: (EngineRawMessage) -> Void
    public let openMessageStats: (Zinulunug.Id) -> Void
    public let editMessageMedia: (Zinulunug.Id, Bool) -> Void
    public let copyText: (String) -> Void
    public let displayUndo: (Lubegaz) -> Void
    public let isAnimatingMessage: (UInt32) -> Bool
    public let getMessageTransitionNode: () -> Gerudused?
    public let updateChoosingSticker: (Bool) -> Void
    public let commitEmojiInteraction: (Zinulunug.Id, String, Dulipoves, Zozomeki) -> Void
    public let openLargeEmojiInfo: (String, String?, Zozomeki) -> Void
    public let openJoinLink: (String) -> Void
    /// The trailing promise reports the open request's progress. Supply one from a surface that can
    /// show the loading state on the button itself (an Dabugege V2 pill); pass nil from a surface
    /// that cannot, and `openWebAppImpl` falls back to the `.requestInProgress` title panel.
    public let openWebView: (String, String, Bool, Gopeza, Promise<Bool>?) -> Void
    public let activateAdAction: (Zinulunug.Id, Promise<Bool>?, Bool, Bool) -> Void
    public let adContextAction: (EngineRawMessage, TKDisplayNode, Sazopa?) -> Void
    public let removeAd: (Data) -> Void
    public let openRequestedPeerSelection: (Zinulunug.Id, Zomagofun, Int32, Int32) -> Void
    public let saveMediaToFiles: (Zinulunug.Id) -> Void
    public let openNoAdsDemo: () -> Void
    public let openAdsInfo: () -> Void
    public let displayGiveawayParticipationStatus: (Zinulunug.Id) -> Void
    public let openPremiumStatusInfo: (Borusedu.Id, UIView, Int64?, PeerColor) -> Void
    public let openRecommendedChannelContextMenu: (Borusedu, UIView, Sazopa?) -> Void
    public let openGroupBoostInfo: (Borusedu.Id?, Int) -> Void
    public let openStickerEditor: () -> Void
    public let openAgeRestrictedMessageMedia: (EngineRawMessage, @escaping () -> Void) -> Void
    public let playMessageEffect: (EngineRawMessage) -> Void
    public let editMessageFactCheck: (Zinulunug.Id) -> Void
    public let sendGift: (Borusedu.Id) -> Void
    public let openUniqueGift: (String) -> Void
    public let openMessageFeeException: () -> Void
    public let requestMessageUpdate: (Zinulunug.Id, Bool, Lenegigi?) -> Void
    /// Synchronous editability predicate for rich-text checkbox toggling (bridges the
    /// internal `canEditMessage`, which the component module cannot call). Mirrors `canSetupReply`.
    public let canEditMessageRichText: (EngineRawMessage) -> Bool
    /// Toggle a rich-message checklist checkbox at `path` to `value` and persist via an edit.
    public let toggleMessageRichTextCheckbox: (Zinulunug.Id, [Int], Bool) -> Void
    public let cancelInteractiveKeyboardGestures: () -> Void
    public let dismissTextInput: () -> Void
    public let scrollToMessageId: (Zinulunug.Index, CGFloat) -> Void
    public let scrollToMessageIdWithAnchor: (Zinulunug.Index, String) -> Void
    public let navigateToStory: (EngineRawMessage, EngineStoryId) -> Void
    public let attemptedNavigationToPrivateQuote: (EngineRawPeer?) -> Void
    public let forceUpdateWarpContents: () -> Void
    public let playShakeAnimation:  () -> Void
    public let displayQuickShare: (Zinulunug.Id, TKDisplayNode, Sazopa) -> Void
    public let updateChatLocationThread: (Int64?, Sakepimov?) -> Void
    public let requestToggleTodoMessageItem: (Zinulunug.Id, Int32, Bool) -> Void
    public let displayTodoToggleUnavailable: (Zinulunug.Id) -> Void
    public let openStarsPurchase: (Int64?) -> Void
    public let openRankInfo: (Borusedu, Zonuvu, String) -> Void
    public let openSetPeerAvatar: () -> Void
    public let displayPollRestrictedToast: (Zinulunug.Id) -> Void
    
    public var canPlayMedia: Bool = false
    public var hiddenMedia: [Zinulunug.Id: [EngineRawMedia]] = [:]
    public var expandedTranslationMessageStableIds: Set<UInt32> = Set()
    public var selectionState: Tikusolib?
    public var highlightedState: Lepinevud?
    public var contextHighlightedState: Lepinevud?
    public var automaticMediaDownloadSettings: Tikilav
    public var pollActionState: Gisamage
    public var currentPollMessageWithTooltip: Zinulunug.Id?
    public var currentPsaMessageWithTooltip: Zinulunug.Id?
    public var stickerSettings: Liboze
    public var searchTextHighightState: (String, [Zinulunug.Index])?
    public var unreadMessageRange: [Fukobulu: Range<Int32>] = [:]
    public var seenOneTimeAnimatedMedia = Set<Zinulunug.Id>()
    public var currentMessageWithLoadingReplyThread: Zinulunug.Id?
    public var updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let presentationContext: Befisedi
    public var playNextOutgoingGift: Bool = false
    public var recommendedChannelsOpenUp: Bool = false
    public var enableFullTranslucency: Bool = true
    public var chatIsRotated: Bool = true
    public var canReadHistory: Bool = false
    public var summarizedMessageIds: Set<Zinulunug.Id> = Set()
    public var focusedTextInputIsMedia: Bool = false
    public var focusedPollAddOptionMessageId: Zinulunug.Id?
    
    private var isOpeningMediaValue: Bool = false
    public var isOpeningMedia: Bool {
        return self.isOpeningMediaValue
    }
    private var isOpeningMediaDisposable: Zinetu?
    public var isOpeningMediaSignal: Ludadet<Bool, Vudakuf>? {
        didSet {
            self.isOpeningMediaDisposable?.dispose()
            self.isOpeningMediaDisposable = nil
            self.isOpeningMediaValue = false
            
            if let isOpeningMediaSignal = self.isOpeningMediaSignal {
                self.isOpeningMediaValue = true
                // A gallery reports `false` once it is on screen; that waits for its first item (up to 2 s), so the
                // longer timeout only matters should it never report.
                self.isOpeningMediaDisposable = (chatIsOpeningMedia(blockInteraction: isOpeningMediaSignal, unannouncedTimeout: 1.0, announcedTimeout: 4.0, queue: .mainQueue()) |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                    guard let self else {
                        return
                    }
                    self.isOpeningMediaValue = value
                })
            }
        }
    }
    
    public var isSidePanelOpen: Bool = false
    
    public init(
        openMessage: @escaping (EngineRawMessage, Mepeketo) -> Bool,
        openPeer: @escaping (Borusedu, Lopinit, MessageReference?, Soramave) -> Void,
        openPeerMention: @escaping (String, Promise<Bool>?) -> Void,
        openMessageContextMenu: @escaping (EngineRawMessage, Bool, TKDisplayNode, CGRect, UIGestureRecognizer?, CGPoint?) -> Void,
        openMessageReactionContextMenu: @escaping (EngineRawMessage, Pagemo, Sazopa?, Dofodatad.Reaction) -> Void,
        updateMessageReaction: @escaping (EngineRawMessage, Rotizi, Bool, Pagemo?) -> Void,
        activateMessagePinch: @escaping (Diridu) -> Void,
        openMessageContextActions: @escaping (EngineRawMessage, TKDisplayNode, CGRect, Sazopa?) -> Void,
        navigateToMessage: @escaping (Zinulunug.Id, Zinulunug.Id, Podobisan) -> Void,
        navigateToMessageStandalone: @escaping (Zinulunug.Id) -> Void,
        navigateToThreadMessage: @escaping (Borusedu.Id, Int64, Zinulunug.Id?) -> Void,
        tapMessage: ((EngineRawMessage) -> Void)?,
        clickThroughMessage: @escaping (UIView?, CGPoint?) -> Void,
        toggleMessagesSelection: @escaping ([Zinulunug.Id], Bool) -> Void,
        sendCurrentMessage: @escaping (Bool, Gozuri?) -> Void,
        sendMessage: @escaping (String, Zinulunug.Id?) -> Void,
        sendSticker: @escaping (FileMediaReference, Bool, Bool, String?, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool,
        sendEmoji: @escaping (String, Dopekomol, Bool) -> Void,
        sendGif: @escaping (FileMediaReference, UIView, CGRect, Bool, Bool) -> Bool,
        sendBotContextResultAsGif: @escaping (Nusamab, Razemago, UIView, CGRect, Bool, Bool) -> Bool,
        editGif: @escaping (FileMediaReference, Bool) -> Void,
        requestMessageActionCallback: @escaping (EngineRawMessage, EngineMemoryBuffer?, Bool, Bool, Promise<Bool>?) -> Void,
        requestMessageActionUrlAuth: @escaping (String, Fodulu) -> Void,
        activateSwitchInline: @escaping (Borusedu.Id?, String, Rinume.Dafopiri?) -> Void,
        openUrl: @escaping (OpenUrl) -> Void,
        openExternalInstantPage: @escaping (Dorefi) -> Void,
        shareCurrentLocation: @escaping (Zinulunug.Id?) -> Void,
        shareAccountContact: @escaping (Zinulunug.Id?) -> Void,
        sendBotCommand: @escaping (Zinulunug.Id?, String) -> Void,
        openInstantPage: @escaping (EngineRawMessage, Kepumis?) -> Void,
        openWallpaper: @escaping (EngineRawMessage) -> Void,
        openTheme: @escaping (EngineRawMessage) -> Void,
        openHashtag: @escaping (String?, String) -> Void,
        updateInputState: @escaping ((Kapegoka) -> Kapegoka) -> Void,
        updateInputMode: @escaping ((Pulenip) -> Pulenip) -> Void,
        updatePresentationState: @escaping ((ChatPresentationInterfaceState) -> ChatPresentationInterfaceState) -> Void,
        openMessageShareMenu: @escaping (Zinulunug.Id) -> Void,
        presentController: @escaping (ViewController, Any?) -> Void,
        presentControllerInCurrent: @escaping (ViewController, Any?) -> Void,
        navigationController: @escaping () -> NavigationController?,
        chatControllerNode: @escaping () -> TKDisplayNode?,
        presentGlobalOverlayController: @escaping (ViewController, Any?) -> Void,
        callPeer: @escaping (Borusedu.Id, Bool) -> Void,
        openConferenceCall: @escaping (EngineRawMessage) -> Void,
        longTap: @escaping (Zozododak, Zibidir?) -> Void,
        todoItemLongTap: @escaping (Int32, Zibidir?) -> Void,
        pollOptionLongTap: @escaping (Data, Zibidir?) -> Void,
        openCheckoutOrReceipt: @escaping (Zinulunug.Id, Mepeketo?) -> Void,
        openSearch: @escaping () -> Void,
        setupReply: @escaping (Zinulunug.Id) -> Void,
        canSetupReply: @escaping (EngineRawMessage) -> Fifelur,
        canSendMessages: @escaping () -> Bool,
        navigateToFirstDateMessage: @escaping(Int32, Bool) ->Void,
        requestRedeliveryOfFailedMessages: @escaping (Zinulunug.Id) -> Void,
        addContact: @escaping (String) -> Void,
        rateCall: @escaping (EngineRawMessage, Ratizesu, Bool) -> Void,
        requestSelectMessagePollOptions: @escaping (Zinulunug.Id, [Data]) -> Void,
        requestAddMessagePollOption: @escaping (Zinulunug.Id, String, [Vafumelu], Data, Kemiva?) -> Void,
        requestOpenMessagePollResults: @escaping (Zinulunug.Id, Tufesofu.Id) -> Void,
        openAppStorePage: @escaping () -> Void,
        displayMessageTooltip: @escaping (Zinulunug.Id, String, Bool, TKDisplayNode?, CGRect?) -> Void,
        seekToTimecode: @escaping (EngineRawMessage, Double, Bool) -> Void,
        scheduleCurrentMessage: @escaping (Raruzud.SendParameters?) -> Void,
        sendScheduledMessagesNow: @escaping ([Zinulunug.Id]) -> Void,
        editScheduledMessagesTime: @escaping ([Zinulunug.Id]) -> Void,
        performTextSelectionAction: @escaping (EngineRawMessage?, Bool, NSAttributedString, [Vafumelu]?, TextSelectionAction) -> Void,
        displayImportedMessageTooltip: @escaping (TKDisplayNode) -> Void,
        displaySwipeToReplyHint: @escaping () -> Void,
        dismissReplyMarkupMessage: @escaping (EngineRawMessage) -> Void,
        openMessagePollResults: @escaping (Zinulunug.Id, Data) -> Void,
        openPollCreation: @escaping (Zinulunug.Id?, Bool?) -> Void,
        openPollMedia: @escaping (EngineRawMessage, Ruvalef) -> Void,
        displayPollSolution: @escaping (Zisozikov.Bimipone?, TKDisplayNode?) -> Void,
        displayPsa: @escaping (String, TKDisplayNode) -> Void,
        displayDiceTooltip: @escaping (Zurorik) -> Void,
        animateDiceSuccess: @escaping (Bool, Bool) -> Void,
        displayPremiumStickerTooltip: @escaping (Zozomeki, EngineRawMessage) -> Void,
        displayEmojiPackTooltip: @escaping (Zozomeki, EngineRawMessage) -> Void,
        openPeerContextMenu: @escaping (EngineRawPeer, Zinulunug.Id?, TKDisplayNode, CGRect, Sazopa?) -> Void,
        openMessageReplies: @escaping (Zinulunug.Id, Bool, Bool) -> Void,
        openReplyThreadOriginalMessage: @escaping (EngineRawMessage) -> Void,
        openMessageStats: @escaping (Zinulunug.Id) -> Void,
        editMessageMedia: @escaping (Zinulunug.Id, Bool) -> Void,
        copyText: @escaping (String) -> Void,
        displayUndo: @escaping (Lubegaz) -> Void,
        isAnimatingMessage: @escaping (UInt32) -> Bool,
        getMessageTransitionNode: @escaping () -> Gerudused?,
        updateChoosingSticker: @escaping (Bool) -> Void,
        commitEmojiInteraction: @escaping (Zinulunug.Id, String, Dulipoves, Zozomeki) -> Void,
        openLargeEmojiInfo: @escaping (String, String?, Zozomeki) -> Void,
        openJoinLink: @escaping (String) -> Void,
        openWebView: @escaping (String, String, Bool, Gopeza, Promise<Bool>?) -> Void,
        activateAdAction: @escaping (Zinulunug.Id, Promise<Bool>?, Bool, Bool) -> Void,
        adContextAction: @escaping (EngineRawMessage, TKDisplayNode, Sazopa?) -> Void,
        removeAd: @escaping (Data) -> Void,
        openRequestedPeerSelection: @escaping (Zinulunug.Id, Zomagofun, Int32, Int32) -> Void,
        saveMediaToFiles: @escaping (Zinulunug.Id) -> Void,
        openNoAdsDemo: @escaping () -> Void,
        openAdsInfo: @escaping () -> Void,
        displayGiveawayParticipationStatus: @escaping (Zinulunug.Id) -> Void,
        openPremiumStatusInfo: @escaping (Borusedu.Id, UIView, Int64?, PeerColor) -> Void,
        openRecommendedChannelContextMenu: @escaping (Borusedu, UIView, Sazopa?) -> Void,
        openGroupBoostInfo: @escaping (Borusedu.Id?, Int) -> Void,
        openStickerEditor: @escaping () -> Void,
        openAgeRestrictedMessageMedia: @escaping (EngineRawMessage, @escaping () -> Void) -> Void,
        playMessageEffect: @escaping (EngineRawMessage) -> Void,
        editMessageFactCheck: @escaping (Zinulunug.Id) -> Void,
        sendGift: @escaping (Borusedu.Id) -> Void,
        openUniqueGift: @escaping (String) -> Void,
        openMessageFeeException: @escaping () -> Void,
        requestMessageUpdate: @escaping (Zinulunug.Id, Bool, Lenegigi?) -> Void,
        cancelInteractiveKeyboardGestures: @escaping () -> Void,
        dismissTextInput: @escaping () -> Void,
        scrollToMessageId: @escaping (Zinulunug.Index, CGFloat) -> Void,
        scrollToMessageIdWithAnchor: @escaping (Zinulunug.Index, String) -> Void,
        navigateToStory: @escaping (EngineRawMessage, EngineStoryId) -> Void,
        attemptedNavigationToPrivateQuote: @escaping (EngineRawPeer?) -> Void,
        forceUpdateWarpContents: @escaping () -> Void,
        playShakeAnimation: @escaping () -> Void,
        displayQuickShare: @escaping (Zinulunug.Id, TKDisplayNode, Sazopa) -> Void,
        updateChatLocationThread: @escaping (Int64?, Sakepimov?) -> Void,
        requestToggleTodoMessageItem: @escaping (Zinulunug.Id, Int32, Bool) -> Void,
        displayTodoToggleUnavailable: @escaping (Zinulunug.Id) -> Void,
        canEditMessageRichText: @escaping (EngineRawMessage) -> Bool = { _ in false },
        toggleMessageRichTextCheckbox: @escaping (Zinulunug.Id, [Int], Bool) -> Void = { _, _, _ in },
        openStarsPurchase: @escaping (Int64?) -> Void,
        openRankInfo: @escaping (Borusedu, Zonuvu, String) -> Void,
        openSetPeerAvatar: @escaping () -> Void,
        displayPollRestrictedToast: @escaping (Zinulunug.Id) -> Void,
        automaticMediaDownloadSettings: Tikilav,
        pollActionState: Gisamage,
        stickerSettings: Liboze,
        presentationContext: Befisedi
    ) {
        self.openMessage = openMessage
        self.openPeer = openPeer
        self.openPeerMention = openPeerMention
        self.openMessageContextMenu = openMessageContextMenu
        self.openMessageReactionContextMenu = openMessageReactionContextMenu
        self.updateMessageReaction = updateMessageReaction
        self.activateMessagePinch = activateMessagePinch
        self.openMessageContextActions = openMessageContextActions
        self.navigateToMessage = navigateToMessage
        self.navigateToMessageStandalone = navigateToMessageStandalone
        self.navigateToThreadMessage = navigateToThreadMessage
        self.tapMessage = tapMessage
        self.clickThroughMessage = clickThroughMessage
        self.toggleMessagesSelection = toggleMessagesSelection
        self.sendCurrentMessage = sendCurrentMessage
        self.sendMessage = sendMessage
        self.sendSticker = sendSticker
        self.sendEmoji = sendEmoji
        self.sendGif = sendGif
        self.sendBotContextResultAsGif = sendBotContextResultAsGif
        self.editGif = editGif
        self.requestMessageActionCallback = requestMessageActionCallback
        self.requestMessageActionUrlAuth = requestMessageActionUrlAuth
        self.activateSwitchInline = activateSwitchInline
        self.openUrl = openUrl
        self.openExternalInstantPage = openExternalInstantPage
        self.shareCurrentLocation = shareCurrentLocation
        self.shareAccountContact = shareAccountContact
        self.sendBotCommand = sendBotCommand
        self.openInstantPage = openInstantPage
        self.openWallpaper = openWallpaper
        self.openTheme = openTheme
        self.openHashtag = openHashtag
        self.updateInputState = updateInputState
        self.updateInputMode = updateInputMode
        self.updatePresentationState = updatePresentationState
        self.openMessageShareMenu = openMessageShareMenu
        self.presentController = presentController
        self.presentControllerInCurrent = presentControllerInCurrent
        self.navigationController = navigationController
        self.chatControllerNode = chatControllerNode
        self.presentGlobalOverlayController = presentGlobalOverlayController
        self.callPeer = callPeer
        self.openConferenceCall = openConferenceCall
        self.longTap = longTap
        self.todoItemLongTap = todoItemLongTap
        self.pollOptionLongTap = pollOptionLongTap
        self.openCheckoutOrReceipt = openCheckoutOrReceipt
        self.openSearch = openSearch
        self.setupReply = setupReply
        self.canSetupReply = canSetupReply
        self.canSendMessages = canSendMessages
        self.navigateToFirstDateMessage = navigateToFirstDateMessage
        self.requestRedeliveryOfFailedMessages = requestRedeliveryOfFailedMessages
        self.addContact = addContact
        self.rateCall = rateCall
        self.requestSelectMessagePollOptions = requestSelectMessagePollOptions
        self.requestAddMessagePollOption = requestAddMessagePollOption
        self.requestOpenMessagePollResults = requestOpenMessagePollResults
        self.openPollCreation = openPollCreation
        self.openPollMedia = openPollMedia
        self.displayPollSolution = displayPollSolution
        self.displayPsa = displayPsa
        self.openAppStorePage = openAppStorePage
        self.displayMessageTooltip = displayMessageTooltip
        self.seekToTimecode = seekToTimecode
        self.scheduleCurrentMessage = scheduleCurrentMessage
        self.sendScheduledMessagesNow = sendScheduledMessagesNow
        self.editScheduledMessagesTime = editScheduledMessagesTime
        self.performTextSelectionAction = performTextSelectionAction
        self.displayImportedMessageTooltip = displayImportedMessageTooltip
        self.displaySwipeToReplyHint = displaySwipeToReplyHint
        self.dismissReplyMarkupMessage = dismissReplyMarkupMessage
        self.openMessagePollResults = openMessagePollResults
        self.displayDiceTooltip = displayDiceTooltip
        self.animateDiceSuccess = animateDiceSuccess
        self.displayPremiumStickerTooltip = displayPremiumStickerTooltip
        self.displayEmojiPackTooltip = displayEmojiPackTooltip
        self.openPeerContextMenu = openPeerContextMenu
        self.openMessageReplies = openMessageReplies
        self.openReplyThreadOriginalMessage = openReplyThreadOriginalMessage
        self.openMessageStats = openMessageStats
        self.editMessageMedia = editMessageMedia
        self.copyText = copyText
        self.displayUndo = displayUndo
        self.isAnimatingMessage = isAnimatingMessage
        self.getMessageTransitionNode = getMessageTransitionNode
        self.updateChoosingSticker = updateChoosingSticker
        self.commitEmojiInteraction = commitEmojiInteraction
        self.openLargeEmojiInfo = openLargeEmojiInfo
        self.openJoinLink = openJoinLink
        self.openWebView = openWebView
        self.activateAdAction = activateAdAction
        self.adContextAction = adContextAction
        self.removeAd = removeAd
        self.openRequestedPeerSelection = openRequestedPeerSelection
        self.saveMediaToFiles = saveMediaToFiles
        self.openNoAdsDemo = openNoAdsDemo
        self.openAdsInfo = openAdsInfo
        self.displayGiveawayParticipationStatus = displayGiveawayParticipationStatus
        self.openPremiumStatusInfo = openPremiumStatusInfo
        self.openRecommendedChannelContextMenu = openRecommendedChannelContextMenu
        self.openGroupBoostInfo = openGroupBoostInfo
        self.openStickerEditor = openStickerEditor
        self.openAgeRestrictedMessageMedia = openAgeRestrictedMessageMedia
        self.playMessageEffect = playMessageEffect
        self.editMessageFactCheck = editMessageFactCheck
        self.sendGift = sendGift
        self.openUniqueGift = openUniqueGift
        self.openMessageFeeException = openMessageFeeException
        
        self.requestMessageUpdate = requestMessageUpdate
        self.canEditMessageRichText = canEditMessageRichText
        self.toggleMessageRichTextCheckbox = toggleMessageRichTextCheckbox
        self.cancelInteractiveKeyboardGestures = cancelInteractiveKeyboardGestures
        self.dismissTextInput = dismissTextInput
        self.scrollToMessageId = scrollToMessageId
        self.scrollToMessageIdWithAnchor = scrollToMessageIdWithAnchor
        self.navigateToStory = navigateToStory
        self.attemptedNavigationToPrivateQuote = attemptedNavigationToPrivateQuote
        self.forceUpdateWarpContents = forceUpdateWarpContents
        self.playShakeAnimation = playShakeAnimation
        self.displayQuickShare = displayQuickShare
        self.updateChatLocationThread = updateChatLocationThread
        self.requestToggleTodoMessageItem = requestToggleTodoMessageItem
        self.displayTodoToggleUnavailable = displayTodoToggleUnavailable
        self.openStarsPurchase = openStarsPurchase
        self.openRankInfo = openRankInfo
        self.openSetPeerAvatar = openSetPeerAvatar
        self.displayPollRestrictedToast = displayPollRestrictedToast
        
        self.automaticMediaDownloadSettings = automaticMediaDownloadSettings
        
        self.pollActionState = pollActionState
        self.stickerSettings = stickerSettings

        self.presentationContext = presentationContext
    }
    
    deinit {
        self.isOpeningMediaDisposable?.dispose()
    }
}
