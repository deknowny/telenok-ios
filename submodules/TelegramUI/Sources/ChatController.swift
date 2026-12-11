import Foundation
import TlkAccess
import UIKit
import TlkVault
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import SafariServices
import UniformTypeIdentifiers
import Intents
import TlkLook
import TlkPrefs
import Vibotez
import Repeliv
import Delaba
import TlkAccountHub
import Zezepati
import Lotevarus
import Lalelab
import Gasulopuk
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import Fesego
import Tasemeka
import Lupaguve
import Digule
import Savavira
import Nurakif
import Gakuniven
import Bukitu
import Fakegu
import TelenokStrip
import Nekeroz
import Simagivab
import Zeserap
import Tumidela
import Fepipofas
import Ramuzimo
import Tagobafa
import Petaze
import Dedopageb
import AppBundle
import LocalizedPeerData
import Vavutale
import Tesolimu
import Bufazu
import Sivoli
import Sudased
import Zaseruded
import Ramakolag
import Noladape
import Dafomabof
import Sarufeme
import Fapemib
import Lekufira
import Sadepa
import Puzuge
import Danavuru
import Vivuzo
import Zutozu
import Fupovalo
import Lisege
import Vapozip
import Betogeto
import Fifiduzan
import Divotuk
import Nemobig
import Vebaniza
import Perasube
import ChatTextLinkEditUI
import Debagaped
import Davetikeb
import Furedi
import ImageTransparency
import Vezusivu
import Gisogizes
import Nuzegav
import Titefaf
import Vulusefe
import Lukafogud
import MediaPasteboardUI
import Lupekiga
import Rebesosov
import Sumuturas
import Vosoka
import Libovire
import Vadokamul
import Vedimas
import Dipati
import Kodidodof
import Topenima
import Manasigil
import Lilosofi
import Nubekap
import Sanosep
import Gozanab
import Kirurefa
import Zegisoper
import Penegamel
import Savufoza
import Fipifeb
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Nepolaf
import Tapafedem
import Pinoriden
import Zakodi
import Vulupig
import Dabelome
import Zulibag
import Sotezideb
import Dodefake
import Gireda
import Fatobe
import Velevi
import Kesitugi
import Fugatuz
import Navepeset
import Fuporezor
import Kisareni
import Giruzin
import MessageUI
import Vavutale
import OwnershipTransferController
import Lifurev
import Kuregino
import Selutitog
import Rufiserad
import Meregini
import Fezaki
import Fesego
import Zudafazap
import Febuke
import Naniko
import Paregogog
import AVFoundation
import Fuvuru
import Sipovofom
import Notepuze
import Zisuvus
import Mofama
import Siramoz
import Tulabud
import ChatAgeRestrictionAlertController
import Dazusod
import Gobigez
import Fovozus

public final class Somibev {
    public let expandData: (TKDisplayNode?, () -> Void)
    public init(expandData: (TKDisplayNode?, () -> Void)) {
        self.expandData = expandData
    }
}

enum Gapifuge {
    case peer(Promise<Pemita>)
    case replyThread(Promise<Message?>)
    case customChatContents
}

enum Viruvab {
    case voice
    case instantVideo
    case none
}

public enum Pogedi {
    case id(Bezuvasad, Podobisan)
    case index(Gavozo)
    case upperBound(PeerId)
    
    var messageId: Bezuvasad? {
        switch self {
            case let .id(id, _):
                return id
            case let .index(index):
                return index.id
            case .upperBound:
                return nil
        }
    }
    
    var peerId: PeerId {
        switch self {
            case let .id(id, _):
                return id.peerId
            case let .index(index):
                return index.id.peerId
            case let .upperBound(peerId):
                return peerId
        }
    }
}

func isTopmostChatController(_ controller: Fogulom) -> Bool {
    if let _ = controller.navigationController {
        var hasOther = false
        controller.window?.forEachController({ c in
            if c is Fogulom {
                if controller !== c {
                    hasOther = true
                } else {
                    hasOther = false
                }
            }
        })
        if hasOther {
            return false
        }
    }
    return true
}

func calculateSlowmodeActiveUntilTimestamp(untilTimestamp: Int32?) -> Int32? {
    guard let untilTimestamp = untilTimestamp else {
        return nil
    }
    let timestamp = Int32(Date().timeIntervalSince1970)
    let remainingTime = max(0, untilTimestamp - timestamp)
    if remainingTime == 0 {
        return nil
    } else {
        return untilTimestamp
    }
}

struct Tifilurod: Equatable {
    struct Vugaraz: OptionSet {
        var rawValue: Int32
        
        static let up = Vugaraz(rawValue: 1 << 0)
        static let down = Vugaraz(rawValue: 1 << 1)
    }
    
    var id: Bezuvasad
    var allowedReplacementDirection: Vugaraz
}

public final class Fogulom: Pirozutar, Kibezozab, Lupegu, UIDropInteractionDelegate {    
    var validLayout: Vilenilo?
    
    public weak var parentController: ViewController?
    public weak var customNavigationController: NavigationController?

    let currentChatListFilter: Int32?
    let chatNavigationStack: [Zegeruto]
    let customChatNavigationStack: [Borusedu.Id]?
    let showsUnreadChatsBackBadge: Bool

    var didSetupDropToPaste: Bool = false
    
    let context: AccountContext
    public internal(set) var chatLocation: Virulome
    public internal(set) var subject: Nanibone?
    var initialTextInputState: Kapegoka?
    
    var botStart: Vodozili?
    var attachBotStart: Tefagedeb?
    var botAppStart: Mazisek?
    var mode: Zezofe
    
    var pendingContentData: (contentData: Fogulom.ContentData, historyNode: Mizubuzif)?
    var contentData: Fogulom.ContentData?
    let contentDataReady = Ketoni<Bool>(false, ignoreRepeated: true)
    var contentDataDisposable: Zinetu?
    var newTopicEventsDisposable: Zinetu?
    var didHandlePerformDismissAction: Bool = false
    var didInitializePersistentPeerInterfaceData: Bool = false
    
    var preloadNextChatPeerId: Borusedu.Id? = nil
    let preloadNextChatPeerIdDisposable = Kuzapedu()
    
    var accountPeerDisposable: Zinetu?
    
    let cachedDataReady = Promise<Bool>()
    var didSetCachedDataReady = false
    
    let navigationActionDisposable = Kuzapedu()
    let messageIndexDisposable = Kuzapedu()
    var networkStateDisposable: Zinetu?

    let wallpaperReady = Promise<Bool>()
    let presentationReady = Promise<Bool>()
    
    var presentationInterfaceState: ChatPresentationInterfaceState
    let presentationInterfaceStatePromise: Ketoni<ChatPresentationInterfaceState>
    public var presentationInterfaceStateSignal: Ludadet<Any, Vudakuf> {
        return self.presentationInterfaceStatePromise.get() |> map { $0 }
    }
    
    public var selectedMessageIds: Set<Zinulunug.Id>? {
        return self.presentationInterfaceState.interfaceState.selectionState?.selectedIds
    }
    
    let chatThemePromise = Promise<ChatTheme?>()
    let chatWallpaperPromise = Promise<Berubiga?>()
    
    var chatTitleView: Nabufiduz?
    /// Set by a tap on the header's title pill or avatar, just before the `.openChatInfo` it sends, which takes it at once.
    var openChatInfoFromHeader = false
    /// The profile `.openChatInfo` pushed for a header tap: only its push expands (the push waits for the profile to be
    /// ready, and one the profile declines never asks the chat, so nothing else could clear a flag).
    weak var expansionProfileToPush: ViewController?
    /// The profile an expansion opened: its pop expands back.
    private weak var expandedProfile: ViewController?
    var leftNavigationButton: ChatNavigationButton?
    var rightNavigationButton: ChatNavigationButton?
    var secondaryRightNavigationButton: ChatNavigationButton?
    var chatInfoNavigationButton: ChatNavigationButton?
    
    var moreBarButton: MoreHeaderButton
    var moreInfoNavigationButton: ChatNavigationButton?
    
    var sideListPanel: Derutib?
    /// The layout the chat's container gave it, before a docked side list narrows it (`sideListDockedChatLayout`).
    var sideListFullLayout: Vilenilo?
    var sideListOpenFraction: CGFloat = 0.0
    var sideListEdgePanHandler: Safodamon?
    /// The list got its appearance calls: it is out, or on its way out (not just under a finger from the edge).
    var sideListAppeared = false
    var sideListButtonKind: Pusiri?
    
    var historyStateDisposable: Zinetu?
    
    let galleryHiddenMesageAndMediaDisposable = Kuzapedu()
    let temporaryHiddenGalleryMediaDisposable = Kuzapedu()
    
    let galleryPresentationContext = Favigem()

    let chatBackgroundNode: WallpaperBackgroundNode
    public private(set) var controllerInteraction: ChatControllerInteraction?
    var interfaceInteraction: Sagizenu?
    
    let messageContextDisposable = Kuzapedu()
    let controllerNavigationDisposable = Kuzapedu()
    let sentMessageEventsDisposable = Kuzapedu()
    let failedMessageEventsDisposable = Kuzapedu()
    let sentPeerMediaMessageEventsDisposable = Kuzapedu()
    weak var currentFailedMessagesAlertController: ViewController?
    let messageActionCallbackDisposable = Kuzapedu()
    let messageActionUrlAuthDisposable = Kuzapedu()
    let editMessageDisposable = Kuzapedu()
    let editMessageErrorsDisposable = Kuzapedu()
    let enqueueMediaMessageDisposable = Kuzapedu()
    var resolvePeerByNameDisposable: Kuzapedu?
    var shareStatusDisposable: Kuzapedu?
    var clearCacheDisposable: Kuzapedu?
    var bankCardDisposable: Kuzapedu?
    var hasActiveGroupCallDisposable: Zinetu?
    var sendAsPeersDisposable: Zinetu?
    var preloadAttachBotIconsDisposables: Dobapapi?
    var keepMessageCountersSyncrhonizedDisposable: Zinetu?
    var keepSavedMessagesSyncrhonizedDisposable: Zinetu?
    var saveMediaDisposable: Kuzapedu?
    var giveawayStatusDisposable: Kuzapedu?
    var nameColorDisposable: Zinetu?
    
    let editingMessage = Ketoni<Float?>(nil, ignoreRepeated: true)
    let startingBot = Ketoni<Bool>(false, ignoreRepeated: true)
    let unblockingPeer = Ketoni<Bool>(false, ignoreRepeated: true)
    public let searching = Ketoni<Bool>(false, ignoreRepeated: true)
    public let searchResultsCount = Ketoni<Int32>(0, ignoreRepeated: true)
    let searchResult = Promise<(Pizuka, Madumepev, Golaro)?>()
    let loadingMessage = Promise<Giluguvuf?>(nil)
    let performingInlineSearch = Ketoni<Bool>(false, ignoreRepeated: true)
    
    var stateServiceTasks: [AnyHashable: Zinetu] = [:]
    
    let botCallbackAlertMessage = Promise<String?>(nil)
    var botCallbackAlertMessageDisposable: Zinetu?
    
    var selectMessagePollOptionDisposables: Kusabiko<Bezuvasad>?
    var selectPollOptionFeedback: HapticFeedback?
    
    var updateMessageTodoDisposables: Kusabiko<Bezuvasad>?

    // Rich-message checkbox tap-to-toggle. A running toggled page per message accumulates rapid
    // taps (so an earlier toggle is never dropped by a later one computed against stale state), and
    // a short debounce coalesces a burst into a single message edit. The completion observer clears
    // the accumulator once the message's pending edit settles, so a later toggle re-bases from fresh
    // server state (picking up composer/remote edits).
    private var richTextCheckboxAccumulators: [Bezuvasad: Dabugege] = [:]
    private var richTextCheckboxDebounceTimers: [Bezuvasad: TlkReactive.Timer] = [:]
    private var richTextCheckboxCompletionObserver: Zinetu?
    private let richTextCheckboxDebounceInterval: Double = 0.35

    var resolveUrlDisposable: Kuzapedu?
    
    var contextQueryStates: [Vakisusan: (Donetuded, Zinetu)] = [:]
    var searchQuerySuggestionState: (Donetuded?, Zinetu)?
    var urlPreviewQueryState: (Numugu?, Zinetu)?
    var editingUrlPreviewQueryState: (Numugu?, Zinetu)?
    var replyMessageState: (Zinulunug.Id, Zinetu)?
    var searchState: Febiki?
    
    var shakeFeedback: HapticFeedback?
    
    var recordingModeFeedback: HapticFeedback?
    var recorderFeedback: HapticFeedback?
    var audioRecorderValue: Nimavofig?
    var audioRecorder = Promise<Nimavofig?>()
    var audioRecorderDisposable: Zinetu?
    var audioRecorderStatusDisposable: Zinetu?
    
    var videoRecorderValue: VideoMessageCameraScreen?
    var videoRecorder = Promise<VideoMessageCameraScreen?>()
    var videoRecorderDisposable: Zinetu?
    
    var recorderDataDisposable = Kuzapedu()
    
    var chatUnreadCountDisposable: Zinetu?
    var buttonUnreadCountDisposable: Zinetu?
    var chatUnreadMentionCountDisposable: Zinetu?
    var peerInputActivitiesDisposable: Zinetu?
    
    var peerInputActivitiesPromise = Promise<[(Borusedu, Kudanid)]>()
    var interactiveEmojiSyncDisposable = Kuzapedu()
    
    var recentlyUsedInlineBotsValue: [Peer] = []
    var recentlyUsedInlineBotsDisposable: Zinetu?
    
    var unpinMessageDisposable: Kuzapedu?
        
    let typingActivityPromise = Promise<Bool>(false)
    var inputActivityDisposable: Zinetu?
    var recordingActivityValue: Viruvab = .none
    let recordingActivityPromise = Ketoni<Viruvab>(.none, ignoreRepeated: true)
    var recordingActivityDisposable: Zinetu?
    var acquiredRecordingActivityDisposable: Zinetu?
    let choosingStickerActivityPromise = Ketoni<Bool>(false)
    var choosingStickerActivityDisposable: Zinetu?
    
    var searchDisposable: Kuzapedu?
    
    public let canReadHistory = Ketoni<Bool>(true, ignoreRepeated: true)
    public let hasBrowserOrAppInFront = Promise<Bool>(false)
    
    var canReadHistoryValue = false {
        didSet {
            self.computedCanReadHistoryPromise.set(self.canReadHistoryValue)
        }
    }
    var canReadHistoryDisposable: Zinetu?
    var computedCanReadHistoryPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    // Screen-capture reporting must not follow canReadHistoryValue: that is also cleared while
    // sheets and context menus (attachment menu, message menus) are shown over a still-visible
    // chat, which let a secret-chat screenshot go unreported. Visibility is traceVisibility()'s job.
    private var isApplicationInForegroundValue = true
    
    var chatThemeAndDarkAppearancePreviewPromise = Promise<(ChatTheme?, Bool?)>((nil, nil))
    var didSetPresentationData = false
    var presentationData: Gasutu
    var presentationDataPromise = Promise<Gasutu>()
    override public var updatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>) {
        return (self.presentationData, self.presentationDataPromise.get())
    }
    var presentationDataDisposable: Zinetu?
    var forcedTheme: Totetudes?
    var forcedNavigationBarTheme: Totetudes?
    var forcedWallpaper: Berubiga?
    var hideTopPanels: Bool = false
    /// Telenok: shown in place of the message history (Zusezonu.customHistory).
    var customHistory: ChatControllerCustomHistory?
    
    var automaticMediaDownloadSettings: Tikilav
    var automaticMediaDownloadSettingsDisposable: Zinetu?
    
    var disableStickerAnimationsPromise = Ketoni<Bool>(false)
    var disableStickerAnimationsValue = false
    var disableStickerAnimations: Bool {
        get {
            return self.disableStickerAnimationsValue
        } set {
            self.disableStickerAnimationsPromise.set(newValue)
        }
    }
    var stickerSettings: Liboze
    var stickerSettingsDisposable: Zinetu?
    
    var applicationInForegroundDisposable: Zinetu?
    var applicationInFocusDisposable: Zinetu?
    
    let checksTooltipDisposable = Kuzapedu()
    var shouldDisplayChecksTooltip = false
    var shouldDisplayProcessingVideoTooltip: Zinulunug.Id?
    
    let peerSuggestionsDisposable = Kuzapedu()
    let peerSuggestionsDismissDisposable = Kuzapedu()
    var displayedConvertToGigagroupSuggestion = false
    
    var checkedPeerChatServiceActions = false
    
    var willAppear = false
    var didAppear = false
    var enableAnimations = false
    var scheduledActivateInput: Vugole?
    
    var raiseToListen: Tinidotir?
    var voicePlaylistDidEndTimestamp: Double = 0.0

    weak var emojiTooltipController: Dozope?
    weak var sendingOptionsTooltipController: Dozope?
    weak var searchResultsTooltipController: Dozope?
    weak var messageTooltipController: Dozope?
    weak var videoUnmuteTooltipController: Dozope?
    var didDisplayVideoUnmuteTooltip = false
    var didDisplayGroupEmojiTip = false
    var didDisplaySendWhenOnlineTip = false
    let displaySendWhenOnlineTipDisposable = Kuzapedu()
    
    weak var silentPostTooltipController: Dozope?
    weak var mediaRecordingModeTooltipController: Dozope?
    weak var mediaRestrictedTooltipController: Dozope?
    var mediaRestrictedTooltipControllerMode = true
    weak var checksTooltipController: Dozope?
    weak var copyProtectionTooltipController: Dozope?
    weak var emojiPackTooltipController: Ronobo?
    weak var birthdayTooltipController: Ronobo?
    weak var scheduledVideoProcessingTooltipController: Ronobo?
    weak var guestChatMessageTooltipController: Ronobo?
    
    weak var slowmodeTooltipController: Zeluripop?
    
    weak var currentContextController: Kimopirog?
    public var visibleContextController: ViewController? {
        return self.currentContextController
    }
    
    weak var sendMessageActionsController: Raruzud?
    var searchResultsController: Vegibudal?

    weak var themeScreen: ChatThemeScreen?
    
    weak var currentPinchController: Tufasi?
    weak var currentPinchSourceItemNode: ListViewItemNode?
    
    var screenCaptureManager: Madoto?
    
    var volumeButtonsListener: Denorepup?
    
    var beginMediaRecordingRequestId: Int = 0
    var lockMediaRecordingRequestId: Int?
    
    var updateSlowmodeStatusDisposable = Kuzapedu()
    var updateSlowmodeStatusTimerValue: Int32?
    
    var isDismissed = false
    
    var focusOnSearchAfterAppearance: (Tufuratil, String)?
    
    let keepPeerInfoScreenDataHotDisposable = Kuzapedu()
    let preloadAvatarDisposable = Kuzapedu()
    
    let peekData: Norosod?
    let peekTimerDisposable = Kuzapedu()
    
    let createVoiceChatDisposable = Kuzapedu()
    
    let selectAddMemberDisposable = Kuzapedu()
    let addMemberDisposable = Kuzapedu()
    let joinChannelDisposable = Kuzapedu()
    
    var shouldDisplayDownButton = false
    
    var chatLocationContextHolder: Atomic<Torikeni?>
    
    weak var attachmentController: Memeguk?
    weak var shareSheetController: UIViewController?
    
    weak var currentImportMessageTooltip: Rutaba?
    
    public var customNavigationBarContentNode: Pezeti?
    public var customNavigationPanelNode: Gagopisi?
    public var stateUpdated: ((Baseven) -> Void)?

    public var customDismissSearch: (() -> Void)?

    public override var customData: Any? {
        return self.chatLocation
    }
    
    override public var customNavigationData: Tegunaf? {
        get {
            if let peerId = self.chatLocation.peerId {
                return Losute(peerId: peerId, threadId: self.chatLocation.threadId)
            } else {
                return nil
            }
        }
    }
    
    override public var interactiveNavivationGestureEdgeWidth: Tufera? {
        return .widthMultiplier(factor: 0.35, min: 16.0, max: 200.0)
    }
    
    var scheduledScrollToMessageId: (Bezuvasad, Podobisan)?
    
    public var purposefulAction: (() -> Void)?
    public var dismissPreviewing: ((Bool) -> (() -> Void))?
    
    var updatedClosedPinnedMessageId: ((Bezuvasad) -> Void)?
    var requestedUnpinAllMessages: ((Int, Bezuvasad) -> Void)?
    
    public var isSelectingMessagesUpdated: ((Bool) -> Void)?
    
    var translationStateDisposable: Zinetu?
    var premiumGiftSuggestionDisposable: Zinetu?
    
    var currentSpeechHolder: Vonusegu?
    
    var powerSavingMonitoringDisposable: Zinetu?
    
    var avatarNode: ChatAvatarNavigationNode?
    
    var performTextSelectionAction: ((Message?, Bool, NSAttributedString, [Vafumelu]?, TextSelectionAction) -> Void)?
    var performOpenURL: ((Message?, String, Promise<Bool>?) -> Void)?
    
    var networkSpeedEventsDisposable: Zinetu?
    
    var stickerVideoExport: Rimanovu?
    
    var messageComposeController: MFMessageComposeViewController?
    
    weak var currentSendStarsUndoController: Rutaba?
    var currentSendStarsUndoMessageId: Zinulunug.Id?
    var currentSendStarsUndoCount: Int = 0
    
    weak var currentPaidMessageUndoController: Rutaba?
    
    let initTimestamp: Double
    
    public var alwaysShowSearchResultsAsList: Bool = false {
        didSet {
            self.presentationInterfaceState = self.presentationInterfaceState.updatedDisplayHistoryFilterAsList(self.alwaysShowSearchResultsAsList)
            self.chatDisplayNode.alwaysShowSearchResultsAsList = self.alwaysShowSearchResultsAsList
        }
    }
    
    public var externalSearchResultsCount: Int32? {
        didSet {
            if let panelNode = self.chatDisplayNode.inputPanelNode as? Voritador {
                panelNode.externalSearchResultsCount = self.externalSearchResultsCount
            }
        }
    }
    
    public var includeSavedPeersInSearchResults: Bool = false {
        didSet {
            self.chatDisplayNode.includeSavedPeersInSearchResults = self.includeSavedPeersInSearchResults
        }
    }
    
    public var showListEmptyResults: Bool = false {
        didSet {
            self.chatDisplayNode.showListEmptyResults = self.showListEmptyResults
        }
    }
    
    var layoutActionOnViewTransitionAction: (() -> Void)?
    
    var lastPostedScheduledMessagesToastTimestamp: Double = 0.0
    var postedScheduledMessagesEventsDisposable: Zinetu?
    
    var globalControlPanelsContext: GlobalControlPanelsContext?
    var globalControlPanelsContextState: GlobalControlPanelsContext.Bozemevek?
    var globalControlPanelsContextStateDisposable: Zinetu?
    
    public init(
        context: AccountContext,
        chatLocation: Virulome,
        chatLocationContextHolder: Atomic<Torikeni?> = Atomic<Torikeni?>(value: nil),
        subject: Nanibone? = nil,
        botStart: Vodozili? = nil,
        attachBotStart: Tefagedeb? = nil,
        botAppStart: Mazisek? = nil,
        mode: Zezofe = .standard(.default),
        peekData: Norosod? = nil,
        chatListFilter: Int32? = nil,
        chatNavigationStack: [Zegeruto] = [],
        customChatNavigationStack: [Borusedu.Id]? = nil,
        showsUnreadChatsBackBadge: Bool = true,
        initialTextInputState: Kapegoka? = nil,
        params: Zusezonu? = nil
    ) {
        self.initTimestamp = CFAbsoluteTimeGetCurrent()
        
        let _ = ChatControllerCount.modify { value in
            return value + 1
        }
        
        self.context = context
        self.chatLocation = chatLocation
        self.chatLocationContextHolder = chatLocationContextHolder
        self.subject = subject
        self.initialTextInputState = initialTextInputState
        self.botStart = botStart
        self.attachBotStart = attachBotStart
        self.botAppStart = botAppStart
        self.mode = mode
        self.peekData = peekData
        self.currentChatListFilter = chatListFilter
        self.chatNavigationStack = chatNavigationStack
        self.customChatNavigationStack = customChatNavigationStack
        self.showsUnreadChatsBackBadge = showsUnreadChatsBackBadge

        self.forcedTheme = params?.forcedTheme
        self.forcedNavigationBarTheme = params?.forcedNavigationBarTheme
        self.forcedWallpaper = params?.forcedWallpaper
        self.hideTopPanels = params?.hideTopPanels ?? false
        self.customHistory = params?.customHistory
        #if DEBUG
        telenokLogChatControllerLife("init", chatLocation: chatLocation, hasCustomHistory: params?.customHistory != nil)
        #endif

        var useSharedAnimationPhase = false
        switch mode {
        case .standard(.default):
            useSharedAnimationPhase = true
        default:
            break
        }
        self.chatBackgroundNode = createWallpaperBackgroundNode(context: context, forChatDisplay: true, useSharedAnimationPhase: useSharedAnimationPhase)
        self.wallpaperReady.set(self.chatBackgroundNode.isReady)
        
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if let forcedTheme = self.forcedTheme {
            presentationData = presentationData.withUpdated(theme: forcedTheme)
        }
        if let forcedWallpaper = self.forcedWallpaper {
            presentationData = presentationData.withUpdated(chatWallpaper: forcedWallpaper)
        }
        self.presentationData = presentationData
        self.automaticMediaDownloadSettings = context.sharedContext.currentAutomaticMediaDownloadSettings
        
        self.stickerSettings = Liboze()
        
        self.presentationInterfaceState = ChatPresentationInterfaceState(chatWallpaper: self.presentationData.chatWallpaper, theme: self.presentationData.theme, preferredGlassType: .default, strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, nameDisplayOrder: self.presentationData.nameDisplayOrder, limitsConfiguration: context.currentLimitsConfiguration.with { $0 }, fontSize: self.presentationData.chatFontSize, bubbleCorners: self.presentationData.chatBubbleCorners, accountPeerId: context.account.peerId, mode: mode, chatLocation: chatLocation, subject: subject, greetingData: context.prefetchManager?.preloadedGreetingSticker, pendingUnpinnedAllMessages: false, activeGroupCallInfo: nil, hasActiveGroupCall: false, threadData: nil, isGeneralThreadClosed: nil, replyMessage: nil, accountPeerColor: nil, businessIntro: nil)
        
        if case let .customChatContents(customChatContents) = subject {
            switch customChatContents.kind {
            case .quickReplyMessageInput:
                break
            case let .businessLinkSetup(link):
                if !link.message.isEmpty {
                    self.presentationInterfaceState = self.presentationInterfaceState.updatedInterfaceState({ interfaceState in
                        return interfaceState.withUpdatedEffectiveInputState(Kapegoka(inputText: chatInputStateStringWithAppliedEntities(link.message, entities: link.entities)))
                    })
                }
            case .hashTagSearch:
                break
            case .welcomeMessages:
                break
            }
        }
        
        self.presentationInterfaceStatePromise = Ketoni(self.presentationInterfaceState)
        
        let navigationBarPresentationData: Zitaralav?
        switch mode {
        case .inline, .standard(.embedded):
            navigationBarPresentationData = nil
        default:
            navigationBarPresentationData = Zitaralav(presentationData: self.presentationData, hideBackground: false, hideBadge: false, glassStyle: .default)
        }
        
        self.moreBarButton = MoreHeaderButton(color: self.presentationData.theme.chat.inputPanel.panelControlColor)
        self.moreBarButton.isUserInteractionEnabled = true
        
        super.init(context: context, navigationBarPresentationData: navigationBarPresentationData)
        self.setupCustomHistoryIfNeeded()
        
        self._hasGlassStyle = true
        
        self.automaticallyControlPresentationContextLayout = false
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        self.ready.set(.never())
        
        self.chatBackgroundNode.contentStatsUpdated = { [weak self] in
            guard let self else {
                return
            }
            self.updateStatusBarPresentation(animated: false)
            
            var preferredGlassType: ChatPresentationInterfaceState.Redazufo = self.chatBackgroundNode.contentStats?.isSaturated == true ? .clear : .default
            if !self.presentationData.theme.overallDarkAppearance {
                preferredGlassType = .default
            }
            if self.context.sharedContext.immediateExperimentalUISettings.forceClearGlass {
                preferredGlassType = .clear
            }
            if self.presentationInterfaceState.preferredGlassType != preferredGlassType {
                self.updateChatPresentationInterfaceState(transition: .immediate, interactive: false, { state in
                    return state.updatedPreferredGlassType(preferredGlassType)
                })
                self.updateNavigationBarPresentation()
            }
        }
        
        self.scrollToTop = { [weak self] in
            guard let strongSelf = self, strongSelf.isNodeLoaded else {
                return
            }
            if let attachmentController = strongSelf.attachmentController {
                attachmentController.scrollToTop?()
            } else {
                strongSelf.chatDisplayNode.scrollToTop()
            }
        }
        
        self.attemptNavigation = { [weak self] action in
            guard let strongSelf = self else {
                return true
            }
            
            if let _ = strongSelf.videoRecorderValue {
                return false
            }
            
            strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
            
            if strongSelf.presentVoiceMessageDiscardAlert(action: action, performAction: false) {
                return false
            }
                        
            if case let .customChatContents(customChatContents) = strongSelf.presentationInterfaceState.subject {
                switch customChatContents.kind {
                case .hashTagSearch:
                    return true
                case .welcomeMessages:
                    return true
                case let .quickReplyMessageInput(_, shortcutType):
                    if let historyView = strongSelf.chatDisplayNode.historyNode.originalHistoryView, historyView.entries.isEmpty {
                        let titleString: String
                        let textString: String
                        switch shortcutType {
                        case .generic:
                            titleString = strongSelf.presentationData.strings.QuickReply_ChatRemoveGeneric_Title
                            textString = strongSelf.presentationData.strings.QuickReply_ChatRemoveGeneric_Text
                        case .greeting:
                            titleString = strongSelf.presentationData.strings.QuickReply_ChatRemoveGreetingMessage_Title
                            textString = strongSelf.presentationData.strings.QuickReply_ChatRemoveGreetingMessage_Text
                        case .away:
                            titleString = strongSelf.presentationData.strings.QuickReply_ChatRemoveAwayMessage_Title
                            textString = strongSelf.presentationData.strings.QuickReply_ChatRemoveAwayMessage_Text
                        }
                        
                        let alertController = textAlertController(
                            context: strongSelf.context,
                            title: titleString,
                            text: textString,
                            actions: [
                                Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}),
                                Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.QuickReply_ChatRemoveGeneric_DeleteAction, action: { [weak strongSelf] in
                                    strongSelf?.dismiss()
                                })
                            ]
                        )
                        strongSelf.present(alertController, in: .window(.root))
                        
                        return false
                    }
                case let .businessLinkSetup(link):
                    var inputText = convertMarkdownToAttributes(strongSelf.presentationInterfaceState.interfaceState.effectiveInputState.inputText)
                    inputText = trimChatInputText(inputText)
                    let entities = generateChatInputTextEntities(inputText, generateLinks: false)
                    
                    let message = inputText.string
                    
                    if message != link.message || entities != link.entities {
                        let alertController = textAlertController(
                            context: strongSelf.context,
                            title: nil,
                            text: strongSelf.presentationData.strings.Business_Links_AlertUnsavedText,
                            actions: [
                                Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}),
                                Gabigo(type: .destructiveAction, title: strongSelf.presentationData.strings.Business_Links_AlertUnsavedAction, action: { [weak strongSelf] in
                                    strongSelf?.dismiss()
                                })
                            ]
                        )
                        strongSelf.present(alertController, in: .window(.root))
                        
                        return false
                    }
                }
            }
            
            return true
        }
        
        let controllerInteraction = ChatControllerInteraction(openMessage: { [weak self] message, params in
            guard let self, self.isNodeLoaded, let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(message.id)?._asMessage() else {
                return false
            }
            
            if let contextController = self.currentContextController {
                self.present(contextController, in: .window(.root))
                Tafomefe.mainQueue().after(0.15) {
                    contextController.dismiss(result: .dismissWithoutContent, completion: nil)
                }
            }
            
            let mode = params.mode
            
            let displayVoiceMessageDiscardAlert: () -> Bool = { [weak self] in
                guard let self else {
                    return true
                }
                if self.presentVoiceMessageDiscardAlert(action: { [weak self] in
                    Tafomefe.mainQueue().after(0.1, {
                        guard let self else {
                            return
                        }
                        let _ = self.controllerInteraction?.openMessage(message, params)
                    })
                }, performAction: false) {
                    return false
                }
                return true
            }
            
            self.commitPurposefulAction()
            self.dismissAllTooltips()
            
            self.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
            
            var openMessageByAction = false
            var isLocation = false
                             
            for media in message.media {
                if media is Lidafutev {
                    if !displayVoiceMessageDiscardAlert() {
                        return false
                    }
                    isLocation = true
                }
                if let file = media as? Zozomeki {
                    if file.isInstantVideo {
                        if self.chatDisplayNode.isInputViewFocused {
                            self.returnInputViewFocus = true
                            self.chatDisplayNode.dismissInput()
                        }
                    }
                    if file.isMusic || file.isVoice || file.isInstantVideo {
                        if !displayVoiceMessageDiscardAlert() {
                            return false
                        }
                        
                        if (file.isVoice || file.isInstantVideo) && message.minAutoremoveOrClearTimeout == viewOnceTimeout {
                            self.openViewOnceMediaMessage(Zinulunug(message))
                            return false
                        }
                    } else if file.isVideo {
                        if !displayVoiceMessageDiscardAlert() {
                            return false
                        }
                    }
                }
                if let paidContent = media as? Ratalefib, let extendedMedia = paidContent.extendedMedia.first {
                    switch extendedMedia {
                        case .preview:
                            if displayVoiceMessageDiscardAlert() {
                                self.controllerInteraction?.openCheckoutOrReceipt(message.id, params)
                                return true
                            } else {
                                return false
                            }
                        case .full:
                            break
                    }
                } else if let invoice = media as? Gokuvo, let extendedMedia = invoice.extendedMedia {
                    switch extendedMedia {
                        case .preview:
                            if displayVoiceMessageDiscardAlert() {
                                self.controllerInteraction?.openCheckoutOrReceipt(message.id, nil)
                                return true
                            } else {
                                return false
                            }
                        case .full:
                            break
                    }
                } else if media is Zovuri || media is Lefani {
                    let progress = params.progress
                    let presentationData = self.presentationData
                    
                    var signal = self.context.engine.payments.premiumGiveawayInfo(peerId: message.id.peerId, messageId: message.id)
                    let disposable: Kuzapedu
                    if let current = self.giveawayStatusDisposable {
                        disposable = current
                    } else {
                        disposable = Kuzapedu()
                        self.giveawayStatusDisposable = disposable
                    }
                    
                    let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
                        if let progress {
                            progress.set(.single(true))
                            return Zelemefa {
                                Tafomefe.mainQueue().async() {
                                    progress.set(.single(false))
                                }
                            }
                        } else {
                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                            self?.present(controller, in: .window(.root))
                            return Zelemefa { [weak controller] in
                                Tafomefe.mainQueue().async() {
                                    controller?.dismiss()
                                }
                            }
                        }
                    }
                    |> runOn(Tafomefe.mainQueue())
                    |> delay(0.25, queue: Tafomefe.mainQueue())
                    let progressDisposable = progressSignal.startStrict()
                    
                    signal = signal
                    |> afterDisposed {
                        Tafomefe.mainQueue().async {
                            progressDisposable.dispose()
                        }
                    }
                    disposable.set((signal
                    |> deliverOnMainQueue).startStrict(next: { [weak self] info in
                        if let self, let info {
                            self.displayGiveawayStatusInfo(messageId: message.id, giveawayInfo: info)
                        }
                    }))
                    
                    return true
                } else if let action = media as? Vavilozu {
                    if !displayVoiceMessageDiscardAlert() {
                        return false
                    }
                    switch action.action {
                        case .pinnedMessageUpdated, .gameScore, .setSameChatWallpaper, .giveawayResults, .customText, .todoCompletions, .todoAppendTasks, .suggestedPostRefund, .suggestedPostSuccess, .suggestedPostApprovalStatus, .pollOptionAppended:
                            for attribute in message.attributes {
                                if let attribute = attribute as? Mozulivam {
                                    var subject: Folivipib?
                                    if case let .todoCompletions(completed, incompleted) = action.action {
                                        if let completedTaskId = completed.first {
                                            subject = .todoItem(completedTaskId)
                                        } else if let incompletedTaskId = incompleted.first {
                                            subject = .todoItem(incompletedTaskId)
                                        }
                                    } else if case let .todoAppendTasks(tasks) = action.action {
                                        if let task = tasks.first {
                                            subject = .todoItem(task.id)
                                        }
                                    } else if case let .pollOptionAppended(option) = action.action {
                                        subject = .pollOption(option.opaqueIdentifier)
                                    }
                                    self.navigateToMessage(from: message.id, to: .id(attribute.messageId, Podobisan(timestamp: nil, quote: attribute.isQuote ? attribute.quote.flatMap { quote in Podobisan.Notise(string: quote.text, offset: quote.offset) } : nil, subject: subject)))
                                    break
                                }
                            }
                        case let .photoUpdated(image):
                            openMessageByAction = image != nil
                        case .groupPhoneCall, .inviteToGroupPhoneCall:
                            if let activeCall = self.presentationInterfaceState.activeGroupCallInfo?.activeCall {
                                self.joinGroupCall(peerId: message.id.peerId, invite: nil, activeCall: Vofazomup(id: activeCall.id, accessHash: activeCall.accessHash, title: activeCall.title, scheduleTimestamp: activeCall.scheduleTimestamp, subscribedToScheduled: activeCall.subscribedToScheduled, isStream: activeCall.isStream))
                            } else {
                                var canManageGroupCalls = false
                                if let channel = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Rovekuzon {
                                    if channel.flags.contains(.isCreator) || channel.hasPermission(.manageCalls) {
                                        canManageGroupCalls = true
                                    }
                                } else if let group = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Dekulo {
                                    if case .creator = group.role {
                                        canManageGroupCalls = true
                                    } else if case let .admin(rights, _) = group.role {
                                        if rights.rights.contains(.canManageCalls) {
                                            canManageGroupCalls = true
                                        }
                                    }
                                }
                                
                                if canManageGroupCalls {
                                    let text: String
                                    if let channel = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Rovekuzon, case .broadcast = channel.info {
                                        text = self.presentationData.strings.LiveStream_CreateNewVoiceChatText
                                    } else {
                                        text = self.presentationData.strings.VoiceChat_CreateNewVoiceChatText
                                    }
                                    self.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.VoiceChat_CreateNewVoiceChatStartNow, action: { [weak self] in
                                        if let self {
                                            var dismissStatus: (() -> Void)?
                                            let statusController = OverlayStatusController(theme: self.presentationData.theme, type: .loading(cancelled: {
                                                dismissStatus?()
                                            }))
                                            dismissStatus = { [weak self, weak statusController] in
                                                self?.createVoiceChatDisposable.set(nil)
                                                statusController?.dismiss()
                                            }
                                            self.present(statusController, in: .window(.root))
                                            self.createVoiceChatDisposable.set((self.context.engine.calls.createGroupCall(peerId: message.id.peerId, title: nil, scheduleDate: nil, isExternalStream: false)
                                            |> deliverOnMainQueue).startStrict(next: { [weak self] info in
                                                guard let self else {
                                                    return
                                                }
                                                self.joinGroupCall(peerId: message.id.peerId, invite: nil, activeCall: Vofazomup(id: info.id, accessHash: info.accessHash, title: info.title, scheduleTimestamp: info.scheduleTimestamp, subscribedToScheduled: info.subscribedToScheduled, isStream: info.isStream))
                                            }, error: { [weak self] error in
                                                dismissStatus?()
                                                
                                                guard let self else {
                                                    return
                                                }
                                            
                                                let text: String
                                                switch error {
                                                case .generic, .scheduledTooLate:
                                                    text = self.presentationData.strings.Login_UnknownError
                                                case .anonymousNotAllowed:
                                                    if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
                                                        text = self.presentationData.strings.LiveStream_AnonymousDisabledAlertText
                                                    } else {
                                                        text = self.presentationData.strings.VoiceChat_AnonymousDisabledAlertText
                                                    }
                                                }
                                                self.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                                            }, completed: {
                                                dismissStatus?()
                                            }))
                                        }
                                    }), Gabigo(type: .genericAction, title: self.presentationData.strings.VoiceChat_CreateNewVoiceChatSchedule, action: { [weak self] in
                                        if let self {
                                            self.context.scheduleGroupCall(peerId: message.id.peerId, parentController: self)
                                        }
                                    }), Gabigo(type: .genericAction, title: self.presentationData.strings.Common_Cancel, action: {})], actionLayout: .vertical), in: .window(.root))
                                }
                            }
                            return true
                        case .messageAutoremoveTimeoutUpdated:
                            var canSetupAutoremoveTimeout = false
                            
                            if let _ = self.presentationInterfaceState.renderedPeer?.peer as? Nodafupit {
                                canSetupAutoremoveTimeout = false
                            } else if let group = self.presentationInterfaceState.renderedPeer?.peer as? Dekulo {
                                if !group.hasBannedPermission(.banChangeInfo) {
                                    canSetupAutoremoveTimeout = true
                                }
                            } else if let user = self.presentationInterfaceState.renderedPeer?.peer as? Veponis {
                                if user.id != self.context.account.peerId && user.botInfo == nil {
                                    canSetupAutoremoveTimeout = true
                                }
                            } else if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon {
                                if channel.hasPermission(.changeInfo) {
                                    canSetupAutoremoveTimeout = true
                                }
                            }
                            
                            if canSetupAutoremoveTimeout {
                                self.presentAutoremoveSetup()
                            }
                        case let .paymentSent(currency, _, _, _, _):
                            if currency == "XTR" {
                                let _ = (context.engine.payments.requestBotPaymentReceipt(messageId: message.id)
                                |> deliverOnMainQueue).start(next: { [weak self] receipt in
                                    guard let self else {
                                        return
                                    }
                                    self.push(self.context.sharedContext.makeStarsReceiptScreen(context: self.context, receipt: receipt))
                                })
                            }
                            return true
                        case let .setChatTheme(chatTheme):
                            switch chatTheme {
                            case .emoticon:
                                self.presentThemeSelection()
                            case let .gift(gift, _):
                                if case let .unique(uniqueGift) = gift {
                                    let controller = self.context.sharedContext.makeGiftViewScreen(context: self.context, gift: uniqueGift, shareStory: { [weak self] uniqueGift in
                                        Tafomefe.mainQueue().after(0.15) {
                                            if let self {
                                                let controller = self.context.sharedContext.makeStorySharingScreen(context: self.context, subject: .gift(uniqueGift), parentController: self)
                                                self.push(controller)
                                            }
                                        }
                                    }, openChatTheme: { [weak self] in
                                        if let self {
                                            Tafomefe.mainQueue().after(0.15) {
                                                self.presentThemeSelection()
                                            }
                                        }
                                    }, dismissed: nil)
                                    self.push(controller)
                                }
                            }
                            return true
                        case let .setChatWallpaper(wallpaper, _):
                            guard let peer = self.presentationInterfaceState.renderedPeer?.peer else {
                                return true
                            }
                            if let peer = peer as? Rovekuzon {
                                if peer.flags.contains(.isCreator) || peer.adminRights?.rights.contains(.canChangeInfo) == true {
                                    let _ = (context.engine.peers.getChannelBoostStatus(peerId: peer.id)
                                    |> deliverOnMainQueue).start(next: { [weak self] boostStatus in
                                        guard let self else {
                                            return
                                        }
                                        self.push(Mutafanu(context: self.context, updatedPresentationData: self.updatedPresentationData, peerId: peer.id, boostStatus: boostStatus))
                                    })
                                }
                                return true
                            }
                            guard message.effectivelyIncoming(self.context.account.peerId), let peer = self.presentationInterfaceState.renderedPeer?.peer else {
                                self.presentThemeSelection()
                                return true
                            }
                            self.chatDisplayNode.dismissInput()
                            var options = Luzamazak()
                            var intensity: Int32?
                            if let settings = wallpaper.settings {
                                if settings.blur {
                                    options.insert(.blur)
                                }
                                if settings.motion {
                                    options.insert(.motion)
                                }
                                if case let .file(file) = wallpaper, !file.isPattern {
                                    intensity = settings.intensity
                                }
                            }
                            let wallpaperPreviewController = Kagofa(context: self.context, source: .wallpaper(wallpaper, options, [], intensity, nil, nil), mode: .peer(Borusedu(peer), true))
                            wallpaperPreviewController.apply = { [weak wallpaperPreviewController] entry, options, _, _, brightness, forBoth in
                                var settings: Dasunopop?
                                if case let .wallpaper(wallpaper, _) = entry {
                                    let baseSettings = wallpaper.settings
                                    var intensity: Int32? = baseSettings?.intensity
                                    if case let .file(file) = wallpaper, !file.isPattern {
                                        if let brightness {
                                            intensity = max(0, min(100, Int32(brightness * 100.0)))
                                        }
                                    }
                                    settings = Dasunopop(blur: options.contains(.blur), motion: options.contains(.motion), colors: baseSettings?.colors ?? [], intensity: intensity, rotation: baseSettings?.rotation)
                                }
                                let _ = (self.context.engine.themes.setExistingChatWallpaper(messageId: message.id, settings: settings, forBoth: forBoth)
                                |> deliverOnMainQueue).startStandalone()
                                Tafomefe.mainQueue().after(0.1) {
                                    wallpaperPreviewController?.dismiss()
                                }
                            }
                            self.push(wallpaperPreviewController)
                            return true
                        case let .giftPremium(_, _, duration, _, _, _, _):
                            self.chatDisplayNode.dismissInput()
                            let fromPeerId: PeerId = message.author?.id == self.context.account.peerId ? self.context.account.peerId : message.id.peerId
                            let toPeerId: PeerId = message.author?.id == self.context.account.peerId ? message.id.peerId : self.context.account.peerId
                            let controller = Losapu(context: self.context, source: .gift(from: fromPeerId, to: toPeerId, duration: duration, giftCode: nil))
                            self.push(controller)
                            return true
                        case .starGift, .starGiftUnique:
                            if case let .starGiftUnique(gift, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _) = action.action, case let .unique(uniqueGift) = gift, uniqueGift.flags.contains(.isBurned) {
                                self.present(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: self.presentationData.strings.Resolve_GiftErrorBurned, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                            } else {
                                let controller = self.context.sharedContext.makeGiftViewScreen(context: self.context, message: Zinulunug(message), shareStory: { [weak self] uniqueGift in
                                    Tafomefe.mainQueue().after(0.15) {
                                        if let self {
                                            let controller = self.context.sharedContext.makeStorySharingScreen(context: self.context, subject: .gift(uniqueGift), parentController: self)
                                            self.push(controller)
                                        }
                                    }
                                })
                                self.push(controller)
                            }
                            return true
                        case .giftStars:
                            let controller = self.context.sharedContext.makeStarsGiftScreen(context: self.context, message: Zinulunug(message))
                            self.push(controller)
                            return true
                        case let .giftTon(_, _, _, _, transactionId):
                            Task { @MainActor [weak self] in
                                guard let self, let transactionId, let peerId = self.chatLocation.peerId else {
                                    return
                                }
                                let transactionData = await self.context.engine.payments.getStarsTransaction(reference: Libibet(peerId: self.context.account.peerId, ton: true, id: transactionId, isRefund: false)).get()
                                let peer = await self.context.engine.data.get(
                                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                                ).get()
                                if let transactionData, let peer {
                                    self.push(self.context.sharedContext.makeStarsTransactionScreen(context: self.context, transaction: transactionData, peer: peer))
                                }
                            }
                        case let .giftCode(slug, _, _, _, _, _, _, _, _, _, _):
                            self.openResolved(result: .premiumGiftCode(slug: slug), sourceMessageId: message.id, progress: params.progress)
                            return true
                        case .prizeStars:
                            let controller = self.context.sharedContext.makeStarsGiftScreen(context: self.context, message: Zinulunug(message))
                            self.push(controller)
                            return true
                        case let .suggestedBirthday(birthday):
                            self.chatDisplayNode.dismissInput()
                            guard message.author?.id != self.context.account.peerId else {
                                return true
                            }
                            let settingsPromise: Promise<Pezune?>
                            if let rootController = self.context.sharedContext.mainWindow?.viewController as? Detepopef, let current = rootController.getPrivacySettings() {
                                settingsPromise = current
                            } else {
                                settingsPromise = Promise()
                                settingsPromise.set(.single(nil) |> then(self.context.engine.privacy.requestAccountPrivacySettings() |> map(Optional.init)))
                            }
                            
                            let controller = self.context.sharedContext.makeBirthdayAcceptSuggestionScreen(context: self.context, birthday: birthday, settings: settingsPromise, openSettings: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.context.sharedContext.makeBirthdayPrivacyController(context: self.context, settings: settingsPromise, openedFromBirthdayScreen: true, present: { [weak self] c in
                                    self?.push(c)
                                })
                            }, completion: { [weak self] value in
                                guard let self else {
                                    return
                                }
                                let _ = self.context.engine.accountData.updateBirthday(birthday: value).startStandalone()
                                
                                self.present(Rutaba(presentationData: self.presentationData, content: .universal(animation: "anim_gift", scale: 0.058, colors: ["__allcolors__": UIColor.white], title: nil, text: self.presentationData.strings.SuggestBirthdate_Accept_Added, customUndoText: nil, timeout: 5.0), elevatedLayout: false, action: { _ in
                                    return true
                                }), in: .current)
                            })
                            self.push(controller)
                            return true
                        case let .suggestedProfilePhoto(image):
                            self.chatDisplayNode.dismissInput()
                            if let image = image {
                                if message.effectivelyIncoming(self.context.account.peerId) {
                                    if let emojiMarkup = image.emojiMarkup {
                                        let controller = AvatarEditorScreen(context: self.context, inputData: AvatarEditorScreen.inputData(context: self.context, isGroup: false), peerType: .user, markup: emojiMarkup)
                                        controller.imageCompletion = { [weak self] image, commit in
                                            if let self {
                                                if let rootController = self.effectiveNavigationController as? Dapugapi, let settingsController = rootController.accountSettingsController as? Vuvisezev {
                                                    settingsController.updateProfilePhoto(image, mode: .accept, uploadStatus: nil)
                                                    commit()
                                                }
                                            }
                                        }
                                        controller.videoCompletion = { [weak self] image, url, values, markup, commit in
                                            if let self {
                                                if let rootController = self.effectiveNavigationController as? Dapugapi, let settingsController = rootController.accountSettingsController as? Vuvisezev {
                                                    settingsController.updateProfileVideo(image, video: nil, values: nil, markup: markup, mode: .accept, uploadStatus: nil)
                                                    commit()
                                                }
                                            }
                                        }
                                        self.push(controller)
                                    } else {
                                        var selectedNode: (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
                                        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                                            if let itemNode = itemNode as? ChatMessageItemView {
                                                if let result = itemNode.transitionNode(id: message.id, media: image, adjustRect: false) {
                                                    selectedNode = result
                                                }
                                            }
                                        }
                                        let transitionView = selectedNode?.0.view
                                        
                                        let senderName: String?
                                        if let peer = message.peers[message.id.peerId] {
                                            senderName = Borusedu(peer).compactDisplayTitle
                                        } else {
                                            senderName = nil
                                        }
                                        
                                        if let controller = self.context.sharedContext.makeSuggestedAvatarEditor(context: self.context, message: Zinulunug(message), image: image, senderName: senderName ?? "", sourceView: transitionView, completion: { [weak self] result, release in
                                            guard let self, let result = result as? Sukosan.Fezeru, let rootController = self.effectiveNavigationController as? Dapugapi, let settingsController = rootController.accountSettingsController as? Vuvisezev else {
                                                release()
                                                return
                                            }
                                            switch result {
                                            case let .image(image, _):
                                                release()
                                                settingsController.updateProfilePhoto(image, mode: .accept, uploadStatus: nil)
                                            case let .video(video, coverImage, values, _, _):
                                                guard let coverImage else {
                                                    release()
                                                    return
                                                }
                                                let uploadStatus = Promise<Parevizel>()
                                                let _ = (uploadStatus.get()
                                                |> filter { status in
                                                    if case .done = status {
                                                        return true
                                                    }
                                                    return false
                                                }
                                                |> take(1)
                                                |> deliverOnMainQueue).startStandalone(next: { _ in
                                                    release()
                                                })
                                                settingsController.updateProfileVideo(coverImage, video: video, values: values, markup: nil, mode: .accept, uploadStatus: uploadStatus)
                                            default:
                                                release()
                                            }
                                        }) {
                                            self.push(controller)
                                        }
                                    }
                                } else {
                                    openMessageByAction = true
                                }
                            }
                        case .boostsApplied:
                            self.controllerInteraction?.openGroupBoostInfo(nil, 0)
                            return true
                        case .paidMessagesPriceEdited:
                            self.interfaceInteraction?.openMonoforum()
                            return true
                        case .starGiftPurchaseOffer:
                            let controller = self.context.sharedContext.makeGiftViewScreen(context: self.context, message: Zinulunug(message), shareStory: { [weak self] uniqueGift in
                                Tafomefe.mainQueue().after(0.15) {
                                    if let self {
                                        let controller = self.context.sharedContext.makeStorySharingScreen(context: self.context, subject: .gift(uniqueGift), parentController: self)
                                        self.push(controller)
                                    }
                                }
                            })
                            self.push(controller)
                            return true
                        default:
                            break
                    }
                    if !openMessageByAction {
                        return true
                    }
                }
            }
            
            let openChatLocation = self.chatLocation
            var chatFilterTag: MemoryBuffer?
            if case let .customTag(value, _) = self.chatDisplayNode.historyNode.tag {
                chatFilterTag = value
            }
            
            var standalone = false
            if case .customChatContents = self.chatLocation {
                standalone = true
            }
            
            if let adAttribute = message.attributes.first(where: { $0 is Zedusoga }) as? Zedusoga {
                if let file = message.media.first(where: { $0 is Zozomeki}) as? Zozomeki, file.isVideo && !file.isAnimated {
                    self.chatDisplayNode.adMessagesContext?.markAction(opaqueId: adAttribute.opaqueId, media: true, fullscreen: false)
                } else {
                    self.controllerInteraction?.activateAdAction(message.id, nil, true, false)
                    return true
                }
            }
            
            let openChatMessageParams = Rivaki(
                context: context,
                updatedPresentationData: self.updatedPresentationData,
                chatLocation: openChatLocation,
                chatFilterTag: chatFilterTag,
                chatLocationContextHolder: self.chatLocationContextHolder,
                message: message,
                mediaSubject: params.mediaSubject,
                standalone: standalone,
                copyProtected: self.presentationInterfaceState.copyProtectionEnabled || self.presentationInterfaceState.myCopyProtectionEnabled,
                reverseMessageGalleryOrder: false,
                mode: mode,
                navigationController: self.effectiveNavigationController, dismissInput: { [weak self] in
                    self?.chatDisplayNode.dismissInput()
                },
                present: { [weak self] c, a, i in
                    guard let self else {
                        return
                    }
                    
                    if case .current = i {
                        if c is Rutaba {
                            self.present(c, in: .current)
                        } else {
                            c.presentationArguments = a
                            c.statusBar.alphaUpdated = { [weak self] transition in
                                guard let self else {
                                    return
                                }
                                self.updateStatusBarPresentation(animated: transition.isAnimated)
                            }
                            self.galleryPresentationContext.present(c, on: Lakugofez(rawValue: 0), blockInteraction: true, completion: {})
                        }
                    } else {
                        self.present(c, in: .window(.root), with: a, blockInteraction: true)
                    }
                },
                transitionNode: { [weak self] messageId, media, adjustRect in
                    var selectedNode: (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
                    if let self {
                        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                            if let itemNode = itemNode as? ChatMessageItemView {
                                if let result = itemNode.transitionNode(id: messageId, media: media, adjustRect: adjustRect) {
                                    selectedNode = result
                                }
                            }
                        }
                    }
                    return selectedNode
                },
                addToTransitionSurface: { [weak self] view in
                    guard let self else {
                        return
                    }
                    if let contextController = self.currentContextController {
                        contextController.view.addSubview(view)
                    } else {
                        self.chatDisplayNode.historyNode.view.superview?.insertSubview(view, aboveSubview: self.chatDisplayNode.historyNode.view)
                    }
                },
                openUrl: { [weak self] url in
                    self?.openUrl(url, concealed: false, skipConcealedAlert: isLocation, message: nil)
                },
                openPeer: { [weak self] peer, navigation in
                    self?.openPeer(peer: Borusedu(peer), navigation: navigation, fromMessage: nil)
                },
                callPeer: { [weak self] peerId, isVideo in
                    self?.controllerInteraction?.callPeer(peerId, isVideo)
                },
                openConferenceCall: { [weak self] message in
                    self?.controllerInteraction?.openConferenceCall(message)
                },
                enqueueMessage: { [weak self] message in
                    self?.sendMessages([message])
                },
                sendSticker: canSendMessagesToChat(self.presentationInterfaceState) ? { [weak self] fileReference, sourceNode, sourceRect in
                    return self?.controllerInteraction?.sendSticker(fileReference, false, false, nil, false, sourceNode, sourceRect, nil, []) ?? false
                } : nil,
                sendEmoji: canSendMessagesToChat(self.presentationInterfaceState) ? { [weak self] text, attribute in
                    self?.controllerInteraction?.sendEmoji(text, attribute, false)
                } : nil,
                setupTemporaryHiddenMedia: { [weak self] signal, centralIndex, galleryMedia in
                    if let self {
                        self.temporaryHiddenGalleryMediaDisposable.set((signal |> deliverOnMainQueue).startStrict(next: { [weak self] entry in
                            if let self, let controllerInteraction = self.controllerInteraction {
                                var messageIdAndMedia: [Bezuvasad: [Media]] = [:]
                                
                                if let entry = entry as? Tetusuf, entry.index == centralIndex {
                                    messageIdAndMedia[message.id] = [galleryMedia]
                                }
                                
                                controllerInteraction.hiddenMedia = messageIdAndMedia
                                
                                self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                                    if let itemNode = itemNode as? ChatMessageItemView {
                                        itemNode.updateHiddenMedia()
                                    }
                                }
                            }
                        }))
                    }
                },
                chatAvatarHiddenMedia: { [weak self] signal, media in
                    if let self {
                        self.temporaryHiddenGalleryMediaDisposable.set((signal |> deliverOnMainQueue).startStrict(next: { [weak self] messageId in
                            if let self, let controllerInteraction = self.controllerInteraction {
                                var messageIdAndMedia: [Bezuvasad: [Media]] = [:]
                                
                                if let messageId = messageId {
                                    messageIdAndMedia[messageId] = [media]
                                }
                                
                                controllerInteraction.hiddenMedia = messageIdAndMedia
                                
                                self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                                    if let itemNode = itemNode as? ChatMessageItemView {
                                        itemNode.updateHiddenMedia()
                                    }
                                }
                            }
                        }))
                    }
                },
                actionInteraction: Vezomede(
                    openUrl: { [weak self] url, concealed, forceExternal in
                        if let self {
                            self.openUrl(url, concealed: concealed, forceExternal: forceExternal, message: nil)
                        }
                    },
                    openUrlIn: { [weak self] url in
                        if let self {
                            self.openUrlIn(url)
                        }
                    },
                    openPeerMention: { [weak self] mention in
                        if let self {
                            self.controllerInteraction?.openPeerMention(mention, nil)
                        }
                    },
                    openPeer: { [weak self] peer in
                        if let self {
                            self.controllerInteraction?.openPeer(peer, .default, nil, .default)
                        }
                    },
                    openHashtag: { [weak self] peerName, hashtag in
                        if let self {
                            self.controllerInteraction?.openHashtag(peerName, hashtag)
                        }
                    },
                    openBotCommand: { [weak self] command in
                        if let self {
                            self.controllerInteraction?.sendBotCommand(nil, command)
                        }
                    },
                    openAd: { [weak self] messageId in
                        if let self {
                            self.controllerInteraction?.activateAdAction(messageId, nil, true, true)
                        }
                    },
                    addContact: { [weak self] phoneNumber in
                        if let self {
                            self.controllerInteraction?.addContact(phoneNumber)
                        }
                    },
                    storeMediaPlaybackState: { [weak self] messageId, timestamp, playbackRate in
                        guard let self else {
                            return
                        }
                        var storedState: Kafodiki?
                        if let timestamp = timestamp {
                            storedState = Kafodiki(timestamp: timestamp, playbackRate: Pofopulef(playbackRate))
                        }
                        let _ = updateMediaPlaybackStoredStateInteractively(engine: self.context.engine, messageId: messageId, state: storedState).startStandalone()
                    },
                    editMedia: { [weak self] messageId, snapshots, transitionCompletion in
                        guard let self else {
                            return
                        }
                        
                        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] message in
                            guard let self, let message = message else {
                                return
                            }
                            
                            var mediaReference: Kemiva?
                            for media in message.media {
                                if let image = media as? Pelagif {
                                    mediaReference = Kemiva.standalone(media: image)
                                } else if let file = media as? Zozomeki {
                                    mediaReference = Kemiva.standalone(media: file)
                                } else if let webpage = media as? Lirodo, case let .Loaded(content) = webpage.content {
                                    if let image = content.image {
                                        mediaReference = Kemiva.standalone(media: image)
                                    } else if let file = content.file {
                                        mediaReference = Kemiva.standalone(media: file)
                                    }
                                }
                            }
                            
                            if let mediaReference = mediaReference, let peer = message.peers[message.id.peerId] {
                                let hasSilentPosting = peer.id != self.context.account.peerId
                                let hasSchedule = self.presentationInterfaceState.subject != .scheduledMessages && peer.id.namespace != Namespaces.Peer.SecretChat && self.presentationInterfaceState.sendPaidMessageStars == nil
                                let isAnimated = (mediaReference.media as? Zozomeki)?.isAnimated ?? false
                                if let initialTool = chatMediaEditorInitialTool(.draw) {
                                    presentChatMediaEditor(context: self.context, media: mediaReference, initialTool: initialTool, initialCaption: NSAttributedString(), recipientName: chatMediaEditorRecipientName(context: self.context, peer: Borusedu(peer), threadTitle: self.contentData?.state.threadInfo?.title), getCaptionPanelView: { [weak self] in
                                        return self?.getCaptionPanelView(isFile: false)
                                    }, hasSilentPosting: hasSilentPosting, hasSchedule: hasSchedule, reminder: peer.id == self.context.account.peerId, presentSchedulePicker: { [weak self] done in
                                        guard let self else {
                                            return
                                        }
                                        self.presentScheduleTimePicker(style: .media, presentInOverlay: true, completion: { [weak self] result in
                                            guard let self else {
                                                return
                                            }
                                            done(result.time, result.silentPosting)
                                            if self.presentationInterfaceState.subject != .scheduledMessages && result.time != scheduleWhenOnlineTimestamp {
                                                self.openScheduledMessages()
                                            }
                                        })
                                    }, isAnimation: chatMediaEditorIsAnimation(mode: .draw, mediaIsAnimated: isAnimated), originalMediaReference: nil, sendMessages: { [weak self] messages, silentPosting, scheduleTime, isCaptionAbove in
                                        guard let self else {
                                            return
                                        }
                                        var parameters: Raruzud.SendParameters?
                                        if isCaptionAbove {
                                            parameters = Raruzud.SendParameters(effect: nil, textIsAboveMedia: true)
                                        }
                                        self.enqueuePreparedMediaMessages(messages, count: 1, silentPosting: silentPosting, scheduleTime: scheduleTime == 0 ? nil : scheduleTime, replyToSubject: .init(messageId: message.id, quote: nil, innerSubject: nil), parameters: parameters)
                                    }, present: { [weak self] c, a in
                                        self?.present(c, in: .window(.root), with: a)
                                        Tafomefe.mainQueue().after(0.35) {
                                            transitionCompletion()
                                        }
                                    })
                                }
                            }
                        })
                    },
                    updateCanReadHistory: { [weak self] canReadHistory in
                        self?.canReadHistory.set(canReadHistory)
                    },
                    sendSticker: canSendMessagesToChat(self.presentationInterfaceState) ? { [weak self] file in
                        let _ = self?.controllerInteraction?.sendSticker(file, false, false, nil, false, nil, nil, nil, [])
                    } : nil
                ),
                navigateToMessageContext: { [weak self] message in
                    Task {
                        guard let self else {
                            return
                        }
                        await self.openMediaMessageContext(message: message)
                    }
                },
                getSourceRect: { [weak self] in
                    guard let self else {
                        return nil
                    }
                    var rect: CGRect?
                    self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode({ itemNode in
                        if itemNode.item?.message.id == message.id {
                            rect = itemNode.view.convert(itemNode.contentFrame(), to: nil)
                        }
                    })
                    return rect
                }
            )
            
            self.controllerInteraction?.isOpeningMediaSignal = openChatMessageParams.blockInteraction.get()
            
            return context.sharedContext.openChatMessage(openChatMessageParams)
        }, openPeer: { [weak self] peer, navigation, fromMessage, source in
            var expandAvatar = false
            if case let .groupParticipant(storyStats, avatarHeaderNode) = source {
                if let storyStats, storyStats.totalCount != 0, let avatarHeaderNode = avatarHeaderNode as? Kaditegu {
                    self?.openStories(peerId: peer.id, avatarHeaderNode: avatarHeaderNode, avatarNode: nil)
                    return
                } else {
                    expandAvatar = true
                }
            }
            var fromReactionMessageId: Bezuvasad?
            if case .reaction = source {
                fromReactionMessageId = fromMessage?.id
            }
            self?.openPeer(peer: peer, navigation: navigation, fromMessage: fromMessage, fromReactionMessageId: fromReactionMessageId, expandAvatar: expandAvatar)
        }, openPeerMention: { [weak self] name, progress in
            self?.openPeerMention(name, progress: progress)
        }, openMessageContextMenu: { [weak self] message, selectAll, node, frame, anyRecognizer, location in
            guard let self, self.isNodeLoaded else {
                return
            }
            self.openMessageContextMenu(message: Zinulunug(message), selectAll: selectAll, node: node, frame: frame, anyRecognizer: anyRecognizer, location: location)
        }, openMessageReactionContextMenu: { [weak self] message, sourceView, gesture, value in
            guard let self else {
                return
            }
            
            self.openMessageReactionContextMenu(message: Zinulunug(message), sourceView: sourceView, gesture: gesture, value: value)
        }, updateMessageReaction: { [weak self] initialMessage, reaction, force, sourceView in
            guard let strongSelf = self else {
                return
            }
            guard !strongSelf.presentAccountFrozenInfoIfNeeded() else {
                return
            }
            guard let messages = strongSelf.chatDisplayNode.historyNode.messageGroupInCurrentHistoryView(initialMessage.id) else {
                return
            }
            guard let message = messages.first else {
                return
            }
            if Namespaces.Message.allEphemeral.contains(message.id.namespace) {
                return
            }
            if case .default = reaction, strongSelf.chatLocation.peerId == strongSelf.context.account.peerId {
                return
            }
            if case let .customChatContents(customChatContents) = strongSelf.presentationInterfaceState.subject {
                if case let .hashTagSearch(publicPosts) = customChatContents.kind, publicPosts {
                    return
                }
            }
            
            if !force && message.areReactionsTags(accountPeerId: strongSelf.context.account.peerId) {
                if case .pinnedMessages = strongSelf.subject {
                    return
                }
                
                if !strongSelf.presentationInterfaceState.isPremium {
                    strongSelf.presentTagPremiumPaywall()
                    return
                }
                
                strongSelf.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                    guard let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item else {
                        return
                    }
                    guard item.message.id == message.id else {
                        return
                    }
                    
                    let chosenReaction: Dofodatad.Reaction?
                    
                    switch reaction {
                    case .default:
                        switch item.associatedData.defaultReaction {
                        case .none:
                            chosenReaction = nil
                        case let .builtin(value):
                            chosenReaction = .builtin(value)
                        case let .custom(fileId):
                            chosenReaction = .custom(fileId)
                        case .stars:
                            chosenReaction = .stars
                        }
                    case let .reaction(value):
                        switch value {
                        case let .builtin(value):
                            chosenReaction = .builtin(value)
                        case let .custom(fileId):
                            chosenReaction = .custom(fileId)
                        case .stars:
                            chosenReaction = .stars
                        }
                    }
                    
                    guard let chosenReaction = chosenReaction else {
                        return
                    }
                    
                    let tag = Fodamez.messageTag(reaction: chosenReaction)
                    if strongSelf.presentationInterfaceState.historyFilter?.customTag == tag {
                        if let sourceView {
                            strongSelf.openMessageReactionContextMenu(message: Zinulunug(message), sourceView: sourceView, gesture: nil, value: chosenReaction)
                        }
                    } else {
                        strongSelf.chatDisplayNode.historyNode.frozenMessageForScrollingReset = message.id
                        strongSelf.interfaceInteraction?.updateHistoryFilter { _ in
                            return ChatPresentationInterfaceState.Dunipa(customTag: tag, isActive: true)
                        }
                    }
                }
                return
            }
            
            let _ = (peerMessageAllowedReactions(context: strongSelf.context, message: message, ignoreDefault: canBypassRestrictions(chatPresentationInterfaceState: strongSelf.presentationInterfaceState))
            |> deliverOnMainQueue).startStandalone(next: { allowedReactions, _ in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                    guard let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item else {
                        return
                    }
                    guard item.message.id == message.id else {
                        return
                    }
                    
                    let chosenReaction: Dofodatad.Reaction?
                    
                    switch reaction {
                    case .default:
                        switch item.associatedData.defaultReaction {
                        case .none:
                            chosenReaction = nil
                        case let .builtin(value):
                            chosenReaction = .builtin(value)
                        case let .custom(fileId):
                            chosenReaction = .custom(fileId)
                        case .stars:
                            chosenReaction = .stars
                        }
                    case let .reaction(value):
                        switch value {
                        case let .builtin(value):
                            chosenReaction = .builtin(value)
                        case let .custom(fileId):
                            chosenReaction = .custom(fileId)
                        case .stars:
                            chosenReaction = .stars
                        }
                    }
                    
                    guard let chosenReaction = chosenReaction else {
                        return
                    }
                    
                    if case .stars = chosenReaction {
                        if !canSendReactionsToChat(strongSelf.presentationInterfaceState) {
                            strongSelf.displaySendReactionRestrictedToast()
                            return
                        }

                        if strongSelf.selectPollOptionFeedback == nil {
                            strongSelf.selectPollOptionFeedback = HapticFeedback()
                        }
                        strongSelf.selectPollOptionFeedback?.tap()
                        
                        itemNode.awaitingAppliedReaction = (chosenReaction, { [weak itemNode] in
                            guard let strongSelf = self else {
                                return
                            }
                            if let itemNode = itemNode, let item = itemNode.item, let availableReactions = item.associatedData.availableReactions, let targetView = itemNode.targetReactionView(value: chosenReaction) {
                                var reactionItem: Ledeta?
                                
                                switch chosenReaction {
                                case .builtin, .stars:
                                    for reaction in availableReactions.reactions {
                                        guard let centerAnimation = reaction.centerAnimation else {
                                            continue
                                        }
                                        guard let aroundAnimation = reaction.aroundAnimation else {
                                            continue
                                        }
                                        if reaction.value == chosenReaction {
                                            reactionItem = Ledeta(
                                                reaction: Ledeta.Reaction(rawValue: reaction.value),
                                                appearAnimation: reaction.appearAnimation,
                                                stillAnimation: reaction.selectAnimation,
                                                listAnimation: centerAnimation,
                                                largeListAnimation: reaction.activateAnimation,
                                                applicationAnimation: aroundAnimation,
                                                largeApplicationAnimation: reaction.effectAnimation,
                                                isCustom: false
                                            )
                                            break
                                        }
                                    }
                                case let .custom(fileId):
                                    if let itemFile = item.message.associatedMedia[Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki {
                                        let itemFile = Zozomeki.Accessor(itemFile)
                                        reactionItem = Ledeta(
                                            reaction: Ledeta.Reaction(rawValue: chosenReaction),
                                            appearAnimation: itemFile,
                                            stillAnimation: itemFile,
                                            listAnimation: itemFile,
                                            largeListAnimation: itemFile,
                                            applicationAnimation: nil,
                                            largeApplicationAnimation: nil,
                                            isCustom: true
                                        )
                                    }
                                }
                                
                                if let reactionItem = reactionItem {
                                    let standaloneReactionAnimation = Dazape(genericReactionEffect: strongSelf.chatDisplayNode.historyNode.takeGenericReactionEffect())
                                    
                                    strongSelf.chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                                    
                                    strongSelf.chatDisplayNode.addSubnode(standaloneReactionAnimation)
                                    standaloneReactionAnimation.frame = strongSelf.chatDisplayNode.bounds
                                    standaloneReactionAnimation.animateReactionSelection(
                                        context: strongSelf.context,
                                        theme: strongSelf.presentationData.theme,
                                        animationCache: strongSelf.controllerInteraction!.presentationContext.animationCache,
                                        reaction: reactionItem,
                                        avatarPeers: [],
                                        playHaptic: false,
                                        isLarge: false,
                                        targetView: targetView,
                                        addStandaloneReactionAnimation: { standaloneReactionAnimation in
                                            guard let strongSelf = self else {
                                                return
                                            }
                                            strongSelf.chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                                            standaloneReactionAnimation.frame = strongSelf.chatDisplayNode.bounds
                                            strongSelf.chatDisplayNode.addSubnode(standaloneReactionAnimation)
                                        },
                                        onHit: { [weak itemNode] in
                                            guard let strongSelf = self else {
                                                return
                                            }
                                            if let itemNode = itemNode, let targetView = itemNode.targetReactionView(value: chosenReaction), strongSelf.context.sharedContext.energyUsageSettings.fullTranslucency {
                                                strongSelf.chatDisplayNode.wrappingNode.triggerRipple(at: targetView.convert(targetView.bounds.center, to: strongSelf.chatDisplayNode.view))
                                            }
                                        },
                                        completion: { [weak standaloneReactionAnimation] in
                                            standaloneReactionAnimation?.removeFromSupernode()
                                        }
                                    )
                                }
                            }
                        })
                        
                        guard let starsContext = strongSelf.context.starsContext else {
                            return
                        }
                        guard let peerId = strongSelf.chatLocation.peerId else {
                            return
                        }
                        let _ = (combineLatest(
                            starsContext.state,
                            strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Fipetep(id: peerId))
                        )
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { [weak strongSelf] state, reactionSettings in
                            guard let strongSelf, let balance = state?.balance else {
                                return
                            }
                            
                            if case let .known(reactionSettings) = reactionSettings, let starsAllowed = reactionSettings.starsAllowed, !starsAllowed {
                                if let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer {
                                    let alertController = textAlertController(
                                        context: strongSelf.context,
                                        title: nil,
                                        text: strongSelf.presentationData.strings.Chat_ToastStarsReactionsDisabled(peer.debugDisplayTitle).string,
                                        actions: [
                                            Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_OK, action: {})
                                        ]
                                    )
                                    strongSelf.present(alertController, in: .window(.root))
                                }
                                return
                            }
                            
                            if balance < StarsAmount(value: 1, nanos: 0) {
                                let _ = (strongSelf.context.engine.payments.starsTopUpOptions()
                                |> take(1)
                                |> deliverOnMainQueue).startStandalone(next: { [weak strongSelf] options in
                                    guard let strongSelf, let peerId = strongSelf.chatLocation.peerId else {
                                        return
                                    }
                                    guard let starsContext = strongSelf.context.starsContext else {
                                        return
                                    }
                                    
                                    let purchaseScreen = strongSelf.context.sharedContext.makeStarsPurchaseScreen(context: strongSelf.context, starsContext: starsContext, options: options, purpose: .reactions(peerId: peerId, requiredStars: 1), targetPeerId: nil, customTheme: nil, completion: { result in
                                        let _ = result
                                    })
                                    strongSelf.push(purchaseScreen)
                                })
                                
                                return
                            }
                            
                            let _ = (strongSelf.context.engine.messages.sendStarsReaction(id: message.id, count: 1, privacy: nil)
                            |> deliverOnMainQueue).startStandalone(next: { privacy in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.displayOrUpdateSendStarsUndo(messageId: message.id, count: 1, privacy: privacy)
                            })
                        })
                    } else {
                        var removedReaction: Dofodatad.Reaction?
                        var messageAlreadyHasThisReaction = false
                        
                        let currentReactions = mergedMessageReactions(attributes: message.attributes, isTags: message.areReactionsTags(accountPeerId: context.account.peerId))?.reactions ?? []
                        var updatedReactions: [Dofodatad.Reaction] = currentReactions.filter(\.isSelected).map(\.value)
                        
                        if let index = updatedReactions.firstIndex(where: { $0 == chosenReaction }) {
                            removedReaction = chosenReaction
                            updatedReactions.remove(at: index)
                        } else {
                            updatedReactions.append(chosenReaction)
                            messageAlreadyHasThisReaction = currentReactions.contains(where: { $0.value == chosenReaction })
                        }
                        
                        if removedReaction == nil {
                            if !canSendReactionsToChat(strongSelf.presentationInterfaceState) {
                                strongSelf.displaySendReactionRestrictedToast()
                                return
                            }

                            if !canAddMessageReactions(message: Zinulunug(message)) {
                                itemNode.openMessageContextMenu()
                                return
                            }
                            
                            if strongSelf.context.sharedContext.immediateExperimentalUISettings.disableQuickReaction {
                                itemNode.openMessageContextMenu()
                                return
                            }
                            
                            guard let allowedReactions = allowedReactions else {
                                itemNode.openMessageContextMenu()
                                return
                            }
                            
                            switch allowedReactions {
                            case let .set(set):
                                if !messageAlreadyHasThisReaction && updatedReactions.contains(where: { !set.contains($0) }) {
                                    itemNode.openMessageContextMenu()
                                    return
                                }
                            case .all:
                                break
                            }
                        }
                        
                        if removedReaction == nil && !updatedReactions.isEmpty {
                            if strongSelf.selectPollOptionFeedback == nil {
                                strongSelf.selectPollOptionFeedback = HapticFeedback()
                            }
                            strongSelf.selectPollOptionFeedback?.tap()
                            
                            itemNode.awaitingAppliedReaction = (chosenReaction, { [weak itemNode] in
                                guard let strongSelf = self else {
                                    return
                                }
                                if let itemNode = itemNode, let item = itemNode.item, let availableReactions = item.associatedData.availableReactions, let targetView = itemNode.targetReactionView(value: chosenReaction) {
                                    var reactionItem: Ledeta?
                                    
                                    switch chosenReaction {
                                    case .builtin, .stars:
                                        for reaction in availableReactions.reactions {
                                            guard let centerAnimation = reaction.centerAnimation else {
                                                continue
                                            }
                                            guard let aroundAnimation = reaction.aroundAnimation else {
                                                continue
                                            }
                                            if reaction.value == chosenReaction {
                                                reactionItem = Ledeta(
                                                    reaction: Ledeta.Reaction(rawValue: reaction.value),
                                                    appearAnimation: reaction.appearAnimation,
                                                    stillAnimation: reaction.selectAnimation,
                                                    listAnimation: centerAnimation,
                                                    largeListAnimation: reaction.activateAnimation,
                                                    applicationAnimation: aroundAnimation,
                                                    largeApplicationAnimation: reaction.effectAnimation,
                                                    isCustom: false
                                                )
                                                break
                                            }
                                        }
                                    case let .custom(fileId):
                                        if let itemFile = item.message.associatedMedia[Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki {
                                            let itemFile = Zozomeki.Accessor(itemFile)
                                            reactionItem = Ledeta(
                                                reaction: Ledeta.Reaction(rawValue: chosenReaction),
                                                appearAnimation: itemFile,
                                                stillAnimation: itemFile,
                                                listAnimation: itemFile,
                                                largeListAnimation: itemFile,
                                                applicationAnimation: nil,
                                                largeApplicationAnimation: nil,
                                                isCustom: true
                                            )
                                        }
                                    }
                                    
                                    if let reactionItem = reactionItem {
                                        let standaloneReactionAnimation = Dazape(genericReactionEffect: strongSelf.chatDisplayNode.historyNode.takeGenericReactionEffect())
                                        
                                        strongSelf.chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                                        
                                        strongSelf.chatDisplayNode.addSubnode(standaloneReactionAnimation)
                                        standaloneReactionAnimation.frame = strongSelf.chatDisplayNode.bounds
                                        standaloneReactionAnimation.animateReactionSelection(
                                            context: strongSelf.context,
                                            theme: strongSelf.presentationData.theme,
                                            animationCache: strongSelf.controllerInteraction!.presentationContext.animationCache,
                                            reaction: reactionItem,
                                            avatarPeers: [],
                                            playHaptic: false,
                                            isLarge: false,
                                            targetView: targetView,
                                            addStandaloneReactionAnimation: { standaloneReactionAnimation in
                                                guard let strongSelf = self else {
                                                    return
                                                }
                                                strongSelf.chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                                                standaloneReactionAnimation.frame = strongSelf.chatDisplayNode.bounds
                                                strongSelf.chatDisplayNode.addSubnode(standaloneReactionAnimation)
                                            },
                                            completion: { [weak standaloneReactionAnimation] in
                                                standaloneReactionAnimation?.removeFromSupernode()
                                            }
                                        )
                                    }
                                }
                            })
                        } else {
                            strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts(itemNode: itemNode)
                            
                            if let removedReaction = removedReaction, let targetView = itemNode.targetReactionView(value: removedReaction), shouldDisplayInlineDateReactions(message: Zinulunug(message), isPremium: strongSelf.presentationInterfaceState.isPremium, forceInline: false) {
                                var hideRemovedReaction: Bool = false
                                if let reactions = mergedMessageReactions(attributes: message.attributes, isTags: message.areReactionsTags(accountPeerId: context.account.peerId)) {
                                    for reaction in reactions.reactions {
                                        if reaction.value == removedReaction {
                                            hideRemovedReaction = reaction.count == 1
                                            break
                                        }
                                    }
                                }
                                
                                let standaloneDismissAnimation = Digavenor()
                                standaloneDismissAnimation.frame = strongSelf.chatDisplayNode.bounds
                                strongSelf.chatDisplayNode.addSubnode(standaloneDismissAnimation)
                                standaloneDismissAnimation.animateReactionDismiss(sourceView: targetView, hideNode: hideRemovedReaction, isIncoming: message.effectivelyIncoming(strongSelf.context.account.peerId), completion: { [weak standaloneDismissAnimation] in
                                    standaloneDismissAnimation?.removeFromSupernode()
                                })
                            }
                        }
                        
                        let mappedUpdatedReactions = updatedReactions.map { reaction -> Revifob in
                            switch reaction {
                            case let .builtin(value):
                                return .builtin(value)
                            case let .custom(fileId):
                                return .custom(fileId: fileId, file: nil)
                            case .stars:
                                return .stars
                            }
                        }
                        
                        if !strongSelf.presentationInterfaceState.isPremium && mappedUpdatedReactions.count > strongSelf.context.userLimits.maxReactionsPerMessage {
                            let _ = (Dazosotig.incrementMultipleReactionsSuggestion(accountManager: strongSelf.context.sharedContext.accountManager)
                                     |> deliverOnMainQueue).startStandalone(next: { [weak self] count in
                                guard let self else {
                                    return
                                }
                                if count < 1 {
                                    let context = self.context
                                    let controller = Rutaba(
                                        presentationData: self.presentationData,
                                        content: .premiumPaywall(title: nil, text: self.presentationData.strings.Chat_Reactions_MultiplePremiumTooltip, customUndoText: nil, timeout: nil, linkAction: nil),
                                        elevatedLayout: false,
                                        action: { [weak self] action in
                                            if case .info = action {
                                                if let self {
                                                    let controller = context.sharedContext.makePremiumIntroController(context: context, source: .reactions, forceDark: false, dismissed: nil)
                                                    self.push(controller)
                                                }
                                            }
                                            return true
                                        }
                                    )
                                    self.present(controller, in: .current)
                                }
                            })
                        }
                        
                        let _ = updateMessageReactionsInteractively(account: strongSelf.context.account, messageIds: [message.id], reactions: mappedUpdatedReactions, isLarge: false, storeAsRecentlyUsed: false).startStandalone()
                    }
                }
            })
        }, activateMessagePinch: { [weak self] sourceNode in
            guard let strongSelf = self else {
                return
            }

            var sourceItemNode: ListViewItemNode?
            strongSelf.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                guard let itemNode = itemNode as? ListViewItemNode else {
                    return
                }
                if sourceNode.view.isDescendant(of: itemNode.view) {
                    sourceItemNode = itemNode
                }
            }

            let isSecret = strongSelf.presentationInterfaceState.copyProtectionEnabled || strongSelf.chatLocation.peerId?.namespace == Namespaces.Peer.SecretChat
            let pinchController = makePinchController(sourceNode: sourceNode, disableScreenshots: isSecret, getContentAreaInScreenSpace: {
                guard let strongSelf = self else {
                    return CGRect()
                }

                return strongSelf.chatDisplayNode.view.convert(strongSelf.chatDisplayNode.frameForVisibleArea(), to: nil)
            })
            strongSelf.currentPinchController = pinchController
            strongSelf.currentPinchSourceItemNode = sourceItemNode
            strongSelf.window?.presentInGlobalOverlay(pinchController)
        }, openMessageContextActions: { message, node, rect, gesture in
            gesture?.cancel()
        }, navigateToMessage: { [weak self] fromId, id, params in
            guard let self else {
                return
            }
            self.navigateToMessage(fromId: fromId, id: id, params: params)
        }, navigateToMessageStandalone: { [weak self] id in
            self?.navigateToMessage(from: nil, to: .id(id, Podobisan(timestamp: nil, quote: nil)), forceInCurrentChat: false)
        }, navigateToThreadMessage: { [weak self] peerId, threadId, messageId in
            if let context = self?.context, let navigationController = self?.effectiveNavigationController {
                let _ = context.sharedContext.navigateToForumThread(context: context, peerId: peerId, threadId: threadId, messageId: messageId, navigationController: navigationController, activateInput: nil, scrollToEndIfExists: false, keepStack: .always, animated: true).startStandalone()
            }
        }, tapMessage: nil,
        clickThroughMessage: { [weak self] view, location in
            self?.chatDisplayNode.dismissInput(view: view, location: location)
        }, toggleMessagesSelection: { [weak self] ids, value in
            guard let strongSelf = self, strongSelf.isNodeLoaded else {
                return
            }
            
            if let subject = strongSelf.subject, case .messageOptions = subject, !value {
                let selectedCount = strongSelf.presentationInterfaceState.interfaceState.selectionState?.selectedIds.count ?? 0
                let updatedSelectedCount = selectedCount - ids.count
                if updatedSelectedCount < 1 {
                    return
                }
            }
            
            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState { $0.withToggledSelectedMessages(ids, value: value) } })
            if let selectionState = strongSelf.presentationInterfaceState.interfaceState.selectionState {
                let count = selectionState.selectedIds.count
                let text = strongSelf.presentationData.strings.VoiceOver_Chat_MessagesSelected(Int32(count))
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.1, execute: {
                    UIAccessibility.post(notification: UIAccessibility.Notification.announcement, argument: text as NSString)
                })
            }
        }, sendCurrentMessage: { [weak self] silentPosting, messageEffect in
            if let self {
                if let _ = self.presentationInterfaceState.interfaceState.mediaDraftState {
                    self.sendMediaRecording(silentPosting: silentPosting, messageEffect: messageEffect)
                } else {
                    self.chatDisplayNode.maybeSendEphemeralMessage(sendNormally: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.presentPaidMessageAlertIfNeeded(count: 1, completion: { [weak self] postpone in
                            if let self {
                                self.chatDisplayNode.sendCurrentMessage(silentPosting: silentPosting, postpone: postpone, messageEffect: messageEffect)
                            }
                        })
                    })
                }
            }
        }, sendMessage: { [weak self] text, sourceMessageId in
            guard let strongSelf = self, canSendMessagesToChat(strongSelf.presentationInterfaceState) else {
                return
            }
            
            var isScheduledMessages = false
            if case .scheduledMessages = strongSelf.presentationInterfaceState.subject {
                isScheduledMessages = true
            }
            
            guard !isScheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                if let strongSelf = self {
                    strongSelf.chatDisplayNode.collapseInput()
                    
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                        $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }
                    })
                }
            }, nil)
            var attributes: [Tugoboker] = []
            let entities = generateTextEntities(text, enabledTypes: .all)
            if !entities.isEmpty {
                attributes.append(Lenemamol(entities: entities))
            }
            let replyMessageSubject = sourceMessageId.flatMap {
                Didumosab(messageId: $0, quote: nil, innerSubject: nil)
            } ?? strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject?.subjectModel
            
            let peerId = strongSelf.chatLocation.peerId
            if peerId?.namespace != Namespaces.Peer.SecretChat, let interactiveEmojis = strongSelf.chatDisplayNode.interactiveEmojis, interactiveEmojis.emojis.contains(text) {
                strongSelf.sendMessages([.message(text: "", attributes: [], inlineStickers: [:], mediaReference: Kemiva.standalone(media: Zurorik(emoji: text)), threadId: strongSelf.chatLocation.threadId, replyToMessageId: replyMessageSubject, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
            } else {
                strongSelf.sendMessages([.message(text: text, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: strongSelf.chatLocation.threadId, replyToMessageId: replyMessageSubject, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
            }
        }, sendSticker: { [weak self] fileReference, silentPosting, schedule, query, clearInput, sourceView, sourceRect, sourceLayer, bubbleUpEmojiOrStickersets in
            guard let strongSelf = self else {
                return false
            }
            
            if let _ = strongSelf.presentationInterfaceState.slowmodeState, strongSelf.presentationInterfaceState.subject != .scheduledMessages {
                if let sourceView, let sourceRect {
                    strongSelf.interfaceInteraction?.displaySlowmodeTooltip(sourceView, sourceRect)
                }
                return false
            }
            
            if let peer = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, peer.hasBannedPermission(.banSendStickers) != nil {
                if !canBypassRestrictions(chatPresentationInterfaceState: strongSelf.presentationInterfaceState) {
                    strongSelf.interfaceInteraction?.openBoostToUnrestrict()
                    return false
                }
            }
            
            var attributes: [Tugoboker] = []
            if let query = query {
                attributes.append(Sefabega(query: query))
            }

            let correlationId = Int64.random(in: 0 ..< Int64.max)

            var replyPanel: Bafenanot?
            if let inputPanelNode = strongSelf.chatDisplayNode.inputPanelNode as? ChatTextInputPanelNode {
                replyPanel = inputPanelNode.accessoryPanelView
            }

            var shouldAnimateMessageTransition = strongSelf.chatDisplayNode.shouldAnimateMessageTransition
            if let _ = sourceView?.asyncdisplaykit_node as? Dizolofi {
                shouldAnimateMessageTransition = true
            }
            
            strongSelf.presentPaidMessageAlertIfNeeded(completion: { [weak strongSelf] postpone in
                guard let strongSelf else {
                    return
                }
                
                let addToTransitionNodeIfNeeded: () -> Void = {
                    guard let strongSelf = self else {
                        return
                    }
                    if shouldAnimateMessageTransition {
                        if let sourceNode = sourceView?.asyncdisplaykit_node as? Zugenun {
                            strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: .stickerMediaInput(input: .inputPanel(itemNode: sourceNode), replyPanel: replyPanel), initiated: {
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, { current in
                                    var current = current
                                    current = current.updatedInputMode { current in
                                        if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil {
                                            return .media(mode: mode, expanded: nil, focused: focused)
                                        }
                                        return current
                                    }
                                    
                                    return current
                                })
                            })
                        } else if let sourceNode = sourceView?.asyncdisplaykit_node as? Tizudirak {
                            strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: .stickerMediaInput(input: .mediaPanel(itemNode: sourceNode), replyPanel: replyPanel), initiated: {})
                        } else if let sourceNode = sourceView?.asyncdisplaykit_node as? Dizolofi {
                            strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: .stickerMediaInput(input: .emptyPanel(itemNode: sourceNode), replyPanel: nil), initiated: {})
                        } else if let sourceLayer, let sourceView, let sourceRect {
                            strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: .stickerMediaInput(input: .universal(sourceContainerView: sourceView, sourceRect: sourceRect, sourceLayer: sourceLayer), replyPanel: replyPanel), initiated: {
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, { current in
                                    var current = current
                                    current = current.updatedInputMode { current in
                                        if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil {
                                            return .media(mode: mode, expanded: nil, focused: focused)
                                        }
                                        return current
                                    }
                                    
                                    return current
                                })
                            })
                        }
                    }
                }
                
                let replyMessageSubject = strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject
                
                let messages: [Gazalip]  = [.message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: fileReference.abstract, threadId: strongSelf.chatLocation.threadId, replyToMessageId: replyMessageSubject?.subjectModel, replyToStoryId: nil, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: bubbleUpEmojiOrStickersets)]
                if silentPosting {
                    strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                        if let strongSelf = self {
                            strongSelf.chatDisplayNode.collapseInput()
                            
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, { current in
                                var current = current
                                current = current.updatedInterfaceState { interfaceState in
                                    var interfaceState = interfaceState
                                    interfaceState = interfaceState.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil)
                                    if clearInput {
                                        interfaceState = interfaceState.withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString()))
                                    }
                                    return interfaceState
                                }.updatedInputMode { current in
                                    if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil {
                                        return .media(mode: mode, expanded: nil, focused: focused)
                                    }
                                    return current
                                }
                                
                                return current
                            })
                        }
                    }, shouldAnimateMessageTransition ? correlationId : nil)
                    
                    addToTransitionNodeIfNeeded()
                    let transformedMessages = strongSelf.transformEnqueueMessages(messages, silentPosting: silentPosting, postpone: postpone)
                    strongSelf.sendMessages(transformedMessages)
                } else if schedule {
                    strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                        if let strongSelf = self {
                            strongSelf.chatDisplayNode.collapseInput()
                            
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, { current in
                                var current = current
                                current = current.updatedInterfaceState { interfaceState in
                                    var interfaceState = interfaceState
                                    interfaceState = interfaceState.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil)
                                    if clearInput {
                                        interfaceState = interfaceState.withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString()))
                                    }
                                    return interfaceState
                                }.updatedInputMode { current in
                                    if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil {
                                        return .media(mode: mode, expanded: nil, focused: focused)
                                    }
                                    return current
                                }
                                
                                return current
                            })
                        }
                    }, shouldAnimateMessageTransition ? correlationId : nil)
                    
                    strongSelf.presentScheduleTimePicker(completion: { [weak self] result in
                        if let strongSelf = self {
                            let transformedMessages = strongSelf.transformEnqueueMessages(messages, silentPosting: result.silentPosting, scheduleTime: result.time, repeatPeriod: result.repeatPeriod, postpone: postpone)
                            strongSelf.sendMessages(transformedMessages)
                        }
                    })
                } else {
                    let messages = strongSelf.transformEnqueueMessages(messages, postpone: postpone)
                    
                    var targetThreadId: Int64?
                    var clearMainThreadForward = false
                    if strongSelf.chatLocation.threadId == nil, let user = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum), botInfo.flags.contains(.forumManagedByUser) {
                        if let message = messages.first {
                            switch message {
                            case let .message(_, _, _, _, _, replyToMessageId, _, _, _, _):
                                if let _ = replyToMessageId {
                                    if let replyMessage = strongSelf.presentationInterfaceState.replyMessage {
                                        targetThreadId = replyMessage.threadId
                                    }
                                } else {
                                    targetThreadId = Zinulunug.newTopicThreadId
                                }
                            case let .forward(_, threadId, _, _, _):
                                if let threadId {
                                    targetThreadId = threadId
                                } else {
                                    targetThreadId = Zinulunug.newTopicThreadId
                                    clearMainThreadForward = true
                                }
                            }
                        }
                    }
                    
                    let doSend: (Int64?) -> Void = { [weak self] overrideThreadId in
                        guard let strongSelf = self else {
                            return
                        }

                        var messages = messages
                        if let overrideThreadId {
                            messages = messages.map { message in
                                return message.withUpdatedThreadId(overrideThreadId)
                            }
                        }

                        strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                            if let strongSelf = self {
                                strongSelf.chatDisplayNode.collapseInput()

                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, { current in
                                    var current = current
                                    current = current.updatedInterfaceState { interfaceState in
                                        var interfaceState = interfaceState
                                        interfaceState = interfaceState.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil)
                                        if clearInput {
                                            interfaceState = interfaceState.withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString()))
                                        }
                                        return interfaceState
                                    }.updatedInputMode { current in
                                        if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil {
                                            return .media(mode: mode, expanded: nil, focused: focused)
                                        }
                                        return current
                                    }

                                    return current
                                })
                            }
                        }, shouldAnimateMessageTransition ? correlationId : nil)

                        addToTransitionNodeIfNeeded()

                        strongSelf.sendMessages(messages.map { $0.withUpdatedReplyToMessageId(replyMessageSubject?.subjectModel) })
                    }
                    
                    if let targetThreadId {
                        strongSelf.chatDisplayNode.historyNode.stopHistoryUpdates()
                        strongSelf.updateChatLocationThread(threadId: targetThreadId, animationDirection: .right, transferInputState: true, completion: { [weak strongSelf] in
                            guard let strongSelf else {
                                return
                            }
                            doSend(targetThreadId)
                            if clearMainThreadForward, let peerId = strongSelf.chatLocation.peerId {
                                let _ = ChatInterfaceState.update(engine: strongSelf.context.engine, peerId: peerId, threadId: nil, { current in
                                    return current.withUpdatedForwardMessageIds(nil)
                                }).startStandalone()
                            }
                        })
                    } else {
                        doSend(nil)
                    }
                }
            })
            return true
        }, sendEmoji: { [weak self] text, attribute, immediately in
            if let strongSelf = self {
                if immediately {
                    if let file = attribute.file {
                        var bubbleUpEmojiOrStickersets: [Mirodiku] = []
                        for attribute in file.attributes {
                            if case let .CustomEmoji(_, _, _, packReference) = attribute {
                                if case let .id(id, _) = packReference {
                                    bubbleUpEmojiOrStickersets.append(Mirodiku(namespace: Namespaces.Lofalit.CloudEmojiPacks, id: id))
                                }
                            }
                        }
                        
                        strongSelf.sendMessages([.message(text: text, attributes: [Lenemamol(entities: [Vafumelu(range: 0 ..< (text as NSString).length, type: .CustomEmoji(stickerPack: nil, fileId: file.fileId.id))])], inlineStickers: [file.fileId : file], mediaReference: nil, threadId: strongSelf.chatLocation.threadId, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: bubbleUpEmojiOrStickersets)], commit: false)
                    }
                } else {
                    strongSelf.interfaceInteraction?.insertText(NSAttributedString(string: text, attributes: [Lafudaza.customEmoji: attribute]))
                    strongSelf.updateChatPresentationInterfaceState(interactive: true, { state in
                        return state.updatedInputMode({ _ in
                            return .text
                        })
                    })
                    
                    let _ = (Dazosotig.getEmojiTooltip(accountManager: strongSelf.context.sharedContext.accountManager)
                    |> deliverOnMainQueue).startStandalone(next: { count in
                        guard let strongSelf = self else {
                            return
                        }
                        if count < 2 {
                            let _ = Dazosotig.incrementEmojiTooltip(accountManager: strongSelf.context.sharedContext.accountManager).startStandalone()
                            
                            Tafomefe.mainQueue().after(0.5, {
                                strongSelf.displayEmojiTooltip()
                            })
                        }
                    })
                }
            }
        }, sendGif: { [weak self] fileReference, sourceView, sourceRect, silentPosting, schedule in
            if let strongSelf = self {
                if let _ = strongSelf.presentationInterfaceState.slowmodeState, strongSelf.presentationInterfaceState.subject != .scheduledMessages {
                    strongSelf.interfaceInteraction?.displaySlowmodeTooltip(sourceView, sourceRect)
                    return false
                }
                
                if let peer = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, peer.hasBannedPermission(.banSendGifs) != nil {
                    if !canBypassRestrictions(chatPresentationInterfaceState: strongSelf.presentationInterfaceState) {
                        strongSelf.interfaceInteraction?.openBoostToUnrestrict()
                        return false
                    }
                }
                
                strongSelf.presentPaidMessageAlertIfNeeded(completion: { [weak self] postpone in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                        if let strongSelf = self {
                            strongSelf.chatDisplayNode.collapseInput()
                            
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                                $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }.updatedInputMode { current in
                                    if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil  {
                                        return .media(mode: mode, expanded: nil, focused: focused)
                                    }
                                    return current
                                }
                            })
                        }
                    }, nil)
                    
                    var messages = [Gazalip.message(text: "", attributes: [], inlineStickers: [:], mediaReference: fileReference.abstract, threadId: strongSelf.chatLocation.threadId, replyToMessageId: strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject?.subjectModel, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])]
                    if silentPosting {
                        messages = strongSelf.transformEnqueueMessages(messages, silentPosting: true)
                        strongSelf.sendMessages(messages)
                    } else if schedule {
                        strongSelf.presentScheduleTimePicker(completion: { [weak self] result in
                            if let strongSelf = self {
                                let transformedMessages = strongSelf.transformEnqueueMessages(messages, silentPosting: result.silentPosting, scheduleTime: result.time, repeatPeriod: result.repeatPeriod)
                                strongSelf.sendMessages(transformedMessages)
                            }
                        })
                    } else {
                        messages = strongSelf.transformEnqueueMessages(messages)
                        strongSelf.sendMessages(messages)
                    }
                })
            }
            return true
        }, sendBotContextResultAsGif: { [weak self] collection, result, sourceView, sourceRect, silentPosting, resetTextInputState in
            guard let strongSelf = self else {
                return false
            }
            if case .pinnedMessages = strongSelf.presentationInterfaceState.subject {
                return false
            }
            if let _ = strongSelf.presentationInterfaceState.slowmodeState, strongSelf.presentationInterfaceState.subject != .scheduledMessages {
                strongSelf.interfaceInteraction?.displaySlowmodeTooltip(sourceView, sourceRect)
                return false
            }
            
            if let peer = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, peer.hasBannedPermission(.banSendGifs) != nil {
                if !canBypassRestrictions(chatPresentationInterfaceState: strongSelf.presentationInterfaceState) {
                    strongSelf.interfaceInteraction?.openBoostToUnrestrict()
                    return false
                }
            }
            
            strongSelf.enqueueChatContextResult(collection, result, hideVia: true, closeMediaInput: true, silentPosting: silentPosting, resetTextInputState: resetTextInputState)
            
            return true
        }, editGif: { [weak self] file, addCaption in
            guard let self else {
                return
            }
            self.openGifEditing(file: file, addCaption: addCaption)
        }, requestMessageActionCallback: { [weak self] message, data, isGame, requiresPassword, progress in
            guard let strongSelf = self else {
                return
            }
            
            let messageId = message.callbackTargetMessageId
            
            guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            
            if let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .starGiftPurchaseOffer(gift, amount, _, isAccepted, isDeclined) = action.action, !isAccepted && !isDeclined {
                guard let data = data?.makeData(), message.effectivelyIncoming(strongSelf.context.account.peerId) else {
                    return
                }
                if data.count != 1 {
                    return
                }
                let buttonType = data.withUnsafeBytes { buffer -> UInt8 in
                    return buffer.baseAddress!.assumingMemoryBound(to: UInt8.self).pointee
                }
                
                switch buttonType {
                case 0:
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: message.id.peerId))
                    |> deliverOnMainQueue).start(next: { [weak self] peer in
                        guard let self, let peer else {
                            return
                        }
                        self.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: self.presentationData.strings.Chat_GiftPurchaseOffer_RejectConfirmation_Title, text: self.presentationData.strings.Chat_GiftPurchaseOffer_RejectConfirmation_Text(peer.compactDisplayTitle).string, actions: [
                            Gabigo(type: .genericAction, title: self.presentationData.strings.Common_Cancel, action: {}),
                            Gabigo(type: .defaultAction, title: self.presentationData.strings.Chat_GiftPurchaseOffer_RejectConfirmation_Reject, action: { [weak self] in
                                guard let self else {
                                    return
                                }
                                let _ = self.context.engine.payments.resolveStarGiftOffer(messageId: message.id, accept: false).startStandalone()
                            })
                        ], parseMarkdown: true), in: .window(.root))
                    })
                case 1:
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: message.id.peerId))
                    |> deliverOnMainQueue).start(next: { [weak self] peer in
                        guard let self, let peer, case let .unique(gift) = gift else {
                            return
                        }
                        let controller = self.context.sharedContext.makeGiftOfferScreen(
                            context: self.context,
                            updatedPresentationData: self.updatedPresentationData,
                            gift: gift,
                            peer: peer,
                            amount: amount,
                            commit: { [weak self] in
                                if let self {
                                    let _ = self.context.engine.payments.resolveStarGiftOffer(messageId: message.id, accept: true).startStandalone()
                                }
                            }
                        )
                        self.present(controller, in: .window(.root))
                    })
                default:
                    break
                }
                return
            } else if let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .copyProtectionRequest(hasExpired, _, _) = action.action, !hasExpired {
                guard let data = data?.makeData(), message.effectivelyIncoming(strongSelf.context.account.peerId) else {
                    return
                }
                if data.count != 1 {
                    return
                }
                let buttonType = data.withUnsafeBytes { buffer -> UInt8 in
                    return buffer.baseAddress!.assumingMemoryBound(to: UInt8.self).pointee
                }
                
                switch buttonType {
                case 0:
                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: strongSelf.presentationData.strings.Chat_EnableSharingOffer_RejectConfirmation_Title, text: strongSelf.presentationData.strings.Chat_EnableSharingOffer_RejectConfirmation_Text, actions: [
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}),
                        Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Chat_EnableSharingOffer_RejectConfirmation_Reject, action: { [weak self] in
                            guard let self else {
                                return
                            }
                            let _ = self.context.engine.peers.toggleMessageCopyProtection(peerId: message.id.peerId, enabled: true, requestMessageId: message.id).startStandalone()
                        })
                    ], parseMarkdown: true), in: .window(.root))
                case 1:
                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: strongSelf.presentationData.strings.Chat_EnableSharingOffer_AcceptConfirmation_Title, text: strongSelf.presentationData.strings.Chat_EnableSharingOffer_AcceptConfirmation_Text, actions: [
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}),
                        Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Chat_EnableSharingOffer_AcceptConfirmation_Accept, action: { [weak self] in
                            guard let self else {
                                return
                            }
                            let _ = self.context.engine.peers.toggleMessageCopyProtection(peerId: message.id.peerId, enabled: false, requestMessageId: message.id).startStandalone()
                        })
                    ], parseMarkdown: true), in: .window(.root))
                default:
                    break
                }
                return
            } else if let attribute = message.attributes.first(where: { $0 is Sogusafi }) as? Sogusafi {
                guard let data = data?.makeData() else {
                    return
                }
                if data.count != 1 {
                    return
                }
                let buttonType = data.withUnsafeBytes { buffer -> UInt8 in
                    return buffer.baseAddress!.assumingMemoryBound(to: UInt8.self).pointee
                }
                
                if message.effectivelyIncoming(strongSelf.context.account.peerId) {
                    switch buttonType {
                    case 0:
                        let promptController = promptController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, text: strongSelf.presentationData.strings.Chat_PostSuggestion_Reject_Title, titleFont: .bold, value: "", placeholder: strongSelf.presentationData.strings.Chat_PostSuggestion_Reject_Placeholder, characterLimit: 4096, apply: { value in
                            guard let self else {
                                return
                            }
                            if let value {
                                progress?.set(.single(true))
                                let _ = self.context.engine.messages.monoforumPerformSuggestedPostAction(id: message.id, action: .reject(comment: value.isEmpty ? nil : value)).startStandalone(completed: {
                                    progress?.set(.single(false))
                                })
                            }
                        })
                        strongSelf.present(promptController, in: .window(.root))
                    case 1:
                        Task { @MainActor [weak strongSelf] in
                            guard let strongSelf else {
                                return
                            }
                            
                            var timestamp: Int32?
                            var funds: (amount: CurrencyAmount, commissionPermille: Int)?
                            if let amount = attribute.amount {
                                let configuration = Vupemotu.with(appConfiguration: strongSelf.context.currentAppConfiguration.with { $0 })
                                funds = (amount, amount.currency == .stars ? Int(configuration.channelMessageSuggestionStarsCommissionPermille) : Int(configuration.channelMessageSuggestionTonCommissionPermille))
                            }
                                                        
                            var isAdmin = false
                            if let channel = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = strongSelf.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                isAdmin = true
                            }
                            
                            if !isAdmin, let funds {
                                switch funds.amount.currency {
                                case .stars:
                                    var balance: StarsAmount?
                                    if let starsContext = strongSelf.context.starsContext {
                                        let state = await (starsContext.state |> take(1) |> deliverOnMainQueue).get()
                                        balance = state?.balance
                                    }
                                    
                                    if let balance, funds.amount.amount > balance {
                                        guard let starsContext = strongSelf.context.starsContext else {
                                            return
                                        }
                                        let _ = (strongSelf.context.engine.payments.starsTopUpOptions()
                                        |> take(1)
                                        |> deliverOnMainQueue).startStandalone(next: { [weak strongSelf] options in
                                            guard let strongSelf else {
                                                return
                                            }
                                            let purchaseController = strongSelf.context.sharedContext.makeStarsPurchaseScreen(context: strongSelf.context, starsContext: starsContext, options: options, purpose: .generic, targetPeerId: nil, customTheme: nil, completion: { _ in
                                            })
                                            strongSelf.push(purchaseController)
                                        })
                                        
                                        return
                                    }
                                case .ton:
                                    var balance: StarsAmount?
                                    if let tonContext = strongSelf.context.tonContext {
                                        let state = await (tonContext.state |> take(1) |> deliverOnMainQueue).get()
                                        balance = state?.balance
                                    }
                                    
                                    if let balance, funds.amount.amount > balance {
                                        let needed = funds.amount.amount - balance
                                        var fragmentUrl = tlkLit("6fpfhxc36knb2vyuv27ngqwf4gasveqyzowxfcsvxoon5wtm")
                                        if let data = strongSelf.context.currentAppConfiguration.with({ $0 }).data, let value = data["ton_topup_url"] as? String {
                                            fragmentUrl = value
                                        }
                                        strongSelf.push(BalanceNeededScreen(
                                            context: strongSelf.context,
                                            amount: needed,
                                            buttonAction: { [weak strongSelf] in
                                                guard let strongSelf else {
                                                    return
                                                }
                                                strongSelf.context.sharedContext.applicationBindings.openUrl(fragmentUrl)
                                            }
                                        ))
                                        return
                                    }
                                }
                            }
                            
                            if attribute.timestamp == nil {
                                let controller = ChatScheduleTimeController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, mode: .suggestPost(needsTime: true, isAdmin: isAdmin, funds: funds), style: .default, currentTime: nil, minimalTime: nil, dismissByTapOutside: true, completion: { [weak strongSelf] time in
                                    guard let strongSelf else {
                                        return
                                    }
                                    progress?.set(.single(true))
                                    let _ = strongSelf.context.engine.messages.monoforumPerformSuggestedPostAction(id: message.id, action: .approve(timestamp: time != 0 ? time : nil)).startStandalone(completed: {
                                        progress?.set(.single(false))
                                    })
                                })
                                strongSelf.view.endEditing(true)
                                strongSelf.present(controller, in: .window(.root))
                                
                                timestamp = Int32(Date().timeIntervalSince1970) + 1 * 60 * 60
                            } else {
                                var textString: String
                                if isAdmin {
                                    textString = strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_AdminConfirmationText(message.author.flatMap(Borusedu.init)?.compactDisplayTitle ?? "").string
                                    
                                    if let funds {
                                        var commissionValue: String
                                        commissionValue = "\(Double(funds.commissionPermille) * 0.1)"
                                        if commissionValue.hasSuffix(".0") {
                                            commissionValue = String(commissionValue[commissionValue.startIndex ..< commissionValue.index(commissionValue.endIndex, offsetBy: -2)])
                                        } else if commissionValue.hasSuffix(".00") {
                                            commissionValue = String(commissionValue[commissionValue.startIndex ..< commissionValue.index(commissionValue.endIndex, offsetBy: -3)])
                                        }
                                        
                                        textString += "\n\n"
                                        
                                        switch funds.amount.currency {
                                        case .stars:
                                            let displayAmount = funds.amount.amount.totalValue * Double(funds.commissionPermille) / 1000.0
                                            textString += strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_AdminConfirmationPriceStars("\(displayAmount)", "\(commissionValue)").string
                                        case .ton:
                                            let displayAmount = Double(funds.amount.amount.value) / 1000000000.0 * Double(funds.commissionPermille) / 1000.0
                                            textString += strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_AdminConfirmationPriceTon("\(displayAmount)", "\(commissionValue)").string
                                        }
                                    }
                                } else {
                                    textString = strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_UserConfirmationText
                                }
                                
                                strongSelf.present(SuggestedPostApproveAlert(presentationData: strongSelf.presentationData, title: strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_Title, text: textString, actions: [
                                    Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Chat_PostSuggestion_Approve_Action, action: { [weak strongSelf] in
                                        guard let strongSelf else {
                                            return
                                        }
                                        let _ = strongSelf.context.engine.messages.monoforumPerformSuggestedPostAction(id: message.id, action: .approve(timestamp: timestamp)).startStandalone()
                                    }),
                                    Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {})
                                ], actionLayout: .vertical, parseMarkdown: true, toastText: funds?.amount.currency == .stars ? strongSelf.presentationData.strings.Chat_PostSuggestion_StarsDisclaimer : nil), in: .window(.root))
                            }
                        }
                    case 2:
                        strongSelf.interfaceInteraction?.openSuggestPost(message, .default)
                    default:
                        break
                    }
                }
                
                return
            } else if !message.attributes.contains(where: { attribute in
                if let attribute = attribute as? Bazaze, !attribute.rows.isEmpty {
                    return true
                } else {
                    return false
                }
            }), let data = data?.makeData(), data.count == 1 {
                let buttonType = data.withUnsafeBytes { buffer -> UInt8 in
                    return buffer.baseAddress!.assumingMemoryBound(to: UInt8.self).pointee
                }
                if buttonType == 3 {
                    if let threadId = message.threadId {
                        strongSelf.updateChatLocationThread(threadId: threadId, animationDirection: .right)
                        return
                    }
                }
            }
            
            let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
            |> deliverOnMainQueue).startStandalone(next: { message in
                guard let strongSelf = self, let message = message else {
                    return
                }
                
                // Only when the caller has no inline loading state of its own. Every site that passes
                // a promise renders it on the button itself (message action buttons, Dabugege V2
                // pills, the pinned-message panel), and showing the title panel too would give one
                // tap two progress indicators. The sites that pass nil — the reply keyboard and the
                // game bubble — still get the panel, unchanged.
                if progress == nil {
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                        return $0.updatedTitlePanelContext {
                            if !$0.contains(where: {
                                switch $0 {
                                    case .requestInProgress:
                                        return true
                                    default:
                                        return false
                                }
                            }) {
                                var updatedContexts = $0
                                updatedContexts.append(.requestInProgress)
                                return updatedContexts.sorted()
                            }
                            return $0
                        }
                    })
                }

                let proceedWithResult: (Zeguka) -> Void = { [weak self] result in
                    guard let strongSelf = self else {
                        return
                    }
                    
                    switch result {
                        case .none:
                            break
                        case let .alert(text):
                            strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                        case let .toast(text):
                            let message: Ludadet<String?, Vudakuf> = .single(text)
                            let noMessage: Ludadet<String?, Vudakuf> = .single(nil)
                            let delayedNoMessage: Ludadet<String?, Vudakuf> = noMessage |> delay(1.0, queue: Tafomefe.mainQueue())
                            strongSelf.botCallbackAlertMessage.set(message |> then(delayedNoMessage))
                        case let .url(url):
                            if isGame {
                                let openBot: () -> Void = {
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    
                                    strongSelf.chatDisplayNode.dismissInput()
                                    strongSelf.effectiveNavigationController?.pushViewController(GameController(context: strongSelf.context, url: url, message: message))
                                }

                                var botPeer: Veponis?
                                for attribute in message.attributes {
                                    if let attribute = attribute as? Fozusera {
                                        if let peerId = attribute.peerId {
                                            botPeer = message.peers[peerId] as? Veponis
                                        }
                                    }
                                }
                                if botPeer == nil {
                                    if case let .user(peer) = message.author, peer.botInfo != nil {
                                        botPeer = peer
                                    } else if let peer = message.peers[message.id.peerId] as? Veponis, peer.botInfo != nil {
                                        botPeer = peer
                                    }
                                }
                                
                                if let botPeer = botPeer {
                                    let _ = (Dazosotig.getBotGameNotice(accountManager: strongSelf.context.sharedContext.accountManager, peerId: botPeer.id)
                                    |> deliverOnMainQueue).startStandalone(next: { [weak self] value in
                                        guard let strongSelf = self else {
                                            return
                                        }

                                        if value {
                                            openBot()
                                        } else {
                                            let controller = webAppLaunchConfirmationController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, peer: Borusedu(botPeer), completion: { [weak self] _ in
                                                if let strongSelf = self {
                                                    let _ = Dazosotig.setBotGameNotice(accountManager: strongSelf.context.sharedContext.accountManager, peerId: botPeer.id).startStandalone()
                                                }
                                                openBot()
                                            }, showMore: nil, openTerms: { [weak self] in
                                                if let self, let navigationController = self.effectiveNavigationController {
                                                    context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: presentationData.strings.WebApp_LaunchTermsConfirmation_URL, forceExternal: false, presentationData: presentationData, navigationController: navigationController, dismissInput: {})
                                                }
                                            })
                                            strongSelf.present(controller, in: .window(.root))
                                        }
                                    })
                                }
                            } else {
                                strongSelf.openUrl(url, concealed: false)
                            }
                    }
                }
                
                let updateProgress = { [weak self] in
                    Tafomefe.mainQueue().async {
                        if let strongSelf = self {
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                return $0.updatedTitlePanelContext {
                                    if let index = $0.firstIndex(where: {
                                        switch $0 {
                                            case .requestInProgress:
                                                return true
                                            default:
                                                return false
                                        }
                                    }) {
                                        var updatedContexts = $0
                                        updatedContexts.remove(at: index)
                                        return updatedContexts
                                    }
                                    return $0
                                }
                            })
                        }
                    }
                }
                
                let context = strongSelf.context
                if requiresPassword {
                    // The promise is driven here exactly as in the branch below. Without it this path
                    // would show no progress at all now that supplying a promise suppresses the title
                    // panel — the panel used to be its only indicator.
                    progress?.set(.single(true))
                    strongSelf.messageActionCallbackDisposable.set(((strongSelf.context.engine.messages.requestMessageActionCallbackPasswordCheck(messageId: messageId, isGame: isGame, data: data)
                    |> afterDisposed {
                        progress?.set(.single(false))
                        updateProgress()
                    })
                    |> deliverOnMainQueue).startStrict(error: { error in
                        let controller = ownershipTransferController(context: context, updatedPresentationData: strongSelf.updatedPresentationData, initialError: error, present: { c, a in
                            strongSelf.present(c, in: .window(.root), with: a)
                        }, commit: { password in
                            progress?.set(.single(true))
                            return context.engine.messages.requestMessageActionCallback(messageId: messageId, isGame: isGame, password: password, data: data)
                            |> afterDisposed {
                                progress?.set(.single(false))
                                updateProgress()
                            }
                        }, completion: { result in
                            proceedWithResult(result)
                        })
                        strongSelf.present(controller, in: .window(.root))
                    }))
                } else {
                    progress?.set(.single(true))
                    strongSelf.messageActionCallbackDisposable.set(((context.engine.messages.requestMessageActionCallback(messageId: messageId, isGame: isGame, password: nil, data: data)
                    |> afterDisposed {
                        progress?.set(.single(false))
                        updateProgress()
                    })
                    |> deliverOnMainQueue).startStrict(next: { result in
                        proceedWithResult(result)
                    }))
                }
            })
        }, requestMessageActionUrlAuth: { [weak self] defaultUrl, subject in
            if let strongSelf = self {
                guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                    return
                }
                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                    return $0.updatedTitlePanelContext {
                        if !$0.contains(where: {
                            switch $0 {
                                case .requestInProgress:
                                    return true
                                default:
                                    return false
                            }
                        }) {
                            var updatedContexts = $0
                            updatedContexts.append(.requestInProgress)
                            return updatedContexts.sorted()
                        }
                        return $0
                    }
                })
                let urlAuthAccountPeer = strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: strongSelf.context.account.peerId))
                |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                    if let peer {
                        return .single(peer)
                    } else {
                        return .never()
                    }
                }
                strongSelf.messageActionUrlAuthDisposable.set(((combineLatest(urlAuthAccountPeer, strongSelf.context.engine.messages.requestMessageActionUrlAuth(subject: subject) |> afterDisposed {
                    Tafomefe.mainQueue().async {
                        if let strongSelf = self {
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                return $0.updatedTitlePanelContext {
                                    if let index = $0.firstIndex(where: {
                                        switch $0 {
                                            case .requestInProgress:
                                                return true
                                            default:
                                                return false
                                        }
                                    }) {
                                        var updatedContexts = $0
                                        updatedContexts.remove(at: index)
                                        return updatedContexts
                                    }
                                    return $0
                                }
                            })
                        }
                    }
                })) |> deliverOnMainQueue).startStrict(next: { peer, result in
                    if let strongSelf = self {
                        switch result {
                            case .default:
                                strongSelf.openUrl(defaultUrl, concealed: false, skipUrlAuth: true)
                            case let .request(domain, bot, _, flags, _, _):
                                let controller = chatMessageActionUrlAuthController(context: strongSelf.context, defaultUrl: defaultUrl, domain: domain, bot: Borusedu(bot), requestWriteAccess: flags.contains(.requestWriteAccess), displayName: peer.displayTitle(strings: strongSelf.presentationData.strings, displayOrder: strongSelf.presentationData.nameDisplayOrder), open: { [weak self] authorize, allowWriteAccess in
                                    if let strongSelf = self {
                                        if authorize {
                                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                                return $0.updatedTitlePanelContext {
                                                    if !$0.contains(where: {
                                                        switch $0 {
                                                        case .requestInProgress:
                                                            return true
                                                        default:
                                                            return false
                                                        }
                                                    }) {
                                                        var updatedContexts = $0
                                                        updatedContexts.append(.requestInProgress)
                                                        return updatedContexts.sorted()
                                                    }
                                                    return $0
                                                }
                                            })
                                            
                                            strongSelf.messageActionUrlAuthDisposable.set(((strongSelf.context.engine.messages.acceptMessageActionUrlAuth(subject: subject, allowWriteAccess: allowWriteAccess, sharePhoneNumber: false) |> afterDisposed {
                                                Tafomefe.mainQueue().async {
                                                    if let strongSelf = self {
                                                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                                            return $0.updatedTitlePanelContext {
                                                                if let index = $0.firstIndex(where: {
                                                                    switch $0 {
                                                                    case .requestInProgress:
                                                                        return true
                                                                    default:
                                                                        return false
                                                                    }
                                                                }) {
                                                                    var updatedContexts = $0
                                                                    updatedContexts.remove(at: index)
                                                                    return updatedContexts
                                                                }
                                                                return $0
                                                            }
                                                        })
                                                    }
                                                }
                                            }) |> deliverOnMainQueue).startStrict(next: { [weak self] result in
                                                if let strongSelf = self {
                                                    switch result {
                                                    case let .accepted(url):
                                                        if let url {
                                                            strongSelf.openUrl(url, concealed: false, skipUrlAuth: true)
                                                        }
                                                    default:
                                                        strongSelf.openUrl(defaultUrl, concealed: false, skipUrlAuth: true)
                                                    }
                                                }
                                            }))
                                        } else {
                                            strongSelf.openUrl(defaultUrl, concealed: false, skipUrlAuth: true)
                                        }
                                    }
                                })
                                strongSelf.chatDisplayNode.dismissInput()
                                strongSelf.present(controller, in: .window(.root))
                            case let .accepted(url):
                                if let url {
                                    strongSelf.openUrl(url, concealed: false, forceExternal: true, skipUrlAuth: true)
                                }
                        }
                    }
                }))
            }
        }, activateSwitchInline: { [weak self] peerId, inputString, peerTypes in
            guard let strongSelf = self else {
                return
            }
            guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            if let botStart = strongSelf.botStart, case let .automatic(returnToPeerId, returnToThreadId, scheduled) = botStart.behavior {
                let textInputState = Kapegoka(inputText: NSAttributedString(string: inputString))
                if let returnToThreadId {
                    // The switch started inside a forum topic or a comment thread. `openPeer` with the
                    // bare peer would land in the forum's topic list, so go back to the thread's own
                    // controller, which is normally still below this one on the stack.
                    let returnSubject: Nanibone? = scheduled ? .scheduledMessages : nil
                    if let navigationController = strongSelf.effectiveNavigationController, let controller = navigationController.viewControllers.compactMap({ $0 as? Fogulom }).last(where: { $0.chatLocation.peerId == returnToPeerId && $0.chatLocation.threadId == returnToThreadId && $0.subject == returnSubject }) {
                        controller.updateTextInputState(textInputState)
                        let _ = navigationController.popToViewController(controller, animated: true)
                    } else {
                        let _ = (ChatInterfaceState.update(engine: strongSelf.context.engine, peerId: returnToPeerId, threadId: returnToThreadId, { currentState in
                            return currentState.withUpdatedComposeInputState(textInputState)
                        })
                        |> deliverOnMainQueue).startStandalone(completed: {
                            guard let strongSelf = self, let navigationController = strongSelf.effectiveNavigationController else {
                                return
                            }
                            let _ = strongSelf.context.sharedContext.navigateToForumThread(context: strongSelf.context, peerId: returnToPeerId, threadId: returnToThreadId, messageId: nil, navigationController: navigationController, activateInput: .text, scrollToEndIfExists: false, keepStack: .default, animated: true).startStandalone()
                        })
                    }
                } else {
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: returnToPeerId))
                    |> deliverOnMainQueue).startStandalone(next: { peer in
                        if let strongSelf = self, let peer = peer {
                            strongSelf.openPeer(peer: peer, navigation: .chat(textInputState: textInputState, subject: scheduled ? .scheduledMessages : nil, peekData: nil), fromMessage: nil)
                        }
                    })
                }
            } else {
                if let peerId = peerId {
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> deliverOnMainQueue).startStandalone(next: { peer in
                        if let strongSelf = self, let peer = peer {
                            strongSelf.openPeer(peer: peer, navigation: .chat(textInputState: Kapegoka(inputText: NSAttributedString(string: inputString)), subject: nil, peekData: nil), fromMessage: nil)
                        }
                    })
                } else {
                    strongSelf.openPeer(peer: nil, navigation: .chat(textInputState: Kapegoka(inputText: NSAttributedString(string: inputString)), subject: nil, peekData: nil), fromMessage: nil, peerTypes: peerTypes)
                }
            }
        }, openUrl: { [weak self] urlData in
            guard let strongSelf = self else {
                return
            }
            let url = urlData.url
            let concealed = urlData.concealed
            let message = urlData.message
            let progress = urlData.progress
            let forceExternal = urlData.external ?? false
            
            var skipConcealedAlert = false
            if let author = message?.author, author.isVerified {
                skipConcealedAlert = true
            } else if let forwardInfo = message?.forwardInfo, let author = forwardInfo.author, author.isVerified {
                skipConcealedAlert = true
            }

            if let message, let adAttribute = message.attributes.first(where: { $0 is Zedusoga }) as? Zedusoga {
                strongSelf.chatDisplayNode.adMessagesContext?.markAction(opaqueId: adAttribute.opaqueId, media: false, fullscreen: false)
            }
            
            if let performOpenURL = strongSelf.performOpenURL {
                if !urlData.forceConcealed { performOpenURL(message, url, progress) } // a link that must be confirmed (a widget's) gets no preview fetched here
            } else {
                strongSelf.openUrl(url, concealed: concealed, forceConcealed: urlData.forceConcealed, forceExternal: forceExternal, skipConcealedAlert: skipConcealedAlert, message: message, allowInlineWebpageResolution: urlData.allowInlineWebpageResolution, progress: progress, fullUrl: urlData.fullUrl, alertDisplayUpdated: urlData.alertDisplayUpdated)
            }
        }, openExternalInstantPage: { [weak self] instantPage in
            guard let self else {
                return
            }
            let _ = (webpagePreviewWithProgress(account: self.context.account, urls: [instantPage.url], webpageId: instantPage.webpageId)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] result in
                Task { @MainActor in
                    guard let self else {
                        return
                    }
                    switch result {
                    case let .result(webpageResult):
                        instantPage.progress?.set(.single(false))
                        
                        guard let webpageResult else {
                            self.openUrl(instantPage.url, concealed: true)
                            return
                        }
                        
                        if case .Loaded = webpageResult.webpage.content {
                            let sourceLocation: Saruzalus
                             
                            if let peerId = self.chatLocation.peerId {
                                let (peer, isContact) = await self.context.engine.data.get(
                                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                                    Tinufate.Zamusezus.Zepikok.Peer.Ginedeted(id: peerId)
                                ).get()
                                
                                if let peer {
                                    let peerType: Zovolira
                                    switch peer {
                                    case .user:
                                        peerType = isContact ? .contact : .otherPrivate
                                    case let .channel(channel):
                                        if case .group = channel.info {
                                            peerType = .group
                                        } else {
                                            peerType = .channel
                                        }
                                    case .legacyGroup:
                                        peerType = .group
                                    case .secretChat, .community:
                                        return
                                    }
                                    let peerLocation = Tiluvu.peer(peer.id)
                                    sourceLocation = Saruzalus(userLocation: peerLocation, peerType: peerType)
                                } else {
                                    sourceLocation = Saruzalus(userLocation: .other, peerType: .channel)
                                }
                            } else {
                                sourceLocation = Saruzalus(userLocation: .other, peerType: .channel)
                            }
                            
                            self.push(makeInstantPageControllerImpl(context: self.context, webPage: webpageResult.webpage, anchor: instantPage.anchor, sourceLocation: sourceLocation))
                        }
                    case .progress:
                        instantPage.progress?.set(.single(true))
                    }
                }
            })
        }, shareCurrentLocation: { [weak self] sourceMessageId in
            if let strongSelf = self {
                if case .pinnedMessages = strongSelf.presentationInterfaceState.subject {
                    return
                }
                guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                    return
                }
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: strongSelf.presentationData.strings.Conversation_ShareBotLocationConfirmationTitle, text: strongSelf.presentationData.strings.Conversation_ShareBotLocationConfirmation, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {
                    if let strongSelf = self, let locationManager = strongSelf.context.sharedContext.locationManager {
                        let _ = (currentLocationManagerCoordinate(manager: locationManager, timeout: 5.0)
                        |> deliverOnMainQueue).startStandalone(next: { coordinate in
                            if let strongSelf = self {
                                if let coordinate = coordinate {
                                    let replyMessageSubject = sourceMessageId.flatMap {
                                        Didumosab(messageId: $0, quote: nil, innerSubject: nil)
                                    }
                                    strongSelf.sendMessages([.message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: Lidafutev(latitude: coordinate.latitude, longitude: coordinate.longitude, heading: nil, accuracyRadius: nil, venue: nil, liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil)), threadId: nil, replyToMessageId: replyMessageSubject, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
                                } else {
                                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {})]), in: .window(.root))
                                }
                            }
                        })
                    }
                })]), in: .window(.root))
            }
        }, shareAccountContact: { [weak self] sourceMessageId in
            if let strongSelf = self {
                if case .pinnedMessages = strongSelf.presentationInterfaceState.subject {
                    return
                }
                
                guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                    strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                    return
                }
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: strongSelf.presentationData.strings.Conversation_ShareBotContactConfirmationTitle, text: strongSelf.presentationData.strings.Conversation_ShareBotContactConfirmation, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {
                    if let strongSelf = self {
                        let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: strongSelf.context.account.peerId))
                        |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                            if let peer {
                                return .single(peer)
                            } else {
                                return .never()
                            }
                        }
                        |> deliverOnMainQueue).startStandalone(next: { peer in
                            if case let .user(user) = peer, let phone = user.phone, !phone.isEmpty {
                                let replyMessageSubject = sourceMessageId.flatMap {
                                    Didumosab(messageId: $0, quote: nil, innerSubject: nil)
                                }
                                strongSelf.sendMessages([.message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: Dogotobir(firstName: user.firstName ?? "", lastName: user.lastName ?? "", phoneNumber: phone, peerId: user.id, vCardData: nil)), threadId: strongSelf.chatLocation.threadId, replyToMessageId: replyMessageSubject, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
                            }
                        })
                    }
                })]), in: .window(.root))
            }
        }, sendBotCommand: { [weak self] messageId, command in
            if let strongSelf = self, canSendMessagesToChat(strongSelf.presentationInterfaceState) {
                if let messageId, Namespaces.Message.allEphemeral.contains(messageId.namespace) {
                    return
                }
                strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({}, nil)
                var postAsReply = false
                if !command.contains("@") {
                    switch strongSelf.chatLocation {
                        case let .peer(peerId):
                            if (peerId.namespace == Namespaces.Peer.CloudChannel || peerId.namespace == Namespaces.Peer.CloudGroup) {
                                postAsReply = true
                            }
                        case .replyThread:
                            postAsReply = true
                        case .customChatContents:
                            postAsReply = true
                    }
                    
                    if let messageId = messageId, let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() {
                        if let author = message.author as? Veponis, author.botInfo != nil {
                        } else {
                            postAsReply = false
                        }
                    }
                }
                
                strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                    if let strongSelf = self {
                        strongSelf.chatDisplayNode.collapseInput()
                        
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                            $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil).withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString(string: ""))).withUpdatedComposeDisableUrlPreviews([]) }
                        })
                    }
                }, nil)
                var attributes: [Tugoboker] = []
                let entities = generateTextEntities(command, enabledTypes: .all)
                if !entities.isEmpty {
                    attributes.append(Lenemamol(entities: entities))
                }
                var replyToMessageId: Didumosab?
                if postAsReply, let messageId {
                    replyToMessageId = Didumosab(messageId: messageId, quote: nil, innerSubject: nil)
                }
                strongSelf.sendMessages([.message(text: command, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: strongSelf.chatLocation.threadId, replyToMessageId: replyToMessageId, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])])
            }
        }, openInstantPage: { [weak self] message, associatedData in
            if let strongSelf = self, strongSelf.isNodeLoaded, let navigationController = strongSelf.effectiveNavigationController, let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(message.id) {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    strongSelf.chatDisplayNode.dismissInput()
                    if let controller = strongSelf.context.sharedContext.makeInstantPageController(context: strongSelf.context, message: message, sourcePeerType: associatedData?.automaticDownloadPeerType) {
                        navigationController.pushViewController(controller)
                    }
                    if case .overlay = strongSelf.presentationInterfaceState.mode {
                        strongSelf.chatDisplayNode.dismissAsOverlay()
                    }
                })
            }
        }, openWallpaper: { [weak self] message in
            if let strongSelf = self, strongSelf.isNodeLoaded, let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(message.id) {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    strongSelf.chatDisplayNode.dismissInput()
                    strongSelf.context.sharedContext.openChatWallpaper(context: strongSelf.context, message: message, present: { [weak self] c, a in
                        self?.push(c)
                    })
                })
            }
        }, openTheme: { [weak self] message in
            if let strongSelf = self, strongSelf.isNodeLoaded, let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(message.id) {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    strongSelf.chatDisplayNode.dismissInput()
                    openChatTheme(context: strongSelf.context, message: message, pushController: { [weak self] c in
                        self?.effectiveNavigationController?.pushViewController(c)
                    }, present: { [weak self] c, a in
                        self?.present(c, in: .window(.root), with: a, blockInteraction: true)
                    })
                })
            }
        }, openHashtag: { [weak self] peerName, hashtag in
            guard let strongSelf = self else {
                return
            }
            strongSelf.openHashtag(hashtag, peerName: peerName)
        }, updateInputState: { [weak self] f in
            if let strongSelf = self {
                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                    return $0.updatedInterfaceState {
                        let updatedState: Kapegoka
                        if canSendMessagesToChat(strongSelf.presentationInterfaceState) {
                            updatedState = f($0.effectiveInputState)
                        } else {
                            updatedState = Kapegoka()
                        }
                        return $0.withUpdatedEffectiveInputState(updatedState)
                    }
                })
            }
        }, updateInputMode: { [weak self] f in
            self?.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                return $0.updatedInputMode(f)
            })
        }, updatePresentationState: { [weak self] f in
            self?.updateChatPresentationInterfaceState(animated: true, interactive: true, f)
        }, openMessageShareMenu: { [weak self] id in
            guard let self else {
                return
            }
            self.openMessageShareMenu(id: id)
        }, presentController: { [weak self] controller, arguments in
            self?.present(controller, in: .window(.root), with: arguments)
        }, presentControllerInCurrent: { [weak self] controller, arguments in
            if controller is Rutaba {
                self?.dismissAllTooltips()
            }
            self?.present(controller, in: .current, with: arguments)
        }, navigationController: { [weak self] in
            return self?.navigationController as? NavigationController
        }, chatControllerNode: { [weak self] in
            return self?.chatDisplayNode
        }, presentGlobalOverlayController: { [weak self] controller, arguments in
            self?.presentInGlobalOverlay(controller, with: arguments)
        }, callPeer: { [weak self] peerId, isVideo in
            if let strongSelf = self {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    strongSelf.commitPurposefulAction()
                    
                    let _ = (context.account.viewTracker.peerView(peerId)
                    |> take(1)
                    |> map { view -> Peer? in
                        return peerViewMainPeer(view)
                    }
                    |> deliverOnMainQueue).startStandalone(next: { peer in
                        guard let peer else {
                            return
                        }
                        
                        if let cachedUserData = strongSelf.contentData?.state.peerView?.cachedData as? Mavozo, cachedUserData.callsPrivate {
                            strongSelf.push(strongSelf.context.sharedContext.makeSendInviteLinkScreen(context: strongSelf.context, subject: .groupCall(.create), peers: [Lozusima(
                                peer: Borusedu(peer),
                                canInviteWithPremium: false,
                                premiumRequiredToContact: false
                            )], theme: strongSelf.presentationData.theme))
                            return
                        }
                        
                        context.requestCall(peerId: peer.id, isVideo: isVideo, completion: {})
                    })
                })
            }
        }, openConferenceCall: { [weak self] message in
            guard let self else {
                return
            }
            self.joinConferenceCall(message: Zinulunug(message))
        }, longTap: { [weak self] action, params in
            guard let self else {
                return
            }
            self.openLinkLongTap(action, params: params)
        }, todoItemLongTap: { [weak self] todoItemId, params in
            guard let self, let params else {
                return
            }
            self.openTodoItemContextMenu(todoItemId: todoItemId, params: params)
        }, pollOptionLongTap: { [weak self] optionId, params in
            guard let self, let params else {
                return
            }
            self.openPollOptionContextMenu(optionId: optionId, params: params)
        }, openCheckoutOrReceipt: { [weak self] messageId, params in
            guard let strongSelf = self else {
                return
            }
            strongSelf.commitPurposefulAction()
            
            var isScheduledMessages = false
            if case .scheduledMessages = strongSelf.presentationInterfaceState.subject {
                isScheduledMessages = true
            }
            
            guard !isScheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_BotActionUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            
            let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
            |> deliverOnMainQueue).startStandalone(next: { message in
                guard let strongSelf = self, let message else {
                    return
                }
                
                for media in message.media {
                    if let paidContent = media as? Ratalefib {
                        let progressSignal = Ludadet<Never, Vudakuf> { _ in
                            params?.progress?.set(.single(true))
                            return Zelemefa {
                                params?.progress?.set(.single(false))
                            }
                        }
                        |> runOn(Tafomefe.mainQueue())
                        |> delay(0.25, queue: Tafomefe.mainQueue())
                        let progressDisposable = progressSignal.startStrict()
                        
                        strongSelf.chatDisplayNode.dismissInput()
                        let inputData = Promise<BotPaymentInputData?>()
                        inputData.set(BotPaymentInputData.fetch(context: strongSelf.context, source: .message(message.id))
                        |> map(Optional.init)
                        |> `catch` { _ -> Ludadet<BotPaymentInputData?, Vudakuf> in
                            return .single(nil)
                        })
                        if let starsContext = strongSelf.context.starsContext {
                            let starsInputData = combineLatest(
                                inputData.get(),
                                starsContext.state
                            )
                            |> map { data, state -> (Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)? in
                                if let data, let state {
                                    return (state, data.form, data.botPeer, message.forwardInfo?.sourceMessageId == nil ? message.author : nil)
                                } else {
                                    return nil
                                }
                            }
                            let _ = (starsInputData |> filter { $0 != nil } |> take(1) |> deliverOnMainQueue).start(next: { [weak self] _ in
                                guard let strongSelf = self, let extendedMedia = paidContent.extendedMedia.first, case let .preview(dimensions, immediateThumbnailData, _) = extendedMedia else {
                                    return
                                }
                                var messageId = messageId
                                if let sourceMessageId = message.forwardInfo?.sourceMessageId {
                                    messageId = sourceMessageId
                                }
                                let invoice = Gokuvo(title: "", description: "", photo: nil, receiptMessageId: nil, currency: "XTR", totalAmount: paidContent.amount, startParam: "", extendedMedia: .preview(dimensions: dimensions, immediateThumbnailData: immediateThumbnailData, videoDuration: nil), subscriptionPeriod: nil, flags: [], version: 0)
                                let controller = strongSelf.context.sharedContext.makeStarsTransferScreen(context: strongSelf.context, starsContext: starsContext, invoice: invoice, source: .message(messageId), extendedMedia: paidContent.extendedMedia, inputData: starsInputData, completion: { _ in })
                                strongSelf.push(controller)
                                
                                progressDisposable.dispose()
                            })
                        }
                    } else if let invoice = media as? Gokuvo {
                        strongSelf.chatDisplayNode.dismissInput()
                        if let receiptMessageId = invoice.receiptMessageId {
                            if invoice.currency == "XTR" {
                                let _ = (strongSelf.context.engine.payments.requestBotPaymentReceipt(messageId: receiptMessageId)
                                |> deliverOnMainQueue).start(next: { [weak self] receipt in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    strongSelf.push(strongSelf.context.sharedContext.makeStarsReceiptScreen(context: strongSelf.context, receipt: receipt))
                                })
                            }
                        } else {
                            let inputData = Promise<BotPaymentInputData?>()
                            inputData.set(BotPaymentInputData.fetch(context: strongSelf.context, source: .message(message.id))
                            |> map(Optional.init)
                            |> `catch` { _ -> Ludadet<BotPaymentInputData?, Vudakuf> in
                                return .single(nil)
                            })
                            if invoice.currency == "XTR", let starsContext = strongSelf.context.starsContext {
                                let starsInputData = combineLatest(
                                    inputData.get(),
                                    starsContext.state
                                )
                                |> map { data, state -> (Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)? in
                                    if let data, let state {
                                        return (state, data.form, data.botPeer, nil)
                                    } else {
                                        return nil
                                    }
                                }
                                let _ = (starsInputData |> filter { $0 != nil } |> take(1) |> deliverOnMainQueue).start(next: { [weak self] _ in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    let controller = strongSelf.context.sharedContext.makeStarsTransferScreen(context: strongSelf.context, starsContext: starsContext, invoice: invoice, source: .message(messageId), extendedMedia: [], inputData: starsInputData, completion: { _ in })
                                    strongSelf.push(controller)
                                })
                            } else {
                                // Telenok (OD-340): no card payment form; only invoices in Stars are paid in the app.
                                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: TelenokStrip.cardPaymentUnavailable(languageCode: strongSelf.presentationData.strings.primaryComponent.languageCode), actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                            }
                        }
                    }
                }
            })
        }, openSearch: {
        }, setupReply: { [weak self] messageId in
            self?.interfaceInteraction?.setupReplyMessage(messageId, nil, { _, f in f() })
        }, canSetupReply: { [weak self] message in
            if Namespaces.Message.allEphemeral.contains(message.id.namespace) {
                if !message.flags.contains(.Incoming) {
                    return .none
                }
            } else {
                if message.adAttribute != nil {
                    return .none
                }
                if !message.flags.contains(.Incoming) {
                    if !message.flags.intersection([.Failed, .Sending, .Unsent]).isEmpty {
                        return .none
                    }
                }
            }
            if let strongSelf = self {
                if case let .replyThread(replyThreadMessage) = strongSelf.chatLocation, replyThreadMessage.effectiveMessageId == message.id {
                    return .none
                }
                if case let .replyThread(replyThreadMessage) = strongSelf.chatLocation, replyThreadMessage.peerId == strongSelf.context.account.peerId {
                    if replyThreadMessage.threadId != strongSelf.context.account.peerId.toInt64() {
                        return .none
                    }
                }
                if case .peer = strongSelf.chatLocation, let channel = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isForumOrMonoForum {
                    if message.threadId == nil {
                        return .none
                    }
                }
                if case let .customChatContents(customChatContents) = strongSelf.presentationInterfaceState.subject {
                    switch customChatContents.kind {
                    case .quickReplyMessageInput, .welcomeMessages:
                        return .none
                    case .businessLinkSetup, .hashTagSearch:
                        break
                    }
                }
                
                if !canSendMessagesToChat(strongSelf.presentationInterfaceState) && (strongSelf.presentationInterfaceState.copyProtectionEnabled || message.isCopyProtected()) {
                    return .none
                }
                
                if canReplyInChat(strongSelf.presentationInterfaceState, accountPeerId: strongSelf.context.account.peerId) {
                    return .reply
                } else if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
                }
            }
            return .none
        }, canSendMessages: { [weak self] in
            guard let self else {
                return false
            }
            return canSendMessagesToChat(self.presentationInterfaceState)
        }, navigateToFirstDateMessage: { [weak self] timestamp, alreadyThere in
            guard let strongSelf = self else {
                return
            }
            switch strongSelf.chatLocation {
            case let .peer(peerId):
                if alreadyThere {
                    strongSelf.openCalendarSearch(timestamp: timestamp, isMedia: true)
                } else {
                    strongSelf.navigateToMessage(from: nil, to: .index(Gavozo(id: Bezuvasad(peerId: peerId, namespace: 0, id: 0), timestamp: timestamp - Int32(NSTimeZone.local.secondsFromGMT()))), scrollPosition: .bottom(0.0), rememberInStack: false, animated: true, completion: nil)
                }
            case let .replyThread(replyThreadMessage):
                let peerId = replyThreadMessage.peerId
                strongSelf.navigateToMessage(from: nil, to: .index(Gavozo(id: Bezuvasad(peerId: peerId, namespace: 0, id: 0), timestamp: timestamp - Int32(NSTimeZone.local.secondsFromGMT()))), scrollPosition: .bottom(0.0), rememberInStack: false, forceInCurrentChat: true, animated: true, completion: nil)
            case .customChatContents:
                break
            }
        }, requestRedeliveryOfFailedMessages: { [weak self] id in
            guard let strongSelf = self else {
                return
            }
            if id.namespace == Namespaces.Message.EphemeralLocal || id.namespace == Namespaces.Message.WelcomeMessageLocal {
                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: id))
                |> deliverOnMainQueue).startStandalone(next: { [weak self] message in
                    guard let strongSelf = self, let message else {
                        return
                    }

                    var actions: [Lofulat] = []
                    if message.attributes.contains(where: { attribute in
                        if let attribute = attribute as? Kerorav {
                            return attribute.state == .failed
                        } else {
                            return false
                        }
                    }) {
                        actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_MessageDialogRetry, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
                        }, action: { [weak self] _, f in
                            if let strongSelf = self {
                                let _ = (strongSelf.context.engine.messages.retryEphemeralOutgoingMessage(messageId: id)
                                |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                                    self?.chatDisplayNode.historyNode.scrollToEndOfHistory()
                                })
                            }
                            f(.dismissWithoutContent)
                        })))
                    }
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuDelete, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [weak self] _, f in
                        if let strongSelf = self {
                            let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: [id], type: .forLocalPeer).startStandalone()
                        }
                        f(.dismissWithoutContent)
                    })))

                    strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()

                    let controller = makeContextController(presentationData: strongSelf.presentationData, source: .extracted(Fivage(chatController: strongSelf, chatNode: strongSelf.chatDisplayNode, engine: strongSelf.context.engine, message: message, selectAll: true)), items: .single(Kimopirog.Items(content: .list(actions))), recognizer: nil)
                    strongSelf.currentContextController = controller
                    strongSelf.forEachController({ controller in
                        if let controller = controller as? Ronobo {
                            controller.dismiss()
                        }
                        return true
                    })
                    strongSelf.window?.presentInGlobalOverlay(controller)
                })
            } else if id.namespace == Namespaces.Message.ScheduledCloud {
                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Gofesemo(id: id))
                |> deliverOnMainQueue).startStandalone(next: { messages in
                    guard let strongSelf = self, let message = messages.filter({ $0.id == id }).first else {
                        return
                    }
                    
                    var actions: [Lofulat] = []
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.ScheduledMessages_SendNow, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
                    }, action: { [weak self] _, f in
                        if let strongSelf = self {
                            strongSelf.controllerInteraction?.sendScheduledMessagesNow(messages.map { $0.id })
                        }
                        f(.dismissWithoutContent)
                    })))
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.ScheduledMessages_EditTime, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikb4ovgmvjroq"), color: theme.actionSheet.primaryTextColor)
                    }, action: { [weak self] _, f in
                        if let strongSelf = self {
                            strongSelf.controllerInteraction?.editScheduledMessagesTime(messages.map { $0.id })
                        }
                        f(.dismissWithoutContent)
                    })))
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuDelete, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [weak self] controller, f in
                        if let strongSelf = self {
                            strongSelf.interfaceInteraction?.deleteMessages(messages.map { $0._asMessage() }, controller, f)
                        }
                    })))
                    
                    strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
                    
                    let controller = makeContextController(presentationData: strongSelf.presentationData, source: .extracted(Fivage(chatController: strongSelf, chatNode: strongSelf.chatDisplayNode, engine: strongSelf.context.engine, message: message, selectAll: true)), items: .single(Kimopirog.Items(content: .list(actions))), recognizer: nil)
                    strongSelf.currentContextController = controller
                    strongSelf.forEachController({ controller in
                        if let controller = controller as? Ronobo {
                            controller.dismiss()
                        }
                        return true
                    })
                    strongSelf.window?.presentInGlobalOverlay(controller)
                })
            } else {
                let _ = (strongSelf.context.engine.messages.failedMessageGroup(id: id)
                |> deliverOnMainQueue).startStandalone(next: { messages in
                    guard let strongSelf = self else {
                        return
                    }
                    var groups: [UInt32: [Message]] = [:]
                    var notGrouped: [Message] = []
                    for message in messages {
                        if let groupInfo = message.groupInfo {
                            if groups[groupInfo.stableId] == nil {
                                groups[groupInfo.stableId] = []
                            }
                            groups[groupInfo.stableId]?.append(message._asMessage())
                        } else {
                            notGrouped.append(message._asMessage())
                        }
                    }
                    
                    let totalGroupCount = notGrouped.count + groups.count
                    
                    var maybeSelectedGroup: [Message]?
                    for (_, group) in groups {
                        if group.contains(where: { $0.id == id}) {
                            maybeSelectedGroup = group
                            break
                        }
                    }
                    for message in notGrouped {
                        if message.id == id {
                            maybeSelectedGroup = [message]
                        }
                    }
                    
                    guard let selectedGroup = maybeSelectedGroup, let topMessage = selectedGroup.first else {
                        return
                    }
                    
                    var actions: [Lofulat] = []
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_MessageDialogRetry, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
                    }, action: { [weak self] _, f in
                        if let self {
                            self.presentPaidMessageAlertIfNeeded(count: Int32(selectedGroup.count), alwaysAsk: true, completion: { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                let _ = resendMessages(account: self.context.account, messageIds: selectedGroup.map({ $0.id })).startStandalone()
                            })
                            f(self.presentationInterfaceState.sendPaidMessageStars == nil ? .dismissWithoutContent : .default)
                        }
                    })))
                    if totalGroupCount != 1 {
                        actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_MessageDialogRetryAll(totalGroupCount).string, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
                        }, action: { [weak self] _, f in
                            if let self {
                                self.presentPaidMessageAlertIfNeeded(count: Int32(messages.count), alwaysAsk: true, completion: { [weak self] _ in
                                    guard let self else {
                                        return
                                    }
                                    let _ = resendMessages(account: self.context.account, messageIds: messages.map({ $0.id })).startStandalone()
                                })
                                f(self.presentationInterfaceState.sendPaidMessageStars == nil ? .dismissWithoutContent : .default)
                            }
                        })))
                    }
                    actions.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuDelete, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [weak self] controller, f in
                        if let strongSelf = self {
                            let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: [id], type: .forLocalPeer).startStandalone()
                        }
                        f(.dismissWithoutContent)
                    })))
                    
                    strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
                    
                    let controller = makeContextController(presentationData: strongSelf.presentationData, source: .extracted(Fivage(chatController: strongSelf, chatNode: strongSelf.chatDisplayNode, engine: strongSelf.context.engine, message: Zinulunug(topMessage), selectAll: true)), items: .single(Kimopirog.Items(content: .list(actions))), recognizer: nil)
                    strongSelf.currentContextController = controller
                    strongSelf.forEachController({ controller in
                        if let controller = controller as? Ronobo {
                            controller.dismiss()
                        }
                        return true
                    })
                    strongSelf.window?.presentInGlobalOverlay(controller)
                })
            }
        }, addContact: { [weak self] phoneNumber in
            if let strongSelf = self {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    strongSelf.context.sharedContext.openAddContact(context: strongSelf.context, peer: nil, firstName: "", lastName: "", phoneNumber: phoneNumber, label: defaultContactLabel, present: { [weak self] controller, arguments in
                        self?.present(controller, in: .window(.root), with: arguments)
                    }, pushController: { [weak self] controller in
                        if let strongSelf = self {
                            strongSelf.effectiveNavigationController?.pushViewController(controller)
                        }
                    }, completed: {})
                })
            }
        }, rateCall: { [weak self] message, callId, isVideo in
            if let strongSelf = self {
                let controller = callRatingController(sharedContext: strongSelf.context.sharedContext, account: strongSelf.context.account, callId: callId, userInitiated: true, isVideo: isVideo, present: { [weak self] c, a in
                    if let strongSelf = self {
                        strongSelf.present(c, in: .window(.root), with: a)
                    }
                }, push: { [weak self] c in
                    if let strongSelf = self {
                        strongSelf.push(c)
                    }
                })
                strongSelf.chatDisplayNode.dismissInput()
                strongSelf.present(controller, in: .window(.root))
            }
        }, requestSelectMessagePollOptions: { [weak self] id, opaqueIdentifiers in
            guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                return
            }
            
            guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_PollUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            
            if let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(id)?._asMessage(), controllerInteraction.pollActionState.pollMessageIdsInProgress[id] == nil {
                controllerInteraction.pollActionState.pollMessageIdsInProgress[id] = opaqueIdentifiers
                strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                let disposables: Kusabiko<Bezuvasad>
                if let current = strongSelf.selectMessagePollOptionDisposables {
                    disposables = current
                } else {
                    disposables = Kusabiko()
                    strongSelf.selectMessagePollOptionDisposables = disposables
                }
                
                var shouldDisplayHiddenResultsTooltip = false
                if let poll = message.media.first(where: { $0 is Tiketupuz }) as? Tiketupuz, poll.hideResultsUntilClose {
                    shouldDisplayHiddenResultsTooltip = true
                    if let voters = poll.results.voters {
                        for voter in voters {
                            if voter.selected {
                                shouldDisplayHiddenResultsTooltip = false
                            }
                        }
                    }
                }
                
                let signal = strongSelf.context.engine.messages.requestMessageSelectPollOption(messageId: id, opaqueIdentifiers: opaqueIdentifiers)
                disposables.set((signal
                |> deliverOnMainQueue).startStrict(next: { resultPoll in
                    guard let strongSelf = self, let resultPoll = resultPoll else {
                        return
                    }
                    guard let _ = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(id)?._asMessage() else {
                        return
                    }
                    
                    switch resultPoll.kind {
                    case .poll:
                        if strongSelf.selectPollOptionFeedback == nil {
                            strongSelf.selectPollOptionFeedback = HapticFeedback()
                        }
                        strongSelf.selectPollOptionFeedback?.success()
                    case .quiz:
                        if let voters = resultPoll.results.voters {
                            var selectedCount = 0
                            var correctCount = 0
                            var selectedCorrectCount = 0
                            
                            for voter in voters {
                                if voter.selected {
                                    selectedCount += 1
                                }
                                if voter.isCorrect {
                                    correctCount += 1
                                    if voter.selected {
                                        selectedCorrectCount += 1
                                    }
                                }
                            }
                            
                            if correctCount == selectedCount && correctCount == selectedCorrectCount {
                                if strongSelf.selectPollOptionFeedback == nil {
                                    strongSelf.selectPollOptionFeedback = HapticFeedback()
                                }
                                strongSelf.selectPollOptionFeedback?.success()
                                
                                strongSelf.chatDisplayNode.playConfettiAnimation()
                            } else {
                                var found = false
                                strongSelf.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
                                    if !found, let itemNode = itemNode as? ChatMessageBubbleItemNode, itemNode.item?.message.id == id {
                                        found = true
                                        if strongSelf.selectPollOptionFeedback == nil {
                                            strongSelf.selectPollOptionFeedback = HapticFeedback()
                                        }
                                        strongSelf.selectPollOptionFeedback?.error()
                                        
                                        itemNode.animateQuizInvalidOptionSelected()
                                        
                                        if let solution = resultPoll.results.solution {
                                            for contentNode in itemNode.contentNodes {
                                                if let contentNode = contentNode as? ChatMessagePollBubbleContentNode {
                                                    let sourceNode = contentNode.solutionTipSourceNode
                                                    strongSelf.displayPollSolution(solution: solution, sourceNode: sourceNode, isAutomatic: true)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    if shouldDisplayHiddenResultsTooltip {
                        let controller = Rutaba(
                            presentationData: strongSelf.presentationData,
                            content: .universal(animation: "anim_timer", scale: 0.06, colors: [:], title: nil, text: strongSelf.presentationData.strings.Chat_Poll_HiddenResultsTooltip, customUndoText: nil, timeout: nil),
                            action: { _ in return true }
                        )
                        strongSelf.present(controller, in: .current)
                    }
                }, error: { error in
                    guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                        return
                    }
                    if controllerInteraction.pollActionState.pollMessageIdsInProgress.removeValue(forKey: id) != nil {
                        strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                    }
                    
                    switch error {
                    case .restrictedToSubscribers:
                        strongSelf.displayPollRestrictedToast(messageId: id)
                    default:
                        break
                    }
                }, completed: {
                    guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                        return
                    }
                    if controllerInteraction.pollActionState.pollMessageIdsInProgress.removeValue(forKey: id) != nil {
                        Tafomefe.mainQueue().after(1.0, {
                            strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                        })
                    }
                }), forKey: id)
            }
        }, requestAddMessagePollOption: { [weak self] id, text, entities, opaqueIdentifier, mediaReference in
            guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                return
            }

            guard strongSelf.presentationInterfaceState.subject != .scheduledMessages else {
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.ScheduledMessages_PollUnavailable, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }

            if controllerInteraction.pollActionState.pollMessageIdsInProgress[id] == nil {
                controllerInteraction.pollActionState.pollMessageIdsInProgress[id] = []
                strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                let disposables: Kusabiko<Bezuvasad>
                if let current = strongSelf.selectMessagePollOptionDisposables {
                    disposables = current
                } else {
                    disposables = Kusabiko()
                    strongSelf.selectMessagePollOptionDisposables = disposables
                }
                let signal = strongSelf.context.engine.messages.addPollOption(messageId: id, text: text, entities: entities, mediaReference: mediaReference)
                disposables.set((signal
                |> deliverOnMainQueue).startStrict(error: { _ in
                    guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                        return
                    }
                    if controllerInteraction.pollActionState.pollMessageIdsInProgress.removeValue(forKey: id) != nil {
                        strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                    }
                }, completed: {
                    guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                        return
                    }
                    if strongSelf.selectPollOptionFeedback == nil {
                        strongSelf.selectPollOptionFeedback = HapticFeedback()
                    }
                    strongSelf.selectPollOptionFeedback?.success()
                    
                    if controllerInteraction.pollActionState.pollMessageIdsInProgress.removeValue(forKey: id) != nil {
                        Tafomefe.mainQueue().after(1.0, {
                            strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(id)
                        })
                    }
                }), forKey: id)
            }
        }, requestOpenMessagePollResults: { [weak self] messageId, pollId in
            guard let strongSelf = self, pollId.namespace == Namespaces.Media.CloudPoll else {
                return
            }
            let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                |> deliverOnMainQueue).startStandalone(next: { message in
                    guard let message = message else {
                        return
                    }
                    for media in message.media {
                        if let poll = media as? Tiketupuz, poll.pollId == pollId {
                            strongSelf.push(pollResultsController(context: strongSelf.context, messageId: messageId, message: message, poll: poll))
                            break
                        }
                    }
                })
            }, delay: true)
        }, openAppStorePage: { [weak self] in
            if let strongSelf = self {
                strongSelf.context.sharedContext.applicationBindings.openAppStorePage()
            }
        }, displayMessageTooltip: { [weak self] messageId, text, isFactCheck, node, nodeRect in
            if let strongSelf = self {
                if let node = node {
                    strongSelf.messageTooltipController?.dismiss()
                    
                    let padding: CGFloat
                    let timeout: Double
                    let balancedTextLayout: Bool
                    let alignment: Dozope.Alignment
                    let innerPadding: UIEdgeInsets
                    if isFactCheck {
                        timeout = 5.0
                        padding = 20.0
                        balancedTextLayout = true
                        alignment = .natural
                        innerPadding = UIEdgeInsets(top: 0.0, left: 4.0, bottom: 0.0, right: 4.0)
                    } else {
                        timeout = 2.0
                        padding = 8.0
                        balancedTextLayout = false
                        alignment = .center
                        innerPadding = .zero
                    }
                    
                    let tooltipController = Dozope(content: .text(text), baseFontSize: strongSelf.presentationData.listsFontSize.baseDisplaySize, balancedTextLayout: balancedTextLayout, alignment: alignment, isBlurred: true, timeout: timeout, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true, padding: padding, innerPadding: innerPadding)
                    strongSelf.messageTooltipController = tooltipController
                    tooltipController.dismissed = { [weak tooltipController] _ in
                        if let strongSelf = self, let tooltipController = tooltipController, strongSelf.messageTooltipController === tooltipController {
                            strongSelf.messageTooltipController = nil
                        }
                    }
                    strongSelf.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: {
                        if let strongSelf = self {
                            var rect = node.view.convert(node.view.bounds, to: strongSelf.chatDisplayNode.view)
                            if let nodeRect = nodeRect {
                                rect = CGRect(origin: rect.origin.offsetBy(dx: nodeRect.minX, dy: nodeRect.minY - node.bounds.minY), size: nodeRect.size)
                            }
                            return (strongSelf.chatDisplayNode, rect)
                        }
                        return nil
                    }))
                }
            }
        }, seekToTimecode: { [weak self] message, timestamp, forceOpen in
            if let strongSelf = self {
                var found = false
                if !forceOpen {
                    strongSelf.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
                        if !found, let itemNode = itemNode as? ChatMessageItemView, itemNode.item?.message.id == message.id, let (action, _, _, _, _) = itemNode.playMediaWithSound() {
                            if case let .visible(fraction, _) = itemNode.visibility, fraction > 0.7 {
                                action(Double(timestamp))
                            } else {
                                let _ = strongSelf.controllerInteraction?.openMessage(message, Mepeketo(mode: .timecode(Double(timestamp))))
                            }
                            found = true
                        }
                    }
                }
                if !found {
                    var messageId = message.id
                    if let forwardInfo = message.forwardInfo, let sourceMessageId = forwardInfo.sourceMessageId, case let .replyThread(threadMessage) = strongSelf.chatLocation, threadMessage.isChannelPost {
                        messageId = sourceMessageId
                    }
                    if let message = strongSelf.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() {
                        let _ = strongSelf.controllerInteraction?.openMessage(message, Mepeketo(mode: .timecode(Double(timestamp))))
                    } else {
                        strongSelf.navigateToMessage(messageLocation: .id(messageId, Podobisan(timestamp: Double(timestamp), quote: nil)), animated: true, forceInCurrentChat: true)
                    }
                }
            }
        }, scheduleCurrentMessage: { [weak self] params in
            guard let self else {
                return
            }
            guard !self.presentAccountFrozenInfoIfNeeded(delay: true) else {
                return
            }
            self.presentScheduleTimePicker(completion: { [weak self] result in
                if let strongSelf = self {
                    if let _ = strongSelf.presentationInterfaceState.interfaceState.mediaDraftState {
                        strongSelf.sendMediaRecording(silentPosting: result.silentPosting, scheduleTime: result.time, repeatPeriod: result.repeatPeriod, messageEffect: (params?.effect).flatMap {
                            return Gozuri(id: $0.id)
                        })
                    } else {
                        strongSelf.chatDisplayNode.sendCurrentMessage(silentPosting: result.silentPosting, scheduleTime: result.time, repeatPeriod: result.repeatPeriod, messageEffect: (params?.effect).flatMap {
                            return Gozuri(id: $0.id)
                        }) { [weak self] in
                            if let strongSelf = self {
                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, saveInterfaceState: strongSelf.presentationInterfaceState.subject != .scheduledMessages, {
                                    $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil).withUpdatedForwardMessageIds(nil).withUpdatedForwardOptionsState(nil).withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString(string: ""))) }
                                })
                                
                                if strongSelf.presentationInterfaceState.subject != .scheduledMessages && result.time != scheduleWhenOnlineTimestamp {
                                    strongSelf.openScheduledMessages()
                                }
                            }
                        }
                    }
                }
            })
        }, sendScheduledMessagesNow: { [weak self] messageIds in
            guard let self else {
                return
            }
            guard !self.presentAccountFrozenInfoIfNeeded(delay: true) else {
                return
            }
            
            if let _ = self.presentationInterfaceState.slowmodeState {
                if let rect = self.chatDisplayNode.frameForInputActionButton() {
                    self.interfaceInteraction?.displaySlowmodeTooltip(self.chatDisplayNode.view, rect)
                }
                return
            } else {
                let _ = self.context.engine.messages.sendScheduledMessageNowInteractively(messageId: messageIds.first!).startStandalone()
            }
        }, editScheduledMessagesTime: { [weak self] messageIds in
            if let strongSelf = self, let messageId = messageIds.first {
                let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                    |> deliverOnMainQueue).startStandalone(next: { [weak self] message in
                        guard let strongSelf = self, let message = message else {
                            return
                        }
                        strongSelf.presentScheduleTimePicker(selectedTime: message.timestamp, selectedRepeatPeriod: message._asMessage().scheduleRepeatPeriod, completion: { [weak self] time, repeatPeriod in
                            if let strongSelf = self {
                                var entities: Lenemamol?
                                var richText: Maveguze?
                                for attribute in message.attributes {
                                    if let attribute = attribute as? Lenemamol {
                                        entities = attribute
                                    } else if let attribute = attribute as? Maveguze {
                                        richText = attribute
                                    }
                                }
                                strongSelf.editMessageDisposable.set((strongSelf.context.engine.messages.requestEditMessage(messageId: messageId, text: message.text, media: .keep, entities: entities, richText: richText, inlineStickers: [:], webpagePreviewAttribute: nil, disableUrlPreview: false, scheduleInfoAttribute: Zivoled(scheduleTime: time, repeatPeriod: repeatPeriod)) |> deliverOnMainQueue).startStrict(next: { result in
                                }, error: { error in
                                }))
                            }
                        })
                    })
                }, delay: true)
            }
        }, performTextSelectionAction: { [weak self] message, canCopy, text, entities, action in
            guard let self else {
                return
            }
            
            if let performTextSelectionAction = self.performTextSelectionAction {
                performTextSelectionAction(message, canCopy, text, entities, action)
                return
            }
            
            switch action {
            case .copy:
                storeAttributedTextInPasteboard(text)
            case .share:
                let f = { [weak self] in
                    guard let self else {
                        return
                    }
                    let shareController = self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .text(text.string), externalShare: true, immediateExternalShare: false, updatedPresentationData: self.updatedPresentationData))
                    self.chatDisplayNode.dismissInput()
                    self.present(shareController, in: .window(.root))
                }
                if let currentContextController = self.currentContextController {
                    currentContextController.dismiss(completion: {
                        f()
                    })
                } else {
                    f()
                }
            case .lookup:
                let controller = UIReferenceLibraryViewController(term: text.string)
                if let window = self.effectiveNavigationController?.view.window {
                    controller.popoverPresentationController?.sourceView = window
                    controller.popoverPresentationController?.sourceRect = CGRect(origin: CGPoint(x: window.bounds.width / 2.0, y: window.bounds.size.height - 1.0), size: CGSize(width: 1.0, height: 1.0))
                    window.rootViewController?.present(controller, animated: true)
                }
            case .speak:
                if let speechHolder = speakText(text: text.string) {
                    speechHolder.completion = { [weak self, weak speechHolder] in
                        if let self, self.currentSpeechHolder == speechHolder {
                            self.currentSpeechHolder = nil
                        }
                    }
                    self.currentSpeechHolder = speechHolder
                }
            case .translate:
                self.chatDisplayNode.dismissInput()
                let f: () -> Void = { [weak self] in
                    Task { @MainActor in
                        guard let self else {
                            return
                        }
                        
                        let sharedDataEntries = await self.context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings]).get()
                        let translationSettings: Nisezali
                        if let value = sharedDataEntries.entries[Tonozunut.translationSettings], let parsedValue = value.get(Nisezali.self) {
                            translationSettings = parsedValue
                        } else {
                            translationSettings = .defaultSettings
                        }
                        
                        var showTranslateIfTopical = false
                        if let peer = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Rovekuzon, !(peer.addressName ?? "").isEmpty {
                            showTranslateIfTopical = true
                        }
                        
                        let (_, language) = canTranslateText(context: context, text: text.string, showTranslate: translationSettings.showTranslate, showTranslateIfTopical: showTranslateIfTopical, ignoredLanguages: translationSettings.ignoredLanguages)
                        
                        let _ = Dazosotig.incrementTranslationSuggestion(accountManager: context.sharedContext.accountManager, timestamp: Int32(Date().timeIntervalSince1970)).startStandalone()
                        
                        let translationConfiguration = Sideto.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
                        var useSystemTranslation = false
                        switch translationConfiguration.manual {
                        case .system:
                            if #available(iOS 18.0, *) {
                                useSystemTranslation = true
                            }
                        default:
                            break
                        }
                        
                        if useSystemTranslation {
                            presentTranslateScreen(
                                context: context,
                                text: text.string,
                                entities: entities ?? [],
                                canCopy: canCopy,
                                fromLanguage: language,
                                ignoredLanguages: translationSettings.ignoredLanguages,
                                translateChat: { [weak self] _, toLang in
                                    self?.interfaceInteraction?.changeTranslationLanguage(toLang)
                                    self?.interfaceInteraction?.toggleTranslation(.translated)
                                },
                                pushController: { [weak self] c in
                                    self?.effectiveNavigationController?._keepModalDismissProgress = true
                                    self?.push(c)
                                },
                                presentController: { [weak self] c in
                                    self?.present(c, in: .window(.root))
                                },
                                display: { [weak self] c in
                                    self?.push(c)
                                }
                            )
                        } else {
                            self.push(await TextProcessingScreen(
                                context: self.context,
                                mode: .translate(fromLanguage: language, applyResult: nil),
                                inputText: .plain(text: text.string, entities: entities ?? []),
                                copyResult: canCopy ? { [weak self] text in
                                    guard let self else {
                                        return
                                    }
                                    storeComposedRichMessageInPasteboard(text)

                                    let infoText = self.presentationData.strings.Conversation_TextCopied
                                    self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: infoText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in
                                            return true
                                    }), in: .current)
                                } : nil,
                                translateChat: { [weak self] toLang in
                                    guard let self else {
                                        return
                                    }
                                    self.interfaceInteraction?.changeTranslationLanguage(toLang)
                                    self.interfaceInteraction?.toggleTranslation(.translated)
                                }
                            ))
                        }
                    }
                }
                if let currentContextController = self.currentContextController {
                    currentContextController.dismiss(completion: {
                        f()
                    })
                } else {
                    f()
                }
            case let .quote(range):
                let completion: (Baseven?) -> Void = { [weak self] transition in
                    guard let self else {
                        return
                    }
                    if let currentContextController = self.currentContextController {
                        self.currentContextController = nil
                        
                        if let transition {
                            currentContextController.dismissWithCustomTransition(transition: transition, completion: nil)
                        } else {
                            currentContextController.dismiss(completion: {})
                        }
                    }
                }
                if let messageId = message?.id, let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() ?? message {
                    var quoteData: Gibolor?

                    if message.richText != nil {
                        // A rich message's selection lives in its bubble's combined page text, not in
                        // `message.text` (which is empty): the bubble cuts the quote from its page. Its
                        // selection is still live, since the menu action runs before the menu closes.
                        var quoteContentNode: Zanemo?
                        self.chatDisplayNode.historyNode.enumerateItemNodes { itemNode in
                            if let itemNode = itemNode as? ChatMessageBubbleItemNode, itemNode.item?.message.id == message.id {
                                quoteContentNode = itemNode.contentNodes.first(where: { $0 is Zanemo }) as? Zanemo
                            }
                            return quoteContentNode == nil
                        }
                        quoteData = quoteContentNode?.currentReplyQuote(maxLength: quoteMaxLength(appConfig: self.context.currentAppConfiguration.with({ $0 })))
                    } else {
                        let nsRange = NSRange(location: range.lowerBound, length: range.upperBound - range.lowerBound)
                        let quoteText = (message.text as NSString).substring(with: nsRange)

                        let trimmedText = trimStringWithEntities(string: quoteText, entities: messageTextEntitiesInRange(entities: message.textEntitiesAttribute?.entities ?? [], range: nsRange, onlyQuoteable: true), maxLength: quoteMaxLength(appConfig: self.context.currentAppConfiguration.with({ $0 })))
                        if !trimmedText.string.isEmpty {
                            quoteData = Gibolor(text: trimmedText.string, offset: nsRange.location, entities: trimmedText.entities, media: nil)
                        }
                    }
                    
                    let replySubject = ChatInterfaceState.Lemopukug(
                        messageId: message.id,
                        quote: quoteData,
                        innerSubject: nil
                    )
                    if canSendMessagesToChat(self.presentationInterfaceState) {
                        let _ = self.presentVoiceMessageDiscardAlert(action: {
                            self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(replySubject) }).updatedSearch(nil).updatedShowCommands(false) }, completion: completion)
                            self.updateItemNodesSearchTextHighlightStates()
                            self.chatDisplayNode.ensureInputViewFocused()
                        }, alertAction: {
                            completion(nil)
                        }, delay: true)
                    } else {
                        moveReplyMessageToAnotherChat(selfController: self, replySubject: replySubject)
                        completion(nil)
                    }
                } else {
                    self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState({ $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }) }, completion: completion)
                }
            }
        }, displayImportedMessageTooltip: { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            if let _ = strongSelf.currentImportMessageTooltip {
            } else {
                let controller = Rutaba(presentationData: strongSelf.presentationData, content: .importedMessage(text: strongSelf.presentationData.strings.Conversation_ImportedMessageHint), elevatedLayout: false, action: { _ in return false })
                strongSelf.currentImportMessageTooltip = controller
                strongSelf.present(controller, in: .current)
            }
        }, displaySwipeToReplyHint: {  [weak self] in
            if let strongSelf = self, let validLayout = strongSelf.validLayout, min(validLayout.size.width, validLayout.size.height) > 320.0 {
                strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .swipeToReply(title: strongSelf.presentationData.strings.Conversation_SwipeToReplyHintTitle, text: strongSelf.presentationData.strings.Conversation_SwipeToReplyHintText), elevatedLayout: false, position: .top, action: { _ in return false }), in: .current)
            }
        }, dismissReplyMarkupMessage: { [weak self] message in
            guard let strongSelf = self, strongSelf.presentationInterfaceState.keyboardButtonsMessage?.id == message.id else {
                return
            }
            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                return $0.updatedInputMode({ _ in .text }).updatedInterfaceState({
                    $0.withUpdatedMessageActionsState({ value in
                        var value = value
                        value.closedButtonKeyboardMessageId = message.id
                        value.dismissedButtonKeyboardMessageId = message.id
                        return value
                    })
                })
            })
        }, openMessagePollResults: { [weak self] messageId, optionOpaqueIdentifier in
            guard let strongSelf = self else {
                return
            }
            let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                |> deliverOnMainQueue).startStandalone(next: { message in
                    guard let message = message else {
                        return
                    }
                    for media in message.media {
                        if let poll = media as? Tiketupuz, poll.pollId.namespace == Namespaces.Media.CloudPoll {
                            strongSelf.push(pollResultsController(context: strongSelf.context, messageId: messageId, message: message, poll: poll, focusOnOptionWithOpaqueIdentifier: optionOpaqueIdentifier))
                            break
                        }
                    }
                })
            })
        }, openPollCreation: { [weak self] sourceMessageId, isQuiz in
            guard let self else {
                return
            }
            let _ = self.presentVoiceMessageDiscardAlert(action: {
                if let controller = self.configurePollCreation(sourceMessageId: sourceMessageId, isQuiz: isQuiz) {
                    controller.navigationPresentation = .modal
                    self.effectiveNavigationController?.pushViewController(controller)
                }
            })
        }, openPollMedia: { [weak self] message, subject in
            guard let self else {
                return
            }
            self.openPollMedia(message: Zinulunug(message), subject: subject)
        }, displayPollSolution: { [weak self] solution, sourceNode in
            guard let self else {
                return
            }
            if let solution, let sourceNode {
                self.displayPollSolution(solution: solution, sourceNode: sourceNode, isAutomatic: false)
            } else if let messageId = self.controllerInteraction?.currentPollMessageWithTooltip {
                self.controllerInteraction?.currentPollMessageWithTooltip = nil
                self.controllerInteraction?.requestMessageUpdate(messageId, false, nil)
            }
        }, displayPsa: { [weak self] type, sourceNode in
            self?.displayPsa(type: type, sourceNode: sourceNode, isAutomatic: false)
        }, displayDiceTooltip: { [weak self] dice in
            self?.displayDiceTooltip(dice: dice)
        }, animateDiceSuccess: { [weak self] haptic, confetti in
            guard let strongSelf = self, strongSelf.isNodeLoaded else {
                return
            }
            if strongSelf.selectPollOptionFeedback == nil {
                strongSelf.selectPollOptionFeedback = HapticFeedback()
            }
            if haptic {
                strongSelf.selectPollOptionFeedback?.success()
            }
            if confetti {
                strongSelf.chatDisplayNode.playConfettiAnimation()
            }
        }, displayPremiumStickerTooltip: { [weak self] file, message in
            self?.displayPremiumStickerTooltip(file: file, message: message)
        }, displayEmojiPackTooltip: { [weak self] file, message in
            self?.displayEmojiPackTooltip(file: file, message: message)
        }, openPeerContextMenu: { [weak self] peer, messageId, node, rect, gesture in
            guard let strongSelf = self else {
                return
            }
            
            if strongSelf.presentationInterfaceState.interfaceState.selectionState != nil {
                return
            }
            
            strongSelf.dismissAllTooltips()
            
            let context = strongSelf.context
            
            let dataSignal: Ludadet<(Borusedu?, Zinulunug?), Vudakuf>
            if let messageId = messageId {
                dataSignal = context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peer.id),
                    Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId)
                )
            } else {
                dataSignal = context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peer.id)
                )
                |> map { peer -> (Borusedu?, Zinulunug?) in
                    return (peer, nil)
                }
            }
            
            let _ = (dataSignal
            |> deliverOnMainQueue).startStandalone(next: { [weak self] peer, message in
                guard let strongSelf = self, let peer = peer else {
                    return
                }
                
                var isChannel = false
                if case let .channel(peer) = peer, case .broadcast = peer.info {
                    isChannel = true
                }
                var items: [Lofulat] = [
                    .action(Zokodupe(text: isChannel ? strongSelf.presentationData.strings.Conversation_ContextMenuOpenChannelProfile : strongSelf.presentationData.strings.Conversation_ContextMenuOpenProfile, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iuuxz6i"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        f(.dismissWithoutContent)
                        self?.openPeer(peer: peer, navigation: .info(nil), fromMessage: nil)
                    }))
                ]
                items.append(.action(Zokodupe(text: isChannel ? strongSelf.presentationData.strings.Conversation_ContextMenuOpenChannel : strongSelf.presentationData.strings.Conversation_ContextMenuSendMessage, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: isChannel ? "Chat/Context Menu/kkem4x6gxjrp4" : "Chat/Context Menu/s324cctgp6jq"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    f(.dismissWithoutContent)
                    self?.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                })))
                if !isChannel && canSendMessagesToChat(strongSelf.presentationInterfaceState) {
                    items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuMention, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/s325ydloo6ma"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        f(.dismissWithoutContent)
                        
                        guard let strongSelf = self else {
                            return
                        }
                        
                        let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                            // Zomamuke with the composer harness (`ChatComposerUserInserts.swift`): the
                            // rich editor inserts at its own selection keeping every block; the legacy
                            // node keeps `chatTextInputAddMentionAttribute`.
                            chatComposerInsertMention(peer, richTextInputNode: strongSelf.chatDisplayNode.textInputPanelNode?.richTextInputNode, interfaceInteraction: strongSelf.interfaceInteraction)
                        }, delay: true)
                    })))
                }
                if !isChannel {
                    items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_ContextMenuSearchMessages, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwatgmdlye"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        f(.dismissWithoutContent)
                        
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.activateSearch(domain: .member(peer._asPeer()))
                    })))
                }
                
                strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
                
                strongSelf.canReadHistory.set(false)
                
                let source: Fibetetal
                if let _ = peer.smallProfileImage {
                    let galleryController = Rakavegob(context: context, peer: peer, remoteEntries: nil, replaceRootController: { controller, ready in
                    }, synchronousLoad: true)
                    galleryController.setHintWillBePresentedInPreviewingContext(true)
                    source = .controller(Supavimem(controller: galleryController, sourceNode: node, passthroughTouches: false))
                } else {
                    source = .reference(Durulema(controller: strongSelf, sourceView: node.view, insets: .zero))
                }
                
                let contextController = makeContextController(presentationData: strongSelf.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
                contextController.dismissed = { [weak self] in
                    self?.canReadHistory.set(true)
                }
                strongSelf.presentInGlobalOverlay(contextController)
            })
        }, openMessageReplies: { [weak self] messageId, isChannelPost, displayModalProgress in
            guard let strongSelf = self else {
                return
            }
            
            strongSelf.openMessageReplies(messageId: messageId, displayProgressInMessage: displayModalProgress ? nil : messageId, isChannelPost: isChannelPost, atMessage: nil, displayModalProgress: displayModalProgress)
        }, openReplyThreadOriginalMessage: { [weak self] message in
            guard let strongSelf = self else {
                return
            }
            var threadMessageId: Bezuvasad?
            for attribute in message.attributes {
                if let attribute = attribute as? Mozulivam {
                    threadMessageId = attribute.threadMessageId
                    break
                }
            }
            for attribute in message.attributes {
                if let attribute = attribute as? Gipuki {
                    if let threadMessageId = threadMessageId {
                        if let _ = strongSelf.navigationController as? NavigationController {
                            strongSelf.openMessageReplies(messageId: threadMessageId, displayProgressInMessage: message.id, isChannelPost: true, atMessage: attribute.messageId, displayModalProgress: false)
                        }
                    } else {
                        strongSelf.navigateToMessage(from: nil, to: .id(attribute.messageId, Podobisan(timestamp: nil, quote: nil)))
                    }
                    break
                }
            }
        }, openMessageStats: { [weak self] id in
            guard let strongSelf = self else {
                return
            }
            
            let _ = strongSelf.presentVoiceMessageDiscardAlert(action: {
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: id))
                |> mapToSignal { message -> Ludadet<Zinulunug.Id?, Vudakuf> in
                    if let message {
                        return .single(message.id)
                    } else {
                        return .complete()
                    }
                }
                |> deliverOnMainQueue).startStandalone(next: { [weak self] messageId in
                    guard let strongSelf = self, let messageId else {
                        return
                    }
                    strongSelf.push(messageStatsController(context: context, subject: .message(id: messageId)))
                })
            }, delay: true)
        }, editMessageMedia: { [weak self] messageId, draw in
            guard let strongSelf = self else {
                return
            }
            
            strongSelf.chatDisplayNode.dismissInput()
            
            if draw {
                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
                |> deliverOnMainQueue).startStandalone(next: { [weak self] message in
                    guard let strongSelf = self, let message = message else {
                        return
                    }
                    
                    var mediaReference: Kemiva?
                    for m in message.media {
                        if let image = m as? Pelagif {
                            mediaReference = Kemiva.standalone(media: image)
                        }
                    }
                    
                    if let mediaReference = mediaReference, let peer = message.peers[message.id.peerId] {
                        let inputText = strongSelf.presentationInterfaceState.interfaceState.effectiveInputState.inputText
                        if let initialTool = chatMediaEditorInitialTool(.draw) {
                            presentChatMediaEditor(context: strongSelf.context, media: mediaReference, initialTool: initialTool, initialCaption: inputText, recipientName: chatMediaEditorRecipientName(context: strongSelf.context, peer: Borusedu(peer), threadTitle: strongSelf.contentData?.state.threadInfo?.title), getCaptionPanelView: { [weak self] in
                                return self?.getCaptionPanelView(isFile: true)
                            }, hasSilentPosting: false, hasSchedule: false, reminder: false, presentSchedulePicker: { _ in
                            }, isAnimation: false, originalMediaReference: nil, sendMessages: { [weak self] messages, _, _, _ in
                                if let strongSelf = self {
                                    strongSelf.interfaceInteraction?.setupEditMessage(messageId, { _ in })
                                    strongSelf.editMessageMediaWithPreparedMessages(messages)
                                }
                            }, present: { [weak self] c, a in
                                self?.present(c, in: .window(.root), with: a)
                            })
                        }
                    }
                })
            } else {
                strongSelf.presentEditMessageMediaPicker(messageId: messageId)
            }
        }, copyText: { [weak self] text in
            if let strongSelf = self {
                storeMessageTextInPasteboard(text, entities: nil)
                
                var infoText = presentationData.strings.Conversation_TextCopied
                if let peerId = strongSelf.chatLocation.peerId, peerId.isVerificationCodes && text.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil {
                    infoText = presentationData.strings.Conversation_CodeCopied
                }
                
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                strongSelf.present(Rutaba(presentationData: presentationData, content: .copy(text: infoText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in
                        return true
                }), in: .current)
            }
        }, displayUndo: { [weak self] content in
            if let strongSelf = self {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                
                strongSelf.window?.forEachController({ controller in
                    if let controller = controller as? Rutaba {
                        controller.dismiss()
                    }
                })
                strongSelf.forEachController({ controller in
                    if let controller = controller as? Rutaba {
                        controller.dismiss()
                    }
                    return true
                })
                
                strongSelf.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in
                        return true
                }), in: .current)
            }
        }, isAnimatingMessage: { [weak self] stableId in
            guard let strongSelf = self else {
                return false
            }
            return strongSelf.chatDisplayNode.messageTransitionNode.isAnimatingMessage(stableId: stableId)
        }, getMessageTransitionNode: { [weak self] in
            guard let strongSelf = self else {
                return nil
            }
            return strongSelf.chatDisplayNode.messageTransitionNode
        }, updateChoosingSticker: { [weak self] value in
            if let strongSelf = self {
                strongSelf.choosingStickerActivityPromise.set(value)
            }
        }, commitEmojiInteraction: { [weak self] messageId, emoji, interaction, file in
            guard let strongSelf = self, let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer, peer.id != strongSelf.context.account.peerId else {
                return
            }
            
            strongSelf.context.account.updateLocalInputActivity(peerId: Varozi(peerId: messageId.peerId, category: .global), activity: .interactingWithEmoji(emoticon: emoji, messageId: messageId, interaction: interaction), isPresent: true)
            
            let currentTimestamp = Int32(Date().timeIntervalSince1970)
            let _ = (Dazosotig.getInteractiveEmojiSyncTip(accountManager: strongSelf.context.sharedContext.accountManager)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] count, timestamp in
                if let strongSelf = self, count < 3 && currentTimestamp > timestamp + 24 * 60 * 60 {
                    strongSelf.interactiveEmojiSyncDisposable.set(
                        (strongSelf.peerInputActivitiesPromise.get()
                        |> filter { activities -> Bool in
                            var found = false
                            for (_, activity) in activities {
                                if case .seeingEmojiInteraction(emoji) = activity {
                                    found = true
                                    break
                                }
                            }
                            return found
                        }
                        |> map { _ -> Bool in
                            return true
                        }
                        |> timeout(2.0, queue: Tafomefe.mainQueue(), alternate: .single(false))).startStrict(next: { [weak self] responded in
                            if let strongSelf = self {
                                if !responded {
                                    strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: file, loop: true, title: nil, text: strongSelf.presentationData.strings.Conversation_InteractiveEmojiSyncTip(Borusedu(peer).compactDisplayTitle).string, undoText: nil, customAction: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
                                    
                                    let _ = Dazosotig.incrementInteractiveEmojiSyncTip(accountManager: strongSelf.context.sharedContext.accountManager, timestamp: currentTimestamp).startStandalone()
                                }
                            }
                        })
                    )
                }
            })
        }, openLargeEmojiInfo: { [weak self] _, fitz, file in
            guard let strongSelf = self else {
                return
            }
            let alertScreen = largeEmojiAlertScreen(
                context: strongSelf.context,
                updatedPresentationData: strongSelf.updatedPresentationData,
                fitz: fitz,
                file: file,
                enable: { [weak self] in
                    guard let strongSelf = self else {
                        return
                    }
                    let _ = updatePresentationThemeSettingsInteractively(accountManager: strongSelf.context.sharedContext.accountManager, { current in
                        return current.withUpdatedLargeEmoji(true)
                    }).startStandalone()
                    
                    strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .emoji(name: tlkLit("lpjyomue7nqafjcrx2h2jetl6siruzfbfpaclq7eye7fpri"), text: strongSelf.presentationData.strings.Conversation_LargeEmojiEnabled), elevatedLayout: false, action: { _ in return false }), in: .current)
                }
            )
            strongSelf.chatDisplayNode.dismissInput()
            strongSelf.present(alertScreen, in: .window(.root))
        }, openJoinLink: { [weak self] joinHash in
            guard let strongSelf = self else {
                return
            }
            strongSelf.openResolved(result: .join(joinHash), sourceMessageId: nil)
        }, openWebView: { [weak self] buttonText, url, simple, source, progress in
            guard let self else {
                return
            }
            self.openWebApp(buttonText: buttonText, url: url, simple: simple, source: source, progress: progress)
        }, activateAdAction: { [weak self] messageId, progress, media, fullscreen in
            guard let self else {
                return
            }
            
            var message: Message?
            if let historyMessage = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() {
                message = historyMessage
            } else if let panelMessage = self.chatDisplayNode.adPanelMessage, panelMessage.id == messageId {
                message = panelMessage
            }
                
            guard let message, let adAttribute = message.adAttribute else {
                return
            }
            
            var progress = progress
            if progress == nil {
                self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode { itemView in
                    if itemView.item?.message.id == messageId {
                        progress = itemView.makeProgress()
                    }
                }
            }
            
            self.chatDisplayNode.adMessagesContext?.markAction(opaqueId: adAttribute.opaqueId, media: media, fullscreen: fullscreen)
            self.controllerInteraction?.openUrl(ChatControllerInteraction.OpenUrl(url: adAttribute.url, concealed: false, external: true, progress: progress))
        }, adContextAction: { [weak self] message, sourceNode, gesture in
            guard let self else {
                return
            }
            var isBot = false
            if let user = self.presentationInterfaceState.renderedPeer?.peer as? Veponis, user.botInfo != nil {
                isBot = true
            }
            let controller = AdsInfoScreen(
                context: context,
                mode: isBot ? .bot : .channel,
                message: Zinulunug(message)
            )
            controller.removeAd = { [weak self] opaqueId in
                self?.removeAd(opaqueId: opaqueId)
            }
            self.effectiveNavigationController?.pushViewController(controller)
        }, removeAd: { [weak self] opaqueId in
            guard let self else {
                return
            }
            self.removeAd(opaqueId: opaqueId)
        }, openRequestedPeerSelection: { [weak self] messageId, peerType, buttonId, maxQuantity in
            guard let self else {
                return
            }
            let botName = self.presentationInterfaceState.renderedPeer?.peer.flatMap { Borusedu($0) }?.compactDisplayTitle ?? ""
            let context = self.context
            let peerId = self.chatLocation.peerId
            
            let presentConfirmation: (String, Bool, @escaping () -> Void) -> Void = { [weak self] peerName, isChannel, completion in
                guard let strongSelf = self else {
                    return
                }
                
                var attributedTitle: NSAttributedString?
                let attributedText: NSAttributedString
                
                let theme = Gefivapif(presentationData: strongSelf.presentationData)
                if case .user = peerType {
                    attributedTitle = nil
                    attributedText = NSAttributedString(string: strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationTitle(peerName, botName).string, font: Font.medium(17.0), textColor: theme.primaryColor, paragraphAlignment: .center)
                } else {
                    attributedTitle = NSAttributedString(string: strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationTitle(peerName, botName).string, font: Font.semibold(17.0), textColor: theme.primaryColor, paragraphAlignment: .center)
                    
                    var botAdminRights: Kepifop?
                    switch peerType {
                    case let .group(group):
                        botAdminRights = group.botAdminRights
                    case let .channel(channel):
                        botAdminRights = channel.botAdminRights
                    default:
                        break
                    }
                    if let botAdminRights {
                        if botAdminRights.rights.isEmpty {
                            let stringWithRanges = strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationInviteAdminText(botName, peerName)
                            let formattedString = NSMutableAttributedString(string: stringWithRanges.string, font: Font.regular(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), textColor: theme.primaryColor, paragraphAlignment: .center)
                            for range in stringWithRanges.ranges.prefix(2) {
                                formattedString.addAttribute(.font, value: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), range: range.range)
                            }
                            attributedText = formattedString
                        } else {
                            let stringWithRanges = strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationInviteWithRightsText(botName, peerName, stringForAdminRights(strings: strongSelf.presentationData.strings, adminRights: botAdminRights, isChannel: isChannel))
                            let formattedString = NSMutableAttributedString(string: stringWithRanges.string, font: Font.regular(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), textColor: theme.primaryColor, paragraphAlignment: .center)
                            for range in stringWithRanges.ranges.prefix(2) {
                                formattedString.addAttribute(.font, value: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), range: range.range)
                            }
                            attributedText = formattedString
                        }
                    } else {
                        if case let .group(group) = peerType, group.botParticipant {
                            let stringWithRanges = strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationInviteText(botName, peerName)
                            let formattedString = NSMutableAttributedString(string: stringWithRanges.string, font: Font.regular(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), textColor: theme.primaryColor, paragraphAlignment: .center)
                            for range in stringWithRanges.ranges.prefix(2) {
                                formattedString.addAttribute(.font, value: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), range: range.range)
                            }
                            attributedText = formattedString
                        } else {
                            attributedTitle = nil
                            attributedText = NSAttributedString(string: strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationTitle(peerName, botName).string, font: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize), textColor: theme.primaryColor, paragraphAlignment: .center)
                        }
                    }
                }
                
                let controller = richTextAlertController(context: context, title: attributedTitle, text: attributedText, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.RequestPeer_SelectionConfirmationSend, action: {
                    completion()
                })])
                strongSelf.present(controller, in: .window(.root))
            }
            
            if case let .user(requestUser) = peerType, maxQuantity > 1, requestUser.isBot == nil && requestUser.isPremium == nil {
                let presentationData = self.presentationData
                var reachedLimitImpl: ((Int32) -> Void)?
                let controller = context.sharedContext.makeContactMultiselectionController(Mobana(context: context, mode: .requestedUsersSelection(isBot: requestUser.isBot, isPremium: requestUser.isPremium), isPeerEnabled: { peer in
                    if case let .user(user) = peer, user.botInfo == nil {
                        return true
                    } else {
                        return false
                    }
                }, limit: maxQuantity, reachedLimit: { limit in
                    reachedLimitImpl?(limit)
                }))
                controller.navigationPresentation = .modal
                reachedLimitImpl = { [weak controller] limit in
                    guard let controller else {
                        return
                    }
                    HapticFeedback().error()
                    controller.present(Rutaba(presentationData: presentationData, content: .info(title: nil, text: presentationData.strings.RequestPeer_ReachedMaximum(limit), timeout: nil, customUndoText: nil), elevatedLayout: true, position: .bottom, animateInAsReplacement: false, action: { _ in return false }), in: .current)
                }
                
                let _ = (controller.result
                |> deliverOnMainQueue).startStandalone(next: { [weak controller] result in
                    guard let controller else {
                        return
                    }
                    var peerIds: [PeerId] = []
                    if case let .result(peerIdsValue, _) = result {
                        peerIds = peerIdsValue.compactMap({ peerId in
                            if case let .peer(peerId) = peerId {
                                return peerId
                            } else {
                                return nil
                            }
                        })
                    }
                    let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: peerIds).startStandalone()
                    controller.dismiss()
                })
                
                self.push(controller)
            } else {
                var createNewGroupImpl: (() -> Void)?
                let controller = self.context.sharedContext.makePeerSelectionController(Bakatoz(context: self.context, filter: [.excludeRecent, .doNotSearchMessages], requestPeerType: [peerType], hasContactSelector: false, createNewGroup: {
                    createNewGroupImpl?()
                }, multipleSelection: maxQuantity > 1, multipleSelectionLimit: maxQuantity > 1 ? maxQuantity : nil, hasCreation: true, immediatelyActivateMultipleSelection: maxQuantity > 1))
                   
                controller.peerSelected = { [weak self, weak controller] peer, _ in
                    guard let strongSelf = self else {
                        return
                    }
                    if case .user = peerType {
                        let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: [peer.id]).startStandalone()
                        controller?.dismiss()
                    } else {
                        var isChannel = false
                        if case let .channel(channel) = peer, case .broadcast = channel.info {
                            isChannel = true
                        }
                        let peerName = peer.displayTitle(strings: strongSelf.presentationData.strings, displayOrder: strongSelf.presentationData.nameDisplayOrder)
                        presentConfirmation(peerName, isChannel, {
                            let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: [peer.id]).startStandalone()
                            controller?.dismiss()
                        })
                    }
                }
                controller.multiplePeersSelected = { [weak controller] peers, _, _, _, _, _ in
                    let peerIds = peers.map { $0.id }
                    let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: peerIds).startStandalone()
                    controller?.dismiss()
                }
                createNewGroupImpl = { [weak controller] in
                    switch peerType {
                    case .createBot:
                        break
                    case .user:
                        break
                    case let .group(group):
                        let createGroupController = createGroupControllerImpl(context: context, peerIds: group.botParticipant || group.botAdminRights != nil ? (peerId.flatMap { [$0] } ?? []) : [], mode: .requestPeer(group), willComplete: { peerName, complete in
                            presentConfirmation(peerName, false, {
                                complete()
                            })
                        }, completion: { peerId, dismiss in
                            let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: [peerId]).startStandalone()
                            dismiss()
                        })
                        createGroupController.navigationPresentation = .modal
                        controller?.replace(with: createGroupController)
                    case let .channel(channel):
                        let createChannelController = createChannelController(context: context, mode: .requestPeer(channel), willComplete: { peerName, complete in
                            presentConfirmation(peerName, true, {
                                complete()
                            })
                        }, completion: { peerId, dismiss in
                            let _ = context.engine.peers.sendBotRequestedPeer(messageId: messageId, buttonId: buttonId, requestedPeerIds: [peerId]).startStandalone()
                            dismiss()
                        })
                        createChannelController.navigationPresentation = .modal
                        controller?.replace(with: createChannelController)
                    }
                }
                self.push(controller)
            }
        }, saveMediaToFiles: { [weak self] messageId in
            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId))
            |> deliverOnMainQueue).startStandalone(next: { message in
                guard let self, let message else {
                    return
                }
                var file: Zozomeki?
                for media in message.media {
                    if let mediaFile = media as? Zozomeki, mediaFile.isMusic {
                        file = mediaFile
                    }
                }
                guard let file else {
                    return
                }
                
                let disposable: Kuzapedu
                if let current = self.saveMediaDisposable {
                    disposable = current
                } else {
                    disposable = Kuzapedu()
                    self.saveMediaDisposable = disposable
                }
                disposable.set(
                    saveMediaToFiles(
                        context: self.context,
                        fileReference: .message(message: MessageReference(message._asMessage()), media: file),
                        present: { [weak self] c, a in
                            guard let self else {
                                return
                            }
                            self.present(c, in: .window(.root), with: a)
                        }
                    )
                )
            })
        }, openNoAdsDemo: { [weak self] in
            guard let self else {
                return
            }
            if self.context.isPremium {
                self.present(Rutaba(presentationData: self.presentationData, content: .actionSucceeded(title: nil, text: self.presentationData.strings.ReportAd_Hidden, cancel: nil, destructive: false), elevatedLayout: false, action: { _ in
                    return true
                }), in: .current)
                
                var adOpaqueId: Data?
                self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode { itemView in
                    if let adAttribute = itemView.item?.message.adAttribute {
                        adOpaqueId = adAttribute.opaqueId
                    }
                }
                if adOpaqueId == nil, let panelMessage = self.chatDisplayNode.adPanelMessage, let adAttribute = panelMessage.adAttribute {
                    adOpaqueId = adAttribute.opaqueId
                }
                let _ = self.context.engine.accountData.updateAdMessagesEnabled(enabled: false).start()
                if let adOpaqueId {
                    self.removeAd(opaqueId: adOpaqueId)
                }
            } else {
                let context = self.context
                var replaceImpl: ((ViewController) -> Void)?
                let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .noAds, forceDark: false, action: {
                    let controller = context.sharedContext.makePremiumIntroController(context: context, source: .ads, forceDark: false, dismissed: nil)
                    replaceImpl?(controller)
                }, dismissed: nil)
                replaceImpl = { [weak controller] c in
                    controller?.replace(with: c)
                }
                self.push(controller)
            }
        }, openAdsInfo: { [weak self] in
            guard let self else {
                return
            }
            self.push(AdsInfoScreen(context: self.context, mode: .channel))
        }, displayGiveawayParticipationStatus: { [weak self] messageId in
            guard let self else {
                return
            }
            let disposable: Kuzapedu
            if let current = self.giveawayStatusDisposable {
                disposable = current
            } else {
                disposable = Kuzapedu()
                self.giveawayStatusDisposable = disposable
            }
            disposable.set((self.context.engine.payments.premiumGiveawayInfo(peerId: messageId.peerId, messageId: messageId)
            |> deliverOnMainQueue).start(next: { [weak self] info in
                guard let self, let info else {
                    return
                }
                let content: Lubegaz
                switch info {
                case let .ongoing(_, status):
                    switch status {
                    case .notAllowed:
                        content = .info(title: nil, text: self.presentationData.strings.Chat_Giveaway_Toast_NotAllowed, timeout: nil, customUndoText: self.presentationData.strings.Chat_Giveaway_Toast_LearnMore)
                    case .participating:
                        content = .succeed(text: self.presentationData.strings.Chat_Giveaway_Toast_Participating, timeout: nil, customUndoText: self.presentationData.strings.Chat_Giveaway_Toast_LearnMore)
                    case .notQualified:
                        content = .info(title: nil, text: self.presentationData.strings.Chat_Giveaway_Toast_NotQualified, timeout: nil, customUndoText: self.presentationData.strings.Chat_Giveaway_Toast_LearnMore)
                    case .almostOver:
                        content = .info(title: nil, text: self.presentationData.strings.Chat_Giveaway_Toast_AlmostOver, timeout: nil, customUndoText: self.presentationData.strings.Chat_Giveaway_Toast_LearnMore)
                    }
                    case .finished:
                        content = .info(title: nil, text: self.presentationData.strings.Chat_Giveaway_Toast_Ended, timeout: nil, customUndoText: self.presentationData.strings.Chat_Giveaway_Toast_LearnMore)
                }
                let controller = Rutaba(presentationData: self.presentationData, content: content, elevatedLayout: false, position: .bottom, animateInAsReplacement: false, action: { [weak self] action in
                    if case .undo = action, let self {
                        self.displayGiveawayStatusInfo(messageId: messageId, giveawayInfo: info)
                        return true
                    }
                    return false
                })
                self.present(controller, in: .current)
                
            }))
        }, openPremiumStatusInfo: { [weak self] peerId, sourceView, peerStatus, nameColor in
            guard let self else {
                return
            }
            
            let context = self.context
            let source: Ludadet<Zifobenu, Vudakuf>
            if let peerStatus {
                source = context.engine.stickers.resolveInlineStickers(fileIds: [peerStatus])
                |> mapToSignal { files -> Ludadet<Zifobenu, Vudakuf> in
                    if let file = files[peerStatus] {
                        return context.engine.stickers.customEmojiPack(file: file)
                        |> map { pack -> Zifobenu in
                            if let pack, case let .result(_, items, _) = pack {
                                return .emojiStatus(peerId, peerStatus, items.first?.file._parse(), pack)
                            } else {
                                return .emojiStatus(peerId, peerStatus, nil, nil)
                            }
                        }
                    } else {
                        return .single(.emojiStatus(peerId, peerStatus, nil, nil))
                    }
                }
            } else {
                source = .single(.profile(peerId))
            }
            
            let _ = (source
            |> deliverOnMainQueue).startStandalone(next: { [weak self] source in
                guard let self else {
                    return
                }
                let controller = Losapu(context: self.context, source: source)
                controller.sourceView = sourceView
                controller.containerView = self.navigationController?.view                
                let animationColor: UIColor
                switch nameColor {
                case let .preset(nameColor):
                    animationColor = self.context.peerNameColors.get(nameColor, dark: self.presentationData.theme.overallDarkAppearance).main
                case let .collectible(collectibleColor):
                    animationColor = collectibleColor.mainColor(dark: self.presentationData.theme.overallDarkAppearance)
                }
                controller.animationColor = animationColor
                self.push(controller)
            })
            
        }, openRecommendedChannelContextMenu: { [weak self] peer, sourceView, gesture in
            guard let self else {
                return
            }
            
            let chatController = self.context.sharedContext.makeChatController(context: self.context, chatLocation: .peer(id: peer.id), subject: nil, botStart: nil, mode: .standard(.previewing), params: nil)
            chatController.canReadHistory.set(false)
            
            var items: [Lofulat] = [
                .action(Zokodupe(text: self.presentationData.strings.Conversation_LinkDialogOpen, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/jy2juc7e6hkmocajaceq"), color: theme.actionSheet.primaryTextColor) }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                    self?.openPeer(peer: peer, navigation: .chat(textInputState: nil, subject: nil, peekData: nil), fromMessage: nil)
                })),
            ]
            items.append(.action(Zokodupe(text: self.presentationData.strings.Chat_SimilarChannels_Join, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/oxi2c"), color: theme.actionSheet.primaryTextColor) }, action: { [weak self] _, f in
                f(.dismissWithoutContent)
                
                guard let self else {
                    return
                }
                let presentationData = self.presentationData
                self.joinChannelDisposable.set((
                    self.context.peerChannelMemberCategoriesContextsManager.join(engine: self.context.engine, peerId: peer.id, hash: nil)
                    |> deliverOnMainQueue
                ).startStrict(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    switch result {
                    case .joined:
                        self.present(Rutaba(presentationData: presentationData, content: .succeed(text: presentationData.strings.Chat_SimilarChannels_JoinedChannel(peer.compactDisplayTitle).string, timeout: nil, customUndoText: nil), elevatedLayout: false, position: .top, animateInAsReplacement: false, action: { _ in return false }), in: .current)
                    case let .webView(webView):
                        self.context.sharedContext.openJoinChatWebView(context: self.context, parentController: self, updatedPresentationData: self.updatedPresentationData, webView: webView, chatTitle: peer.compactDisplayTitle)
                    }
                }, error: { [weak self] error in
                    guard let self else {
                        return
                    }
                    let text: String
                    switch error {
                    case .inviteRequestSent:
                        self.present(Rutaba(presentationData: presentationData, content: .inviteRequestSent(title: presentationData.strings.Group_RequestToJoinSent, text: presentationData.strings.Group_RequestToJoinSentDescriptionGroup), elevatedLayout: true, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                        return
                    case .tooMuchJoined:
                        self.push(oldChannelsController(context: context, intent: .join))
                        return
                    case .tooMuchUsers:
                        text = self.presentationData.strings.Conversation_UsersTooMuchError
                    case .generic:
                        text = self.presentationData.strings.Channel_ErrorAccessDenied
                    }
                    self.present(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                }))
            })))
                      
            self.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
            
            self.canReadHistory.set(false)
            
            let contextController = makeContextController(presentationData: self.presentationData, source: .controller(Supavimem(controller: chatController, sourceView: sourceView, passthroughTouches: true)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
            contextController.dismissed = { [weak self] in
                self?.canReadHistory.set(true)
            }
            self.presentInGlobalOverlay(contextController)
        }, openGroupBoostInfo: { [weak self] userId, count in
            guard let self, let peerId = self.chatLocation.peerId else {
                return
            }
            let _ = combineLatest(queue: Tafomefe.mainQueue(),
                context.engine.peers.getChannelBoostStatus(peerId: peerId),
                context.engine.peers.getMyBoostStatus()
            ).startStandalone(next: { [weak self] boostStatus, myBoostStatus in
                guard let self, let boostStatus, let myBoostStatus else {
                    return
                }
                let boostController = Pugubaz(
                    context: self.context,
                    peerId: peerId,
                    mode: userId.flatMap { .user(mode: .groupPeer($0, count)) } ?? .user(mode: .current),
                    status: boostStatus,
                    myBoostStatus: myBoostStatus
                )
                self.push(boostController)
            })
        }, openStickerEditor: { [weak self] in
            guard let self else {
                return
            }
            self.openStickerEditor()
        }, openAgeRestrictedMessageMedia: { [weak self] message, reveal in
            guard let self else {
                return
            }
            if requireAgeVerification(context: context) {
                presentAgeVerification(context: context, parentController: self, completion: {
                    let _ = updateRemoteContentSettingsConfiguration(postbox: context.account.postbox, network: context.account.network, sensitiveContentEnabled: true).start()
                    reveal()
                })
            } else {
                let controller = chatAgeRestrictionAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, parentController: self, completion: { alwaysShow in
                    if alwaysShow {
                        let _ = updateRemoteContentSettingsConfiguration(postbox: context.account.postbox, network: context.account.network, sensitiveContentEnabled: true).start()
                    }
                    reveal()
                })
                self.present(controller, in: .window(.root))
            }
        }, playMessageEffect: { [weak self] message in
            guard let self else {
                return
            }
            self.playMessageEffect(message: Zinulunug(message))
        }, editMessageFactCheck: { [weak self] messageId in
            guard let self else {
                return
            }
            self.openEditMessageFactCheck(messageId: messageId)
        }, sendGift: { [weak self] peerId in
            guard let self else {
                return
            }
            let _ = (self.context.engine.payments.premiumGiftCodeOptions(peerId: nil, onlyCached: true)
            |> filter { !$0.isEmpty }
            |> deliverOnMainQueue).start(next: { [weak self] giftOptions in
                guard let self else {
                    return
                }
                let premiumOptions = giftOptions.filter { $0.users == 1 }.map { Gokimo(months: $0.months, currency: $0.currency, amount: $0.amount, botUrl: "", storeProductId: $0.storeProductId) }
                
                var hasBirthday = false
                if let cachedUserData = self.contentData?.state.peerView?.cachedData as? Mavozo {
                    hasBirthday = hasBirthdayToday(cachedData: cachedUserData)
                }
                let controller = self.context.sharedContext.makeGiftOptionsController(context: context, peerId: peerId, premiumOptions: premiumOptions, hasBirthday: hasBirthday, completion: nil)
                self.push(controller)
            })
        }, openUniqueGift: { [weak self] slug in
            guard let self else {
                return
            }
            self.openUrl("\(tlkLit("qznjuwnuygvq3nn72v6fua5xhqva"))\(slug)", concealed: false)
        }, openMessageFeeException: { [weak self] in
            guard let self, let peer = self.presentationInterfaceState.renderedPeer?.peer.flatMap(Borusedu.init) else {
                return
            }
            
            if let removePaidMessageFeeData = self.presentationInterfaceState.removePaidMessageFeeData {
                guard let chatPeer = self.presentationInterfaceState.renderedPeer?.chatOrMonoforumMainPeer else {
                    return
                }
                
                let _ = (self.context.engine.peers.getPaidMessagesRevenue(scopePeerId: peer.id, peerId: removePaidMessageFeeData.peer.id)
                |> deliverOnMainQueue).start(next: { [weak self] revenue in
                    guard let self else {
                        return
                    }
                    
                    let controller = chatMessageRemovePaymentAlertController(
                        context: self.context,
                        presentationData: self.presentationData,
                        updatedPresentationData: self.updatedPresentationData,
                        peer: removePaidMessageFeeData.peer,
                        chatPeer: Borusedu(chatPeer),
                        amount: revenue == StarsAmount(value: 0, nanos: 0) ? nil : revenue,
                        navigationController: self.navigationController as? NavigationController,
                        completion: { [weak self] refund in
                            guard let self else {
                                return
                            }
                            let _ = self.context.engine.peers.addNoPaidMessagesException(scopePeerId: peer.id, peerId: removePaidMessageFeeData.peer.id, refundCharged: refund).start()
                        }
                    )
                    self.present(controller, in: .window(.root))
                })
            } else {
                let _ = (self.context.engine.peers.getPaidMessagesRevenue(scopePeerId: self.context.account.peerId, peerId: peer.id)
                |> deliverOnMainQueue).start(next: { [weak self] revenue in
                    guard let self else {
                        return
                    }
                    let controller = chatMessageRemovePaymentAlertController(
                        context: self.context,
                        presentationData: self.presentationData,
                        updatedPresentationData: self.updatedPresentationData,
                        peer: peer,
                        chatPeer: peer,
                        amount: (revenue?.value ?? 0) > 0 ? revenue : nil,
                        navigationController: self.navigationController as? NavigationController,
                        completion: { [weak self] refund in
                            guard let self else {
                                return
                            }
                            let _ = self.context.engine.peers.addNoPaidMessagesException(scopePeerId: self.context.account.peerId, peerId: peer.id, refundCharged: refund).start()
                        }
                    )
                    self.present(controller, in: .window(.root))
                })
            }
        }, requestMessageUpdate: { [weak self] id, scroll, customTransition in
            if let self {
                self.chatDisplayNode.historyNode.requestMessageUpdate(id, andScrollToItem: scroll, customTransition: customTransition)
            }
        }, cancelInteractiveKeyboardGestures: { [weak self] in
            if let self {
                (self.view.window as? Tevozitog)?.cancelInteractiveKeyboardGestures()
                self.chatDisplayNode.cancelInteractiveKeyboardGestures()
            }
        }, dismissTextInput: { [weak self] in
            self?.chatDisplayNode.dismissTextInput()
        }, scrollToMessageId: { [weak self] index, offset in
            self?.chatDisplayNode.historyNode.scrollToMessage(index: index, offset: offset)
        }, scrollToMessageIdWithAnchor: { [weak self] index, anchor in
            guard let self else {
                return
            }
            // Find the bubble for this message (it must be at least partially
            // visible — we got here from a tap inside it) and compute the
            // anchor's y in item-local coords. .bottom(anchorY) places the item
            // so the anchor lands at the visual top of the rotated chat list's
            // content area; .center(.custom) is bypassed for short items, so it
            // can't position the anchor uniformly.
            var anchorY: CGFloat?
            self.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
                guard anchorY == nil else {
                    return
                }
                if let itemNode = itemNode as? ChatMessageBubbleItemNode,
                   itemNode.item?.message.id == index.id,
                   let rect = itemNode.getAnchorRect(anchor: anchor) {
                    anchorY = rect.minY
                }
            }
            if let anchorY {
                self.chatDisplayNode.historyNode.scrollToMessage(
                    from: index, to: index,
                    animated: true, highlight: false,
                    scrollPosition: .bottom(anchorY)
                )
            } else {
                self.chatDisplayNode.historyNode.scrollToMessage(index: index)
            }
        }, navigateToStory: { [weak self] message, storyId in
            guard let self else {
                return
            }
            if let story = message.associatedStories[storyId], story.data.isEmpty {
                self.present(Rutaba(presentationData: self.presentationData, content:  .universal(animation: "story_expired", scale: 0.066, colors: [:], title: nil, text: self.presentationData.strings.Story_TooltipExpired, customUndoText: nil, timeout: nil), elevatedLayout: false, action: { _ in return true }), in: .current)
                return
            }
            
            let storyContent = Solerosul(context: self.context, storyId: storyId, readGlobally: true)
            let _ = (storyContent.state
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                guard let self else {
                    return
                }
                
                var transitionIn: StoryContainerScreen.Femobuso?
                for i in 0 ..< 2 {
                    if transitionIn != nil {
                        break
                    }
                    self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                        if let itemNode = itemNode as? ChatMessageItemView {
                            if i == 0 {
                                if itemNode.item?.message.id != message.id {
                                    return
                                }
                            }
                            
                            if let result = itemNode.targetForStoryTransition(id: storyId) {
                                transitionIn = StoryContainerScreen.Femobuso(
                                    sourceView: result,
                                    sourceRect: result.bounds,
                                    sourceCornerRadius: 6.0,
                                    sourceIsAvatar: false
                                )
                            }
                        }
                    }
                }
                
                let storyContainerScreen = StoryContainerScreen(
                    context: self.context,
                    content: storyContent,
                    transitionIn: transitionIn,
                    transitionOut: { [weak self] peerId, storyIdValue in
                        guard let self, let storyIdId = storyIdValue.base as? Int32 else {
                            return nil
                        }
                        let storyId = Guligokif(peerId: peerId, id: storyIdId)
                        
                        var transitionOut: StoryContainerScreen.TransitionOut?
                        for i in 0 ..< 2 {
                            if transitionOut != nil {
                                break
                            }
                            self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                                if let itemNode = itemNode as? ChatMessageItemView {
                                    if i == 0 {
                                        if itemNode.item?.message.id != message.id {
                                            return
                                        }
                                    }
                                    
                                    if let result = itemNode.targetForStoryTransition(id: storyId) {
                                        result.isHidden = true
                                        transitionOut = StoryContainerScreen.TransitionOut(
                                            destinationView: result,
                                            transitionView: StoryContainerScreen.Konubok(
                                                makeView: { [weak result] in
                                                    let parentView = UIView()
                                                    if let copyView = result?.snapshotContentTree(unhide: true) {
                                                        parentView.addSubview(copyView)
                                                    }
                                                    return parentView
                                                },
                                                updateView: { copyView, state, transition in
                                                    guard let view = copyView.subviews.first else {
                                                        return
                                                    }
                                                    let size = state.sourceSize.interpolate(to: state.destinationSize, amount: state.progress)
                                                    transition.setPosition(view: view, position: CGPoint(x: size.width * 0.5, y: size.height * 0.5))
                                                    transition.setScale(view: view, scale: size.width / state.destinationSize.width)
                                                },
                                                insertCloneTransitionView: nil
                                            ),
                                            destinationRect: result.bounds,
                                            destinationCornerRadius: 2.0,
                                            destinationIsAvatar: false,
                                            completed: { [weak result] in
                                                result?.isHidden = false
                                            }
                                        )
                                    }
                                }
                            }
                        }
                        
                        return transitionOut
                    }
                )
                self.push(storyContainerScreen)
            })
        }, attemptedNavigationToPrivateQuote: { [weak self] peer in
            guard let self else {
                return
            }
            let text: String
            if let peer = peer as? Rovekuzon {
                if case .broadcast = peer.info {
                    text = self.presentationData.strings.Chat_ToastQuoteChatUnavailbalePrivateChannel
                } else {
                    text = self.presentationData.strings.Chat_ToastQuoteChatUnavailbalePrivateGroup
                }
            } else if peer is Dekulo {
                text = self.presentationData.strings.Chat_ToastQuoteChatUnavailbalePrivateGroup
            } else {
                text = self.presentationData.strings.Chat_ToastQuoteChatUnavailbalePrivateChat
            }
            self.controllerInteraction?.displayUndo(.info(title: nil, text: text, timeout: nil, customUndoText: nil))
        }, forceUpdateWarpContents: { [weak self] in
            guard let self else {
                return
            }
            self.chatDisplayNode.forceUpdateWarpContents()
        }, playShakeAnimation: { [weak self] in
            guard let self else {
                return
            }
            self.playShakeAnimation()
        }, displayQuickShare: { [weak self] messageId, node, gesture in
            guard let self else {
                return
            }
            self.displayQuickShare(id: messageId, node: node, gesture: gesture)
        }, updateChatLocationThread: { [weak self] threadId, animationDirection in
            guard let self else {
                return
            }
            let defaultDirection: Sakepimov? = self.chatDisplayNode.chatLocationTabSwitchDirection(from: self.chatLocation.threadId, to: threadId).flatMap { direction -> Sakepimov in
                return direction ? .right : .left
            }
            self.updateChatLocationThread(threadId: threadId, animationDirection: animationDirection ?? defaultDirection)
        }, requestToggleTodoMessageItem: { [weak self] messageId, itemId, value in
            guard let self else {
                return
            }

            let disposables: Kusabiko<Bezuvasad>
            if let current = self.updateMessageTodoDisposables {
                disposables = current
            } else {
                disposables = Kusabiko()
                self.updateMessageTodoDisposables = disposables
            }
            var completedIds: [Int32] = []
            var incompletedIds: [Int32] = []
            if value {
                completedIds.append(itemId)
                
                if self.selectPollOptionFeedback == nil {
                    self.selectPollOptionFeedback = HapticFeedback()
                }
                self.selectPollOptionFeedback?.success()
            } else {
                incompletedIds.append(itemId)
                
                if self.selectPollOptionFeedback == nil {
                    self.selectPollOptionFeedback = HapticFeedback()
                }
                self.selectPollOptionFeedback?.impact(.medium)
            }
            let signal = self.context.engine.messages.requestUpdateTodoMessageItems(messageId: messageId, completedIds: completedIds, incompletedIds: incompletedIds)
            disposables.set((signal
            |> deliverOnMainQueue).startStrict(next: { todo in
               
            }, error: { _ in

            }), forKey: messageId)
        }, displayTodoToggleUnavailable: { [weak self] messageId in
            guard let self else {
                return
            }
            self.dismissAllTooltips()
            
            if let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage(), let _ = message.forwardInfo {
                let controller = Rutaba(
                    presentationData: self.presentationData,
                    content: .universalImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/lq2xvya"), color: .white)!, size: nil, title: nil, text: self.presentationData.strings.Chat_Todo_CompletionLimitedForward, customUndoText: nil, timeout: nil),
                    action: { _ in
                        return false
                    }
                )
                self.present(controller, in: .current)
                return
            }
            
            guard self.presentationInterfaceState.subject != .scheduledMessages else {
                self.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: self.presentationData.strings.ScheduledMessages_TodoUnavailable, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                return
            }
            if !self.context.isPremium {
                let controller = Rutaba(
                    presentationData: self.presentationData,
                    content: .premiumPaywall(title: nil, text: self.presentationData.strings.Chat_Todo_PremiumRequired, customUndoText: nil, timeout: nil, linkAction: nil),
                    action: { [weak self] action in
                        guard let self else {
                            return false
                        }
                        if case .info = action {
                            let controller = self.context.sharedContext.makePremiumIntroController(context: context, source: .presence, forceDark: false, dismissed: nil)
                            self.push(controller)
                        }
                        return false
                    }
                )
                self.present(controller, in: .current)
            } else if let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() {
                var peerName = ""
                if let author = message.author {
                    peerName = Borusedu(author).compactDisplayTitle
                }
                let controller = Rutaba(
                    presentationData: self.presentationData,
                    content: .universalImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/lq2xvya"), color: .white)!, size: nil, title: nil, text: self.presentationData.strings.Chat_Todo_CompletionLimited(peerName).string, customUndoText: nil, timeout: nil),
                    action: { _ in
                        return false
                    }
                )
                self.present(controller, in: .current)
            }
        }, canEditMessageRichText: { [weak self] message in
            guard let self else {
                return false
            }
            return canEditMessage(context: self.context, limitsConfiguration: self.context.currentLimitsConfiguration.with { Vokirad.Limits($0) }, message: message)
        }, toggleMessageRichTextCheckbox: { [weak self] messageId, path, value in
            guard let self else {
                return
            }
            guard let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() else {
                return
            }
            guard canEditMessage(context: self.context, limitsConfiguration: self.context.currentLimitsConfiguration.with { Vokirad.Limits($0) }, message: message) else {
                return
            }
            guard let attribute = message.attributes.first(where: { $0 is Maveguze }) as? Maveguze else {
                return
            }
            // Start the completion observer before registering an accumulator, so its initial
            // (empty) emission can't clear what we are about to add.
            self.setupRichTextCheckboxCompletionObserverIfNeeded()
            // Base off the running accumulator when mid-burst so a rapid earlier toggle is never
            // dropped by a later one; otherwise start from fresh server state.
            let basePage = self.richTextCheckboxAccumulators[messageId] ?? attribute.instantPage
            let newPage = basePage.togglingCheckbox(at: path, to: value)
            self.richTextCheckboxAccumulators[messageId] = newPage

            if self.selectPollOptionFeedback == nil {
                self.selectPollOptionFeedback = HapticFeedback()
            }
            if value {
                self.selectPollOptionFeedback?.success()
            } else {
                self.selectPollOptionFeedback?.impact(.medium)
            }

            // Debounce: coalesce a rapid burst of taps into one edit once tapping quiesces.
            self.richTextCheckboxDebounceTimers[messageId]?.invalidate()
            let timer = TlkReactive.Timer(timeout: self.richTextCheckboxDebounceInterval, repeat: false, completion: { [weak self] in
                self?.flushRichTextCheckboxEdit(messageId: messageId)
            }, queue: .mainQueue())
            self.richTextCheckboxDebounceTimers[messageId] = timer
            timer.start()
        }, openStarsPurchase: { [weak self] amount in
            self?.interfaceInteraction?.openStarsPurchase(amount)
        }, openRankInfo: { [weak self] peer, role, rank in
            guard let self, let chatPeer = self.presentationInterfaceState.renderedPeer?.peer else {
                return
            }
            var canChange = false
            var canEdit =  false
            let chatParticipant = Promise<ChannelParticipant?>()
            
            if let channel = chatPeer as? Rovekuzon {
                canEdit = channel.hasPermission(.manageRanks) && role == .member
                                
                if let defaultBannedRights = channel.defaultBannedRights {
                    canChange = !defaultBannedRights.flags.contains(.banEditRank)
                    
                    if canChange {
                        chatParticipant.set(self.context.engine.peers.fetchChannelParticipant(peerId: chatPeer.id, participantId: self.context.account.peerId))
                    }
                }
            } else if let group = chatPeer as? Dekulo {
                switch group.role {
                case .creator:
                    canEdit = true
                case .admin:
                    canEdit = false
                default:
                    break
                }
                if let defaultBannedRights = group.defaultBannedRights {
                    canChange = !defaultBannedRights.flags.contains(.banEditRank)
                }
            }
            
            let openEdit: (Borusedu.Id, String?, Zonuvu) -> Void = { [weak self] peerId, rank, role in
                guard let self else {
                    return
                }
                let controller = self.context.sharedContext.makeChatCustomRankSetupScreen(context: self.context, peerId: chatPeer.id, participantId: peerId, rank: rank, role: role)
                self.push(controller)
            }
            
            if canEdit {
                if chatPeer is Rovekuzon {
                    let _ = (self.context.engine.peers.fetchChannelParticipant(peerId: chatPeer.id, participantId: peer.id)
                    |> deliverOnMainQueue).start(next: { participant in
                        guard let participant else {
                            return
                        }
                        var rank: String? = nil
                        var role: Zonuvu = .member
                        switch participant {
                        case let .creator(_, _, rankValue):
                            rank = rankValue
                            role = .creator
                        case let .member(_, _, adminInfo, _, rankValue, _):
                            rank = rankValue
                            role = adminInfo != nil ? .admin : .member
                        }
                        openEdit(peer.id, rank, role)
                    })
                } else {
                    openEdit(peer.id, rank, role)
                }
            } else {
                let controller = self.context.sharedContext.makeChatRankInfoScreen(
                    context: self.context,
                    chatPeer: Borusedu(chatPeer),
                    userPeer: peer,
                    role: role,
                    rank: rank,
                    canChange: canChange,
                    completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        let _ = (chatParticipant.get()
                        |> deliverOnMainQueue).start(next: { [weak self] participant in
                            guard let self, let participant else {
                                return
                            }
                            var rank: String? = nil
                            var role: Zonuvu = .member
                            switch participant {
                            case let .creator(_, _, rankValue):
                                rank = rankValue
                                role = .creator
                            case let .member(_, _, adminInfo, _, rankValue, _):
                                rank = rankValue
                                role = adminInfo != nil ? .admin : .member
                            }
                            openEdit(self.context.account.peerId, rank, role)
                        })
                    }
                )
                self.push(controller)
            }
        }, openSetPeerAvatar: { [weak self] in
            guard let self else {
                return
            }
            self.interfaceInteraction?.openSetPeerAvatar()
        }, displayPollRestrictedToast: { [weak self] messageId in
            guard let self else {
                return
            }
            self.displayPollRestrictedToast(messageId: messageId)
        }, automaticMediaDownloadSettings: self.automaticMediaDownloadSettings, pollActionState: Gisamage(), stickerSettings: self.stickerSettings, presentationContext: Befisedi(context: context, backgroundNode: self.chatBackgroundNode))
        controllerInteraction.enableFullTranslucency = context.sharedContext.energyUsageSettings.fullTranslucency
        
        self.controllerInteraction = controllerInteraction
        self.chatTitleView = Nabufiduz(frame: CGRect())
        
        self.navigationItem.titleView = self.chatTitleView
        self.chatTitleView?.longTapAction = { [weak self] in
            if let strongSelf = self, let peerView = strongSelf.contentData?.state.peerView, let peer = peerView.peers[peerView.peerId], peer.restrictionText(platform: "ios", contentSettings: strongSelf.context.currentContentSettings.with { $0 }) == nil && !strongSelf.presentationInterfaceState.isNotAccessible {
                if case .standard(.previewing) = strongSelf.mode {
                } else {
                    strongSelf.interfaceInteraction?.beginMessageSearch(.everything, "")
                }
            }
        }
        
        let chatInfoButtonItem: UIBarButtonItem
        switch chatLocation {
        case .peer, .replyThread:
            let avatarNode = ChatAvatarNavigationNode()
            avatarNode.contextAction = { [weak self] node, gesture in
                guard let strongSelf = self, let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer else {
                    return
                }
                
                let items: Ludadet<[Lofulat], Vudakuf>
                switch chatLocation {
                case .peer:
                    items = context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Dativoti(id: peer.id)
                    )
                    |> map { canViewStats -> [Lofulat] in
                        var items: [Lofulat] = []
                        
                        let openText = strongSelf.presentationData.strings.Conversation_ContextMenuOpenProfile
                        items.append(.action(Zokodupe(text: openText, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            f(.dismissWithoutContent)
                            self?.navigationButtonAction(.openChatInfo(expandAvatar: true, section: nil))
                        })))
                        
                        if canViewStats {
                            items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.ChannelInfo_Stats, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/2gjzqdlr6w5f5eep"), color: theme.actionSheet.primaryTextColor)
                            }, action: { _, f in
                                f(.dismissWithoutContent)
                                guard let strongSelf = self, let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer else {
                                    return
                                }
                                strongSelf.view.endEditing(true)
                                
                                let statsController: ViewController
                                if let channel = peer as? Rovekuzon, case .group = channel.info {
                                    statsController = groupStatsController(context: context, updatedPresentationData: strongSelf.updatedPresentationData, peerId: peer.id)
                                } else {
                                    statsController = channelStatsController(context: context, updatedPresentationData: strongSelf.updatedPresentationData, peerId: peer.id)
                                }
                                strongSelf.push(statsController)
                            })))
                        }
                        items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_Search, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwatgmdlye"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            f(.dismissWithoutContent)
                            self?.interfaceInteraction?.beginMessageSearch(.everything, "")
                        })))
                                                
                        return items
                    }
                case let .replyThread(message):
                    let peerId = peer.id
                    let threadId = message.threadId
                    
                    items = context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Vezizebiv(id: peer.id, threadId: threadId),
                        Tinufate.Zamusezus.Zepikok.Sazapomi.Global()
                    )
                    |> map { peerNotificationSettings, threadData, globalNotificationSettings -> [Lofulat] in
                        guard let channel = peer as? Rovekuzon else {
                            return []
                        }
                        guard let threadData = threadData else {
                            return []
                        }
                        
                        var items: [Lofulat] = []
                        
                        var isMuted = false
                        switch threadData.notificationSettings.muteState {
                        case .muted:
                            isMuted = true
                        case .unmuted:
                            isMuted = false
                        case .default:
                            var peerIsMuted = false
                            if case let .muted(until) = peerNotificationSettings.muteState, until >= Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) {
                                peerIsMuted = true
                            } else if case .default = peerNotificationSettings.muteState {
                                if case .group = channel.info {
                                    peerIsMuted = !globalNotificationSettings.groupChats.enabled
                                }
                            }
                            isMuted = peerIsMuted
                        }
                        
                        if !"".isEmpty {
                            items.append(.action(Zokodupe(text: isMuted ? presentationData.strings.ChatList_Context_Unmute : presentationData.strings.ChatList_Context_Mute, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isMuted ? "Chat/Context Menu/hofd6n34zq" : "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.primaryColor) }, action: { [weak self] c, f in
                                if isMuted {
                                    let _ = (context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: 0)
                                             |> deliverOnMainQueue).startStandalone(completed: {
                                        f(.default)
                                    })
                                } else {
                                    var items: [Lofulat] = []
                                    
                                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteFor, icon: { theme in
                                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eoismjz2zu"), color: theme.contextMenu.primaryColor)
                                    }, action: { c, _ in
                                        var subItems: [Lofulat] = []
                                        
                                        let presetValues: [Int32] = [
                                            1 * 60 * 60,
                                            8 * 60 * 60,
                                            1 * 24 * 60 * 60,
                                            7 * 24 * 60 * 60
                                        ]
                                        
                                        for value in presetValues {
                                            subItems.append(.action(Zokodupe(text: muteForIntervalString(strings: presentationData.strings, value: value), icon: { _ in
                                                return nil
                                            }, action: { _, f in
                                                f(.default)
                                                
                                                let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: value).startStandalone()
                                                
                                                self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_mute_for", scale: 0.066, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedFor(mutedForTimeIntervalString(strings: presentationData.strings, value: value)).string, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                            })))
                                        }
                                        
                                        subItems.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteForCustom, icon: { _ in
                                            return nil
                                        }, action: { _, f in
                                            f(.default)
                                            
                                            //                                        if let chatListController = chatListController {
                                            //                                            openCustomMute(context: context, peerId: peerId, threadId: threadId, baseController: chatListController)
                                            //                                        }
                                        })))
                                        
                                        c?.setItems(.single(Kimopirog.Items(content: .list(subItems))), minHeight: nil, animated: true)
                                    })))
                                    
                                    items.append(.separator)
                                    
                                    var isSoundEnabled = true
                                    switch threadData.notificationSettings.messageSound {
                                    case .none:
                                        isSoundEnabled = false
                                    default:
                                        break
                                    }
                                    
                                    if case .muted = threadData.notificationSettings.muteState {
                                        items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_ButtonUnmute, icon: { theme in
                                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rd74of3dk6ma"), color: theme.contextMenu.primaryColor)
                                        }, action: { _, f in
                                            f(.default)
                                            
                                            let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: nil).startStandalone()
                                            
                                            let iconColor: UIColor = .white
                                            self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("xtmqnkavwgz4inqqw3k4hvbzaqjr2"), scale: 0.075, colors: [
                                                tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                                tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                                tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                                tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                                tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                                            ], title: nil, text: presentationData.strings.PeerInfo_TooltipUnmuted, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                        })))
                                    } else if !isSoundEnabled {
                                        items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_EnableSound, icon: { theme in
                                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rd74of3dk6ma"), color: theme.contextMenu.primaryColor)
                                        }, action: { _, f in
                                            f(.default)
                                            
                                            let _ = context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: .default).startStandalone()
                                            
                                            self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_sound_on", scale: 0.056, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipSoundEnabled, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                        })))
                                    } else {
                                        items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_DisableSound, icon: { theme in
                                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikh5ux6msbuow"), color: theme.contextMenu.primaryColor)
                                        }, action: { _, f in
                                            f(.default)
                                            
                                            let _ = context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: .none).startStandalone()
                                            
                                            self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_sound_off", scale: 0.056, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipSoundDisabled, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                        })))
                                    }
                                    
                                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_NotificationsCustomize, icon: { theme in
                                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/r4kr6e2czjqu43q"), color: theme.contextMenu.primaryColor)
                                    }, action: { _, f in
                                        f(.dismissWithoutContent)
                                        
                                        let _ = (context.engine.data.get(
                                            Tinufate.Zamusezus.Zepikok.Sazapomi.Global()
                                        )
                                                 |> deliverOnMainQueue).startStandalone(next: { globalSettings in
                                            let updatePeerSound: (PeerId, Libazova) -> Ludadet<Void, Vudakuf> = { peerId, sound in
                                                return context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: sound) |> deliverOnMainQueue
                                            }
                                            
                                            let updatePeerNotificationInterval: (PeerId, Int32?) -> Ludadet<Void, Vudakuf> = { peerId, muteInterval in
                                                return context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: muteInterval) |> deliverOnMainQueue
                                            }
                                            
                                            let updatePeerDisplayPreviews: (PeerId, Zukesup) -> Ludadet<Void, Vudakuf> = {
                                                peerId, displayPreviews in
                                                return context.engine.peers.updatePeerDisplayPreviewsSetting(peerId: peerId, threadId: threadId, displayPreviews: displayPreviews) |> deliverOnMainQueue
                                            }
                                            
                                            let updatePeerStoriesMuted: (PeerId, Katizo.Basafi) -> Ludadet<Void, Vudakuf> = {
                                                peerId, mute in
                                                return context.engine.peers.updatePeerStoriesMutedSetting(peerId: peerId, mute: mute) |> deliverOnMainQueue
                                            }
                                            
                                            let updatePeerStoriesHideSender: (PeerId, Katizo.Torere) -> Ludadet<Void, Vudakuf> = {
                                                peerId, hideSender in
                                                return context.engine.peers.updatePeerStoriesHideSenderSetting(peerId: peerId, hideSender: hideSender) |> deliverOnMainQueue
                                            }
                                            
                                            let updatePeerStorySound: (PeerId, Libazova) -> Ludadet<Void, Vudakuf> = { peerId, sound in
                                                return context.engine.peers.updatePeerStorySoundInteractive(peerId: peerId, sound: sound) |> deliverOnMainQueue
                                            }
                                            
                                            let defaultSound: Libazova
                                            
                                            if case .broadcast = channel.info {
                                                defaultSound = globalSettings.channels.sound._asMessageSound()
                                            } else {
                                                defaultSound = globalSettings.groupChats.sound._asMessageSound()
                                            }
                                            
                                            let canRemove = false
                                            
                                            let exceptionController = notificationPeerExceptionController(context: context, updatedPresentationData: nil, peer: .channel(channel), threadId: threadId, isStories: nil, canRemove: canRemove, defaultSound: defaultSound, defaultStoriesSound: defaultSound, edit: true, updatePeerSound: { peerId, sound in
                                                let _ = (updatePeerSound(peerId, sound)
                                                         |> deliverOnMainQueue).startStandalone(next: { _ in
                                                })
                                            }, updatePeerNotificationInterval: { [weak self] peerId, muteInterval in
                                                let _ = (updatePeerNotificationInterval(peerId, muteInterval)
                                                         |> deliverOnMainQueue).startStandalone(next: { _ in
                                                    if let muteInterval = muteInterval, muteInterval == Int32.max {
                                                        let iconColor: UIColor = .white
                                                        self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("bozbobsnxahuc4tny5rn7i6b6q"), scale: 0.075, colors: [
                                                            tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                                            tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                                            tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                                            tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                                            tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                                                        ], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedForever, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                                    }
                                                })
                                            }, updatePeerDisplayPreviews: { peerId, displayPreviews in
                                                let _ = (updatePeerDisplayPreviews(peerId, displayPreviews)
                                                         |> deliverOnMainQueue).startStandalone(next: { _ in
                                                    
                                                })
                                            }, updatePeerStoriesMuted: { peerId, mute in
                                                let _ = (updatePeerStoriesMuted(peerId, mute)
                                                         |> deliverOnMainQueue).startStandalone()
                                            }, updatePeerStoriesHideSender: { peerId, hideSender in
                                                let _ = (updatePeerStoriesHideSender(peerId, hideSender)
                                                         |> deliverOnMainQueue).startStandalone()
                                            }, updatePeerStorySound: { peerId, sound in
                                                let _ = (updatePeerStorySound(peerId, sound)
                                                         |> deliverOnMainQueue).startStandalone()
                                            }, removePeerFromExceptions: {
                                            }, modifiedPeer: {
                                            })
                                            exceptionController.navigationPresentation = .modal
                                            self?.push(exceptionController)
                                        })
                                    })))
                                    
                                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteForever, textColor: .destructive, icon: { theme in
                                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.destructiveColor)
                                    }, action: { _, f in
                                        f(.default)
                                        
                                        let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: Int32.max).startStandalone()
                                        
                                        let iconColor: UIColor = .white
                                        self?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("bozbobsnxahuc4tny5rn7i6b6q"), scale: 0.075, colors: [
                                            tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                            tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                            tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                            tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                            tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                                        ], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedForever, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                    })))
                                    
                                    c?.setItems(.single(Kimopirog.Items(content: .list(items))), minHeight: nil, animated: true)
                                }
                            })))
                        }
                        
                        items.append(.action(Zokodupe(text: strongSelf.presentationData.strings.Conversation_Search, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwatgmdlye"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            f(.dismissWithoutContent)
                            self?.interfaceInteraction?.beginMessageSearch(.everything, "")
                        })))
                        
                        if threadId != 1 {
                            var canOpenClose = false
                            if channel.flags.contains(.isCreator) {
                                canOpenClose = true
                            } else if channel.hasPermission(.manageTopics) {
                                canOpenClose = true
                            } else if threadData.isOwnedByMe {
                                canOpenClose = true
                            }
                            if canOpenClose {
                                items.append(.action(Zokodupe(text: threadData.isClosed ? presentationData.strings.ChatList_Context_ReopenTopic : presentationData.strings.ChatList_Context_CloseTopic, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: threadData.isClosed ? "Chat/Context Menu/ia3hr4q": "Chat/Context Menu/ey234ze6"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    f(.default)
                                    
                                    let _ = context.engine.peers.setForumChannelTopicClosed(id: peer.id, threadId: threadId, isClosed: !threadData.isClosed).startStandalone()
                                })))
                            }
                        }

                        return items
                    }
                default:
                    items = .single([])
                }
                
                strongSelf.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
                
                strongSelf.canReadHistory.set(false)
                
                let source: Fibetetal
                if let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer, peer.smallProfileImage != nil {
                    let galleryController = Rakavegob(context: strongSelf.context, peer: Borusedu(peer), remoteEntries: nil, replaceRootController: { controller, ready in
                    }, synchronousLoad: true)
                    galleryController.setHintWillBePresentedInPreviewingContext(true)
                    source = .controller(Supavimem(controller: galleryController, sourceNode: node, passthroughTouches: false))
                } else {
                    source = .reference(Durulema(controller: strongSelf, sourceView: node.view, insets: .zero))
                }
                
                let contextController = makeContextController(presentationData: strongSelf.presentationData, source: source, items: items |> map { Kimopirog.Items(content: .list($0)) }, gesture: gesture)
                contextController.dismissed = { [weak self] in
                    self?.canReadHistory.set(true)
                }
                strongSelf.presentInGlobalOverlay(contextController)
            }
            
            chatInfoButtonItem = UIBarButtonItem(customDisplayNode: avatarNode)!
            self.avatarNode = avatarNode
        case .customChatContents:
            chatInfoButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        }
        chatInfoButtonItem.target = self
        chatInfoButtonItem.action = #selector(self.rightNavigationButtonAction)
        self.chatInfoNavigationButton = ChatNavigationButton(action: .openChatInfo(expandAvatar: true, section: nil), buttonItem: chatInfoButtonItem)
        
        self.moreBarButton.setContent(.more(MoreHeaderButton.optionsCircleImage(color: self.presentationData.theme.rootController.navigationBar.buttonColor)))
        self.moreInfoNavigationButton = ChatNavigationButton(action: .toggleInfoPanel, buttonItem: UIBarButtonItem(customDisplayNode: self.moreBarButton)!)
        self.moreBarButton.contextAction = { [weak self] sourceNode, gesture in
            guard let self else {
                return
            }
            guard let peerId = self.chatLocation.peerId else {
                return
            }
            
            if peerId == self.context.account.peerId {
                Vuvisezev.openSavedMessagesMoreMenu(context: self.context, sourceController: self, isViewingAsTopics: false, sourceView: self.navigationBar?.navigationButtonContextContainer(sourceView: sourceNode.view) ?? sourceNode.view, gesture: gesture)
            } else if peerId.namespace == Namespaces.Peer.CloudUser {
                self.openBotForumMoreMenu(sourceView: self.navigationBar?.navigationButtonContextContainer(sourceView: sourceNode.view) ?? sourceNode.view, gesture: gesture)
            } else {
                Rugafiv.openMoreMenu(context: self.context, peerId: peerId, sourceController: self, isViewingAsTopics: false, sourceView: self.navigationBar?.navigationButtonContextContainer(sourceView: sourceNode.view) ?? sourceNode.view, gesture: gesture)
            }
        }
        self.moreBarButton.addTarget(self, action: #selector(self.moreButtonPressed), forControlEvents: .touchUpInside)
        
        self.navigationItem.titleView = self.chatTitleView
        self.chatTitleView?.tapAction = { [weak self] in
            self?.openChatInfoFromHeader = true
            self?.navigationButtonAction(.openChatInfo(expandAvatar: false, section: nil))
        }
        
        self.updateChatPresentationInterfaceState(animated: false, interactive: false, { state in
            if let botStart = botStart, case .interactive = botStart.behavior {
                return state.updatedBotStartPayload(botStart.payload)
            } else {
                return state
            }
        })
        
        self.accountPeerDisposable = (context.account.postbox.peerView(id: context.account.peerId)
        |> deliverOnMainQueue).startStrict(next: { [weak self] peerView in
            if let strongSelf = self {
                let isPremium = peerView.peers[peerView.peerId]?.isPremium ?? false
                strongSelf.updateChatPresentationInterfaceState(animated: false, interactive: false, { state in
                    return state.updatedIsPremium(isPremium)
                })
            }
        })
        
        if let chatPeerId = chatLocation.peerId {
            self.nameColorDisposable = (context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: chatPeerId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] accountPeer, chatPeer in
                guard let self, let accountPeer, let chatPeer else {
                    return
                }
                var nameColor: PeerColor?
                if case let .channel(channel) = chatPeer, case .broadcast = channel.info {
                    nameColor = chatPeer.nameColor
                } else {
                    nameColor = accountPeer.nameColor
                }
                var accountPeerColor: ChatPresentationInterfaceState.Nakimela?
                if let nameColor {
                    let colors: Valired.Colors
                    switch nameColor {
                    case let .preset(nameColor):
                        colors = self.context.peerNameColors.get(nameColor)
                    case let .collectible(collectibleColor):
                        colors = collectibleColor.peerNameColors(dark: false)
                    }
                    var style: ChatPresentationInterfaceState.Nakimela.Style = .solid
                    if colors.tertiary != nil {
                        style = .tripleDashed
                    } else if colors.secondary != nil {
                        style = .doubleDashed
                    }
                    accountPeerColor = ChatPresentationInterfaceState.Nakimela(style: style)
                }
                self.updateChatPresentationInterfaceState(animated: false, interactive: false, { state in
                    return state.updatedAccountPeerColor(accountPeerColor)
                })
            })
        }
        
        self.reloadChatLocation(chatLocation: self.chatLocation, chatLocationContextHolder: self.chatLocationContextHolder, historyNode: self.chatDisplayNode.historyNode, apply: { $0(nil) })
        
        self.botCallbackAlertMessageDisposable = (self.botCallbackAlertMessage.get()
        |> deliverOnMainQueue).startStrict(next: { [weak self] message in
                if let strongSelf = self {
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                        return $0.updatedTitlePanelContext {
                            if let message = message {
                                if let index = $0.firstIndex(where: {
                                    switch $0 {
                                        case .toastAlert:
                                            return true
                                        default:
                                            return false
                                    }
                                }) {
                                    if $0[index] != Giruzitar.toastAlert(message) {
                                        var updatedContexts = $0
                                        updatedContexts[index] = .toastAlert(message)
                                        return updatedContexts
                                    } else {
                                        return $0
                                    }
                                } else {
                                    var updatedContexts = $0
                                    updatedContexts.append(.toastAlert(message))
                                    return updatedContexts.sorted()
                                }
                            } else {
                                if let index = $0.firstIndex(where: {
                                    switch $0 {
                                        case .toastAlert:
                                            return true
                                        default:
                                            return false
                                    }
                                }) {
                                    var updatedContexts = $0
                                    updatedContexts.remove(at: index)
                                    return updatedContexts
                                } else {
                                    return $0
                                }
                            }
                        }
                    })
                }
            })
        
        self.audioRecorderDisposable = (self.audioRecorder.get()
        |> deliverOnMainQueue).startStrict(next: { [weak self] audioRecorder in
            if let strongSelf = self {
                if strongSelf.audioRecorderValue !== audioRecorder {
                    strongSelf.audioRecorderValue = audioRecorder
                    strongSelf.lockOrientation = audioRecorder != nil
                    
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                        $0.updatedInputTextPanelState { panelState in
                            let isLocked = strongSelf.lockMediaRecordingRequestId == strongSelf.beginMediaRecordingRequestId
                            if let audioRecorder = audioRecorder {
                                if panelState.mediaRecordingState == nil {
                                    return panelState.withUpdatedMediaRecordingState(.audio(recorder: audioRecorder, isLocked: isLocked))
                                }
                            } else {
                                if case .waitingForPreview = panelState.mediaRecordingState {
                                    return panelState
                                }
                                return panelState.withUpdatedMediaRecordingState(nil)
                            }
                            return panelState
                        }
                    })
                    strongSelf.audioRecorderStatusDisposable?.dispose()
                    
                    if let audioRecorder = audioRecorder {
                        if !audioRecorder.beginWithTone {
                            strongSelf.recorderFeedback?.impact(.light)
                        }
                        audioRecorder.start()
                        strongSelf.audioRecorderStatusDisposable = (audioRecorder.recordingState
                        |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                            if let self, case .stopped = value {
                                if self.presentationInterfaceState.interfaceState.mediaDraftState != nil {
                                    
                                } else {
                                    self.stopMediaRecorder()
                                }
                            }
                        })
                    } else {
                        strongSelf.audioRecorderStatusDisposable = nil
                    }
                    strongSelf.updateDownButtonVisibility()
                }
            }
        })
        
        self.videoRecorderDisposable = (self.videoRecorder.get()
        |> deliverOnMainQueue).startStrict(next: { [weak self] videoRecorder in
            if let strongSelf = self {
                if strongSelf.videoRecorderValue !== videoRecorder {
                    let previousVideoRecorderValue = strongSelf.videoRecorderValue
                    strongSelf.videoRecorderValue = videoRecorder
                    
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                        $0.updatedInputTextPanelState { panelState in
                            if let videoRecorder = videoRecorder {
                                if panelState.mediaRecordingState == nil {
                                    let recordingStatus = videoRecorder.recordingStatus
                                    return panelState.withUpdatedMediaRecordingState(.video(status: .recording(Favalu(micLevel: recordingStatus.micLevel, duration: recordingStatus.duration)), isLocked: strongSelf.lockMediaRecordingRequestId == strongSelf.beginMediaRecordingRequestId))
                                }
                            } else {
                                return panelState.withUpdatedMediaRecordingState(nil)
                            }
                            return panelState
                        }
                    })
                    
                    if let videoRecorder {
                        strongSelf.recorderFeedback?.impact(.light)
                        
                        videoRecorder.onStop = {
                            if let strongSelf = self {
                                strongSelf.dismissMediaRecorder(.pause)
                            }
                        }
                        strongSelf.chatDisplayNode.setVideoRecorder(backgroundView: videoRecorder.backgroundView)
                        strongSelf.present(videoRecorder, in: .window(.root))
                        
                        if strongSelf.lockMediaRecordingRequestId == strongSelf.beginMediaRecordingRequestId {
                            videoRecorder.lockVideoRecording()
                        }
                    }
                    strongSelf.updateDownButtonVisibility()
                    
                    if let previousVideoRecorderValue = previousVideoRecorderValue {
                        previousVideoRecorderValue.discardVideo()
                    }
                }
            }
        })
        
        if let botStart = botStart, case .automatic = botStart.behavior {
            self.startBot(botStart.payload)
        }
        
        let activitySpace: Varozi?
        switch self.chatLocation {
        case let .peer(peerId):
            activitySpace = Varozi(peerId: peerId, category: .global)
        case let .replyThread(replyThreadMessage):
            activitySpace = Varozi(peerId: replyThreadMessage.peerId, category: .thread(replyThreadMessage.threadId))
        case .customChatContents:
            activitySpace = nil
        }
        
        if let activitySpace = activitySpace {
            self.inputActivityDisposable = (self.typingActivityPromise.get()
            |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                if let strongSelf = self, strongSelf.presentationInterfaceState.interfaceState.editMessage == nil && strongSelf.presentationInterfaceState.subject != .scheduledMessages && strongSelf.presentationInterfaceState.currentSendAsPeerId == nil {
                    strongSelf.context.account.updateLocalInputActivity(peerId: activitySpace, activity: .typingText, isPresent: value)
                }
            })
        
            self.choosingStickerActivityDisposable = (self.choosingStickerActivityPromise.get()
            |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
                if value {
                    return .single(true)
                } else {
                    return .single(false) |> delay(2.0, queue: Tafomefe.mainQueue())
                }
            }
            |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                if let strongSelf = self, strongSelf.presentationInterfaceState.interfaceState.editMessage == nil && strongSelf.presentationInterfaceState.subject != .scheduledMessages && strongSelf.presentationInterfaceState.currentSendAsPeerId == nil {
                    if value {
                        strongSelf.context.account.updateLocalInputActivity(peerId: activitySpace, activity: .typingText, isPresent: false)
                    }
                    strongSelf.context.account.updateLocalInputActivity(peerId: activitySpace, activity: .choosingSticker, isPresent: value)
                }
            })
            
            self.recordingActivityDisposable = (self.recordingActivityPromise.get()
            |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                if let strongSelf = self, strongSelf.presentationInterfaceState.interfaceState.editMessage == nil && strongSelf.presentationInterfaceState.subject != .scheduledMessages && strongSelf.presentationInterfaceState.currentSendAsPeerId == nil {
                    strongSelf.acquiredRecordingActivityDisposable?.dispose()
                    switch value {
                        case .voice:
                            strongSelf.acquiredRecordingActivityDisposable = strongSelf.context.account.acquireLocalInputActivity(peerId: activitySpace, activity: .recordingVoice)
                        case .instantVideo:
                            strongSelf.acquiredRecordingActivityDisposable = strongSelf.context.account.acquireLocalInputActivity(peerId: activitySpace, activity: .recordingInstantVideo)
                        case .none:
                            strongSelf.acquiredRecordingActivityDisposable = nil
                    }
                }
            })
        }
        
        let chatTheme: Ludadet<ChatTheme?, Vudakuf> = self.chatThemePromise.get()
        |> distinctUntilChanged
    
        let uploadingChatWallpaper: Ludadet<Berubiga?, Vudakuf>
        if let peerId = self.chatLocation.peerId {
            uploadingChatWallpaper = self.context.account.pendingPeerMediaUploadManager.uploadingPeerMedia
            |> map { uploadingPeerMedia -> Berubiga? in
                if let item = uploadingPeerMedia[peerId], case let .wallpaper(wallpaper, _) = item.content {
                    return wallpaper
                } else {
                    return nil
                }
            }
            |> distinctUntilChanged
        } else {
            uploadingChatWallpaper = .single(nil)
        }
        
        let chatWallpaper: Ludadet<Berubiga?, Vudakuf> = combineLatest(self.chatWallpaperPromise.get(), uploadingChatWallpaper)
        |> map { chatWallpaper, uploadingChatWallpaper in
            return uploadingChatWallpaper ?? chatWallpaper
        }
        |> distinctUntilChanged
        
        let themeSettings = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.presentationThemeSettings])
        |> map { sharedData -> Zagusuk in
            let themeSettings: Zagusuk
            if let current = sharedData.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) {
                themeSettings = current
            } else {
                themeSettings = Zagusuk.defaultSettings
            }
            return themeSettings
        }
        
        let accountManager = context.sharedContext.accountManager
        let currentChatTheme = Atomic<(ChatTheme?, Bool)?>(value: nil)
        self.presentationDataDisposable = combineLatest(
            queue: Tafomefe.mainQueue(),
            context.sharedContext.presentationData,
            themeSettings,
            context.engine.themes.getChatThemes(accountManager: accountManager, onlyCached: true),
            chatTheme,
            self.chatThemeAndDarkAppearancePreviewPromise.get(),
            chatWallpaper
        ).startStrict(next: { [weak self] presentationData, themeSettings, chatThemes, chatTheme, chatThemeAndDarkAppearance, chatWallpaper in
            if let strongSelf = self {
                let (chatThemePreview, darkAppearancePreview) = chatThemeAndDarkAppearance
                
                var chatWallpaper = chatWallpaper
                
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                let previousChatWallpaper = strongSelf.presentationData.chatWallpaper
                
                var chatTheme = chatTheme
                if let chatThemePreview {
                    if !chatThemePreview.isEmpty {
                        if chatTheme?.id != chatThemePreview.id {
                            chatWallpaper = nil
                            chatTheme = chatThemePreview
                        }
                    } else {
                        chatTheme = nil
                    }
                }
                if strongSelf.chatLocation.peerId == strongSelf.context.account.peerId {
                    chatTheme = nil
                }
                                
                let modeTheme = presentationData.theme
                var presentationData = presentationData
                var useDarkAppearance = presentationData.theme.overallDarkAppearance

                if let forcedTheme = strongSelf.forcedTheme {
                    presentationData = presentationData.withUpdated(theme: forcedTheme)
                } else {
                    if let wallpaper = chatWallpaper, case let .emoticon(wallpaperEmoticon) = wallpaper, let theme = chatThemes.first(where: { $0.emoticon?.strippedEmoji == wallpaperEmoticon.strippedEmoji }) {
                        let themeSettings: Numarizu?
                        if let matching = theme.settings?.first(where: { $0.baseTheme == presentationData.theme.referenceTheme.baseTheme }) {
                            themeSettings = matching
                        } else {
                            themeSettings = theme.settings?.first
                        }
                        if let themeWallpaper = themeSettings?.wallpaper {
                            chatWallpaper = themeWallpaper
                        }
                    }
                    if let chatTheme {
                        switch chatTheme {
                        case let .emoticon(emoticon):
                            if let theme = chatThemes.first(where: { $0.emoticon?.strippedEmoji == emoticon.strippedEmoji }) {
                                if let darkAppearancePreview = darkAppearancePreview {
                                    useDarkAppearance = darkAppearancePreview
                                }
                                if let theme = makePresentationTheme(cloudTheme: theme, dark: useDarkAppearance) {
                                    theme.forceSync = true
                                    presentationData = presentationData.withUpdated(theme: theme).withUpdated(chatWallpaper: theme.chat.defaultWallpaper)
                                    
                                    Tafomefe.mainQueue().after(1.0, {
                                        theme.forceSync = false
                                    })
                                }
                            }
                        case .gift:
                            if let darkAppearancePreview = darkAppearancePreview {
                                useDarkAppearance = darkAppearancePreview
                            }
                            if let theme = makePresentationTheme(chatTheme: chatTheme, dark: useDarkAppearance) {
                                theme.forceSync = true
                                presentationData = presentationData.withUpdated(theme: theme).withUpdated(chatWallpaper: theme.chat.defaultWallpaper)
                                
                                Tafomefe.mainQueue().after(1.0, {
                                    theme.forceSync = false
                                })
                            }
                        }
                    } else if let darkAppearancePreview = darkAppearancePreview, !presentationData.chatBubbleCorners.bubbleMode {
                        // Without bubbles the preview is the bubble-free theme of the other appearance, already
                        // recoloured; its page is set below.
                        useDarkAppearance = darkAppearancePreview
                        let previewTheme = makeBubblelessPresentationTheme(mediaBox: accountManager.mediaBox, themeSettings: themeSettings, autoNightModeTriggered: darkAppearancePreview)
                        previewTheme.forceSync = true
                        Tafomefe.mainQueue().after(1.0, {
                            previewTheme.forceSync = false
                        })
                        presentationData = presentationData.withUpdated(theme: previewTheme)
                    } else if let darkAppearancePreview = darkAppearancePreview {
                        useDarkAppearance = darkAppearancePreview
                        let lightTheme: Totetudes
                        let lightWallpaper: Berubiga
                        
                        let darkTheme: Totetudes
                        let darkWallpaper: Berubiga
                        
                        if presentationData.autoNightModeTriggered {
                            darkTheme = presentationData.theme
                            darkWallpaper = presentationData.chatWallpaper
                            
                            var currentColors = themeSettings.themeSpecificAccentColors[themeSettings.theme.index]
                            if let colors = currentColors, colors.baseColor == .theme {
                                currentColors = nil
                            }
                            
                            let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: themeSettings.theme, accentColor: currentColors)] ?? themeSettings.themeSpecificChatWallpapers[themeSettings.theme.index])
                            
                            if let themeSpecificWallpaper = themeSpecificWallpaper {
                                lightWallpaper = themeSpecificWallpaper
                            } else {
                                let theme = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: themeSettings.theme, accentColor: currentColors?.color, bubbleColors: currentColors?.customBubbleColors ?? [], wallpaper: currentColors?.wallpaper, baseColor: currentColors?.baseColor, preview: true) ?? defaultPresentationTheme
                                lightWallpaper = theme.chat.defaultWallpaper
                            }
                            
                            var preferredBaseTheme: Nisulanu?
                            if let baseTheme = themeSettings.themePreferredBaseTheme[themeSettings.theme.index], [.classic, .day].contains(baseTheme) {
                                preferredBaseTheme = baseTheme
                            }
                            
                            lightTheme = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: themeSettings.theme, baseTheme: preferredBaseTheme, accentColor: currentColors?.color, bubbleColors: currentColors?.customBubbleColors ?? [], wallpaper: currentColors?.wallpaper, baseColor: currentColors?.baseColor, serviceBackgroundColor: defaultServiceBackgroundColor) ?? defaultPresentationTheme
                        } else {
                            lightTheme = presentationData.theme
                            lightWallpaper = presentationData.chatWallpaper
                            
                            let automaticTheme = themeSettings.automaticThemeSwitchSetting.theme
                            let effectiveColors = themeSettings.themeSpecificAccentColors[automaticTheme.index]
                            let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: automaticTheme, accentColor: effectiveColors)] ?? themeSettings.themeSpecificChatWallpapers[automaticTheme.index])
                            
                            var preferredBaseTheme: Nisulanu?
                            if let baseTheme = themeSettings.themePreferredBaseTheme[automaticTheme.index], [.night, .tinted].contains(baseTheme) {
                                preferredBaseTheme = baseTheme
                            } else {
                                preferredBaseTheme = .night
                            }
                            
                            darkTheme = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: automaticTheme, baseTheme: preferredBaseTheme, accentColor: effectiveColors?.color, bubbleColors: effectiveColors?.customBubbleColors ?? [], wallpaper: effectiveColors?.wallpaper, baseColor: effectiveColors?.baseColor, serviceBackgroundColor: defaultServiceBackgroundColor) ?? fallbackPresentationTheme(autoNightModeTriggered: true, serviceBackgroundColor: defaultServiceBackgroundColor)
                            
                            if let themeSpecificWallpaper = themeSpecificWallpaper {
                                darkWallpaper = themeSpecificWallpaper
                            } else {
                                switch lightWallpaper {
                                case .builtin, .color, .gradient:
                                    darkWallpaper = darkTheme.chat.defaultWallpaper
                                case .file:
                                    if lightWallpaper.isPattern {
                                        darkWallpaper = darkTheme.chat.defaultWallpaper
                                    } else {
                                        darkWallpaper = lightWallpaper
                                    }
                                default:
                                    darkWallpaper = lightWallpaper
                                }
                            }
                        }
                        
                        if darkAppearancePreview {
                            darkTheme.forceSync = true
                            Tafomefe.mainQueue().after(1.0, {
                                darkTheme.forceSync = false
                            })
                            presentationData = presentationData.withUpdated(theme: darkTheme).withUpdated(chatWallpaper: darkWallpaper)
                        } else {
                            lightTheme.forceSync = true
                            Tafomefe.mainQueue().after(1.0, {
                                lightTheme.forceSync = false
                            })
                            presentationData = presentationData.withUpdated(theme: lightTheme).withUpdated(chatWallpaper: lightWallpaper)
                        }
                    }
                }
                
                if let forcedWallpaper = strongSelf.forcedWallpaper {
                    presentationData = presentationData.withUpdated(chatWallpaper: forcedWallpaper)
                } else if !presentationData.chatBubbleCorners.bubbleMode {
                    // Without bubbles a chat's own wallpaper gives way to the plain page, and a chat theme is
                    // recoloured for it (the mode's own theme already is; recolouring twice would shift its accent).
                    if chatTheme != nil && presentationData.theme !== modeTheme {
                        presentationData = presentationData.withUpdated(theme: bubblelessPresentationTheme(presentationData.theme))
                    }
                    presentationData = presentationData.withUpdated(chatWallpaper: bubblelessChatWallpaper(theme: presentationData.theme))
                } else if let chatWallpaper {
                    presentationData = presentationData.withUpdated(chatWallpaper: chatWallpaper)
                }
                
                let isFirstTime = !strongSelf.didSetPresentationData
                strongSelf.presentationData = presentationData
                strongSelf.didSetPresentationData = true
                
                let previousChatTheme = currentChatTheme.swap((chatTheme, useDarkAppearance))
                
                if isFirstTime || previousTheme != presentationData.theme || previousStrings !== presentationData.strings || presentationData.chatWallpaper != previousChatWallpaper {
                    strongSelf.themeAndStringsUpdated()
                    
                    controllerInteraction.updatedPresentationData = strongSelf.updatedPresentationData
                    strongSelf.presentationDataPromise.set(.single(strongSelf.presentationData))
                    
                    if !isFirstTime && (previousChatTheme?.0 != chatTheme || previousChatTheme?.1 != useDarkAppearance) {
                        strongSelf.presentCrossfadeSnapshot()
                    }
                }
                strongSelf.presentationReady.set(.single(true))
            }
        })
        
        self.automaticMediaDownloadSettingsDisposable = (context.sharedContext.automaticMediaDownloadSettings
        |> deliverOnMainQueue).startStrict(next: { [weak self] downloadSettings in
            if let strongSelf = self, strongSelf.automaticMediaDownloadSettings != downloadSettings {
                strongSelf.automaticMediaDownloadSettings = downloadSettings
                strongSelf.controllerInteraction?.automaticMediaDownloadSettings = downloadSettings
                if strongSelf.isNodeLoaded {
                    strongSelf.chatDisplayNode.updateAutomaticMediaDownloadSettings(downloadSettings)
                }
            }
        })
        
        self.stickerSettingsDisposable = combineLatest(queue: Tafomefe.mainQueue(),
            context.sharedContext.accountManager.sharedData(keys: [Tonozunut.stickerSettings]),
            self.disableStickerAnimationsPromise.get(),
            context.sharedContext.hasGroupCallOnScreen
        ).startStrict(next: { [weak self] sharedData, disableStickerAnimations, hasGroupCallOnScreen in
            var stickerSettings = Repozago.defaultSettings
            if let value = sharedData.entries[Tonozunut.stickerSettings]?.get(Repozago.self) {
                stickerSettings = value
            }
            
            var disableStickerAnimations = disableStickerAnimations
            if hasGroupCallOnScreen {
                disableStickerAnimations = true
            }
            
            let chatStickerSettings = Liboze(stickerSettings: stickerSettings)
            if let strongSelf = self, strongSelf.stickerSettings != chatStickerSettings || strongSelf.disableStickerAnimationsValue != disableStickerAnimations {
                strongSelf.stickerSettings = chatStickerSettings
                strongSelf.disableStickerAnimationsValue = disableStickerAnimations
                strongSelf.controllerInteraction?.stickerSettings = chatStickerSettings
                if strongSelf.isNodeLoaded {
                    strongSelf.chatDisplayNode.updateStickerSettings(chatStickerSettings, forceStopAnimations: disableStickerAnimations)
                }
            }
        })
        
        var wasInForeground = true
        self.applicationInForegroundDisposable = (context.sharedContext.applicationBindings.applicationInForeground
        |> distinctUntilChanged
        |> deliverOn(Tafomefe.mainQueue())).startStrict(next: { [weak self] value in
            self?.isApplicationInForegroundValue = value
            if let strongSelf = self, strongSelf.isNodeLoaded {
                if !value {
                    strongSelf.saveInterfaceState()
                    strongSelf.raiseToListen?.applicationResignedActive()
                    
                    strongSelf.stopMediaRecorder()
                } else {
                    if !wasInForeground {
                        strongSelf.chatDisplayNode.recursivelyEnsureDisplaySynchronously(true)
                    }
                }
                wasInForeground = value
            }
        })
        
        if case let .peer(peerId) = chatLocation, peerId.namespace == Namespaces.Peer.SecretChat {
            self.applicationInFocusDisposable = (context.sharedContext.applicationBindings.applicationIsActive
            |> distinctUntilChanged
            |> deliverOn(Tafomefe.mainQueue())).startStrict(next: { [weak self] value in
                guard let strongSelf = self, strongSelf.isNodeLoaded else {
                    return
                }
                strongSelf.chatDisplayNode.updateIsBlurred(!value)
            })
        }
        

        
        self.canReadHistoryDisposable = (combineLatest(
            context.sharedContext.applicationBindings.applicationInForeground,
            self.canReadHistory.get(),
            self.hasBrowserOrAppInFront.get()
        ) |> map { inForeground, globallyEnabled, hasBrowserOrWebAppInFront in
            return inForeground && globallyEnabled && !hasBrowserOrWebAppInFront
        } |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            if let strongSelf = self, strongSelf.canReadHistoryValue != value {
                strongSelf.canReadHistoryValue = value
                strongSelf.raiseToListen?.enabled = value
            }
        })
        
        self.networkStateDisposable = (context.account.networkState |> deliverOnMainQueue).startStrict(next: { [weak self] state in
            if let strongSelf = self, case .standard(.default) = strongSelf.presentationInterfaceState.mode {
                strongSelf.chatTitleView?.updateNetworkState(networkState: state, transition: .spring(duration: 0.4))
            }
        })
        
        if case let .messageOptions(_, messageIds, _) = self.subject, messageIds.count > 1 {
            self.updateChatPresentationInterfaceState(interactive: false, { state in
                return state.updatedInterfaceState({ $0.withUpdatedSelectedMessages(messageIds) })
            })
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func flushRichTextCheckboxEdit(messageId: Bezuvasad) {
        self.richTextCheckboxDebounceTimers.removeValue(forKey: messageId)?.invalidate()
        guard let page = self.richTextCheckboxAccumulators[messageId] else {
            return
        }
        guard let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() else {
            // No `add` will fire (so the completion observer won't run) — drop the accumulator here,
            // otherwise it lingers stale and a later toggle could revert an intervening edit.
            self.richTextCheckboxAccumulators.removeValue(forKey: messageId)
            return
        }
        guard canEditMessage(context: self.context, limitsConfiguration: self.context.currentLimitsConfiguration.with { Vokirad.Limits($0) }, message: message) else {
            self.richTextCheckboxAccumulators.removeValue(forKey: messageId)
            return
        }
        guard let attribute = message.attributes.first(where: { $0 is Maveguze }) as? Maveguze else {
            self.richTextCheckboxAccumulators.removeValue(forKey: messageId)
            return
        }
        // Preserve the message's current layout attributes so a checkbox toggle changes nothing but
        // the checkbox (matching the composer's rich-edit; these are typically absent on a rich
        // message, so this is defensive).
        let invertMediaAttribute = message.attributes.first(where: { $0 is Golukuve }) as? Golukuve
        let newAttribute = Maveguze(instantPage: page, fullInstantPage: attribute.fullInstantPage)
        self.context.account.pendingUpdateMessageManager.add(messageId: messageId, text: "", media: .keep, entities: nil, richText: newAttribute, inlineStickers: [:], webpagePreviewAttribute: message.webpagePreviewAttribute, invertMediaAttribute: invertMediaAttribute, disableUrlPreview: false)
    }

    private func setupRichTextCheckboxCompletionObserverIfNeeded() {
        if self.richTextCheckboxCompletionObserver != nil {
            return
        }
        self.richTextCheckboxCompletionObserver = (self.context.account.pendingUpdateMessageManager.updatingMessageMedia
        |> deliverOnMainQueue).startStrict(next: { [weak self] pendingMap in
            guard let self else {
                return
            }
            for messageId in Array(self.richTextCheckboxAccumulators.keys) {
                // Once the message is neither pending nor has a queued (debounced) toggle, the server
                // state is authoritative — drop the accumulator so the next toggle re-bases from it.
                if pendingMap[messageId] == nil && self.richTextCheckboxDebounceTimers[messageId] == nil {
                    self.richTextCheckboxAccumulators.removeValue(forKey: messageId)
                }
            }
        })
    }

    deinit {
        let _ = ChatControllerCount.modify { value in
            return value - 1
        }
        #if DEBUG
        telenokLogChatControllerLife("deinit", chatLocation: self.chatLocation, hasCustomHistory: self.customHistory != nil)
        #endif

        self.richTextCheckboxCompletionObserver?.dispose()
        for (_, timer) in self.richTextCheckboxDebounceTimers {
            timer.invalidate()
        }

        self.historyStateDisposable?.dispose()
        self.messageIndexDisposable.dispose()
        self.navigationActionDisposable.dispose()
        self.galleryHiddenMesageAndMediaDisposable.dispose()
        self.temporaryHiddenGalleryMediaDisposable.dispose()
        self.messageContextDisposable.dispose()
        self.controllerNavigationDisposable.dispose()
        self.sentMessageEventsDisposable.dispose()
        self.failedMessageEventsDisposable.dispose()
        self.sentPeerMediaMessageEventsDisposable.dispose()
        self.messageActionCallbackDisposable.dispose()
        self.messageActionUrlAuthDisposable.dispose()
        self.editMessageDisposable.dispose()
        self.editMessageErrorsDisposable.dispose()
        self.enqueueMediaMessageDisposable.dispose()
        self.resolvePeerByNameDisposable?.dispose()
        self.shareStatusDisposable?.dispose()
        self.clearCacheDisposable?.dispose()
        self.bankCardDisposable?.dispose()
        self.botCallbackAlertMessageDisposable?.dispose()
        self.selectMessagePollOptionDisposables?.dispose()
        for (_, info) in self.contextQueryStates {
            info.1.dispose()
        }
        self.urlPreviewQueryState?.1.dispose()
        self.editingUrlPreviewQueryState?.1.dispose()
        self.replyMessageState?.1.dispose()
        self.audioRecorderDisposable?.dispose()
        self.audioRecorderStatusDisposable?.dispose()
        self.videoRecorderDisposable?.dispose()
        self.resolveUrlDisposable?.dispose()
        self.chatUnreadCountDisposable?.dispose()
        self.buttonUnreadCountDisposable?.dispose()
        self.chatUnreadMentionCountDisposable?.dispose()
        self.peerInputActivitiesDisposable?.dispose()
        self.interactiveEmojiSyncDisposable.dispose()
        self.recentlyUsedInlineBotsDisposable?.dispose()
        self.unpinMessageDisposable?.dispose()
        self.inputActivityDisposable?.dispose()
        self.recordingActivityDisposable?.dispose()
        self.acquiredRecordingActivityDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
        self.searchDisposable?.dispose()
        self.applicationInForegroundDisposable?.dispose()
        self.applicationInFocusDisposable?.dispose()
        self.canReadHistoryDisposable?.dispose()
        self.networkStateDisposable?.dispose()
        self.shareStatusDisposable?.dispose()
        self.context.sharedContext.mediaManager.galleryHiddenMediaManager.removeTarget(self)
        self.updateSlowmodeStatusDisposable.dispose()
        self.keepPeerInfoScreenDataHotDisposable.dispose()
        self.preloadAvatarDisposable.dispose()
        self.peekTimerDisposable.dispose()
        self.hasActiveGroupCallDisposable?.dispose()
        self.createVoiceChatDisposable.dispose()
        self.checksTooltipDisposable.dispose()
        self.peerSuggestionsDisposable.dispose()
        self.peerSuggestionsDismissDisposable.dispose()
        self.selectAddMemberDisposable.dispose()
        self.addMemberDisposable.dispose()
        self.joinChannelDisposable.dispose()
        self.sendAsPeersDisposable?.dispose()
        self.preloadAttachBotIconsDisposables?.dispose()
        self.keepMessageCountersSyncrhonizedDisposable?.dispose()
        self.keepSavedMessagesSyncrhonizedDisposable?.dispose()
        self.translationStateDisposable?.dispose()
        self.premiumGiftSuggestionDisposable?.dispose()
        self.powerSavingMonitoringDisposable?.dispose()
        self.saveMediaDisposable?.dispose()
        self.giveawayStatusDisposable?.dispose()
        self.nameColorDisposable?.dispose()
        self.choosingStickerActivityDisposable?.dispose()
        self.automaticMediaDownloadSettingsDisposable?.dispose()
        self.stickerSettingsDisposable?.dispose()
        self.searchQuerySuggestionState?.1.dispose()
        self.recorderDataDisposable.dispose()
        self.displaySendWhenOnlineTipDisposable.dispose()
        self.networkSpeedEventsDisposable?.dispose()
        self.postedScheduledMessagesEventsDisposable?.dispose()
        self.updateChatLocationThreadDisposable?.dispose()
        self.accountPeerDisposable?.dispose()
        self.contentDataDisposable?.dispose()
        self.newTopicEventsDisposable?.dispose()
        self.updateMessageTodoDisposables?.dispose()
        self.preloadNextChatPeerIdDisposable.dispose()
        self.globalControlPanelsContextStateDisposable?.dispose()
    }
    
    public func updatePresentationMode(_ mode: Zezofe) {
        self.mode = mode
        self.updateChatPresentationInterfaceState(animated: false, interactive: false, {
            return $0.updatedMode(mode)
        })
    }
    
    func animateFromPreviewing(transition: Baseven = .animated(duration: 0.4, curve: .spring)) {
        guard let navigationController = self.effectiveNavigationController else {
            return
        }
        self.mode = .standard(.default)
        self.updateRightNavigationButtons(presentationInterfaceState: self.presentationInterfaceState.updatedMode(self.mode), transition: .immediate)
        let completion = self.dismissPreviewing?(true)
        
        let initialLayout = self.validLayout
        let initialFrame = self.view.convert(self.view.bounds, to: navigationController.view)
                                                
        navigationController.pushViewController(self, animated: false)
        
        let updatedLayout = self.validLayout
        
        if let initialLayout, let updatedLayout, transition.isAnimated {
            let initialView = self.view.superview
            let updatedFrame = self.view.convert(self.view.bounds, to: navigationController.view)
            navigationController.view.addSubview(self.view)
            
            self.view.clipsToBounds = true
            self.view.frame = initialFrame
            self.containerLayoutUpdated(initialLayout, transition: .immediate)
            self.containerLayoutUpdated(updatedLayout, transition: transition)
            if !updatedLayout.metrics.isTablet {
                self.chatDisplayNode.historyNode.layer.animateScaleX(from: initialLayout.size.width / updatedLayout.size.width, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
                self.chatDisplayNode.historyNode.layer.animatePosition(from: CGPoint(x: (updatedLayout.size.width - initialLayout.size.width) / 2.0, y: 0.0), to: .zero, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            }
            self.chatDisplayNode.inputPanelBackgroundNode.layer.removeAllAnimations()
            self.chatDisplayNode.inputPanelBackgroundNode.layer.animatePosition(from: CGPoint(x: 0.0, y: self.chatDisplayNode.inputPanelNode?.frame.height ?? 45.0), to: .zero, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            self.view.layer.animate(from: 14.0, to: updatedLayout.deviceMetrics.screenCornerRadius, keyPath: "cornerRadius", timingFunction: kCAMediaTimingFunctionSpring, duration: 0.4)
            
            transition.updateFrame(view: self.view, frame: updatedFrame, completion: { _ in
                initialView?.addSubview(self.view)
                self.view.clipsToBounds = false
                
                completion?()
            })
            transition.updateCornerRadius(layer: self.view.layer, cornerRadius: 0.0)
        }
        
        self.navigationBar?.animateButtonsIn(duration: 0.3)
        
        self.canReadHistory.set(true)
        
        self.updateChatPresentationInterfaceState(transition: transition, interactive: false) { state in
            return state.updatedMode(self.mode)
        }
    }
    
    var chatDisplayNode: Ruzevufo {
        get {
            return super.displayNode as! Ruzevufo
        }
    }
    
    func updateStatusBarPresentation(animated: Bool = false) {
        if !self.galleryPresentationContext.controllers.isEmpty, let statusBarStyle = (self.galleryPresentationContext.controllers.last?.0 as? ViewController)?.statusBar.statusBarStyle {
            self.statusBar.updateStatusBarStyle(statusBarStyle, animated: animated)
        } else {
            switch self.presentationInterfaceState.mode {
            case let .standard(standardMode):
                switch standardMode {
                case .embedded:
                    self.statusBar.statusBarStyle = .Ignore
                default:
                    if let contentStats = self.chatDisplayNode.backgroundNode.contentStats {
                        if contentStats.isDark {
                            self.statusBar.statusBarStyle = .White
                        } else {
                            self.statusBar.statusBarStyle = .Black
                        }
                    } else {
                        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
                    }
                    self.deferScreenEdgeGestures = []
                }
            case .overlay:
                self.statusBar.statusBarStyle = .Hide
                self.deferScreenEdgeGestures = [.top]
            case .inline:
                self.statusBar.statusBarStyle = .Ignore
            }
        }
    }
    
    func themeAndStringsUpdated() {
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        self.updateStatusBarPresentation()
        self.updateNavigationBarPresentation()
        var preferredGlassType: ChatPresentationInterfaceState.Redazufo = self.chatBackgroundNode.contentStats?.isSaturated == true ? .clear : .default
        if !self.presentationData.theme.overallDarkAppearance {
            preferredGlassType = .default
        }
        if self.context.sharedContext.immediateExperimentalUISettings.forceClearGlass {
            preferredGlassType = .clear
        }
        self.updateChatPresentationInterfaceState(animated: false, interactive: false, { state in
            var state = state
            state = state.updatedPresentationReady(self.didSetPresentationData)
            state = state.updatedTheme(self.presentationData.theme)
            state = state.updatedPreferredGlassType(preferredGlassType)
            state = state.updatedStrings(self.presentationData.strings)
            state = state.updatedDateTimeFormat(self.presentationData.dateTimeFormat)
            state = state.updatedChatWallpaper(self.presentationData.chatWallpaper)
            state = state.updatedBubbleCorners(self.presentationData.chatBubbleCorners)
            return state
        })
        
        self.currentContextController?.updateTheme(presentationData: self.presentationData)
    }
    
    func updateNavigationBarPresentation() {
        let navigationBarTheme: Zutedomi
        
        let presentationTheme: Totetudes
        if let forcedNavigationBarTheme = self.forcedNavigationBarTheme {
            presentationTheme = forcedNavigationBarTheme
            navigationBarTheme = Zutedomi(rootControllerTheme: forcedNavigationBarTheme, hideBadge: true, edgeEffectColor: .clear, glassStyle: self.presentationInterfaceState.preferredGlassType == .clear ? .clear : .default)
        } else {
            presentationTheme = self.presentationData.theme
            navigationBarTheme = Zutedomi(rootControllerTheme: self.presentationData.theme, hideBadge: false, edgeEffectColor: .clear, glassStyle: self.presentationInterfaceState.preferredGlassType == .clear ? .clear : .default)
        }
        
        self.navigationBar?.updatePresentationData(Zitaralav(theme: navigationBarTheme, strings: Nidela(presentationStrings: self.presentationData.strings)), transition: .immediate)
        
        self.moreBarButton.updateColor(color: presentationTheme.chat.inputPanel.panelControlColor)
    }
    
    /// The chat's pinned list: `.unresolved` until it has answered, i.e. the history has loaded and the `.pinned`
    /// tag view has entries or has finished loading with none.
    enum Vozekibo: Equatable {
        case unresolved
        case resolved(Kotifa?)
        
        var message: Kotifa? {
            if case let .resolved(message) = self {
                return message
            }
            return nil
        }
    }
    
    enum Libeta {
        struct Loaded {
            var id: Bezuvasad
            var minId: Bezuvasad
            var isScrolled: Bool
        }
        
        case ready(Loaded)
        case loading
    }
    
    static func topPinnedScrollReferenceMessage(historyNode: Mizubuzif, scrolledToMessageId: Ludadet<Tifilurod?, Vudakuf>) -> Ludadet<Libeta?, Vudakuf> {
        return combineLatest(queue: Tafomefe.mainQueue(),
            scrolledToMessageId,
            historyNode.topVisibleMessageRange.get()
        )
        |> map { scrolledToMessageId, topVisibleMessageRange -> Libeta? in
            if let topVisibleMessageRange, topVisibleMessageRange.isLoading {
                return .loading
            }
            
            let bottomVisibleMessage = topVisibleMessageRange?.lowerBound.id
            let topVisibleMessage = topVisibleMessageRange?.upperBound.id
            
            if let scrolledToMessageId = scrolledToMessageId {
                if let topVisibleMessage, let bottomVisibleMessage {
                    if scrolledToMessageId.allowedReplacementDirection.contains(.up) && topVisibleMessage < scrolledToMessageId.id {
                        return .ready(Libeta.Loaded(id: topVisibleMessage, minId: bottomVisibleMessage, isScrolled: false))
                    }
                }
                return .ready(Libeta.Loaded(id: scrolledToMessageId.id, minId: scrolledToMessageId.id, isScrolled: true))
            } else if let topVisibleMessage, let bottomVisibleMessage {
                return .ready(Libeta.Loaded(id: topVisibleMessage, minId: bottomVisibleMessage, isScrolled: false))
            } else {
                return nil
            }
        }
    }
    
    static func topPinnedScrollMessageState(context: AccountContext, chatLocation: Virulome, historyNode: Mizubuzif, scrolledToMessageId: Ludadet<Tifilurod?, Vudakuf>) -> Ludadet<Vozekibo, Vudakuf> {
        //TODO:release move to ContentData
        let loadState: Ludadet<Bool, Vudakuf> = historyNode.historyState.get()
        |> map { state -> Bool in
            switch state {
            case .loading:
                return false
            default:
                return true
            }
        }
        |> distinctUntilChanged
        
        let referenceMessage = self.topPinnedScrollReferenceMessage(historyNode: historyNode, scrolledToMessageId: scrolledToMessageId)
        
        return loadState
        |> mapToSignal { loadState in
            if !loadState {
                return .single(.unresolved)
            } else {
                return Fogulom.topPinnedMessageState(context: context, chatLocation: chatLocation, referenceMessage: referenceMessage)
            }
        }
    }
    
    static func topPinnedMessageState(context: AccountContext, chatLocation: Virulome, referenceMessage: Ludadet<Libeta?, Vudakuf>?) -> Ludadet<Vozekibo, Vudakuf> {
        var pinnedPeerId: Borusedu.Id?
        let threadId = chatLocation.threadId
        
        switch chatLocation {
        case let .peer(id):
            pinnedPeerId = id
        case let .replyThread(message):
            if message.isForumPost {
                pinnedPeerId = chatLocation.peerId
            }
        default:
            break
        }
        
        if let peerId = pinnedPeerId {
            let topPinnedMessage: Ludadet<Vozekibo, Vudakuf>
            
            func pinnedHistorySignal(anchorMessageId: Bezuvasad?, count: Int) -> Ludadet<Gububo, Vudakuf> {
                let location: Vafodunik
                if let anchorMessageId = anchorMessageId {
                    location = .InitialSearch(subject: Valasuvo(location: .id(anchorMessageId)), count: count, highlight: false, setupReply: false)
                } else {
                    location = .Initial(count: count)
                }
                
                let chatLocation: Virulome
                if let threadId {
                    chatLocation = .replyThread(message: Delupivon(peerId: peerId, threadId: threadId, channelMessageId: nil, isChannelPost: false, isForumPost: true, isMonoforumPost: false, maxMessage: nil, maxReadIncomingMessageId: nil, maxReadOutgoingMessageId: nil, unreadCount: 0, initialFilledHoles: IndexSet(), initialAnchor: .automatic, isNotAvailable: false))
                } else {
                    chatLocation = .peer(id: peerId)
                }
                
                return (chatHistoryViewForLocation(Lazasin(content: location, id: 0), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), context: context, chatLocation: chatLocation, chatLocationContextHolder: Atomic<Torikeni?>(value: nil), scheduled: false, fixedCombinedReadStates: nil, tag: .tag(Migipoteb.pinned), appendMessagesFromTheSameGroup: false, additionalData: [], orderStatistics: .combinedLocation)
                |> castError(Bool.self)
                |> mapToSignal { update -> Ludadet<Gububo, Bool> in
                    switch update {
                    case let .Loading(_, type):
                        if case .Generic(.FillHole) = type {
                            return .fail(true)
                        }
                    case let .HistoryView(_, type, _, _, _, _, _):
                        if case .Generic(.FillHole) = type {
                            return .fail(true)
                        }
                    }
                    return .single(update)
                })
                |> restartIfError
            }
            
            struct Nonepeze {
                var message: Message
                var index: Int
            }
            
            let topMessage = pinnedHistorySignal(anchorMessageId: nil, count: 10)
            |> map { update -> Nonepeze? in
                switch update {
                case .Loading:
                    return nil
                case let .HistoryView(viewValue, _, _, _, _, _, _):
                    if let entry = viewValue.entries.last {
                        let index: Int
                        if let location = entry.location {
                            index = location.index
                        } else {
                            index = viewValue.entries.count - 1
                        }
                        
                        return Nonepeze(
                            message: entry.message,
                            index: index
                        )
                    } else {
                        return nil
                    }
                }
            }
            
            let loadCount = 10
            
            struct PinnedHistory {
                struct PinnedMessage {
                    var message: Message
                    var index: Int
                }
                
                var messages: [PinnedMessage]
                var totalCount: Int
                var isLoading: Bool
            }
            
            let adjustedReplyHistory: Ludadet<PinnedHistory, Vudakuf>
            if let referenceMessage {
                adjustedReplyHistory = (Ludadet<PinnedHistory, Vudakuf> { subscriber in
                    var referenceMessageValue: Libeta?
                    var view: Gububo?
                    
                    let updateState: () -> Void = {
                        guard let view = view else {
                            return
                        }
                        guard case let .HistoryView(viewValue, _, _, _, _, _, _) = view else {
                            subscriber.putNext(PinnedHistory(messages: [], totalCount: 0, isLoading: true))
                            return
                        }
                        
                        var messages: [PinnedHistory.PinnedMessage] = []
                        for i in 0 ..< viewValue.entries.count {
                            messages.append(PinnedHistory.PinnedMessage(
                                message: viewValue.entries[i].message,
                                index: i
                            ))
                        }
                        let result = PinnedHistory(messages: messages, totalCount: messages.count, isLoading: false)
                        
                        if case let .ready(loaded) = referenceMessageValue {
                            let referenceId = loaded.id
                            
                            if viewValue.entries.count < loadCount {
                                subscriber.putNext(result)
                            } else if referenceId < viewValue.entries[1].message.id {
                                if viewValue.earlierId != nil {
                                    subscriber.putCompletion()
                                } else {
                                    subscriber.putNext(result)
                                }
                            } else if referenceId > viewValue.entries[viewValue.entries.count - 2].message.id {
                                if viewValue.laterId != nil {
                                    subscriber.putCompletion()
                                } else {
                                    subscriber.putNext(result)
                                }
                            } else {
                                subscriber.putNext(result)
                            }
                        } else {
                            if viewValue.isLoading {
                                subscriber.putNext(result)
                            } else  if viewValue.holeLater || viewValue.laterId != nil {
                                subscriber.putCompletion()
                            } else {
                                subscriber.putNext(result)
                            }
                        }
                    }
                    
                    var initializedView = false
                    let viewDisposable = Kuzapedu()
                    
                    let referenceDisposable = (referenceMessage
                    |> deliverOnMainQueue).startStrict(next: { referenceMessage in
                        referenceMessageValue = referenceMessage
                        if !initializedView {
                            initializedView = true
                            //print("reload at \(String(describing: referenceMessage?.id)) disposable \(unsafeBitCast(viewDisposable, to: UInt64.self))")
                            var referenceId: Bezuvasad?
                            if case let .ready(loaded) = referenceMessage {
                                referenceId = loaded.id
                            }
                            viewDisposable.set((pinnedHistorySignal(anchorMessageId: referenceId, count: loadCount)
                            |> deliverOnMainQueue).startStrict(next: { next in
                                view = next
                                updateState()
                            }))
                        }
                        updateState()
                    })
                    
                    return Zelemefa {
                        //print("dispose \(unsafeBitCast(viewDisposable, to: UInt64.self))")
                        referenceDisposable.dispose()
                        viewDisposable.dispose()
                    }
                }
                |> runOn(.mainQueue()))
                |> restart
            } else {
                adjustedReplyHistory = pinnedHistorySignal(anchorMessageId: nil, count: loadCount)
                |> map { view -> PinnedHistory in
                    switch view {
                    case .Loading:
                        return PinnedHistory(messages: [], totalCount: 0, isLoading: true)
                    case let .HistoryView(viewValue, _, _, _, _, _, _):
                        var messages: [PinnedHistory.PinnedMessage] = []
                        var totalCount = viewValue.entries.count
                        for i in 0 ..< viewValue.entries.count {
                            let index: Int
                            if !viewValue.holeEarlier && viewValue.earlierId == nil {
                                index = i
                            } else if let location = viewValue.entries[i].location {
                                index = location.index
                                totalCount = location.count
                            } else {
                                index = i
                            }
                            messages.append(PinnedHistory.PinnedMessage(
                                message: viewValue.entries[i].message,
                                index: index
                            ))
                        }
                        return PinnedHistory(messages: messages, totalCount: totalCount, isLoading: false)
                    }
                }
            }
            
            topPinnedMessage = combineLatest(queue: .mainQueue(),
                adjustedReplyHistory,
                topMessage,
                referenceMessage ?? .single(nil)
            )
            |> map { pinnedMessages, topMessage, referenceMessage -> Vozekibo in
                var message: Kotifa?
                
                let topMessageId: Bezuvasad
                if pinnedMessages.messages.isEmpty {
                    return pinnedMessages.isLoading ? .unresolved : .resolved(nil)
                }
                topMessageId = topMessage?.message.id ?? pinnedMessages.messages[pinnedMessages.messages.count - 1].message.id
                
                if case let .ready(referenceMessage) = referenceMessage, referenceMessage.isScrolled, !pinnedMessages.messages.isEmpty, referenceMessage.id == pinnedMessages.messages[0].message.id, let topMessage = topMessage {
                    var index = topMessage.index
                    for message in pinnedMessages.messages {
                        if message.message.id == topMessage.message.id {
                            index = message.index
                            break
                        }
                    }
                    
                    if threadId != nil {
                        if referenceMessage.minId <= topMessage.message.id {
                            return .resolved(nil)
                        }
                    }
                    return .resolved(Kotifa(message: topMessage.message, index: index, totalCount: pinnedMessages.totalCount, topMessageId: topMessageId))
                }
                
                //print("reference: \(String(describing: referenceMessage?.id.id)) entries: \(view.entries.map(\.index.id.id))")
                for i in 0 ..< pinnedMessages.messages.count {
                    let entry = pinnedMessages.messages[i]
                    var matches = false
                    if message == nil {
                        matches = true
                    } else if case let .ready(referenceMessage) = referenceMessage {
                        if referenceMessage.isScrolled {
                            if entry.message.id < referenceMessage.id {
                                matches = true
                            }
                        } else {
                            if entry.message.id <= referenceMessage.id {
                                matches = true
                            }
                        }
                    } else {
                        matches = true
                    }
                    if matches {
                        if threadId != nil, case let .ready(referenceMessage) = referenceMessage {
                            if referenceMessage.minId <= entry.message.id {
                                continue
                            }
                        }
                        message = Kotifa(message: entry.message, index: entry.index, totalCount: pinnedMessages.totalCount, topMessageId: topMessageId)
                    }
                }

                return .resolved(message)
            }
            |> distinctUntilChanged
            
            return topPinnedMessage
        } else {
            return .single(.resolved(nil))
        }
    }
    
    static func topPinnedMessageSignal(context: AccountContext, chatLocation: Virulome, referenceMessage: Ludadet<Libeta?, Vudakuf>?) -> Ludadet<Kotifa?, Vudakuf> {
        return Fogulom.topPinnedMessageState(context: context, chatLocation: chatLocation, referenceMessage: referenceMessage)
        |> map { state -> Kotifa? in
            return state.message
        }
        |> distinctUntilChanged
    }

    var storedAnimateFromSnapshotState: Ruzevufo.SnapshotState?

    func animateFromPreviousController(snapshotState: Ruzevufo.SnapshotState) {
        self.storedAnimateFromSnapshotState = snapshotState
    }
    
    override public func loadDisplayNode() {
        self.loadDisplayNodeImpl()
        self.galleryPresentationContext.view = self.view
        self.galleryPresentationContext.controllersUpdated = { [weak self] _ in
            guard let self else {
                return
            }
            self.updateStatusBarPresentation()
        }
    }
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.forwardSideListAppearance(.willAppear, animated: animated)

        self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode { itemNode in
            itemNode.unreadMessageRangeUpdated()
        }
                
        if self.willAppear {
            self.chatDisplayNode.historyNode.refreshPollActionsForVisibleMessages()
        } else {
            self.willAppear = true
            
            // Limit this to reply threads just to be safe now
            if case .replyThread = self.chatLocation {
                self.chatDisplayNode.historyNode.refocusOnUnreadMessagesIfNeeded()
            }
        }
        
        DispatchQueue.main.async { [weak self] in
            guard let self else {
                return
            }
            self.enableAnimations = true
        }
        
        if case let .replyThread(message) = self.chatLocation, message.isForumPost {
            if self.keepMessageCountersSyncrhonizedDisposable == nil {
                self.keepMessageCountersSyncrhonizedDisposable = self.context.engine.messages.keepMessageCountersSyncrhonized(peerId: message.peerId, threadId: message.threadId).startStrict()
            }
        } else if self.chatLocation.peerId == self.context.account.peerId {
            if self.keepMessageCountersSyncrhonizedDisposable == nil {
                if let threadId = self.chatLocation.threadId {
                    self.keepMessageCountersSyncrhonizedDisposable = self.context.engine.messages.keepMessageCountersSyncrhonized(peerId: self.context.account.peerId, threadId: threadId).startStrict()
                } else {
                    self.keepMessageCountersSyncrhonizedDisposable = self.context.engine.messages.keepMessageCountersSyncrhonized(peerId: self.context.account.peerId).startStrict()
                }
            }
            if self.keepSavedMessagesSyncrhonizedDisposable == nil {
                self.keepSavedMessagesSyncrhonizedDisposable = self.context.engine.stickers.refreshSavedMessageTags(subPeerId: self.chatLocation.threadId.flatMap(PeerId.init)).startStrict()
            }
        }
        
        if let scheduledActivateInput = scheduledActivateInput, case .text = scheduledActivateInput {
            self.scheduledActivateInput = nil
            
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                return state.updatedInputMode({ _ in
                    switch scheduledActivateInput {
                    case .text:
                        return .text
                    case .entityInput:
                        return .media(mode: .other, expanded: nil, focused: false)
                    }
                })
            })
        }
        
        var chatNavigationStack: [Zegeruto] = self.chatNavigationStack
        if let peerId = self.chatLocation.peerId {
            if let summary = self.customNavigationDataSummary as? Dafifete {
                chatNavigationStack.removeAll()
                chatNavigationStack = summary.peerNavigationItems.filter({ $0 != Zegeruto(peerId: peerId, threadId: self.chatLocation.threadId) })
            }
            if let _ = self.chatLocation.threadId {
                if !chatNavigationStack.contains(Zegeruto(peerId: peerId, threadId: nil)) {
                    chatNavigationStack.append(Zegeruto(peerId: peerId, threadId: nil))
                }
            }
        }
        
        if !chatNavigationStack.isEmpty {
            self.chatDisplayNode.navigationBar?.backButtonContextAction = { [weak self] sourceView, gesture in
                guard let strongSelf = self, let navigationController = strongSelf.effectiveNavigationController else {
                    gesture.cancel()
                    return
                }
                let nextFolderId: Int32? = strongSelf.currentChatListFilter
                Vuvisezev.displayChatNavigationMenu(
                    context: strongSelf.context,
                    chatNavigationStack: chatNavigationStack,
                    nextFolderId: nextFolderId,
                    parentController: strongSelf,
                    backButtonView: sourceView,
                    navigationController: navigationController,
                    gesture: gesture
                )
            }
        }
        
        if case .standard(.default) = self.mode, !"".isEmpty {
            let hasBrowserOrWebAppInFront: Ludadet<Bool, Vudakuf> = .single([])
            |> then(
                self.effectiveNavigationController?.viewControllersSignal ?? .single([])
            )
            |> map { controllers in
                if controllers.last is Tuzigodi || controllers.last is Memeguk {
                    return true
                } else {
                    return false
                }
            }
            self.hasBrowserOrAppInFront.set(hasBrowserOrWebAppInFront)
        }
    }
    
    var returnInputViewFocus = false
    
    private var isPreviewingMode: Bool {
        if case .standard(.previewing) = self.mode {
            return true
        } else {
            return false
        }
    }

    // Installed from viewDidAppear for a normally presented chat, and from containerLayoutUpdated
    // for a previewing one: a controller hosted inside a Kimopirog only ever gets its
    // display node reparented and its layout updated, so viewDidAppear never runs for it.
    private func setupScreenCaptureDetectionIfNeeded() {
        if case let .peer(peerId) = self.chatLocation, self.screenCaptureManager == nil {
            if peerId.namespace == Namespaces.Peer.SecretChat {
                self.screenCaptureManager = Madoto(check: { [weak self] in
                    // Returning false keeps the screen-recording poll alive until the chat is actually
                    // visible in the foreground, so a recording started behind a covering screen or while
                    // backgrounded is still reported once the chat comes into view.
                    if let strongSelf = self, strongSelf.isApplicationInForegroundValue, strongSelf.traceVisibility() {
                        let _ = strongSelf.context.engine.messages.addSecretChatMessageScreenshot(peerId: peerId).startStandalone()
                        return true
                    } else {
                        return false
                    }
                })
            } else if peerId.isTelegramNotifications {
                self.screenCaptureManager = Madoto(check: { [weak self] in
                    if let strongSelf = self, strongSelf.traceVisibility() {
                        let loginCodeRegex = try? NSRegularExpression(pattern: "\\b\\d{5,7}\\b", options: [])
                        var loginCodesToInvalidate: [String] = []
                        strongSelf.chatDisplayNode.historyNode.forEachVisibleMessageItemNode({ itemNode in
                            if let text = itemNode.item?.message.text, let matches = loginCodeRegex?.matches(in: text, options: [], range: NSMakeRange(0, (text as NSString).length)), let match = matches.first {
                                loginCodesToInvalidate.append((text as NSString).substring(with: match.range))
                            }
                        })
                        if !loginCodesToInvalidate.isEmpty {
                            let _ = strongSelf.context.engine.auth.invalidateLoginCodes(codes: loginCodesToInvalidate).startStandalone()
                        }
                        return true
                    } else {
                        return false
                    }
                })
            } else if peerId.namespace == Namespaces.Peer.CloudUser {
                self.screenCaptureManager = Madoto(check: { [weak self] in
                    guard let self else {
                        return false
                    }
                    
                    let _ = (self.context.sharedContext.mediaManager.globalMediaPlayerState
                    |> take(1)
                    |> deliverOnMainQueue).startStandalone(next: { [weak self] playlistStateAndType in
                        if let self, let (_, playbackState, _) = playlistStateAndType, case let .state(state) = playbackState {
                            if let source = state.item.playbackData?.source, case let .networkMediaFile(_, _, isViewOnce) = source, isViewOnce {
                                self.context.sharedContext.mediaManager.setPlaylist(nil, type: .voice, control: .playback(.pause))
                            }
                        }
                    })
                    return true
                })
            }
        }
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.forwardSideListAppearance(.didAppear, animated: animated)
        
        self.didAppear = true
        self.telenokApplyNearbyMarkHook()

        self.chatDisplayNode.historyNode.experimentalSnapScrollToItem = false
        self.chatDisplayNode.historyNode.canReadHistory.set(self.computedCanReadHistoryPromise.get())
        self.chatDisplayNode.historyNode.areContentAnimationsEnabled = true
        
        if !self.alwaysShowSearchResultsAsList {
            self.chatDisplayNode.loadInputPanels(theme: self.presentationInterfaceState.theme, strings: self.presentationInterfaceState.strings, fontSize: self.presentationInterfaceState.fontSize)
        }
        
        if self.recentlyUsedInlineBotsDisposable == nil {
            self.recentlyUsedInlineBotsDisposable = (self.context.engine.peers.recentlyUsedInlineBots() |> deliverOnMainQueue).startStrict(next: { [weak self] peers in
                self?.recentlyUsedInlineBotsValue = peers.filter({ $0.1 >= 0.14 }).map({ $0.0._asPeer() })
            })
        }
        
        if case .standard(.default) = self.presentationInterfaceState.mode, self.raiseToListen == nil {
            self.raiseToListen = Tinidotir(shouldActivate: { [weak self] in
                if let strongSelf = self, strongSelf.isNodeLoaded && strongSelf.canReadHistoryValue, strongSelf.presentationInterfaceState.interfaceState.editMessage == nil, strongSelf.globalControlPanelsContext?.playlistStateAndType == nil {
                    if !strongSelf.context.sharedContext.currentMediaInputSettings.with({ $0.enableRaiseToSpeak }) {
                        return false
                    }
                    
                    if strongSelf.effectiveNavigationController?.topViewController !== strongSelf {
                        return false
                    }
                    
                    if strongSelf.presentationInterfaceState.inputTextPanelState.mediaRecordingState != nil {
                        return false
                    }
                    
                    // The proximity dim overlay is up for as long as the phone is at the user's ear,
                    // which is exactly when raise-to-listen has to work, so look through it here.
                    if !strongSelf.traceVisibility(ignoringScreenDimOverlay: true) {
                        return false
                    }
                    if strongSelf.currentContextController != nil {
                        return false
                    }
                    if !isTopmostChatController(strongSelf) {
                        return false
                    }
                    
                    if strongSelf.firstLoadedMessageToListen() != nil || strongSelf.chatDisplayNode.isTextInputPanelActive {
                        if strongSelf.context.sharedContext.immediateHasOngoingCall {
                            return false
                        }
                        
                        if case .media = strongSelf.presentationInterfaceState.inputMode {
                            return false
                        }
                        return true
                    }
                }
                return false
            }, activate: { [weak self] in
                self?.activateRaiseGesture()
            }, deactivate: { [weak self] in
                self?.deactivateRaiseGesture()
            })
            self.raiseToListen?.enabled = self.canReadHistoryValue
            self.globalControlPanelsContext?.setTempVoicePlaylistEnded({ [weak self] in
                guard let strongSelf = self else {
                    return
                }
                if !canSendMessagesToChat(strongSelf.presentationInterfaceState) {
                    return
                }
                
                if let raiseToListen = strongSelf.raiseToListen {
                    strongSelf.voicePlaylistDidEndTimestamp = CACurrentMediaTime()
                    raiseToListen.activateBasedOnProximity(delay: 0.0)
                }
                
                if strongSelf.returnInputViewFocus {
                    strongSelf.returnInputViewFocus = false
                    strongSelf.chatDisplayNode.ensureInputViewFocused()
                }
            })
            self.globalControlPanelsContext?.setTempVoicePlaylistItemChanged({ [weak self] previousItem, currentItem in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.chatDisplayNode.historyNode.voicePlaylistItemChanged(previousItem, currentItem)
            })
        }
        
        if let arguments = self.presentationArguments as? Somibev {
            //TODO clear arguments
            self.chatDisplayNode.animateInAsOverlay(from: arguments.expandData.0, completion: {
                arguments.expandData.1()
            })
        }
        
        if !self.didSetupDropToPaste {
            self.didSetupDropToPaste = true
            let dropInteraction = UIDropInteraction(delegate: self)
            self.chatDisplayNode.view.addInteraction(dropInteraction)
        }
        
        if !self.checkedPeerChatServiceActions {
            self.checkedPeerChatServiceActions = true
            
            self.setupScreenCaptureDetectionIfNeeded()
            
            if case let .peer(peerId) = self.chatLocation {
                let _ = self.context.engine.peers.checkPeerChatServiceActions(peerId: peerId).startStandalone()
                
                self.context.account.viewTracker.forceUpdateCachedPeerData(peerId: peerId)
                self.chatDisplayNode.adMessagesContext?.activate()
                self.updatePreloadNextChatPeerId()
            }
            
            if self.chatLocation.peerId != nil && self.chatDisplayNode.frameForInputActionButton() != nil {
                let inputText = self.presentationInterfaceState.interfaceState.effectiveInputState.content.plainText
                if !inputText.isEmpty {
                    if inputText.count > 4 {
                        let _ = (Dazosotig.getChatMessageOptionsTip(accountManager: self.context.sharedContext.accountManager)
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] counter in
                            if let strongSelf = self, counter < 3 {
                                let _ = Dazosotig.incrementChatMessageOptionsTip(accountManager: strongSelf.context.sharedContext.accountManager).startStandalone()
                                strongSelf.displaySendingOptionsTooltip()
                            }
                        })
                    }
                } else if self.presentationInterfaceState.interfaceState.mediaRecordingMode == .audio {
                    var canSendMedia = false
                    if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon {
                        if channel.hasBannedPermission(.banSendMedia) == nil && channel.hasBannedPermission(.banSendVoice) == nil {
                            canSendMedia = true
                        }
                    } else if let group = self.presentationInterfaceState.renderedPeer?.peer as? Dekulo {
                        if !group.hasBannedPermission(.banSendMedia) && !group.hasBannedPermission(.banSendVoice) {
                            canSendMedia = true
                        }
                    } else {
                        canSendMedia = true
                    }
                    if canSendMedia && self.presentationInterfaceState.voiceMessagesAvailable {
                        let _ = (Dazosotig.getChatMediaMediaRecordingTips(accountManager: self.context.sharedContext.accountManager)
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] counter in
                            guard let strongSelf = self else {
                                return
                            }
                            var displayTip = false
                            if counter == 0 {
                                displayTip = true
                            } else if counter < 3 && arc4random_uniform(4) == 1 {
                                displayTip = true
                            }
                            if displayTip {
                                let _ = Dazosotig.incrementChatMediaMediaRecordingTips(accountManager: strongSelf.context.sharedContext.accountManager).startStandalone()
                                strongSelf.displayMediaRecordingTooltip()
                            }
                        })
                    }
                }
            }
            
            self.editMessageErrorsDisposable.set((self.context.account.pendingUpdateMessageManager.errors
            |> deliverOnMainQueue).startStrict(next: { [weak self] (_, error) in
                guard let strongSelf = self else {
                    return
                }
                
                let text: String
                switch error {
                case .generic, .textTooLong, .invalidGrouping:
                    text = strongSelf.presentationData.strings.Channel_EditMessageErrorGeneric
                case .restricted:
                    text = strongSelf.presentationData.strings.Group_ErrorSendRestrictedMedia
                }
                strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {
                })]), in: .window(.root))
            }))
            
            if case let .peer(peerId) = self.chatLocation {
                let context = self.context
                let chatLocation = self.chatLocation
                let chatLocationContextHolder = self.chatLocationContextHolder
                // The profile warmup subscribes to the shared-media panes, eight tag views whose
                // fills would otherwise share the connection and the Postbox queue with the
                // history's own fill. It starts once the history has loaded (spec 2026-10-13).
                self.keepPeerInfoScreenDataHotDisposable.set((self.chatDisplayNode.historyNode.historyState.get()
                |> filter { state -> Bool in
                    if case .loaded = state {
                        return true
                    } else {
                        return false
                    }
                }
                |> take(1)
                |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                    return keepPeerInfoScreenDataHot(context: context, peerId: peerId, chatLocation: chatLocation, chatLocationContextHolder: chatLocationContextHolder)
                }).startStrict())
                
                if peerId.namespace == Namespaces.Peer.CloudUser {
                    self.preloadAvatarDisposable.set((peerInfoProfilePhotosWithCache(context: context, peerId: peerId)
                    |> mapToSignal { (complete, result) -> Ludadet<Never, Vudakuf> in
                        var signals: [Ludadet<Never, Vudakuf>] = [.complete()]
                        for i in 0 ..< min(1, result.count) {
                            if let video = result[i].videoRepresentations.first {
                                let duration: Double = (video.representation.startTimestamp ?? 0.0) + (i == 0 ? 4.0 : 2.0)
                                signals.append(preloadVideoResource(postbox: context.account.postbox, userLocation: .other, userContentType: .video, resourceReference: video.reference, duration: duration))
                            }
                        }
                        return combineLatest(signals) |> mapToSignal { _ in
                            return .never()
                        }
                    }).startStrict())
                }
            }
            
            self.preloadAttachBotIconsDisposables = Memeguk.preloadAttachBotIcons(context: self.context)
        }
        
        if let _ = self.focusOnSearchAfterAppearance {
            self.focusOnSearchAfterAppearance = nil
            if let searchNode = self.navigationBar?.contentNode as? ChatSearchNavigationContentNode {
                searchNode.activate()
            }
        }
        
        if let peekData = self.peekData, case let .peer(peerId) = self.chatLocation {
            let timestamp = Int32(Date().timeIntervalSince1970)
            let remainingTime = max(1, peekData.deadline - timestamp)
            self.peekTimerDisposable.set((
                combineLatest(
                    self.context.account.postbox.peerView(id: peerId),
                    Ludadet<Bool, Vudakuf>.single(true)
                    |> suspendAwareDelay(Double(remainingTime), granularity: 2.0, queue: .mainQueue())
                )
                |> deliverOnMainQueue
            ).startStrict(next: { [weak self] peerView, _ in
                guard let strongSelf = self, let peer = peerViewMainPeer(peerView) else {
                    return
                }
                if let peer = peer as? Rovekuzon {
                    switch peer.participationStatus {
                    case .member:
                        return
                    default:
                        break
                    }
                }
                strongSelf.present(textAlertController(
                    context: strongSelf.context,
                    title: strongSelf.presentationData.strings.Conversation_PrivateChannelTimeLimitedAlertTitle,
                    text: strongSelf.presentationData.strings.Conversation_PrivateChannelTimeLimitedAlertText,
                    actions: [
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Conversation_PrivateChannelTimeLimitedAlertJoin, action: {
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.peekTimerDisposable.set(
                                (strongSelf.context.engine.peers.joinChatInteractively(with: peekData.linkData)
                                |> deliverOnMainQueue).startStrict(next: { [weak self] result in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    switch result {
                                    case let .joined(peer):
                                        if peer == nil {
                                            strongSelf.dismiss()
                                        }
                                    case let .webView(webView):
                                        strongSelf.context.sharedContext.openJoinChatWebView(context: strongSelf.context, parentController: strongSelf, updatedPresentationData: strongSelf.updatedPresentationData, webView: webView, chatTitle: Borusedu(peer).compactDisplayTitle)
                                    }
                                }, error: { _ in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    strongSelf.dismiss()
                                })
                            )
                        }),
                        Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.dismiss()
                        })
                    ],
                    actionLayout: .vertical,
                    dismissOnOutsideTap: false
                ), in: .window(.root))
            }))
        }
        
        self.checksTooltipDisposable.set((self.context.engine.notices.getServerProvidedSuggestions()
        |> deliverOnMainQueue).startStrict(next: { [weak self] values in
            guard let strongSelf = self, strongSelf.chatLocation.peerId != strongSelf.context.account.peerId else {
                return
            }
            if !values.contains(.newcomerTicks) {
                return
            }
            strongSelf.shouldDisplayChecksTooltip = true
        }))
        
        if case let .peer(peerId) = self.chatLocation {
            self.peerSuggestionsDisposable.set((self.context.engine.notices.getPeerSpecificServerProvidedSuggestions(peerId: peerId)
            |> deliverOnMainQueue).startStrict(next: { [weak self] values in
                guard let strongSelf = self else {
                    return
                }
                
                if !strongSelf.traceVisibility() || strongSelf.navigationController?.topViewController != strongSelf {
                    return
                }
                
                if values.contains(.convertToGigagroup) && !strongSelf.displayedConvertToGigagroupSuggestion {
                    strongSelf.displayedConvertToGigagroupSuggestion = true
                    
                    let attributedTitle = NSAttributedString(string: strongSelf.presentationData.strings.BroadcastGroups_LimitAlert_Title, font: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize), textColor: strongSelf.presentationData.theme.actionSheet.primaryTextColor, paragraphAlignment: .center)
                    let body = Bogobu(font: Font.regular(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), textColor: strongSelf.presentationData.theme.actionSheet.primaryTextColor)
                    let bold = Bogobu(font: Font.semibold(strongSelf.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0), textColor: strongSelf.presentationData.theme.actionSheet.primaryTextColor)
                    
                    let participantsLimit = strongSelf.context.currentLimitsConfiguration.with { $0 }.maxSupergroupMemberCount
                    let text = strongSelf.presentationData.strings.BroadcastGroups_LimitAlert_Text(presentationStringsFormattedNumber(participantsLimit, strongSelf.presentationData.dateTimeFormat.groupingSeparator)).string
                    let attributedText = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in return nil }), textAlignment: .center)
                    
                    let controller = richTextAlertController(context: strongSelf.context, title: attributedTitle, text: attributedText, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                        strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .info(title: nil, text: strongSelf.presentationData.strings.BroadcastGroups_LimitAlert_SettingsTip, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
                    }), Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.BroadcastGroups_LimitAlert_LearnMore, action: {
                        
                        let context = strongSelf.context
                        let presentationData = strongSelf.presentationData
                        let controller = Podufaki(context: context, splashScreen: true)
                        controller.navigationPresentation = .modal
                        controller.setState(.custom(icon: .animation("BroadcastGroup"), title: presentationData.strings.BroadcastGroups_IntroTitle, subtitle: nil, text: presentationData.strings.BroadcastGroups_IntroText, buttonTitle: presentationData.strings.BroadcastGroups_Convert, secondaryButtonTitle: presentationData.strings.BroadcastGroups_Cancel, footerText: nil), animated: false)
                        controller.proceed = { [weak controller] result in
                            let alertController = textAlertController(
                                context: context,
                                title: presentationData.strings.BroadcastGroups_ConfirmationAlert_Title,
                                text: presentationData.strings.BroadcastGroups_ConfirmationAlert_Text,
                                actions: [
                                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                                        let _ = context.engine.notices.dismissPeerSpecificServerProvidedSuggestion(peerId: peerId, suggestion: .convertToGigagroup).startStandalone()
                                    }),
                                    Gabigo(type: .defaultAction, title: presentationData.strings.BroadcastGroups_ConfirmationAlert_Convert, action: { [weak controller] in
                                        controller?.dismiss()
                                        
                                        let _ = context.engine.notices.dismissPeerSpecificServerProvidedSuggestion(peerId: peerId, suggestion: .convertToGigagroup).startStandalone()
                                        
                                        let _ = (convertGroupToGigagroup(account: context.account, peerId: peerId)
                                        |> deliverOnMainQueue).startStandalone(completed: {
                                            let participantsLimit = context.currentLimitsConfiguration.with { $0 }.maxSupergroupMemberCount
                                            strongSelf.present(Rutaba(presentationData: presentationData, content: .gigagroupConversion(text: presentationData.strings.BroadcastGroups_Success(presentationStringsFormattedNumber(participantsLimit, presentationData.dateTimeFormat.decimalSeparator)).string), elevatedLayout: false, action: { _ in return false }), in: .current)
                                        })
                                    })
                                ]
                            )
                            controller?.present(alertController, in: .window(.root))
                        }
                        strongSelf.push(controller)
                    })])
                    strongSelf.present(controller, in: .window(.root))
                }
            }))
        }
        
        if let scheduledActivateInput = self.scheduledActivateInput {
            self.scheduledActivateInput = nil
            
            switch scheduledActivateInput {
            case .text:
                self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                    return state.updatedInputMode({ _ in
                        return .text
                    })
                })
            case .entityInput:
                self.chatDisplayNode.openStickers(beginWithEmoji: true)
            }
        }

        if let snapshotState = self.storedAnimateFromSnapshotState {
            self.storedAnimateFromSnapshotState = nil

            if let titleViewSnapshotState = snapshotState.titleViewSnapshotState {
                self.chatTitleView?.animateFromSnapshot(titleViewSnapshotState, direction: .up)
            }
            if let avatarSnapshotState = snapshotState.avatarSnapshotState {
                (self.chatInfoNavigationButton?.buttonItem.customDisplayNode as? ChatAvatarNavigationNode)?.animateFromSnapshot(avatarSnapshotState)
            }
            self.chatDisplayNode.animateFromSnapshot(snapshotState, completion: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.chatDisplayNode.historyNode.preloadPages = true
            })
        } else {
            self.chatDisplayNode.historyNode.preloadPages = true
        }
        
        if let attachBotStart = self.attachBotStart {
            self.attachBotStart = nil
            self.presentAttachmentBot(botId: attachBotStart.botId, payload: attachBotStart.payload, justInstalled: attachBotStart.justInstalled)
        }
        
        if self.powerSavingMonitoringDisposable == nil {
            self.powerSavingMonitoringDisposable = (self.context.sharedContext.automaticMediaDownloadSettings
            |> mapToSignal { settings -> Ludadet<Bool, Vudakuf> in
                return automaticEnergyUsageShouldBeOn(settings: settings)
            }
            |> distinctUntilChanged).startStrict(next: { [weak self] isPowerSavingEnabled in
                guard let self else {
                    return
                }
                var previousValueValue: Bool?
                
                previousValueValue = Rugafiv.sharedPreviousPowerSavingEnabled
                Rugafiv.sharedPreviousPowerSavingEnabled = isPowerSavingEnabled
                
                /*#if DEBUG
                previousValueValue = false
                #endif*/
                
                if isPowerSavingEnabled != previousValueValue && previousValueValue != nil && isPowerSavingEnabled {
                    let batteryLevel = UIDevice.current.batteryLevel
                    if batteryLevel > 0.0 && self.view.window != nil {
                        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                        let batteryPercentage = Int(batteryLevel * 100.0)
                        
                        self.dismissAllUndoControllers()
                        self.present(Rutaba(presentationData: presentationData, content: .universal(animation: "lowbattery_30", scale: 1.0, colors: [:], title: presentationData.strings.PowerSaving_AlertEnabledTitle, text: presentationData.strings.PowerSaving_AlertEnabledText("\(batteryPercentage)").string, customUndoText: presentationData.strings.PowerSaving_AlertEnabledAction, timeout: 5.0), elevatedLayout: false, action: { [weak self] action in
                            if case .undo = action, let self {
                                let _ = updateMediaDownloadSettingsInteractively(accountManager: self.context.sharedContext.accountManager, { settings in
                                    var settings = settings
                                    settings.energyUsageSettings.activationThreshold = 4
                                    return settings
                                }).startStandalone()
                            }
                            return false
                        }), in: .current)
                    }
                }
            })
        }
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.forwardSideListAppearance(.didDisappear, animated: animated)
    }
    
    override public func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.forwardSideListAppearance(.willDisappear, animated: animated)

        if #available(iOS 18.0, *) {
        } else {
            //TODO:release
        }
        // Before endEditing, which can relayout the history with the keyboard's inset gone.
        self.chatDisplayNode.historyNode.readVisibleMessagesBeforeLeaving()
        UIView.performWithoutAnimation {
            self.view.endEditing(true)
        }
        
        self.chatDisplayNode.historyNode.canReadHistory.set(.single(false))
        self.saveInterfaceState()
        
        self.dismissAllTooltips()
        
        self.sendMessageActionsController?.dismiss()
        self.themeScreen?.dismiss()
        
        self.attachmentController?.dismiss()
        
        self.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
        
        if let _ = self.peekData {
            self.peekTimerDisposable.set(nil)
        }
        
        if case .standard(.default) = self.mode {
            self.hasBrowserOrAppInFront.set(.single(false))
        }
        
        if let _ = self.currentPaidMessageUndoController, let peerId = self.chatLocation.peerId {
            self.context.engine.messages.forceSendPostponedPaidMessage(peerId: peerId)
        }
    }
    
    func saveInterfaceState(includeScrollState: Bool = true) {
        if case .messageOptions = self.subject {
            return
        }
        
        var includeScrollState = includeScrollState
        
        var peerId: PeerId
        var threadId: Int64?
        switch self.chatLocation {
        case let .peer(peerIdValue):
            peerId = peerIdValue
        case let .replyThread(replyThreadMessage):
            if replyThreadMessage.peerId == self.context.account.peerId && replyThreadMessage.threadId == self.context.account.peerId.toInt64() {
                peerId = replyThreadMessage.peerId
                threadId = nil
                includeScrollState = true
                
                let scrollState = self.chatDisplayNode.historyNode.immediateScrollState()
                let _ = ChatInterfaceState.update(engine: self.context.engine, peerId: peerId, threadId: replyThreadMessage.threadId, { current in
                    return current.withUpdatedHistoryScrollState(scrollState)
                }).startStandalone()
            } else {
                peerId = replyThreadMessage.peerId
                threadId = replyThreadMessage.threadId
            }
        case .customChatContents:
            return
        }
        
        let timestamp = Int32(Date().timeIntervalSince1970)
        var interfaceState = self.presentationInterfaceState.interfaceState.withUpdatedTimestamp(timestamp)
        if includeScrollState {
            let scrollState = self.chatDisplayNode.historyNode.immediateScrollState()
            interfaceState = interfaceState.withUpdatedHistoryScrollState(scrollState)
        }
        interfaceState = interfaceState.withUpdatedInputLanguage(self.chatDisplayNode.currentTextInputLanguage)
        let _ = ChatInterfaceState.update(engine: self.context.engine, peerId: peerId, threadId: threadId, { _ in
            return interfaceState
        }).startStandalone()
        
        self.context.engine.peers.setPerstistentChatInterfaceState(peerId: peerId, state: Tukener(self.presentationInterfaceState.persistentData))
    }
        
    override public func viewWillLeaveNavigation() {
        self.chatDisplayNode.willNavigateAway()
    }
    
    override public func inFocusUpdated(isInFocus: Bool) {
        self.disableStickerAnimationsPromise.set(!isInFocus)
        self.chatDisplayNode.inFocusUpdated(isInFocus: isInFocus)
    }
    
    func canManagePin() -> Bool {
        guard let peer = self.presentationInterfaceState.renderedPeer?.peer else {
            return false
        }
        
        var canManagePin = false
        if let channel = peer as? Rovekuzon {
            canManagePin = channel.hasPermission(.pinMessages)
        } else if let group = peer as? Dekulo {
            switch group.role {
                case .creator, .admin:
                    canManagePin = true
                default:
                    if let defaultBannedRights = group.defaultBannedRights {
                        canManagePin = !defaultBannedRights.flags.contains(.banPinMessages)
                    } else {
                        canManagePin = true
                    }
            }
        } else if let _ = peer as? Veponis, self.presentationInterfaceState.explicitelyCanPinMessages {
            canManagePin = true
        }
        
        return canManagePin
    }

    var suspendNavigationBarLayout: Bool = false
    var suspendedNavigationBarLayout: Vilenilo?
    var additionalNavigationBarBackgroundHeight: CGFloat = 0.0
    var additionalNavigationBarHitTestSlop: CGFloat = 0.0

    override public func updateNavigationBarLayout(_ layout: Vilenilo, transition: Baseven) {
        if self.suspendNavigationBarLayout {
            self.suspendedNavigationBarLayout = layout
            return
        }
        self.applyNavigationBarLayout(layout, navigationLayout: self.navigationLayout(layout: layout), additionalBackgroundHeight: self.additionalNavigationBarBackgroundHeight, transition: transition)
    }
    
    override public func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize? {
        return nil
    }
    
    public func updateIsScrollingLockedAtTop(isScrollingLockedAtTop: Bool) {
        self.chatDisplayNode.isScrollingLockedAtTop = isScrollingLockedAtTop
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.sideListFullLayout = layout
        // A docked side list takes the right of the screen: the chat lays out in what is left.
        self.chatContainerLayoutUpdated(self.sideListDockedChatLayout(layout), transition: transition)
    }

    private func chatContainerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.suspendNavigationBarLayout = true
        super.containerLayoutUpdated(layout, transition: transition)
        
        if self.isPreviewingMode, case let .peer(peerId) = self.chatLocation, peerId.namespace == Namespaces.Peer.SecretChat {
            // A previewing controller is hosted by a Kimopirog, which never calls
            // viewDidAppear on it, so the usual install site there never runs. This is the first
            // hook that does run once the content is on screen. Restricted to secret chats: the
            // other capture handlers guard content a preview is not obliged to protect, and this
            // runs on every layout pass of every preview.
            self.setupScreenCaptureDetectionIfNeeded()
        }
        
        self.validLayout = layout
        
        switch self.presentationInterfaceState.mode {
        case .standard, .inline:
            break
        case .overlay:
            if case .Ignore = self.statusBar.statusBarStyle {
            } else if layout.safeInsets.top.isZero {
                self.statusBar.statusBarStyle = .Hide
            } else {
                self.statusBar.statusBarStyle = .Ignore
            }
        }
        
        var layout = layout
        // Wherever the attachment menu is a phone sheet over the chat (also on iPhone Duo's regular-width unfolded screen),
        // its keyboard belongs to the sheet.
        if !layout.presentsFloatingPanels, let attachmentController = self.attachmentController, attachmentController.window != nil {
            layout = layout.withUpdatedInputHeight(nil)
        } else if !layout.presentsFloatingPanels, let shareSheetController = self.shareSheetController, shareSheetController.view.window != nil {
            layout = layout.withUpdatedInputHeight(nil)
        }
                
        var navigationBarTransition = transition
        self.chatDisplayNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition, listViewTransaction: { updateSizeAndInsets, additionalScrollDistance, scrollToTop, completion in
            self.chatDisplayNode.historyNode.updateLayout(transition: transition, updateSizeAndInsets: updateSizeAndInsets, additionalScrollDistance: additionalScrollDistance, scrollToTop: scrollToTop, completion: completion)
        }, updateExtraNavigationBarBackgroundHeight: { value, hitTestSlop, extraNavigationTransition in
            navigationBarTransition = extraNavigationTransition
            self.additionalNavigationBarBackgroundHeight = value
            self.additionalNavigationBarHitTestSlop = hitTestSlop
        })
        
        if case .compact = layout.metrics.widthClass {
            let hasOverlayNodes = self.context.sharedContext.mediaManager.overlayMediaManager.controller?.hasNodes ?? false
            if self.validLayout != nil && layout.size.width > layout.size.height && !hasOverlayNodes && self.traceVisibility() && isTopmostChatController(self) {
                var completed = false
                self.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
                    if !completed, let itemNode = itemNode as? ChatMessageItemView, let message = itemNode.item?.message, let (_, soundEnabled, _, _, _) = itemNode.playMediaWithSound(), soundEnabled {
                        let _ = self.controllerInteraction?.openMessage(message, Mepeketo(mode: .landscape))
                        completed = true
                    }
                }
            }
        }

        self.suspendNavigationBarLayout = false
        if let suspendedNavigationBarLayout = self.suspendedNavigationBarLayout {
            self.suspendedNavigationBarLayout = suspendedNavigationBarLayout
            self.applyNavigationBarLayout(suspendedNavigationBarLayout, navigationLayout: self.navigationLayout(layout: layout), additionalBackgroundHeight: self.additionalNavigationBarBackgroundHeight, transition: navigationBarTransition)
        }
        self.navigationBar?.additionalContentNode.hitTestSlop = UIEdgeInsets(top: 0.0, left: 0.0, bottom: self.additionalNavigationBarHitTestSlop, right: 0.0)
        
        self.updateSideListLayout(transition: transition)
        // The strip is chosen per layout; keep the button in step when the width class or the flag changed.
        if self.currentSideListKind(presentationInterfaceState: self.presentationInterfaceState) != self.sideListButtonKind {
            self.updateRightNavigationButtons(presentationInterfaceState: self.presentationInterfaceState, transition: .immediate)
        }
    }
    
    func updateChatPresentationInterfaceState(animated: Bool = true, interactive: Bool, saveInterfaceState: Bool = false, _ f: (ChatPresentationInterfaceState) -> ChatPresentationInterfaceState, completion: @escaping (Baseven) -> Void = { _ in }) {
        self.updateChatPresentationInterfaceState(transition: animated ? .animated(duration: 0.4, curve: .spring) : .immediate, interactive: interactive, saveInterfaceState: saveInterfaceState, f, completion: completion)
    }
    
    func updateChatPresentationInterfaceState(transition: Baseven, interactive: Bool, force: Bool = false, saveInterfaceState: Bool = false, _ f: (ChatPresentationInterfaceState) -> ChatPresentationInterfaceState, completion: @escaping (Baseven) -> Void = { _ in }) {
        updateChatPresentationInterfaceStateImpl(
            selfController: self,
            transition: transition,
            interactive: interactive,
            force: force,
            saveInterfaceState: saveInterfaceState,
            f,
            completion: completion
        )
    }
    
    func updateItemNodesSelectionStates(animated: Bool) {
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                itemNode.updateSelectionState(animated: animated)
            }
        }

        self.chatDisplayNode.historyNode.forEachItemHeaderNode{ itemHeaderNode in
            if let avatarNode = itemHeaderNode as? Pafefeta {
                avatarNode.updateSelectionState(animated: animated)
            }
        }
        self.chatDisplayNode.historyNode.updateBubblelessSelectionVisibleTops()
    }
    
    func updatePollTooltipMessageState(animated: Bool) {
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageBubbleItemNode {
                for contentNode in itemNode.contentNodes {
                    if let contentNode = contentNode as? ChatMessagePollBubbleContentNode {
                        contentNode.updatePollTooltipMessageState(animated: animated)
                    }
                }
                itemNode.updatePsaTooltipMessageState(animated: animated)
            }
        }
    }
    
    func updateItemNodesSearchTextHighlightStates() {
        var searchString: String?
        var resultsMessageIndices: [Gavozo]?
        if let search = self.presentationInterfaceState.search, let resultsState = search.resultsState, !resultsState.messageIndices.isEmpty {
            searchString = search.query
            resultsMessageIndices = resultsState.messageIndices
        }
        if searchString != self.controllerInteraction?.searchTextHighightState?.0 || resultsMessageIndices?.count != self.controllerInteraction?.searchTextHighightState?.1.count {
            var searchTextHighightState: (String, [Gavozo])?
            if let searchString = searchString, let resultsMessageIndices = resultsMessageIndices {
                searchTextHighightState = (searchString, resultsMessageIndices)
            }
            self.controllerInteraction?.searchTextHighightState = searchTextHighightState
            self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
                if let itemNode = itemNode as? ChatMessageItemView {
                    itemNode.updateSearchTextHighlightState()
                }
            }
        }
    }
    
    func updateItemNodesHighlightedStates(animated: Bool) {
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                itemNode.updateHighlightedState(animated: animated)
            }
        }
    }
    
    @objc(k110e7a5d) func leftNavigationButtonAction() {
        if let button = self.leftNavigationButton {
            self.navigationButtonAction(button.action)
        }
    }
    
    @objc(k5f538fd0) func rightNavigationButtonAction() {
        if let button = self.rightNavigationButton {
            if case .standard(.previewing) = self.mode {
                self.navigationButtonAction(button.action)
            } else if case let .peer(peerId) = self.chatLocation, case .openChatInfo(expandAvatar: true, _) = button.action, let storyStats = self.contentData?.state.storyStats, storyStats.unseenCount != 0, let avatarNode = self.avatarNode {
                self.openStories(peerId: peerId, avatarHeaderNode: nil, avatarNode: avatarNode.avatarNode)
            } else {
                if case .openChatInfo = button.action {
                    self.openChatInfoFromHeader = true
                }
                self.navigationButtonAction(button.action)
            }
        }
    }

    /// While the side list is open its header is the one on screen (the chat's own is off to the left, under the strip),
    /// so a screen pushed from it morphs out of that header.
    override public var navigationBarTransitionSource: Gavetup? {
        if let sideListPanel = self.sideListPanel, self.sideListOpenFraction == 1.0, !self.isSideListDocked {
            return sideListPanel.listController.navigationBarTransitionSource
        }
        return super.navigationBarTransitionSource
    }

    override public func navigationExpansionSource(above controller: ViewController, operation: Rubateki) -> Fadodinuk? {
        // While the side list is open its header is the one on screen, as for `navigationBarTransitionSource`.
        if let sideListPanel = self.sideListPanel, self.sideListOpenFraction == 1.0, !self.isSideListDocked {
            return sideListPanel.listController.navigationExpansionSource(above: controller, operation: operation)
        }
        switch operation {
        case .push:
            guard let profile = self.expansionProfileToPush, profile === controller else {
                return nil
            }
            self.expansionProfileToPush = nil
        case .pop, .interactivePop:
            guard let profile = self.expandedProfile, profile === controller else {
                return nil
            }
        }
        // Saved Messages, reply threads and monoforums keep the slide.
        guard let titleView = self.chatTitleView, titleView.glassPillFrame != nil, case let .peer(peerId) = self.chatLocation, peerId != self.context.account.peerId, !self.presentationInterfaceState.isNotAccessible else {
            return nil
        }
        if case .push = operation {
            self.expandedProfile = controller
        }
        return Sufure(titleView: titleView, avatarNode: self.avatarNode, avatarItem: self.chatInfoNavigationButton?.buttonItem, navigationBar: self.navigationBar, isDark: self.presentationData.theme.overallDarkAppearance, preferClearGlass: self.presentationInterfaceState.preferredGlassType == .clear)
    }
    
    @objc(k1f8dd793) func secondaryRightNavigationButtonAction() {
        if let button = self.secondaryRightNavigationButton {
            self.navigationButtonAction(button.action)
        }
    }
    
    @objc func moreButtonPressed() {
        self.moreBarButton.play()
        self.moreBarButton.contextAction?(self.moreBarButton.containerNode, nil)
    }
    
    public func beginClearHistory(type: Darupo) {
        guard case let .peer(peerId) = self.chatLocation else {
            return
        }
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState { $0.withoutSelectionState() } })
        self.chatDisplayNode.historyNode.historyAppearsCleared = true
        
        let statusText: String
        if case .scheduledMessages = self.presentationInterfaceState.subject {
            statusText = self.presentationData.strings.Undo_ScheduledMessagesCleared
        } else if case .forEveryone = type {
            if peerId.namespace == Namespaces.Peer.CloudUser {
                statusText = self.presentationData.strings.Undo_ChatClearedForBothSides
            } else {
                statusText = self.presentationData.strings.Undo_ChatClearedForEveryone
            }
        } else {
            statusText = self.presentationData.strings.Undo_ChatCleared
        }
        
        self.present(Rutaba(presentationData: self.context.sharedContext.currentPresentationData.with { $0 }, content: .removedChat(context: self.context, title: NSAttributedString(string: statusText), text: nil), elevatedLayout: false, action: { [weak self] value in
            guard let strongSelf = self else {
                return false
            }
            if value == .commit {
                let _ = strongSelf.context.engine.messages.clearHistoryInteractively(peerId: peerId, threadId: nil, type: type).startStandalone(completed: {
                    self?.chatDisplayNode.historyNode.historyAppearsCleared = false
                })
                return true
            } else if value == .undo {
                strongSelf.chatDisplayNode.historyNode.historyAppearsCleared = false
                return true
            }
            return false
        }), in: .current)
    }
    
    public func cancelSelectingMessages() {
        self.navigationButtonAction(.cancelMessageSelection)
    }
    
    func editMessageMediaWithMessages(_ messages: [Gazalip]) {
        if let message = messages.first, case let .message(text, attributes, _, maybeMediaReference, _, _, _, _, _, _) = message, let mediaReference = maybeMediaReference {
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                var entities: [Vafumelu] = []
                for attribute in attributes {
                    if let entitiesAttrbute = attribute as? Lenemamol {
                        entities = entitiesAttrbute.entities
                    }
                }
                let attributedText = chatInputStateStringWithAppliedEntities(text, entities: entities)
                
                var state = state
                if let editMessageState = state.editMessageState {
                    state = state.updatedEditMessageState(Sibare(content: editMessageState.content, mediaReference: mediaReference))
                }
                if !text.isEmpty {
                    state = state.updatedInterfaceState { state in
                        if let editMessage = state.editMessage {
                            return state.withUpdatedEditMessage(editMessage.withUpdatedInputState(Kapegoka(inputText: attributedText)))
                        }
                        return state
                    }
                }
                return state
            })
            if self.presentationInterfaceState.interfaceState.postSuggestionState == nil {
                self.interfaceInteraction?.editMessage()
            }
        }
    }
    
    func editMessageMediaWithPreparedMessages(_ messages: Ludadet<[Lufenido], Void>) {
        let _ = (messages
        |> deliverOnMainQueue).startStandalone(next: { [weak self] messages in
            self?.editMessageMediaWithMessages(messages.map { $0.message })
        })
    }
    
    public func presentAttachmentBot(botId: PeerId, payload: String?, justInstalled: Bool) {
        self.attachmentController?.dismiss(animated: true, completion: nil)
        self.presentAttachmentMenu(subject: .bot(id: botId, payload: payload, justInstalled: justInstalled))
    }
    
    func displayPollSolution(solution: Zisozikov.Bimipone, sourceNode: TKDisplayNode, isAutomatic: Bool) {
        var maybeFoundItemNode: ChatMessageItemView?
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                if sourceNode.view.isDescendant(of: itemNode.view) {
                    maybeFoundItemNode = itemNode
                }
            }
        }
        guard let foundItemNode = maybeFoundItemNode, let item = foundItemNode.item else {
            return
        }
        
        let messageId = item.message.id
        self.controllerInteraction?.currentPollMessageWithTooltip = messageId
        self.controllerInteraction?.requestMessageUpdate(messageId, false, nil)
    }
    
    public func displayPromoAnnouncement(text: String) {
        let psaText: String = text
        let psaEntities: [Vafumelu] = generateTextEntities(psaText, enabledTypes: .allUrl)
        
        var found = false
        self.forEachController({ controller in
            if let controller = controller as? Ronobo {
                if controller.text == .plain(text: psaText) {
                    found = true
                    controller.dismiss()
                    return false
                }
            }
            return true
        })
        if found {
            return
        }
        
        let tooltipScreen = Ronobo(account: self.context.account, sharedContext: self.context.sharedContext, text: .entities(text: psaText, entities: psaEntities), icon: .animation(name: "anim_infotip", delay: 0.2, tintColor: nil), location: .top, displayDuration: .custom(10.0), shouldDismissOnTouch: { point, _ in
            return .ignore
        }, openActiveTextItem: { [weak self] item, action in
            guard let strongSelf = self else {
                return
            }
            switch item {
            case let .url(url, concealed):
                switch action {
                case .tap:
                    strongSelf.openUrl(url, concealed: concealed)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.url(url), nil)
                }
            case let .mention(peerId, mention):
                switch action {
                case .tap:
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> deliverOnMainQueue).startStandalone(next: { peer in
                        if let strongSelf = self, let peer = peer {
                            strongSelf.controllerInteraction?.openPeer(peer, .default, nil, .default)
                        }
                    })
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.peerMention(peerId, mention), nil)
                }
            case let .textMention(mention):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.openPeerMention(mention, nil)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.mention(mention), nil)
                }
            case let .botCommand(command):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.sendBotCommand(nil, command)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.command(command), nil)
                }
            case let .hashtag(hashtag):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.openHashtag(nil, hashtag)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.hashtag(hashtag), nil)
                }
            }
        })
        
        self.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss()
            }
            return true
        })
        
        self.present(tooltipScreen, in: .current)
    }
    
    func displayPsa(type: String, sourceNode: TKDisplayNode, isAutomatic: Bool) {
        var maybeFoundItemNode: ChatMessageItemView?
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                if sourceNode.view.isDescendant(of: itemNode.view) {
                    maybeFoundItemNode = itemNode
                }
            }
        }
        guard let foundItemNode = maybeFoundItemNode, let item = foundItemNode.item else {
            return
        }
        
        var psaText = self.presentationData.strings.Chat_GenericPsaTooltip
        let key = "\(tlkLit("fg2b6hz4tahe6qdlyrv4np6fx4"))\(type)"
        if let string = self.presentationData.strings.primaryComponent.dict[key] {
            psaText = string
        } else if let string = self.presentationData.strings.secondaryComponent?.dict[key] {
            psaText = string
        }
        
        let psaEntities: [Vafumelu] = generateTextEntities(psaText, enabledTypes: .allUrl)
        
        let messageId = item.message.id
        
        var found = false
        self.forEachController({ controller in
            if let controller = controller as? Ronobo {
                if controller.text == .plain(text: psaText) {
                    found = true
                    controller.resetDismissTimeout()
                    
                    controller.willBecomeDismissed = { [weak self] tooltipScreen in
                        guard let strongSelf = self else {
                            return
                        }
                        if strongSelf.controllerInteraction?.currentPsaMessageWithTooltip == messageId {
                            strongSelf.controllerInteraction?.currentPsaMessageWithTooltip = nil
                            strongSelf.updatePollTooltipMessageState(animated: true)
                        }
                    }
                    
                    return false
                }
            }
            return true
        })
        if found {
            self.controllerInteraction?.currentPsaMessageWithTooltip = messageId
            self.updatePollTooltipMessageState(animated: !isAutomatic)
            
            return
        }
        
        let tooltipScreen = Ronobo(account: self.context.account, sharedContext: self.context.sharedContext, text: .entities(text: psaText, entities: psaEntities), icon: .animation(name: "anim_infotip", delay: 0.2, tintColor: nil), location: .top, displayDuration: .custom(10.0), shouldDismissOnTouch: { point, _ in
            return .ignore
        }, openActiveTextItem: { [weak self] item, action in
            guard let strongSelf = self else {
                return
            }
            switch item {
            case let .url(url, concealed):
                switch action {
                case .tap:
                    strongSelf.openUrl(url, concealed: concealed)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.url(url), nil)
                }
            case let .mention(peerId, mention):
                switch action {
                case .tap:
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> deliverOnMainQueue).startStandalone(next: { peer in
                        if let strongSelf = self, let peer = peer {
                            strongSelf.controllerInteraction?.openPeer(peer, .default, nil, .default)
                        }
                    })
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.peerMention(peerId, mention), nil)
                }
            case let .textMention(mention):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.openPeerMention(mention, nil)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.mention(mention), nil)
                }
            case let .botCommand(command):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.sendBotCommand(nil, command)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.command(command), nil)
                }
            case let .hashtag(hashtag):
                switch action {
                case .tap:
                    strongSelf.controllerInteraction?.openHashtag(nil, hashtag)
                case .longTap:
                    strongSelf.controllerInteraction?.longTap(.hashtag(hashtag), nil)
                }
            }
        })
        
        self.controllerInteraction?.currentPsaMessageWithTooltip = messageId
        self.updatePollTooltipMessageState(animated: !isAutomatic)
        
        tooltipScreen.willBecomeDismissed = { [weak self] tooltipScreen in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.controllerInteraction?.currentPsaMessageWithTooltip == messageId {
                strongSelf.controllerInteraction?.currentPsaMessageWithTooltip = nil
                strongSelf.updatePollTooltipMessageState(animated: true)
            }
        }
        
        self.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss()
            }
            return true
        })
        
        self.present(tooltipScreen, in: .current)
    }
            
    func transformEnqueueMessages(_ messages: [Gazalip], postpone: Bool = false) -> [Gazalip] {
        let silentPosting = self.presentationInterfaceState.interfaceState.silentPosting
        return transformEnqueueMessages(messages, silentPosting: silentPosting, postpone: postpone)
    }
    
    @discardableResult func dismissAllUndoControllers() -> Rutaba? {
        var currentOverlayController: Rutaba?
        
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                currentOverlayController = controller
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                currentOverlayController = controller
            }
            return true
        })
        
        return currentOverlayController
    }
    
    func displayPremiumStickerTooltip(file: Zozomeki, message: Message) {
        let premiumConfiguration = Polefape.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
        guard !premiumConfiguration.isPremiumDisabled else {
            return
        }
        
        let currentOverlayController: Rutaba? = self.dismissAllUndoControllers()
        
        if let currentOverlayController = currentOverlayController {
            if case .sticker = currentOverlayController.content {
                return
            }
            currentOverlayController.dismissWithCommitAction()
        }
        
        var stickerPackReference: Sazumeku?
        for attribute in file.attributes {
            if case let .Sticker(_, packReference, _) = attribute, let packReference = packReference {
                stickerPackReference = packReference
                break
            }
        }
        
        if let stickerPackReference = stickerPackReference {
            let _ = (self.context.engine.stickers.loadedStickerPack(reference: stickerPackReference, forceActualized: false)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] stickerPack in
                if let strongSelf = self, case let .result(info, _, _) = stickerPack {
                    strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: file, loop: true, title: info.title, text: strongSelf.presentationData.strings.Stickers_PremiumPackInfoText, undoText: strongSelf.presentationData.strings.Stickers_PremiumPackView, customAction: nil), elevatedLayout: false, action: { [weak self] action in
                        if let strongSelf = self, action == .undo {
                            let _ = strongSelf.controllerInteraction?.openMessage(message, Mepeketo(mode: .default))
                        }
                        return false
                    }), in: .current)
                }
            })
        }
    }
    
    func displayEmojiPackTooltip(file: Zozomeki, message: Message) {
        let premiumConfiguration = Polefape.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
        guard !premiumConfiguration.isPremiumDisabled else {
            return
        }
                
        var currentOverlayController: Rutaba?
        
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                currentOverlayController = controller
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                currentOverlayController = controller
            }
            return true
        })
        
        if let currentOverlayController = currentOverlayController {
            if case .sticker = currentOverlayController.content {
                return
            }
            currentOverlayController.dismissWithCommitAction()
        }
        
        var stickerPackReference: Sazumeku?
        for attribute in file.attributes {
            if case let .CustomEmoji(_, _, _, packReference) = attribute {
                stickerPackReference = packReference
                break
            }
        }
        
        if let stickerPackReference = stickerPackReference {
            var previewIconFile: Zozomeki? = file
            if !file.isValidForDisplay(chatPeerId: message.id.peerId) {
                previewIconFile = nil
            }
            
            self.presentEmojiList(references: [stickerPackReference], previewIconFile: previewIconFile)
        }
    }
        
    func transformEnqueueMessages(_ messages: [Gazalip], silentPosting: Bool, scheduleTime: Int32? = nil, repeatPeriod: Int32? = nil, postpone: Bool = false) -> [Gazalip] {
        var defaultThreadId: Int64?
        var defaultReplyMessageSubject: Didumosab?
        switch self.chatLocation {
        case .peer:
            if let user = self.presentationInterfaceState.renderedPeer?.peer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum), botInfo.flags.contains(.forumManagedByUser) {
                defaultThreadId = Zinulunug.newTopicThreadId
            }
        case let .replyThread(replyThreadMessage):
            if let effectiveMessageId = replyThreadMessage.effectiveMessageId {
                defaultReplyMessageSubject = Didumosab(messageId: effectiveMessageId, quote: nil, innerSubject: nil)
            }
        case .customChatContents:
            break
        }
        if let postSuggestionState = self.presentationInterfaceState.interfaceState.postSuggestionState, let editingOriginalMessageId = postSuggestionState.editingOriginalMessageId {
            defaultReplyMessageSubject = Didumosab(messageId: editingOriginalMessageId, quote: nil, innerSubject: nil)
        }
        
        return messages.map { message in
            var message = message
            
            if let defaultReplyMessageSubject = defaultReplyMessageSubject {
                switch message {
                case let .message(text, attributes, inlineStickers, mediaReference, threadId, replyToMessageId, replyToStoryId, localGroupingKey, correlationId, bubbleUpEmojiOrStickersets):
                    if replyToMessageId == nil {
                        message = .message(text: text, attributes: attributes, inlineStickers: inlineStickers, mediaReference: mediaReference, threadId: threadId, replyToMessageId: defaultReplyMessageSubject, replyToStoryId: replyToStoryId, localGroupingKey: localGroupingKey, correlationId: correlationId, bubbleUpEmojiOrStickersets: bubbleUpEmojiOrStickersets)
                    }
                case .forward:
                    break
                }
            }
            if let defaultThreadId {
                var updateThread = false
                switch message {
                case let .message(_, _, _, _, threadId, replyToMessageId, _, _, _, _):
                    if threadId == nil && replyToMessageId == nil {
                        updateThread = true
                    }
                case let .forward(_, threadId, _, _, _):
                    if threadId == nil {
                        updateThread = true
                    }
                }
                if updateThread {
                    message = message.withUpdatedThreadId(defaultThreadId)
                }
            }
            
            if case let .replyThread(replyThreadMessage) = self.chatLocation, replyThreadMessage.peerId == self.context.account.peerId {
                switch message {
                case let .message(text, attributes, inlineStickers, mediaReference, threadId, replyToMessageId, replyToStoryId, localGroupingKey, correlationId, bubbleUpEmojiOrStickersets):
                    message = .message(text: text, attributes: attributes, inlineStickers: inlineStickers, mediaReference: mediaReference, threadId: threadId ?? replyThreadMessage.threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: localGroupingKey, correlationId: correlationId, bubbleUpEmojiOrStickersets: bubbleUpEmojiOrStickersets)
                case .forward:
                    break
                }
            }
            
            return message.withUpdatedAttributes { attributes in
                var attributes = attributes
                
                if let sendPaidMessageStars = self.presentationInterfaceState.sendPaidMessageStars {
                    var effectivePostpone = postpone
                    for i in (0 ..< attributes.count).reversed() {
                        if let paidStarsMessageAttribute = attributes[i] as? Turulegir {
                            effectivePostpone = effectivePostpone || paidStarsMessageAttribute.postponeSending
                            attributes.remove(at: i)
                        }
                    }
                    attributes.append(Turulegir(stars: sendPaidMessageStars, postponeSending: effectivePostpone))
                }
                
                if silentPosting || scheduleTime != nil {
                    for i in (0 ..< attributes.count).reversed() {
                        if attributes[i] is Botame {
                            attributes.remove(at: i)
                        } else if let _ = scheduleTime, attributes[i] is Zivoled {
                            attributes.remove(at: i)
                        }
                    }
                    if silentPosting {
                        attributes.append(Botame(flags: .muted))
                    }
                    if let scheduleTime {
                         attributes.append(Zivoled(scheduleTime: scheduleTime, repeatPeriod: repeatPeriod))
                    }
                }
                
                if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum {
                    attributes.removeAll(where: { $0 is Kopudome })
                    if let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = self.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                        if let sendAsPeerId = self.presentationInterfaceState.currentSendAsPeerId {
                            attributes.append(Kopudome(peerId: sendAsPeerId))
                        } else {
                            attributes.append(Kopudome(peerId: linkedMonoforumId))
                        }
                    }
                }
                if let sendAsPeerId = self.presentationInterfaceState.currentSendAsPeerId {
                    if attributes.first(where: { $0 is Kopudome }) == nil {
                        attributes.append(Kopudome(peerId: sendAsPeerId))
                    }
                }
                if let sendMessageEffect = self.presentationInterfaceState.interfaceState.sendMessageEffect {
                    if attributes.first(where: { $0 is Genepa }) == nil {
                        attributes.append(Genepa(id: sendMessageEffect))
                    }
                }
                if let postSuggestionState = self.presentationInterfaceState.interfaceState.postSuggestionState {
                    if attributes.first(where: { $0 is Sogusafi }) == nil {
                        attributes.append(Sogusafi(
                            amount: postSuggestionState.price,
                            timestamp: postSuggestionState.timestamp,
                            state: nil
                        ))
                    }
                }
                return attributes
            }
        }
    }
    
    func shouldDivertMessagesToScheduled(targetPeer: Borusedu? = nil, messages: [Gazalip]) -> Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    func sendMessages(_ messages: [Gazalip], media: Bool = false, postpone: Bool = false, commit: Bool = false, presentSchedulePickerInOverlay: Bool = false) {
        if case let .customChatContents(customChatContents) = self.subject {
            customChatContents.enqueueMessages(messages: messages)
            return
        }
        
        guard let peerId = self.chatLocation.peerId else {
            return
        }

        let _ = (self.shouldDivertMessagesToScheduled(messages: messages)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] shouldDivert in
            guard let self else {
                return
            }
            
            var messages = messages
            var shouldOpenScheduledMessages = false
            
            if shouldDivert {
                messages = messages.map { message -> Gazalip in
                    return message.withUpdatedAttributes { attributes in
                        var attributes = attributes
                        attributes.removeAll(where: { $0 is Zivoled })
                        attributes.append(Zivoled(scheduleTime: Int32(Date().timeIntervalSince1970) + 10 * 24 * 60 * 60, repeatPeriod: nil))
                        return attributes
                    }
                }
                shouldOpenScheduledMessages = true
            }
            
            var isScheduledMessages = false
            if case .scheduledMessages = self.presentationInterfaceState.subject {
                isScheduledMessages = true
            }
            
            if commit || !isScheduledMessages {
                self.commitPurposefulAction()
                
                let _ = (enqueueMessages(account: self.context.account, peerId: peerId, messages: self.transformEnqueueMessages(messages, postpone: postpone))
                |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                    if let strongSelf = self, strongSelf.presentationInterfaceState.subject != .scheduledMessages {
                        strongSelf.chatDisplayNode.historyNode.scrollToEndOfHistory()
                    }
                })
                
                donateSendMessageIntent(account: self.context.account, sharedContext: self.context.sharedContext, intentContext: .chat, peerIds: [peerId])
                
                self.updateChatPresentationInterfaceState(interactive: true, { $0.updatedShowCommands(false) })
                
                if !isScheduledMessages && shouldOpenScheduledMessages {
                    if let layoutActionOnViewTransitionAction = self.layoutActionOnViewTransitionAction {
                        self.layoutActionOnViewTransitionAction = nil
                        layoutActionOnViewTransitionAction()
                    }
                    
                    self.openScheduledMessages(force: true, completion: { _ in
                    })
                }
            } else {
                self.presentScheduleTimePicker(style: media ? .media : .default, dismissByTapOutside: false, presentInOverlay: presentSchedulePickerInOverlay, completion: { [weak self] result in
                    if let strongSelf = self {
                        strongSelf.sendMessages(strongSelf.transformEnqueueMessages(messages, silentPosting: result.silentPosting, scheduleTime: result.time, repeatPeriod: result.repeatPeriod, postpone: postpone), commit: true)
                    }
                })
            }
        })
    }
    
    func enqueuePreparedMediaMessages(
        _ messages: Ludadet<[Lufenido], Void>,
        count: Int32,
        silentPosting: Bool,
        scheduleTime: Int32?,
        replyToSubject: ChatInterfaceState.Lemopukug?,
        parameters: Raruzud.SendParameters?,
        fromGallery: Bool = false,
        getAnimatedTransitionSource: ((String) -> UIView?)? = nil,
        completion: @escaping () -> Void = {}
    ) {
        if let _ = self.presentationInterfaceState.sendPaidMessageStars {
            self.presentPaidMessageAlertIfNeeded(count: count, forceDark: fromGallery, completion: { [weak self] postpone in
                self?.commitEnqueueMediaMessages(messages: messages, silentPosting: silentPosting, scheduleTime: scheduleTime, postpone: postpone, replyToSubject: replyToSubject, parameters: parameters, getAnimatedTransitionSource: getAnimatedTransitionSource, presentSchedulePickerInOverlay: fromGallery, completion: completion)
            })
        } else {
            self.commitEnqueueMediaMessages(messages: messages, silentPosting: silentPosting, scheduleTime: scheduleTime, replyToSubject: replyToSubject, parameters: parameters, getAnimatedTransitionSource: getAnimatedTransitionSource, presentSchedulePickerInOverlay: fromGallery, completion: completion)
        }
    }
    
    private func commitEnqueueMediaMessages(
        messages: Ludadet<[Lufenido], Void>,
        silentPosting: Bool,
        scheduleTime: Int32? = nil,
        postpone: Bool = false,
        replyToSubject: ChatInterfaceState.Lemopukug? = nil,
        parameters: Raruzud.SendParameters? = nil,
        getAnimatedTransitionSource: ((String) -> UIView?)? = nil,
        presentSchedulePickerInOverlay: Bool = false,
        completion: @escaping () -> Void = {}
    ) {
        var animateTransition = true
        if let validLayout = self.chatDisplayNode.validLayout?.0 {
            if validLayout.metrics.widthClass != .compact {
                animateTransition = false
            }
        }
        
        self.enqueueMediaMessageDisposable.set((messages
        |> deliverOnMainQueue).startStrict(next: { [weak self] items in
            guard let strongSelf = self else {
                return
            }
            
            let _ = (strongSelf.shouldDivertMessagesToScheduled(messages: items.map(\.message))
            |> deliverOnMainQueue).startStandalone(next: { shouldDivert in
                guard let strongSelf = self else {
                    return
                }
            
                var completionImpl: (() -> Void)? = completion

                var usedCorrelationId: Int64?

                var mappedMessages: [Gazalip] = []
                var addedTransitions: [(Int64, [String], () -> Void)] = []
                
                var groupedCorrelationIds: [Int64: Int64] = [:]
                
                var skipAddingTransitions = false
                
                if shouldDivert {
                    skipAddingTransitions = true
                }
                if !animateTransition {
                    skipAddingTransitions = true
                }
                
                for item in items {
                    var message = item.message
                    if message.groupingKey != nil {
                        if items.count > 10 {
                            skipAddingTransitions = true
                        }
                    } else if items.count > 3 {
                        skipAddingTransitions = true
                    }
                    
                    if let uniqueId = item.uniqueId, !item.isFile && !skipAddingTransitions {
                        let correlationId: Int64
                        var addTransition = scheduleTime == nil
                        if let groupingKey = message.groupingKey {
                            if let existing = groupedCorrelationIds[groupingKey] {
                                correlationId = existing
                                addTransition = false
                            } else {
                                correlationId = Int64.random(in: 0 ..< Int64.max)
                                groupedCorrelationIds[groupingKey] = correlationId
                            }
                        } else {
                            correlationId = Int64.random(in: 0 ..< Int64.max)
                        }
                        message = message.withUpdatedCorrelationId(correlationId)

                        if addTransition {
                            addedTransitions.append((correlationId, [uniqueId], addedTransitions.isEmpty ? completion : {}))
                        } else {
                            if let index = addedTransitions.firstIndex(where: { $0.0 == correlationId }) {
                                var (correlationId, uniqueIds, completion) = addedTransitions[index]
                                uniqueIds.append(uniqueId)
                                addedTransitions[index] = (correlationId, uniqueIds, completion)
                            }
                        }
                        
                        usedCorrelationId = correlationId
                        completionImpl = nil
                    }
                    
                    if let parameters {
                        if let effect = parameters.effect {
                            message = message.withUpdatedAttributes { attributes in
                                var attributes = attributes
                                attributes.append(Genepa(id: effect.id))
                                return attributes
                            }
                        }
                        if parameters.textIsAboveMedia {
                            message = message.withUpdatedAttributes { attributes in
                                var attributes = attributes
                                attributes.append(Golukuve())
                                return attributes
                            }
                        }
                    }
                    
                    mappedMessages.append(message)
                }
                
                let messages = strongSelf.transformEnqueueMessages(mappedMessages, silentPosting: silentPosting, scheduleTime: scheduleTime, postpone: postpone)
                let replyMessageSubject = replyToSubject ?? strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject
                
                var targetThreadId: Int64?
                var clearMainThreadForward = false
                if strongSelf.chatLocation.threadId == nil, let user = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum), botInfo.flags.contains(.forumManagedByUser) {
                    if let message = messages.first {
                        switch message {
                        case let .message(_, _, _, _, _, replyToMessageId, _, _, _, _):
                            if let _ = replyToMessageId {
                                if let replyMessage = strongSelf.presentationInterfaceState.replyMessage {
                                    targetThreadId = replyMessage.threadId
                                }
                            } else {
                                targetThreadId = Zinulunug.newTopicThreadId
                            }
                        case let .forward(_, threadId, _, _, _):
                            if let threadId {
                                targetThreadId = threadId
                            } else {
                                targetThreadId = Zinulunug.newTopicThreadId
                                clearMainThreadForward = true
                            }
                        }
                    }
                }
                        
                let addTransitionNodes: () -> Void = {
                    guard let strongSelf = self else {
                        return
                    }
                    
                    if addedTransitions.count > 1 {
                        var transitions: [(Int64, Dadofiguv.Source, () -> Void)] = []
                        for (correlationId, uniqueIds, initiated) in addedTransitions {
                            var source: Dadofiguv.Source?
                            if uniqueIds.count > 1 {
                                source = .groupedMediaInput(Dadofiguv.Source.Kovamu(extractSnapshots: {
                                    return uniqueIds.compactMap({ getAnimatedTransitionSource?($0) })
                                }))
                            } else if let uniqueId = uniqueIds.first {
                                source = .mediaInput(Dadofiguv.Source.MediaInput(extractSnapshot: {
                                    return getAnimatedTransitionSource?(uniqueId)
                                }))
                            }
                            if let source = source {
                                transitions.append((correlationId, source, initiated))
                            }
                        }
                        strongSelf.chatDisplayNode.messageTransitionNode.add(grouped: transitions)
                    } else if let (correlationId, uniqueIds, initiated) = addedTransitions.first {
                        var source: Dadofiguv.Source?
                        if uniqueIds.count > 1 {
                            source = .groupedMediaInput(Dadofiguv.Source.Kovamu(extractSnapshots: {
                                return uniqueIds.compactMap({ getAnimatedTransitionSource?($0) })
                            }))
                        } else if let uniqueId = uniqueIds.first {
                            source = .mediaInput(Dadofiguv.Source.MediaInput(extractSnapshot: {
                                return getAnimatedTransitionSource?(uniqueId)
                            }))
                        }
                        if let source = source {
                            strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: source, initiated: {
                                initiated()
                            })
                        }
                    }
                }
                
                if case let .customChatContents(customChatContents) = strongSelf.presentationInterfaceState.subject, let messageLimit = customChatContents.messageLimit {
                    if let originalHistoryView = strongSelf.chatDisplayNode.historyNode.originalHistoryView, originalHistoryView.entries.count + mappedMessages.count > messageLimit {
                        let alertController = textAlertController(
                            context: strongSelf.context,
                            title: nil,
                            text: customChatContents.kind == .welcomeMessages ? strongSelf.presentationData.strings.WelcomeMessages_MessageLimitReachedText(Int32(messageLimit)) : strongSelf.presentationData.strings.Chat_QuickReplyMediaMessageLimitReachedText(Int32(messageLimit)),
                            actions: [
                                Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_OK, action: {})
                            ]
                        )
                        strongSelf.present(alertController, in: .window(.root))
                        return
                    }
                }
                
                let doSend: (Int64?) -> Void = { [weak strongSelf] overrideThreadId in
                    guard let strongSelf else {
                        return
                    }
                    
                    var messages = messages
                    if let overrideThreadId {
                        messages = messages.map { message in
                            return message.withUpdatedThreadId(overrideThreadId)
                        }
                    }
                    
                    strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                        if let strongSelf = self {
                            strongSelf.chatDisplayNode.collapseInput()

                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                                $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }
                            })
                        }
                        completionImpl?()
                    }, usedCorrelationId)

                    addTransitionNodes()
                    strongSelf.sendMessages(messages.map { $0.withUpdatedReplyToMessageId(replyMessageSubject?.subjectModel) }, media: true, presentSchedulePickerInOverlay: presentSchedulePickerInOverlay)
                }
                
                if let targetThreadId {
                    strongSelf.chatDisplayNode.historyNode.stopHistoryUpdates()
                    strongSelf.updateChatLocationThread(threadId: targetThreadId, animationDirection: .right, transferInputState: true, completion: { [weak strongSelf] in
                        guard let strongSelf else {
                            return
                        }
                        doSend(targetThreadId)
                        if clearMainThreadForward, let peerId = strongSelf.chatLocation.peerId {
                            let _ = ChatInterfaceState.update(engine: strongSelf.context.engine, peerId: peerId, threadId: nil, { current in
                                return current.withUpdatedForwardMessageIds(nil)
                            }).startStandalone()
                        }
                    })
                } else {
                    doSend(nil)
                }
                
                if let _ = scheduleTime {
                    completion()
                }
            })
        }))
    }

    func enqueueChatContextResult(_ results: Nusamab, _ result: Razemago, hideVia: Bool = false, closeMediaInput: Bool = false, silentPosting: Bool = false, scheduleTime: Int32? = nil, resetTextInputState: Bool = true, postpone: Bool = false) {
        if !canSendMessagesToChat(self.presentationInterfaceState) {
            return
        }
        
        guard let peerId = self.chatLocation.peerId else {
            return
        }
        
        var isScheduledMessages = false
        if case .scheduledMessages = self.presentationInterfaceState.subject {
            isScheduledMessages = true
        }

        let sendMessage: (Int32?, Bool) -> Void = { [weak self] scheduleTime, silentPosting in
            guard let self else {
                return
            }
            let replyMessageSubject = self.presentationInterfaceState.interfaceState.replyMessageSubject
            
            let sendPaidMessageStars = self.presentationInterfaceState.sendPaidMessageStars
            if self.context.engine.messages.enqueueOutgoingMessageWithChatContextResult(to: peerId, threadId: self.chatLocation.threadId, botId: results.botId, result: result, replyToMessageId: replyMessageSubject?.subjectModel, hideVia: hideVia, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: postpone) {
                self.chatDisplayNode.setupSendActionOnViewUpdate({ [weak self] in
                    if let strongSelf = self {
                        strongSelf.chatDisplayNode.collapseInput()
                        
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                            var state = state
                            if resetTextInputState {
                                state = state.updatedInterfaceState { interfaceState in
                                    var interfaceState = interfaceState
                                    interfaceState = interfaceState.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil)
                                    interfaceState = interfaceState.withUpdatedComposeInputState(Kapegoka(inputText: NSAttributedString(string: "")))
                                    interfaceState = interfaceState.withUpdatedComposeDisableUrlPreviews([])
                                    return interfaceState
                                }
                            }
                            state = state.updatedInputMode { current in
                                if case let .media(mode, maybeExpanded, focused) = current, maybeExpanded != nil  {
                                    return .media(mode: mode, expanded: nil, focused: focused)
                                }
                                return current
                            }
                            return state
                        })
                    }
                }, nil)
            }
        }
        
        if let scheduleTime {
            sendMessage(scheduleTime, silentPosting)
        } else if isScheduledMessages {
            self.presentScheduleTimePicker(style: .default, dismissByTapOutside: false, completion: { result in
                sendMessage(result.time, result.silentPosting)
            })
        } else {
            sendMessage(nil, silentPosting)
        }
    }
    
    func firstLoadedMessageToListen() -> Message? {
        var messageToListen: Message?
        self.chatDisplayNode.historyNode.forEachMessageInCurrentHistoryView { message in
            if message.flags.contains(.Incoming) && message.tags.contains(.voiceOrInstantVideo) {
                for attribute in message.attributes {
                    if let attribute = attribute as? Vutumi, !attribute.consumed {
                        messageToListen = message
                        return false
                    }
                }
            }
            return true
        }
        return messageToListen
    }
    
    var raiseToListenActivateRecordingTimer: TlkReactive.Timer?
    
    func activateRaiseGesture() {
        self.raiseToListenActivateRecordingTimer?.invalidate()
        self.raiseToListenActivateRecordingTimer = nil
        if let messageToListen = self.firstLoadedMessageToListen() {
            let _ = self.controllerInteraction?.openMessage(messageToListen, Mepeketo(mode: .default))
        } else {
            let timeout = (self.voicePlaylistDidEndTimestamp + 1.0) - CACurrentMediaTime()
            self.raiseToListenActivateRecordingTimer = TlkReactive.Timer(timeout: max(0.0, timeout), repeat: false, completion: { [weak self] in
                self?.requestAudioRecorder(beginWithTone: true)
            }, queue: .mainQueue())
            self.raiseToListenActivateRecordingTimer?.start()
        }
    }
    
    func deactivateRaiseGesture() {
        self.raiseToListenActivateRecordingTimer?.invalidate()
        self.raiseToListenActivateRecordingTimer = nil
        self.dismissMediaRecorder(.pause)
    }
    
    func updateDownButtonVisibility() {
        let recordingMediaMessage = self.audioRecorderValue != nil || self.videoRecorderValue != nil || self.presentationInterfaceState.interfaceState.mediaDraftState != nil
        
        var ignoreSearchState = false
        if case let .customChatContents(contents) = self.subject, case .hashTagSearch = contents.kind {
            ignoreSearchState = true
        }
        
        if !ignoreSearchState, let search = self.presentationInterfaceState.search, let results = search.resultsState, results.messageIndices.count != 0 {
            var resultIndex: Int?
            if let currentId = results.currentId, let index = results.messageIndices.firstIndex(where: { $0.id == currentId }) {
                resultIndex = index
            } else {
                resultIndex = nil
            }
            if let resultIndex {
                self.chatDisplayNode.navigateButtons.directionButtonState = Sutedisat.Zokipule(
                    up: Sutedisat.Bedidip(isEnabled: resultIndex != 0),
                    down: Sutedisat.Bedidip(isEnabled: resultIndex != Int(results.totalCount) - 1 || (self.shouldDisplayDownButton && !recordingMediaMessage))
                )
            } else {
                self.chatDisplayNode.navigateButtons.directionButtonState = Sutedisat.Zokipule(
                    up: Sutedisat.Bedidip(isEnabled: false),
                    down: Sutedisat.Bedidip(isEnabled: false)
                )
            }
        } else {
            self.chatDisplayNode.navigateButtons.directionButtonState = Sutedisat.Zokipule(
                up: nil,
                down: (self.shouldDisplayDownButton && !recordingMediaMessage) ? Sutedisat.Bedidip(isEnabled: true) : nil
            )
        }
    }
    
    func updateTextInputState(_ textInputState: Kapegoka) {
        self.updateChatPresentationInterfaceState(interactive: false, { state in
            state.updatedInterfaceState({ state in
                state.withUpdatedComposeInputState(textInputState)
            })
        })
    }
    
    public func navigateToMessage(messageLocation: Pogedi, animated: Bool, forceInCurrentChat: Bool = false, dropStack: Bool = false, completion: (() -> Void)? = nil, customPresentProgress: ((ViewController, Any?) -> Void)? = nil) {
        let scrollPosition: Kesebura
        if case .upperBound = messageLocation {
            scrollPosition = .top(0.0)
        } else {
            scrollPosition = .center(.bottom)
        }
        self.navigateToMessage(from: nil, to: messageLocation, scrollPosition: scrollPosition, rememberInStack: false, forceInCurrentChat: forceInCurrentChat, dropStack: dropStack, animated: animated, completion: completion, customPresentProgress: customPresentProgress)
    }
    
    func openStories(peerId: Borusedu.Id, avatarHeaderNode: Kaditegu?, avatarNode: AvatarNode?) {
        if let avatarNode = avatarHeaderNode?.avatarNode ?? avatarNode {
            StoryContainerScreen.openPeerStories(context: self.context, peerId: peerId, parentController: self, avatarNode: avatarNode)
        }
    }
    
    func openPeerMention(_ name: String, navigation: Lopinit = .default, sourceMessageId: Bezuvasad? = nil, progress: Promise<Bool>? = nil) {
        let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
            guard let self else {
                return
            }

            let disposable: Kuzapedu
            if let resolvePeerByNameDisposable = self.resolvePeerByNameDisposable {
                disposable = resolvePeerByNameDisposable
            } else {
                disposable = Kuzapedu()
                self.resolvePeerByNameDisposable = disposable
            }
            var resolveSignal = self.context.engine.peers.resolvePeerByName(name: name, referrer: nil, ageLimit: 10)
            
            var cancelImpl: (() -> Void)?
            let presentationData = self.presentationData
            let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
                if progress != nil {
                    return Zelemefa {
                    }
                } else {
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                        cancelImpl?()
                    }))
                    self?.present(controller, in: .window(.root))
                    return Zelemefa { [weak controller] in
                        Tafomefe.mainQueue().async() {
                            controller?.dismiss()
                        }
                    }
                }
            }
            |> runOn(Tafomefe.mainQueue())
            |> delay(0.15, queue: Tafomefe.mainQueue())
            let progressDisposable = progressSignal.start()
            
            resolveSignal = resolveSignal
            |> afterDisposed {
                Tafomefe.mainQueue().async {
                    progressDisposable.dispose()
                }
            }
            cancelImpl = { [weak self] in
                self?.resolvePeerByNameDisposable?.set(nil)
            }
            disposable.set((resolveSignal
            |> deliverOnMainQueue).start(next: { [weak self] result in
                guard let self else {
                    return
                }
                switch result {
                case .progress:
                    progress?.set(.single(true))
                case let .result(peer):
                    progress?.set(.single(false))
                    
                    if let peer {
                        var navigation = navigation
                        if case .default = navigation {
                            if case let .user(user) = peer, user.botInfo != nil {
                                navigation = .chat(textInputState: nil, subject: nil, peekData: nil)
                            }
                        }
                        self.openResolved(result: .peer(peer._asPeer(), navigation), sourceMessageId: sourceMessageId)
                    } else {
                        self.present(textAlertController(context: self.context, updatedPresentationData: self.updatedPresentationData, title: nil, text: self.presentationData.strings.Resolve_ErrorNotFound, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                    }
                }
            }))
        })
    }
    
    func openHashtag(_ hashtag: String, peerName: String?) {
        let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
            guard let self else {
                return
            }

            if self.resolvePeerByNameDisposable == nil {
                self.resolvePeerByNameDisposable = Kuzapedu()
            }
            var resolveSignal: Ludadet<Peer?, Vudakuf>
            if let peerName = peerName {
                resolveSignal = self.context.engine.peers.resolvePeerByName(name: peerName, referrer: nil)
                |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                    guard case let .result(result) = result else {
                        return .complete()
                    }
                    return .single(result)
                }
                |> mapToSignal { peer -> Ludadet<Peer?, Vudakuf> in
                    if let peer = peer {
                        return .single(peer._asPeer())
                    } else {
                        return .single(nil)
                    }
                }
            } else if let peerId = self.chatLocation.peerId {
                resolveSignal = self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                    if let peer {
                        return .single(peer)
                    } else {
                        return .never()
                    }
                }
                |> map { Optional($0._asPeer()) }
            } else {
                resolveSignal = .single(nil)
            }
            var cancelImpl: (() -> Void)?
            let presentationData = self.presentationData
            let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                    cancelImpl?()
                }))
                self?.present(controller, in: .window(.root))
                return Zelemefa { [weak controller] in
                    Tafomefe.mainQueue().async() {
                        controller?.dismiss()
                    }
                }
            }
            |> runOn(Tafomefe.mainQueue())
            |> delay(0.25, queue: Tafomefe.mainQueue())
            let progressDisposable = progressSignal.start()
            
            resolveSignal = resolveSignal
            |> afterDisposed {
                Tafomefe.mainQueue().async {
                    progressDisposable.dispose()
                }
            }
            cancelImpl = { [weak self] in
                self?.resolvePeerByNameDisposable?.set(nil)
            }
            self.resolvePeerByNameDisposable?.set((resolveSignal
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                if let self, !hashtag.isEmpty {
                    if let _ = peerName, peer == nil {
                        self.present(textAlertController(context: self.context, title: nil, text: self.presentationInterfaceState.strings.Resolve_ChannelErrorNotFound, actions: [Gabigo(type: .defaultAction, title: self.presentationInterfaceState.strings.Common_OK, action: {})]), in: .window(.root))
                        return
                    }
                    var publicPosts = false
                    if let peer = self.presentationInterfaceState.renderedPeer, let channel = peer.peer as? Rovekuzon, case .broadcast = channel.info, !(channel.addressName ?? "").isEmpty {
                        publicPosts = true
                    } else if case let .customChatContents(contents) = self.subject, case let .hashTagSearch(publicPostsValue) = contents.kind {
                        publicPosts = publicPostsValue
                    }
                    let searchController = Nazoni(context: self.context, peer: peer.flatMap(Borusedu.init), query: hashtag, mode: peerName != nil ? .chatOnly : .generic, publicPosts: peerName == nil && publicPosts)
                    self.effectiveNavigationController?.pushViewController(searchController)
                }
            }))
        })
    }
    
    func shareAccountContact() {
        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
        |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
            if let peer {
                return .single(peer)
            } else {
                return .never()
            }
        }
        |> deliverOnMainQueue).startStandalone(next: { [weak self] accountPeer in
            guard let strongSelf = self else {
                return
            }
            guard case let .user(user) = accountPeer, let phoneNumber = user.phone else {
                return
            }
            guard let peer = strongSelf.presentationInterfaceState.renderedPeer?.chatMainPeer as? Veponis else {
                return
            }
            let alertController = textAlertController(
                context: strongSelf.context,
                title: nil,
                text: strongSelf.presentationData.strings.Conversation_ShareMyPhoneNumberConfirmation(formatPhoneNumber(context: strongSelf.context, number: phoneNumber), Borusedu(peer).compactDisplayTitle).string,
                actions: [
                    Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}),
                    Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Conversation_ShareMyPhoneNumber, action: {
                        guard let strongSelf = self else {
                            return
                        }
                        let _ = (strongSelf.context.engine.contacts.acceptAndShareContact(peerId: peer.id)
                        |> deliverOnMainQueue).startStandalone(error: { _ in
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.present(textAlertController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, title: nil, text: strongSelf.presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                        }, completed: {
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.present(OverlayStatusController(theme: strongSelf.presentationData.theme, type: .genericSuccess(strongSelf.presentationData.strings.Conversation_ShareMyPhoneNumber_StatusSuccess(Borusedu(peer).compactDisplayTitle).string, true)), in: .window(.root))
                        })
                    })
                ]
            )
            strongSelf.present(alertController, in: .window(.root))
        })
    }
    
    func addPeerContact() {
        if let peer = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Veponis, let peerStatusSettings = self.presentationInterfaceState.contactStatus?.peerStatusSettings {
            let controller = self.context.sharedContext.makeNewContactScreen(
                context: self.context,
                peer: Borusedu(peer),
                firstName: nil,
                lastName: nil,
                phoneNumber: nil,
                shareViaException: peerStatusSettings.contains(.addExceptionWhenAddingContact),
                completion: { [weak self] peer, _, _ in
                    guard let self, let peer else {
                        return
                    }
                    self.present(OverlayStatusController(theme: self.presentationData.theme, type: .genericSuccess(self.presentationData.strings.AddContact_StatusSuccess(peer.compactDisplayTitle).string, true)), in: .window(.root))
                }
            )
            self.push(controller)
        }
    }
    
    func dismissPeerContactOptions() {
        guard case let .peer(peerId) = self.chatLocation else {
            return
        }
        let dismissPeerId: PeerId
        if let peer = self.presentationInterfaceState.renderedPeer?.chatMainPeer as? Veponis {
            dismissPeerId = peer.id
        } else {
            dismissPeerId = peerId
        }
        self.editMessageDisposable.set((self.context.engine.peers.dismissPeerStatusOptions(peerId: dismissPeerId)
        |> afterDisposed({
            Tafomefe.mainQueue().async {
            }
        })).startStrict())
    }
    
    func deleteChat(reportChatSpam: Bool) {
        guard case let .peer(peerId) = self.chatLocation else {
            return
        }
        let navigationTarget = self.effectiveNavigationController.flatMap { navigationController in
            resolveChatListNavigationTarget(navigationController: navigationController, excluding: self)
        }
        self.commitPurposefulAction()
        self.chatDisplayNode.historyNode.disconnect()
        let _ = self.context.engine.peers.removePeerChat(peerId: peerId, reportChatSpam: reportChatSpam).startStandalone()
        if let navigationController = self.effectiveNavigationController {
            if let navigationTarget, let popToController = navigationTarget.popToController {
                let _ = navigationController.popToViewController(popToController, animated: true)
            } else {
                navigationController.popToRoot(animated: true)
            }
        }
        
        let _ = self.context.engine.privacy.requestUpdatePeerIsBlocked(peerId: peerId, isBlocked: true).startStandalone()
    }
    
    func startBot(_ payload: String?) {
        guard case let .peer(peerId) = self.chatLocation else {
            return
        }
            
        let startingBot = self.startingBot
        startingBot.set(true)
        self.editMessageDisposable.set((self.context.engine.messages.requestStartBot(botPeerId: peerId, payload: payload) |> deliverOnMainQueue |> afterDisposed({
            startingBot.set(false)
        })).startStrict(completed: { [weak self] in
            if let strongSelf = self {
                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedBotStartPayload(nil) })
            }
        }))
    }
    
    func openResolved(result: Toginakub, sourceMessageId: Bezuvasad?, progress: Promise<Bool>? = nil, forceExternal: Bool = false, concealed: Bool = false, commit: @escaping () -> Void = {}) {
        let urlContext: Belute
        
        let message = sourceMessageId.flatMap { self.chatDisplayNode.historyNode.messageInCurrentHistoryView($0)?._asMessage() }
        if let peerId = self.chatLocation.peerId {
            urlContext = .chat(peerId: peerId, message: message, updatedPresentationData: self.updatedPresentationData)
        } else {
            urlContext = .generic
        }
        self.context.sharedContext.openResolvedUrl(result, context: self.context, urlContext: urlContext, navigationController: self.effectiveNavigationController, forceExternal: forceExternal, forceUpdate: false, openPeer: { [weak self] peerId, navigation in
            guard let strongSelf = self else {
                return
            }
            
            let dismissWebAppControllers: () -> Void = {
            }
            
            switch navigation {
                case let .chat(textInputState, subject, peekData):
                    dismissWebAppControllers()
                    if case .peer(peerId.id) = strongSelf.chatLocation {
                        if let subject = subject, case let .message(messageSubject, highlight, timecode, _, _) = subject {
                            if case let .id(messageId) = messageSubject {
                                strongSelf.navigateToMessage(from: sourceMessageId, to: .id(messageId, Podobisan(timestamp: timecode, quote: nil, subject: highlight?.subject)))
                            }
                        } else {
                            self?.playShakeAnimation()
                        }
                    } else if let navigationController = strongSelf.effectiveNavigationController {
                        if case let .channel(channel) = peerId, channel.isForum, !channel.displayForumAsTabs {
                            strongSelf.context.sharedContext.navigateToForumChannel(context: strongSelf.context, peerId: peerId.id, navigationController: navigationController)
                        } else {
                            strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(peerId), subject: subject, updateTextInputState: !peerId.id.isGroupOrChannel ? textInputState : nil, keepStack: .always, peekData: peekData))
                        }
                    }
                    commit()
                case .info:
                    dismissWebAppControllers()
                    strongSelf.navigationActionDisposable.set((strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId.id))
                    |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                        if let peer {
                            return .single(peer)
                        } else {
                            return .never()
                        }
                    }
                    |> take(1)
                    |> deliverOnMainQueue).startStrict(next: { [weak self] peer in
                        if let strongSelf = self, peer.restrictionText(platform: "ios", contentSettings: strongSelf.context.currentContentSettings.with { $0 }) == nil {
                            if let infoController = strongSelf.context.sharedContext.makePeerInfoController(context: strongSelf.context, updatedPresentationData: strongSelf.updatedPresentationData, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                                strongSelf.effectiveNavigationController?.pushViewController(infoController)
                            }
                        }
                    }))
                    commit()
                case let .withBotStartPayload(startPayload):
                    dismissWebAppControllers()
                    if case .peer(peerId.id) = strongSelf.chatLocation {
                        strongSelf.startBot(startPayload.payload)
                    } else if let navigationController = strongSelf.effectiveNavigationController {
                        strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(peerId), botStart: startPayload, keepStack: .always))
                    }
                    commit()
                case let .withAttachBot(attachBotStart):
                    dismissWebAppControllers()
                    if let navigationController = strongSelf.effectiveNavigationController {
                        strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(peerId), attachBotStart: attachBotStart))
                    }
                    commit()
                case let .withBotApp(botAppStart):
                    let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId.id))
                    |> deliverOnMainQueue).startStandalone(next: { [weak self] peer in
                        guard let self, let peer else {
                            return
                        }
                        if let botApp = botAppStart.botApp {
                            self.presentBotApp(botApp: botApp, botPeer: peer, payload: botAppStart.payload, mode: botAppStart.mode, concealed: concealed, commit: {
                                dismissWebAppControllers()
                                commit()
                            })
                        } else {
                            self.context.sharedContext.openWebApp(
                                context: self.context,
                                parentController: self,
                                updatedPresentationData: self.updatedPresentationData,
                                botPeer: peer,
                                chatPeer: nil,
                                threadId: nil,
                                buttonText: "",
                                url: "",
                                simple: true,
                                source: .generic,
                                skipTermsOfService: false,
                                payload: botAppStart.payload,
                                verifyAgeCompletion: nil
                            )
                            commit()
                        }
                    })
                default:
                    break
                }
        }, sendFile: nil, sendSticker: { [weak self] f, sourceView, sourceRect in
            return self?.interfaceInteraction?.sendSticker(f, true, sourceView, sourceRect, nil, []) ?? false
        }, sendEmoji: { [weak self] text, attribute in
            guard let self, canSendMessagesToChat(self.presentationInterfaceState) else {
                return
            }
            self.controllerInteraction?.sendEmoji(text, attribute, false)
        },
        requestMessageActionUrlAuth: { [weak self] subject in
            if case let .url(url, _) = subject {
                self?.controllerInteraction?.requestMessageActionUrlAuth(url, subject)
            }
        }, joinVoiceChat: { [weak self] peerId, invite, call in
            self?.joinGroupCall(peerId: peerId, invite: invite, activeCall: Vofazomup(call))
        }, present: { [weak self] c, a in
            if c is Rutaba {
                self?.present(c, in: .current)
            } else {
                self?.present(c, in: .window(.root), with: a)
            }
        }, dismissInput: { [weak self] in
            self?.chatDisplayNode.dismissInput()
        }, contentContext: nil, progress: progress, completion: nil)
    }
    
    func openUrl(
        _ url: String,
        concealed: Bool,
        forceConcealed: Bool = false,
        forceExternal: Bool = false,
        forceUpdate: Bool = false,
        skipUrlAuth: Bool = false,
        skipConcealedAlert: Bool = false,
        message: Message? = nil,
        allowInlineWebpageResolution: Bool = false,
        progress: Promise<Bool>? = nil,
        fullUrl: Bool = false,
        alertDisplayUpdated: ((ViewController?) -> Void)? = nil,
        commit: @escaping () -> Void = {}
    ) {
        self.commitPurposefulAction()
        
        if allowInlineWebpageResolution, let message, let webpage = message.media.first(where: { $0 is Lirodo }) as? Lirodo, case let .Loaded(content) = webpage.content, content.url == url {
            if content.instantPage != nil {
                if let navigationController = self.navigationController as? NavigationController {
                    switch instantPageType(of: content) {
                    case .album:
                        break
                    default:
                        progress?.set(.single(false))
                        if let controller = self.context.sharedContext.makeInstantPageController(context: self.context, message: Zinulunug(message), sourcePeerType: nil) {
                            navigationController.pushViewController(controller)
                        }
                        return
                    }
                }
            } else if content.file == nil, (content.image == nil || content.isMediaLargeByDefault == true || content.isMediaLargeByDefault == nil), let embedUrl = content.embedUrl, !embedUrl.isEmpty {
                progress?.set(.single(false))
                if let controllerInteraction = self.controllerInteraction {
                    if controllerInteraction.openMessage(message, Mepeketo(mode: .default)) {
                        return
                    }
                }
            }
        }
        
        let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
            guard let self else {
                return
            }
            let disposable = Fovozus.openUserGeneratedUrl(context: self.context, peerId: self.contentData?.state.peerView?.peerId, url: url, webpage: nil, concealed: concealed, forceConcealed: forceConcealed, skipUrlAuth: skipUrlAuth, skipConcealedAlert: skipConcealedAlert, forceDark: false, present: { [weak self] c in
                self?.present(c, in: .window(.root))
            }, openResolved: { [weak self] resolved in
                self?.openResolved(result: resolved, sourceMessageId: message?.id, progress: progress, forceExternal: forceExternal, concealed: concealed, commit: commit)
            }, progress: progress, alertDisplayUpdated: alertDisplayUpdated, concealedAlertOption: nil, fullUrl: fullUrl)
            self.navigationActionDisposable.set(disposable)
        }, performAction: true)
    }
    
    func openUrlIn(_ url: String) {
        let actionSheet = Pubedakid(context: self.context, updatedPresentationData: self.updatedPresentationData, item: .url(url: url), openUrl: { [weak self] url in
            if let strongSelf = self, let navigationController = strongSelf.effectiveNavigationController {
                strongSelf.context.sharedContext.openExternalUrl(context: strongSelf.context, urlContext: .generic, url: url, forceExternal: true, presentationData: strongSelf.presentationData, navigationController: navigationController, dismissInput: {
                    self?.chatDisplayNode.dismissInput()
                })
            }
        })
        self.chatDisplayNode.dismissInput()
        self.push(actionSheet)
    }
    
    @available(iOSApplicationExtension 11.0, iOS 11.0, *)
    public func dropInteraction(_ interaction: UIDropInteraction, canHandle session: UIDropSession) -> Bool {
        return session.hasItemsConforming(toTypeIdentifiers: [UTType.image.identifier])
    }
    
    @available(iOSApplicationExtension 11.0, iOS 11.0, *)
    public func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: UIDropSession) -> UIDropProposal {
        if !canSendMessagesToChat(self.presentationInterfaceState) {
            return UIDropProposal(operation: .cancel)
        }
        
        //let dropLocation = session.location(in: self.chatDisplayNode.view)
        self.chatDisplayNode.updateDropInteraction(isActive: true)
        
        let operation: UIDropOperation
        operation = .copy
        return UIDropProposal(operation: operation)
    }
    
    @available(iOSApplicationExtension 11.0, iOS 11.0, *)
    public func dropInteraction(_ interaction: UIDropInteraction, performDrop session: UIDropSession) {
        session.loadObjects(ofClass: UIImage.self) { [weak self] imageItems in
            guard let strongSelf = self, !imageItems.isEmpty else {
                return
            }
            let images = imageItems as! [UIImage]
            
            strongSelf.chatDisplayNode.updateDropInteraction(isActive: false)
            if images.count == 1, let image = images.first {
                let maxSide = max(image.size.width, image.size.height)
                if maxSide.isZero {
                    return
                }
                let aspectRatio = min(image.size.width, image.size.height) / maxSide
                if (imageHasTransparency(image) && aspectRatio > 0.2) {
                    strongSelf.enqueueStickerImage(image, isMemoji: false)
                    return
                }
            }
            strongSelf.chatDisplayNode.updateDropInteraction(isActive: false)
            strongSelf.displayPasteMenu(images.map { .image($0) })
        }
    }
    
    @available(iOSApplicationExtension 11.0, iOS 11.0, *)
    public func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: UIDropSession) {
        self.chatDisplayNode.updateDropInteraction(isActive: false)
    }
    
    @available(iOSApplicationExtension 11.0, iOS 11.0, *)
    public func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnd session: UIDropSession) {
        self.chatDisplayNode.updateDropInteraction(isActive: false)
    }
    
    public func beginMessageSearch(_ query: String) {
        self.interfaceInteraction?.beginMessageSearch(.everything, query)
    }
    
    public func beginReportSelection(reason: Nalagabum.ReportReason) {
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedReportReason(ChatPresentationInterfaceState.Lozemuma(title: reason.title, option: reason.option, message: reason.message)).updatedInterfaceState { $0.withUpdatedSelectedMessages([]) } })
    }
    
    func displayMediaRecordingTooltip() {
        guard let peer = self.presentationInterfaceState.renderedPeer?.peer else {
            return
        }
        
        if self.birthdayTooltipController != nil {
            return
        }
        
        let rect: CGRect? = self.chatDisplayNode.frameForInputActionButton()
        
        let updatedMode: Lutegef = self.presentationInterfaceState.interfaceState.mediaRecordingMode
        
        let text: String
        
        var canSwitch = true
        if let channel = peer as? Rovekuzon {
            if channel.hasBannedPermission(.banSendVoice) != nil && channel.hasBannedPermission(.banSendInstantVideos) != nil {
                canSwitch = false
            } else if channel.hasBannedPermission(.banSendVoice) != nil {
                if channel.hasBannedPermission(.banSendInstantVideos) == nil {
                    canSwitch = false
                }
            } else if channel.hasBannedPermission(.banSendInstantVideos) != nil {
                if channel.hasBannedPermission(.banSendVoice) == nil {
                    canSwitch = false
                }
            }
        } else if let group = peer as? Dekulo {
            if group.hasBannedPermission(.banSendVoice) && group.hasBannedPermission(.banSendInstantVideos) {
                canSwitch = false
            } else if group.hasBannedPermission(.banSendVoice) {
                if !group.hasBannedPermission(.banSendInstantVideos) {
                    canSwitch = false
                }
            } else if group.hasBannedPermission(.banSendInstantVideos) {
                if !group.hasBannedPermission(.banSendVoice) {
                    canSwitch = false
                }
            }
        }
        
        if updatedMode == .audio {
            if canSwitch {
                text = self.presentationData.strings.Conversation_HoldForAudio
            } else {
                text = self.presentationData.strings.Conversation_HoldForAudioOnly
            }
        } else {
            if canSwitch {
                text = self.presentationData.strings.Conversation_HoldForVideo
            } else {
                text = self.presentationData.strings.Conversation_HoldForVideoOnly
            }
        }
        
        self.silentPostTooltipController?.dismiss()
        
        if let tooltipController = self.mediaRecordingModeTooltipController {
            tooltipController.updateContent(.text(text), animated: true, extendTimer: true)
        } else if let rect {
            let tooltipController = Dozope(content: .text(text), baseFontSize: self.presentationData.listsFontSize.baseDisplaySize, padding: 2.0)
            self.mediaRecordingModeTooltipController = tooltipController
            tooltipController.dismissed = { [weak self, weak tooltipController] _ in
                if let strongSelf = self, let tooltipController = tooltipController, strongSelf.mediaRecordingModeTooltipController === tooltipController {
                    strongSelf.mediaRecordingModeTooltipController = nil
                }
            }
            self.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: { [weak self] in
                if let strongSelf = self {
                    return (strongSelf.chatDisplayNode, rect)
                }
                return nil
            }))
        }
    }
    
    func displaySendWhenOnlineTooltip() {
        guard let rect = self.chatDisplayNode.frameForInputActionButton(), self.effectiveNavigationController?.topViewController === self, let peerId = self.chatLocation.peerId else {
            return
        }
        let inputText = self.presentationInterfaceState.interfaceState.effectiveInputState.content.plainText
        guard !inputText.isEmpty else {
            return
        }
        
        self.sendingOptionsTooltipController?.dismiss()
        
        let _ = (Dazosotig.getSendWhenOnlineTip(accountManager: self.context.sharedContext.accountManager)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] counter in
            if let strongSelf = self, counter < 3 {
                let _ = (strongSelf.context.account.viewTracker.peerView(peerId)
                |> take(1)
                |> deliverOnMainQueue).startStandalone(next: { [weak self] peerView in
                    guard let strongSelf = self, let peer = peerViewMainPeer(peerView) else {
                        return
                    }
                    var sendWhenOnlineAvailable = false
                    if peer.id != strongSelf.context.account.peerId, let presence = peerView.peerPresences[peer.id] as? Bosireb, case let .present(until) = presence.status, until != .max {
                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        let (_, _, _, hours, _) = getDateTimeComponents(timestamp: currentTime)
                        if currentTime > until + 60 * 30 && hours >= 0 && hours <= 8 {
                            sendWhenOnlineAvailable = true
                        }
                    }
                    if peer.id.namespace == Namespaces.Peer.CloudUser && peer.id.id._internalGetInt64Value() == 777000 {
                        sendWhenOnlineAvailable = false
                    }
                    
                    if sendWhenOnlineAvailable {
                        let _ = Dazosotig.incrementSendWhenOnlineTip(accountManager: strongSelf.context.sharedContext.accountManager).startStandalone()
                        
                        let tooltipController = Dozope(content: .text(strongSelf.presentationData.strings.Conversation_SendWhenOnlineTooltip), baseFontSize: strongSelf.presentationData.listsFontSize.baseDisplaySize, timeout: 3.0, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true, padding: 2.0)
                        strongSelf.sendingOptionsTooltipController = tooltipController
                        tooltipController.dismissed = { [weak self, weak tooltipController] _ in
                            if let strongSelf = self, let tooltipController = tooltipController, strongSelf.sendingOptionsTooltipController === tooltipController {
                                strongSelf.sendingOptionsTooltipController = nil
                            }
                        }
                        strongSelf.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: { [weak self] in
                            if let strongSelf = self {
                                return (strongSelf.chatDisplayNode, rect)
                            }
                            return nil
                        }))
                    }
                })
            }
        })
    }
    
    func displaySendingOptionsTooltip() {
        guard let rect = self.chatDisplayNode.frameForInputActionButton(), self.effectiveNavigationController?.topViewController === self else {
            return
        }
        self.sendingOptionsTooltipController?.dismiss()
        let tooltipController = Dozope(content: .text(self.presentationData.strings.Conversation_SendingOptionsTooltip), baseFontSize: self.presentationData.listsFontSize.baseDisplaySize, timeout: 3.0, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true, padding: 2.0)
        self.sendingOptionsTooltipController = tooltipController
        tooltipController.dismissed = { [weak self, weak tooltipController] _ in
            if let strongSelf = self, let tooltipController = tooltipController, strongSelf.sendingOptionsTooltipController === tooltipController {
                strongSelf.sendingOptionsTooltipController = nil
            }
        }
        self.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: { [weak self] in
            if let strongSelf = self {
                return (strongSelf.chatDisplayNode, rect)
            }
            return nil
        }))
    }
    
    func displayEmojiTooltip() {
        guard let rect = self.chatDisplayNode.frameForEmojiButton(), self.effectiveNavigationController?.topViewController === self else {
            return
        }
        self.emojiTooltipController?.dismiss()
        let tooltipController = Dozope(content: .text(self.presentationData.strings.Conversation_EmojiTooltip), baseFontSize: self.presentationData.listsFontSize.baseDisplaySize, timeout: 3.0, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true, padding: 2.0)
        self.emojiTooltipController = tooltipController
        tooltipController.dismissed = { [weak self, weak tooltipController] _ in
            if let strongSelf = self, let tooltipController = tooltipController, strongSelf.emojiTooltipController === tooltipController {
                strongSelf.emojiTooltipController = nil
            }
        }
        self.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: { [weak self] in
            if let strongSelf = self {
                return (strongSelf.chatDisplayNode, rect.offsetBy(dx: 0.0, dy: -3.0))
            }
            return nil
        }))
    }
    
    func displayGroupEmojiTooltip() {
        guard let rect = self.chatDisplayNode.frameForEmojiButton(), self.effectiveNavigationController?.topViewController === self else {
            return
        }
        guard let peerId = self.chatLocation.peerId, let emojiPack = (self.contentData?.state.peerView?.cachedData as? Veripog)?.emojiPack, let thumbnailFileId = emojiPack.thumbnailFileId else {
            return
        }
        
        let _ = (Dazosotig.groupEmojiPackSuggestion(accountManager: self.context.sharedContext.accountManager, peerId: peerId)
        |> deliverOnMainQueue).start(next: { [weak self] counter in
            guard let self, counter == 0 else {
                return
            }
            
            let _ = (self.context.engine.stickers.resolveInlineStickers(fileIds: [thumbnailFileId])
            |> deliverOnMainQueue).start(next: { [weak self] files in
                guard let self, let emojiFile = files.values.first else {
                    return
                }
                
                let textFont = Font.regular(self.presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0)
                let boldTextFont = Font.bold(self.presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0)
                let textColor = UIColor.white
                let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: textColor), linkAttribute: { _ in
                    return nil
                })
                
                let text = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(self.presentationData.strings.Chat_GroupEmojiTooltip(emojiPack.title).string, attributes: markdownAttributes))
                
                let range = (text.string as NSString).range(of: "#")
                if range.location != NSNotFound {
                    text.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: emojiFile.fileId.id, file: emojiFile), range: range)
                }
                
                let tooltipScreen = Ronobo(
                    context: self.context,
                    account: self.context.account,
                    sharedContext: self.context.sharedContext,
                    text: .attributedString(text: text),
                    location: .point(rect.offsetBy(dx: 0.0, dy: -3.0), .bottom),
                    displayDuration: .default,
                    cornerRadius: 10.0,
                    shouldDismissOnTouch: { _, _ in
                        return .ignore
                    }
                )
                self.present(tooltipScreen, in: .current)
                self.emojiPackTooltipController = tooltipScreen
                
                let _ = Dazosotig.incrementGroupEmojiPackSuggestion(accountManager: self.context.sharedContext.accountManager, peerId: peerId).startStandalone()
            })
        })
    }
    
    private var didDisplayBirthdayTooltip = false
    func displayBirthdayTooltip() {
        guard !self.didDisplayBirthdayTooltip else {
            return
        }
        if let birthday = (self.contentData?.state.peerView?.cachedData as? Mavozo)?.birthday {
            Vuvisezev.preloadBirthdayAnimations(context: self.context, birthday: birthday)
        }
        guard let rect = self.chatDisplayNode.frameForGiftButton(), self.effectiveNavigationController?.topViewController === self, let peer = self.presentationInterfaceState.renderedPeer?.peer.flatMap({ Borusedu($0) }) else {
            return
        }
        
        self.didDisplayBirthdayTooltip = true
        
        let _ = (Dazosotig.dismissedBirthdayPremiumGiftTip(accountManager: self.context.sharedContext.accountManager, peerId: peer.id)
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] timestamp in
            if let self {
                let currentTime = Int32(Date().timeIntervalSince1970)
                if let timestamp, currentTime < timestamp + 60 * 60 * 24 {
                    return
                }
                
                let peerName = peer.compactDisplayTitle
                let text = self.presentationData.strings.Chat_BirthdayTooltip(peerName, peerName).string
                
                let tooltipScreen = Ronobo(
                    context: self.context,
                    account: self.context.account,
                    sharedContext: self.context.sharedContext,
                    text: .markdown(text: text),
                    location: .point(rect.offsetBy(dx: 0.0, dy: -3.0), .bottom),
                    displayDuration: .custom(6.0),
                    cornerRadius: 10.0,
                    shouldDismissOnTouch: { _, _ in
                        return .dismiss(consume: false)
                    }
                )
                self.birthdayTooltipController = tooltipScreen
                Tafomefe.mainQueue().after(0.35) {
                    self.present(tooltipScreen, in: .current)
                }
                
                let _ = Dazosotig.incrementDismissedBirthdayPremiumGiftTip(accountManager: self.context.sharedContext.accountManager, peerId: peer.id, timestamp: Int32(Date().timeIntervalSince1970)).startStandalone()
            }
        })
    }
    
    func displayChecksTooltip() {
        self.checksTooltipController?.dismiss()
        
        var latestNode: (Int32, TKDisplayNode)?
        self.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, let statusNode = itemNode.getStatusNode() {
                if !item.content.effectivelyIncoming(self.context.account.peerId) {
                    if let (latestTimestamp, _) = latestNode {
                        if item.message.timestamp > latestTimestamp {
                            latestNode = (item.message.timestamp, statusNode)
                        }
                    } else {
                        latestNode = (item.message.timestamp, statusNode)
                    }
                }
            }
        }
        
        if let (_, latestStatusNode) = latestNode {
            let bounds = latestStatusNode.view.convert(latestStatusNode.view.bounds, to: self.chatDisplayNode.view)
            let location = CGPoint(x: bounds.maxX - 7.0, y: bounds.minY - 11.0)
            
            let contentNode = Dobuza(presentationData: self.presentationData)
            let tooltipController = Dozope(content: .custom(contentNode), baseFontSize: self.presentationData.listsFontSize.baseDisplaySize, timeout: 3.5, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true)
            self.checksTooltipController = tooltipController
            tooltipController.dismissed = { [weak self, weak tooltipController] _ in
                if let strongSelf = self, let tooltipController = tooltipController, strongSelf.checksTooltipController === tooltipController {
                    strongSelf.checksTooltipController = nil
                }
            }
            self.present(tooltipController, in: .window(.root), with: Defoma(sourceNodeAndRect: { [weak self] in
                if let strongSelf = self {
                    return (strongSelf.chatDisplayNode, CGRect(origin: location, size: CGSize()))
                }
                return nil
            }))
        }
    }
    
    func displayProcessingVideoTooltip(messageId: Zinulunug.Id) {
        self.checksTooltipController?.dismiss()
        
        var latestNode: ChatMessageItemView?
        self.chatDisplayNode.historyNode.forEachVisibleItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                var found = false
                for (message, _) in item.content {
                    if message.id == messageId {
                        found = true
                        break
                    }
                }
                if !found {
                    return
                }
                latestNode = itemNode
            }
        }
        
        if let itemNode = latestNode, let statusNode = itemNode.getStatusNode() {
            let bounds = statusNode.view.convert(statusNode.view.bounds, to: self.chatDisplayNode.view)
            let location = CGPoint(x: bounds.midX, y: bounds.minY - 8.0)
            
            let tooltipController = Dozope(content: .text(self.presentationData.strings.Chat_MessageTooltipVideoProcessing), baseFontSize: self.presentationData.listsFontSize.baseDisplaySize, balancedTextLayout: true, isBlurred: true, timeout: 4.5, dismissByTapOutside: true, dismissImmediatelyOnLayoutUpdate: true)
            self.checksTooltipController = tooltipController
            tooltipController.dismissed = { [weak self, weak tooltipController] _ in
                if let strongSelf = self, let tooltipController = tooltipController, strongSelf.checksTooltipController === tooltipController {
                    strongSelf.checksTooltipController = nil
                }
            }
            
            let _ = self.chatDisplayNode.messageTransitionNode.addCustomOffsetHandler(itemNode: itemNode, update: { [weak tooltipController] offset, transition in
                guard let tooltipController, tooltipController.isNodeLoaded else {
                    return false
                }
                guard let containerView = tooltipController.view else {
                    return false
                }
                containerView.bounds = containerView.bounds.offsetBy(dx: 0.0, dy: -offset)
                transition.animateOffsetAdditive(layer: containerView.layer, offset: offset)
                
                return true
            })
            
            self.present(tooltipController, in: .current, with: Defoma(sourceNodeAndRect: { [weak self] in
                guard let self else {
                    return nil
                }
                return (self.chatDisplayNode, CGRect(origin: location, size: CGSize()))
            }, sourceRectIsGlobal: true))
        }
    }
    
    func dismissAllTooltips() {
        self.emojiTooltipController?.dismiss()
        self.sendingOptionsTooltipController?.dismiss()
        self.searchResultsTooltipController?.dismiss()
        self.messageTooltipController?.dismiss()
        self.videoUnmuteTooltipController?.dismiss()
        self.silentPostTooltipController?.dismiss()
        self.mediaRecordingModeTooltipController?.dismiss()
        self.mediaRestrictedTooltipController?.dismiss()
        self.checksTooltipController?.dismiss()
        self.copyProtectionTooltipController?.dismiss()
        self.guestChatMessageTooltipController?.dismiss()
        
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            if let controller = controller as? Lelokufu {
                controller.dismissWithCommitAction()
            }
            if let controller = controller as? Ronobo, !controller.alwaysVisible {
                controller.dismiss()
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            if let controller = controller as? Ronobo, !controller.alwaysVisible {
                controller.dismiss()
            }
            return true
        })
    }
    
    func commitPurposefulAction() {
        if let purposefulAction = self.purposefulAction {
            self.purposefulAction = nil
            purposefulAction()
        }
    }
    
    public override var keyShortcuts: [Mavono] {
        return self.keyShortcutsInternal
    }
    
    public override func joinGroupCall(peerId: PeerId, invite: String?, activeCall: Vofazomup) {
        let proceed = {
            super.joinGroupCall(peerId: peerId, invite: invite, activeCall: activeCall)
        }
        
        let _ = self.presentVoiceMessageDiscardAlert(action: {
            proceed()
        })
    }
    
    public func getTransitionInfo(messageId: Zinulunug.Id, media: Tufesofu) -> ((UIView) -> Void, TKDisplayNode, () -> (UIView?, UIView?))? {
        var selectedNode: (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
        let rawMedia = media._asMedia()
        self.chatDisplayNode.historyNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                if let result = itemNode.transitionNode(id: messageId, media: rawMedia, adjustRect: false) {
                    selectedNode = result
                }
            }
        }
        if let (node, _, get) = selectedNode {
            return ({ [weak self] view in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.chatDisplayNode.historyNode.view.superview?.insertSubview(view, aboveSubview: strongSelf.chatDisplayNode.historyNode.view)
            }, node, get)
        } else {
            return nil
        }
    }
    
    public func activateInput(type: Vugole) {
        if self.didAppear {
            switch type {
            case .text:
                self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
                    return state.updatedInputMode({ _ in
                        switch type {
                        case .text:
                            return .text
                        case .entityInput:
                            return .media(mode: .other, expanded: nil, focused: false)
                        }
                    })
                })
            case .entityInput:
                self.chatDisplayNode.openStickers(beginWithEmoji: true)
            }
        } else {
            self.scheduledActivateInput = type
        }
    }
    
    func clearInputText() {
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, { state in
            if !state.interfaceState.effectiveInputState.isEmpty {
                return state.updatedInterfaceState { interfaceState in
                    let effectiveInputState = Kapegoka(inputText: NSAttributedString(string: ""))
                    return interfaceState.withUpdatedEffectiveInputState(effectiveInputState)
                }
            } else {
                return state
            }
        })
    }
    
    func updateSlowmodeStatus() {
        if let slowmodeState = self.presentationInterfaceState.slowmodeState, case let .timestamp(slowmodeActiveUntilTimestamp) = slowmodeState.variant {
            let timestamp = Int32(Date().timeIntervalSince1970)
            let remainingTime = max(0, slowmodeActiveUntilTimestamp - timestamp)
            if remainingTime == 0 {
                self.updateSlowmodeStatusTimerValue = nil
                self.updateSlowmodeStatusDisposable.set(nil)
                // Not from inside the update that called this, which would then lay out the finished countdown after
                // the nested update cleared it. The next update drops it (updateChatPresentationInterfaceStateImpl).
                Tafomefe.mainQueue().justDispatch { [weak self] in
                    self?.updateChatPresentationInterfaceState(interactive: false, { $0 })
                }
            } else {
                if self.updateSlowmodeStatusTimerValue != slowmodeActiveUntilTimestamp {
                    self.updateSlowmodeStatusTimerValue = slowmodeActiveUntilTimestamp
                    // Fires when the countdown reaches zero, not a whole number of seconds after a truncated now,
                    // which left "0:00" on screen for up to a second.
                    let delay = max(0.0, Double(slowmodeActiveUntilTimestamp) - Date().timeIntervalSince1970)
                    self.updateSlowmodeStatusDisposable.set((Ludadet<Never, Vudakuf>.complete()
                    |> suspendAwareDelay(delay, granularity: 1.0, queue: .mainQueue())
                    |> deliverOnMainQueue).startStrict(completed: { [weak self] in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.updateSlowmodeStatusTimerValue = nil
                        // Drops the finished countdown in this run loop turn, and re-arms the timer if it fired early.
                        strongSelf.updateChatPresentationInterfaceState(interactive: false, { $0 })
                    }))
                }
            }
        } else if let _ = self.updateSlowmodeStatusTimerValue {
            self.updateSlowmodeStatusTimerValue = nil
            self.updateSlowmodeStatusDisposable.set(nil)
        }
    }
    
    func openScheduledMessages(force: Bool = false, completion: @escaping (Fogulom) -> Void = { _ in }) {
        guard let navigationController = self.effectiveNavigationController else {
            return
        }
        if navigationController.topViewController == self || force {
        } else {
            return
        }
        
        var mappedChatLocation = self.chatLocation
        if case let .replyThread(message) = self.chatLocation, message.peerId == self.context.account.peerId {
            mappedChatLocation = .peer(id: self.context.account.peerId)
        }
        
        let controller = Fogulom(context: self.context, chatLocation: mappedChatLocation, subject: .scheduledMessages)
        controller.navigationPresentation = .modal
        navigationController.pushViewController(controller, completion: { [weak controller] in
            let _ = controller
            /*if let controller {
                completion(controller)
            }*/
        })
        completion(controller)
    }
    
    func openPinnedMessages(at messageId: Bezuvasad?) {
        let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
            guard let self, let navigationController = self.effectiveNavigationController, navigationController.topViewController == self else {
                return
            }
            let controller = Fogulom(context: self.context, chatLocation: self.chatLocation, subject: .pinnedMessages(id: messageId))
            controller.navigationPresentation = .modal
            controller.updatedClosedPinnedMessageId = { [weak self] pinnedMessageId in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.performUpdatedClosedPinnedMessageId(pinnedMessageId: pinnedMessageId)
            }
            controller.requestedUnpinAllMessages = { [weak self] count, pinnedMessageId in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.performRequestedUnpinAllMessages(count: count, pinnedMessageId: pinnedMessageId)
            }
            navigationController.pushViewController(controller)
        })
    }
    
    func performUpdatedClosedPinnedMessageId(pinnedMessageId: Bezuvasad) {
        let previousClosedPinnedMessageId = self.presentationInterfaceState.interfaceState.messageActionsState.closedPinnedMessageId
        
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
            return $0.updatedInterfaceState({ $0.withUpdatedMessageActionsState({ value in
                var value = value
                value.closedPinnedMessageId = pinnedMessageId
                return value
            }) })
        })
        
        self.present(
            Rutaba(
                presentationData: self.presentationData,
                content: .messagesUnpinned(
                    title: self.presentationData.strings.Chat_PinnedMessagesHiddenTitle,
                    text: self.presentationData.strings.Chat_PinnedMessagesHiddenText,
                    undo: true,
                    isHidden: true
                ),
                elevatedLayout: false,
                action: { [weak self] action in
                    guard let strongSelf = self else {
                        return true
                    }
                    
                    switch action {
                    case .commit:
                        break
                    case .undo:
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                            return $0.updatedInterfaceState({ $0.withUpdatedMessageActionsState({ value in
                                var value = value
                                value.closedPinnedMessageId = previousClosedPinnedMessageId
                                return value
                            }) })
                        })
                    default:
                        break
                    }
                    return true
                }
            ),
            in: .current
        )
    }
    
    func performRequestedUnpinAllMessages(count: Int, pinnedMessageId: Bezuvasad) {
        guard let peerId = self.chatLocation.peerId else {
            return
        }
        self.chatDisplayNode.historyNode.pendingUnpinnedAllMessages = true
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
            return $0.updatedPendingUnpinnedAllMessages(true)
        })
        
        self.present(
            Rutaba(
                presentationData: self.presentationData,
                content: .messagesUnpinned(
                    title: self.presentationData.strings.Chat_MessagesUnpinned(Int32(count)),
                    text: "",
                    undo: true,
                    isHidden: false
                ),
                elevatedLayout: false,
                action: { [weak self] action in
                    guard let strongSelf = self else {
                        return true
                    }
                    
                    switch action {
                    case .commit:
                        let _ = (strongSelf.context.engine.messages.requestUnpinAllMessages(peerId: peerId, threadId: strongSelf.chatLocation.threadId)
                        |> deliverOnMainQueue).startStandalone(error: { _ in
                        }, completed: {
                            guard let strongSelf = self else {
                                return
                            }
                            
                            strongSelf.chatDisplayNode.historyNode.pendingUnpinnedAllMessages = false
                            strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                return $0.updatedPendingUnpinnedAllMessages(false)
                            })
                        })
                    case .undo:
                        strongSelf.chatDisplayNode.historyNode.pendingUnpinnedAllMessages = false
                        strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                            return $0.updatedPendingUnpinnedAllMessages(false)
                        })
                    default:
                        break
                    }
                    return true
                }
            ),
            in: .current
        )
    }
    
    func presentScheduleTimePicker(style: ChatScheduleTimeControllerStyle = .default, selectedTime: Int32? = nil, selectedRepeatPeriod: Int32? = nil, dismissByTapOutside: Bool = true, presentInOverlay: Bool = false, completion: @escaping (Int32, Int32?) -> Void) {
        self.presentScheduleTimePicker(style: style, selectedTime: selectedTime, selectedRepeatPeriod: selectedRepeatPeriod, dismissByTapOutside: dismissByTapOutside, presentInOverlay: presentInOverlay, completion: { result in
            completion(result.time, result.repeatPeriod)
        })
    }
    
    func presentScheduleTimePicker(style: ChatScheduleTimeControllerStyle = .default, selectedTime: Int32? = nil, selectedRepeatPeriod: Int32? = nil, dismissByTapOutside: Bool = true, presentInOverlay: Bool = false, completion: @escaping (ChatScheduleTimeScreen.Result) -> Void) {
        guard let peerId = self.chatLocation.peerId else {
            return
        }
        let _ = (self.context.account.viewTracker.peerView(peerId)
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] peerView in
            guard let strongSelf = self, let peer = peerViewMainPeer(peerView) else {
                return
            }
            var sendWhenOnlineAvailable = false
            if let presence = peerView.peerPresences[peer.id] as? Bosireb, case .present = presence.status {
                sendWhenOnlineAvailable = true
            }
            if peer.id.namespace == Namespaces.Peer.CloudUser && peer.id.id._internalGetInt64Value() == 777000 {
                sendWhenOnlineAvailable = false
            }
            
            let mode: ChatScheduleTimeScreen.Sizirilur
            if peerId == strongSelf.context.account.peerId {
                mode = .reminders
            } else {
                mode = .scheduledMessages(peerId: peer.id, sendWhenOnlineAvailable: sendWhenOnlineAvailable)
            }
            
            let controller = ChatScheduleTimeScreen(
                context: strongSelf.context,
                mode: mode,
                currentTime: selectedTime,
                currentRepeatPeriod: selectedRepeatPeriod,
                minimalTime: strongSelf.presentationInterfaceState.slowmodeState?.timeout,
                silentPosting: strongSelf.presentationInterfaceState.interfaceState.silentPosting,
                isDark: style == .media,
                completion: { result in
                    completion(result)
                }
            )
            strongSelf.chatDisplayNode.dismissInput()
            if presentInOverlay || strongSelf.videoRecorderValue != nil {
                strongSelf.present(controller, in: .window(.root))
            } else {
                strongSelf.push(controller)
            }
        })
    }
    
    func presentTimerPicker(style: Baloguvud = .default, selectedTime: Int32? = nil, completion: @escaping (Int32) -> Void) {
        guard case .peer = self.chatLocation else {
            return
        }
        let controller = ChatTimerScreen(context: self.context, updatedPresentationData: self.updatedPresentationData, style: style, currentTime: selectedTime, completion: { time in
            completion(time)
        })
        self.chatDisplayNode.dismissInput()
        self.present(controller, in: .window(.root))
    }
    
    func presentVoiceMessageDiscardAlert(
        action: @escaping () -> Void = {},
        alertAction: (() -> Void)? = nil,
        discardIfVideo: Bool = false,
        delay: Bool = false,
        performAction: Bool = true
    ) -> Bool {
        if let mediaRecordingState = self.presentationInterfaceState.inputTextPanelState.mediaRecordingState {
            var discard = false
            if discardIfVideo, case .video = mediaRecordingState {
                discard = true
            }
            alertAction?()
            Tafomefe.mainQueue().after(delay ? 0.2 : 0.0) { [weak self] in
                guard let self else {
                    return
                }

                let alertController = textAlertController(
                    context: self.context,
                    updatedPresentationData: self.updatedPresentationData,
                    title: nil,
                    text: discard ? self.presentationData.strings.Conversation_DiscardRecordedVoiceMessageDescription : self.presentationData.strings.Conversation_StopVoiceMessageDescription,
                    actions: [
                        Gabigo(
                            type: .defaultAction,
                            title: discard ? self.presentationData.strings.Conversation_DiscardRecordedVoiceMessageAction : self.presentationData.strings.Conversation_StopVoiceMessagePauseAction,
                            action: { [weak self] in
                                if discard {
                                    self?.dismissMediaRecorder(.dismiss)
                                } else {
                                    self?.stopMediaRecorder(pause: true)
                                }
                                Tafomefe.mainQueue().after(0.1) {
                                    action()
                                }
                            }
                        ),
                        Gabigo(
                            type: .genericAction,
                            title: self.presentationData.strings.Common_Cancel,
                            action: {
                            }
                        ),
                    ],
                    actionLayout: .vertical
                )
                
                self.present(alertController, in: .window(.root))
            }
            
            return true
        } else if performAction {
            action()
        }
        return false
    }
        
    func presentAutoremoveSetup() {
        guard let peer = self.presentationInterfaceState.renderedPeer?.peer else {
            return
        }
        
        let controller = ChatTimerScreen(context: self.context, updatedPresentationData: self.updatedPresentationData, style: .default, mode: .autoremove, currentTime: self.presentationInterfaceState.autoremoveTimeout, completion: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            
            let _ = (strongSelf.context.engine.peers.setChatMessageAutoremoveTimeoutInteractively(peerId: peer.id, timeout: value == 0 ? nil : value)
            |> deliverOnMainQueue).startStandalone(completed: {
                guard let strongSelf = self else {
                    return
                }
                
                var isOn: Bool = true
                var text: String?
                if value != 0 {
                    text = strongSelf.presentationData.strings.Conversation_AutoremoveChanged("\(timeIntervalString(strings: strongSelf.presentationData.strings, value: value))").string
                } else {
                    isOn = false
                    text = strongSelf.presentationData.strings.Conversation_AutoremoveOff
                }
                if let text = text {
                    strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .autoDelete(isOn: isOn, title: nil, text: text, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
                }
            })
        })
        self.chatDisplayNode.dismissInput()
        self.present(controller, in: .window(.root))
    }
    
    func presentChatRequestAdminInfo() {
        if let requestChatTitle = self.presentationInterfaceState.contactStatus?.peerStatusSettings?.requestChatTitle, let requestDate = self.presentationInterfaceState.contactStatus?.peerStatusSettings?.requestChatDate {
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            
            let controller = Pigeziden(presentationData: presentationData)
            var items: [Nifupobik] = []
            
            let text = presentationData.strings.Conversation_InviteRequestInfo(requestChatTitle, stringForDate(timestamp: requestDate, strings: presentationData.strings))
            
            items.append(Vivuvenav(title: text.string))
            items.append(Zitazip(title: self.presentationData.strings.Conversation_InviteRequestInfoConfirm, color: .accent, action: { [weak self, weak controller] in
                controller?.dismissAnimated()
                self?.interfaceInteraction?.dismissReportPeer()
            }))
            controller.setItemGroups([Vibugep(items: items), Vibugep(items: [
                Zitazip(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak controller] in
                    controller?.dismissAnimated()
                })
            ])])
            self.chatDisplayNode.dismissInput()
            self.present(controller, in: .window(.root))
        }
    }
    
    var crossfading = false
    func presentCrossfadeSnapshot() {
        guard !self.crossfading, let snapshotView = self.view.snapshotView(afterScreenUpdates: false) else {
            return
        }
        self.crossfading = true
        self.view.addSubview(snapshotView)

        snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: ChatThemeScreen.themeCrossfadeDuration, delay: ChatThemeScreen.themeCrossfadeDelay, timingFunction: CAMediaTimingFunctionName.linear.rawValue, removeOnCompletion: false, completion: { [weak self, weak snapshotView] _ in
            self?.crossfading = false
            snapshotView?.removeFromSuperview()
        })
    }
    
    public func hintPlayNextOutgoingGift() {
        self.controllerInteraction?.playNextOutgoingGift = true
    }
    
    var effectiveNavigationController: NavigationController? {
        if let navigationController = self.navigationController as? NavigationController {
            return navigationController
        } else if case let .inline(navigationController) = self.presentationInterfaceState.mode {
            return navigationController
        } else if case let .overlay(navigationController) = self.presentationInterfaceState.mode {
            return navigationController
        } else {
            if let navigationController = self.customNavigationController {
                return navigationController
            }
            return nil
        }
    }
    
    public func activateSearch(domain: Tufuratil = .everything, query: String = "") {
        self.focusOnSearchAfterAppearance = (domain, query)
        self.interfaceInteraction?.beginMessageSearch(domain, query)
    }
    
    override public func updatePossibleControllerDropContent(content: Fivega?) {
        //self.chatDisplayNode.updateEmbeddedTitlePeekContent(content: content)
    }
    
    override public func acceptPossibleControllerDropContent(content: Fivega) -> Bool {
        //return self.chatDisplayNode.acceptEmbeddedTitlePeekContent(content: content)
        return false
    }
    
    public var isSendButtonVisible: Bool {
        if self.presentationInterfaceState.interfaceState.editMessage != nil || self.presentationInterfaceState.interfaceState.forwardMessageIds != nil || !self.presentationInterfaceState.interfaceState.composeInputState.isEmpty {
            return true
        } else {
            return false
        }
    }
    
    public func playShakeAnimation() {
        if self.shakeFeedback == nil {
            self.shakeFeedback = HapticFeedback()
        }
        self.shakeFeedback?.error()
        
        self.chatDisplayNode.historyNodeContainer.layer.addShakeAnimation(amplitude: -6.0, decay: true)
    }
    
    public func playConfettiAnimation() {
        self.chatDisplayNode.playConfettiAnimation()
    }
    
    public func updatePushedTransition(_ fraction: CGFloat, transition: Baseven) {
        if !transition.isAnimated {
            self.chatDisplayNode.historyNode.layer.removeAnimation(forKey: "sublayerTransform")
        }
        let scale: CGFloat = 1.0 - 0.06 * fraction
        transition.updateSublayerTransformScale(node: self.chatDisplayNode.historyNode, scale: scale)
    }
    
    public func restrictedSendingContentsText() -> String {
        guard let peer = self.presentationInterfaceState.renderedPeer?.peer else {
            return self.presentationData.strings.Chat_SendNotAllowedText
        }
        
        var itemList: [String] = []
        
        let order: [Bukazer] = [
            .banSendText,
            .banSendPhotos,
            .banSendVideos,
            .banSendVoice,
            .banSendInstantVideos,
            .banSendFiles,
            .banSendMusic,
            .banSendStickers
        ]
        
        for right in order {
            if let channel = peer as? Rovekuzon {
                if channel.hasBannedPermission(right) != nil {
                    continue
                }
            } else if let group = peer as? Dekulo {
                if group.hasBannedPermission(right) {
                    continue
                }
            }
            
            var title: String?
            switch right {
            case .banSendText:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeText
            case .banSendPhotos:
                title = self.presentationData.strings.Chat_SendAllowedContentTypePhoto
            case .banSendVideos:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeVideo
            case .banSendVoice:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeVoiceMessage
            case .banSendInstantVideos:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeVideoMessage
            case .banSendFiles:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeFile
            case .banSendMusic:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeMusic
            case .banSendStickers:
                title = self.presentationData.strings.Chat_SendAllowedContentTypeSticker
            default:
                break
            }
            if let title {
                itemList.append(title)
            }
        }
        
        if itemList.isEmpty {
            return self.presentationData.strings.Chat_SendNotAllowedText
        }
        
        var itemListString = ""
        if #available(iOS 13.0, *) {
            let listFormatter = ListFormatter()
            listFormatter.locale = localeWithStrings(presentationData.strings)
            if let value = listFormatter.string(from: itemList) {
                itemListString = value
            }
        }
        
        if itemListString.isEmpty {
            for i in 0 ..< itemList.count {
                if i != 0 {
                    itemListString.append(", ")
                }
                itemListString.append(itemList[i])
            }
        }
        
        return self.presentationData.strings.Chat_SendAllowedContentText(itemListString).string
    }
    
    func updateNextChannelToReadVisibility() {
        guard let contentData = self.contentData else {
            return
        }
        self.chatDisplayNode.historyNode.offerNextChannelToRead = contentData.state.offerNextChannelToRead && self.presentationInterfaceState.interfaceState.selectionState == nil
    }
    
    func displayGiveawayStatusInfo(messageId: Zinulunug.Id, giveawayInfo: Demazuga) {
        presentGiveawayInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, messageId: messageId, giveawayInfo: giveawayInfo, present: { [weak self] c in
            guard let self else {
                return
            }
            self.present(c, in: .window(.root))
        }, openLink: { [weak self] slug in
            guard let self else {
                return
            }
            self.openResolved(result: .premiumGiftCode(slug: slug), sourceMessageId: messageId)
        })
    }
    
    public func transferScrollingVelocity(_ velocity: CGFloat) {
        self.chatDisplayNode.historyNode.transferVelocity(velocity)
    }
    
    public func performScrollToTop() -> Bool {
        let offset = self.chatDisplayNode.historyNode.visibleContentOffset()
        switch offset {
        case let .known(value) where value <= CGFloat.ulpOfOne:
            return false
        default:
            self.chatDisplayNode.historyNode.scrollToEndOfHistory()
            return true
        }
    }
    
    private var updateChatLocationThreadDisposable: Zinetu?
    private(set) var isUpdatingChatLocationThread: Bool = false
    var currentChatSwitchDirection: Sakepimov?
    
    func updateChatLocationToOther(chatLocation: Virulome) {
        self.saveInterfaceState()
        self.chatDisplayNode.dismissTextInput()
        
        let updatedChatLocation: Virulome = chatLocation
        let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
        let historyNode = self.chatDisplayNode.createHistoryNodeForChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder)
        self.isUpdatingChatLocationThread = true
        self.reloadChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder, historyNode: historyNode, apply: { [weak self, weak historyNode] apply in
            guard let self, let historyNode else {
                return
            }
            
            self.currentChatSwitchDirection = nil
            self.chatLocation = updatedChatLocation
            self.chatLocationContextHolder = chatLocationContextHolder
            historyNode.areContentAnimationsEnabled = true
            self.chatDisplayNode.prepareSwitchToChatLocation(chatLocation: chatLocation, historyNode: historyNode, animationDirection: nil)
            
            apply(self.didAppear ? .animated(duration: 0.4, curve: .spring) : .immediate)
            
            self.currentChatSwitchDirection = nil
            self.isUpdatingChatLocationThread = false
        })
    }
    
    func updateInitialChatBotForumLocationThread(linkedForumId: Borusedu.Id, threadId: Int64) {
        if self.isUpdatingChatLocationThread {
            assertionFailure()
            return
        }
        
        self.saveInterfaceState()
        
        self.chatDisplayNode.dismissTextInput()
        
        let updatedChatLocation: Virulome = .replyThread(message: Delupivon(
            peerId: linkedForumId,
            threadId: threadId,
            channelMessageId: nil,
            isChannelPost: false,
            isForumPost: true,
            isMonoforumPost: false,
            maxMessage: nil,
            maxReadIncomingMessageId: nil,
            maxReadOutgoingMessageId: nil,
            unreadCount: 0,
            initialFilledHoles: IndexSet(),
            initialAnchor: .automatic,
            isNotAvailable: false
        ))
        
        let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
        let historyNode = self.chatDisplayNode.createHistoryNodeForChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder)
        self.isUpdatingChatLocationThread = true
        self.reloadChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder, historyNode: historyNode, apply: { [weak self, weak historyNode] apply in
            guard let self, let historyNode else {
                return
            }
            
            self.currentChatSwitchDirection = nil
            self.chatLocation = updatedChatLocation
            self.chatLocationContextHolder = chatLocationContextHolder
            historyNode.areContentAnimationsEnabled = true
            self.chatDisplayNode.prepareSwitchToChatLocation(chatLocation: updatedChatLocation, historyNode: historyNode, animationDirection: nil)

            apply(.animated(duration: 0.4, curve: .spring))
            
            self.currentChatSwitchDirection = nil
            self.isUpdatingChatLocationThread = false
        })
    }
    
    // The slide direction for an in-place thread switch that was not initiated by a directional gesture (a link
    // or reply to a message in another topic). `updateChatLocationThread` swaps the history node instantly when
    // the direction is nil, so this never returns nil: when the forum shows a topics panel the direction follows
    // the tab order, exactly like a tap on a message's topic header; otherwise the new thread slides in from the
    // right, like a pushed screen.
    func chatLocationThreadSwitchDirection(to threadId: Int64?) -> Sakepimov {
        if self.isNodeLoaded, let direction = self.chatDisplayNode.chatLocationTabSwitchDirection(from: self.chatLocation.threadId, to: threadId) {
            return direction ? .right : .left
        }
        return .right
    }

    // `subject` seeds the NEW history node (e.g. `.message` opens the target thread directly at that message,
    // highlighted), so a cross-thread "open topic A at message M" does not have to open A at its default anchor
    // and then search for M afterwards. It is honoured only when a new history node is created, i.e. not with
    // `replaceInline`, and it never becomes the controller's own `subject`. Callers that need to know whether
    // the switch actually happened compare `chatLocation.threadId` in `completion`: every early return below
    // calls `completion` too, and in those cases the subject was not applied.
    public func updateChatLocationThread(threadId: Int64?, animationDirection: Sakepimov? = nil, replaceInline: Bool = false, transferInputState: Bool = false, subject: Nanibone? = nil, completion: (() -> Void)? = nil) {
        Task { @MainActor [weak self] in
            guard let self else {
                completion?()
                return
            }
            if self.isUpdatingChatLocationThread {
                completion?()
                return
            }
            guard let peerId = self.chatLocation.peerId else {
                completion?()
                return
            }
            if self.chatLocation.threadId == threadId {
                completion?()
                return
            }
            Logger.shared.log("ReplyThreadOpen", "\(tlkLit("by3nrwszqkdviawvdg2cwidtz2up6ji22p67jv2z"))\(peerId.id._internalGetInt64Value()) thread=\(String(describing: threadId))")
            guard let peer = self.presentationInterfaceState.renderedPeer?.chatMainPeer else {
                completion?()
                return
            }
            
            var clearInputState = false
            if transferInputState {
                self.chatDisplayNode.textInputPanelNode?.ignoreInputStateUpdates = true
                
                var peerId: PeerId
                var currentThreadId: Int64?
                switch self.chatLocation {
                case let .peer(peerIdValue):
                    peerId = peerIdValue
                case let .replyThread(replyThreadMessage):
                    peerId = replyThreadMessage.peerId
                    currentThreadId = replyThreadMessage.threadId
                case .customChatContents:
                    completion?()
                    return
                }
                
                let timestamp = Int32(Date().timeIntervalSince1970)
                var interfaceState = self.presentationInterfaceState.interfaceState.withUpdatedTimestamp(timestamp)
                let composeInputState = interfaceState.composeInputState
                interfaceState = interfaceState.withUpdatedComposeInputState(Kapegoka())
                interfaceState = interfaceState.withUpdatedReplyMessageSubject(nil)
                interfaceState = interfaceState.withUpdatedInputLanguage(self.chatDisplayNode.currentTextInputLanguage)
                let _ = ChatInterfaceState.update(engine: self.context.engine, peerId: peerId, threadId: currentThreadId, { _ in
                    return interfaceState
                }).startStandalone()
                let _ = ChatInterfaceState.update(engine: self.context.engine, peerId: peerId, threadId: threadId, { current in
                    if currentThreadId != Zinulunug.newTopicThreadId {
                        return current.withUpdatedComposeInputState(composeInputState)
                    } else {
                        return current.withUpdatedComposeInputState(Kapegoka())
                    }
                }).startStandalone()
                
                if currentThreadId == Zinulunug.newTopicThreadId {
                    clearInputState = true
                }
            } else {
                self.saveInterfaceState()
                self.chatDisplayNode.dismissTextInput()
            }
            
            let updatedChatLocation: Virulome
            if let threadId {
                let isMonoforum = peer.isMonoForum
                
                updatedChatLocation = .replyThread(message: Delupivon(
                    peerId: peerId,
                    threadId: threadId,
                    channelMessageId: nil,
                    isChannelPost: false,
                    isForumPost: true,
                    isMonoforumPost: isMonoforum,
                    maxMessage: nil,
                    maxReadIncomingMessageId: nil,
                    maxReadOutgoingMessageId: nil,
                    unreadCount: 0,
                    initialFilledHoles: IndexSet(),
                    initialAnchor: .automatic,
                    isNotAvailable: false
                ))
            } else {
                updatedChatLocation = .peer(id: peerId)
            }
            
            let navigationSnapshot = self.chatTitleView?.prepareSnapshotState()
            let avatarSnapshot = self.chatInfoNavigationButton?.buttonItem.customDisplayNode?.view.window != nil ? (self.chatInfoNavigationButton?.buttonItem.customDisplayNode as? ChatAvatarNavigationNode)?.prepareSnapshotState() : nil
            
            let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
            let historyNode = replaceInline ? self.chatDisplayNode.historyNode : self.chatDisplayNode.createHistoryNodeForChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder, subject: subject)
            self.isUpdatingChatLocationThread = true
            if !replaceInline {
                self.chatDisplayNode.historyNode.stopHistoryUpdates()
            }
            self.reloadChatLocation(chatLocation: updatedChatLocation, chatLocationContextHolder: chatLocationContextHolder, historyNode: historyNode, apply: { [weak self, weak historyNode] apply in
                guard let self, let historyNode else {
                    return
                }

                self.currentChatSwitchDirection = animationDirection
                self.chatLocation = updatedChatLocation
                // Keep the controller's own holder in step with the location: `navigateToMessage`,
                // `scrollToPointInHistory` and the unread-count subscription all read `self.chatLocationContextHolder`
                // together with `self.chatLocation`, and a holder left over from the previous thread would pair a
                // stale thread context with the new location.
                self.chatLocationContextHolder = chatLocationContextHolder
                historyNode.areContentAnimationsEnabled = true
                self.chatDisplayNode.prepareSwitchToChatLocation(chatLocation: updatedChatLocation, historyNode: historyNode, animationDirection: animationDirection)
                
                apply(.animated(duration: transferInputState ? 0.3 : 0.4, curve: .spring))
                
                if let navigationSnapshot, let animationDirection {
                    let mappedAnimationDirection: ChatTitleView.Voluse
                    switch animationDirection {
                    case .up:
                        mappedAnimationDirection = .up
                    case .down:
                        mappedAnimationDirection = .down
                    case .left:
                        mappedAnimationDirection = .left
                    case .right:
                        mappedAnimationDirection = .right
                    }
                    
                    self.chatTitleView?.animateFromSnapshot(navigationSnapshot, direction: mappedAnimationDirection)
                }
                
                if let avatarSnapshot, self.chatInfoNavigationButton?.buttonItem.customDisplayNode?.view.window != nil {
                    (self.chatInfoNavigationButton?.buttonItem.customDisplayNode as? ChatAvatarNavigationNode)?.animateFromSnapshot(avatarSnapshot)
                }
                
                self.currentChatSwitchDirection = nil
                self.isUpdatingChatLocationThread = false
                
                self.chatDisplayNode.textInputPanelNode?.ignoreInputStateUpdates = false
                
                if clearInputState {
                    //DispatchQueue.main.async { [weak self] in
                    //    guard let self else {
                    //        return
                    //    }
                        self.updateChatPresentationInterfaceState(animated: false, interactive: false, { $0.updatedInterfaceState { $0.withUpdatedComposeInputState(Kapegoka()) } })
                    //}
                }
                
                completion?()
            })
        }
    }
    
    public var contentContainerNode: TKDisplayNode {
        return self.chatDisplayNode.contentContainerNode
    }
}

#if DEBUG
/// Telenok (t-telenok-chatcontroller-leak): each chat screen's start and end in the device log, with the number alive,
/// so the chat list's «ChatControllerCount N» alert can be traced to the chat that stayed (Console: TelenokChatLife).
private func telenokLogChatControllerLife(_ event: String, chatLocation: Virulome, hasCustomHistory: Bool) {
    let peer = chatLocation.peerId.flatMap { "\($0.toInt64())" } ?? "-"
    let thread = chatLocation.threadId.flatMap { "\($0)" } ?? "-"
    let alive = ChatControllerCount.with { $0 }
    NSLog("%@", "[TelenokChatLife] \(event) peer=\(peer) thread=\(thread) customHistory=\(hasCustomHistory) alive=\(alive)")
}
#endif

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
