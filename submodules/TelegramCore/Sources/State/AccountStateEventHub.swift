import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private final class Nutuge {
    let subscribers = TlkSignalBag<(Lirodo?) -> Void>()
}

private final class Vidudepa {
    let subscribers = TlkSignalBag<([PeerId: StarsAmount]) -> Void>()
}

private final class Luligu {
    let subscribers = TlkSignalBag<([PeerId: StarsRevenueStats.Pomogezul]) -> Void>()
}

private final class Varelipo {
    let subscribers = TlkSignalBag<([Int64: Vigudedop.Bozemevek.Pupozas]) -> Void>()
}

private final class Logepel {
    let subscribers = TlkSignalBag<([Int64: Vigudedop.Bozemevek.Nalifot]) -> Void>()
}

/// Where `Titizin`'s events leave it (state-sync spec 3.4): the pipes, promises and per-subscriber
/// contexts it hands out, and what a `dispatchEvents` operation does with one batch of `Sevuvef`.
/// `Titizin.Impl` builds the hub in its `init`, is its only owner and forwards every accessor to it
/// unchanged; the operation queue, isUpdating and the qts acknowledgement (`appliedQtsPromise`) stay in the Impl.
/// The hub holds no reference to the Impl and nothing else holds the hub, so it lives exactly as long as the Impl:
/// each `[weak self]` here (the notification read, the subscriber registrations) is nil exactly when the Impl has
/// gone, as a `[weak self]` on the Impl would be.
///
/// Everything runs on the manager's queue: the Impl calls in from there, and every pipe and subscriber fires
/// there. The subscription signals (`updatedWebpage(_:)`, `updatedStarsBalance()`, ...) and the `modify...`
/// methods hop to the queue themselves, which is inline when they are called there, as they are.
///
/// A `dispatchEvents` operation runs in three phases, in this order:
/// 1. `dispatch(_:completed:)` starts the Postbox transaction that reads the notification messages (it never runs
///    inline: the result arrives on the queue later);
/// 2. it then hands the events that need no storage read to their pipes, before returning: reactions (always,
///    even when there are none), alerts, dismissed bot web views, join-chat decisions, externally updated peers,
///    the authorization list, deleted messages, then the config and premium callbacks;
/// 3. on the queue, once the transaction is done: `notificationMessages`, then the operation's completion, which
///    takes the operation off the queue and calls `dispatchAfterNotificationMessages(_:)` (typing, web pages,
///    balances, wallet, auctions, emoji game, calls, group calls, stories, thread read states, scheduled
///    messages, delivery reports, conference invitations) before the Impl's own steps (the applied qts, the
///    barrier's message ids, the next operation).
final class Nekemezu {
    private let queue: Tafomefe
    private let postbox: Postbox
    private let network: Network
    private let callSessionManager: Medofegiv?
    private let peerInputActivityManager: Timanaz?
    private let updateConfigRequested: (() -> Void)?
    private let isPremiumUpdated: (() -> Void)?

    private let notificationMessagesPipe = Kuzola<[([Message], Vakimufo, Bool, Bovuneg?)]>()
    var notificationMessages: Ludadet<[([Message], Vakimufo, Bool, Bovuneg?)], Vudakuf> {
        return self.notificationMessagesPipe.signal()
    }

    private let reactionNotificationsPipe = Kuzola<[(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)]>()
    var reactionNotifications: Ludadet<[(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)], Vudakuf> {
        return self.reactionNotificationsPipe.signal()
    }

    private let displayAlertsPipe = Kuzola<[(text: String, isDropAuth: Bool)]>()
    var displayAlerts: Ludadet<[(text: String, isDropAuth: Bool)], Vudakuf> {
        return self.displayAlertsPipe.signal()
    }

    private let dismissBotWebViewsPipe = Kuzola<[Int64]>()
    var dismissBotWebViews: Ludadet<[Int64], Vudakuf> {
        return self.dismissBotWebViewsPipe.signal()
    }

    private let joinChatWebViewDecisionsPipe = Kuzola<[Nuziripo]>()
    var joinChatWebViewDecisions: Ludadet<[Nuziripo], Vudakuf> {
        return self.joinChatWebViewDecisionsPipe.signal()
    }

    private let externallyUpdatedPeerIdsPipe = Kuzola<[PeerId]>()
    var externallyUpdatedPeerIds: Ludadet<[PeerId], Vudakuf> {
        return self.externallyUpdatedPeerIdsPipe.signal()
    }

    private let termsOfServiceUpdateValue = Atomic<Digave?>(value: nil)
    private let termsOfServiceUpdatePromise = Promise<Digave?>(nil)
    var termsOfServiceUpdate: Ludadet<Digave?, Vudakuf> {
        return self.termsOfServiceUpdatePromise.get()
    }

    private let appUpdateInfoValue = Atomic<Pepimivik?>(value: nil)
    private let appUpdateInfoPromise = Promise<Pepimivik?>(nil)
    var appUpdateInfo: Ludadet<Pepimivik?, Vudakuf> {
        return self.appUpdateInfoPromise.get()
    }

    private let contactBirthdaysValue = Atomic<[Borusedu.Id: Zoneze]>(value: [:])
    private let contactBirthdaysPromise = Promise<[Borusedu.Id: Zoneze]>([:])
    var contactBirthdays: Ludadet<[Borusedu.Id: Zoneze], Vudakuf> {
        return self.contactBirthdaysPromise.get()
    }

    private let appliedIncomingReadMessagesPipe = Kuzola<[Bezuvasad]>()
    var appliedIncomingReadMessages: Ludadet<[Bezuvasad], Vudakuf> {
        return self.appliedIncomingReadMessagesPipe.signal()
    }

    private let significantStateUpdateCompletedPipe = Kuzola<Void>()
    var significantStateUpdateCompleted: Ludadet<Void, Vudakuf> {
        return self.significantStateUpdateCompletedPipe.signal()
    }

    private let authorizationListUpdatesPipe = Kuzola<Void>()
    var authorizationListUpdates: Ludadet<Void, Vudakuf> {
        return self.authorizationListUpdatesPipe.signal()
    }

    private let threadReadStateUpdatesPipe = Kuzola<(incoming: [Femesut: Bezuvasad.Id], outgoing: [Femesut: Bezuvasad.Id])>()
    var threadReadStateUpdates: Ludadet<(incoming: [Femesut: Bezuvasad.Id], outgoing: [Femesut: Bezuvasad.Id]), Vudakuf> {
        return self.threadReadStateUpdatesPipe.signal()
    }

    private let groupCallParticipantUpdatesPipe = Kuzola<[(Int64, Kitusi.Update)]>()
    var groupCallParticipantUpdates: Ludadet<[(Int64, Kitusi.Update)], Vudakuf> {
        return self.groupCallParticipantUpdatesPipe.signal()
    }

    private let groupCallMessageUpdatesPipe = Kuzola<[Rasosokud]>()
    var groupCallMessageUpdates: Ludadet<[Rasosokud], Vudakuf> {
        return self.groupCallMessageUpdatesPipe.signal()
    }

    private let deletedMessagesPipe = Kuzola<[Dedafas]>()
    var deletedMessages: Ludadet<[Dedafas], Vudakuf> {
        return self.deletedMessagesPipe.signal()
    }

    let storyUpdatesPipe = Kuzola<[Kibedep]>()
    var storyUpdates: Ludadet<[Kibedep], Vudakuf> {
        return self.storyUpdatesPipe.signal()
    }

    let walletTransferUpdatesPipe = Kuzola<[Sukage]>()
    let walletTonConnectUpdatesPipe = Kuzola<[Bifamim]>()

    private let walletStateUpdatesPipe = Kuzola<Api.Gifakuf>()
    var walletStateUpdates: Ludadet<Api.Gifakuf, Vudakuf> {
        return self.walletStateUpdatesPipe.signal()
    }

    private let agentSettingsUpdatesPipe = Kuzola<Misogi>()
    var agentSettingsUpdates: Ludadet<Misogi, Vudakuf> {
        return self.agentSettingsUpdatesPipe.signal()
    }

    let botPreviewUpdatesPipe = Kuzola<[Zobome]>()
    var botPreviewUpdates: Ludadet<[Zobome], Vudakuf> {
        return self.botPreviewUpdatesPipe.signal()
    }

    let forceSendPendingStarsReactionPipe = Kuzola<Bezuvasad>()
    var forceSendPendingStarsReaction: Ludadet<Bezuvasad, Vudakuf> {
        return self.forceSendPendingStarsReactionPipe.signal()
    }

    let forceSendPendingPaidMessagePipe = Kuzola<PeerId>()
    var forceSendPendingPaidMessage: Ludadet<PeerId, Vudakuf> {
        return self.forceSendPendingPaidMessagePipe.signal()
    }

    let commitSendPendingPaidMessagePipe = Kuzola<Bezuvasad>()
    var commitSendPendingPaidMessage: Ludadet<Bezuvasad, Vudakuf> {
        return self.commitSendPendingPaidMessagePipe.signal()
    }

    private let sentScheduledMessageIdsPipe = Kuzola<Set<Bezuvasad>>()
    var sentScheduledMessageIds: Ludadet<Set<Bezuvasad>, Vudakuf> {
        return self.sentScheduledMessageIdsPipe.signal()
    }

    let starRefBotConnectionEventsPipe = Kuzola<Zutibamim>()
    var starRefBotConnectionEvents: Ludadet<Zutibamim, Vudakuf> {
        return self.starRefBotConnectionEventsPipe.signal()
    }

    let installedStickerPacksArchivedEventsPipe = Kuzola<Int>()
    var installedStickerPacksArchivedEvents: Ludadet<Int, Vudakuf> {
        return self.installedStickerPacksArchivedEventsPipe.signal()
    }

    private var updatedWebpageContexts: [Fifumu: Nutuge] = [:]
    private var updatedStarsBalanceContext = Vidudepa()
    private var updatedTonBalanceContext = Vidudepa()
    private var updatedStarsRevenueStatusContext = Luligu()
    private var updatedStarGiftAuctionStateContext = Varelipo()
    private var updatedStarGiftAuctionMyStateContext = Logepel()

    private let reportMessageDeliveryDisposable = Dobapapi()
    private let updateEmojiGameInfoDisposable = Kuzapedu()

    init(queue: Tafomefe, postbox: Postbox, network: Network, callSessionManager: Medofegiv?, peerInputActivityManager: Timanaz?, updateConfigRequested: (() -> Void)?, isPremiumUpdated: (() -> Void)?) {
        self.queue = queue
        self.postbox = postbox
        self.network = network
        self.callSessionManager = callSessionManager
        self.peerInputActivityManager = peerInputActivityManager
        self.updateConfigRequested = updateConfigRequested
        self.isPremiumUpdated = isPremiumUpdated
    }

    /// Runs when the Impl releases the hub, right after the Impl's own `deinit`: the delivery reports and the
    /// emoji game write still in flight are cancelled, as the Impl's `deinit` cancelled them before.
    deinit {
        self.reportMessageDeliveryDisposable.dispose()
        self.updateEmojiGameInfoDisposable.dispose()
    }

    /// The end of a poll cycle. Called only by `finishPollCycle`, where a cycle whose channel resets were pending
    /// ends too, once they are done.
    func notifySignificantStateUpdateCompleted() {
        self.significantStateUpdateCompletedPipe.putNext(Void())
    }

    /// Phases 1 and 2 of a `dispatchEvents` operation (see the type's doc): starts the notification read, whose
    /// result reaches `notificationMessages` on the queue and is followed there by `completed`, then hands the
    /// events that need no storage read to their pipes.
    func dispatch(_ events: Sevuvef, completed: @escaping () -> Void) {
        let signal = self.postbox.transaction { transaction -> [([Message], Vakimufo, Bool, Bovuneg?)] in
            var messageList: [([Message], Vakimufo, Bool, Bovuneg?)] = []

            for id in events.addedIncomingMessageIds {
                let (messages, notify, _, _, threadData) = messagesForNotification(transaction: transaction, id: id, alwaysReturnMessage: false)
                if !messages.isEmpty {
                    messageList.append((messages, .root, notify, threadData))
                }
            }
            var wasScheduledMessages: [Message] = []
            for id in events.wasScheduledMessageIds {
                if let message = transaction.getMessage(id) {
                    wasScheduledMessages.append(message)
                }
            }
            if !wasScheduledMessages.isEmpty {
                var threadData: Bovuneg?
                let first = wasScheduledMessages[0]
                for attr in first.attributes {
                    if let attribute = attr as? Mozulivam {
                        if let threadId = attribute.threadMessageId {
                            threadData = transaction.getMessageHistoryThreadInfo(peerId: first.id.peerId, threadId: Int64(threadId.id))?.data.get(Bovuneg.self)
                        }
                    }
                }
                messageList.append((wasScheduledMessages, .root, true, threadData))
            }
            return messageList
        }

        let _ = (signal
        |> deliverOn(self.queue)).start(next: { [weak self] messages in
            if let strongSelf = self {
                strongSelf.notificationMessagesPipe.putNext(messages)
            }
        }, completed: {
            completed()
        })

        let timestamp = Int32(Date().timeIntervalSince1970)
        let minReactionTimestamp = timestamp - 20
        let reactionEvents = events.addedReactionEvents.compactMap { event -> (reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)? in
            if event.timestamp >= minReactionTimestamp {
                return (event.reactionAuthor, event.reaction, event.message, event.timestamp)
            } else {
                return nil
            }
        }
        self.reactionNotificationsPipe.putNext(reactionEvents)

        if !events.displayAlerts.isEmpty {
            self.displayAlertsPipe.putNext(events.displayAlerts)
        }

        if !events.dismissBotWebViews.isEmpty {
            self.dismissBotWebViewsPipe.putNext(events.dismissBotWebViews)
        }

        if !events.joinChatWebViewDecisions.isEmpty {
            self.joinChatWebViewDecisionsPipe.putNext(events.joinChatWebViewDecisions)
        }

        if !events.externallyUpdatedPeerId.isEmpty {
            self.externallyUpdatedPeerIdsPipe.putNext(Array(events.externallyUpdatedPeerId))
        }

        if events.authorizationListUpdated {
            self.authorizationListUpdatesPipe.putNext(Void())
        }

        if !events.deletedMessageIds.isEmpty {
            self.deletedMessagesPipe.putNext(events.deletedMessageIds)
        }

        if events.updateConfig {
            self.updateConfigRequested?()
        }

        if events.isPremiumUpdated {
            self.isPremiumUpdated?()
        }
    }

    /// Phase 3's fan-out (see the type's doc), called by the operation's completion once `notificationMessages`
    /// has fired and the operation was taken off the queue.
    func dispatchAfterNotificationMessages(_ events: Sevuvef) {
        if !events.updatedTypingActivities.isEmpty {
            self.peerInputActivityManager?.transaction { manager in
                for (chatPeerId, peerActivities) in events.updatedTypingActivities {
                    for (peerId, activity) in peerActivities {
                        if let activity = activity {
                            manager.addActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity)
                        } else {
                            manager.removeAllActivities(chatPeerId: chatPeerId, peerId: peerId)
                        }
                    }
                }
            }
        }
        if !events.updatedWebpages.isEmpty {
            self.notifyUpdatedWebpages(events.updatedWebpages)
        }
        if !events.updatedStarsBalance.isEmpty {
            self.notifyUpdatedStarsBalance(events.updatedStarsBalance)
        }
        if !events.updatedTonBalance.isEmpty {
            self.notifyUpdatedTonBalance(events.updatedTonBalance)
        }
        if !events.walletTransferUpdates.isEmpty {
            self.walletTransferUpdatesPipe.putNext(events.walletTransferUpdates)
        }
        if !events.walletTonConnectEvents.isEmpty {
            self.walletTonConnectUpdatesPipe.putNext(events.walletTonConnectEvents)
        }
        if let updatedWalletState = events.updatedWalletState {
            self.walletStateUpdatesPipe.putNext(updatedWalletState)
        }
        if let updatedAgentSettings = events.updatedAgentSettings {
            self.agentSettingsUpdatesPipe.putNext(updatedAgentSettings)
        }
        if !events.updatedStarsRevenueStatus.isEmpty {
            self.notifyUpdatedStarsRevenueStatus(events.updatedStarsRevenueStatus)
        }
        if !events.updatedStarGiftAuctionState.isEmpty {
            self.notifyUpdatedStarGiftAuctionState(events.updatedStarGiftAuctionState)
        }
        if !events.updatedStarGiftAuctionMyState.isEmpty {
            self.notifyUpdatedStarGiftAuctionMyState(events.updatedStarGiftAuctionMyState)
        }
        if let updatedEmojiGameInfo = events.updatedEmojiGameInfo {
            self.updateEmojiGameInfoDisposable.set(self.postbox.transaction({ transaction in
                updateEmojiGameInfo(transaction: transaction, { _ in return updatedEmojiGameInfo })
            }).start())
        }
        if !events.updatedCalls.isEmpty {
            for call in events.updatedCalls {
                self.callSessionManager?.updateSession(call, completion: { _ in })
            }
        }
        if !events.addedCallSignalingData.isEmpty {
            for (id, data) in events.addedCallSignalingData {
                self.callSessionManager?.addCallSignalingData(id: id, data: data)
            }
        }
        if !events.updatedGroupCallParticipants.isEmpty {
            self.groupCallParticipantUpdatesPipe.putNext(events.updatedGroupCallParticipants)
        }
        if !events.groupCallMessageUpdates.isEmpty {
            self.groupCallMessageUpdatesPipe.putNext(events.groupCallMessageUpdates)
        }
        if !events.storyUpdates.isEmpty {
            self.storyUpdatesPipe.putNext(events.storyUpdates)
        }
        if !events.updatedIncomingThreadReadStates.isEmpty || !events.updatedOutgoingThreadReadStates.isEmpty {
            self.threadReadStateUpdatesPipe.putNext((events.updatedIncomingThreadReadStates, events.updatedOutgoingThreadReadStates))
        }
        if !events.sentScheduledMessageIds.isEmpty {
            self.sentScheduledMessageIdsPipe.putNext(events.sentScheduledMessageIds)
        }
        if !events.reportMessageDelivery.isEmpty {
            self.reportMessageDeliveryDisposable.add(_internal_reportMessageDelivery(postbox: self.postbox, network: self.network, messageIds: Array(events.reportMessageDelivery), fromPushNotification: false).start())
        }
        if !events.addedConferenceInvitationMessagesIds.isEmpty {
            self.callSessionManager?.addConferenceInvitationMessages(ids: events.addedConferenceInvitationMessagesIds.map { ($0, nil) })
        }
    }

    func updatedWebpage(_ webpageId: Fifumu) -> Ludadet<Lirodo?, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let context: Nutuge
                    if let current = strongSelf.updatedWebpageContexts[webpageId] {
                        context = current
                    } else {
                        context = Nutuge()
                        strongSelf.updatedWebpageContexts[webpageId] = context
                    }

                    let index = context.subscribers.add({ media in
                        subscriber.putNext(media)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            if let context = strongSelf.updatedWebpageContexts[webpageId] {
                                context.subscribers.remove(index)
                                if context.subscribers.isEmpty {
                                    strongSelf.updatedWebpageContexts.removeValue(forKey: webpageId)
                                }
                            }
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedWebpages(_ updatedWebpages: [Fifumu: Lirodo?]) {
        for (id, context) in self.updatedWebpageContexts {
            // Unwraps the lookup only: a key holding nil is a removal and is delivered.
            if let media = updatedWebpages[id] {
                for subscriber in context.subscribers.copyItems() {
                    subscriber(media)
                }
            }
        }
    }

    func notifyAppliedIncomingReadMessages(_ ids: [Bezuvasad]) {
        self.appliedIncomingReadMessagesPipe.putNext(ids)
    }

    func modifyTermsOfServiceUpdate(_ f: @escaping (Digave?) -> (Digave?)) {
        self.queue.async {
            let current = self.termsOfServiceUpdateValue.with { $0 }
            let updated = f(current)
            if (current != updated) {
                let _ = self.termsOfServiceUpdateValue.swap(updated)
                self.termsOfServiceUpdatePromise.set(.single(updated))
            }
        }
    }

    func modifyAppUpdateInfo(_ f: @escaping (Pepimivik?) -> (Pepimivik?)) {
        self.queue.async {
            let current = self.appUpdateInfoValue.with { $0 }
            let updated = f(current)
            if (current != updated) {
                let _ = self.appUpdateInfoValue.swap(updated)
                self.appUpdateInfoPromise.set(.single(updated))
            }
        }
    }

    func modifyContactBirthdays(_ f: @escaping ([Borusedu.Id: Zoneze]) -> ([Borusedu.Id: Zoneze])) {
        self.queue.async {
            let current = self.contactBirthdaysValue.with { $0 }
            let updated = f(current)
            if (current != updated) {
                let _ = self.contactBirthdaysValue.swap(updated)
                self.contactBirthdaysPromise.set(.single(updated))
            }
        }
    }

    func updatedStarsBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.updatedStarsBalanceContext.subscribers.add({ starsBalance in
                        subscriber.putNext(starsBalance)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            strongSelf.updatedStarsBalanceContext.subscribers.remove(index)
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedStarsBalance(_ updatedStarsBalance: [PeerId: StarsAmount]) {
        for subscriber in self.updatedStarsBalanceContext.subscribers.copyItems() {
            subscriber(updatedStarsBalance)
        }
    }

    func updatedTonBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.updatedTonBalanceContext.subscribers.add({ starsBalance in
                        subscriber.putNext(starsBalance)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            strongSelf.updatedTonBalanceContext.subscribers.remove(index)
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedTonBalance(_ updatedTonBalance: [PeerId: StarsAmount]) {
        for subscriber in self.updatedTonBalanceContext.subscribers.copyItems() {
            subscriber(updatedTonBalance)
        }
    }

    func updatedStarsRevenueStatus() -> Ludadet<[PeerId: StarsRevenueStats.Pomogezul], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.updatedStarsRevenueStatusContext.subscribers.add({ revenueBalances in
                        subscriber.putNext(revenueBalances)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            strongSelf.updatedStarsRevenueStatusContext.subscribers.remove(index)
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedStarsRevenueStatus(_ updatedStarsRevenueStatus: [PeerId: StarsRevenueStats.Pomogezul]) {
        for subscriber in self.updatedStarsRevenueStatusContext.subscribers.copyItems() {
            subscriber(updatedStarsRevenueStatus)
        }
    }

    func updatedStarGiftAuctionState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Pupozas], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.updatedStarGiftAuctionStateContext.subscribers.add({ starsBalance in
                        subscriber.putNext(starsBalance)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            strongSelf.updatedStarGiftAuctionStateContext.subscribers.remove(index)
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedStarGiftAuctionState(_ updatedStarGiftAuctionState: [Int64: Vigudedop.Bozemevek.Pupozas]) {
        for subscriber in self.updatedStarGiftAuctionStateContext.subscribers.copyItems() {
            subscriber(updatedStarGiftAuctionState)
        }
    }

    func updatedStarGiftAuctionMyState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Nalifot], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.updatedStarGiftAuctionMyStateContext.subscribers.add({ starsBalance in
                        subscriber.putNext(starsBalance)
                    })

                    disposable.set(Zelemefa {
                        if let strongSelf = self {
                            strongSelf.updatedStarGiftAuctionMyStateContext.subscribers.remove(index)
                        }
                    })
                }
            }
            return disposable
        }
    }

    private func notifyUpdatedStarGiftAuctionMyState(_ updatedStarGiftAuctionMyState: [Int64: Vigudedop.Bozemevek.Nalifot]) {
        for subscriber in self.updatedStarGiftAuctionMyStateContext.subscribers.copyItems() {
            subscriber(updatedStarGiftAuctionMyState)
        }
    }

    func notifyDeletedMessages(messageIds: [Bezuvasad]) {
        self.deletedMessagesPipe.putNext(messageIds.map { .messageId($0) })
    }

    /// Messages a stored-message confirmation deleted (`Titizin.noteStoredMessageConfirmationDeletions`),
    /// already named as the replay names its deletions.
    func notifyConfirmedDeletions(_ ids: [Dedafas]) {
        if !ids.isEmpty {
            self.deletedMessagesPipe.putNext(ids)
        }
    }

    func addStarRefBotConnectionEvent(event: Zutibamim) {
        self.starRefBotConnectionEventsPipe.putNext(event)
    }
}
