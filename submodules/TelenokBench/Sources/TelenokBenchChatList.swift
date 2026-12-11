import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Nemobig
import Rebesosov
import Laboseman
import Negedezut
import Saforifod
import Kesenab
import Gukokanuk

/// The chat's feed as the chat builds it: the REAL bubbles (`ChatMessageItemImpl` → `ChatMessageBubbleItemNode`) in one
/// of the chat's history backends, inside a π-rotated wrapper as `ChatHistoryListNodeImpl` puts it (the newest message
/// at the bottom). Synthetic, as in the widget harness (Tests/WidgetHarness): the wrapper, the interaction closures
/// (no-ops) and the messages (`TelenokBenchFixture`).
final class TelenokBenchChatList: TelenokBenchList {
    enum Backend {
        /// `makeCoreListChatHistoryBackend(rotated: true)`: the chat's default since November 2026.
        case coreList
        /// `ListViewImpl` with `rotated`: the backend before CoreList (`ios_killswitch_disable_corelist_chat_backend`).
        case listView
    }

    let view: UIView
    private let wrapper: TKDisplayNode
    private let backend: Backend
    private let listView: ChatHistoryListViewBackend
    private let context: AccountContext
    private let accountPeer: Borusedu
    private var controllerInteraction: ChatControllerInteraction?
    /// Oldest first.
    private var messages: [EngineRawMessage] = []
    /// The list's sign for "older": +1 or -1, found once after the first load (`calibrate`).
    private var olderSign: CGFloat = 1.0
    private var calibrated = false
    private var itemsMade = 0
    private var itemMakeMs = 0.0

    init(context: AccountContext, backend: Backend) {
        self.context = context
        self.backend = backend
        self.accountPeer = Borusedu(Veponis(
            id: context.account.peerId, accessHash: nil, firstName: "Bench", lastName: "Account", username: nil, phone: nil,
            photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil,
            nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil,
            verificationIconFileId: nil))
        self.wrapper = TKDisplayNode()
        // The chat's history is bottom-up: the wrapper is rotated and the items are laid out rotated back.
        self.wrapper.transform = CATransform3DMakeRotation(CGFloat(Double.pi), 0.0, 0.0, 1.0)
        switch backend {
        case .coreList:
            self.listView = makeCoreListChatHistoryBackend(rotated: true)
        case .listView:
            let listView = ListViewImpl()
            listView.rotated = true
            self.listView = listView
        }
        // As the chat sets its history up (`ChatHistoryListNodeImpl.init`).
        self.listView.preloadPages = false
        self.wrapper.addSubnode(self.listView)
        self.view = self.wrapper.view
        self.controllerInteraction = self.makeControllerInteraction()
    }

    // MARK: - TelenokBenchList

    func load(_ messages: [EngineRawMessage]) {
        let previousCount = self.messages.count
        self.messages = messages
        let start = CACurrentMediaTime()
        // Index 0 is the bottom of the rotated list: the newest message.
        let items = messages.reversed().map(self.makeItem)
        self.itemMakeMs += (CACurrentMediaTime() - start) * 1000.0
        let inserts = items.enumerated().map { offset, item in
            Bokotifug(index: offset, previousIndex: nil, stableId: self.stableId(atListIndex: offset), item: item, directionHint: nil)
        }
        self.listView.chatHistoryTransaction(
            deleteIndices: (0 ..< previousCount).map { Zalotuva(index: $0, directionHint: nil) },
            insertIndicesAndItems: inserts,
            updateIndicesAndItems: [],
            options: [.Synchronous, .LowLatency],
            scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: false, curve: .Default(duration: nil), directionHint: .Up),
            updateOpaqueState: nil)
        self.calibrated = false
    }

    func receive(_ message: EngineRawMessage) {
        self.messages.append(message)
        let item = self.makeItem(message)
        // As the chat inserts an arriving message at the newest end (`Ropufaf`'s view transition).
        self.listView.chatHistoryTransaction(
            deleteIndices: [],
            insertIndicesAndItems: [Bokotifug(index: 0, previousIndex: nil, stableId: UInt64(message.stableId), item: item, directionHint: .Down)],
            updateIndicesAndItems: [],
            options: [.AnimateInsertion, .LowLatency],
            updateOpaqueState: nil)
    }

    func update(_ message: EngineRawMessage) {
        guard let offset = self.messages.lastIndex(where: { $0.stableId == message.stableId }) else {
            return
        }
        self.messages[offset] = message
        // Index 0 is the newest message.
        let index = self.messages.count - 1 - offset
        let item = self.makeItem(message)
        // As the chat applies a message's new version in place (`Ropufaf`'s update transition).
        self.listView.chatHistoryTransaction(
            deleteIndices: [],
            insertIndicesAndItems: [],
            updateIndicesAndItems: [Bonukifu(index: index, previousIndex: index, stableId: UInt64(message.stableId), item: item, directionHint: nil)],
            options: [.AnimateInsertion, .LowLatency],
            updateOpaqueState: nil)
    }

    func updateLayout(size: CGSize, topInset: CGFloat, bottomInset: CGFloat) {
        self.wrapper.frame = CGRect(origin: CGPoint(), size: size)
        // Rotated: the list's top inset is the screen's bottom.
        let insets = UIEdgeInsets(top: bottomInset, left: 0.0, bottom: topInset, right: 0.0)
        self.listView.frame = CGRect(origin: CGPoint(), size: size)
        self.listView.chatHistoryTransaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], updateSizeAndInsets: Zupidike(size: size, insets: insets, duration: 0.0, curve: .Default(duration: nil)), updateOpaqueState: nil)
    }

    func scroll(by distance: CGFloat) -> Bool {
        guard distance != 0.0 else {
            return false
        }
        if !self.calibrated {
            self.calibrate()
        }
        return self.move(by: distance * self.olderSign)
    }

    func counters() -> [String: Any] {
        var itemNodes = 0
        self.listView.forEachItemNode { _ in
            itemNodes += 1
        }
        return [
            "backend": self.backend == .coreList ? "CoreList" : "ListViewImpl",
            "messages": self.messages.count,
            "itemsMade": self.itemsMade,
            "itemMakeMs": TelenokBenchStatsRound.value(self.itemMakeMs, 10.0),
            "loadedItemNodes": itemNodes
        ]
    }

    // MARK: - Scrolling

    /// Moves the list's content offset by `delta` in list space (positive = larger offsets), as a finger's pan does: the
    /// list then runs its usual scroll pass. `ListViewImpl` through its scroll view (its `scrollViewDidScroll`, so new
    /// rows lay out asynchronously as in a real scroll; `scrollWithDirection` would force them synchronous), CoreList
    /// through `scrollWithDirection` (`Rezamibu.scroll(by:)`, the path its own pan drives).
    private func move(by delta: CGFloat) -> Bool {
        if let listView = self.listView as? ListViewImpl {
            let scroller = listView.scroller
            let initial = scroller.contentOffset
            var target = initial
            target.y = max(scroller.contentInset.top, min(initial.y + delta, scroller.contentSize.height - scroller.frame.height))
            guard abs(target.y - initial.y) > 0.01 else {
                return false
            }
            scroller.setContentOffset(target, animated: false)
            return true
        }
        return self.listView.scrollWithDirection(delta > 0.0 ? .down : .up, distance: abs(delta))
    }

    /// Finds which way is "older": at the newest end only one way moves. Index 0 (the newest message) is at offset 0 in
    /// list space on both backends, so older is normally +1; the probe keeps a scenario from running at an edge if a
    /// backend says otherwise.
    private func calibrate() {
        self.calibrated = true
        self.olderSign = 1.0
        if self.move(by: 1.0) {
            let _ = self.move(by: -1.0)
        } else if self.move(by: -1.0) {
            let _ = self.move(by: 1.0)
            self.olderSign = -1.0
        }
    }

    // MARK: - Items

    private func stableId(atListIndex index: Int) -> UInt64 {
        return UInt64(self.messages[self.messages.count - 1 - index].stableId)
    }

    private func makeItem(_ message: EngineRawMessage) -> Bonepigeg {
        self.itemsMade += 1
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let chatPresentationData = Suponat(
            theme: Gitafonu(theme: presentationData.theme, wallpaper: presentationData.chatWallpaper),
            fontSize: presentationData.chatFontSize, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat,
            nameDisplayOrder: presentationData.nameDisplayOrder, disableAnimations: false, largeEmoji: false,
            chatBubbleCorners: presentationData.chatBubbleCorners)
        let associatedData = Kepumis(automaticDownloadPeerType: .contact, automaticDownloadPeerId: nil, automaticDownloadNetworkType: .wifi, isRecentActions: false, isCopyProtectionEnabled: false, availableReactions: nil, availableMessageEffects: nil, savedMessageTags: nil, defaultReaction: nil, areStarReactionsEnabled: false, isPremium: false, accountPeer: self.accountPeer)
        return ChatMessageItemImpl(presentationData: chatPresentationData, context: self.context, chatLocation: .peer(id: TelenokBenchFixture.chatPeer.id), associatedData: associatedData, controllerInteraction: self.controllerInteraction!, content: .message(message: message, read: true, selection: .none, attributes: Lomikal(), location: nil))
    }

    // MARK: - The interaction (no-ops: the benchmark only scrolls)

    private func makeControllerInteraction() -> ChatControllerInteraction {
        return ChatControllerInteraction(openMessage: { _, _ in
            return false }, openPeer: { _, _, _, _ in }, openPeerMention: { _, _ in }, openMessageContextMenu: { _, _, _, _, _, _ in
            }, openMessageReactionContextMenu: { _, _, _, _ in
            }, updateMessageReaction: { _, _, _, _ in
            }, activateMessagePinch: { _ in
            }, openMessageContextActions: { _, _, _, _ in }, navigateToMessage: { _, _, _ in }, navigateToMessageStandalone: { _ in
            }, navigateToThreadMessage: { _, _, _ in
            }, tapMessage: nil, clickThroughMessage: { _, _ in
        }, toggleMessagesSelection: { _, _ in }, sendCurrentMessage: { _, _ in }, sendMessage: { _, _ in }, sendSticker: { _, _, _, _, _, _, _, _, _ in return false }, sendEmoji: { _, _, _ in }, sendGif: { _, _, _, _, _ in return false }, sendBotContextResultAsGif: { _, _, _, _, _, _ in
            return false
        }, editGif: { _, _ in
        }, requestMessageActionCallback: { _, _, _, _, _ in }, requestMessageActionUrlAuth: { _, _ in }, activateSwitchInline: { _, _, _ in }, openUrl: { _ in
        }, openExternalInstantPage: { _ in
        }, shareCurrentLocation: { _ in }, shareAccountContact: { _ in }, sendBotCommand: { _, _ in }, openInstantPage: { _, _ in  }, openWallpaper: { _ in  }, openTheme: { _ in  }, openHashtag: { _, _ in }, updateInputState: { _ in }, updateInputMode: { _ in }, updatePresentationState: { _ in }, openMessageShareMenu: { _ in
        }, presentController: { _, _ in
        }, presentControllerInCurrent: { _, _ in
        }, navigationController: {
            return nil
        }, chatControllerNode: { [weak self] in
            return self?.wrapper
        }, presentGlobalOverlayController: { _, _ in
        }, callPeer: { _, _ in }, openConferenceCall: { _ in
        }, longTap: { _, _ in }, todoItemLongTap: { _, _ in }, pollOptionLongTap: { _, _ in
        }, openCheckoutOrReceipt: { _, _ in }, openSearch: { }, setupReply: { _ in
        }, canSetupReply: { _ in
            return .reply
        }, canSendMessages: {
            return false
        }, navigateToFirstDateMessage: { _, _ in
        }, requestRedeliveryOfFailedMessages: { _ in
        }, addContact: { _ in
        }, rateCall: { _, _, _ in
        }, requestSelectMessagePollOptions: { _, _ in
        }, requestAddMessagePollOption: { _, _, _, _, _ in
        }, requestOpenMessagePollResults: { _, _ in
        }, openAppStorePage: {
        }, displayMessageTooltip: { _, _, _, _, _ in
        }, seekToTimecode: { _, _, _ in
        }, scheduleCurrentMessage: { _ in
        }, sendScheduledMessagesNow: { _ in
        }, editScheduledMessagesTime: { _ in
        }, performTextSelectionAction: { _, _, _, _, _ in
        }, displayImportedMessageTooltip: { _ in
        }, displaySwipeToReplyHint: {
        }, dismissReplyMarkupMessage: { _ in
        }, openMessagePollResults: { _, _ in
        }, openPollCreation: { _, _ in
        }, openPollMedia: { _, _ in
        }, displayPollSolution: { _, _ in
        }, displayPsa: { _, _ in
        }, displayDiceTooltip: { _ in
        }, animateDiceSuccess: { _, _ in
        }, displayPremiumStickerTooltip: { _, _ in
        }, displayEmojiPackTooltip: { _, _ in
        }, openPeerContextMenu: { _, _, _, _, _ in
        }, openMessageReplies: { _, _, _ in
        }, openReplyThreadOriginalMessage: { _ in
        }, openMessageStats: { _ in
        }, editMessageMedia: { _, _ in
        }, copyText: { _ in
        }, displayUndo: { _ in
        }, isAnimatingMessage: { _ in
            return false
        }, getMessageTransitionNode: {
            return nil
        }, updateChoosingSticker: { _ in
        }, commitEmojiInteraction: { _, _, _, _ in
        }, openLargeEmojiInfo: { _, _, _ in
        }, openJoinLink: { _ in
        }, openWebView: { _, _, _, _, _ in
        }, activateAdAction: { _, _, _, _ in
        }, adContextAction: { _, _, _ in
        }, removeAd: { _ in
        }, openRequestedPeerSelection: { _, _, _, _ in
        }, saveMediaToFiles: { _ in
        }, openNoAdsDemo: {
        }, openAdsInfo: {
        }, displayGiveawayParticipationStatus: { _ in
        }, openPremiumStatusInfo: { _, _, _, _ in
        }, openRecommendedChannelContextMenu: { _, _, _ in
        }, openGroupBoostInfo: { _, _ in
        }, openStickerEditor: {
        }, openAgeRestrictedMessageMedia: { _, _ in
        }, playMessageEffect: { _ in
        }, editMessageFactCheck: { _ in
        }, sendGift: { _ in
        }, openUniqueGift: { _ in
        }, openMessageFeeException: {
        }, requestMessageUpdate: { _, _, _ in
        }, cancelInteractiveKeyboardGestures: {
        }, dismissTextInput: {
        }, scrollToMessageId: { _, _ in
        }, scrollToMessageIdWithAnchor: { _, _ in
        }, navigateToStory: { _, _ in
        }, attemptedNavigationToPrivateQuote: { _ in
        }, forceUpdateWarpContents: {
        }, playShakeAnimation: {
        }, displayQuickShare: { _, _ ,_ in
        }, updateChatLocationThread: { _, _ in
        }, requestToggleTodoMessageItem: { _, _, _ in
        }, displayTodoToggleUnavailable: { _ in
        }, openStarsPurchase: { _ in
        }, openRankInfo: { _, _, _ in
        }, openSetPeerAvatar: {
        }, displayPollRestrictedToast: { _ in
        }, automaticMediaDownloadSettings: Tikilav.defaultSettings,
        pollActionState: Gisamage(), stickerSettings: Liboze(), presentationContext: Befisedi(context: self.context, backgroundNode: nil))
    }
}

/// Rounding for the report's numbers.
enum TelenokBenchStatsRound {
    static func value(_ x: Double, _ scale: Double) -> Double {
        return (x * scale).rounded() / scale
    }
}
