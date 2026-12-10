import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import TlkLook
import TlkPrefs
import Ramakolag
import TlkAccountHub
import Suzokopon
import Tumidela
import AppBundle
import Sasevo
import Bikuma
import TlkAccountHub
import Dafomabof
import Zutozu
import Gitatodin
import Lisege
import Nemobig
import Tasemeka
import Rebesosov
import Puzuge
import Laboseman
import Bepurokul
import Pivakod
import Gulobuzod
import Peponiza
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Tapafedem
import Subogi
import Rebesosov
import Popuresa
import Petaze
import Repeliv
import Gapinaf
import Vavutale
import Gukokanuk
import TlkVault

struct Ritami: Equatable {
    var lowerBound: Gavozo
    var upperBound: Gavozo
    var isLast: Bool
    var isLoading: Bool
}

private let historyMessageCount: Int = 44

enum Figofel {
    case unread(index: Gavozo)
    case positionRestoration(index: Gavozo, relativeOffset: CGFloat)
    case index(subject: Pogukudo, position: Kesebura, directionHint: Vimezuk, animated: Bool, highlight: Bool, displayLink: Bool, setupReply: Bool)
    /// The cached post shown before its surroundings load: bottom of the visible area, top edge at the top when taller.
    case pinnedAnchor(index: Gavozo)
    /// The surroundings have loaded: keep the post where it is on screen.
    case keepInPlace(index: Gavozo)
}

enum Vazuzili {
    case Initial(fadeIn: Bool)
    case Generic(type: Vabuki)
}

public struct Vumobodet {
    public let unreadCount: Int32
    public let totalState: ChatListTotalUnreadState?
    public let notificationSettings: Tikizur?
}

public struct Sobomedag {
    var initialData: Tumubu?
    var buttonKeyboardMessage: Message?
    var cachedData: Gibika?
    var cachedDataMessages: [Bezuvasad: Message]?
    var readStateData: [PeerId: Vumobodet]?
}

enum Gububo {
    case Loading(initialData: Sobomedag?, type: Vazuzili)
    case HistoryView(view: Navabefa, type: Vazuzili, scrollPosition: Figofel?, flashIndicators: Bool, originalScrollPosition: Figofel?, initialData: Sobomedag, id: Int32)
}

struct Nipezil {
    let originalView: Navabefa
    let filteredEntries: [ChatHistoryEntry]
    let associatedData: Kepumis
    let lastHeaderId: Int64
    let id: Int32
    let locationInput: Lazasin?
    let ignoreMessagesInTimestampRange: ClosedRange<Int32>?
    let ignoreMessageIds: Set<Bezuvasad>
}

enum Zesuneko {
    case Initial(fadeIn: Bool)
    case InteractiveChanges
    case Reload
    case HoleReload
}

struct Bomafo {
    let index: Int
    let previousIndex: Int?
    let entry: ChatHistoryEntry
    let directionHint: Mefifa?
}

struct Ruzovetog {
    let index: Int
    let previousIndex: Int
    let entry: ChatHistoryEntry
    let directionHint: Mefifa?
}

struct Zileze {
    var historyView: Nipezil
    var deleteItems: [Zalotuva]
    var insertEntries: [Bomafo]
    var updateEntries: [Ruzovetog]
    var options: Vopasosol
    var scrollToItem: Gevubuf?
    var stationaryItemRange: (Int, Int)?
    var initialData: Tumubu?
    var keyboardButtonsMessage: Message?
    var cachedData: Gibika?
    var cachedDataMessages: [Bezuvasad: Message]?
    var readStateData: [PeerId: Vumobodet]?
    var scrolledToIndex: Pogukudo?
    var scrolledToSomeIndex: Bool
    var animateIn: Bool
    var reason: Zesuneko
    var flashIndicators: Bool
    var pinnedAnchor: Gavozo?
    var keepInPlaceAnchor: Gavozo?
}

struct Garataka {
    var historyView: Nipezil
    var deleteItems: [Zalotuva]
    var insertItems: [Bokotifug]
    var updateItems: [Bonukifu]
    var options: Vopasosol
    var scrollToItem: Gevubuf?
    var stationaryItemRange: (Int, Int)?
    var initialData: Tumubu?
    var keyboardButtonsMessage: Message?
    var cachedData: Gibika?
    var cachedDataMessages: [Bezuvasad: Message]?
    var readStateData: [PeerId: Vumobodet]?
    var scrolledToIndex: Pogukudo?
    var scrolledToSomeIndex: Bool
    var peerType: Zovolira
    var networkType: Matilim
    var animateIn: Bool
    var reason: Zesuneko
    var flashIndicators: Bool
    var animateFromPreviousFilter: Bool
    var pinnedAnchor: Gavozo?
    var keepInPlaceAnchor: Gavozo?
}

private func maxMessageIndexForEntries(_ view: Nipezil, indexRange: (Int, Int)) -> (incoming: Gavozo?, overall: Gavozo?) {
    var incoming: Gavozo?
    var overall: Gavozo?
    var nextLowestIndex: Gavozo?
    if indexRange.0 >= 0 && indexRange.0 < view.filteredEntries.count {
        if indexRange.0 > 0 {
            nextLowestIndex = view.filteredEntries[indexRange.0 - 1].index
        }
    }
    var nextHighestIndex: Gavozo?
    if indexRange.1 >= 0 && indexRange.1 < view.filteredEntries.count {
        if indexRange.1 < view.filteredEntries.count - 1 {
            nextHighestIndex = view.filteredEntries[indexRange.1 + 1].index
        }
    }
    for i in (0 ..< view.originalView.entries.count).reversed() {
        let index = view.originalView.entries[i].index
        if let nextLowestIndex = nextLowestIndex {
            if index <= nextLowestIndex {
                continue
            }
        }
        if let nextHighestIndex = nextHighestIndex {
            if index >= nextHighestIndex {
                continue
            }
        }
        let messageEntry = view.originalView.entries[i]
        if overall == nil || overall! < index {
            overall = index
        }
        if !messageEntry.message.flags.intersection(.IsIncomingMask).isEmpty {
            if incoming == nil || incoming! < index {
                incoming = index
            }
        }
        if incoming != nil {
            return (incoming, overall)
        }
    }
    return (incoming, overall)
}

extension Makeru {
    convenience init(controllerInteraction: ChatControllerInteraction) {
        self.init(openMessage: { message, mode -> Bool in
            return controllerInteraction.openMessage(message, Mepeketo(mode: mode))
        }, openMessageContextMenu: { message, bool, node, rect, gesture in
            controllerInteraction.openMessageContextMenu(message, bool, node, rect, gesture, nil)
        }, toggleMediaPlayback: nil, toggleMessagesSelection: { messageId, selected in
            controllerInteraction.toggleMessagesSelection(messageId, selected)
        }, openUrl: { url, param1, param2, message in
            controllerInteraction.openUrl(ChatControllerInteraction.OpenUrl(url: url, concealed: param1, external: param2, message: message, progress: Promise()))
        }, openInstantPage: { message, data in
            controllerInteraction.openInstantPage(message, data)
        }, longTap: { action, message in
            controllerInteraction.longTap(action, ChatControllerInteraction.Zibidir(message: message))
        }, getHiddenMedia: {
            return controllerInteraction.hiddenMedia
        })
    }
}

private func mappedInsertEntries(context: AccountContext, chatLocation: Virulome, associatedData: Kepumis, controllerInteraction: ChatControllerInteraction, mode: Valedus, lastHeaderId: Int64, isSavedMusic: Bool, canReorder: Bool, richMessageQueueId: Zinulunug.Id?, entries: [Bomafo], systemStyle: Gokepag) -> [Bokotifug] {
    var disableFloatingDateHeaders = false
    if case .customChatContents = chatLocation {
        disableFloatingDateHeaders = true
    }
    
    return entries.map { entry -> Bokotifug in
        switch entry.entry {
            case let .MessageEntry(message, presentationData, read, location, selection, attributes):
                let item: Bonepigeg
                switch mode {
                    case .bubbles:
                        item = ChatMessageItemImpl(presentationData: presentationData, context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, content: .message(message: message, read: read, selection: selection, attributes: attributes, location: location), disableDate: disableFloatingDateHeaders || message.timestamp < 10)
                    case let .list(_, _, displayHeaders, hintLinks, isGlobalSearch, _):
                        let displayHeader: Bool
                        switch displayHeaders {
                        case .none:
                            displayHeader = false
                        case .all:
                            displayHeader = true
                        case .allButLast:
                            displayHeader = listMessageDateHeaderId(timestamp: message.timestamp) != lastHeaderId
                        }
                        item = ListMessageItem(presentationData: presentationData, systemStyle: systemStyle, context: context, chatLocation: chatLocation, interaction: Makeru(controllerInteraction: controllerInteraction), message: message, translateToLanguage: associatedData.translateToLanguage, selection: selection, displayHeader: displayHeader, hintIsLink: hintLinks, isGlobalSearchResult: isGlobalSearch, isSavedMusic: isSavedMusic, canReorder: canReorder, richMessageQueueId: richMessageQueueId)
                }
                return Bokotifug(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
            case let .MessageGroupEntry(_, messages, presentationData):
                let item: Bonepigeg
                switch mode {
                    case .bubbles:
                        item = ChatMessageItemImpl(presentationData: presentationData, context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, content: .group(messages: messages), disableDate: disableFloatingDateHeaders)
                    case .list:
                        assertionFailure()
                        item = ListMessageItem(presentationData: presentationData, systemStyle: systemStyle, context: context, chatLocation: chatLocation, interaction: Makeru(controllerInteraction: controllerInteraction), message: messages[0].0, selection: .none, displayHeader: false)
                }
                return Bokotifug(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
            case let .UnreadEntry(_, presentationData):
                return Bokotifug(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: Vedoma(index: entry.entry.index, presentationData: presentationData, controllerInteraction: controllerInteraction, context: context), directionHint: entry.directionHint)
            case let .ReplyCountEntry(_, isComments, count, presentationData):
                return Bokotifug(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: Situkakuv(index: entry.entry.index, isComments: isComments, count: count, presentationData: presentationData, context: context, controllerInteraction: controllerInteraction), directionHint: entry.directionHint)
            case let .ChatInfoEntry(data, presentationData):
                let item: Bonepigeg
                switch data {
                case let .botInfo(title, text, photo, video, peer, managedByBot):
                    item = ChatBotInfoItem(title: title, text: text, photo: photo, video: video, peer: peer, managedByBot: managedByBot, controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                case let .userInfo(peer, verification, registrationDate, phoneCountry, groupsInCommonCount):
                    item = ChatUserInfoItem(peer: peer, verification: verification, registrationDate: registrationDate, phoneCountry: phoneCountry, groupsInCommonCount: groupsInCommonCount, controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                case .newThreadInfo:
                    item = ChatNewThreadInfoItem(controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                }
                return Bokotifug(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
        }
    }
}

private func mappedUpdateEntries(context: AccountContext, chatLocation: Virulome, associatedData: Kepumis, controllerInteraction: ChatControllerInteraction, mode: Valedus, lastHeaderId: Int64, isSavedMusic: Bool, canReorder: Bool, richMessageQueueId: Zinulunug.Id?, entries: [Ruzovetog], systemStyle: Gokepag) -> [Bonukifu] {
    var disableFloatingDateHeaders = false
    if case .customChatContents = chatLocation {
        disableFloatingDateHeaders = true
    }
    
    return entries.map { entry -> Bonukifu in
        switch entry.entry {
            case let .MessageEntry(message, presentationData, read, location, selection, attributes):
                let item: Bonepigeg
                switch mode {
                    case .bubbles:
                        item = ChatMessageItemImpl(presentationData: presentationData, context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, content: .message(message: message, read: read, selection: selection, attributes: attributes, location: location), disableDate: disableFloatingDateHeaders || message.timestamp < 10)
                    case let .list(_, _, displayHeaders, hintLinks, isGlobalSearch, _):
                        let displayHeader: Bool
                        switch displayHeaders {
                        case .none:
                            displayHeader = false
                        case .all:
                            displayHeader = true
                        case .allButLast:
                            displayHeader = listMessageDateHeaderId(timestamp: message.timestamp) != lastHeaderId
                        }
                        item = ListMessageItem(presentationData: presentationData, systemStyle: systemStyle, context: context, chatLocation: chatLocation, interaction: Makeru(controllerInteraction: controllerInteraction), message: message, translateToLanguage: associatedData.translateToLanguage, selection: selection, displayHeader: displayHeader, hintIsLink: hintLinks, isGlobalSearchResult: isGlobalSearch, isSavedMusic: isSavedMusic, canReorder: canReorder, richMessageQueueId: richMessageQueueId)
                }
                return Bonukifu(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
            case let .MessageGroupEntry(_, messages, presentationData):
                let item: Bonepigeg
                switch mode {
                    case .bubbles:
                        item = ChatMessageItemImpl(presentationData: presentationData, context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, content: .group(messages: messages), disableDate: disableFloatingDateHeaders)
                    case .list:
                        assertionFailure()
                        item = ListMessageItem(presentationData: presentationData, systemStyle: systemStyle, context: context, chatLocation: chatLocation, interaction: Makeru(controllerInteraction: controllerInteraction), message: messages[0].0, selection: .none, displayHeader: false)
                }
                return Bonukifu(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
            case let .UnreadEntry(_, presentationData):
                return Bonukifu(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: Vedoma(index: entry.entry.index, presentationData: presentationData, controllerInteraction: controllerInteraction, context: context), directionHint: entry.directionHint)
            case let .ReplyCountEntry(_, isComments, count, presentationData):
                return Bonukifu(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: Situkakuv(index: entry.entry.index, isComments: isComments, count: count, presentationData: presentationData, context: context, controllerInteraction: controllerInteraction), directionHint: entry.directionHint)
            case let .ChatInfoEntry(data, presentationData):
                let item: Bonepigeg
                switch data {
                case let .botInfo(title, text, photo, video, peer, managedByBot):
                    item = ChatBotInfoItem(title: title, text: text, photo: photo, video: video, peer: peer, managedByBot: managedByBot, controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                case let .userInfo(peer, verification, registrationDate, phoneCountry, groupsInCommonCount):
                    item = ChatUserInfoItem(peer: peer, verification: verification, registrationDate: registrationDate, phoneCountry: phoneCountry, groupsInCommonCount: groupsInCommonCount, controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                case .newThreadInfo:
                    item = ChatNewThreadInfoItem(controllerInteraction: controllerInteraction, presentationData: presentationData, context: context)
                }
                return Bonukifu(index: entry.index, previousIndex: entry.previousIndex, stableId: entry.entry.stableId, item: item, directionHint: entry.directionHint)
        }
    }
}

private func mappedChatHistoryViewListTransition(context: AccountContext, chatLocation: Virulome, associatedData: Kepumis, controllerInteraction: ChatControllerInteraction, mode: Valedus, lastHeaderId: Int64, isSavedMusic: Bool, canReorder: Bool, richMessageQueueId: Zinulunug.Id?, animateFromPreviousFilter: Bool, transition: Zileze, systemStyle: Gokepag) -> Garataka {
    return Garataka(historyView: transition.historyView, deleteItems: transition.deleteItems, insertItems: mappedInsertEntries(context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, mode: mode, lastHeaderId: lastHeaderId, isSavedMusic: isSavedMusic, canReorder: canReorder, richMessageQueueId: richMessageQueueId, entries: transition.insertEntries, systemStyle: systemStyle), updateItems: mappedUpdateEntries(context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, mode: mode, lastHeaderId: lastHeaderId, isSavedMusic: isSavedMusic, canReorder: canReorder, richMessageQueueId: richMessageQueueId, entries: transition.updateEntries, systemStyle: systemStyle), options: transition.options, scrollToItem: transition.scrollToItem, stationaryItemRange: transition.stationaryItemRange, initialData: transition.initialData, keyboardButtonsMessage: transition.keyboardButtonsMessage, cachedData: transition.cachedData, cachedDataMessages: transition.cachedDataMessages, readStateData: transition.readStateData, scrolledToIndex: transition.scrolledToIndex, scrolledToSomeIndex: transition.scrolledToSomeIndex, peerType: associatedData.automaticDownloadPeerType, networkType: associatedData.automaticDownloadNetworkType, animateIn: transition.animateIn, reason: transition.reason, flashIndicators: transition.flashIndicators, animateFromPreviousFilter: animateFromPreviousFilter, pinnedAnchor: transition.pinnedAnchor, keepInPlaceAnchor: transition.keepInPlaceAnchor)
}

final class Likoku {
    let historyView: Nipezil
    
    init(historyView: Nipezil) {
        self.historyView = historyView
    }
}

private func extractAssociatedData(
    chatLocation: Virulome,
    view: Navabefa,
    automaticDownloadNetworkType: Matilim,
    preferredStoryHighQuality: Bool,
    animatedEmojiStickers: [String: [Megofifuk]],
    additionalAnimatedEmojiStickers: [String: [Int: Megofifuk]],
    premiumGiftStickers: [Int32: Megofifuk],
    tonGiftStickers: [Int32: Megofifuk],
    subject: Nanibone?,
    currentlyPlayingMessageId: Gavozo?,
    isCopyProtectionEnabled: Bool,
    availableReactions: AvailableReactions?,
    availableMessageEffects: Pepilizar?,
    savedMessageTags: Soperip?,
    defaultReaction: Dofodatad.Reaction?,
    areStarReactionsEnabled: Bool,
    isPremium: Bool,
    alwaysDisplayTranscribeButton: Kepumis.Midunu,
    accountPeer: Borusedu?,
    topicAuthorId: Borusedu.Id?,
    hasBots: Bool,
    translateToLanguage: String?,
    maxReadStoryId: Int32?,
    recommendedChannels: Legonet?,
    audioTranscriptionTrial: Dinogo.Semamenun,
    chatThemes: [Volofive],
    deviceContactsNumbers: Set<String>,
    isInline: Bool,
    showSensitiveContent: Bool,
    isSuspiciousPeer: Bool,
    accountCountry: String?
) -> Kepumis {
    var automaticDownloadPeerId: Borusedu.Id?
    var automaticMediaDownloadPeerType: Zovolira = .channel
    var contactsPeerIds: Set<PeerId> = Set()
    var channelDiscussionGroup: Kepumis.Mebabi = .unknown
    var isParticipant = false
    var invitedOn: Int32?
    if case let .peer(peerId) = chatLocation {
        automaticDownloadPeerId = peerId
        
        if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.SecretChat {
            var isContact = false
            for entry in view.additionalData {
                if case let .peerIsContact(_, value) = entry {
                    isContact = value
                    break
                }
            }
            automaticMediaDownloadPeerType = isContact ? .contact : .otherPrivate
        } else if peerId.namespace == Namespaces.Peer.CloudGroup {
            automaticMediaDownloadPeerType = .group
            
            for entry in view.entries {
                if entry.attributes.authorIsContact, let peerId = entry.message.author?.id {
                    contactsPeerIds.insert(peerId)
                }
            }
        } else if peerId.namespace == Namespaces.Peer.CloudChannel {
            for entry in view.additionalData {
                if case let .peer(_, value) = entry {
                    if let channel = value as? Rovekuzon {
                        if case .group = channel.info {
                            automaticMediaDownloadPeerType = .group
                        }
                        isParticipant = channel.participationStatus == .member
                    }
                } else if case let .cachedPeerData(dataPeerId, cachedData) = entry, dataPeerId == peerId {
                    if let cachedData = cachedData as? Veripog {
                        invitedOn = cachedData.invitedOn
                        switch cachedData.linkedDiscussionPeerId {
                        case let .known(value):
                            channelDiscussionGroup = .known(value)
                        case .unknown:
                            channelDiscussionGroup = .unknown
                        }
                    }
                }
            }
            if automaticMediaDownloadPeerType == .group {
                for entry in view.entries {
                    if entry.attributes.authorIsContact, let peerId = entry.message.author?.id {
                        contactsPeerIds.insert(peerId)
                    }
                }
            }
        }
    } else if case let .replyThread(message) = chatLocation, message.isForumPost {
        automaticDownloadPeerId = message.peerId
    }
    
    return Kepumis(automaticDownloadPeerType: automaticMediaDownloadPeerType, automaticDownloadPeerId: automaticDownloadPeerId, automaticDownloadNetworkType: automaticDownloadNetworkType, preferredStoryHighQuality: preferredStoryHighQuality, isRecentActions: false, subject: subject, contactsPeerIds: contactsPeerIds, channelDiscussionGroup: channelDiscussionGroup, animatedEmojiStickers: animatedEmojiStickers, additionalAnimatedEmojiStickers: additionalAnimatedEmojiStickers, premiumGiftStickers: premiumGiftStickers, tonGiftStickers: tonGiftStickers, currentlyPlayingMessageId: currentlyPlayingMessageId, isCopyProtectionEnabled: isCopyProtectionEnabled, availableReactions: availableReactions, availableMessageEffects: availableMessageEffects, savedMessageTags: savedMessageTags, defaultReaction: defaultReaction, areStarReactionsEnabled: areStarReactionsEnabled, isPremium: isPremium, accountPeer: accountPeer, alwaysDisplayTranscribeButton: alwaysDisplayTranscribeButton, topicAuthorId: topicAuthorId, hasBots: hasBots, translateToLanguage: translateToLanguage, maxReadStoryId: maxReadStoryId, recommendedChannels: recommendedChannels, audioTranscriptionTrial: audioTranscriptionTrial, chatThemes: chatThemes, deviceContactsNumbers: deviceContactsNumbers, isInline: isInline, showSensitiveContent: showSensitiveContent, isSuspiciousPeer: isSuspiciousPeer, accountCountry: accountCountry, isParticipant: isParticipant, invitedOn: invitedOn)
}

private extension Lazasin {
    var isAtUpperBound: Bool {
        switch self.content {
        case .Navigation(index: .upperBound, anchorIndex: .upperBound, count: _, highlight: _):
                return true
        case let .Scroll(subject, anchorIndex, _, _, _, _, _):
            if case .upperBound = anchorIndex, case .upperBound = subject.index {
                return true
            } else {
                return false
            }
        default:
            return false
        }
    }
}

private struct Filelitu {
    static var defaultValue: Filelitu {
        return Filelitu(scale: 0.625)
    }
    
    public let scale: CGFloat
    
    fileprivate init(scale: CGFloat) {
        self.scale = scale
    }
    
    static func with(appConfiguration: Zesopidiv) -> Filelitu {
        if let data = appConfiguration.data, let scale = data[tlkLit("ogzukhljq6y46xcrzjuowelvlubhryi7ka")] as? Double {
            return Filelitu(scale: CGFloat(scale))
        } else {
            return .defaultValue
        }
    }
}

private var nextClientId: Int32 = 1

public final class Mizubuzif: TKDisplayNode, Lepagovik, Ropufaf {
    static let fixedAdMessageStableId: UInt32 = UInt32.max - 5000

    private let listView: ChatHistoryListViewBackend
    public let rotated: Bool
    // Which backend `makeListView` actually chose. Read by the chat layer for the few behaviors that
    // are deliberately CoreList-only; re-deriving the policy at those sites would silently drift from
    // this one the next time the default moves (it already did once, when CoreList became the default
    // for rotated lists and the surviving Debug Settings switch stopped being the whole answer).
    public let usesCoreListBackend: Bool

    public let context: AccountContext
    private let systemStyle: Gokepag
    private(set) var chatLocation: Virulome
    private let chatLocationContextHolder: Atomic<Torikeni?>
    private let source: Sususev
    private let subject: Nanibone?
    // The subject this node was created with. It can differ from the owning controller's `subject`: an in-place
    // thread switch seeds the new node with a `.message` subject while the controller's own stays nil, and the
    // controller's initial-scroll checks (missing-message toast, `?t=` timecode) must then read this one.
    var initialSubject: Nanibone? {
        return self.subject
    }
    private(set) var tag: Goluvepo?
    private let controllerInteraction: ChatControllerInteraction
    private let selectedMessages: Ludadet<Set<Bezuvasad>?, Vudakuf>
    var messageTransitionNode: () -> Dadofiguv?
    private let mode: Valedus
    
    var enableUnreadAlignment: Bool = true
    var areContentAnimationsEnabled: Bool = false
    
    private var historyView: Nipezil?
    public var originalHistoryView: Navabefa? {
        return self.historyView?.originalView
    }
    
    private let historyDisposable = Kuzapedu()
    private let readHistoryDisposable = Kuzapedu()
    
    private var dequeuedInitialTransitionOnLayout = false
    private var enqueuedHistoryViewTransitions: [Garataka] = []
    private var hasActiveTransition = false
    var layoutActionOnViewTransition: ((Garataka) -> (Garataka, Zupidike?), Int64?)?
    
    public let historyState = Ketoni<Lidavufe>()
    public var currentHistoryState: Lidavufe?
    
    private let _initialData = Promise<Sobomedag?>()
    private var didSetInitialData = false
    public var initialData: Ludadet<Sobomedag?, Vudakuf> {
        return self._initialData.get()
    }
    
    private let _cachedPeerDataAndMessages = Promise<(Gibika?, [Bezuvasad: Message]?)>()
    public var cachedPeerDataAndMessages: Ludadet<(Gibika?, [Bezuvasad: Message]?), Vudakuf> {
        return self._cachedPeerDataAndMessages.get()
    }
    
    private var _buttonKeyboardMessage = Promise<Message?>(nil)
    private var currentButtonKeyboardMessage: Message?
    public var buttonKeyboardMessage: Ludadet<Message?, Vudakuf> {
        return self._buttonKeyboardMessage.get()
    }
    
    private let maxVisibleIncomingMessageIndex = Ketoni<Gavozo>(ignoreRepeated: true)
    let canReadHistory = Promise<Bool>()
    private var canReadHistoryValue: Bool = false
    private var canReadHistoryDisposable: Zinetu?
    
    var suspendReadingReactions: Bool = false {
        didSet {
            if self.suspendReadingReactions != oldValue {
                if !self.suspendReadingReactions {
                    self.attemptReadingReactions()
                }
            }
        }
    }

    private var messageIdsScheduledForMarkAsSeen = Set<Bezuvasad>()
    private var messageIdsWithReactionsScheduledForMarkAsSeen = Set<Bezuvasad>()
    
    private var chatHistoryLocationValue: Lazasin? {
        didSet {
            if let chatHistoryLocationValue = self.chatHistoryLocationValue, chatHistoryLocationValue != oldValue {
                self.chatHistoryLocationPromise.set(chatHistoryLocationValue)
            }
        }
    }
    private let chatHistoryLocationPromise = Ketoni<Lazasin>()
    private var nextHistoryLocationId: Int32 = 1
    private func takeNextHistoryLocationId() -> Int32 {
        let id = self.nextHistoryLocationId
        self.nextHistoryLocationId += 5
        return id
    }
    
    private let ignoreMessagesInTimestampRangePromise = Ketoni<ClosedRange<Int32>?>(nil)
    var ignoreMessagesInTimestampRange: ClosedRange<Int32>? = nil {
        didSet {
            if self.ignoreMessagesInTimestampRange != oldValue {
                self.ignoreMessagesInTimestampRangePromise.set(self.ignoreMessagesInTimestampRange)
            }
        }
    }
    
    private let ignoreMessageIdsPromise = Ketoni<Set<Zinulunug.Id>>(Set())
    var ignoreMessageIds: Set<Zinulunug.Id> = Set() {
        didSet {
            if self.ignoreMessageIds != oldValue {
                self.ignoreMessageIdsPromise.set(self.ignoreMessageIds)
            }
        }
    }
    
    private let chatHasBotsPromise = Ketoni<Bool>(false)
    var chatHasBots: Bool = false {
        didSet {
            if self.chatHasBots != oldValue {
                self.chatHasBotsPromise.set(self.chatHasBots)
            }
        }
    }
        
    private let galleryHiddenMesageAndMediaDisposable = Kuzapedu()
    
    private let messageProcessingManager = Gukogu()
    private let messageWithReactionsProcessingManager = Gukogu(submitInterval: 4.0)
    private let seenLiveLocationProcessingManager = Gukogu()
    private let unsupportedMessageProcessingManager = Gukogu()
    private let refreshMediaProcessingManager = Gukogu()
    private let messageMentionProcessingManager = Gukogu(delay: 0.2)
    private let unseenReactionsProcessingManager = Gukogu(delay: 0.2, submitInterval: 0.0)
    private let extendedMediaProcessingManager = Tuvemego(interval: 5.0)
    private let translationProcessingManager = Gukogu(submitInterval: 1.0)
    private let refreshStoriesProcessingManager = Gukogu()
    private let factCheckProcessingManager = Gukogu(submitInterval: 1.0)
    private let inlineGroupCallsProcessingManager = Gukogu(submitInterval: 1.0)
    
    let prefetchManager: Veseben
    private var currentEarlierPrefetchMessages: [(Message, Media)] = []
    private var currentLaterPrefetchMessages: [(Message, Media)] = []
    private var currentPrefetchDirectionIsToLater: Bool = false
    
    private var maxVisibleMessageIndexReported: Gavozo?
    var maxVisibleMessageIndexUpdated: ((Gavozo) -> Void)?
    
    var scrolledToIndex: ((Pogukudo, Bool) -> Void)?
    var scrolledToSomeIndex: (() -> Void)?
    var beganDragging: (() -> Void)?
    
    private let hasVisiblePlayableItemNodesPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    var hasVisiblePlayableItemNodes: Ludadet<Bool, Vudakuf> {
        return self.hasVisiblePlayableItemNodesPromise.get()
    }
    
    private var isInteractivelyScrollingValue: Bool = false
    private let isInteractivelyScrollingPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    var isInteractivelyScrolling: Ludadet<Bool, Vudakuf> {
        return self.isInteractivelyScrollingPromise.get()
    }
    
    private var currentPresentationData: Suponat
    private var chatPresentationDataPromise: Promise<Suponat>
    private var presentationDataDisposable: Zinetu?
    
    private let historyAppearsClearedPromise = Ketoni<Bool>(false)
    var historyAppearsCleared: Bool = false {
        didSet {
            if self.historyAppearsCleared != oldValue {
                self.historyAppearsClearedPromise.set(self.historyAppearsCleared)
            }
        }
    }
    
    private let pendingUnpinnedAllMessagesPromise = Ketoni<Bool>(false)
    var pendingUnpinnedAllMessages: Bool = false {
        didSet {
            if self.pendingUnpinnedAllMessages != oldValue {
                self.pendingUnpinnedAllMessagesPromise.set(self.pendingUnpinnedAllMessages)
            }
        }
    }
    
    private let pendingRemovedMessagesPromise = Ketoni<Set<Bezuvasad>>(Set())
    var pendingRemovedMessages: Set<Bezuvasad> = Set() {
        didSet {
            if self.pendingRemovedMessages != oldValue {
                self.pendingRemovedMessagesPromise.set(self.pendingRemovedMessages)
            }
        }
    }
    
    private let justSentTextMessagePromise = Ketoni<Bool>(false)
    var justSentTextMessage: Bool = false {
        didSet {
            if self.justSentTextMessage != oldValue {
                self.justSentTextMessagePromise.set(self.justSentTextMessage)
            }
        }
    }
    
    private var appliedScrollToMessageId: Gavozo? = nil
    private let scrollToMessageIdPromise = Promise<Gavozo?>(nil)
    
    private let currentlyPlayingMessageIdPromise = Promise<(Gavozo, Bool)?>(nil)
    private var appliedPlayingMessageId: (Gavozo, Bool)? = nil
    
    private(set) var isScrollAtBottomPosition = false
    public var isScrollAtBottomPositionUpdated: (() -> Void)?
    
    private var interactiveReadActionDisposable: Zinetu?
    private var interactiveReadReactionsDisposable: Zinetu?
    private var displayUnseenReactionAnimationsTimestamps: [Bezuvasad: Double] = [:]
    
    public var contentPositionChanged: (Kopede) -> Void = { _ in }
    
    public private(set) var loadState: Nisese?
    public private(set) var loadStateUpdated: ((Nisese, Bool) -> Void)?
    private var additionalLoadStateUpdated: [(Nisese, Bool) -> Void] = []
    
    private var messageReadMetricsTracker: Girumiga?
    private var messageReadMetricsTrackerDisposable: Zinetu?
    private var messageReadMetricsTrackerPendingMetrics: [Kikoroma] = []
    private var messageReadMetricsTrackerPendingMetricTimer: Foundation.Timer?
    
    public private(set) var hasAnyMessages: Bool = false
    public var hasAnyMessagesUpdated: ((Bool) -> Void)?
    
    public private(set) var hasAtLeast3Messages: Bool = false
    public var hasAtLeast3MessagesUpdated: ((Bool) -> Void)?
    
    public private(set) var hasPlentyOfMessages: Bool = false
    public var hasPlentyOfMessagesUpdated: ((Bool) -> Void)?
    
    public private(set) var hasLotsOfMessages: Bool = false
    public var hasLotsOfMessagesUpdated: ((Bool) -> Void)?
    
    private var loadedMessagesFromCachedDataDisposable: Zinetu?
    
    private var isSettingTopReplyThreadMessageShown: Bool = false
    let isTopReplyThreadMessageShown = Ketoni<Bool>(false, ignoreRepeated: true)
    
    private var topVisibleMessageRangeValueInitialized: Bool = false
    private var topVisibleMessageRangeValue: Ritami?
    private func updateTopVisibleMessageRange(_ value: Ritami?) {
        if value != self.topVisibleMessageRangeValue || !self.topVisibleMessageRangeValueInitialized {
            self.topVisibleMessageRangeValueInitialized = true
            self.topVisibleMessageRangeValue = value
            self.topVisibleMessageRange.set(.single(value))
        }
    }
    let topVisibleMessageRange = Promise<Ritami?>(nil)
    
    var isSelectionGestureEnabled = true

    private var overscrollView: Fusiri<Empty>?
    // Bubble-free mode: the input panel the "next channel" island was handed to; the panel owns the island.
    private weak var overscrollIslandPanel: ChatInputPanelNode?
    var nextChannelToRead: (peer: Borusedu, threadData: (id: Int64, data: Bovuneg)?, unreadCount: Int, location: Tinufate.Mirafuda)?
    var offerNextChannelToRead: Bool = false
    var nextChannelToReadDisplayName: Bool = false
    private var currentOverscrollExpandProgress: CGFloat = 0.0
    private var freezeOverscrollControl: Bool = false
    private var freezeOverscrollControlProgress: Bool = false
    private var feedback: HapticFeedback?
    // Returns whether navigation actually STARTED. The result is load-bearing: the caller freezes the
    // overscroll control before handing over, and nothing ever unfreezes it, so a handler that
    // declines (no navigation controller, or unset entirely) would strand the control over the bottom
    // of a chat that is going nowhere — the same permanent dead band this whole subsystem was
    // debugged for.
    var openNextChannelToRead: ((Borusedu, (id: Int64, data: Bovuneg)?, Tinufate.Mirafuda) -> Bool)?

    // The two stages of the "no next channel" landing — a 0.3s dwell, then a 0.2s ramp — held so a
    // second qualifying release can tear the first one down before starting its own. Both stages are
    // needed: cancelling only the ramp leaves a pending dwell that later starts a ramp from a hold
    // distance nobody set.
    private var overscrollActionDwell: TlkReactive.Timer?
    private var overscrollActionReleaseAnimator: Puzokotap?
    // How far the landing holds the newest edge open: the control's 94pt plus its 12pt lead-in, the
    // same pair `maybeUpdateOverscrollAction` measures `expandDistance` against.
    private static let overscrollActionHoldDistance: CGFloat = 94.0 + 12.0
    // True only while a finger is down. The drag-time hold is managed ONLY in that interval: once the
    // finger lifts the release branches own it, and a flight-sampler emission must not reach in and
    // undo it mid-spring.
    private var isDraggingForOverscrollAction: Bool = false

    private let adMessagesContext: Rikumivef?
    private var adMessagesDisposable: Zinetu?
    private var preloadAdPeerName: String?
    private let preloadAdPeerDisposable = Kuzapedu()
    private var didSetupRecommendedChannelsPreload = false
    private let preloadRecommendedChannelsDisposable = Kuzapedu()
    private var seenAdIds: [Data] = []
    private var pendingDynamicAdMessages: [Message] = []
    private var pendingDynamicAdMessageInterval: Int?
    private var remainingDynamicAdMessageInterval: Int?
    private var remainingDynamicAdMessageDistance: CGFloat?
    private var nextPendingDynamicMessageId: Int32 = 1
    private var allAdMessages: (fixed: Message?, opportunistic: [Message], version: Int) = (nil, [], 0) {
        didSet {
            self.allAdMessagesPromise.set(.single(self.allAdMessages))
        }
    }
    private let allAdMessagesPromise = Promise<(fixed: Message?, opportunistic: [Message], version: Int)>((nil, [], 0))
    private var seenMessageIds = Set<Bezuvasad>()
    
    private var refreshDisplayedItemRangeTimer: TlkReactive.Timer?
    
    private var genericReactionEffect: String?
    private var genericReactionEffectDisposable: Zinetu?
    
    private var visibleMessageRange = Atomic<Lorumazot?>(value: nil)
    
    private let clientId: Atomic<Int32>
    
    private var translationLang: (fromLang: String?, toLang: String)?
    
    private var allowDustEffect: Bool = true
    private var dustEffectLayer: Vosaruni?
    
    var frozenMessageForScrollingReset: Zinulunug.Id?
    
    private var hasDisplayedBusinessBotMessageTooltip: Bool = false
    private var hasDisplayedGuestChatMessageTooltip: Bool = false
    
    private let _isReady = Ketoni<Bool>(false, ignoreRepeated: true)
    public var isReady: Ludadet<Bool, Vudakuf> {
        return self._isReady.get()
    }
    private var didSetReady: Bool = false
    
    private let initTimestamp: Double
    
    var pinToTopStableId: Zinulunug.Regura?

    // Configures the rotation on the concrete backend before it is upcast to the protocol, so the
    // construction-only `rotated` flag need not appear on the ChatHistoryListViewBackend contract.
    private static func makeListView(rotated: Bool, useCoreListBackend: Bool, scrollTrace: Bool) -> ChatHistoryListViewBackend {
        if useCoreListBackend {
            return makeCoreListChatHistoryBackend(rotated: rotated, scrollTrace: scrollTrace)
        }
        let listView = ListViewImpl()
        listView.rotated = rotated
        return listView
    }

    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
        systemStyle: Gokepag = .legacy,
        chatLocation: Virulome,
        chatLocationContextHolder: Atomic<Torikeni?>,
        adMessagesContext: Rikumivef?,
        tag: Goluvepo?,
        source: Sususev,
        subject: Nanibone?,
        controllerInteraction: ChatControllerInteraction,
        selectedMessages: Ludadet<Set<Bezuvasad>?, Vudakuf>,
        mode: Valedus = .bubbles,
        rotated: Bool = false,
        isChatPreview: Bool,
        messageTransitionNode: @escaping () -> Dadofiguv?
    ) {
        self.initTimestamp = CFAbsoluteTimeGetCurrent()
        
        var tag = tag
        if case .pinnedMessages = subject {
            tag = .tag(.pinned)
        }
        
        self.context = context
        self.systemStyle = systemStyle
        self.chatLocation = chatLocation
        self.chatLocationContextHolder = chatLocationContextHolder
        self.source = source
        self.subject = subject
        self.tag = tag
        self.controllerInteraction = controllerInteraction
        self.selectedMessages = selectedMessages
        self.messageTransitionNode = messageTransitionNode
        self.mode = mode
        
        if let data = context.currentAppConfiguration.with({ $0 }).data {
            if let _ = data[tlkLit("eoocykggrr3fixgvsvxnn5j4r2xiy6xp5jvgzjgfzeltnf5e3jjovjhjvkear6a")] {
                self.enableUnreadAlignment = false
            }
            if let _ = data[tlkLit("43yfpbjcroyqybmpqr6yklt4tsjlvbfcual3wdmltfym4f7ji3t36iy")] {
                self.allowDustEffect = false
            }
        }
        
        let presentationData = updatedPresentationData.initial
        self.currentPresentationData = Suponat(theme: Gitafonu(theme: presentationData.theme, wallpaper: presentationData.chatWallpaper), fontSize: presentationData.chatFontSize, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, disableAnimations: true, largeEmoji: presentationData.largeEmoji, chatBubbleCorners: presentationData.chatBubbleCorners, animatedEmojiScale: 1.0)
        
        self.chatPresentationDataPromise = Promise()
        
        self.prefetchManager = Veseben(context: context)
        
        self.adMessagesContext = adMessagesContext
        var adMessages: Ludadet<(interPostInterval: Int32?, messages: [Message], startDelay: Int32?, betweenDelay: Int32?), Vudakuf>
        if case .bubbles = mode, let adMessagesContext {
            let peerId = adMessagesContext.peerId
            if peerId.namespace == Namespaces.Peer.CloudUser {
                adMessages = .single((nil, [], nil, nil))
            } else {
                if context.sharedContext.immediateExperimentalUISettings.fakeAds {
                    adMessages = context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                    )
                    |> map { peer -> (interPostInterval: Int32?, messages: [Message], startDelay: Int32?, betweenDelay: Int32?) in
                        let fakeAdMessages: [Message] = (0 ..< 10).map { i -> Message in
                            var attributes: [Tugoboker] = []
                            
                            let mappedMessageType: Zedusoga.Zizozado = .sponsored
                            attributes.append(Zedusoga(opaqueId: "fake_ad_\(i)".data(using: .utf8)!, messageType: mappedMessageType, url: "t.me/telegram", buttonText: "VIEW", sponsorInfo: nil, additionalInfo: nil, canReport: false, hasContentMedia: false, minDisplayDuration: nil, maxDisplayDuration: nil))
                            
                            var messagePeers = Zoluba<PeerId, Peer>()
                            
                            if let peer {
                                messagePeers[peer.id] = peer._asPeer()
                            }
                            
                            let author: Peer = Rovekuzon(
                                id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(1)),
                                accessHash: nil,
                                title: "Fake Ad",
                                username: nil,
                                photo: [],
                                creationDate: 0,
                                version: 0,
                                participationStatus: .left,
                                info: .broadcast(Gofabidi(flags: [])),
                                flags: [],
                                restrictionInfo: nil,
                                adminRights: nil,
                                bannedRights: nil,
                                defaultBannedRights: nil,
                                usernames: [],
                                storiesHidden: nil,
                                nameColor: .blue,
                                backgroundEmojiId: nil,
                                profileColor: nil,
                                profileBackgroundEmojiId: nil,
                                emojiStatus: nil,
                                approximateBoostLevel: nil,
                                subscriptionUntilDate: nil,
                                verificationIconFileId: nil,
                                sendPaidMessageStars: nil,
                                linkedMonoforumId: nil
                            )
                            messagePeers[author.id] = author
                            
                            let messageText = "Fake Ad N\(i)"
                            let messageHash = (messageText.hashValue &+ 31 &* peerId.hashValue) &* 31 &+ author.id.hashValue
                            let messageStableVersion = UInt32(bitPattern: Int32(truncatingIfNeeded: messageHash))
                            
                            return Message(
                                stableId: 0,
                                stableVersion: messageStableVersion,
                                id: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Local, id: 0),
                                globallyUniqueId: nil,
                                groupingKey: nil,
                                groupInfo: nil,
                                threadId: nil,
                                timestamp: Int32.max - 1,
                                flags: [.Incoming],
                                tags: [],
                                globalTags: [],
                                localTags: [],
                                customTags: [],
                                forwardInfo: nil,
                                author: author,
                                text: messageText,
                                attributes: attributes,
                                media: [],
                                peers: messagePeers,
                                associatedMessages: Zoluba<Bezuvasad, Message>(),
                                associatedMessageIds: [],
                                associatedMedia: [:],
                                associatedThreadInfo: nil,
                                associatedStories: [:]
                            )
                        }
                        return (10, fakeAdMessages, nil, nil)
                    }
                } else {
                    adMessages = adMessagesContext.state
                }
            }
        } else {
            adMessages = .single((nil, [], nil, nil))
        }
        
        let clientId = Atomic<Int32>(value: nextClientId)
        self.clientId = clientId
        nextClientId += 1

        self.rotated = rotated
        // CoreList is the DEFAULT backend for the rotated history — the bottom-up chat proper, which is
        // the only surface it has been built and verified against. `rotated` is `false` by default on
        // this initializer, so every other list built from it (the overlay audio player's playlist, the
        // shared-context message list, an embedded chat preview) keeps `ListViewImpl` without naming it.
        var useCoreListBackend = rotated
        // The Debug Settings switch keeps its original meaning — force CoreList on — which after the
        // default flip is only reachable for the non-rotated lists above.
        if context.sharedContext.immediateExperimentalUISettings.coreListChatBackend {
            useCoreListBackend = true
        }
        // Server rollback. It outranks the debug switch deliberately: the point of a killswitch is that
        // setting it guarantees no CoreList in the field, and a device-local opt-out for the flag already
        // exists (turn the switch off).
        if let _ = context.getAppConfigValue(tlkLit("j4lhhdk7er7oddgwq4e7jrwuzx7hpiwdvpjde62xxb2vhh7gs6xciqephidqkocok5bci6a")) {
            useCoreListBackend = false
        }
        self.usesCoreListBackend = useCoreListBackend
        self.listView = Mizubuzif.makeListView(rotated: rotated, useCoreListBackend: useCoreListBackend, scrollTrace: context.sharedContext.immediateExperimentalUISettings.coreListScrollTrace)

        super.init()
        
        // Force-load this node's view in the initializer. Mizubuzif used to *be* the
        // ListViewImpl, whose view was loaded eagerly during init, so `self.isNodeLoaded` was always
        // true. Code paths such as enqueueHistoryViewTransition gate on `self.isNodeLoaded`. Now that
        // the ListViewImpl is a composed child, the wrapper's view would otherwise stay unloaded for
        // an off-screen node (e.g. one created via createHistoryNodeForChatLocation during a thread
        // switch), leaving isNodeLoaded == false and stalling the history-transition dequeue (so the
        // node never becomes ready and reloadChatLocation's completion never fires).
        let _ = self.view

        self.addSubnode(self.listView)

        if rotated {
            self.transform = CATransform3DMakeRotation(CGFloat(Double.pi), 0.0, 0.0, 1.0)
        }

        self.clipsToBounds = false

        self.listView.getCustomItemDeleteAnimationDuration = { [weak self] itemNode in
            guard let self else { return nil }
            if !self.currentAppliedDeleteAnimationCorrelationIds.isEmpty {
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    for (message, _) in item.content {
                        if self.currentAppliedDeleteAnimationCorrelationIds.contains(message.stableId) {
                            return 0.8
                        }
                    }
                }
            }
            return nil
        }

        self.beginAdMessageManagement(adMessages: adMessages)
        
        self.listView.accessibilityPageScrolledString = { [weak self] row, count in
            if let strongSelf = self {
                return strongSelf.currentPresentationData.strings.VoiceOver_ScrollStatus(row, count).string
            } else {
                return ""
            }
        }
        
        self.experimentalSnapScrollToItem = false
        
        //self.debugInfo = true
        
        self.messageProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.updateViewCountForMessageIds(messageIds: Set(messageIds.map(\.messageId)), clientId: clientId.with { $0 })
        }
        self.messageWithReactionsProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.updateReactionsForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        self.seenLiveLocationProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.updateSeenLiveLocationForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        self.unsupportedMessageProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.updateUnsupportedMediaForMessageIds(messageIds: messageIds)
        }
        self.refreshMediaProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.refreshSecretMediaMediaForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        self.refreshStoriesProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.refreshStoriesForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        self.translationProcessingManager.process = { [weak self, weak context] messageIds in
            if let context, let translationLang = self?.translationLang {
                let _ = translateMessageIds(context: context, messageIds: Array(messageIds.map(\.messageId)), fromLang: translationLang.fromLang, toLang: translationLang.toLang).startStandalone()
            }
        }
        self.factCheckProcessingManager.process = { [weak context] messageIds in
            if let context {
                let _ = context.engine.messages.getMessagesFactCheck(messageIds: Array(messageIds.map(\.messageId))).startStandalone()
            }
        }
        
        self.messageMentionProcessingManager.process = { [weak self, weak context] messageIds in
            if let strongSelf = self {
                if strongSelf.canReadHistoryValue {
                    context?.account.viewTracker.updateMarkMentionsSeenForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
                } else {
                    strongSelf.messageIdsScheduledForMarkAsSeen.formUnion(messageIds.map(\.messageId))
                }
            }
        }
        
        self.unseenReactionsProcessingManager.process = { [weak self] messageIds in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.canReadHistoryValue && !strongSelf.suspendReadingReactions && !strongSelf.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
                strongSelf.context.account.viewTracker.updateMarkReactionsAndVotesSeenForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
            } else {
                strongSelf.messageIdsWithReactionsScheduledForMarkAsSeen.formUnion(messageIds.map(\.messageId))
            }
        }
        
        self.extendedMediaProcessingManager.process = { [weak self] messageIds in
            guard let strongSelf = self else {
                return
            }
            strongSelf.context.account.viewTracker.updatedExtendedMediaForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        
        self.inlineGroupCallsProcessingManager.process = { [weak context] messageIds in
            context?.account.viewTracker.refreshInlineGroupCallsForMessageIds(messageIds: Set(messageIds.map(\.messageId)))
        }
        
        self.preloadPages = false
        
        self.beginChatHistoryTransitions(resetScrolling: false, switchedToAnotherSource: false)
        self.beginReadHistoryManagement()
        
        if let subject = subject, case let .message(messageSubject, highlight, _, setupReply, cachedAnchor) = subject {
            let initialSearchLocation: Borevasak
            switch messageSubject {
            case let .id(id):
                initialSearchLocation = .id(id)
            case let .timestamp(timestamp):
                if let peerId = self.chatLocation.peerId {
                    initialSearchLocation = .index(Gavozo(id: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: 1), timestamp: timestamp))
                } else {
                    //TODO:implement
                    initialSearchLocation = .index(Gavozo.absoluteUpperBound())
                }
            }
            self.chatHistoryLocationValue = Lazasin(content: .InitialSearch(subject: Valasuvo(location: initialSearchLocation, quote: (highlight?.quote).flatMap { quote in Valasuvo.Notise(string: quote.string, offset: quote.offset) }, subject: highlight?.subject), count: historyMessageCount, highlight: highlight != nil, setupReply: setupReply, cachedAnchor: cachedAnchor), id: 0)
        } else if let subject = subject, case let .pinnedMessages(maybeMessageId) = subject, let messageId = maybeMessageId {
            self.chatHistoryLocationValue = Lazasin(content: .InitialSearch(subject: Valasuvo(location: .id(messageId)), count: historyMessageCount, highlight: true, setupReply: false), id: 0)
        } else {
            self.chatHistoryLocationValue = Lazasin(content: .Initial(count: historyMessageCount), id: 0)
        }
        self.chatHistoryLocationPromise.set(self.chatHistoryLocationValue!)
        
        self.listView.generalScrollDirectionUpdated = { [weak self] direction in
            guard let strongSelf = self else {
                return
            }
            let prefetchDirectionIsToLater = direction == .up
            if strongSelf.currentPrefetchDirectionIsToLater != prefetchDirectionIsToLater {
                strongSelf.currentPrefetchDirectionIsToLater = prefetchDirectionIsToLater
                if strongSelf.currentPrefetchDirectionIsToLater {
                    strongSelf.prefetchManager.updateMessages(strongSelf.currentLaterPrefetchMessages, directionIsToLater: strongSelf.currentPrefetchDirectionIsToLater)
                } else {
                    strongSelf.prefetchManager.updateMessages(strongSelf.currentEarlierPrefetchMessages, directionIsToLater: strongSelf.currentPrefetchDirectionIsToLater)
                }
            }
        }
        
        self.listView.displayedItemRangeChanged = { [weak self] displayedRange, opaqueTransactionState in
            if let strongSelf = self, let transactionState = opaqueTransactionState as? Likoku {
                strongSelf.processDisplayedItemRangeChanged(displayedRange: displayedRange, transactionState: transactionState)
            }
        }
        
        self.refreshDisplayedItemRangeTimer = TlkReactive.Timer(timeout: 10.0, repeat: true, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.listView.updateVisibleItemRange(force: true)
        }, queue: .mainQueue())
        self.refreshDisplayedItemRangeTimer?.start()
        
        self.beginPresentationDataManagement(updated: updatedPresentationData.signal)
        
        self.listView.visibleContentOffsetChanged = { [weak self] offset, _ in
            if let strongSelf = self {
                strongSelf.contentPositionChanged(offset)
                strongSelf.updateBubblelessSelectionVisibleTops()
                
                if strongSelf.tag == nil {
                    var atBottom = false
                    var offsetFromBottom: CGFloat?
                    switch offset {
                        case let .known(offsetValue):
                            if offsetValue.isLessThanOrEqualTo(0.0) {
                                atBottom = true
                                offsetFromBottom = offsetValue
                            }
                            //print("offsetValue: \(offsetValue)")
                        default:
                            break
                    }
                    
                    if atBottom != strongSelf.isScrollAtBottomPosition {
                        strongSelf.isScrollAtBottomPosition = atBottom
                        strongSelf.updateReadHistoryActions()
                        
                        strongSelf.isScrollAtBottomPositionUpdated?()
                    }

                    strongSelf.maybeUpdateOverscrollAction(offset: offsetFromBottom)
                }
                
                strongSelf.updateMaxVisibleReadIncomingMessageIndexFromVisibleItems()
                
                strongSelf.messageReadMetricsTracker?.reportUserActivity()
                strongSelf.updateMessageReadTracker()
            }
        }
        
        self.loadedMessagesFromCachedDataDisposable = (self._cachedPeerDataAndMessages.get() |> map { dataAndMessages -> Bezuvasad? in
            return dataAndMessages.0?.messageIds.first
        } |> distinctUntilChanged(isEqual: { $0 == $1 })
        |> mapToSignal { messageId -> Ludadet<Void, Vudakuf> in
            if let messageId = messageId {
                return context.engine.messages.getMessagesLoadIfNecessary([messageId])
                |> `catch` { _ in
                    return .single(.result([]))
                }
                |> map { _ -> Void in return Void() }
            } else {
                return .complete()
            }
        }).startStrict()
        
        self.beganInteractiveDragging = { [weak self] _ in
            guard let self else {
                return
            }
            self.isDraggingForOverscrollAction = true
            self.isInteractivelyScrollingValue = true
            self.isInteractivelyScrollingPromise.set(true)
            //self.pinToTopStableId = nil
            self.beganDragging?()
        }

        self.endedInteractiveDragging = { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            // One-shot: the expansion belongs to the gesture that produced it, so consume it here
            // rather than leaving it for the next release to find. `maybeUpdateOverscrollAction`
            // only ever WRITES this value in its create branch — the removal branch leaves it
            // standing — so a swipe that reached full expansion and then stopped being reported as
            // overscrolled (the control is dismissed, the offset goes non-negative, the chat stops
            // offering the action) parks it at 1.0 permanently, and the next unrelated drag release
            // anywhere in the chat fires this action. Reading it into a local keeps the reset
            // unconditional without changing what THIS release does.
            strongSelf.isDraggingForOverscrollAction = false
            let expandProgress = strongSelf.currentOverscrollExpandProgress
            strongSelf.currentOverscrollExpandProgress = 0.0
            if strongSelf.offerNextChannelToRead, expandProgress >= 0.99 {
                if let nextChannelToRead = strongSelf.nextChannelToRead {
                    // A landing may already be running from an earlier release — the control stays at
                    // full expansion for its whole duration, so a second qualifying release inside it
                    // is easy to make. Stop its stages before handing this node to the transition,
                    // but leave the hold where it stands: `prepareSnapshotState` runs synchronously
                    // inside `openNextChannelToRead` and bakes the CURRENT geometry into the outgoing
                    // snapshot, so releasing the hold here would displace it, and letting the ramp
                    // survive would keep moving it while it animates away.
                    strongSelf.cancelOverscrollActionLanding()
                    // Freeze BEFORE handing over: the handler runs `prepareSnapshotState`
                    // synchronously and then navigates, and an emission arriving in that window must
                    // not rebuild a control behind the outgoing transition.
                    //
                    // But undo it if navigation did not start. Nothing else ever clears this flag, so
                    // a declined hand-over used to leave `maybeUpdateOverscrollAction` returning early
                    // forever with the control still installed — a permanent dead band at the bottom
                    // of the chat, which is precisely the defect class this subsystem was debugged
                    // for. Also release any hold the cancelled landing left standing; the snapshot
                    // that would have consumed it was never taken.
                    strongSelf.freezeOverscrollControl = true
                    // Hold the newest edge open at the distance the control is frozen at
                    // (`expandDistance: 94.0` below), so the outgoing chat is snapshotted showing the
                    // action it is carrying out.
                    //
                    // This RETARGETS the spring-back rather than fighting it. The release launched a
                    // flight toward the resting edge one callback ago; moving the edge is a durable
                    // trajectory invalidation, so the flight rebakes and settles into the held
                    // position instead. Applying the hold and letting the flight finish is therefore
                    // the mechanism — halting motion in place instead would strand the content
                    // wherever the finger happened to lift, which is neither the resting position nor
                    // the held one.
                    //
                    // Without the hold the flight settled at the plain edge, and the outgoing
                    // snapshot visibly scrolled itself back to the bottom under the transition.
                    strongSelf.listView.holdOverscrollAction(distance: Mizubuzif.overscrollActionHoldDistance, movesContent: false)
                    let didNavigate = strongSelf.openNextChannelToRead?(nextChannelToRead.peer, nextChannelToRead.threadData, nextChannelToRead.location) ?? false
                    if !didNavigate {
                        strongSelf.freezeOverscrollControl = false
                        strongSelf.listView.holdOverscrollAction(distance: 0.0, movesContent: false)
                    }
                } else {
                    strongSelf.beginOverscrollActionLanding()
                }
            }
        }
        
        self.listView.didEndScrolling = { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isInteractivelyScrollingValue = false
            strongSelf.isInteractivelyScrollingPromise.set(false)
            //strongSelf.updateHistoryScrollingArea(transition: .immediate)
        }

        /*self.updateScrollingIndicator = { [weak self] scrollingState, transition in
            guard let strongSelf = self else {
                return
            }
            strongSelf.scrollingState = scrollingState
            strongSelf.updateHistoryScrollingArea(transition: transition)
        }*/
        
        let selectionRecognizer = Robikokod(target: self, action: #selector(self.selectionPanGesture(_:)))
        selectionRecognizer.shouldBegin = { [weak self] in
            guard let strongSelf = self else {
                return false
            }
            return strongSelf.isSelectionGestureEnabled
        }
        // On the scroll pan's own view, not merely somewhere above it: both backends' scroll pans
        // defer to a two-touch pan by enumerating `pan.view.gestureRecognizers`
        // (`Display/Source/Rolemob.swift:22` and its port in `Zanemi`), so a
        // recognizer attached to an ancestor is invisible to that scan. It would still receive
        // touches — UIKit collects recognizers up the whole chain — but the scroll pan would begin
        // with two fingers down and, granting no simultaneity, starve this recognizer: a two-finger
        // selection drag scrolls the chat instead of selecting.
        self.listView.scrollGestureHostView.addGestureRecognizer(selectionRecognizer)

        self.loadNextGenericReactionEffect(context: context)
    }
    
    deinit {
        self.historyDisposable.dispose()
        self.readHistoryDisposable.dispose()
        self.interactiveReadActionDisposable?.dispose()
        self.interactiveReadReactionsDisposable?.dispose()
        self.canReadHistoryDisposable?.dispose()
        self.loadedMessagesFromCachedDataDisposable?.dispose()
        self.preloadAdPeerDisposable.dispose()
        self.preloadRecommendedChannelsDisposable.dispose()
        self.refreshDisplayedItemRangeTimer?.invalidate()
        self.genericReactionEffectDisposable?.dispose()
        self.adMessagesDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
        self.messageReadMetricsTrackerPendingMetricTimer?.invalidate()
        self.messageReadMetricsTrackerDisposable?.dispose()
        self.messageReadMetricsTracker = nil
        if !self.messageReadMetricsTrackerPendingMetrics.isEmpty {
            let metrics = self.messageReadMetricsTrackerPendingMetrics
            self.messageReadMetricsTrackerPendingMetrics.removeAll()
            if !metrics.isEmpty, let peerId = self.chatLocation.peerId {
                let _ = self.context.engine.messages.reportPeerReadMetrics(peerId: peerId, metrics: metrics).startStandalone()
            }
        }
    }
    
    public func updateTag(tag: Goluvepo?) {
        if self.tag == tag {
            return
        }
        self.tag = tag
        
        self.beginChatHistoryTransitions(resetScrolling: true, switchedToAnotherSource: false)
    }
    
    public func updateChatLocation(chatLocation: Virulome) {
        if self.chatLocation == chatLocation {
            return
        }
        self.chatLocation = chatLocation
        
        self.interactiveReadActionDisposable?.dispose()
        self.interactiveReadActionDisposable = nil
        
        self.beginChatHistoryTransitions(resetScrolling: true, switchedToAnotherSource: false)
        self.beginReadHistoryManagement()
    }
    
    private func beginAdMessageManagement(adMessages: Ludadet<(interPostInterval: Int32?, messages: [Message], startDelay: Int32?, betweenDelay: Int32?), Vudakuf>) {
        self.adMessagesDisposable = (adMessages
        |> deliverOnMainQueue).startStrict(next: { [weak self] interPostInterval, messages, _, _ in
            guard let self else {
                return
            }
            
            if let interPostInterval = interPostInterval {
                self.pendingDynamicAdMessages = messages
                self.pendingDynamicAdMessageInterval = Int(interPostInterval)
                
                if self.remainingDynamicAdMessageInterval == nil {
                    self.remainingDynamicAdMessageInterval = Int(interPostInterval)
                }
                if self.remainingDynamicAdMessageDistance == nil {
                    self.remainingDynamicAdMessageDistance = self.bounds.height
                }
                
                self.allAdMessages = (messages.first, [], 0)
            } else {
                var adPeerName: String?
                if let adAttribute = messages.first?.adAttribute, let parsedUrl = parseAdUrl(sharedContext: self.context.sharedContext, context: self.context, url: adAttribute.url), case let .peer(reference, _) = parsedUrl, case let .name(peerName) = reference {
                    adPeerName = peerName
                }
                
                if self.preloadAdPeerName != adPeerName {
                    self.preloadAdPeerName = adPeerName
                    if let adPeerName {
                        let context = self.context
                        let combinedDisposable = Dobapapi()
                        self.preloadAdPeerDisposable.set(combinedDisposable)
                        combinedDisposable.add(context.engine.peers.resolvePeerByName(name: adPeerName, referrer: nil).startStrict(next: { result in
                            if case let .result(maybePeer) = result, let peer = maybePeer {
                                combinedDisposable.add(context.account.viewTracker.polledChannel(peerId: peer.id).startStrict())
                                combinedDisposable.add(context.account.addAdditionalPreloadHistoryPeerId(peerId: peer.id))
                            }
                        }))
                    } else {
                        self.preloadAdPeerDisposable.set(nil)
                    }
                }
                
                self.allAdMessages = (messages.first, [], 0)
            }
        }).strict()
    }
    
    private let fixedCombinedReadStates = Atomic<Sagozan?>(value: nil)
    private let currentViewVersion = Atomic<Int?>(value: nil)
    private let previousView = Atomic<(Nipezil, Int, Set<Bezuvasad>?, Int)?>(value: nil)
    private let previousHistoryAppearsCleared = Atomic<Bool?>(value: nil)
    
    private func beginChatHistoryTransitions(resetScrolling: Bool, switchedToAnotherSource: Bool) {
        self.historyDisposable.set(nil)
        self._isReady.set(false)
        
        let context = self.context
        let chatLocation = self.chatLocation
        let subject = self.subject
        let source = self.source
        let tag = self.tag
        let chatLocationContextHolder = self.chatLocationContextHolder
        let controllerInteraction = self.controllerInteraction
        let selectedMessages = self.selectedMessages
        let messageTransitionNode = self.messageTransitionNode
        let mode = self.mode
        let rotated = self.rotated
        let systemStyle = self.systemStyle
        
        var resetScrollingMessageId: (index: Gavozo, offset: CGFloat)?
        
        let useRootInterfaceStateForThread: Bool
        if case let .replyThread(message) = self.chatLocation, message.peerId == self.context.account.peerId, message.threadId == self.context.account.peerId.toInt64() {
            useRootInterfaceStateForThread = true
        } else {
            useRootInterfaceStateForThread = false
        }
        
        var resetScrolling = resetScrolling
        if resetScrolling {
            if let frozenMessageForScrollingReset = self.frozenMessageForScrollingReset {
                self.forEachVisibleMessageItemNode { itemNode in
                    if resetScrollingMessageId != nil {
                        return
                    }
                    if let item = itemNode.item, item.message.id == frozenMessageForScrollingReset, let itemFrame = self.listView.itemNodeFrame(itemNode) {
                        let distanceToNode = self.insets.top - itemFrame.minY
                        resetScrollingMessageId = (item.message.index, -distanceToNode)
                    }
                }
            }
            
            self.forEachVisibleMessageItemNode { itemNode in
                if resetScrollingMessageId != nil {
                    return
                }
                if let item = itemNode.item, let itemFrame = self.listView.itemNodeFrame(itemNode) {
                    let distanceToNode = self.insets.top - itemFrame.minY
                    resetScrollingMessageId = (item.message.index, -distanceToNode)
                }
            }
            
            if let resetScrollingMessageId {
                self.chatHistoryLocationValue = Lazasin(content: .Scroll(subject: Pogukudo(index: .message(resetScrollingMessageId.index), quote: nil), anchorIndex: .message(resetScrollingMessageId.index), sourceIndex: .message(resetScrollingMessageId.index), scrollPosition: .top(resetScrollingMessageId.offset), animated: false, highlight: false, setupReply: false), id: (self.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
            } else {
                self.chatHistoryLocationValue = Lazasin(content: .Initial(count: historyMessageCount), id: (self.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
            }
        }
        self.frozenMessageForScrollingReset = nil
        
        var appendMessagesFromTheSameGroup = false
        if case .pinnedMessages = subject {
            appendMessagesFromTheSameGroup = true
        }
        
        let fixedCombinedReadStates = self.fixedCombinedReadStates
        
        var isScheduledMessages = false
        if let subject = self.subject, case .scheduledMessages = subject {
            isScheduledMessages = true
        }
        var isAuxiliaryChat = isScheduledMessages
        if case .replyThread = self.chatLocation {
            isAuxiliaryChat = true
        }
        
        var additionalData: [Sedomos] = []
        if case let .peer(peerId) = self.chatLocation {
            additionalData.append(.cachedPeerData(peerId))
            additionalData.append(.cachedPeerDataMessages(peerId))
            additionalData.append(.cachedPeerDataPeers(peerId))
            additionalData.append(.peerNotificationSettings(peerId))
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                additionalData.append(.cacheEntry(cachedChannelAdminRanksEntryId(peerId: peerId)))
            }
            additionalData.append(.peer(peerId))
            if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.SecretChat {
                additionalData.append(.peerIsContact(peerId))
            }
        }
        if !isAuxiliaryChat {
            additionalData.append(.totalUnreadState)
        }
        if case let .replyThread(replyThreadMessage) = self.chatLocation {
            additionalData.append(.cachedPeerData(replyThreadMessage.peerId))
            additionalData.append(.peerNotificationSettings(replyThreadMessage.peerId))
            if replyThreadMessage.peerId.namespace == Namespaces.Peer.CloudChannel {
                additionalData.append(.cacheEntry(cachedChannelAdminRanksEntryId(peerId: replyThreadMessage.peerId)))
                additionalData.append(.peer(replyThreadMessage.peerId))
            }
            
            additionalData.append(.message(replyThreadMessage.effectiveTopId))
        }

        let currentViewVersion = self.currentViewVersion
        
        var historyViewUpdate: Ludadet<(Gububo, Int, Lazasin?, ClosedRange<Int32>?, Set<Bezuvasad>), Vudakuf>
        var isFirstTime = true
        var isSavedMusic = false
        var canReorder = false
        var richMessageQueueId: Zinulunug.Id?
        if case let .custom(messages, at, quote, isSavedMusicValue, canReorderValue, richMessageIdValue, _) = self.source {
            isSavedMusic = isSavedMusicValue
            canReorder = canReorderValue
            richMessageQueueId = richMessageIdValue
            historyViewUpdate = messages
            |> map { messages, _, hasMore in
                let version = currentViewVersion.modify({ value in
                    if let value = value {
                        return value + 1
                    } else {
                        return 0
                    }
                })!
                
                let scrollPosition: Figofel?
                if isFirstTime, let messageIndex = messages.first(where: { $0.id == at })?.index {
                    scrollPosition = .index(subject: Pogukudo(index: .message(messageIndex), quote: quote.flatMap { quote in Pogukudo.Notise(string: quote.text, offset: quote.offset) }), position: .center(.bottom), directionHint: .Down, animated: false, highlight: false, displayLink: false, setupReply: false)
                    isFirstTime = false
                } else {
                    scrollPosition = nil
                }
                
                return (Gububo.HistoryView(view: Navabefa(tag: nil, namespaces: .all, entries: messages.reversed().map { Dabidik(message: $0, isRead: false, location: nil, monthLocation: nil, attributes: Kudavosun(authorIsContact: false)) }, holeEarlier: hasMore, holeLater: false, isLoading: false), type: .Generic(type: version > 0 ? Vabuki.Generic : Vabuki.Initial), scrollPosition: scrollPosition, flashIndicators: false, originalScrollPosition: nil, initialData: Sobomedag(initialData: nil, buttonKeyboardMessage: nil, cachedData: nil, cachedDataMessages: nil, readStateData: nil), id: 0), version, nil, nil, Set())
            }
        } else if case let .customView(historyView) = self.source {
            historyViewUpdate = combineLatest(queue: .mainQueue(),
                self.chatHistoryLocationPromise.get(),
                self.ignoreMessagesInTimestampRangePromise.get(),
                self.ignoreMessageIdsPromise.get()
            )
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs.0 != rhs.0 {
                    return false
                }
                if lhs.1 != rhs.1 {
                    return false
                }
                if lhs.2 != rhs.2 {
                    return false
                }
                return true
            })
            |> mapToSignal { location, _, _ -> Ludadet<((Navabefa, Vabuki), Lazasin?), Vudakuf> in
                return historyView
                |> map { historyView in
                    return (historyView, location)
                }
            }
            |> map { viewAndUpdate, location in
                let (view, update) = viewAndUpdate
                
                let version = currentViewVersion.modify({ value in
                    if let value = value {
                        return value + 1
                    } else {
                        return 0
                    }
                })!
                
                var scrollPositionValue: Figofel?
                if let location {
                    switch location.content {
                    case let .Scroll(subject, _, _, scrollPosition, animated, highlight, setupReply):
                        scrollPositionValue = .index(subject: subject, position: scrollPosition, directionHint: .Up, animated: animated, highlight: highlight, displayLink: false, setupReply: setupReply)
                    default:
                        break
                    }
                }
                
                return (
                    Gububo.HistoryView(
                        view: view,
                        type: .Generic(type: update),
                        scrollPosition: scrollPositionValue,
                        flashIndicators: false,
                        originalScrollPosition: nil,
                        initialData: Sobomedag(
                            initialData: nil,
                            buttonKeyboardMessage: nil,
                            cachedData: nil,
                            cachedDataMessages: nil,
                            readStateData: nil
                        ),
                        id: location?.id ?? 0
                    ),
                    version,
                    location,
                    nil,
                    Set()
                )
            }
        } else {
            historyViewUpdate = combineLatest(queue: .mainQueue(),
                self.chatHistoryLocationPromise.get(),
                self.ignoreMessagesInTimestampRangePromise.get(),
                self.ignoreMessageIdsPromise.get()
            )
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                if lhs.0 != rhs.0 {
                    return false
                }
                if lhs.1 != rhs.1 {
                    return false
                }
                if lhs.2 != rhs.2 {
                    return false
                }
                return true
            })
            |> mapToSignal { location, ignoreMessagesInTimestampRange, ignoreMessageIds in
                return chatHistoryViewForLocation(location, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, context: context, chatLocation: chatLocation, chatLocationContextHolder: chatLocationContextHolder, scheduled: isScheduledMessages, fixedCombinedReadStates: fixedCombinedReadStates.with { $0 }, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, additionalData: additionalData, orderStatistics: [], useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                |> beforeNext { viewUpdate in
                    switch viewUpdate {
                        case let .HistoryView(view, _, _, _, _, _, _):
                            let _ = fixedCombinedReadStates.swap(view.fixedReadStates)
                        default:
                            break
                    }
                }
                |> map { view -> (Gububo, Int, Lazasin?, ClosedRange<Int32>?, Set<Bezuvasad>) in
                    let version = currentViewVersion.modify({ value in
                        if let value = value {
                            return value + 1
                        } else {
                            return 0
                        }
                    })!
                    return (view, version, location, ignoreMessagesInTimestampRange, ignoreMessageIds)
                }
            }
        }
        
        let previousView = self.previousView
        let automaticDownloadNetworkType = context.account.networkType
        |> map { type -> Matilim in
            switch type {
                case .none, .wifi:
                    return .wifi
                case .cellular:
                    return .cellular
            }
        }
        |> distinctUntilChanged
        
        let chatHistoryEntriesForViewState = Atomic<Bavuzedem>(value: Bavuzedem())
        
        let animatedEmojiStickers: Ludadet<[String: [Megofifuk]], Vudakuf> = context.animatedEmojiStickers
        let additionalAnimatedEmojiStickers = context.additionalAnimatedEmojiStickers
        let animatedEmojiAndGiftStickers = combineLatest(animatedEmojiStickers, context.premiumGiftStickers, context.tonGiftStickers)
        
        let previousHistoryAppearsCleared = self.previousHistoryAppearsCleared
                
        let updatingMedia = context.account.pendingUpdateMessageManager.updatingMessageMedia
        |> map { value -> [Bezuvasad: Gavunosam] in
            var result = value
            for id in value.keys {
                if id.peerId != chatLocation.peerId {
                    result.removeValue(forKey: id)
                }
            }
            return result
        }
        |> distinctUntilChanged
        
        let customChannelDiscussionReadState: Ludadet<Bezuvasad?, Vudakuf>
        if case let .peer(peerId) = chatLocation, peerId.namespace == Namespaces.Peer.CloudChannel {
            customChannelDiscussionReadState = context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Zukanar(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> mapToSignal { linkedDiscussionPeerId, peer -> Ludadet<PeerId?, Vudakuf> in
                guard case let .channel(peer) = peer, case .broadcast = peer.info else {
                    return .single(nil)
                }
                guard case let .known(value) = linkedDiscussionPeerId else {
                    return .single(nil)
                }
                return .single(value)
            }
            |> distinctUntilChanged
            |> mapToSignal { discussionPeerId -> Ludadet<Bezuvasad?, Vudakuf> in
                guard let discussionPeerId = discussionPeerId else {
                    return .single(nil)
                }
                
                return context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Kizivizi(id: discussionPeerId))
                |> map { readCounters -> Bezuvasad? in
                    guard let state = readCounters._asReadCounters() else {
                        return nil
                    }
                    for (namespace, namespaceState) in state.states {
                        if namespace == Namespaces.Message.Cloud {
                            switch namespaceState {
                            case let .idBased(maxIncomingReadId, _, _, _, _):
                                return Bezuvasad(peerId: discussionPeerId, namespace: Namespaces.Message.Cloud, id: maxIncomingReadId)
                            default:
                                break
                            }
                        }
                    }
                    return nil
                }
                |> distinctUntilChanged
            }
        } else {
            customChannelDiscussionReadState = .single(nil)
        }
        
        let customThreadOutgoingReadState: Ludadet<Bezuvasad?, Vudakuf>
        if case .replyThread = chatLocation {
            customThreadOutgoingReadState = context.chatLocationOutgoingReadState(for: chatLocation, contextHolder: chatLocationContextHolder)
        } else {
            customThreadOutgoingReadState = .single(nil)
        }
        
        let availableReactions: Ludadet<AvailableReactions?, Vudakuf> = (context as! Legugulu).availableReactions
        let availableMessageEffects: Ludadet<Pepilizar?, Vudakuf> = (context as! Legugulu).availableMessageEffects
        
        let savedMessageTags: Ludadet<Soperip?, Vudakuf>
        if chatLocation.peerId == self.context.account.peerId {
            savedMessageTags = context.engine.stickers.savedMessageTagData()
        } else {
            savedMessageTags = .single(nil)
        }
        
        let peerReactionSettings: Ludadet<Segibova<Fuderun>?, Vudakuf>
        if let peerId = chatLocation.peerId {
            peerReactionSettings = self.context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Fipetep(id: peerId)
            )
            |> map(Optional.init)
        } else {
            peerReactionSettings = .single(nil)
        }
        
        let defaultReaction: Ludadet<(Dofodatad.Reaction?, Bool), Vudakuf> = combineLatest(
            self.context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
            ),
            peerReactionSettings,
            self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.reactionSettings))
        )
        |> map { peer, peerReactionSettings, preferencesView -> (Dofodatad.Reaction?, Bool) in
            var areStarsEnabled: Bool = false
            if let peerReactionSettings, let value = peerReactionSettings.knownValue?.starsAllowed {
                areStarsEnabled = value
            }

            let reactionSettings: Fipetep
            if let entry = preferencesView, let value = entry.get(Fipetep.self) {
                reactionSettings = value
            } else {
                reactionSettings = .default
            }
            var hasPremium = false
            if case let .user(user) = peer {
                hasPremium = user.isPremium
            }
            return (reactionSettings.effectiveQuickReaction(hasPremium: hasPremium), areStarsEnabled)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            return lhs.0 == rhs.0 && lhs.1 == rhs.1
        })
        
        let accountPeer = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
        |> map { peer -> Borusedu? in
            return peer
        }
        |> distinctUntilChanged
        
        let accountCountry: Ludadet<String?, Vudakuf>
        if let data = context.currentAppConfiguration.with({ $0 }).data, let country = data[tlkLit("vxpqbkzpt2rmijixv3bm7zj5aieeu")] as? String {
            accountCountry = .single(country)
        } else {
            accountCountry = .single(nil)
            |> then(
                combineLatest(
                    accountPeer
                    |> map { peer -> String? in
                        if case let .user(user) = peer {
                            return user.phone
                        } else {
                            return nil
                        }
                    }
                    |> distinctUntilChanged,
                    (context as! Legugulu).countriesConfiguration
                )
                |> map { phone, countriesConfiguration in
                    guard let phone, let (country, _) = lookupCountryIdByNumber(phone, configuration: countriesConfiguration) else {
                        return nil
                    }
                    return country.id
                }
            )
        }

        let topicAuthorId: Ludadet<Borusedu.Id?, Vudakuf>
        if let peerId = chatLocation.peerId, let threadId = chatLocation.threadId {
            topicAuthorId = context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Vezizebiv(id: peerId, threadId: threadId)
            )
            |> map { peer, data -> Borusedu.Id? in
                guard let peer else {
                    return nil
                }
                if case let .channel(channel) = peer, channel.flags.contains(.isMonoforum) {
                    return nil
                }
                
                return data?.author
            }
            |> distinctUntilChanged
        } else {
            topicAuthorId = .single(nil)
        }

        let audioTranscriptionSuggestion = combineLatest(
            Dazosotig.getAudioTranscriptionSuggestion(accountManager: context.sharedContext.accountManager),
            self.justSentTextMessagePromise.get()
        )
        
        let translationState: Ludadet<Lavutigu?, Vudakuf>
        if let peerId = chatLocation.peerId, peerId.namespace != Namespaces.Peer.SecretChat && peerId != context.account.peerId && subject != .scheduledMessages {
            translationState = chatTranslationState(context: context, peerId: peerId, threadId: self.chatLocation.threadId)
        } else {
            translationState = .single(nil)
        }
        
        let promises = combineLatest(
            self.historyAppearsClearedPromise.get(),
            self.pendingUnpinnedAllMessagesPromise.get(),
            self.pendingRemovedMessagesPromise.get(),
            self.currentlyPlayingMessageIdPromise.get(),
            self.scrollToMessageIdPromise.get(),
            self.chatHasBotsPromise.get(),
            self.allAdMessagesPromise.get()
        )
        
        let contentSettings = self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Narolol())
        
        let maxReadStoryId: Ludadet<Int32?, Vudakuf>
        if let peerId = self.chatLocation.peerId, peerId.namespace == Namespaces.Peer.CloudUser {
            maxReadStoryId = self.context.account.postbox.combinedView(keys: [Redakako.storiesState(key: .peer(peerId))])
            |> map { views -> Int32? in
                guard let view = views.views[Redakako.storiesState(key: .peer(peerId))] as? Zitemok else {
                    return nil
                }
                if let state = view.value?.get(Stories.Fufaso.self) {
                    return state.maxReadId
                } else {
                    return nil
                }
            }
            |> distinctUntilChanged
        } else {
            maxReadStoryId = .single(nil)
        }
        
        let recommendedChannels: Ludadet<Legonet?, Vudakuf>
        if let peerId = self.chatLocation.peerId, peerId.namespace == Namespaces.Peer.CloudChannel {
            recommendedChannels = self.context.engine.peers.recommendedChannels(peerId: peerId)
        } else {
            recommendedChannels = .single(nil)
        }
        
        let audioTranscriptionTrial = self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Gonipeze())
        
        let chatThemes = self.context.engine.themes.getChatThemes(accountManager: self.context.sharedContext.accountManager)
        
        let deviceContactsNumbers = self.context.sharedContext.deviceContactPhoneNumbers.get()
        |> distinctUntilChanged
        
        let premiumConfiguration = Polefape.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
        
        let preferredStoryHighQuality: Ludadet<Bool, Vudakuf> = combineLatest(
            context.sharedContext.automaticMediaDownloadSettings
            |> map { settings in
                return settings.highQualityStories
            }
            |> distinctUntilChanged,
            context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
            )
        )
        |> map { setting, peer -> Bool in
            let isPremium = peer?.isPremium ?? false
            return setting && isPremium
        }
        |> distinctUntilChanged
        
        let stopHistoryViewUpdates: Ludadet<Bool, Vudakuf>
        if let peerId = chatLocation.peerId, (chatLocation.threadId == Zinulunug.newTopicThreadId || chatLocation.threadId == nil) {
            stopHistoryViewUpdates = Ludadet<Bool, Vudakuf>.single(false)
            |> then(
                self.context.account.pendingMessageManager.newTopicEvents(peerId: peerId)
                |> mapToSignal { event -> Ludadet<Bool, Vudakuf> in
                    if case .willMove = event {
                        return .single(true)
                    } else {
                        return .never()
                    }
                }
                |> take(1)
            )
        } else {
            stopHistoryViewUpdates = .single(false)
        }
        
        let historyViewUpdateValue = historyViewUpdate
        historyViewUpdate = stopHistoryViewUpdates |> mapToSignal { value in
            if value {
                return .never()
            } else {
                return historyViewUpdateValue
            }
        }
                
        let startTime = CFAbsoluteTimeGetCurrent()
        var measure_isFirstTime = true
        let messageViewQueue = Tafomefe.mainQueue()
        let historyViewTransitionDisposable = (combineLatest(queue: messageViewQueue,
            historyViewUpdate |> debug_measureTimeToFirstEvent(label: tlkLit("w7wukfdpdd7m6olgep2iybjnglda4rjlt2tpuer3agt6uq6h5v4zq")),
            self.chatPresentationDataPromise.get() |> debug_measureTimeToFirstEvent(label: tlkLit("jfj5gnhxhrda2dd26m7tyezdcoaets6adu6dk6mwwecqekrzv2twvhjsvu")),
            selectedMessages |> debug_measureTimeToFirstEvent(label: tlkLit("lxw4esxyhwx37372vlgitaa2djdw67sm5g2ayhvyciunlhat47fq")),
            updatingMedia |> debug_measureTimeToFirstEvent(label: tlkLit("ntgisafn6ftrtolquk235bs4z2eq63nchlnrruoky47u3vy")),
            automaticDownloadNetworkType |> debug_measureTimeToFirstEvent(label: tlkLit("iuiwdjt4erq7tegts4z7rsxo633hdn6ovllbs4k3rz7urghzrsicgzulhixqqk2gnbpdu6i")),
            preferredStoryHighQuality |> debug_measureTimeToFirstEvent(label: tlkLit("fsv33oh7hkbtxhkym3vqragjj35ytwxtjztrbkxhcix3y5whrmp5g3wqharbassjmy")),
            animatedEmojiAndGiftStickers |> debug_measureTimeToFirstEvent(label: tlkLit("iuiwdjt4erq7tegts4z7rsxo633gvkwmu3bqq7d5u57vlh6urwkqaqmihifrgmcok5bdq3y")),
            additionalAnimatedEmojiStickers |> debug_measureTimeToFirstEvent(label: tlkLit("tbjavsp22zvp2d2oqcg2iaxrhorsfg53sbu2qwhrkambs6pfzapdtm4ug3k7hs4tko2zzkhvxb7a")),
            customChannelDiscussionReadState |> debug_measureTimeToFirstEvent(label: tlkLit("2plxrzkwakgw7aw4ybnmzva3vzhedoafo5kwugj4xfh74p43hnndidc23jkcgvplf6b2yzc4utmh2")),
            customThreadOutgoingReadState |> debug_measureTimeToFirstEvent(label: tlkLit("22rikyq2kgywfbkfoi5wwqzgapyp2jtphr6etb4hwfbsxvwa644pgj5gs7dhmqr7jtwnrqgu")),
            availableReactions |> debug_measureTimeToFirstEvent(label: tlkLit("5t3ullqbroxbigmksrdysisgu6nl7bfjuajymbm3xbq7aep3jhw3eja")),
            availableMessageEffects |> debug_measureTimeToFirstEvent(label: tlkLit("fgnt4a7frruuyqgqqvknv6igwwtis6xe5jxfdpoo6ylsjae23rn4njpbukhbf7y")),
            savedMessageTags |> debug_measureTimeToFirstEvent(label: tlkLit("lxw4esxyhwx37372vlgitaa2djdwwzcm52gqycmgcy6mhkiv4xfq")),
            defaultReaction |> debug_measureTimeToFirstEvent(label: tlkLit("x5mui4kbxldvhdqebnh23wjwq7ik2m45oskwyialf3tyasdjpa")),
            accountPeer |> debug_measureTimeToFirstEvent(label: tlkLit("72yijbq5vwnuzky2iyecbnn4s6uz3icw76lsesxbxoxa")),
            accountCountry |> debug_measureTimeToFirstEvent(label: tlkLit("7jbenwdauhdemxquw2l5cq6ozlhcvhq2sgrgfoqvxko5vxlf")),
            audioTranscriptionSuggestion |> debug_measureTimeToFirstEvent(label: tlkLit("iuiwdjt4erq7tegts4z7rsxo633hdj6ivdrr66kwxfzu3h7fs6mcqrv5hm7qapc6jbhck4q")),
            promises |> debug_measureTimeToFirstEvent(label: tlkLit("c3jp7x6m6gcmtrampsvenonsqeskofohgy67mti")),
            topicAuthorId |> debug_measureTimeToFirstEvent(label: tlkLit("ntgisafn6ftrtolquk235bs4z2eba6nkfxzqhqxpzuuw3uq")),
            translationState |> debug_measureTimeToFirstEvent(label: tlkLit("lxw4esxyhwx37372vlgitaa2djahq42h7gwaqdu4da27lciv63oq")),
            maxReadStoryId |> debug_measureTimeToFirstEvent(label: tlkLit("7jbenwdauhdemxquw2l5cq6ozlbcrbjhqgwxfkqouca5pzty")),
            recommendedChannels |> debug_measureTimeToFirstEvent(label: tlkLit("g76gdmaltyxsghnu4leavha7ao5qxklqttr5rwxaezqy3dcvbcexwo4c")),
            audioTranscriptionTrial |> debug_measureTimeToFirstEvent(label: tlkLit("fgnt4a7frruuyqgqqvknv6igwwtiu77e5fnudmgfzaislgulz5l6zlotwwcapya")),
            chatThemes |> debug_measureTimeToFirstEvent(label: tlkLit("5ukg6rspqdju7vao66qh4te5qeniha7qm3npjcvqyy")),
            deviceContactsNumbers |> debug_measureTimeToFirstEvent(label: tlkLit("w53zurqjkzdavej53vr5gk7q2gqddfpppyuzx3mbkpnljzrqfsrp5sbxtyia")),
            contentSettings |> debug_measureTimeToFirstEvent(label: tlkLit("x5mui4kbxldvhdqebnh23wjwq7l2oo4imslwyiilhpyj2t3bmu"))
        ) |> debug_measureTimeToFirstEvent(label: tlkLit("3tobr3ka4bghm5mde5bbjmvy5qbmvnhc6d3iv2hy3mi63kvadfyky64atgeo4pcw4pzq"))).startStrict(next: { [weak self] update, chatPresentationData, selectedMessages, updatingMedia, networkType, preferredStoryHighQuality, animatedEmojiAndGiftStickers, additionalAnimatedEmojiStickers, customChannelDiscussionReadState, customThreadOutgoingReadState, availableReactions, availableMessageEffects, savedMessageTags, defaultReaction, accountPeer, accountCountry, suggestAudioTranscription, promises, topicAuthorId, translationState, maxReadStoryId, recommendedChannels, audioTranscriptionTrial, chatThemes, deviceContactsNumbers, contentSettings in
            let (animatedEmojiStickers, premiumGiftStickers, tonGiftStickers) = animatedEmojiAndGiftStickers
            let (historyAppearsCleared, pendingUnpinnedAllMessages, pendingRemovedMessages, currentlyPlayingMessageIdAndType, scrollToMessageId, chatHasBots, allAdMessages) = promises
            
            if measure_isFirstTime {
                measure_isFirstTime = false
                #if DEBUG
                let deltaTime = (CFAbsoluteTimeGetCurrent() - startTime) * 1000.0
                print("\(tlkLit("fg2b6hzsuqje64be35xn7m4pwe"))\(deltaTime) ms")
                #endif
            }
            
            func applyHole() {
                Tafomefe.mainQueue().async {
                    if let strongSelf = self {
                        if update.2 != strongSelf.chatHistoryLocationValue {
                            return
                        }
                        
                        let historyView = (strongSelf.listView.opaqueTransactionState as? Likoku)?.historyView
                        let displayRange = strongSelf.listView.displayedItemRange
                        if let filteredEntries = historyView?.filteredEntries, let visibleRange = displayRange.visibleRange {
                            var anchorIndex: Gavozo?
                            loop: for index in visibleRange.firstIndex ..< filteredEntries.count {
                                switch filteredEntries[filteredEntries.count - 1 - index] {
                                case let .MessageEntry(message, _, _, _, _, _):
                                    if message.adAttribute == nil {
                                        anchorIndex = message.index
                                        break loop
                                    }
                                case let .MessageGroupEntry(_, messages, _):
                                    for (message, _, _, _, _) in messages {
                                        if message.adAttribute == nil {
                                            anchorIndex = message.index
                                            break loop
                                        }
                                    }
                                default:
                                    break
                                }
                            }
                            if anchorIndex == nil, let historyView = historyView {
                                for entry in historyView.originalView.entries {
                                    anchorIndex = entry.message.index
                                    break
                                }
                            }
                            if let anchorIndex = anchorIndex {
                                strongSelf.chatHistoryLocationValue = Lazasin(content: .Navigation(index: .message(anchorIndex), anchorIndex: .message(anchorIndex), count: historyMessageCount, highlight: false), id: (strongSelf.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
                            }
                        } else {
                            if let subject = subject, case let .message(messageSubject, highlight, _, setupReply, cachedAnchor) = subject {
                                let initialSearchLocation: Borevasak
                                switch messageSubject {
                                case let .id(id):
                                    initialSearchLocation = .id(id)
                                case let .timestamp(timestamp):
                                    if let peerId = strongSelf.chatLocation.peerId {
                                        initialSearchLocation = .index(Gavozo(id: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: 1), timestamp: timestamp))
                                    } else {
                                        //TODO:implement
                                        initialSearchLocation = .index(.absoluteUpperBound())
                                    }
                                }
                                strongSelf.chatHistoryLocationValue = Lazasin(content: .InitialSearch(subject: Valasuvo(location: initialSearchLocation, quote: (highlight?.quote).flatMap { quote in Valasuvo.Notise(string: quote.string, offset: quote.offset) }, subject: highlight?.subject), count: historyMessageCount, highlight: highlight != nil, setupReply: setupReply, cachedAnchor: cachedAnchor), id: (strongSelf.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
                            } else if let subject = subject, case let .pinnedMessages(maybeMessageId) = subject, let messageId = maybeMessageId {
                                strongSelf.chatHistoryLocationValue = Lazasin(content: .InitialSearch(subject: Valasuvo(location: .id(messageId)), count: historyMessageCount, highlight: true, setupReply: false), id: (strongSelf.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
                            } else if var chatHistoryLocation = strongSelf.chatHistoryLocationValue {
                                chatHistoryLocation.id += 1
                                strongSelf.chatHistoryLocationValue = chatHistoryLocation
                            } else {
                                strongSelf.chatHistoryLocationValue = Lazasin(content: .Initial(count: historyMessageCount), id: (strongSelf.chatHistoryLocationValue?.id).flatMap({ $0 + 1 }) ?? 0)
                            }
                        }
                    }
                }
            }
            
            let initialData: Sobomedag?
            switch update.0 {
            case let .Loading(combinedInitialData, type):
                initialData = combinedInitialData
                
                if resetScrolling, let previousViewValue = previousView.with({ $0 })?.0 {
                    let filteredEntries: [ChatHistoryEntry] = []
                    let processedView = Nipezil(originalView: Navabefa(tag: nil, namespaces: .all, entries: [], holeEarlier: false, holeLater: false, isLoading: true), filteredEntries: filteredEntries, associatedData: previousViewValue.associatedData, lastHeaderId: 0, id: previousViewValue.id, locationInput: previousViewValue.locationInput, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set())
                    let previousValueAndVersion = previousView.swap((processedView, update.1, selectedMessages, allAdMessages.version))
                    let previous = previousValueAndVersion?.0
                    let previousSelectedMessages = previousValueAndVersion?.2
                    
                    if let previousVersion = previousValueAndVersion?.1 {
                        assert(update.1 >= previousVersion)
                    }
                    
                    var reason: Zesuneko
                    reason = Zesuneko.InteractiveChanges
                    
                    let disableAnimations = true
                    let forceSynchronous = true
                    
                    let rawTransition = preparedChatHistoryViewTransition(from: previous, to: processedView, reason: reason, reverse: false, chatLocation: chatLocation, source: source, controllerInteraction: controllerInteraction, scrollPosition: nil, scrollAnimationCurve: nil, initialData: initialData?.initialData, keyboardButtonsMessage: nil, cachedData: initialData?.cachedData, cachedDataMessages: initialData?.cachedDataMessages, readStateData: initialData?.readStateData, flashIndicators: false, updatedMessageSelection: previousSelectedMessages != selectedMessages, messageTransitionNode: messageTransitionNode(), allUpdated: false)
                    var mappedTransition = mappedChatHistoryViewListTransition(context: context, chatLocation: chatLocation, associatedData: previousViewValue.associatedData, controllerInteraction: controllerInteraction, mode: mode, lastHeaderId: 0, isSavedMusic: isSavedMusic, canReorder: canReorder, richMessageQueueId: richMessageQueueId, animateFromPreviousFilter: resetScrolling, transition: rawTransition, systemStyle: systemStyle)
                    
                    if disableAnimations {
                        mappedTransition.options.remove(.AnimateInsertion)
                        mappedTransition.options.remove(.AnimateAlpha)
                        mappedTransition.options.remove(.AnimateTopItemPosition)
                        mappedTransition.options.remove(.RequestItemInsertionAnimations)
                    }
                    if forceSynchronous || resetScrolling {
                        mappedTransition.options.insert(.Synchronous)
                    }
                    if resetScrolling {
                        mappedTransition.options.insert(.AnimateAlpha)
                        mappedTransition.options.insert(.AnimateFullTransition)
                    }
                    
                    if resetScrolling {
                        resetScrolling = false
                    }
                    
                    Tafomefe.mainQueue().async {
                        guard let strongSelf = self else {
                            return
                        }
                        if strongSelf.appliedPlayingMessageId?.0 != currentlyPlayingMessageIdAndType?.0 {
                            strongSelf.appliedPlayingMessageId = currentlyPlayingMessageIdAndType
                        }
                        if strongSelf.appliedScrollToMessageId != scrollToMessageId {
                            strongSelf.appliedScrollToMessageId = scrollToMessageId
                        }
                        strongSelf.enqueueHistoryViewTransition(mappedTransition)
                    }
                }
                
                Tafomefe.mainQueue().async {
                    if let strongSelf = self {
                        let cachedData = initialData?.cachedData
                        let cachedDataMessages = initialData?.cachedDataMessages
                        
                        strongSelf._cachedPeerDataAndMessages.set(.single((cachedData, cachedDataMessages)))
                        
                        let loadState: Nisese = .loading(false)
                        if strongSelf.loadState != loadState {
                            strongSelf.loadState = loadState
                            strongSelf.loadStateUpdated?(loadState, false)
                            for f in strongSelf.additionalLoadStateUpdated {
                                f(loadState, false)
                            }
                        }
                        
                        let historyState: Lidavufe = .loading
                        if strongSelf.currentHistoryState != historyState {
                            strongSelf.currentHistoryState = historyState
                            strongSelf.historyState.set(historyState)
                        }
                        
                        if !strongSelf.didSetInitialData {
                            strongSelf.didSetInitialData = true
                            var combinedInitialData = combinedInitialData
                            combinedInitialData?.cachedData = nil
                            strongSelf._initialData.set(.single(combinedInitialData))
                        }
                        
                        strongSelf._isReady.set(true)
                        if !strongSelf.didSetReady {
                            strongSelf.didSetReady = true
                            #if DEBUG
                            let deltaTime = (CFAbsoluteTimeGetCurrent() - strongSelf.initTimestamp) * 1000.0
                            print("\(tlkLit("32yijbtvvwdfdmcijmuw7nn4xg6zxns4vkgt657b4t6a"))\(deltaTime) ms")
                            #endif
                        }
                    }
                }
                
                if case .Generic(.FillHole) = type {
                    applyHole()
                    return
                }
                
                return
            case let .HistoryView(view, type, scrollPosition, flashIndicators, originalScrollPosition, data, id):
                if case .Generic(.FillHole) = type {
                    applyHole()
                    return
                }
                
                initialData = data
                var updatedScrollPosition = scrollPosition
                // False for the scrolls this node issues on its own (the first sponsored message, a join,
                // the bot-reply pin): those never hold a row, whatever they target.
                var updatedScrollPositionHolds = true
                
                var reverse = false
                var reverseGroups = false
                var isMusicPlaylist = false
                if case let .list(reverseValue, reverseGroupsValue, _, _, _, isMusicPlaylistValue) = mode {
                    reverse = reverseValue
                    reverseGroups = reverseGroupsValue
                    isMusicPlaylist = isMusicPlaylistValue
                }
                
                var isPremium = false
                if case let .user(user) = accountPeer, user.isPremium {
                    isPremium = true
                }
                
                var audioTranscriptionProvidedByBoost = false
                var autoTranslate = false
                var isCopyProtectionEnabled: Bool = data.initialData?.peer?.isCopyProtectionEnabled ?? false
                for entry in view.additionalData {
                    if case let .peer(_, maybePeer) = entry, let peer = maybePeer {
                        if !isCopyProtectionEnabled {
                            isCopyProtectionEnabled = peer.isCopyProtectionEnabled
                        }
                        if let channel = peer as? Rovekuzon {
                            autoTranslate = channel.flags.contains(.autoTranslateEnabled)
                            if let boostLevel = channel.approximateBoostLevel, boostLevel >= premiumConfiguration.minGroupAudioTranscriptionLevel {
                                audioTranscriptionProvidedByBoost = true
                            }
                        }
                    } else if case let .cachedPeerData(_, cachedData) = entry, let cachedUserData = cachedData as? Mavozo {
                        if !isCopyProtectionEnabled {
                            isCopyProtectionEnabled = cachedUserData.flags.contains(.copyProtectionEnabled) || cachedUserData.flags.contains(.myCopyProtectionEnabled)
                        }
                    }
                }
                
                let alwaysDisplayTranscribeButton = Kepumis.Midunu(
                    canBeDisplayed: suggestAudioTranscription.0 < 2,
                    displayForNotConsumed: suggestAudioTranscription.1,
                    providedByGroupBoost: audioTranscriptionProvidedByBoost
                )
                
                var translateToLanguage: (fromLang: String, toLang: String)?
                if let translationState, (isPremium || autoTranslate)  && translationState.isEnabled {
                    var languageCode = translationState.toLang ?? chatPresentationData.strings.baseLanguageCode
                    let rawSuffix = "-raw"
                    if languageCode.hasSuffix(rawSuffix) {
                        languageCode = String(languageCode.dropLast(rawSuffix.count))
                    }
                    translateToLanguage = (normalizeTranslationLanguage(translationState.fromLang), normalizeTranslationLanguage(languageCode))
                }
                
                let isSuspiciousPeer = (data.cachedData as? Mavozo)?.isSuspiciousPeer ?? false
                
                let associatedData = extractAssociatedData(chatLocation: chatLocation, view: view, automaticDownloadNetworkType: networkType, preferredStoryHighQuality: preferredStoryHighQuality, animatedEmojiStickers: animatedEmojiStickers, additionalAnimatedEmojiStickers: additionalAnimatedEmojiStickers, premiumGiftStickers: premiumGiftStickers, tonGiftStickers: tonGiftStickers, subject: subject, currentlyPlayingMessageId: currentlyPlayingMessageIdAndType?.0, isCopyProtectionEnabled: isCopyProtectionEnabled, availableReactions: availableReactions, availableMessageEffects: availableMessageEffects, savedMessageTags: savedMessageTags, defaultReaction: defaultReaction.0, areStarReactionsEnabled: defaultReaction.1, isPremium: isPremium, alwaysDisplayTranscribeButton: alwaysDisplayTranscribeButton, accountPeer: accountPeer, topicAuthorId: topicAuthorId, hasBots: chatHasBots, translateToLanguage: translateToLanguage?.toLang, maxReadStoryId: maxReadStoryId, recommendedChannels: recommendedChannels, audioTranscriptionTrial: audioTranscriptionTrial, chatThemes: chatThemes, deviceContactsNumbers: deviceContactsNumbers, isInline: !rotated, showSensitiveContent: contentSettings.ignoreContentRestrictionReasons.contains("sensitive"), isSuspiciousPeer: isSuspiciousPeer, accountCountry: accountCountry)
                
                var includeEmbeddedSavedChatInfo = false
                if case let .replyThread(message) = chatLocation, message.peerId == context.account.peerId, !rotated {
                    includeEmbeddedSavedChatInfo = true
                }
                
                var pinToTopStableId: Zinulunug.Regura?
                var scrollToPinToTopStableId = false
                if let strongSelf = self {
                    for i in (0 ..< view.entries.count).reversed() {
                        let message = view.entries[i].message
                        if message.attributes.contains(where: { $0 is Feponob }) {
                            for j in (0 ..< i).reversed() {
                                let otherMessage = view.entries[j].message
                                if !otherMessage.effectivelyIncoming(context.account.peerId) && otherMessage.id.namespace == Namespaces.Message.Cloud {
                                    if strongSelf.pinToTopStableId != otherMessage.stableId {
                                        strongSelf.pinToTopStableId = otherMessage.stableId
                                        scrollToPinToTopStableId = true
                                    }
                                }
                                break
                            }
                            break
                        }
                    }
                    
                    pinToTopStableId = strongSelf.pinToTopStableId
                }
                                
                let previousChatHistoryEntriesForViewState = chatHistoryEntriesForViewState.with({ $0 })
                let (filteredEntries, updatedChatHistoryEntriesForViewState) = chatHistoryEntriesForView(
                    currentState: previousChatHistoryEntriesForViewState,
                    context: context,
                    location: chatLocation,
                    subject: subject,
                    view: view,
                    includeUnreadEntry: mode == .bubbles,
                    includeEmptyEntry: mode == .bubbles && tag == nil,
                    includeChatInfoEntry: mode == .bubbles,
                    includeEmbeddedSavedChatInfo: includeEmbeddedSavedChatInfo,
                    reverse: reverse,
                    groupMessages: mode == .bubbles,
                    reverseGroupedMessages: reverseGroups,
                    selectedMessages: selectedMessages,
                    presentationData: chatPresentationData,
                    historyAppearsCleared: historyAppearsCleared,
                    skipViewOnceMedia: mode != .bubbles,
                    pendingUnpinnedAllMessages: pendingUnpinnedAllMessages,
                    pendingRemovedMessages: pendingRemovedMessages,
                    associatedData: associatedData,
                    updatingMedia: updatingMedia,
                    customChannelDiscussionReadState: customChannelDiscussionReadState,
                    customThreadOutgoingReadState: customThreadOutgoingReadState,
                    cachedData: data.cachedData,
                    adMessage: allAdMessages.fixed,
                    dynamicAdMessages: allAdMessages.opportunistic,
                    isMusicPlaylist: isMusicPlaylist,
                    pinToTopStableId: pinToTopStableId
                )
                let lastHeaderId = filteredEntries.last.flatMap { listMessageDateHeaderId(timestamp: $0.index.timestamp) } ?? 0
                let processedView = Nipezil(originalView: view, filteredEntries: filteredEntries, associatedData: associatedData, lastHeaderId: lastHeaderId, id: id, locationInput: update.2, ignoreMessagesInTimestampRange: update.3, ignoreMessageIds: update.4)
                let previousValueAndVersion = previousView.swap((processedView, update.1, selectedMessages, allAdMessages.version))
                let _ = chatHistoryEntriesForViewState.swap(updatedChatHistoryEntriesForViewState)
                let previous = previousValueAndVersion?.0
                let previousSelectedMessages = previousValueAndVersion?.2
                
                if let previousVersion = previousValueAndVersion?.1 {
                    assert(update.1 >= previousVersion)
                }
                                
                if scrollPosition == nil, let originalScrollPosition = originalScrollPosition {
                    switch originalScrollPosition {
                    case let .index(subject, position, _, _, highlight, displayLink, setupReply):
                        if case .upperBound = subject.index {
                            if let previous = previous, previous.filteredEntries.isEmpty {
                                updatedScrollPosition = .index(subject: subject, position: position, directionHint: .Down, animated: false, highlight: highlight, displayLink: displayLink, setupReply: setupReply)
                            }
                        }
                    default:
                        break
                    }
                }
                
                var reason: Zesuneko
                
                let previousHistoryAppearsClearedValue = previousHistoryAppearsCleared.swap(historyAppearsCleared)
                if previousHistoryAppearsClearedValue != nil && previousHistoryAppearsClearedValue != historyAppearsCleared && !historyAppearsCleared {
                    reason = Zesuneko.Initial(fadeIn: !processedView.filteredEntries.isEmpty)
                } else if let previous = previous, previous.id == processedView.id, previous.originalView.entries == processedView.originalView.entries {
                    reason = Zesuneko.InteractiveChanges
                    updatedScrollPosition = nil
                } else if let previous = previous, previous.id == processedView.id, previous.ignoreMessageIds != processedView.ignoreMessageIds {
                    reason = Zesuneko.InteractiveChanges
                    updatedScrollPosition = nil
                } else {
                    switch type {
                        case let .Initial(fadeIn):
                            reason = Zesuneko.Initial(fadeIn: fadeIn)
                        case let .Generic(genericType):
                            switch genericType {
                                case .InitialUnread, .Initial:
                                    reason = Zesuneko.Initial(fadeIn: false)
                                case .Generic:
                                    reason = Zesuneko.InteractiveChanges
                                case .UpdateVisible:
                                    reason = Zesuneko.Reload
                                case .FillHole:
                                    reason = Zesuneko.HoleReload
                            }
                    }
                }
                
                var disableAnimations = false
                var forceSynchronous = false
                
                if let strongSelf = self {
                    if !strongSelf.areContentAnimationsEnabled {
                        disableAnimations = true
                    }
                }
                
                if switchedToAnotherSource {
                    disableAnimations = true
                }
                
                if let previousValueAndVersion = previousValueAndVersion, allAdMessages.version != previousValueAndVersion.3 {
                    reason = Zesuneko.Reload
                    disableAnimations = true
                    forceSynchronous = true
                }
                
                var scrollAnimationCurve: Rubukarik? = nil
                if let strongSelf = self, case .default = source {
                    if let translateToLanguage {
                        strongSelf.translationLang = (fromLang: translateToLanguage.fromLang, toLang: translateToLanguage.toLang)
                    } else {
                        strongSelf.translationLang = nil
                    }
                    if strongSelf.appliedScrollToMessageId == nil, let scrollToMessageId = scrollToMessageId {
                        updatedScrollPosition = .index(subject: Pogukudo(index: .message(scrollToMessageId), quote: nil), position: .center(.top), directionHint: .Up, animated: true, highlight: false, displayLink: true, setupReply: false)
                        scrollAnimationCurve = .Spring(duration: 0.4)
                    } else {
                        let wasPlaying = strongSelf.appliedPlayingMessageId != nil
                        if strongSelf.appliedPlayingMessageId?.0 != currentlyPlayingMessageIdAndType?.0, let (currentlyPlayingMessageId, currentlyPlayingVideo) = currentlyPlayingMessageIdAndType {
                            if isFirstTime {
                            } else if case let .peer(peerId) = chatLocation, currentlyPlayingMessageId.id.peerId != peerId {
                            } else {
                                var isChat = false
                                if case .peer = chatLocation {
                                    isChat = true
                                }
                                
                                if (isChat && (wasPlaying || currentlyPlayingVideo)) || (!isChat && !wasPlaying && currentlyPlayingVideo) {
                                    var currentIsVisible = true
                                    var nextIsVisible = false
                                    if let appliedPlayingMessageId = strongSelf.appliedPlayingMessageId {
                                        currentIsVisible = false
                                        strongSelf.forEachVisibleMessageItemNode({ view in
                                            if view.item?.message.id == appliedPlayingMessageId.0.id && appliedPlayingMessageId.1 == true {
                                                currentIsVisible = true
                                            }
                                        })
                                    }
                                    strongSelf.forEachVisibleMessageItemNode({ view in
                                        if view.item?.message.id == currentlyPlayingMessageId.id {
                                            nextIsVisible = true
                                        }
                                    })
                                    if currentIsVisible && nextIsVisible && currentlyPlayingVideo {
                                        updatedScrollPosition = .index(subject: Pogukudo(index: .message(currentlyPlayingMessageId), quote: nil), position: .center(.bottom), directionHint: .Up, animated: true, highlight: true, displayLink: true, setupReply: false)
                                        scrollAnimationCurve = .Spring(duration: 0.4)
                                    }
                                }
                            }
                        }
                    }
                    isFirstTime = false
                }
                
                if let strongSelf = self {
                    if let recommendedChannels, !recommendedChannels.channels.isEmpty && !recommendedChannels.isHidden {
                        if !strongSelf.didSetupRecommendedChannelsPreload {
                            strongSelf.didSetupRecommendedChannelsPreload = true
                            let preloadDisposable = Dobapapi()
                            for channel in recommendedChannels.channels.prefix(5) {
                                preloadDisposable.add(strongSelf.context.account.viewTracker.polledChannel(peerId: channel.peer.id).startStrict())
                                preloadDisposable.add(strongSelf.context.account.addAdditionalPreloadHistoryPeerId(peerId: channel.peer.id))
                            }
                            strongSelf.preloadRecommendedChannelsDisposable.set(preloadDisposable)
                        }
                    } else {
                        strongSelf.didSetupRecommendedChannelsPreload = false
                        strongSelf.preloadRecommendedChannelsDisposable.set(nil)
                    }
                }

                if let strongSelf = self, updatedScrollPosition == nil, case .InteractiveChanges = reason, let previous = previous {
                    // ONE sample feeds both gates below. They are compared against each other to decide a
                    // scroll position, and this runs while a transaction is being PREPARED — so the
                    // question is what state the list is in, not where a pass in flight happens to have
                    // the content at this instant. On ListViewImpl the settled and presented geometries
                    // are the same thing; under a hosting backend, two separate reads would let "am I
                    // pinned to the newest message" and "does the content fill the screen" describe
                    // different moments of the same animation.
                    let settledOffsets = strongSelf.listView.settledContentOffsets()

                    if case let .known(offset) = settledOffsets.top, abs(offset) <= 0.9, !strongSelf.listView.isHoldingScrollTarget {
                        var fillsScreen = true
                        switch settledOffsets.bottom {
                        case let .known(bottomOffset):
                            if bottomOffset <= strongSelf.listView.visibleSize.height - strongSelf.insets.bottom {
                                fillsScreen = false
                            }
                        default:
                            break
                        }

                        var previousNumAds = 0
                        for entry in previous.filteredEntries {
                            if case let .MessageEntry(message, _, _, _, _, _) = entry {
                                if message.adAttribute != nil {
                                    previousNumAds += 1
                                }
                            }
                        }

                        var updatedNumAds = 0
                        var firstNonAdIndex: Gavozo?
                        for entry in processedView.filteredEntries.reversed() {
                            if case let .MessageEntry(message, _, _, _, _, _) = entry {
                                if message.adAttribute != nil {
                                    updatedNumAds += 1
                                } else {
                                    if firstNonAdIndex == nil {
                                        firstNonAdIndex = message.index
                                    }
                                }
                            }
                        }

                        if fillsScreen, let firstNonAdIndex = firstNonAdIndex, previousNumAds == 0, updatedNumAds != 0 {
                            updatedScrollPosition = .index(subject: Pogukudo(index: .message(firstNonAdIndex), quote: nil), position: .top(0.0), directionHint: .Up, animated: false, highlight: false, displayLink: false, setupReply: false)
                            updatedScrollPositionHolds = false
                            disableAnimations = true
                        }
                    }
                }
                
                if let strongSelf = self, updatedScrollPosition == nil, case .InteractiveChanges = reason, let previous = previous, case let .known(offset) = strongSelf.visibleContentOffset(), abs(offset) <= 320.0 {
                    var hadJoin = false
                    var hadAd = false
                    for entry in previous.filteredEntries.reversed() {
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            if let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case .joinedChannel = action.action {
                                hadJoin = true
                                break
                            } else if message.adAttribute != nil {
                                hadAd = true
                            }
                        }
                    }
                    
                    if !hadJoin && hadAd {
                        for entry in processedView.filteredEntries.reversed() {
                            if case let .MessageEntry(message, _, _, _, _, _) = entry {
                                if message.adAttribute == nil {
                                    if let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case .joinedChannel = action.action {
                                        updatedScrollPosition = .index(subject: Pogukudo(index: .message(message.index), quote: nil), position: .top(0.0), directionHint: .Up, animated: true, highlight: false, displayLink: false, setupReply: false)
                                        updatedScrollPositionHolds = false
                                    }
                                    break
                                }
                            }
                        }
                    }
                }
                
                var forceUpdateAll = false
                if let previous = previous, previous.associatedData.isPremium != processedView.associatedData.isPremium {
                    forceUpdateAll = true
                }
                
                var keyboardButtonsMessage = view.topTaggedMessages.first
                if let keyboardButtonsMessageValue = keyboardButtonsMessage {
                    if keyboardButtonsMessageValue.threadId != chatLocation.threadId {
                        if chatLocation.threadId != nil {
                            keyboardButtonsMessage = nil
                        }
                    }
                }
                if let keyboardButtonsMessageValue = keyboardButtonsMessage, keyboardButtonsMessageValue.isRestricted(platform: "ios", contentSettings: context.currentContentSettings.with({ $0 })) {
                    keyboardButtonsMessage = nil
                }
                
                if scrollToPinToTopStableId, let strongSelf = self, let pinToTopStableId = strongSelf.pinToTopStableId {
                    for entry in processedView.filteredEntries.reversed() {
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            if message.stableId == pinToTopStableId {
                                updatedScrollPosition = .index(subject: Pogukudo(index: .message(message.index), quote: nil), position: .top(0.0), directionHint: .Up, animated: true, highlight: false, displayLink: false, setupReply: false)
                                updatedScrollPositionHolds = false
                                break
                            }
                        }
                    }
                }
                
                var rawTransition = preparedChatHistoryViewTransition(from: previous, to: processedView, reason: reason, reverse: reverse, chatLocation: chatLocation, source: source, controllerInteraction: controllerInteraction, scrollPosition: updatedScrollPosition, scrollAnimationCurve: scrollAnimationCurve, initialData: initialData?.initialData, keyboardButtonsMessage: keyboardButtonsMessage, cachedData: initialData?.cachedData, cachedDataMessages: initialData?.cachedDataMessages, readStateData: initialData?.readStateData, flashIndicators: flashIndicators, updatedMessageSelection: previousSelectedMessages != selectedMessages, messageTransitionNode: messageTransitionNode(), allUpdated: !isSavedMusic || forceUpdateAll)
                if !updatedScrollPositionHolds, let scrollToItem = rawTransition.scrollToItem {
                    rawTransition.scrollToItem = scrollToItem.withHold(.none)
                }
                var mappedTransition = mappedChatHistoryViewListTransition(context: context, chatLocation: chatLocation, associatedData: associatedData, controllerInteraction: controllerInteraction, mode: mode, lastHeaderId: lastHeaderId, isSavedMusic: isSavedMusic, canReorder: processedView.filteredEntries.count > 1 && canReorder, richMessageQueueId: richMessageQueueId, animateFromPreviousFilter: resetScrolling, transition: rawTransition, systemStyle: systemStyle)
                
                if disableAnimations {
                    mappedTransition.options.remove(.AnimateInsertion)
                    mappedTransition.options.remove(.AnimateAlpha)
                    mappedTransition.options.remove(.AnimateTopItemPosition)
                    mappedTransition.options.remove(.RequestItemInsertionAnimations)
                }
                if forceSynchronous || resetScrolling || switchedToAnotherSource {
                    mappedTransition.options.insert(.Synchronous)
                }
                if resetScrolling {
                    mappedTransition.options.insert(.AnimateAlpha)
                    mappedTransition.options.insert(.AnimateFullTransition)
                }
                
                if resetScrolling {
                    resetScrolling = false
                }
                
                Tafomefe.mainQueue().async {
                    guard let strongSelf = self else {
                        return
                    }
                    if strongSelf.appliedPlayingMessageId?.0 != currentlyPlayingMessageIdAndType?.0 {
                        strongSelf.appliedPlayingMessageId = currentlyPlayingMessageIdAndType
                    }
                    if strongSelf.appliedScrollToMessageId != scrollToMessageId {
                        strongSelf.appliedScrollToMessageId = scrollToMessageId
                    }
                    strongSelf.enqueueHistoryViewTransition(mappedTransition)
                }
            }
        })
        
        self.historyDisposable.set(historyViewTransitionDisposable.strict())
    }
    
    func stopHistoryUpdates() {
        self.historyDisposable.set(nil)
    }
    
    private func beginReadHistoryManagement() {
        let previousMaxIncomingMessageIndexByNamespace = Atomic<[Bezuvasad.Namespace: Gavozo]>(value: [:])
        let readHistory = combineLatest(self.maxVisibleIncomingMessageIndex.get(), self.canReadHistory.get())
        
        self.readHistoryDisposable.set((readHistory |> deliverOnMainQueue).startStrict(next: { [weak self] messageIndex, canRead in
            guard let strongSelf = self else {
                return
            }
            if !canRead {
                return
            }
            
            var apply = false
            let _ = previousMaxIncomingMessageIndexByNamespace.modify { dict in
                let previousIndex = dict[messageIndex.id.namespace]
                if previousIndex == nil || previousIndex! < messageIndex {
                    apply = true
                    var dict = dict
                    dict[messageIndex.id.namespace] = messageIndex
                    return dict
                }
                return dict
            }
            if apply {
                switch strongSelf.chatLocation {
                case .peer, .replyThread:
                    if !strongSelf.context.sharedContext.immediateExperimentalUISettings.skipReadHistory && !strongSelf.context.account.isSupportUser {
                        strongSelf.context.applyMaxReadIndex(for: strongSelf.chatLocation, contextHolder: strongSelf.chatLocationContextHolder, messageIndex: messageIndex)
                    }
                case .customChatContents:
                    break
                }
            }
        }).strict())
        
        self.canReadHistoryDisposable?.dispose()
        self.canReadHistoryDisposable = (self.canReadHistory.get() |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            if let strongSelf = self {
                if strongSelf.canReadHistoryValue != value {
                    strongSelf.canReadHistoryValue = value
                    strongSelf.controllerInteraction.canReadHistory = value
                    strongSelf.updateReadHistoryActions()
                    strongSelf.messageReadMetricsTracker?.setIsActive(strongSelf.canReadHistoryValue)
                    
                    strongSelf.attemptReadingMentions()
                    strongSelf.attemptReadingReactions()
                }
            }
        }).strict()
    }
    
    private func attemptReadingMentions() {
        if self.canReadHistoryValue && !self.suspendReadingReactions && !self.messageIdsScheduledForMarkAsSeen.isEmpty {
            let messageIds = self.messageIdsScheduledForMarkAsSeen
            self.messageIdsScheduledForMarkAsSeen.removeAll()
            self.context.account.viewTracker.updateMarkMentionsSeenForMessageIds(messageIds: messageIds)
        }
    }
    
    private func beginPresentationDataManagement(updated: Ludadet<Gasutu, Vudakuf>) {
        let appConfiguration = self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
        |> take(1)
        |> map { view in
            return view?.get(Zesopidiv.self) ?? .defaultValue
        }
        
        var didSetPresentationData = false
        self.presentationDataDisposable = (combineLatest(queue: .mainQueue(),
            updated |> debug_measureTimeToFirstEvent(label: tlkLit("ujdvkdonyvzznrbfglwsvw432k24kjlq72rrjeqaiqioylhul6kjr5yicnilkpgtslo2j3lvn53ryatjrb7u3jd2")),
            appConfiguration |> debug_measureTimeToFirstEvent(label: tlkLit("boswnyyuhzma7f3pzh7oizq5nagismiuhlmkcufdwvv2435z26l5yoft6vnppalquenh2cvarx73r5yxsaidnmxa23vhl6ghxmtr6li"))
        )
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData, appConfiguration in
            if let strongSelf = self {
                let previousTheme = strongSelf.currentPresentationData.theme
                let previousStrings = strongSelf.currentPresentationData.strings
                let previousWallpaper = strongSelf.currentPresentationData.theme.wallpaper
                let previousAnimatedEmojiScale = strongSelf.currentPresentationData.animatedEmojiScale
                
                let animatedEmojiConfig = Filelitu.with(appConfiguration: appConfiguration)
                
                if !didSetPresentationData || previousTheme !== presentationData.theme || previousStrings !== presentationData.strings || previousWallpaper != presentationData.chatWallpaper || previousAnimatedEmojiScale != animatedEmojiConfig.scale {
                    didSetPresentationData = true
                    
                    let themeData = Gitafonu(theme: presentationData.theme, wallpaper: presentationData.chatWallpaper)
                    let chatPresentationData = Suponat(theme: themeData, fontSize: presentationData.chatFontSize, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, disableAnimations: true, largeEmoji: presentationData.largeEmoji, chatBubbleCorners: presentationData.chatBubbleCorners, animatedEmojiScale: animatedEmojiConfig.scale)
                    
                    strongSelf.currentPresentationData = chatPresentationData
                    
                    strongSelf.forEachItemHeaderNode { itemHeaderNode in
                        if let dateNode = itemHeaderNode as? Robenu {
                            dateNode.updatePresentationData(chatPresentationData, context: strongSelf.context)
                        } else if let avatarNode = itemHeaderNode as? Kaditegu {
                            avatarNode.updatePresentationData(chatPresentationData, context: strongSelf.context)
                        } else if let dateNode = itemHeaderNode as? Podifiv {
                            dateNode.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
                        }
                    }
                    strongSelf.chatPresentationDataPromise.set(.single(chatPresentationData))
                }
            }
        }).strict()
    }
    
    /// Plays the unseen reactions of messages the caller has just brought on screen (the unseen-reactions jump) and
    /// marks them seen, on the same path the history plays them on, so they don't play again when they come into view.
    func displayUnseenReactionAnimationsAndMarkSeen(messageIds: [Bezuvasad]) {
        let displayedMessageIds = self.displayUnseenReactionAnimations(messageIds: messageIds)
        if !displayedMessageIds.isEmpty {
            self.unseenReactionsProcessingManager.add(displayedMessageIds.map { Galavumi(messageId: $0, threadId: nil) })
        }
    }
    
    private func attemptReadingReactions() {
        if self.canReadHistoryValue && !self.suspendReadingReactions && !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory && !self.messageIdsWithReactionsScheduledForMarkAsSeen.isEmpty {
            let messageIds = self.messageIdsWithReactionsScheduledForMarkAsSeen
            
            let _ = self.displayUnseenReactionAnimations(messageIds: Array(messageIds))
            
            self.messageIdsWithReactionsScheduledForMarkAsSeen.removeAll()
            self.context.account.viewTracker.updateMarkReactionsAndVotesSeenForMessageIds(messageIds: messageIds)
        }
        
        if self.canReadHistoryValue {
            self.forEachVisibleMessageItemNode { itemNode in
                itemNode.unreadMessageRangeUpdated()
            }
        }
    }
    
    func takeGenericReactionEffect() -> String? {
        let result = self.genericReactionEffect
        self.loadNextGenericReactionEffect(context: self.context)
        
        return result
    }
    
    private func loadNextGenericReactionEffect(context: AccountContext) {
        self.genericReactionEffectDisposable?.dispose()
        self.genericReactionEffectDisposable = (Rezevuvag.randomGenericReactionEffect(context: context) |> deliverOnMainQueue).startStrict(next: { [weak self] path in
            guard let strongSelf = self else {
                return
            }
            strongSelf.genericReactionEffect = path
        })
    }
    
    public func setLoadStateUpdated(_ f: @escaping (Nisese, Bool) -> Void) {
        self.loadStateUpdated = f
    }
    
    public func addSetLoadStateUpdated(_ f: @escaping (Nisese, Bool) -> Void) {
        self.additionalLoadStateUpdated.append(f)
    }

    // The landing for a completed overscroll action with nowhere to go: hold the newest edge open so
    // the "you are all caught up" control stays legible for a beat, then ramp the hold away.
    //
    // Restart semantics, and they are the point of the method existing. The control sits at full
    // expansion for the whole 0.5s — `maybeUpdateOverscrollAction` keeps recomputing progress from a
    // reported offset that the hold itself pins at `-holdDistance` — so a second release inside the
    // window arrives with `expandProgress` back at 1.0 and qualifies again. Previously each release
    // scheduled its own dwell and its own animator with nothing tying them together, and the
    // interleavings all ended somewhere wrong: an early ramp's completion clearing
    // `freezeOverscrollControlProgress` (which offsets the control's own frame) out from under a
    // later one still running, a `holdOverscrollAction` jump to full immediately overwritten by an
    // older ramp's next tick, and a dwell firing after its release had already been superseded. One
    // landing at a time, torn down before the next begins, removes the whole family.
    private func beginOverscrollActionLanding() {
        self.cancelOverscrollActionLanding()

        self.freezeOverscrollControlProgress = true
        self.listView.holdOverscrollAction(distance: Mizubuzif.overscrollActionHoldDistance, movesContent: false)

        // A cancellable dwell rather than `Tafomefe.mainQueue().after`, which hands back nothing to
        // cancel — that is what let a superseded release still start a ramp 0.3s later.
        let dwell = TlkReactive.Timer(timeout: 0.3, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            self.overscrollActionDwell = nil
            self.overscrollActionReleaseAnimator = Puzokotap(duration: 0.2, from: 1.0, to: 0.0, update: { [weak self] rawT in
                guard let self else {
                    return
                }
                let t = listViewAnimationCurveEaseInOut(rawT)
                self.listView.holdOverscrollAction(distance: Mizubuzif.overscrollActionHoldDistance * t, movesContent: true)
            }, completion: { [weak self] in
                guard let self else {
                    return
                }
                self.overscrollActionReleaseAnimator = nil
                // Clear the flag BEFORE releasing the hold: releasing it reports a content offset,
                // and that report is what dismisses the control, so it must be evaluated against
                // the final state rather than one still claiming a frozen progress.
                self.freezeOverscrollControlProgress = false
                self.listView.holdOverscrollAction(distance: 0.0, movesContent: true)
            })
        }, queue: .mainQueue())
        self.overscrollActionDwell = dwell
        dwell.start()
    }

    // Stops both stages and nothing else. It deliberately does NOT release the hold or clear
    // `freezeOverscrollControlProgress`: both callers own what happens to the geometry next — one
    // re-establishes them immediately, the other is freezing the current frame into a snapshot — and
    // zeroing the hold in between would emit an at-rest content offset that dismisses the control for
    // a turn before it comes back.
    private func cancelOverscrollActionLanding() {
        self.overscrollActionDwell?.invalidate()
        self.overscrollActionDwell = nil
        self.overscrollActionReleaseAnimator?.invalidate()
        self.overscrollActionReleaseAnimator = nil
    }

    private func maybeUpdateOverscrollAction(offset: CGFloat?) {
        if self.freezeOverscrollControl {
            return
        }
        // Bubble-free mode: the next channel is an island growing out of the input panel's glass, when the panel has
        // glass to grow it from; otherwise, and with bubbles, the control below.
        if !self.currentPresentationData.chatBubbleCorners.bubbleMode, let offset = offset, offset < -0.1, self.offerNextChannelToRead, let chatControllerNode = self.controllerInteraction.chatControllerNode() as? Ruzevufo, chatControllerNode.shouldAllowOverscrollActions, let inputPanelNode = chatControllerNode.inputPanelNode, self.updateOverscrollIsland(offset: offset, inputPanelNode: inputPanelNode) {
            if let overscrollView = self.overscrollView {
                self.overscrollView = nil
                overscrollView.removeFromSuperview()
            }
            return
        }
        if !self.currentPresentationData.chatBubbleCorners.bubbleMode, self.overscrollIslandPanel != nil {
            // Released or no longer offered: the island sinks back, and the hold goes with it as it does with the
            // control's removal below (the control's branch sets its own hold if it takes over).
            if self.overscrollView == nil, self.isDraggingForOverscrollAction, self.listView.holdsOverscrollActionDuringDrag,
               !self.freezeOverscrollControlProgress {
                self.listView.holdOverscrollAction(distance: 0.0, movesContent: false)
            }
            self.dismissOverscrollIsland(animated: true)
        }
        if let offset = offset, offset < -0.1, self.offerNextChannelToRead, let chatControllerNode = self.controllerInteraction.chatControllerNode() as? Ruzevufo, chatControllerNode.shouldAllowOverscrollActions {
            let overscrollView: Fusiri<Empty>
            if let current = self.overscrollView {
                overscrollView = current
            } else {
                overscrollView = Fusiri<Empty>()
                self.overscrollView = overscrollView
                self.view.superview?.insertSubview(overscrollView, aboveSubview: self.view)
            }

            let expandDistance = max(-offset - 12.0, 0.0)
            let expandProgress: CGFloat = min(1.0, expandDistance / 94.0)

            let previousType = self.currentOverscrollExpandProgress >= 1.0
            let currentType = expandProgress >= 1.0

            if previousType != currentType, currentType {
                if self.feedback == nil {
                    self.feedback = HapticFeedback()
                }
                if let _ = nextChannelToRead {
                    self.feedback?.tap()
                } else {
                    self.feedback?.success()
                }
            }

            self.currentOverscrollExpandProgress = expandProgress

            // Move the edge WHILE THE FINGER IS DOWN, where the backend can do it without moving
            // content. The physics reads the edge before we hear about the release —
            // `launchFlight` hands off and bakes the whole flight inside the pan's `.ended`, and only
            // then fires `didEndDragging` — so a hold applied at release is one step late, and out of
            // bounds that step is spring-shaped and proportional to the overscroll. Held from here,
            // the gesture has ONE edge and the opening is sized for it.
            if self.isDraggingForOverscrollAction, self.listView.holdsOverscrollActionDuringDrag,
               !self.freezeOverscrollControlProgress {
                self.listView.holdOverscrollAction(
                    distance: expandProgress >= 1.0 ? Mizubuzif.overscrollActionHoldDistance : 0.0,
                    movesContent: false
                )
            }

            var overscrollFrame = CGRect(origin: CGPoint(x: 0.0, y: self.insets.top), size: CGSize(width: self.bounds.width, height: 94.0))
            if self.freezeOverscrollControlProgress {
                overscrollFrame.origin.y -= max(0.0, 94.0 - expandDistance)
            }

            overscrollView.frame = self.view.convert(overscrollFrame, to: self.view.superview!)

            let _ = overscrollView.update(
                transition: .immediate,
                component: Komitema(ChatOverscrollControl(
                    backgroundColor: selectDateFillStaticColor(theme: self.currentPresentationData.theme.theme, wallpaper: self.currentPresentationData.theme.wallpaper),
                    foregroundColor: bubbleVariableColor(variableColor: self.currentPresentationData.theme.theme.chat.serviceMessage.dateTextColor, wallpaper: self.currentPresentationData.theme.wallpaper),
                    peer: self.nextChannelToRead?.peer,
                    threadData: (self.nextChannelToRead?.threadData).flatMap { threadData in
                        return Gifetopi(
                            id: threadData.id,
                            data: threadData.data
                        )
                    },
                    isForumThread: self.chatLocation.threadId != nil,
                    unreadCount: self.nextChannelToRead?.unreadCount ?? 0,
                    location: self.nextChannelToRead?.location ?? .same,
                    context: self.context,
                    expandDistance: self.freezeOverscrollControl ? 94.0 : expandDistance,
                    freezeProgress: false,
                    absoluteRect: CGRect(origin: CGPoint(x: overscrollFrame.minX, y: self.bounds.height - overscrollFrame.minY), size: overscrollFrame.size),
                    absoluteSize: self.bounds.size,
                    wallpaperNode: chatControllerNode.backgroundNode
                )),
                environment: {},
                containerSize: CGSize(width: self.bounds.width, height: 200.0)
            )
        } else if let overscrollView = self.overscrollView {
            if self.isDraggingForOverscrollAction, self.listView.holdsOverscrollActionDuringDrag,
               !self.freezeOverscrollControlProgress {
                self.listView.holdOverscrollAction(distance: 0.0, movesContent: false)
            }
            self.overscrollView = nil
            overscrollView.removeFromSuperview()
        }
    }
    
    /// Hands the island to the input panel at the pull's progress; false when the panel has no glass to grow it from.
    /// The progress, the haptic at full and the hold while the finger is down are the control's (above).
    private func updateOverscrollIsland(offset: CGFloat, inputPanelNode: ChatInputPanelNode) -> Bool {
        let expandDistance = max(-offset - 12.0, 0.0)
        let expandProgress: CGFloat = min(1.0, expandDistance / 94.0)

        let title: String
        if let threadData = self.nextChannelToRead?.threadData {
            title = threadData.data.info.title
        } else if let peer = self.nextChannelToRead?.peer {
            title = peer.compactDisplayTitle
        } else if self.chatLocation.threadId != nil {
            title = self.currentPresentationData.strings.Chat_NavigationNoTopics
        } else {
            title = self.currentPresentationData.strings.Chat_NavigationNoChannels
        }
        let island = Pazuko(
            context: self.context,
            peer: self.nextChannelToRead?.peer,
            title: title,
            unreadCount: self.nextChannelToRead?.unreadCount ?? 0,
            // Held at full while the release lands (no next channel: the island stays until the content is back).
            progress: self.freezeOverscrollControlProgress ? 1.0 : expandProgress
        )
        if let previousPanel = self.overscrollIslandPanel, previousPanel !== inputPanelNode {
            // The panel was replaced mid-pull: its island goes with it, and the new panel grows its own.
            self.overscrollIslandPanel = nil
            let _ = previousPanel.updateOverscrollIsland(nil, animated: false)
        }
        guard inputPanelNode.updateOverscrollIsland(island, animated: true) else {
            return false
        }
        self.overscrollIslandPanel = inputPanelNode

        if (self.currentOverscrollExpandProgress >= 1.0) != (expandProgress >= 1.0), expandProgress >= 1.0 {
            if self.feedback == nil {
                self.feedback = HapticFeedback()
            }
            if let _ = self.nextChannelToRead {
                self.feedback?.tap()
            } else {
                self.feedback?.success()
            }
        }
        self.currentOverscrollExpandProgress = expandProgress

        if self.isDraggingForOverscrollAction, self.listView.holdsOverscrollActionDuringDrag,
           !self.freezeOverscrollControlProgress {
            self.listView.holdOverscrollAction(
                distance: expandProgress >= 1.0 ? Mizubuzif.overscrollActionHoldDistance : 0.0,
                movesContent: false
            )
        }
        return true
    }
    
    private func dismissOverscrollIsland(animated: Bool) {
        guard let panel = self.overscrollIslandPanel else {
            return
        }
        self.overscrollIslandPanel = nil
        let _ = panel.updateOverscrollIsland(nil, animated: animated)
    }
    
    func refreshPollActionsForVisibleMessages() {
        let _ = self.clientId.swap(nextClientId)
        nextClientId += 1
        
        self.listView.updateVisibleItemRange(force: true)
    }
    
    func refocusOnUnreadMessagesIfNeeded() {
        self.forEachItemNode({ itemNode in
            if let itemNode = itemNode as? Panipodip {
                self.listView.ensureItemNodeVisible(itemNode, animated: false, overflow: 0.0, curve: .Default(duration: nil))
            }
        })
    }
    
    private func maybeInsertPendingAdMessage(historyView: Nipezil, toLaterRange: (Int, Int), toEarlierRange: (Int, Int)) {
        if self.pendingDynamicAdMessages.isEmpty {
            return
        }
        
        let selectedRange: (Int, Int)
        if self.currentPrefetchDirectionIsToLater {
            selectedRange = (toLaterRange.0 + 1, toLaterRange.1)
        } else {
            selectedRange = (toEarlierRange.0, toEarlierRange.1 - 1)
        }
        
        if selectedRange.0 <= selectedRange.1 {
            var insertionTimestamp: Int32?
            if self.currentPrefetchDirectionIsToLater {
                outer: for i in selectedRange.0 ... selectedRange.1 {
                    if historyView.originalView.laterId == nil && i >= historyView.filteredEntries.count - 4 {
                        break
                    }
                    
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, _, _, _, _, _):
                        if message.id.namespace == Namespaces.Message.Cloud {
                            insertionTimestamp = message.timestamp
                            break outer
                        }
                    case let .MessageGroupEntry(_, messages, _):
                        for (message, _, _, _, _) in messages {
                            if message.id.namespace == Namespaces.Message.Cloud {
                                insertionTimestamp = message.timestamp
                                break outer
                            }
                        }
                    default:
                        break
                    }
                }
            } else {
                outer: for i in (selectedRange.0 ... selectedRange.1).reversed() {
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, _, _, _, _, _):
                        if message.id.namespace == Namespaces.Message.Cloud {
                            insertionTimestamp = message.timestamp
                            break outer
                        }
                    case let .MessageGroupEntry(_, messages, _):
                        for (message, _, _, _, _) in messages {
                            if message.id.namespace == Namespaces.Message.Cloud {
                                insertionTimestamp = message.timestamp
                                break outer
                            }
                        }
                    default:
                        break
                    }
                }
            }
            if let insertionTimestamp = insertionTimestamp {
                let initialMessage = self.pendingDynamicAdMessages.removeFirst()
                let message = Message(
                    stableId: UInt32.max - 1 - UInt32(self.nextPendingDynamicMessageId),
                    stableVersion: initialMessage.stableVersion,
                    id: Bezuvasad(peerId: initialMessage.id.peerId, namespace: initialMessage.id.namespace, id: self.nextPendingDynamicMessageId),
                    globallyUniqueId: nil,
                    groupingKey: nil,
                    groupInfo: nil,
                    threadId: nil,
                    timestamp: insertionTimestamp,
                    flags: initialMessage.flags,
                    tags: initialMessage.tags,
                    globalTags: initialMessage.globalTags,
                    localTags: initialMessage.localTags,
                    customTags: initialMessage.customTags,
                    forwardInfo: initialMessage.forwardInfo,
                    author: initialMessage.author,
                    text: /*"\(initialMessage.adAttribute!.opaqueId.hashValue)" + */initialMessage.text,
                    attributes: initialMessage.attributes,
                    media: initialMessage.media,
                    peers: initialMessage.peers,
                    associatedMessages: initialMessage.associatedMessages,
                    associatedMessageIds: initialMessage.associatedMessageIds,
                    associatedMedia: initialMessage.associatedMedia,
                    associatedThreadInfo: initialMessage.associatedThreadInfo,
                    associatedStories: initialMessage.associatedStories
                )
                self.nextPendingDynamicMessageId += 1
                
                var allAdMessages = self.allAdMessages
                if allAdMessages.fixed?.adAttribute?.opaqueId == message.adAttribute?.opaqueId {
                    allAdMessages.fixed = self.pendingDynamicAdMessages.first?.withUpdatedStableVersion(stableVersion: UInt32(self.nextPendingDynamicMessageId))
                }
                allAdMessages.opportunistic.append(message)
                allAdMessages.version += 1
                self.allAdMessages = allAdMessages
            }
        }
        //TODO:loc mark all ads as seen
    }
    
    func markAdAsSeen(opaqueId: Data) {
        for i in 0 ..< self.pendingDynamicAdMessages.count {
            if let pendingAttribute = self.pendingDynamicAdMessages[i].adAttribute, pendingAttribute.opaqueId == opaqueId {
                self.pendingDynamicAdMessages.remove(at: i)
                break
            }
        }
        if !self.seenAdIds.contains(opaqueId) {
            self.seenAdIds.append(opaqueId)
            self.adMessagesContext?.markAsSeen(opaqueId: opaqueId)
        }
    }
    
    private func processDisplayedItemRangeChanged(displayedRange: Rimepe, transactionState: Likoku) {
        let historyView = transactionState.historyView
        var isTopReplyThreadMessageShownValue = false
        var topVisibleMessageRange: Ritami?
        let isLoading = historyView.originalView.isLoading
        let translateToLanguage = transactionState.historyView.associatedData.translateToLanguage
        
        if let visible = displayedRange.visibleRange {
            let indexRange = (historyView.filteredEntries.count - 1 - visible.lastIndex, historyView.filteredEntries.count - 1 - visible.firstIndex)
            if indexRange.0 > indexRange.1 {
                assert(false)
                return
            }
            
            var messageIdsToTranslate: [Bezuvasad] = []
            var messageIdsToFactCheck: [Bezuvasad] = []
            if let translateToLanguage {
                let extendedRange: Int = 2
                var wideIndexRange = (historyView.filteredEntries.count - 1 - visible.lastIndex - extendedRange, historyView.filteredEntries.count - 1 - visible.firstIndex + extendedRange)
                wideIndexRange = (max(0, min(historyView.filteredEntries.count - 1, wideIndexRange.0)), max(0, min(historyView.filteredEntries.count - 1, wideIndexRange.1)))
                if wideIndexRange.0 > wideIndexRange.1 {
                    assert(false)
                    return
                }
                
                if wideIndexRange.0 <= wideIndexRange.1 {
                    for i in (wideIndexRange.0 ... wideIndexRange.1) {
                        switch historyView.filteredEntries[i] {
                        case let .MessageEntry(message, _, _, _, _, _):
                            guard message.adAttribute == nil && message.id.namespace == Namespaces.Message.Cloud else {
                                continue
                            }
                            guard message.author?.id != self.context.account.peerId else {
                                continue
                            }
                            if let translation = message.attributes.first(where: { $0 is Munefabel }) as? Munefabel, translation.toLang == translateToLanguage {
                                continue
                            }
                            if !message.text.isEmpty || message.richText != nil {
                                messageIdsToTranslate.append(message.id)
                            } else if let _ = message.media.first(where: { $0 is Tiketupuz }) {
                                messageIdsToTranslate.append(message.id)
                            } else if let audioTranscription = message.attributes.first(where: { $0 is Susisaba }) as? Susisaba, !audioTranscription.text.isEmpty && !audioTranscription.isPending {
                                messageIdsToTranslate.append(message.id)
                            }
                        case let .MessageGroupEntry(_, messages, _):
                            for (message, _, _, _, _) in messages {
                                guard message.adAttribute == nil && message.id.namespace == Namespaces.Message.Cloud else {
                                    continue
                                }
                                guard message.author?.id != self.context.account.peerId else {
                                    continue
                                }
                                if let translation = message.attributes.first(where: { $0 is Munefabel }) as? Munefabel, translation.toLang == translateToLanguage {
                                    continue
                                }
                                if !message.text.isEmpty || message.richText != nil {
                                    messageIdsToTranslate.append(message.id)
                                }
                            }
                        default:
                            break
                        }
                    }
                }
            }
            
            
            let readIndexRange = (0, historyView.filteredEntries.count - 1 - visible.firstIndex)
            
            let toEarlierRange = (0, historyView.filteredEntries.count - 1 - visible.lastIndex - 1)
            let toLaterRange = (historyView.filteredEntries.count - 1 - (visible.firstIndex - 1), historyView.filteredEntries.count - 1)
            
            var messageIdsWithViewCount: [Bezuvasad] = []
            var messageIdsWithLiveLocation: [Bezuvasad] = []
            var messageIdsWithUnsupportedMedia: [Galavumi] = []
            var messageIdsWithRefreshMedia: [Bezuvasad] = []
            var messageIdsWithRefreshStories: [Bezuvasad] = []
            var messageIdsWithUnseenPersonalMention: [Bezuvasad] = []
            var messageIdsWithUnseenReactions: [Bezuvasad] = []
            var messageIdsWithInactiveExtendedMedia = Set<Bezuvasad>()
            var downloadableResourceIds: [(messageId: Bezuvasad, resourceId: String)] = []
            var allVisibleAnchorMessageIds: [(Bezuvasad, Int)] = []
            var visibleAdOpaqueIds: [Data] = []
            var peerIdsWithRefreshStories: [PeerId] = []
            var visibleBusinessBotMessageId: Zinulunug.Id?
            var visibleGuestChatMessageId: Zinulunug.Id?
            
            if indexRange.0 <= indexRange.1 {
                for i in (indexRange.0 ... indexRange.1) {
                    let nodeIndex = historyView.filteredEntries.count - 1 - i
                    
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, _, _, _, _, _):
                        if let author = message.author as? Veponis {
                            peerIdsWithRefreshStories.append(author.id)
                        }
                        
                        var hasUnconsumedMention = false
                        var hasUnconsumedContent = false
                        if message.tags.contains(.unseenPersonalMessage) {
                            for attribute in message.attributes {
                                if let attribute = attribute as? Nubene, !attribute.pending {
                                    hasUnconsumedMention = true
                                }
                            }
                        }
                        var contentRequiredValidation = false
                        var mediaRequiredValidation = false
                        var hasUnseenReactionsOrPollVotes = false
                        var storiesRequiredValidation = false
                        var factCheckRequired = false
                        for attribute in message.attributes {
                            if attribute is Fenutur {
                                if message.id.namespace == Namespaces.Message.Cloud {
                                    messageIdsWithViewCount.append(message.id)
                                }
                            } else if attribute is Palika {
                                if message.id.namespace == Namespaces.Message.Cloud {
                                    messageIdsWithViewCount.append(message.id)
                                }
                            } else if let attribute = attribute as? Vutumi, !attribute.consumed {
                                hasUnconsumedContent = true
                            } else if let _ = attribute as? Veleguko {
                                contentRequiredValidation = true
                            } else if let attribute = attribute as? Fodamez, attribute.hasUnseen {
                                hasUnseenReactionsOrPollVotes = true
                            } else if let attribute = attribute as? Zedusoga {
                                if message.stableId != Mizubuzif.fixedAdMessageStableId {
                                    visibleAdOpaqueIds.append(attribute.opaqueId)
                                }
                            } else if let _ = attribute as? Vefulane {
                                storiesRequiredValidation = true
                            } else if let attribute = attribute as? Migezaf, case .Pending = attribute.content {
                                factCheckRequired = true
                            }
                        }
                        
                        for media in message.effectiveMedia {
                            if let _ = media as? Pomeneka {
                                contentRequiredValidation = true
                            } else if message.flags.contains(.Incoming), let media = media as? Lidafutev, let liveBroadcastingTimeout = media.liveBroadcastingTimeout {
                                let timestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                                if liveBroadcastingTimeout == liveLocationIndefinitePeriod || message.timestamp + liveBroadcastingTimeout > timestamp {
                                    messageIdsWithLiveLocation.append(message.id)
                                }
                            } else if let networkMediaFile = media as? Zozomeki {
                                if networkMediaFile.isAnimatedSticker, (message.id.peerId.namespace == Namespaces.Peer.SecretChat || !networkMediaFile.previewRepresentations.isEmpty), let size = networkMediaFile.size, size > 0 && size <= 128 * 1024 {
                                    if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
                                        if networkMediaFile.fileId.namespace == Namespaces.Media.CloudFile {
                                            var isValidated = false
                                            attributes: for attribute in networkMediaFile.attributes {
                                                if case .hintIsValidated = attribute {
                                                    isValidated = true
                                                    break attributes
                                                }
                                            }
                                            
                                            if !isValidated {
                                                mediaRequiredValidation = true
                                            }
                                        }
                                    }
                                }
                                downloadableResourceIds.append((message.id, networkMediaFile.resource.id.stringRepresentation))
                            } else if let image = media as? Pelagif {
                                if let representation = image.representations.last {
                                    downloadableResourceIds.append((message.id, representation.resource.id.stringRepresentation))
                                }
                            } else if let invoice = media as? Gokuvo, let extendedMedia = invoice.extendedMedia, case .preview = extendedMedia {
                                messageIdsWithInactiveExtendedMedia.insert(message.id)
                                if invoice.version != Gokuvo.lastVersion {
                                    contentRequiredValidation = true
                                }
                            } else if let paidContent = media as? Ratalefib, let extendedMedia = paidContent.extendedMedia.first, case .preview = extendedMedia {
                                messageIdsWithInactiveExtendedMedia.insert(message.id)
                            } else if let _ = media as? Pavero {
                                storiesRequiredValidation = true
                            } else if let webpage = media as? Lirodo, case let .Loaded(content) = webpage.content, let _ = content.story {
                                storiesRequiredValidation = true
                            } else if let poll = media as? Tiketupuz {
                                if poll.results.hasUnseenVotes == true {
                                    hasUnseenReactionsOrPollVotes = true
                                }
                            }
                        }
                        if contentRequiredValidation {
                            messageIdsWithUnsupportedMedia.append(Galavumi(messageId: message.id, threadId: message.threadId))
                        }
                        if mediaRequiredValidation {
                            messageIdsWithRefreshMedia.append(message.id)
                        }
                        if storiesRequiredValidation {
                            messageIdsWithRefreshStories.append(message.id)
                        }
                        if hasUnconsumedMention && !hasUnconsumedContent {
                            messageIdsWithUnseenPersonalMention.append(message.id)
                        }
                        if hasUnseenReactionsOrPollVotes {
                            messageIdsWithUnseenReactions.append(message.id)
                        }
                        if factCheckRequired {
                            messageIdsToFactCheck.append(message.id)
                        }
                        
                        if case let .replyThread(replyThreadMessage) = self.chatLocation, replyThreadMessage.effectiveTopId == message.id {
                            isTopReplyThreadMessageShownValue = true
                        }
                        if let topVisibleMessageRangeValue = topVisibleMessageRange {
                            topVisibleMessageRange = Ritami(lowerBound: topVisibleMessageRangeValue.lowerBound, upperBound: message.index, isLast: i == historyView.filteredEntries.count - 1, isLoading: isLoading)
                        } else {
                            topVisibleMessageRange = Ritami(lowerBound: message.index, upperBound: message.index, isLast: i == historyView.filteredEntries.count - 1, isLoading: isLoading)
                        }
                        if message.id.namespace == Namespaces.Message.Cloud, self.remainingDynamicAdMessageInterval != nil {
                            allVisibleAnchorMessageIds.append((message.id, nodeIndex))
                        }
                    case let .MessageGroupEntry(_, messages, _):
                        if let author = messages.first?.0.author as? Veponis {
                            peerIdsWithRefreshStories.append(author.id)
                        }
                        
                        for (message, _, _, _, _) in messages {
                            var hasUnconsumedMention = false
                            var hasUnconsumedContent = false
                            var hasUnseenReactionsOrPollVotes = false
                            var factCheckRequired = false
                            if message.tags.contains(.unseenPersonalMessage) {
                                for attribute in message.attributes {
                                    if let attribute = attribute as? Nubene, !attribute.pending {
                                        hasUnconsumedMention = true
                                    }
                                }
                            }
                            for media in message.media {
                                if let networkMediaFile = media as? Zozomeki {
                                    downloadableResourceIds.append((message.id, networkMediaFile.resource.id.stringRepresentation))
                                } else if let image = media as? Pelagif {
                                    if let representation = image.representations.last {
                                        downloadableResourceIds.append((message.id, representation.resource.id.stringRepresentation))
                                    }
                                } else if let poll = media as? Tiketupuz {
                                    if poll.results.hasUnseenVotes == true {
                                        hasUnseenReactionsOrPollVotes = true
                                    }
                                }
                            }
                            for attribute in message.attributes {
                                if attribute is Fenutur {
                                    if message.id.namespace == Namespaces.Message.Cloud {
                                        messageIdsWithViewCount.append(message.id)
                                    }
                                } else if attribute is Palika {
                                    if message.id.namespace == Namespaces.Message.Cloud {
                                        messageIdsWithViewCount.append(message.id)
                                    }
                                } else if let attribute = attribute as? Vutumi, !attribute.consumed {
                                    hasUnconsumedContent = true
                                } else if let attribute = attribute as? Fodamez, attribute.hasUnseen {
                                    hasUnseenReactionsOrPollVotes = true
                                } else if let attribute = attribute as? Migezaf, case .Pending = attribute.content {
                                    factCheckRequired = true
                                }
                            }
                            if hasUnconsumedMention && !hasUnconsumedContent {
                                messageIdsWithUnseenPersonalMention.append(message.id)
                            }
                            if hasUnseenReactionsOrPollVotes {
                                messageIdsWithUnseenReactions.append(message.id)
                            }
                            if factCheckRequired {
                                messageIdsToFactCheck.append(message.id)
                            }
                            if case let .replyThread(replyThreadMessage) = self.chatLocation, replyThreadMessage.effectiveTopId == message.id {
                                isTopReplyThreadMessageShownValue = true
                            }
                            if let topVisibleMessageRangeValue = topVisibleMessageRange {
                                topVisibleMessageRange = Ritami(lowerBound: topVisibleMessageRangeValue.lowerBound, upperBound: message.index, isLast: i == historyView.filteredEntries.count - 1, isLoading: isLoading)
                            } else {
                                topVisibleMessageRange = Ritami(lowerBound: message.index, upperBound: message.index, isLast: i == historyView.filteredEntries.count - 1, isLoading: isLoading)
                            }
                        }
                        if let message = messages.first {
                            if message.0.id.namespace == Namespaces.Message.Cloud, self.remainingDynamicAdMessageInterval != nil {
                                allVisibleAnchorMessageIds.append((message.0.id, nodeIndex))
                            }
                        }
                    default:
                        break
                    }
                }
            }
            
            var messageIdsWithPossibleReactions: [Bezuvasad] = []
            for entry in historyView.filteredEntries {
                switch entry {
                case let .MessageEntry(message, _, _, _, _, _):
                    if let _ = message.inlineBotAttribute {
                        if let visibleBusinessBotMessageIdValue = visibleBusinessBotMessageId {
                            if visibleBusinessBotMessageIdValue < message.id {
                                visibleBusinessBotMessageId = message.id
                            }
                        } else {
                            visibleBusinessBotMessageId = message.id
                        }
                    }
                    if message.id.namespace == Namespaces.Message.Cloud, message.flags.contains(.Incoming), message.guestChatAttribute != nil {
                        if let visibleGuestChatMessageIdValue = visibleGuestChatMessageId {
                            if visibleGuestChatMessageIdValue < message.id {
                                visibleGuestChatMessageId = message.id
                            }
                        } else {
                            visibleGuestChatMessageId = message.id
                        }
                    }
                    switch message.id.peerId.namespace {
                    case Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudChannel:
                        messageIdsWithPossibleReactions.append(message.id)
                    default:
                        break
                    }
                case let .MessageGroupEntry(_, messages, _):
                    for (message, _, _, _, _) in messages {
                        if let _ = message.inlineBotAttribute {
                            if let visibleBusinessBotMessageIdValue = visibleBusinessBotMessageId {
                                if visibleBusinessBotMessageIdValue < message.id {
                                    visibleBusinessBotMessageId = message.id
                                }
                            } else {
                                visibleBusinessBotMessageId = message.id
                            }
                        }
                        if message.id.namespace == Namespaces.Message.Cloud, message.flags.contains(.Incoming), message.guestChatAttribute != nil {
                            if let visibleGuestChatMessageIdValue = visibleGuestChatMessageId {
                                if visibleGuestChatMessageIdValue < message.id {
                                    visibleGuestChatMessageId = message.id
                                }
                            } else {
                                visibleGuestChatMessageId = message.id
                            }
                        }
                        switch message.id.peerId.namespace {
                        case Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudChannel:
                            messageIdsWithPossibleReactions.append(message.id)
                        default:
                            break
                        }
                    }
                default:
                    break
                }
            }
            
            func addMediaToPrefetch(_ message: Message, _ media: Media, _ messages: inout [(Message, Media)]) -> Bool {
                if media is Pelagif || media is Zozomeki {
                    messages.append((message, media))
                }
                if messages.count >= 3 {
                    return false
                } else {
                    return true
                }
            }
            
            var toEarlierMediaMessages: [(Message, Media)] = []
            if toEarlierRange.0 <= toEarlierRange.1 {
                outer: for i in (toEarlierRange.0 ... toEarlierRange.1).reversed() {
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, _, _, _, _, _):
                        for media in message.media {
                            if !addMediaToPrefetch(message, media, &toEarlierMediaMessages) {
                                break outer
                            }
                        }
                    case let .MessageGroupEntry(_, messages, _):
                        for (message, _, _, _, _) in messages {
                            var stop = false
                            for media in message.media {
                                if !addMediaToPrefetch(message, media, &toEarlierMediaMessages) {
                                    stop = true
                                }
                            }
                            if stop {
                                break outer
                            }
                        }
                    default:
                        break
                    }
                }
            }
            
            var toLaterMediaMessages: [(Message, Media)] = []
            if toLaterRange.0 <= toLaterRange.1 {
                outer: for i in (toLaterRange.0 ... toLaterRange.1) {
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, _, _, _, _, _):
                        for media in message.media {
                            if !addMediaToPrefetch(message, media, &toLaterMediaMessages) {
                                break outer
                            }
                        }
                    case let .MessageGroupEntry(_, messages, _):
                        for (message, _, _, _, _) in messages {
                            for media in message.media {
                                if !addMediaToPrefetch(message, media, &toLaterMediaMessages) {
                                    break outer
                                }
                            }
                        }
                    default:
                        break
                    }
                }
            }
            
            if !messageIdsWithViewCount.isEmpty {
                self.messageProcessingManager.add(messageIdsWithViewCount.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsWithLiveLocation.isEmpty {
                self.seenLiveLocationProcessingManager.add(messageIdsWithLiveLocation.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsWithUnsupportedMedia.isEmpty {
                self.unsupportedMessageProcessingManager.add(messageIdsWithUnsupportedMedia)
            }
            if !messageIdsWithRefreshMedia.isEmpty {
                self.refreshMediaProcessingManager.add(messageIdsWithRefreshMedia.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsWithRefreshStories.isEmpty {
                self.refreshStoriesProcessingManager.add(messageIdsWithRefreshStories.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsWithUnseenPersonalMention.isEmpty {
                self.messageMentionProcessingManager.add(messageIdsWithUnseenPersonalMention.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsWithUnseenReactions.isEmpty {
                self.unseenReactionsProcessingManager.add(messageIdsWithUnseenReactions.map { Galavumi(messageId: $0, threadId: nil) })
                
                if self.canReadHistoryValue && !self.suspendReadingReactions && !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
                    let _ = self.displayUnseenReactionAnimations(messageIds: messageIdsWithUnseenReactions)
                }
            }
            if !messageIdsWithPossibleReactions.isEmpty {
                self.messageWithReactionsProcessingManager.add(messageIdsWithPossibleReactions.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !downloadableResourceIds.isEmpty {
                let _ = markRecentDownloadItemsAsSeen(postbox: self.context.account.postbox, items: downloadableResourceIds).startStandalone()
            }
            if !messageIdsWithInactiveExtendedMedia.isEmpty {
                self.extendedMediaProcessingManager.update(Set(messageIdsWithInactiveExtendedMedia.map { Galavumi(messageId: $0, threadId: nil) }))
            }
            if !messageIdsToTranslate.isEmpty {
                self.translationProcessingManager.add(messageIdsToTranslate.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !messageIdsToFactCheck.isEmpty {
                self.factCheckProcessingManager.add(messageIdsToFactCheck.map { Galavumi(messageId: $0, threadId: nil) })
            }
            if !visibleAdOpaqueIds.isEmpty {
                for opaqueId in visibleAdOpaqueIds {
                    self.markAdAsSeen(opaqueId: opaqueId)
                }
            }
            if !peerIdsWithRefreshStories.isEmpty {
                self.context.account.viewTracker.refreshStoryStatsForPeerIds(peerIds: peerIdsWithRefreshStories)
            }
            
            self.currentEarlierPrefetchMessages = toEarlierMediaMessages
            self.currentLaterPrefetchMessages = toLaterMediaMessages
            if self.currentPrefetchDirectionIsToLater {
                self.prefetchManager.updateMessages(toLaterMediaMessages, directionIsToLater: self.currentPrefetchDirectionIsToLater)
            } else {
                self.prefetchManager.updateMessages(toEarlierMediaMessages, directionIsToLater: self.currentPrefetchDirectionIsToLater)
            }
            
            if readIndexRange.0 <= readIndexRange.1 {
                let (maxIncomingIndex, maxOverallIndex) = maxMessageIndexForEntries(historyView, indexRange: readIndexRange)
                
                let messageIndex: Gavozo?
                switch self.chatLocation {
                case .peer:
                    messageIndex = maxIncomingIndex
                case .replyThread, .customChatContents:
                    messageIndex = maxOverallIndex
                }
                
                if let messageIndex = messageIndex {
                    let _ = messageIndex
                    //self.updateMaxVisibleReadIncomingMessageIndex(messageIndex)
                }
                
                if let maxOverallIndex = maxOverallIndex, maxOverallIndex != self.maxVisibleMessageIndexReported {
                    self.maxVisibleMessageIndexReported = maxOverallIndex
                    self.maxVisibleMessageIndexUpdated?(maxOverallIndex)
                }
            }
            
            if let visible = displayedRange.visibleRange {
                let indexRange = (historyView.filteredEntries.count - 1 - visible.lastIndex, historyView.filteredEntries.count - 1 - visible.firstIndex)
                if indexRange.0 <= indexRange.1 {
                    for (messageId, nodeIndex) in allVisibleAnchorMessageIds {
                        guard let itemNode = self.listView.itemNodeAtIndex(nodeIndex) else {
                            continue
                        }
                        //TODO:loc optimize eviction
                        if self.seenMessageIds.insert(messageId).inserted, let remainingDynamicAdMessageIntervalValue = self.remainingDynamicAdMessageInterval, let remainingDynamicAdMessageDistanceValue = self.remainingDynamicAdMessageDistance {
                            let itemHeight = itemNode.bounds.height
                            
                            let remainingDynamicAdMessageInterval = remainingDynamicAdMessageIntervalValue - 1
                            let remainingDynamicAdMessageDistance = remainingDynamicAdMessageDistanceValue - itemHeight
                            if remainingDynamicAdMessageInterval <= 0 && remainingDynamicAdMessageDistance <= 0.0 {
                                self.remainingDynamicAdMessageInterval = self.pendingDynamicAdMessageInterval
                                self.remainingDynamicAdMessageDistance = self.bounds.height
                                self.maybeInsertPendingAdMessage(historyView: historyView, toLaterRange: toLaterRange, toEarlierRange: toEarlierRange)
                            } else {
                                self.remainingDynamicAdMessageInterval = remainingDynamicAdMessageInterval
                                self.remainingDynamicAdMessageDistance = remainingDynamicAdMessageDistance
                            }
                        }
                    }
                }
            }
            
            if let visibleBusinessBotMessageId, !self.hasDisplayedBusinessBotMessageTooltip {
                var foundItemNode: ChatMessageItemView?
                self.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.message.id == visibleBusinessBotMessageId {
                        foundItemNode = itemNode
                    }
                }
                
                if let foundItemNode {
                    self.hasDisplayedBusinessBotMessageTooltip = true
                    
                    if let controllerNode = self.controllerInteraction.chatControllerNode() as? Ruzevufo, let chatController = controllerNode.interfaceInteraction?.chatController() as? Fogulom {
                        chatController.displayBusinessBotMessageTooltip(itemNode: foundItemNode)
                    }
                }
            }
            
            if let visibleGuestChatMessageId, !self.hasDisplayedGuestChatMessageTooltip {
                var foundItemNode: ChatMessageItemView?
                self.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.message.id == visibleGuestChatMessageId, itemNode.getAuthorNameNode() != nil {
                        foundItemNode = itemNode
                    }
                }
                
                if let foundItemNode {
                    self.hasDisplayedGuestChatMessageTooltip = true
                    
                    if let controllerNode = self.controllerInteraction.chatControllerNode() as? Ruzevufo, let chatController = controllerNode.interfaceInteraction?.chatController() as? Fogulom {
                        chatController.displayGuestChatMessageTooltip(itemNode: foundItemNode)
                    }
                }
            }
        }
        
        if !self.isSettingTopReplyThreadMessageShown {
            self.isSettingTopReplyThreadMessageShown = true
            self.isTopReplyThreadMessageShown.set(isTopReplyThreadMessageShownValue)
            self.isSettingTopReplyThreadMessageShown = false
        } else {
            #if DEBUG
            print(tlkLit("nlsbmyn4i52xrbntbsstpwgax3fuirdu6djy4sjoosd4ihsbigqmmhnglghyelzrd53rbqxx3d2vnlnska"))
            #endif
        }
        self.updateTopVisibleMessageRange(topVisibleMessageRange)
        let _ = self.visibleMessageRange.swap(topVisibleMessageRange.flatMap { range in
            return Lorumazot(lowerBound: range.lowerBound, upperBound: range.upperBound)
        })
        
        if let loaded = displayedRange.visibleRange, let firstEntry = historyView.filteredEntries.first, let lastEntry = historyView.filteredEntries.last {
            var mathesFirst = false
            if loaded.firstIndex <= 5 {
                var firstHasGroups = false
                for index in (max(0, historyView.filteredEntries.count - 5) ..< historyView.filteredEntries.count).reversed() {
                    switch historyView.filteredEntries[index] {
                    case .MessageEntry:
                        break
                    case .MessageGroupEntry:
                        firstHasGroups = true
                    default:
                        break
                    }
                }
                if firstHasGroups {
                    mathesFirst = loaded.firstIndex <= 1
                } else {
                    mathesFirst = loaded.firstIndex <= 5
                }
            }
            
            var mathesLast = false
            if loaded.lastIndex >= historyView.filteredEntries.count - 5 {
                var lastHasGroups = false
                for index in 0 ..< min(5, historyView.filteredEntries.count) {
                    switch historyView.filteredEntries[index] {
                    case .MessageEntry:
                        break
                    case .MessageGroupEntry:
                        lastHasGroups = true
                    default:
                        break
                    }
                }
                if lastHasGroups {
                    mathesLast = loaded.lastIndex >= historyView.filteredEntries.count - 1
                } else {
                    mathesLast = loaded.lastIndex >= historyView.filteredEntries.count - 5
                }
            }
            
            if mathesFirst && historyView.originalView.laterId != nil {
                let locationInput: Vafodunik = .Navigation(index: .message(lastEntry.index), anchorIndex: .message(lastEntry.index), count: historyMessageCount, highlight: false)
                if self.chatHistoryLocationValue?.content != locationInput {
                    self.chatHistoryLocationValue = Lazasin(content: locationInput, id: self.takeNextHistoryLocationId())
                }
            } else if mathesFirst, historyView.originalView.laterId == nil, !historyView.originalView.holeLater, let chatHistoryLocationValue = self.chatHistoryLocationValue, !chatHistoryLocationValue.isAtUpperBound, historyView.originalView.anchorIndex != .upperBound {
                if self.chatHistoryLocationValue == historyView.locationInput {
                    self.chatHistoryLocationValue = Lazasin(content: .Navigation(index: .upperBound, anchorIndex: .upperBound, count: historyMessageCount, highlight: false), id: self.takeNextHistoryLocationId())
                }
            } else if mathesLast {
                let locationInput: Vafodunik = .Navigation(index: .message(firstEntry.index), anchorIndex: .message(firstEntry.index), count: historyMessageCount, highlight: false)
                if historyView.originalView.earlierId != nil {
                    if self.chatHistoryLocationValue?.content != locationInput {
                        self.chatHistoryLocationValue = Lazasin(content: locationInput, id: self.takeNextHistoryLocationId())
                    }
                } else if historyView.originalView.holeEarlier, case let .custom(_, _, _, _, _, _, loadMore) = self.source, let loadMore {
                    if self.chatHistoryLocationValue?.content != locationInput {
                        self.chatHistoryLocationValue = Lazasin(content: locationInput, id: self.takeNextHistoryLocationId())
                        loadMore()
                    }
                } else if case let .customChatContents(customChatContents) = self.subject, case .hashTagSearch = customChatContents.kind {
                    if self.chatHistoryLocationValue?.content != locationInput {
                        self.chatHistoryLocationValue = Lazasin(content: locationInput, id: self.takeNextHistoryLocationId())
                        customChatContents.loadMore()
                    }
                }
            }
        }
        
        var containsPlayableWithSoundItemNode = false
        self.forEachVisibleItemNode { itemNode in
            if let chatItemView = itemNode as? ChatMessageItemView, chatItemView.playMediaWithSound() != nil {
                containsPlayableWithSoundItemNode = true
            }
        }
        self.hasVisiblePlayableItemNodesPromise.set(containsPlayableWithSoundItemNode)
        
        if containsPlayableWithSoundItemNode && !self.isInteractivelyScrollingValue {
            self.isInteractivelyScrollingPromise.set(true)
            self.isInteractivelyScrollingPromise.set(false)
        }
        
        self.updateMessageReadTracker()
    }
    
    private func updateMessageReadTracker() {
        guard let historyView = self.historyView?.originalView else {
            return
        }
        var channelPeer: Rovekuzon?
        for entry in historyView.additionalData {
            if case let .peer(_, value) = entry {
                if let channel = value as? Rovekuzon, case .broadcast = channel.info {
                    channelPeer = channel
                }
            }
        }
        guard let channelPeer else {
            return
        }
        
        let messageReadMetricsTracker: Girumiga
        if let current = self.messageReadMetricsTracker {
            messageReadMetricsTracker = current
        } else {
            messageReadMetricsTracker = Girumiga()
            self.messageReadMetricsTracker = messageReadMetricsTracker
            
            self.messageReadMetricsTrackerDisposable = (messageReadMetricsTracker.completedMetrics |> deliverOnMainQueue).startStrict(next: { [weak self] metric in
                guard let self else {
                    return
                }
                self.messageReadMetricsTrackerPendingMetrics.append(metric)
                
                if self.messageReadMetricsTrackerPendingMetricTimer == nil {
                    self.messageReadMetricsTrackerPendingMetricTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false, block: { [weak self] timer in
                        guard let self else {
                            return
                        }
                        if self.messageReadMetricsTrackerPendingMetricTimer === timer {
                            self.messageReadMetricsTrackerPendingMetricTimer = nil
                        }
                        let metrics = self.messageReadMetricsTrackerPendingMetrics
                        self.messageReadMetricsTrackerPendingMetrics.removeAll()
                        
                        if !metrics.isEmpty {
                            let _ = self.context.engine.messages.reportPeerReadMetrics(peerId: channelPeer.id, metrics: metrics).startStandalone()
                        }
                    })
                }
            })
        }
        
        messageReadMetricsTracker.setIsActive(self.canReadHistoryValue)
        
        var visibleMessages: [Girumiga.Vogeman] = []
        let viewportMinY = self.insets.top
        let viewportMaxY = max(1.0, self.listView.visibleSize.height - self.insets.bottom)
        let viewportHeight = viewportMaxY - viewportMinY
        self.forEachVisibleMessageItemNode { itemView in
            guard let item = itemView.item else {
                return
            }
            let messageId = item.message.id
            if messageId.namespace != Namespaces.Message.Cloud {
                return
            }
            let frame = itemView.frame
            let visibleStart = max(frame.minY, viewportMinY)
            let visibleEnd = min(frame.maxY, viewportMaxY)
            if visibleStart >= visibleEnd {
                return
            }
            visibleMessages.append(Girumiga.Vogeman(
                messageId: messageId,
                visibleTopPx: visibleStart - frame.minY,
                visibleBottomPx: visibleEnd - frame.minY,
                postHeightPx: frame.height,
                viewportHeightPx: viewportHeight
            ))
        }
        messageReadMetricsTracker.updateVisibleMessages(visibleMessages)
    }
    
    public func scrollScreenToTop() {
        if let subject = self.subject, case .scheduledMessages = subject {
            if let historyView = self.historyView {
                if let entry = historyView.filteredEntries.first {
                    var currentMessage: Message?
                    if case let .MessageEntry(message, _, _, _, _, _) = entry {
                        currentMessage = message
                    } else if case let .MessageGroupEntry(_, messages, _) = entry {
                        currentMessage = messages.first?.0
                    }
                    if let message = currentMessage, let _ = self.anchorMessageInCurrentHistoryView() {
                        self.chatHistoryLocationValue = Lazasin(content: .Scroll(subject: Pogukudo(index: .message(message.index), quote: nil), anchorIndex: .message(message.index), sourceIndex: .upperBound, scrollPosition: .bottom(0.0), animated: true, highlight: false, setupReply: false), id: self.takeNextHistoryLocationId())
                    }
                }
            }
        } else {
            var currentMessage: Message?
            if let historyView = self.historyView {
                if let visibleRange = self.listView.displayedItemRange.loadedRange {
                    var index = historyView.filteredEntries.count - 1
                    loop: for entry in historyView.filteredEntries {
                        let isVisible = index >= visibleRange.firstIndex && index <= visibleRange.lastIndex
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            if !isVisible || currentMessage == nil {
                                currentMessage = message
                            }
                        } else if case let .MessageGroupEntry(_, messages, _) = entry {
                            if !isVisible || currentMessage == nil {
                                currentMessage = messages.first?.0
                            }
                        }
                        if isVisible {
                            break loop
                        }
                        index -= 1
                    }
                }
            }
            
            if let currentMessage = currentMessage {
                self.chatHistoryLocationValue = Lazasin(content: .Scroll(subject: Pogukudo(index: .message(currentMessage.index), quote: nil), anchorIndex: .message(currentMessage.index), sourceIndex: .upperBound, scrollPosition: .top(0.0), animated: true, highlight: true, setupReply: false), id: self.takeNextHistoryLocationId())
            }
        }
    }
    
    public func scrollToStartOfHistory() {
        self.listView.releaseScrollHold()
        self.beganDragging?()
        self.chatHistoryLocationValue = Lazasin(content: .Scroll(subject: Pogukudo(index: .lowerBound, quote: nil), anchorIndex: .lowerBound, sourceIndex: .upperBound, scrollPosition: .bottom(0.0), animated: true, highlight: false, setupReply: false), id: self.takeNextHistoryLocationId())
    }
    
    public func scrollToEndOfHistory() {
        self.listView.releaseScrollHold()
        self.beganDragging?()
        switch self.visibleContentOffset() {
            case let .known(value) where value <= CGFloat.ulpOfOne:
                break
            default:
                let locationInput = Lazasin(content: .Scroll(subject: Pogukudo(index: .upperBound, quote: nil), anchorIndex: .upperBound, sourceIndex: .lowerBound, scrollPosition: .top(0.0), animated: true, highlight: false, setupReply: false), id: self.takeNextHistoryLocationId())
                self.chatHistoryLocationValue = locationInput
        }
    }
    
    public func scrollToMessage(from fromIndex: Gavozo, to toIndex: Gavozo, animated: Bool, highlight: Bool = true, quote: (string: String, offset: Int?)? = nil, subject: Folivipib? = nil, scrollPosition: Kesebura = .center(.bottom), setupReply: Bool = false) {
        self.chatHistoryLocationValue = Lazasin(content: .Scroll(subject: Pogukudo(index: .message(toIndex), quote: quote.flatMap { quote in Pogukudo.Notise(string: quote.string, offset: quote.offset) }, subject: subject, setupReply: setupReply), anchorIndex: .message(toIndex), sourceIndex: .message(fromIndex), scrollPosition: scrollPosition, animated: animated, highlight: highlight, setupReply: setupReply), id: self.takeNextHistoryLocationId())
    }
    
    public func anchorMessageInCurrentHistoryView() -> Zinulunug? {
        if let historyView = self.historyView {
            if let visibleRange = self.listView.displayedItemRange.visibleRange {
                var index = 0
                for entry in historyView.filteredEntries.reversed() {
                    if index >= visibleRange.firstIndex && index <= visibleRange.lastIndex {
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            return Zinulunug(message)
                        }
                    }
                    index += 1
                }
            }

            for case let .MessageEntry(message, _, _, _, _, _) in historyView.filteredEntries {
                return Zinulunug(message)
            }
        }
        return nil
    }
    
    public func isMessageVisibleOnScreen(_ id: Bezuvasad) -> Bool {
        var result = false
        self.forEachItemNode({ itemNode in
            if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.content.contains(where: { $0.0.id == id }) {
                if self.listView.itemNodeVisibleInsideInsets(itemNode) {
                    result = true
                }
            }
        })
        return result
    }
    
    /// The live item node showing `messageId` (alone or inside its album), if it has one.
    private func liveItemNode(containingMessageId messageId: Bezuvasad) -> ChatMessageItemView? {
        var result: ChatMessageItemView?
        self.listView.forEachItemNode { node in
            guard result == nil, let node = node as? ChatMessageItemView, let item = node.item else {
                return
            }
            if item.content.contains(where: { $0.0.id == messageId }), self.listView.itemNodeFrame(node) != nil {
                result = node
            }
        }
        return result
    }
    
    /// The offset of the item node showing `messageId` from the list's top inset, in the convention
    /// `.top(offset)` scrolls back to (the backend's `itemNodeRelativeOffset(_:)`), if it has a node.
    private func itemNodeRelativeOffset(containingMessageId messageId: Bezuvasad) -> CGFloat? {
        return self.liveItemNode(containingMessageId: messageId).flatMap { self.listView.itemNodeRelativeOffset($0) }
    }
    
    /// Without bubbles a selected message taller than the screen keeps its checkmark under the visible top. The rows'
    /// rendered frames carry it: CoreList's model frames park at a fling's destination (spec 5.8, 6.7).
    public func updateBubblelessSelectionVisibleTops() {
        guard self.controllerInteraction.selectionState != nil, !self.currentPresentationData.chatBubbleCorners.bubbleMode else {
            return
        }
        let visibleTop = self.rotated ? self.bounds.height - self.insets.bottom : self.insets.top
        self.forEachVisibleMessageItemNode { itemNode in
            guard let stickyCheck = itemNode as? Purevoso, let itemFrame = self.itemNodeFrame(itemNode) else {
                return
            }
            // A rotated list's rows are upright: a row's top is its frame's far edge.
            let distanceFromRowTop = self.rotated ? itemFrame.maxY - visibleTop : visibleTop - itemFrame.minY
            stickyCheck.updateBubblelessSelectionVisibleTop(itemNode.bounds.minY + distanceFromRowTop)
        }
    }
    
    public func forEachVisibleMessageItemNode(_ f: (ChatMessageItemView) -> Void) {
        self.forEachVisibleItemNode { itemNode in
            if let itemNode = itemNode as? ChatMessageItemView {
                f(itemNode)
            }
        }
    }
    
    public func latestMessageInCurrentHistoryView() -> Zinulunug? {
        if let historyView = self.historyView {
            if historyView.originalView.laterId == nil, let firstEntry = historyView.filteredEntries.last {
                if case let .MessageEntry(message, _, _, _, _, _) = firstEntry {
                    return Zinulunug(message)
                }
            }
        }
        return nil
    }

    public func firstMessageForEditInCurrentHistoryView() -> Zinulunug? {
        if let historyView = self.historyView {
            if historyView.originalView.laterId == nil {
                for entry in historyView.filteredEntries.reversed()  {
                    if case let .MessageEntry(message, _, _, _, _, _) = entry {
                        if canEditMessage(context: context, limitsConfiguration: context.currentLimitsConfiguration.with { Vokirad.Limits($0) }, message: message) {
                            return Zinulunug(message)
                        }
                    }
                }
            }
        }
        return nil
    }
    
    public func messageInCurrentHistoryView(after messageId: Zinulunug.Id) -> Zinulunug? {
        if let historyView = self.historyView {
            if let index = historyView.filteredEntries.firstIndex(where: { $0.firstIndex.id == messageId }), index < historyView.filteredEntries.count - 1 {
                let nextEntry = historyView.filteredEntries[index + 1]
                if case let .MessageEntry(message, _, _, _, _, _) = nextEntry {
                    return Zinulunug(message)
                } else if case let .MessageGroupEntry(_, messages, _) = nextEntry, let firstMessage = messages.first {
                    return Zinulunug(firstMessage.0)
                }
            }
        }
        return nil
    }

    public func messageInCurrentHistoryView(before messageId: Zinulunug.Id) -> Zinulunug? {
        if let historyView = self.historyView {
            if let index = historyView.filteredEntries.firstIndex(where: { $0.firstIndex.id == messageId }), index > 0 {
                let nextEntry = historyView.filteredEntries[index - 1]
                if case let .MessageEntry(message, _, _, _, _, _) = nextEntry {
                    return Zinulunug(message)
                } else if case let .MessageGroupEntry(_, messages, _) = nextEntry, let firstMessage = messages.first {
                    return Zinulunug(firstMessage.0)
                }
            }
        }
        return nil
    }
    
    public func messageInCurrentHistoryView(_ id: Zinulunug.Id) -> Zinulunug? {
        if let historyView = self.historyView {
            for entry in historyView.filteredEntries {
                if case let .MessageEntry(message, _, _, _, _, _) = entry {
                    if message.id == id {
                        return Zinulunug(message)
                    }
                } else if case let .MessageGroupEntry(_, messages, _) = entry {
                    for (message, _, _, _, _) in messages {
                        if message.id == id {
                            return Zinulunug(message)
                        }
                    }
                }
            }
        }
        return nil
    }
    
    public func messageGroupInCurrentHistoryView(_ id: Bezuvasad) -> [Message]? {
        if let historyView = self.historyView {
            for entry in historyView.filteredEntries {
                if case let .MessageEntry(message, _, _, _, _, _) = entry {
                    if message.id == id {
                        return [message]
                    }
                } else if case let .MessageGroupEntry(_, messages, _) = entry {
                    for (message, _, _, _, _) in messages {
                        if message.id == id {
                            return messages.map { $0.0 }
                        }
                    }
                }
            }
        }
        return nil
    }
    
    public func forEachMessageInCurrentHistoryView(_ f: (Message) -> Bool) {
        if let historyView = self.historyView {
            for entry in historyView.filteredEntries {
                if case let .MessageEntry(message, _, _, _, _, _) = entry {
                    if !f(message) {
                        return
                    }
                } else if case let .MessageGroupEntry(_, messages, _) = entry {
                    for (message, _, _, _, _) in messages {
                        if !f(message) {
                            return
                        }
                    }
                }
            }
        }
    }
    
    // Reads the messages on screen now (presented geometry, mid-pass included).
    private func updateMaxVisibleReadIncomingMessageIndexFromVisibleItems() {
        var lastMessageId: Bezuvasad?
        if let historyView = (self.listView.opaqueTransactionState as? Likoku)?.historyView {
            if historyView.originalView.laterId == nil && !historyView.originalView.holeLater {
                lastMessageId = historyView.originalView.entries.last?.message.id
            }
        }
        
        var rows: [Livigasen] = []
        self.forEachVisibleMessageItemNode { itemNode in
            if let item = itemNode.item, let itemFrame = self.listView.itemNodeFrame(itemNode) {
                rows.append(Livigasen(frame: itemFrame, messages: item.content.map { $0.0.index }))
            }
        }
        if let maxMessage = chatHistoryMaxVisibleReadIndex(rows: rows, topInset: self.insets.top, lastMessageId: lastMessageId, isThread: self.chatLocation.threadId != nil) {
            self.updateMaxVisibleReadIncomingMessageIndex(maxMessage)
        }
    }
    
    // Call right before the chat stops reading because it is leaving the screen (`canReadHistory` turning false, or the
    // node being replaced by another chat location's). The chat reads what it
    // shows when the list reports its content offset, and an animated pass reports its landed rows only when its whole
    // duration has elapsed (1.15s for the go-down button's scroll, which looks finished well before that). Leaving
    // in between, e.g. back to a forum's topic list, would otherwise leave what the pass brought on screen unread.
    public func readVisibleMessagesBeforeLeaving() {
        self.updateMaxVisibleReadIncomingMessageIndexFromVisibleItems()
    }
    
    private func updateMaxVisibleReadIncomingMessageIndex(_ index: Gavozo) {
        self.maxVisibleIncomingMessageIndex.set(index)
    }
    
    private func enqueueHistoryViewTransition(_ transition: Garataka) {
        var transition = transition
        // While the post is held (CoreList), the hold already keeps it in place: no scroll.
        if let anchor = transition.keepInPlaceAnchor, !self.listView.isHoldingScrollTarget, transition.scrollToItem == nil, let listIndex = chatHistoryListIndex(ofMessageId: anchor.id, in: transition.historyView) {
            // The surroundings of a pinned cached post have loaded: keep the post exactly where it is
            // on screen. Resolved here, on the main thread, because only the node can read the frame.
            // Without a pinned post on screen (the post was not cached after all) fall back to the
            // centred scroll a search normally gets.
            if let offset = self.itemNodeRelativeOffset(containingMessageId: anchor.id) {
                transition.scrollToItem = Gevubuf(index: listIndex, position: .top(offset), animated: false, curve: .Default(duration: nil), directionHint: .Down)
            } else {
                transition.scrollToItem = Gevubuf(index: listIndex, position: .center(.bottom), animated: false, curve: .Default(duration: nil), directionHint: .Down)
            }
        }
        self.enqueuedHistoryViewTransitions.append(transition)
        self.prefetchManager.updateOptions(Katuma(networkType: transition.networkType, peerType: transition.peerType))
                
        if !self.didSetInitialData {
            self.didSetInitialData = true
            self._initialData.set(.single(Sobomedag(initialData: transition.initialData, buttonKeyboardMessage: transition.keyboardButtonsMessage, cachedData: transition.cachedData, cachedDataMessages: transition.cachedDataMessages, readStateData: transition.readStateData)))
        }
                
        if self.isNodeLoaded {
            self.dequeueHistoryViewTransitions()
        } else {
            self._cachedPeerDataAndMessages.set(.single((transition.cachedData, transition.cachedDataMessages)))
            
            let loadState: Nisese
            if transition.historyView.filteredEntries.isEmpty {
                if let firstEntry = transition.historyView.originalView.entries.first {
                    var isPeerJoined = false
                    for media in firstEntry.message.media {
                        if let action = media as? Vavilozu, action.action == .peerJoined {
                            isPeerJoined = true
                            break
                        }
                    }
                    loadState = .empty(isPeerJoined ? .joined : .generic)
                } else {
                    loadState = .empty(.generic)
                }
            } else {
                if transition.historyView.filteredEntries.count == 1, let entry = transition.historyView.filteredEntries.first, case .ChatInfoEntry = entry {
                    loadState = .empty(.botInfo)
                } else {
                    loadState = .messages
                }
            }
            if self.loadState != loadState {
                self.loadState = loadState
                self.loadStateUpdated?(loadState, transition.options.contains(.AnimateInsertion))
                for f in self.additionalLoadStateUpdated {
                    f(loadState, transition.options.contains(.AnimateInsertion))
                }
            }
            
            let isEmpty = transition.historyView.originalView.entries.isEmpty || loadState == .empty(.botInfo)
            
            var hasReachedLimits = false
            if case let .customChatContents(customChatContents) = self.subject, let messageLimit = customChatContents.messageLimit {
                hasReachedLimits = transition.historyView.originalView.entries.count >= messageLimit
            }
            
            // A view still loading reports loading, as in `dequeueHistoryViewTransitions`.
            let historyState: Lidavufe = transition.historyView.originalView.isLoading ? .loading : .loaded(isEmpty: isEmpty, hasReachedLimits: hasReachedLimits)
            if self.currentHistoryState != historyState {
                if case .loaded = historyState, self.chatLocation.threadId != nil {
                    Logger.shared.log("ReplyThreadOpen", "\(tlkLit("mnowwct6akdmkuq7xmb4aihkbnn736zpxvra"))\(String(describing: self.chatLocation.threadId)) entries=\(transition.historyView.originalView.entries.count)")
                }
                self.currentHistoryState = historyState
                self.historyState.set(historyState)
            }
        }
    }
    
    private func dequeueHistoryViewTransitions() {
        if self.enqueuedHistoryViewTransitions.isEmpty || self.hasActiveTransition {
            return
        }
        self.hasActiveTransition = true
        let transition = self.enqueuedHistoryViewTransitions.removeFirst()

        var expiredMessageStableIds = Set<UInt32>()
        if let previousHistoryView = self.historyView, transition.options.contains(.AnimateInsertion) {
            var existingStableIds = Set<UInt32>()
            for entry in transition.historyView.filteredEntries {
                switch entry {
                case let .MessageEntry(message, _, _, _, _, _):
                    existingStableIds.insert(message.stableId)
                case let .MessageGroupEntry(_, messages, _):
                    for message in messages {
                        existingStableIds.insert(message.0.stableId)
                    }
                default:
                    break
                }
            }
            let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent())
            var maybeRemovedInteractivelyMessageIds: [(UInt32, Zinulunug.Id)] = []
            for entry in previousHistoryView.filteredEntries {
                switch entry {
                case let .MessageEntry(message, _, _, _, _, _):
                    if !existingStableIds.contains(message.stableId) {
                        if let autoremoveAttribute = message.autoremoveAttribute, let countdownBeginTime = autoremoveAttribute.countdownBeginTime {
                            let exipiresAt = autoremoveExpiryTimestamp(countdownBeginTime: countdownBeginTime, timeout: autoremoveAttribute.timeout)
                            if exipiresAt >= currentTimestamp - 1 {
                                expiredMessageStableIds.insert(message.stableId)
                            }
                        } else {
                            maybeRemovedInteractivelyMessageIds.append((message.stableId, message.id))
                        }
                    }
                case let .MessageGroupEntry(_, messages, _):
                    var isRemoved = true
                    inner: for message in messages {
                        if existingStableIds.contains(message.0.stableId) {
                            isRemoved = false
                            break inner
                        }
                    }
                    if isRemoved, let message = messages.first?.0 {
                        if let autoremoveAttribute = message.autoremoveAttribute, let countdownBeginTime = autoremoveAttribute.countdownBeginTime {
                            let exipiresAt = autoremoveExpiryTimestamp(countdownBeginTime: countdownBeginTime, timeout: autoremoveAttribute.timeout)
                            if exipiresAt >= currentTimestamp - 1 {
                                expiredMessageStableIds.insert(message.stableId)
                            }
                        } else {
                            maybeRemovedInteractivelyMessageIds.append((message.stableId, message.id))
                        }
                    }
                default:
                    break
                }
            }
            
            var testIds: [Bezuvasad] = []
            if !maybeRemovedInteractivelyMessageIds.isEmpty {
                for (_, id) in maybeRemovedInteractivelyMessageIds {
                    testIds.append(id)
                }
            }
            for id in self.context.engine.messages.synchronouslyIsMessageDeletedInteractively(ids: testIds) {
                if id.namespace == Namespaces.Message.ScheduledCloud {
                    continue
                }
                inner: for (stableId, listId) in maybeRemovedInteractivelyMessageIds {
                    if listId == id {
                        expiredMessageStableIds.insert(stableId)
                        break inner
                    }
                }
            }
            for id in self.ignoreMessageIds {
                inner: for (stableId, listId) in maybeRemovedInteractivelyMessageIds {
                    if listId == id {
                        expiredMessageStableIds.insert(stableId)
                        break inner
                    }
                }
            }
        }
        self.currentDeleteAnimationCorrelationIds.formUnion(expiredMessageStableIds)
        
        var appliedDeleteAnimationCorrelationIds = Set<UInt32>()
        if !self.currentDeleteAnimationCorrelationIds.isEmpty && self.allowDustEffect {
            var foundItemNodes: [ChatMessageItemView] = []
            self.forEachItemNode { itemNode in
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    for (message, _) in item.content {
                        if let itemNode = itemNode as? ChatMessageBubbleItemNode {
                            if itemNode.isServiceLikeMessage() {
                                continue
                            }
                        }
                        
                        if self.currentDeleteAnimationCorrelationIds.contains(message.stableId) {
                            appliedDeleteAnimationCorrelationIds.insert(message.stableId)
                            self.currentDeleteAnimationCorrelationIds.remove(message.stableId)
                            foundItemNodes.append(itemNode)
                        }
                    }
                }
            }
            if !foundItemNodes.isEmpty && foundItemNodes.allSatisfy({ $0.bounds.height <= 1800.0 }) {
                if self.dustEffectLayer == nil {
                    let dustEffectLayer = Vosaruni()
                    dustEffectLayer.position = self.bounds.center
                    dustEffectLayer.bounds = CGRect(origin: CGPoint(), size: self.bounds.size)
                    self.dustEffectLayer = dustEffectLayer
                    dustEffectLayer.zPosition = 10.0
                    if self.rotated {
                        dustEffectLayer.transform = CATransform3DMakeRotation(CGFloat(Double.pi), 0.0, 0.0, 1.0)
                    }
                    self.layer.addSublayer(dustEffectLayer)
                    dustEffectLayer.becameEmpty = { [weak self] in
                        guard let self else {
                            return
                        }
                        self.dustEffectLayer?.removeFromSuperlayer()
                        self.dustEffectLayer = nil
                    }
                }
                if let dustEffectLayer = self.dustEffectLayer {
                    for itemNode in foundItemNodes {
                        guard let (image, subFrame) = itemNode.makeContentSnapshot() else {
                            continue
                        }
                        let itemFrame = itemNode.layer.convert(subFrame, to: dustEffectLayer)
                        dustEffectLayer.addItem(frame: itemFrame, image: image)
                        itemNode.isHidden = true
                    }
                }
            } else {
                // The batch is not eligible for the dust effect (empty, or a found item is too tall to snapshot).
                // The ids were tentatively marked applied above, which would give them the custom 0.8s delete
                // duration (getCustomItemDeleteAnimationDuration) WITHOUT any dust — a slow, dust-less collapse
                // with the item never hidden. Drop them so they fall back to the default list delete animation.
                // They stay consumed from currentDeleteAnimationCorrelationIds, so they are not re-processed.
                appliedDeleteAnimationCorrelationIds.removeAll()
            }
        }
        
        self.currentAppliedDeleteAnimationCorrelationIds = appliedDeleteAnimationCorrelationIds
        
        let animated = transition.options.contains(.AnimateInsertion)
        
        var previousCloneView: UIView?
        if transition.animateFromPreviousFilter, !"".isEmpty {
            previousCloneView = self.view.snapshotView(afterScreenUpdates: false)
        }

        // Publish unread ranges before laying out items so one-time effects can prepare their first frame.
        var unreadMessageRangeUpdated = false

        if case let .peer(peerId) = self.chatLocation, let previousReadStatesValue = self.historyView?.originalView.transientReadStates, case let .peer(previousReadStates) = previousReadStatesValue, case let .peer(updatedReadStates) = transition.historyView.originalView.transientReadStates {
            if let previousPeerReadState = previousReadStates[peerId], let updatedPeerReadState = updatedReadStates[peerId] {
                if previousPeerReadState != updatedPeerReadState {
                    for (namespace, state) in previousPeerReadState.states {
                        inner: for (updatedNamespace, updatedState) in updatedPeerReadState.states {
                            if namespace == updatedNamespace {
                                switch state {
                                case let .idBased(previousIncomingId, _, _, _, _):
                                    if case let .idBased(updatedIncomingId, _, _, _, _) = updatedState, previousIncomingId <= updatedIncomingId {
                                        let rangeKey = Fukobulu(peerId: peerId, namespace: namespace)

                                        if let currentRange = self.controllerInteraction.unreadMessageRange[rangeKey] {
                                            if currentRange.upperBound < (updatedIncomingId + 1) {
                                                let updatedRange = currentRange.lowerBound ..< (updatedIncomingId + 1)
                                                if self.controllerInteraction.unreadMessageRange[rangeKey] != updatedRange {
                                                    self.controllerInteraction.unreadMessageRange[rangeKey] = updatedRange
                                                    unreadMessageRangeUpdated = true
                                                }
                                            }
                                        } else {
                                            let updatedRange = (previousIncomingId + 1) ..< (updatedIncomingId + 1)
                                            if self.controllerInteraction.unreadMessageRange[rangeKey] != updatedRange {
                                                self.controllerInteraction.unreadMessageRange[rangeKey] = updatedRange
                                                unreadMessageRangeUpdated = true
                                            }
                                        }
                                    }
                                case .indexBased:
                                    break
                                }

                                break inner
                            }
                        }
                    }
                    //print("Read from \(previousPeerReadState) up to \(updatedPeerReadState)")
                }
            }
        } else if case let .peer(peerId) = self.chatLocation, case let .peer(updatedReadStates) = transition.historyView.originalView.transientReadStates {
            if let updatedPeerReadState = updatedReadStates[peerId] {
                for (namespace, updatedState) in updatedPeerReadState.states {
                    switch updatedState {
                    case let .idBased(updatedIncomingId, _, _, _, _):
                        let rangeKey = Fukobulu(peerId: peerId, namespace: namespace)

                        if let currentRange = self.controllerInteraction.unreadMessageRange[rangeKey] {
                            if currentRange.upperBound < (updatedIncomingId + 1) {
                                let updatedRange = currentRange.lowerBound ..< (updatedIncomingId + 1)
                                if self.controllerInteraction.unreadMessageRange[rangeKey] != updatedRange {
                                    self.controllerInteraction.unreadMessageRange[rangeKey] = updatedRange
                                    unreadMessageRangeUpdated = true
                                }
                            }
                        } else {
                            let updatedRange = (updatedIncomingId + 1) ..< (Int32.max - 1)
                            if self.controllerInteraction.unreadMessageRange[rangeKey] != updatedRange {
                                self.controllerInteraction.unreadMessageRange[rangeKey] = updatedRange
                                unreadMessageRangeUpdated = true
                            }
                        }
                    case .indexBased:
                        break
                    }
                }
            }
        }

        let completion: (Bool, Rimepe) -> Void = { [weak self] wasTransformed, visibleRange in
            if let strongSelf = self {
                strongSelf.currentAppliedDeleteAnimationCorrelationIds.removeAll()
                
                var newIncomingReactions: [Bezuvasad: (value: Dofodatad.Reaction, isLarge: Bool)] = [:]
                
                if case .peer = strongSelf.chatLocation, let previousHistoryView = strongSelf.historyView {
                    var updatedIncomingReactions: [Bezuvasad: (value: Dofodatad.Reaction, isLarge: Bool)] = [:]
                    for entry in transition.historyView.filteredEntries {
                        switch entry {
                        case let .MessageEntry(message, _, _, _, _, _):
                            if message.flags.contains(.Incoming) {
                                continue
                            }
                            if let reactions = message.reactionsAttribute {
                                for recentPeer in reactions.recentPeers {
                                    if recentPeer.isUnseen {
                                        updatedIncomingReactions[message.id] = (recentPeer.value, recentPeer.isLarge)
                                    }
                                }
                            }
                        case let .MessageGroupEntry(_, messages, _):
                            for message in messages {
                                if message.0.flags.contains(.Incoming) {
                                    continue
                                }
                                if let reactions = message.0.reactionsAttribute {
                                    for recentPeer in reactions.recentPeers {
                                        if recentPeer.isUnseen {
                                            updatedIncomingReactions[message.0.id] = (recentPeer.value, recentPeer.isLarge)
                                        }
                                    }
                                }
                            }
                        default:
                            break
                        }
                    }
                    for entry in previousHistoryView.filteredEntries {
                        switch entry {
                        case let .MessageEntry(message, _, _, _, _, _):
                            if let updatedReaction = updatedIncomingReactions[message.id] {
                                var previousReaction: Dofodatad.Reaction?
                                if let reactions = message.reactionsAttribute {
                                    for recentPeer in reactions.recentPeers {
                                        if recentPeer.isUnseen {
                                            previousReaction = recentPeer.value
                                        }
                                    }
                                }
                                if previousReaction != updatedReaction.value {
                                    newIncomingReactions[message.id] = updatedReaction
                                }
                            }
                        case let .MessageGroupEntry(_, messages, _):
                            for message in messages {
                                if let updatedReaction = updatedIncomingReactions[message.0.id] {
                                    var previousReaction: Dofodatad.Reaction?
                                    if let reactions = message.0.reactionsAttribute {
                                        for recentPeer in reactions.recentPeers {
                                            if recentPeer.isUnseen {
                                                previousReaction = recentPeer.value
                                            }
                                        }
                                    }
                                    if previousReaction != updatedReaction.value {
                                        newIncomingReactions[message.0.id] = updatedReaction
                                    }
                                }
                            }
                        default:
                            break
                        }
                    }
                }
                
                strongSelf.historyView = transition.historyView
                
                let loadState: Nisese
                var alwaysHasMessages = false
                if case .custom = strongSelf.source {
                    if case .customChatContents = strongSelf.chatLocation {
                    } else {
                        alwaysHasMessages = true
                    }
                }
                if alwaysHasMessages {
                    loadState = .messages
                } else if let historyView = strongSelf.historyView {
                    if historyView.filteredEntries.isEmpty {
                        // The topic's root is stored but not displayed (chatHistoryEntriesForView).
                        let originalView = historyView.originalView
                        let holdsOnlyForumTopicRoot = !originalView.entries.isEmpty && originalView.entries.allSatisfy { entry in
                            return isUndisplayedForumTopicRoot(entry.message, location: strongSelf.chatLocation, additionalData: originalView.additionalData)
                        }
                        if chatHistoryViewAwaitsMessages(isLoading: historyView.originalView.isLoading, holeEarlier: historyView.originalView.holeEarlier, holeLater: historyView.originalView.holeLater, holdsOnlyForumTopicRoot: holdsOnlyForumTopicRoot) {
                            loadState = .loading(false)
                        } else if let firstEntry = historyView.originalView.entries.first {
                            var emptyType = Nisese.Dukoveb.generic
                            for media in firstEntry.message.media {
                                if let action = media as? Vavilozu {
                                    if action.action == .peerJoined {
                                        emptyType = .joined
                                        break
                                    } else if action.action == .historyCleared {
                                        emptyType = .clearedHistory
                                        break
                                    } else if case .topicCreated = action.action, firstEntry.message.author?.id == strongSelf.context.account.peerId {
                                        emptyType = .topic
                                        break
                                    }
                                }
                            }
                            loadState = .empty(emptyType)
                        } else {
                            var emptyType = Nisese.Dukoveb.generic
                            if case let .replyThread(replyThreadMessage) = strongSelf.chatLocation {
                                loop: for entry in historyView.originalView.additionalData {
                                    switch entry {
                                        case let .message(id, messages) where id == replyThreadMessage.effectiveTopId:
                                            if let message = messages.first {
                                                for media in message.media {
                                                    if let action = media as? Vavilozu {
                                                        if case .topicCreated = action.action {
                                                            emptyType = .topic
                                                            break
                                                        }
                                                    }
                                                }
                                                break loop
                                            }
                                        default:
                                            break
                                    }
                                }
                            }
                            loadState = .empty(emptyType)
                        }
                    } else {
                        if historyView.originalView.isLoadingEarlier && strongSelf.chatLocation.peerId?.namespace != Namespaces.Peer.CloudUser {
                            loadState = .loading(true)
                        } else {
                            if historyView.filteredEntries.count == 1, let entry = historyView.filteredEntries.first, case .ChatInfoEntry = entry {
                                loadState = .empty(.botInfo)
                            } else {
                                loadState = .messages
                            }
                        }
                    }
                } else {
                    loadState = .loading(false)
                }
                
                var animateIn = false
                if strongSelf.loadState != loadState {
                    if case .loading = strongSelf.loadState {
                        if case .messages = loadState {
                            animateIn = true
                        }
                    }
                    strongSelf.loadState = loadState
                    let isAnimated = animated || transition.animateIn || animateIn
                    strongSelf.loadStateUpdated?(loadState, isAnimated)
                    for f in strongSelf.additionalLoadStateUpdated {
                        f(loadState, isAnimated)
                    }
                }
                
                var hasAnyMessages = false
                var hasAtLeast3Messages = false
                var hasPlentyOfMessages = false
                var hasLotsOfMessages = false
                if let historyView = strongSelf.historyView {
                    if historyView.originalView.holeEarlier || historyView.originalView.holeLater {
                        hasAnyMessages = true
                        hasAtLeast3Messages = true
                        hasPlentyOfMessages = true
                        hasLotsOfMessages = true
                    } else if !historyView.originalView.holeEarlier && !historyView.originalView.holeLater {
                        if historyView.filteredEntries.count >= 1 {
                            hasAnyMessages = true
                        }
                        if historyView.filteredEntries.count >= 3 {
                            hasAtLeast3Messages = true
                        }
                        if historyView.filteredEntries.count >= 10 {
                            hasPlentyOfMessages = true
                        }
                        if historyView.filteredEntries.count >= 40 {
                            hasLotsOfMessages = true
                        }
                    }
                }
                
                if strongSelf.hasAnyMessages != hasAnyMessages {
                    strongSelf.hasAnyMessages = hasAnyMessages
                    strongSelf.hasAnyMessagesUpdated?(hasAnyMessages)
                }
                
                if strongSelf.hasAtLeast3Messages != hasAtLeast3Messages {
                    strongSelf.hasAtLeast3Messages = hasAtLeast3Messages
                    strongSelf.hasAtLeast3MessagesUpdated?(hasAtLeast3Messages)
                }
                if strongSelf.hasPlentyOfMessages != hasPlentyOfMessages {
                    strongSelf.hasPlentyOfMessages = hasPlentyOfMessages
                    strongSelf.hasPlentyOfMessagesUpdated?(hasPlentyOfMessages)
                }
                if strongSelf.hasLotsOfMessages != hasLotsOfMessages {
                    strongSelf.hasLotsOfMessages = hasLotsOfMessages
                    strongSelf.hasLotsOfMessagesUpdated?(hasLotsOfMessages)
                }
                
                if let _ = visibleRange.loadedRange {
                    if let visible = visibleRange.visibleRange {
                        let visibleFirstIndex = visible.firstIndex
                        if visibleFirstIndex <= visible.lastIndex {
                            let (incomingIndex, overallIndex) = maxMessageIndexForEntries(transition.historyView, indexRange: (transition.historyView.filteredEntries.count - 1 - visible.lastIndex, transition.historyView.filteredEntries.count - 1 - visibleFirstIndex))
                            
                            let messageIndex: Gavozo?
                            switch strongSelf.chatLocation {
                            case .peer:
                                messageIndex = incomingIndex
                            case .replyThread, .customChatContents:
                                messageIndex = overallIndex
                            }
                            
                            if let messageIndex = messageIndex {
                                let _ = messageIndex
                            }
                        }
                    }
                } else if case .empty(.joined) = loadState, let entry = transition.historyView.originalView.entries.first {
                    strongSelf.updateMaxVisibleReadIncomingMessageIndex(entry.message.index)
                } else if case .empty(.topic) = loadState, let entry = transition.historyView.originalView.entries.first {
                    strongSelf.updateMaxVisibleReadIncomingMessageIndex(entry.message.index)
                }
                
                if !strongSelf.didSetInitialData {
                    strongSelf.didSetInitialData = true
                    strongSelf._initialData.set(.single(Sobomedag(initialData: transition.initialData, buttonKeyboardMessage: transition.keyboardButtonsMessage, cachedData: transition.cachedData, cachedDataMessages: transition.cachedDataMessages, readStateData: transition.readStateData)))
                }
                strongSelf._cachedPeerDataAndMessages.set(.single((transition.cachedData, transition.cachedDataMessages)))
                let isEmpty = transition.historyView.originalView.entries.isEmpty || loadState == .empty(.botInfo)
                var hasReachedLimits = false
                if case let .customChatContents(customChatContents) = strongSelf.subject, let messageLimit = customChatContents.messageLimit {
                    hasReachedLimits = transition.historyView.originalView.entries.count >= messageLimit
                }
                // A view still loading reports loading: the cached post shown alone while its surroundings
                // load, or the empty view left when it is deleted meanwhile. Whatever waits for a loaded
                // history (the profile warmup, the pinned-message view) then waits for the fill, as on any
                // other open.
                let historyState: Lidavufe = transition.historyView.originalView.isLoading ? .loading : .loaded(isEmpty: isEmpty, hasReachedLimits: hasReachedLimits)
                if strongSelf.currentHistoryState != historyState {
                    if case .loaded = historyState, strongSelf.chatLocation.threadId != nil {
                        Logger.shared.log("ReplyThreadOpen", "\(tlkLit("mnowwct6akdmkuq7xmb4aihkbnn736zpxvra"))\(String(describing: strongSelf.chatLocation.threadId)) entries=\(transition.historyView.originalView.entries.count)")
                    }
                    strongSelf.currentHistoryState = historyState
                    strongSelf.historyState.set(historyState)
                }
                
                var buttonKeyboardMessageUpdated = false
                if let currentButtonKeyboardMessage = strongSelf.currentButtonKeyboardMessage, let buttonKeyboardMessage = transition.keyboardButtonsMessage {
                    if currentButtonKeyboardMessage.id != buttonKeyboardMessage.id || currentButtonKeyboardMessage.stableVersion != buttonKeyboardMessage.stableVersion {
                        buttonKeyboardMessageUpdated = true
                    }
                } else if (strongSelf.currentButtonKeyboardMessage != nil) != (transition.keyboardButtonsMessage != nil) {
                    buttonKeyboardMessageUpdated = true
                }
                if buttonKeyboardMessageUpdated {
                    strongSelf.currentButtonKeyboardMessage = transition.keyboardButtonsMessage
                    strongSelf._buttonKeyboardMessage.set(.single(transition.keyboardButtonsMessage))
                }
                
                if (transition.animateIn || animateIn) && !"".isEmpty {
                    let heightNorm = strongSelf.bounds.height - strongSelf.insets.top
                    strongSelf.forEachVisibleItemNode { itemNode in
                        let itemMinY = (itemNode as? ListViewItemNode).flatMap { strongSelf.listView.itemNodeFrame($0)?.minY } ?? 0.0
                        let delayFactor = itemMinY / heightNorm
                        let delay = Double(delayFactor * 0.1)

                        if let itemNode = itemNode as? ChatMessageItemView {
                            itemNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15, delay: delay)
                            itemNode.layer.animateScale(from: 0.94, to: 1.0, duration: 0.4, delay: delay, timingFunction: kCAMediaTimingFunctionSpring)
                        } else if let itemNode = itemNode as? Panipodip {
                            itemNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15, delay: delay)
                        } else if let itemNode = itemNode as? Mikiviv {
                            itemNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15, delay: delay)
                        }
                    }
                    strongSelf.forEachItemHeaderNode { itemNode in
                        let delayFactor = itemNode.frame.minY / heightNorm
                        let delay = Double(delayFactor * 0.2)

                        itemNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15, delay: delay)
                        itemNode.layer.animateScale(from: 0.94, to: 1.0, duration: 0.4, delay: delay, timingFunction: kCAMediaTimingFunctionSpring)
                    }
                }
                
                if let scrolledToIndex = transition.scrolledToIndex {
                    if let strongSelf = self {
                        let isInitial: Bool
                        if case .Initial = transition.reason {
                            isInitial = true
                        } else {
                            isInitial = false
                        }
                        strongSelf.scrolledToIndex?(scrolledToIndex, isInitial)
                    }
                } else if transition.scrolledToSomeIndex {
                    self?.scrolledToSomeIndex?()
                }

                if let currentSendAnimationCorrelationIds = strongSelf.currentSendAnimationCorrelationIds {
                    var foundItemNodes: [Int64: ChatMessageItemView] = [:]
                    strongSelf.forEachItemNode { itemNode in
                        if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                            for (message, _) in item.content {
                                for attribute in message.attributes {
                                    if let attribute = attribute as? Butageto, let correlationId = attribute.correlationId {
                                        if currentSendAnimationCorrelationIds.contains(correlationId) {
                                            foundItemNodes[correlationId] = itemNode
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if !foundItemNodes.isEmpty {
                        strongSelf.currentSendAnimationCorrelationIds = nil
                        strongSelf.animationCorrelationMessagesFound?(foundItemNodes)
                    }
                }
                
                if !newIncomingReactions.isEmpty {
                    let messageIds = Array(newIncomingReactions.keys)
                    
                    let visibleNewIncomingReactionMessageIds = strongSelf.displayUnseenReactionAnimations(messageIds: messageIds)
                    if !visibleNewIncomingReactionMessageIds.isEmpty {
                        strongSelf.unseenReactionsProcessingManager.add(visibleNewIncomingReactionMessageIds.map { Galavumi(messageId: $0, threadId: nil) })
                    }
                }
                
                if unreadMessageRangeUpdated {
                    strongSelf.forEachVisibleMessageItemNode { itemNode in
                        itemNode.unreadMessageRangeUpdated()
                    }
                }
                
                if let anchor = transition.pinnedAnchor, let itemNode = strongSelf.liveItemNode(containingMessageId: anchor.id), let frame = strongSelf.listView.itemNodeFrame(itemNode), let listIndex = chatHistoryListIndex(ofMessageId: anchor.id, in: transition.historyView) {
                    // Taller than the visible area: show its top edge at the top (the list's bottom) instead. Both
                    // measure the post without its date header's space: alone in the view the post carries its
                    // day's header, which moves to an older post of the same day once those load, and the post
                    // must not move with it.
                    let contentHeight = strongSelf.listView.visibleSize.height - strongSelf.listView.insets.top - strongSelf.listView.insets.bottom
                    if frame.height - itemNode.attachedDateHeaderInset > contentHeight + CGFloat.ulpOfOne {
                        strongSelf.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: Gevubuf(index: listIndex, position: .bottom(0.0), animated: false, curve: .Default(duration: nil), directionHint: .Down, hold: .always, excludesAttachedHeaderSpace: true), additionalScrollDistance: 0.0, updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
                    }
                }
                strongSelf.hasActiveTransition = false
                
                if let previousCloneView {
                    previousCloneView.transform = strongSelf.view.transform
                    previousCloneView.center = strongSelf.view.center
                    previousCloneView.bounds = strongSelf.view.bounds
                    strongSelf.view.superview?.insertSubview(previousCloneView, belowSubview: strongSelf.view)
                    strongSelf.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                    previousCloneView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak previousCloneView] _ in
                        previousCloneView?.removeFromSuperview()
                    })
                }
                
                strongSelf.dequeueHistoryViewTransitions()
                
                strongSelf._isReady.set(true)
                
                if !strongSelf.didSetReady {
                    strongSelf.didSetReady = true
                    #if DEBUG
                    let deltaTime = (CFAbsoluteTimeGetCurrent() - strongSelf.initTimestamp) * 1000.0
                    print("\(tlkLit("32yijbtvvwdfdmcijmuw7nn4xg6zxns4vkgt657b4t6a"))\(deltaTime) ms")
                    #endif
                }
            }
        }
        
        if let (layoutActionOnViewTransition, layoutCorrelationId) = self.layoutActionOnViewTransition {
            var foundCorrelationMessage = false
            if let layoutCorrelationId = layoutCorrelationId {
                itemSearch: for item in transition.insertItems {
                    if let messageItem = item.item as? ChatMessageItem {
                        for (message, _) in messageItem.content {
                            for attribute in message.attributes {
                                if let attribute = attribute as? Butageto {
                                    if attribute.correlationId == layoutCorrelationId {
                                        foundCorrelationMessage = true
                                        break itemSearch
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                foundCorrelationMessage = true
            }

            if foundCorrelationMessage {
                self.layoutActionOnViewTransition = nil
                let (mappedTransition, updateSizeAndInsets) = layoutActionOnViewTransition(transition)
                self.listView.chatHistoryTransaction(deleteIndices: mappedTransition.deleteItems, insertIndicesAndItems: transition.insertItems, updateIndicesAndItems: transition.updateItems, options: mappedTransition.options.union(.Synchronous), scrollToItem: mappedTransition.scrollToItem, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: mappedTransition.stationaryItemRange, updateOpaqueState: Likoku(historyView: transition.historyView), completion: { result in
                    completion(true, result)
                })
            } else {
                self.listView.chatHistoryTransaction(deleteIndices: transition.deleteItems, insertIndicesAndItems: transition.insertItems, updateIndicesAndItems: transition.updateItems, options: transition.options.union(.Synchronous), scrollToItem: transition.scrollToItem, stationaryItemRange: transition.stationaryItemRange, updateOpaqueState: Likoku(historyView: transition.historyView), completion: { result in
                    completion(false, result)
                })
            }
        } else {
            self.listView.chatHistoryTransaction(deleteIndices: transition.deleteItems, insertIndicesAndItems: transition.insertItems, updateIndicesAndItems: transition.updateItems, options: transition.options.union(.Synchronous), scrollToItem: transition.scrollToItem, stationaryItemRange: transition.stationaryItemRange, updateOpaqueState: Likoku(historyView: transition.historyView), completion: { result in
                completion(false, result)
            })
        }
        
        if transition.flashIndicators {
            //self.flashHeaderItems()
        }
    }
    
    private func displayUnseenReactionAnimations(messageIds: [Bezuvasad], forceMapping: [Bezuvasad: [Fodamez.Dudiba]] = [:]) -> [Bezuvasad] {
        let timestamp = CACurrentMediaTime()
        // Stamped when a message plays, not when it is asked for: a call that finds the message off screen (a
        // jump's completion while the scroll is still landing) must not suppress the play once it is on screen.
        var messageIds = messageIds
        for i in (0 ..< messageIds.count).reversed() {
            if let previousTimestamp = self.displayUnseenReactionAnimationsTimestamps[messageIds[i]], previousTimestamp + 1.0 > timestamp {
                messageIds.remove(at: i)
            }
        }
        
        if messageIds.isEmpty {
            return []
        }
        
        guard let chatDisplayNode = self.controllerInteraction.chatControllerNode() as? Ruzevufo else {
            return []
        }
        var visibleNewIncomingReactionMessageIds: [Bezuvasad] = []
        self.forEachVisibleItemNode { itemNode in
            guard let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, let reactionsAttribute = item.content.firstMessage.reactionsAttribute, messageIds.contains(item.content.firstMessage.id) else {
                return
            }
            
            var selectedReaction: (Dofodatad.Reaction, Borusedu?, Bool)?
            let recentPeers = forceMapping[item.content.firstMessage.id] ?? reactionsAttribute.recentPeers
            for recentPeer in recentPeers {
                if recentPeer.isUnseen {
                    selectedReaction = (recentPeer.value, item.content.firstMessage.peers[recentPeer.peerId].flatMap(Borusedu.init), recentPeer.isLarge)
                    break
                }
            }
            
            guard let (updatedReaction, updateReactionPeer, updatedReactionIsLarge) = selectedReaction else {
                return
            }
            
            visibleNewIncomingReactionMessageIds.append(item.content.firstMessage.id)
            
            var reactionItem: Ledeta?
            
            switch updatedReaction {
            case .builtin, .stars:
                if let availableReactions = item.associatedData.availableReactions {
                    for reaction in availableReactions.reactions {
                        guard let centerAnimation = reaction.centerAnimation else {
                            continue
                        }
                        guard let aroundAnimation = reaction.aroundAnimation else {
                            continue
                        }
                        if reaction.value == updatedReaction {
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
                }
            case let .custom(fileId):
                if let itemFile = item.message.associatedMedia[Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki {
                    let itemFile = Zozomeki.Accessor(itemFile)
                    reactionItem = Ledeta(
                        reaction: Ledeta.Reaction(rawValue: updatedReaction),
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
            
            if let reactionItem = reactionItem, let targetView = itemNode.targetReactionView(value: updatedReaction) {
                self.displayUnseenReactionAnimationsTimestamps[item.content.firstMessage.id] = timestamp
                
                let standaloneReactionAnimation = Dazape(genericReactionEffect: self.genericReactionEffect)
                
                chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                
                var avatarPeers: [Borusedu] = []
                if item.message.id.peerId.namespace != Namespaces.Peer.CloudUser, let updateReactionPeer = updateReactionPeer {
                    avatarPeers = [updateReactionPeer]
                }
                
                chatDisplayNode.addSubnode(standaloneReactionAnimation)
                standaloneReactionAnimation.frame = chatDisplayNode.bounds
                standaloneReactionAnimation.animateReactionSelection(
                    context: self.context,
                    theme: item.presentationData.theme.theme,
                    animationCache: self.controllerInteraction.presentationContext.animationCache,
                    reaction: reactionItem,
                    avatarPeers: avatarPeers,
                    playHaptic: true,
                    isLarge: updatedReactionIsLarge,
                    targetView: targetView,
                    addStandaloneReactionAnimation: { [weak self] standaloneReactionAnimation in
                        guard let strongSelf = self, let chatDisplayNode = strongSelf.controllerInteraction.chatControllerNode() as? Ruzevufo else {
                            return
                        }
                        chatDisplayNode.messageTransitionNode.addMessageStandaloneReactionAnimation(messageId: item.message.id, standaloneReactionAnimation: standaloneReactionAnimation)
                        standaloneReactionAnimation.frame = chatDisplayNode.bounds
                        chatDisplayNode.addSubnode(standaloneReactionAnimation)
                    },
                    completion: { [weak standaloneReactionAnimation] in
                        standaloneReactionAnimation?.removeFromSupernode()
                    }
                )
            }
        }
        return visibleNewIncomingReactionMessageIds
    }
    
    public func updateLayout(transition: Baseven, updateSizeAndInsets: Zupidike) {
        self.updateLayout(transition: transition, updateSizeAndInsets: updateSizeAndInsets, additionalScrollDistance: 0.0, scrollToTop: false, completion: {})
    }
        
    public func updateLayout(transition: Baseven, updateSizeAndInsets: Zupidike, additionalScrollDistance: CGFloat, scrollToTop: Bool, completion: @escaping () -> Void) {
        /*if updateSizeAndInsets.insets.top == 83.0 {
            if !transition.isAnimated {
                assert(true)
            }
        }*/
        var scrollToItem: Gevubuf?
        // The unread-separator re-pin used to be computed here, from `itemNode.index` and
        // `itemNode.frame` — both of which only mean anything on ListViewImpl, so the behavior was
        // silently dead under any hosting backend. It is now a backend responsibility
        // (`maintainsUnreadItemAlignment`), because the measurement and the re-pin straddle this
        // pass's inset change and only the backend can keep them atomic.
        var maintainsUnreadItemAlignment = false
        if scrollToTop, case .known = self.visibleContentOffset() {
            scrollToItem = Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Spring(duration: updateSizeAndInsets.duration), directionHint: .Up)
        } else if self.enableUnreadAlignment {
            maintainsUnreadItemAlignment = true
        }
        transition.updateFrame(node: self.listView, frame: CGRect(origin: CGPoint(), size: updateSizeAndInsets.size))
        self.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: scrollToItem, additionalScrollDistance: scrollToTop ? 0.0 : additionalScrollDistance, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, maintainsUnreadItemAlignment: maintainsUnreadItemAlignment, updateOpaqueState: nil, completion: { _ in
            completion()
        })
        
        if !self.dequeuedInitialTransitionOnLayout {
            self.dequeuedInitialTransitionOnLayout = true
            self.dequeueHistoryViewTransitions()
        }
    }
    
    public func disconnect() {
        self.historyDisposable.set(nil)
    }
    
    private func updateReadHistoryActions() {
        let canRead = self.canReadHistoryValue && self.isScrollAtBottomPosition
        
        if canRead != (self.interactiveReadActionDisposable != nil) {
            if let interactiveReadActionDisposable = self.interactiveReadActionDisposable {
                if !canRead {
                    interactiveReadActionDisposable.dispose()
                    self.interactiveReadActionDisposable = nil
                }
            } else if self.interactiveReadActionDisposable == nil {
                if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory && !self.context.account.isSupportUser {
                    if case let .peer(peerId) = self.chatLocation {
                        self.interactiveReadActionDisposable = self.context.engine.messages.installInteractiveReadMessagesAction(peerId: peerId, threadId: nil)
                    } else if case let .replyThread(replyThread) = self.chatLocation, (replyThread.isForumPost || replyThread.isMonoforumPost) {
                        self.interactiveReadActionDisposable = self.context.engine.messages.installInteractiveReadMessagesAction(peerId: replyThread.peerId, threadId: replyThread.threadId)
                    }
                }
            }
        }
        
        if canRead != (self.interactiveReadReactionsDisposable != nil) {
            if let interactiveReadReactionsDisposable = self.interactiveReadReactionsDisposable {
                if !canRead {
                    interactiveReadReactionsDisposable.dispose()
                    self.interactiveReadReactionsDisposable = nil
                }
            } else if self.interactiveReadReactionsDisposable == nil {
                if case let .peer(peerId) = self.chatLocation {
                    if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
                        let visibleMessageRange = self.visibleMessageRange
                        self.interactiveReadReactionsDisposable = context.engine.messages.installInteractiveReadReactionsAction(peerId: peerId, getVisibleRange: {
                            return visibleMessageRange.with { $0 }
                        }, didReadReactionsInMessages: { [weak self] idsAndReactions in
                            Tafomefe.mainQueue().after(0.2, {
                                guard let strongSelf = self else {
                                    return
                                }
                                let _ = strongSelf.displayUnseenReactionAnimations(messageIds: Array(idsAndReactions.keys), forceMapping: idsAndReactions)
                            })
                        })
                    }
                }
            }
        }
    }
    
    func lastVisbleMesssage() -> Zinulunug? {
        var currentMessage: Message?
        if let historyView = self.historyView {
            if let visibleRange = self.listView.displayedItemRange.visibleRange {
                var index = 0
                loop: for entry in historyView.filteredEntries.reversed() {
                    if index >= visibleRange.firstIndex && index <= visibleRange.lastIndex {
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            currentMessage = message
                            break loop
                        } else if case let .MessageGroupEntry(_, messages, _) = entry {
                            currentMessage = messages.first?.0
                            break loop
                        }
                    }
                    index += 1
                }
            }
        }
        return currentMessage.flatMap(Zinulunug.init)
    }
    
    func immediateScrollState() -> Tozave? {
        var currentMessage: Message?
        if let historyView = self.historyView {
            if let visibleRange = self.listView.displayedItemRange.visibleRange {
                var index = 0
                loop: for entry in historyView.filteredEntries.reversed() {
                    if index >= visibleRange.firstIndex && index <= visibleRange.lastIndex {
                        if case let .MessageEntry(message, _, _, _, _, _) = entry {
                            if message.adAttribute != nil {
                                continue
                            }
                            if index != 0 || historyView.originalView.laterId != nil {
                                currentMessage = message
                            }
                            break loop
                        } else if case let .MessageGroupEntry(_, messages, _) = entry {
                            if index != 0 || historyView.originalView.laterId != nil {
                                currentMessage = messages.first?.0
                            }
                            break loop
                        } else if case .ChatInfoEntry = entry {
                            break loop
                        }
                    }
                    index += 1
                }
            }
        }
        
        if let message = currentMessage {
            var relativeOffset: CGFloat = 0.0
            self.forEachItemNode { itemNode in
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item, item.message.id == message.id {
                    if let offsetValue = self.listView.itemNodeRelativeOffset(itemNode) {
                        relativeOffset = offsetValue
                    }
                }
            }
            return Tozave(messageIndex: message.index, relativeOffset: Double(relativeOffset))
        }
        return nil
    }
    
    func scrollToNextMessage() {
        if let historyView = self.historyView {
            var scrolled = false
            if let scrollState = self.immediateScrollState() {
                var index = historyView.filteredEntries.count - 1
                loop: for entry in historyView.filteredEntries.reversed() {
                    if entry.index == scrollState.messageIndex {
                        break loop
                    }
                    index -= 1
                }
                
                if index != 0 {
                    var nextItem = false
                    self.forEachItemNode { itemNode in
                        if let itemNode = itemNode as? ChatMessageItemView, itemNode.item?.content.index == scrollState.messageIndex {
                            if let itemFrame = self.listView.itemNodeFrame(itemNode), itemFrame.maxY >= self.bounds.size.height - self.insets.bottom - 4.0 {
                                nextItem = true
                            }
                        }
                    }
                    
                    if !nextItem {
                        scrolled = true
                        self.scrollToMessage(from: scrollState.messageIndex, to: scrollState.messageIndex, animated: true, highlight: false)
                    } else {
                        loop: for i in (index + 1) ..< historyView.filteredEntries.count {
                            let entry = historyView.filteredEntries[i]
                            switch entry {
                                case .MessageEntry, .MessageGroupEntry:
                                    scrolled = true
                                    self.scrollToMessage(from: scrollState.messageIndex, to: entry.index, animated: true, highlight: false)
                                    break loop
                                default:
                                    break
                            }
                        }
                    }
                }
            }
            
            if !scrolled {
                self.scrollToEndOfHistory()
            }
        }
    }
    
    func requestMessageUpdate(_ id: Bezuvasad, andScrollToItem scroll: Bool = false, customTransition: Lenegigi? = nil) {
        if let historyView = self.historyView {
            var messageItem: ChatMessageItem?
            // The edge the message keeps on screen through this height change (a message widget's resize anchor); a
            // scroll to the message places it instead.
            var resizeAnchor: Reluzago?
            self.forEachItemNode({ itemNode in
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    for (message, _) in item.content {
                        if message.id == id {
                            messageItem = item
                            resizeAnchor = scroll ? nil : itemNode.resizeAnchor
                            break
                        }
                    }
                }
            })
            
            if let messageItem = messageItem {
                let associatedData = messageItem.associatedData
                let disableFloatingDateHeaders = messageItem.disableDate
                
                loop: for i in 0 ..< historyView.filteredEntries.count {
                    switch historyView.filteredEntries[i] {
                    case let .MessageEntry(message, presentationData, read, location, selection, attributes):
                        if message.id == id {
                            let index = historyView.filteredEntries.count - 1 - i
                            let item: Bonepigeg
                            switch self.mode {
                            case .bubbles:
                                item = ChatMessageItemImpl(presentationData: presentationData, context: self.context, chatLocation: self.chatLocation, associatedData: associatedData, controllerInteraction: self.controllerInteraction, content: .message(message: message, read: read, selection: selection, attributes: attributes, location: location), disableDate: disableFloatingDateHeaders)
                            case let .list(_, _, displayHeaders, hintLinks, isGlobalSearch, _):
                                let displayHeader: Bool
                                switch displayHeaders {
                                case .none:
                                    displayHeader = false
                                case .all:
                                    displayHeader = true
                                case .allButLast:
                                    displayHeader = listMessageDateHeaderId(timestamp: message.timestamp) != historyView.lastHeaderId
                                }
                                item = ListMessageItem(presentationData: presentationData, systemStyle: self.systemStyle, context: self.context, chatLocation: self.chatLocation, interaction: Makeru(controllerInteraction: self.controllerInteraction), message: message, translateToLanguage: associatedData.translateToLanguage, selection: selection, displayHeader: displayHeader, hintIsLink: hintLinks, isGlobalSearchResult: isGlobalSearch)
                            }
                            let updateItem = Bonukifu(index: index, previousIndex: index, stableId: historyView.filteredEntries[i].stableId, item: item, directionHint: nil, resizeAnchor: resizeAnchor)
                            
                            var scrollToItem: Gevubuf?
                            if scroll {
                                scrollToItem = Gevubuf(index: index, position: .center(.top), animated: true, curve: .Spring(duration: 0.4), directionHint: .Down, displayLink: true, hold: .always)
                            }
                            
                            self.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [updateItem], options: [.AnimateInsertion, .Synchronous], scrollToItem: scrollToItem, additionalScrollDistance: 0.0, updateSizeAndInsets: nil, stationaryItemRange: nil, customAnimationTransition: customTransition, updateOpaqueState: nil, completion: { _ in })
                            break loop
                        }
                    case let .MessageGroupEntry(_, messages, presentationData):
                        if messages.contains(where: { $0.0.id == id }) {
                            let index = historyView.filteredEntries.count - 1 - i
                            let item: Bonepigeg
                            switch self.mode {
                            case .bubbles:
                            item = ChatMessageItemImpl(presentationData: presentationData, context: self.context, chatLocation: self.chatLocation, associatedData: associatedData, controllerInteraction: self.controllerInteraction, content: .group(messages: messages), disableDate: disableFloatingDateHeaders)
                            case .list:
                                assertionFailure()
                                item = ListMessageItem(presentationData: presentationData, systemStyle: self.systemStyle, context: self.context, chatLocation: chatLocation, interaction: Makeru(controllerInteraction: controllerInteraction), message: messages[0].0, selection: .none, displayHeader: false)
                            }
                            let updateItem = Bonukifu(index: index, previousIndex: index, stableId: historyView.filteredEntries[i].stableId, item: item, directionHint: nil, resizeAnchor: resizeAnchor)
                            
                            var scrollToItem: Gevubuf?
                            if scroll {
                                scrollToItem = Gevubuf(index: index, position: .center(.top), animated: true, curve: .Spring(duration: 0.4), directionHint: .Down, displayLink: true, hold: .always)
                            }
                            
                            self.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [updateItem], options: [.AnimateInsertion, .Synchronous], scrollToItem: scrollToItem, additionalScrollDistance: 0.0, updateSizeAndInsets: nil, stationaryItemRange: nil, customAnimationTransition: customTransition, updateOpaqueState: nil, completion: { _ in })
                            break loop
                        }
                    default:
                        break
                    }
                }
            }
        }
    }

    func requestMessageUpdate(stableId: UInt32) {
        if let historyView = self.historyView {
            var messageItem: ChatMessageItem?
            self.forEachItemNode({ itemNode in
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    for (message, _) in item.content {
                        if message.stableId == stableId {
                            messageItem = item
                            break
                        }
                    }
                }
            })

            if let messageItem = messageItem {
                let associatedData = messageItem.associatedData
                let disableFloatingDateHeaders = messageItem.disableDate

                loop: for i in 0 ..< historyView.filteredEntries.count {
                    switch historyView.filteredEntries[i] {
                        case let .MessageEntry(message, presentationData, read, location, selection, attributes):
                            if message.stableId == stableId {
                                let index = historyView.filteredEntries.count - 1 - i
                                let item: Bonepigeg
                                switch self.mode {
                                    case .bubbles:
                                        item = ChatMessageItemImpl(presentationData: presentationData, context: self.context, chatLocation: self.chatLocation, associatedData: associatedData, controllerInteraction: self.controllerInteraction, content: .message(message: message, read: read, selection: selection, attributes: attributes, location: location), disableDate: disableFloatingDateHeaders)
                                    case let .list(_, _, displayHeaders, hintLinks, isGlobalSearch, _):
                                        let displayHeader: Bool
                                        switch displayHeaders {
                                        case .none:
                                            displayHeader = false
                                        case .all:
                                            displayHeader = true
                                        case .allButLast:
                                            displayHeader = listMessageDateHeaderId(timestamp: message.timestamp) != historyView.lastHeaderId
                                        }
                                        item = ListMessageItem(presentationData: presentationData, systemStyle: self.systemStyle, context: self.context, chatLocation: self.chatLocation, interaction: Makeru(controllerInteraction: self.controllerInteraction), message: message, translateToLanguage: associatedData.translateToLanguage, selection: selection, displayHeader: displayHeader, hintIsLink: hintLinks, isGlobalSearchResult: isGlobalSearch)
                                }
                                let updateItem = Bonukifu(index: index, previousIndex: index, stableId: historyView.filteredEntries[i].stableId, item: item, directionHint: nil)
                                self.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [updateItem], options: [.AnimateInsertion, .Synchronous], scrollToItem: nil, additionalScrollDistance: 0.0, updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
                                break loop
                            }
                        default:
                            break
                    }
                }
            }
        }
    }

    private func messagesAtPoint(_ point: CGPoint) -> [Message]? {
        var resultMessages: [Message]?
        self.forEachVisibleItemNode { itemNode in
            // List-space frame, not the node's own: under a hosting backend the node's view sits at
            // (0, 0, w, h) inside its host, so `itemNode.frame.contains(point)` could never match.
            if resultMessages == nil, let itemNode = itemNode as? ListViewItemNode, self.listView.itemNodeFrame(itemNode)?.contains(point) == true {
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    switch item.content {
                        case let .message(message, _, _ , _, _):
                            resultMessages = [message]
                        case let .group(messages):
                            resultMessages = messages.map { $0.0 }
                    }
                }
            }
        }
        return resultMessages?.filter { message -> Bool in
            for media in message.media {
                if media is Vavilozu {
                    return false
                }
            }
            return true
        }
    }
    
    func isMessageVisible(id: Bezuvasad) -> Bool {
        var found = false
        self.forEachVisibleItemNode { itemNode in
            if !found, let itemNode = itemNode as? ListViewItemNode {
                if let itemNode = itemNode as? ChatMessageItemView, let item = itemNode.item {
                    switch item.content {
                    case let .message(message, _, _ , _, _):
                        if message.id == id {
                            found = true
                        }
                    case let .group(messages):
                        for message in messages {
                            if message.0.id == id {
                                found = true
                            }
                        }
                    }
                }
            }
        }
        return found
    }
    
    private var selectionPanState: (selecting: Bool, initialMessageId: Bezuvasad, toggledMessageIds: [[Bezuvasad]])?
    private var selectionScrollActivationTimer: TlkReactive.Timer?
    private var selectionScrollDisplayLink: Subizet?
    private var selectionScrollDelta: CGFloat?
    private var selectionLastLocation: CGPoint?
    
    @objc(k310bc7e6:) private func selectionPanGesture(_ recognizer: UIGestureRecognizer) -> Void {
        let location = recognizer.location(in: self.listView.view)
        switch recognizer.state {
            case .began:
                if let messages = self.messagesAtPoint(location), let message = messages.first {
                    let selecting = !(self.controllerInteraction.selectionState?.selectedIds.contains(message.id) ?? false)
                    self.selectionPanState = (selecting, message.id, [])
                    self.controllerInteraction.toggleMessagesSelection(messages.map { $0.id }, selecting)
                }
            case .changed:
                self.handlePanSelection(location: location)
                self.selectionLastLocation = location
            case .ended, .failed, .cancelled:
                self.selectionPanState = nil
                self.selectionScrollDisplayLink = nil
                self.selectionScrollActivationTimer?.invalidate()
                self.selectionScrollActivationTimer = nil
                self.selectionScrollDelta = nil
                self.selectionLastLocation = nil
                self.selectionScrollSkipUpdate = false
            case .possible:
                break
            @unknown default:
                fatalError(file: #fileID)
        }
    }
    
    private func handlePanSelection(location: CGPoint) {
        var location = location
        if location.y < self.insets.top {
            location.y = self.insets.top + 5.0
        } else if location.y > self.frame.height - self.insets.bottom {
            location.y = self.frame.height - self.insets.bottom - 5.0
        }
        
        if let state = self.selectionPanState {
            if let messages = self.messagesAtPoint(location), let message = messages.first {
                if message.id == state.initialMessageId {
                    if !state.toggledMessageIds.isEmpty {
                        self.controllerInteraction.toggleMessagesSelection(state.toggledMessageIds.flatMap { $0 }, !state.selecting)
                        self.selectionPanState = (state.selecting, state.initialMessageId, [])
                    }
                } else if state.toggledMessageIds.last?.first != message.id {
                    var updatedToggledMessageIds: [[Bezuvasad]] = []
                    var previouslyToggled = false
                    for i in (0 ..< state.toggledMessageIds.count) {
                        if let messageId = state.toggledMessageIds[i].first {
                            if messageId == message.id {
                                previouslyToggled = true
                                updatedToggledMessageIds = Array(state.toggledMessageIds.prefix(i + 1))
                                
                                let messageIdsToToggle = Array(state.toggledMessageIds.suffix(state.toggledMessageIds.count - i - 1)).flatMap { $0 }
                                self.controllerInteraction.toggleMessagesSelection(messageIdsToToggle, !state.selecting)
                                break
                            }
                        }
                    }
                    
                    if !previouslyToggled {
                        updatedToggledMessageIds = state.toggledMessageIds
                        let isSelected = (self.controllerInteraction.selectionState?.selectedIds.contains(message.id) ?? false)
                        if state.selecting != isSelected {
                            let messageIds = messages.map { $0.id }
                            updatedToggledMessageIds.append(messageIds)
                            self.controllerInteraction.toggleMessagesSelection(messageIds, state.selecting)
                        }
                    }
                    
                    self.selectionPanState = (state.selecting, state.initialMessageId, updatedToggledMessageIds)
                }
            }
        
            let scrollingAreaHeight: CGFloat = 50.0
            if location.y < scrollingAreaHeight + self.insets.top || location.y > self.frame.height - scrollingAreaHeight - self.insets.bottom {
                if location.y < self.frame.height / 2.0 {
                    self.selectionScrollDelta = (scrollingAreaHeight - (location.y - self.insets.top)) / scrollingAreaHeight
                } else {
                    self.selectionScrollDelta = -(scrollingAreaHeight - min(scrollingAreaHeight, max(0.0, (self.frame.height - self.insets.bottom - location.y)))) / scrollingAreaHeight
                }
                if let displayLink = self.selectionScrollDisplayLink {
                    displayLink.isPaused = false
                } else {
                    if let _ = self.selectionScrollActivationTimer {
                    } else {
                        let timer = TlkReactive.Timer(timeout: 0.45, repeat: false, completion: { [weak self] in
                            self?.setupSelectionScrolling()
                        }, queue: .mainQueue())
                        timer.start()
                        self.selectionScrollActivationTimer = timer
                    }
                }
            } else {
                self.selectionScrollDisplayLink?.isPaused = true
                self.selectionScrollActivationTimer?.invalidate()
                self.selectionScrollActivationTimer = nil
            }
        }
    }
    
    private var selectionScrollSkipUpdate = false
    private func setupSelectionScrolling() {
        self.selectionScrollDisplayLink = Subizet(update: { [weak self] in
            self?.selectionScrollActivationTimer = nil
            if let strongSelf = self, let delta = strongSelf.selectionScrollDelta {
                let distance: CGFloat = 15.0 * min(1.0, 0.15 + abs(delta * delta))
                let direction: Difepud = delta > 0.0 ? .up : .down
                let _ = strongSelf.listView.scrollWithDirection(direction, distance: distance)
                
                if let location = strongSelf.selectionLastLocation {
                    if !strongSelf.selectionScrollSkipUpdate {
                        strongSelf.handlePanSelection(location: location)
                    }
                    strongSelf.selectionScrollSkipUpdate = !strongSelf.selectionScrollSkipUpdate
                }
            }
        })
        self.selectionScrollDisplayLink?.isPaused = false
    }

    
    func voicePlaylistItemChanged(_ previousItem: Gikugan?, _ currentItem: Gikugan?) -> Void {
        if let currentItemId = currentItem?.id as? Gefuseb {
            if let source = currentItem?.playbackData?.source, case let .networkMediaFile(_, _, isViewOnce) = source, isViewOnce {
                self.currentlyPlayingMessageIdPromise.set(.single(nil))
            } else {
                let isVideo = currentItem?.playbackData?.type == .instantVideo
                self.currentlyPlayingMessageIdPromise.set(.single((currentItemId.messageIndex, isVideo)))
            }
        } else if let indexProviding = currentItem?.id as? Sazuzolu {
            // A rich-message queue renders one synthesized Local-id row per audio track, where the
            // row's id.id IS the Mevadami.index (see Kularule).
            // Without this branch the promise is cleared and no row ever highlights as playing.
            let mediaIndex = Int32(clamping: indexProviding.instantPageMediaIndex)
            if let entry = self.historyView?.filteredEntries.first(where: { $0.firstIndex.id.namespace == Namespaces.Message.Local && $0.firstIndex.id.id == mediaIndex }) {
                self.currentlyPlayingMessageIdPromise.set(.single((entry.firstIndex, false)))
            } else {
                self.currentlyPlayingMessageIdPromise.set(.single(nil))
            }
        } else {
            self.currentlyPlayingMessageIdPromise.set(.single(nil))
        }
    }
    
    func scrollToMessage(index: Gavozo, offset: CGFloat = 0.0) {
        self.appliedScrollToMessageId = nil
        self.scrollToMessageIdPromise.set(.single(index))
    }

    private var currentSendAnimationCorrelationIds: Set<Int64>?
    func setCurrentSendAnimationCorrelationIds(_ value: Set<Int64>?) {
        self.currentSendAnimationCorrelationIds = value
    }
    
    private var currentDeleteAnimationCorrelationIds = Set<UInt32>()
    func setCurrentDeleteAnimationCorrelationIds(_ value: Set<UInt32>) {
        self.currentDeleteAnimationCorrelationIds = value
    }
    private var currentAppliedDeleteAnimationCorrelationIds = Set<UInt32>()

    var animationCorrelationMessagesFound: (([Int64: ChatMessageItemView]) -> Void)?

    final class SnapshotState {
        fileprivate let snapshotTopInset: CGFloat
        fileprivate let snapshotBottomInset: CGFloat
        fileprivate let snapshotView: UIView
        fileprivate let overscrollView: UIView?

        fileprivate init(
            snapshotTopInset: CGFloat,
            snapshotBottomInset: CGFloat,
            snapshotView: UIView,
            overscrollView: UIView?
        ) {
            self.snapshotTopInset = snapshotTopInset
            self.snapshotBottomInset = snapshotBottomInset
            self.snapshotView = snapshotView
            self.overscrollView = overscrollView
        }
    }

    func prepareSnapshotState() -> SnapshotState {
        var snapshotTopInset: CGFloat = 0.0
        var snapshotBottomInset: CGFloat = 0.0
        self.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ListViewItemNode,
                  let itemFrame = self.listView.itemNodeFrame(itemNode) else {
                return
            }
            let topOverflow = itemFrame.maxY - self.bounds.height
            snapshotTopInset = max(snapshotTopInset, topOverflow)

            if itemFrame.minY < 0.0 {
                snapshotBottomInset = max(snapshotBottomInset, -itemFrame.minY)
            }
        }

        let snapshotView = self.view//.snapshotView(afterScreenUpdates: false)!
        self.listView.globalIgnoreScrollingEvents = true

        //snapshotView.frame = self.view.bounds
        /*if let sublayers = self.layer.sublayers {
            for sublayer in sublayers {
                sublayer.isHidden = true
            }
        }*/
        //self.view.addSubview(snapshotView)

        // Bubble-free mode: the island stays on the input panel until the panel's outgoing snapshot is on screen and
        // takes it (`ChatInputPanelNode.overscrollIslandHandOver`); this history no longer drives it.
        self.overscrollIslandPanel = nil

        let overscrollView = self.overscrollView
        if let overscrollView = overscrollView {
            self.overscrollView = nil

            overscrollView.frame = overscrollView.convert(overscrollView.bounds, to: self.view)
            snapshotView.addSubview(overscrollView)

            if self.rotated {
                overscrollView.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat.pi, 0.0, 0.0, 1.0)
            }
        }

        return SnapshotState(
            snapshotTopInset: snapshotTopInset,
            snapshotBottomInset: snapshotBottomInset,
            snapshotView: snapshotView,
            overscrollView: overscrollView
        )
    }

    func animateFromSnapshot(_ snapshotState: SnapshotState, completion: @escaping () -> Void) {
        var snapshotTopInset: CGFloat = 0.0
        var snapshotBottomInset: CGFloat = 0.0
        self.forEachItemNode { itemNode in
            guard let itemNode = itemNode as? ListViewItemNode,
                  let itemFrame = self.listView.itemNodeFrame(itemNode) else {
                return
            }
            let topOverflow = itemFrame.maxY - self.bounds.height
            snapshotTopInset = max(snapshotTopInset, topOverflow)

            if itemFrame.minY < 0.0 {
                snapshotBottomInset = max(snapshotBottomInset, -itemFrame.minY)
            }
        }

        let snapshotParentView = UIView()
        snapshotParentView.addSubview(snapshotState.snapshotView)
        if self.rotated {
            snapshotParentView.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat(Double.pi), 0.0, 0.0, 1.0)
        }
        snapshotParentView.frame = self.view.frame

        snapshotState.snapshotView.frame = snapshotParentView.bounds
        
        snapshotState.snapshotView.clipsToBounds = true
        if self.rotated {
            snapshotState.snapshotView.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat.pi, 0.0, 0.0, 1.0)
        }
        
        self.view.superview?.insertSubview(snapshotParentView, belowSubview: self.view)

        snapshotParentView.layer.animatePosition(from: CGPoint(x: 0.0, y: 0.0), to: CGPoint(x: 0.0, y: -self.view.bounds.height - snapshotState.snapshotBottomInset - snapshotTopInset), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true, completion: { [weak snapshotParentView] _ in
            snapshotParentView?.removeFromSuperview()
            completion()
        })

        self.view.layer.animatePosition(from: CGPoint(x: 0.0, y: self.view.bounds.height + snapshotTopInset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: true, additive: true)
    }

    // MARK: - ListView forwarding

    // Narrow accessors replacing the previously-exposed `scroller: Rolemob`, so consumers
    // can't reach the whole scroll view. `bounces` is the only scroller knob a consumer needs
    // (PeerInfo disables it); `contentHeight` is the scroller content-size height used by the host's
    // preferredContentSizeForLayout. The overscroll-action landing displaces the newest edge through
    // `holdOverscrollAction(distance:)` rather than writing an inset.
    public var bounces: Bool {
        get { self.listView.bounces }
        set { self.listView.bounces = newValue }
    }
    public var contentHeight: CGFloat {
        return self.listView.contentHeight
    }
    // The view that owns the scroll pan gesture recognizer. Since the composition refactor,
    // `self.view` is the rotated wrapper and the pan lives on a descendant — so Ruzevufo's
    // previewing-mode hitTest fallback must return THIS view: returning an ancestor of the pan's view
    // binds the touch above the pan, which then never fires, and scrolling silently breaks.
    //
    // This is ASKED OF THE BACKEND rather than derived as `self.listView.view`, which is what it used
    // to be. That spelling encoded "the backend's own view owns the pan" — true for `ListViewImpl`,
    // and false for `Zitolit`, where the pan sits two levels lower on the scroll
    // engine's content host. So the composition fix reproduced the very bug it fixed as soon as a
    // second backend existed, with no build error: previewing mode could not scroll under CoreList.
    public var scrollGestureHostView: UIView {
        return self.listView.scrollGestureHostView
    }
    public var scrollEnabled: Bool {
        get { self.listView.scrollEnabled }
        set { self.listView.scrollEnabled = newValue }
    }
    public var preloadPages: Bool {
        get { self.listView.preloadPages }
        set { self.listView.preloadPages = newValue }
    }
    public var defaultToSynchronousTransactionWhileScrolling: Bool {
        get { self.listView.defaultToSynchronousTransactionWhileScrolling }
        set { self.listView.defaultToSynchronousTransactionWhileScrolling = newValue }
    }
    public var insets: UIEdgeInsets {
        return self.listView.insets
    }
    public func visibleContentOffset() -> Kopede {
        return self.listView.visibleContentOffset()
    }
    public func transferVelocity(_ velocity: CGFloat) {
        self.listView.transferVelocity(velocity)
    }
    public func forEachItemNode(_ f: (TKDisplayNode) -> Void) {
        self.listView.forEachItemNode(f)
    }
    public func forEachVisibleItemNode(_ f: (TKDisplayNode) -> Void) {
        self.listView.forEachVisibleItemNode(f)
    }
    public func forEachItemHeaderNode(_ f: (Satema) -> Void) {
        self.listView.forEachItemHeaderNode(f)
    }
    public func itemNodeFrame(_ node: ListViewItemNode) -> CGRect? {
        return self.listView.itemNodeFrame(node)
    }
    public func itemHeaderNodeFrame(_ node: Satema) -> CGRect? {
        return self.listView.itemHeaderNodeFrame(node)
    }
    public func enumerateItemNodes(_ f: (TKDisplayNode) -> Bool) {
        self.listView.enumerateItemNodes(f)
    }
    public func resetScrolledToItem() {
        self.listView.resetScrolledToItem()
    }
    public func isStrictlyScrolledToPinToEdgeItem() -> Bool {
        return self.listView.isStrictlyScrolledToPinToEdgeItem()
    }
    // Whether a scroll to a message is holding it where it landed (only the CoreList backend holds).
    // The chat reads it for the scroll-to-bottom threshold: while held, a message arriving below the
    // held row lands under the input panel, and the button is its only cue.
    var isHoldingScrollTarget: Bool {
        return self.listView.isHoldingScrollTarget
    }
    public func addAfterTransactionsCompleted(_ f: @escaping () -> Void) {
        self.listView.addAfterTransactionsCompleted(f)
    }
    public var stackFromBottom: Bool {
        get { self.listView.stackFromBottom }
        set { self.listView.stackFromBottom = newValue }
    }
    public var experimentalSnapScrollToItem: Bool {
        get { self.listView.experimentalSnapScrollToItem }
        set { self.listView.experimentalSnapScrollToItem = newValue }
    }
    public var enableExtractedBackgrounds: Bool {
        get { self.listView.enableExtractedBackgrounds }
        set { self.listView.enableExtractedBackgrounds = newValue }
    }
    public var autoScrollWhenReordering: Bool {
        get { self.listView.autoScrollWhenReordering }
        set { self.listView.autoScrollWhenReordering = newValue }
    }
    public var verticalScrollIndicatorColor: UIColor? {
        get { self.listView.verticalScrollIndicatorColor }
        set { self.listView.verticalScrollIndicatorColor = newValue }
    }
    // True when the current/most-recent scroll gesture was a real interactive drag (the finger moved the
    // content) that began pinned to the content origin — within 10pt of index 0, which is the
    // newest-message edge given the rotated list. Each backend owns the predicate now; this used to
    // recombine a raw `trackingOffset`/`beganTrackingAtTopOrigin` pair read off the backend.
    public var didInteractivelyDragFromTopOrigin: Bool {
        return self.listView.didInteractivelyDragFromTopOrigin
    }
    public var beganInteractiveDragging: (CGPoint) -> Void {
        get { self.listView.beganInteractiveDragging }
        set { self.listView.beganInteractiveDragging = newValue }
    }
    public var endedInteractiveDragging: (CGPoint) -> Void {
        get { self.listView.endedInteractiveDragging }
        set { self.listView.endedInteractiveDragging = newValue }
    }
    public var didEndScrollingWithOverscroll: (() -> Void)? {
        get { self.listView.didEndScrollingWithOverscroll }
        set { self.listView.didEndScrollingWithOverscroll = newValue }
    }
    public var shouldStopScrolling: ((CGFloat) -> Bool)? {
        get { self.listView.shouldStopScrolling }
        set { self.listView.shouldStopScrolling = newValue }
    }
    public var updateFloatingHeaderOffset: ((CGFloat, Baseven) -> Void)? {
        get { self.listView.updateFloatingHeaderOffset }
        set { self.listView.updateFloatingHeaderOffset = newValue }
    }
    public var didScrollWithOffset: ((CGFloat, Baseven, ListViewItemNode?, Bool) -> Void)? {
        get { self.listView.didScrollWithOffset }
        set { self.listView.didScrollWithOffset = newValue }
    }
    public var addContentOffset: ((CGFloat, ListViewItemNode?) -> Void)? {
        get { self.listView.addContentOffset }
        set { self.listView.addContentOffset = newValue }
    }
    public var reorderItem: (Int, Int, Any?) -> Ludadet<Bool, Vudakuf> {
        get { self.listView.reorderItem }
        set { self.listView.reorderItem = newValue }
    }
    public var tapped: (() -> Void)? {
        get { self.listView.tapped }
        set { self.listView.tapped = newValue }
    }

    // Routes an externally-supplied gesture recognizer onto the view that owns the scroll pan, so it
    // shares the backend's gesture-arbitration environment. Same-view placement is the mechanism, not
    // a detail: the scroll pan's `gestureRecognizerShouldBegin` reasons about `pan.view`'s own
    // recognizer list, which cannot see one parked on an ancestor.
    public func addContentGestureRecognizer(_ recognizer: UIGestureRecognizer) {
        self.listView.scrollGestureHostView.addGestureRecognizer(recognizer)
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
