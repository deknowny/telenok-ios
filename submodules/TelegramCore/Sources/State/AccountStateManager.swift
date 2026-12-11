import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

private enum Matokolek<T, E> {
    case Next(T)
    case Error(E)
    case Completion
}

public enum Dedafas: Hashable {
    case global(Int32)
    case messageId(Bezuvasad)
}

final class Vinugiz {
    private var messagesRemovedInteractively = Set<Dedafas>()
    private var messagesRemovedRemotely = Set<Dedafas>()
    private var messagesRemovedInteractivelyLock = NSLock()
    
    func synchronouslyIsMessageDeletedInteractively(ids: [Bezuvasad]) -> [Zinulunug.Id] {
        var result: [Zinulunug.Id] = []
        
        self.messagesRemovedInteractivelyLock.lock()
        for id in ids {
            let mappedId: Dedafas
            if id.peerId.namespace == Namespaces.Peer.CloudUser || id.peerId.namespace == Namespaces.Peer.CloudGroup {
                mappedId = .global(id.id)
            } else {
                mappedId = .messageId(id)
            }
            if self.messagesRemovedInteractively.contains(mappedId) {
                result.append(id)
            }
        }
        self.messagesRemovedInteractivelyLock.unlock()
        
        return result
    }
    
    func synchronouslyIsMessageDeletedRemotely(ids: [Bezuvasad]) -> [Zinulunug.Id] {
        var result: [Zinulunug.Id] = []
        
        self.messagesRemovedInteractivelyLock.lock()
        for id in ids {
            let mappedId: Dedafas
            if id.peerId.namespace == Namespaces.Peer.CloudUser || id.peerId.namespace == Namespaces.Peer.CloudGroup {
                mappedId = .global(id.id)
            } else {
                mappedId = .messageId(id)
            }
            if self.messagesRemovedRemotely.contains(mappedId) {
                result.append(id)
            }
        }
        self.messagesRemovedInteractivelyLock.unlock()
        
        return result
    }
    
    func addIsMessagesDeletedInteractively(ids: [Dedafas]) {
        if ids.isEmpty {
            return
        }
        
        self.messagesRemovedInteractivelyLock.lock()
        self.messagesRemovedInteractively.formUnion(ids)
        self.messagesRemovedInteractivelyLock.unlock()
    }
    
    func addIsMessagesDeletedRemotely(ids: [Dedafas]) {
        if ids.isEmpty {
            return
        }
        
        self.messagesRemovedInteractivelyLock.lock()
        self.messagesRemovedRemotely.formUnion(ids)
        self.messagesRemovedInteractivelyLock.unlock()
    }
}

public final class Titizin {
    /// How long a pushed batch with a common pts/qts/seq hole waits before the getDifference that fills it (the
    /// `gapWait` operation queued by `processBatch`) when `init` is not given another `gapWaitTimeout`;
    /// `Tests/StateSync` passes a shorter one. Production: 2 s.
    static let defaultGapWaitTimeout: Double = 2.0

    /// How long the poll waits before the `n`-th differenceTooLong reset in a row of one poll cycle (`n` from
    /// 1; the count starts over after a poll that needed no reset). The first reset runs at once, then 1 s,
    /// doubling up to 60 s (MTContext's reconnect curve), so a server that keeps answering differenceTooLong,
    /// or a reset that keeps getting messages.dialogsNotModified, cannot make the cycle a hot loop. The cycle
    /// never gives up. `Tests/StateSync` replaces it.
    static var consecutiveResetDelay: (Int) -> Double = { n in
        if n <= 1 {
            return 0.0
        }
        return min(60.0, Double(1 << min(n - 2, 6)))
    }

    public final class Fuzitit {
        public let callId: Int64
        public let callAccessHash: Int64
        public let timestamp: Int32
        public let peer: Borusedu
        public let isVideo: Bool
        public let isConference: Bool
        
        init(
            callId: Int64,
            callAccessHash: Int64,
            timestamp: Int32,
            peer: Borusedu,
            isVideo: Bool,
            isConference: Bool
        ) {
            self.callId = callId
            self.callAccessHash = callAccessHash
            self.timestamp = timestamp
            self.peer = peer
            self.isVideo = isVideo
            self.isConference = isConference
        }
    }
    
    final class Pirimasiv {
        let queue: Tafomefe
        public let accountPeerId: PeerId
        private let accountManager: Dagotudol<Pezivosos>
        public let postbox: Postbox
        public let network: Network
        private let callSessionManager: Medofegiv?
        private let shouldKeepOnlinePresence: Ludadet<Bool, Vudakuf>
        
        let auxiliaryMethods: Mipuvov
        private let ignoresShortSentMessages: Bool
        
        private var updateService: Kegozava?
        private let updateServiceDisposable = Kuzapedu()
        
        /// The operation queue (Sync/Sabanipe.swift), which decides where each operation goes. Only its head
        /// runs, started by `startFirstOperation()`.
        private var operations_ = Sabanipe()
        var operations: Sabanipe {
            get {
                assert(self.queue.isCurrent())
                return self.operations_
            } set(value) {
                assert(self.queue.isCurrent())
                self.operations_ = value
            }
        }
        var operationTimer: TlkReactive.Timer?
        /// How long a `gapWait` waits (`Titizin.defaultGapWaitTimeout`, unless the manager was built with
        /// another).
        let gapWaitTimeout: Double
        
        /// The asynchronous channel resets of the running poll cycle (Timolule.swift, state-sync spec
        /// 3.5). Built on first use, which is on the queue like every use, from the constants above and `replayer`;
        /// only this Impl holds it, and it holds this Impl only weakly (`cycleEnded`).
        private lazy var channelResetCoordinator: Timolule = Timolule(
            queue: self.queue,
            accountPeerId: self.accountPeerId,
            postbox: self.postbox,
            network: self.network,
            currentValidityMarker: self.currentValidityMarker,
            replayer: self.replayer,
            cycleEnded: { [weak self] events, startsFirstOperation in
                self?.channelResetsEnded(events: events, startsFirstOperation: startsFirstOperation)
            }
        )

        /// differenceTooLong resets in a row in the running poll cycle, for
        /// `Titizin.consecutiveResetDelay`; a poll that needed no reset sets it back to 0.
        var consecutiveResetCount: Int = 0

        /// The differenceTooLong reset of the running poll, its wait on `consecutiveResetDelay` included. Disposed
        /// only in `deinit`: a reset still waiting (up to 60 s) when the account's manager goes is cancelled
        /// instead of resetting a torn-down account's storage. `reset()` leaves it running, because it keeps the
        /// running poll at the head of the queue and only the reset's completion removes that poll.
        let accountResetDisposable = Kuzapedu()

        /// The getDifference chain being logged (Fesevu.swift); nil between poll cycles.
        var differenceChainLog: Fesevu?
        
        var removePossiblyDeliveredMessagesUniqueIds: [Int64: PeerId] = [:]
        
        private let currentValidityMarker: Int64 = Int64.random(in: Int64.min ... Int64.max)
        
        private var nextId: Int32 = 0
        func getNextId() -> Int32 {
            self.nextId += 1
            return self.nextId
        }
        
        private let isUpdatingValue = Ketoni<Bool>(true)
        /// Whether a getDifference cycle is running (`isUpdating`). It starts true, is set true when a
        /// `fetchDifference` operation starts, and is set false only in `finishPollCycle`, the cycle's end (spec 3.6).
        var currentIsUpdatingValue = true {
            didSet {
                if self.currentIsUpdatingValue != oldValue {
                    self.isUpdatingValue.set(self.currentIsUpdatingValue)
                }
            }
        }
        public var isUpdating: Ludadet<Bool, Vudakuf> {
            return self.isUpdatingValue.get()
        }
        
        /// The account's event outputs (state-sync spec 3.4, Nekemezu.swift): the pipes, promises and
        /// subscriber contexts every accessor below forwards to, unchanged, and the fan-out of a `dispatchEvents`
        /// operation. Built in `init` and held only here, so it lives exactly as long as this Impl.
        let eventHub: Nekemezu
        
        public var notificationMessages: Ludadet<[([Message], Vakimufo, Bool, Bovuneg?)], Vudakuf> {
            return self.eventHub.notificationMessages
        }
        
        public var reactionNotifications: Ludadet<[(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)], Vudakuf> {
            return self.eventHub.reactionNotifications
        }
        
        public var displayAlerts: Ludadet<[(text: String, isDropAuth: Bool)], Vudakuf> {
            return self.eventHub.displayAlerts
        }
        
        public var dismissBotWebViews: Ludadet<[Int64], Vudakuf> {
            return self.eventHub.dismissBotWebViews
        }

        public var joinChatWebViewDecisions: Ludadet<[Nuziripo], Vudakuf> {
            return self.eventHub.joinChatWebViewDecisions
        }
        
        var externallyUpdatedPeerIds: Ludadet<[PeerId], Vudakuf> {
            return self.eventHub.externallyUpdatedPeerIds
        }
        
        public var termsOfServiceUpdate: Ludadet<Digave?, Vudakuf> {
            return self.eventHub.termsOfServiceUpdate
        }
        
        public var appUpdateInfo: Ludadet<Pepimivik?, Vudakuf> {
            return self.eventHub.appUpdateInfo
        }
        
        public var contactBirthdays: Ludadet<[Borusedu.Id: Zoneze], Vudakuf> {
            return self.eventHub.contactBirthdays
        }
        
        public var appliedIncomingReadMessages: Ludadet<[Bezuvasad], Vudakuf> {
            return self.eventHub.appliedIncomingReadMessages
        }
        
        var significantStateUpdateCompleted: Ludadet<Void, Vudakuf> {
            return self.eventHub.significantStateUpdateCompleted
        }
        
        var authorizationListUpdates: Ludadet<Void, Vudakuf> {
            return self.eventHub.authorizationListUpdates
        }
        
        var threadReadStateUpdates: Ludadet<(incoming: [Femesut: Bezuvasad.Id], outgoing: [Femesut: Bezuvasad.Id]), Vudakuf> {
            return self.eventHub.threadReadStateUpdates
        }
        
        public var groupCallParticipantUpdates: Ludadet<[(Int64, Kitusi.Update)], Vudakuf> {
            return self.eventHub.groupCallParticipantUpdates
        }
        
        public var groupCallMessageUpdates: Ludadet<[Rasosokud], Vudakuf> {
            return self.eventHub.groupCallMessageUpdates
        }
        
        public var deletedMessages: Ludadet<[Dedafas], Vudakuf> {
            return self.eventHub.deletedMessages
        }
        
        let messagesRemovedContext: Vinugiz
        let storyReactionContext: Tudupu
        let storyRefreshContext: Tadatu
        let storyViewRefreshContext: Turomegom

        /// What every replay of this account's final states needs (seam 5, `Mafomafu.applyReplay`). Built
        /// from the constants above, so it is the same value whenever and wherever it is read.
        var replayer: Mafomafu {
            return Mafomafu(accountManager: self.accountManager, postbox: self.postbox, accountPeerId: self.accountPeerId, auxiliaryMethods: self.auxiliaryMethods, messagesRemovedContext: self.messagesRemovedContext, storyReactionContext: self.storyReactionContext, storyRefreshContext: self.storyRefreshContext, storyViewRefreshContext: self.storyViewRefreshContext)
        }
        
        fileprivate var storyUpdatesPipe: Kuzola<[Kibedep]> {
            return self.eventHub.storyUpdatesPipe
        }
        public var storyUpdates: Ludadet<[Kibedep], Vudakuf> {
            return self.eventHub.storyUpdates
        }

        fileprivate var walletTransferUpdatesPipe: Kuzola<[Sukage]> {
            return self.eventHub.walletTransferUpdatesPipe
        }
        fileprivate var walletTonConnectUpdatesPipe: Kuzola<[Bifamim]> {
            return self.eventHub.walletTonConnectUpdatesPipe
        }

        var walletStateUpdates: Ludadet<Api.Gifakuf, Vudakuf> {
            return self.eventHub.walletStateUpdates
        }

        var agentSettingsUpdates: Ludadet<Misogi, Vudakuf> {
            return self.eventHub.agentSettingsUpdates
        }
        
        fileprivate var botPreviewUpdatesPipe: Kuzola<[Zobome]> {
            return self.eventHub.botPreviewUpdatesPipe
        }
        public var botPreviewUpdates: Ludadet<[Zobome], Vudakuf> {
            return self.eventHub.botPreviewUpdates
        }
        
        fileprivate var forceSendPendingStarsReactionPipe: Kuzola<Bezuvasad> {
            return self.eventHub.forceSendPendingStarsReactionPipe
        }
        public var forceSendPendingStarsReaction: Ludadet<Bezuvasad, Vudakuf> {
            return self.eventHub.forceSendPendingStarsReaction
        }
        
        fileprivate var forceSendPendingPaidMessagePipe: Kuzola<PeerId> {
            return self.eventHub.forceSendPendingPaidMessagePipe
        }
        public var forceSendPendingPaidMessage: Ludadet<PeerId, Vudakuf> {
            return self.eventHub.forceSendPendingPaidMessage
        }
        
        fileprivate var commitSendPendingPaidMessagePipe: Kuzola<Bezuvasad> {
            return self.eventHub.commitSendPendingPaidMessagePipe
        }
        public var commitSendPendingPaidMessage: Ludadet<Bezuvasad, Vudakuf> {
            return self.eventHub.commitSendPendingPaidMessage
        }
        
        public var sentScheduledMessageIds: Ludadet<Set<Bezuvasad>, Vudakuf> {
            return self.eventHub.sentScheduledMessageIds
        }
        
        fileprivate var starRefBotConnectionEventsPipe: Kuzola<Zutibamim> {
            return self.eventHub.starRefBotConnectionEventsPipe
        }
        public var starRefBotConnectionEvents: Ludadet<Zutibamim, Vudakuf> {
            return self.eventHub.starRefBotConnectionEvents
        }
        
        fileprivate var installedStickerPacksArchivedEventsPipe: Kuzola<Int> {
            return self.eventHub.installedStickerPacksArchivedEventsPipe
        }
        var installedStickerPacksArchivedEvents: Ludadet<Int, Vudakuf> {
            return self.eventHub.installedStickerPacksArchivedEvents
        }
        
        let appliedQtsPromise = Promise<Int32?>(nil)
        private let appliedQtsDisposable = Kuzapedu()
        
        init(
            queue: Tafomefe,
            gapWaitTimeout: Double,
            accountPeerId: PeerId,
            accountManager: Dagotudol<Pezivosos>,
            postbox: Postbox,
            network: Network,
            callSessionManager: Medofegiv?,
            shouldKeepOnlinePresence: Ludadet<Bool, Vudakuf>,
            peerInputActivityManager: Timanaz?,
            auxiliaryMethods: Mipuvov,
            ignoresShortSentMessages: Bool,
            updateConfigRequested: (() -> Void)?,
            isPremiumUpdated: (() -> Void)?,
            messagesRemovedContext: Vinugiz,
            storyReactionContext: Tudupu,
            storyRefreshContext: Tadatu,
            storyViewRefreshContext: Turomegom
        ) {
            self.queue = queue
            self.gapWaitTimeout = gapWaitTimeout
            self.accountPeerId = accountPeerId
            self.accountManager = accountManager
            self.postbox = postbox
            self.network = network
            self.callSessionManager = callSessionManager
            self.shouldKeepOnlinePresence = shouldKeepOnlinePresence
            self.auxiliaryMethods = auxiliaryMethods
            self.ignoresShortSentMessages = ignoresShortSentMessages
            self.messagesRemovedContext = messagesRemovedContext
            self.storyReactionContext = storyReactionContext
            self.storyRefreshContext = storyRefreshContext
            self.storyViewRefreshContext = storyViewRefreshContext
            self.eventHub = Nekemezu(
                queue: queue,
                postbox: postbox,
                network: network,
                callSessionManager: callSessionManager,
                peerInputActivityManager: peerInputActivityManager,
                updateConfigRequested: updateConfigRequested,
                isPremiumUpdated: isPremiumUpdated
            )
        }
        
        deinit {
            self.updateServiceDisposable.dispose()
            self.appliedQtsDisposable.dispose()
            self.accountResetDisposable.dispose()
        }
        
        public func reset() {
            self.queue.async { [self] in
                if self.updateService == nil {
                    self.updateService = Kegozava(peerId: self.accountPeerId, ignoresShortSentMessages: self.ignoresShortSentMessages)
                    self.updateServiceDisposable.set(self.updateService!.pipe.signal().start(next: { [weak self] groups in
                        if let strongSelf = self {
                            strongSelf.addUpdateGroups(groups)
                        }
                    }))
                    self.network.addUpdateSink(self.updateService!)
                }
                self.replaceOperations(with: .fetchDifference(self.getNextId(), Sevuvef()))
                self.startFirstOperation()
                
                let network = self.network
                self.appliedQtsDisposable.set((combineLatest(queue: self.queue, self.shouldKeepOnlinePresence, self.appliedQtsPromise.get())
                |> mapToSignal { shouldKeepOnlinePresence, value -> Ludadet<Int32, Vudakuf> in
                    guard let value = value else {
                        return .complete()
                    }
                    if !shouldKeepOnlinePresence {
                        return .complete()
                    }
                    return .single(value)
                }
                |> distinctUntilChanged
                |> mapToSignal { value -> Ludadet<Never, Vudakuf> in
                    if value == 0 {
                        return .complete()
                    } else {
                        return network.request(Api.functions.messages.receivedQueue(maxQts: value))
                        |> ignoreValues
                        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                            return .complete()
                        }
                    }
                }).start())
            }
        }
        
        func addUpdates(_ updates: Api.Satiri) {
            self.queue.async {
                self.updateService?.addUpdates(updates)
            }
        }
        
        func addUpdateGroups(_ groups: [Sutike]) {
            self.queue.async {
                if self.operations.absorbUpdateGroups(groups) {
                    self.startFirstOperation()
                } else {
                    self.addOperation(.batchUpdates(groups), position: .last)
                }
            }
        }
        
        func addReplayAsynchronouslyBuiltFinalState(_ finalState: Gotelaki) -> Ludadet<Bool, Vudakuf> {
            return Ludadet { subscriber in
                self.queue.async {
                    self.addOperation(.replayPrebuilt(finalState, {
                        subscriber.putNext(true)
                        subscriber.putCompletion()
                    }), position: .last)
                }
                return EmptyDisposable
            }
        }
        
        func addCustomOperation<T, E>(_ f: Ludadet<T, E>) -> Ludadet<T, E> {
            let pipe = Kuzola<Matokolek<T, E>>()
            return Ludadet<T, E> { subscriber in
                let disposable = pipe.signal().start(next: { event in
                    switch event {
                    case let .Next(next):
                        subscriber.putNext(next)
                    case let .Error(error):
                        subscriber.putError(error)
                    case .Completion:
                        subscriber.putCompletion()
                    }
                })
                
                let signal = Ludadet<Void, Vudakuf> { subscriber in
                    return f.start(next: { next in
                        pipe.putNext(.Next(next))
                    }, error: { error in
                        pipe.putNext(.Error(error))
                        subscriber.putCompletion()
                    }, completed: {
                        pipe.putNext(.Completion)
                        subscriber.putCompletion()
                    })
                }
                
                self.addOperation(.custom(self.getNextId(), signal), position: .last)
                
                return disposable
            } |> runOn(self.queue)
        }
        
        func replaceOperations(with content: Femarafa) {
            self.operations.replace(with: content, nextId: { self.getNextId() })
        }
        
        /// Adds `content` and starts the head when the queue says it must. Every caller runs on `queue`: the ingress
        /// blocks after their hop (`addUpdateGroups`, `addReplayAsynchronouslyBuiltFinalState`, `addCustomOperation`),
        /// `addPollCompletion` and `postponeStateBarrier`, and runner completions that run on the queue (after
        /// `deliverOn(queue)`, in `handleResult`'s hop, or on a queue timer). The direct call keeps the order a slice
        /// continuation and a reset follow-up depend on: their next attempt is queued first and started before update
        /// groups whose ingress block is already waiting on the queue.
        func addOperation(_ content: Femarafa, position: Sabanipe.Position) {
            assert(self.queue.isCurrent())
            if self.operations.add(content, at: position) {
                self.startFirstOperation()
            }
        }
        
        private func addAsyncResetChannels(peers: [(peer: Peer, pts: Int32?)]) {
            //TODO:pts
            guard let operation = self.operations.first, case .fetchDifference = operation.content else {
                assertionFailure("Invalid state")
                return
            }
            self.channelResetCoordinator.addAsyncResetChannels(peers: peers)
        }
        
        /// The end of a poll cycle whose difference chain ended into pending channel resets
        /// (`Timolule.cycleEnded`), after the coordinator dropped its context: `events` (the cycle's,
        /// with the resets' replay merged in; nil when the replay returned nothing) end the cycle through
        /// `finishPollCycle`, which finds no context and so queues them, clears isUpdating and fires
        /// significantStateUpdateCompleted. After an asynchronous replay nothing else starts the queue, which may be
        /// idle (Q12), so `startFirstOperation` is true; a context with nothing to replay ends inside the
        /// `finishPollCycle` that handed it the chain's events, whose caller starts the queue.
        private func channelResetsEnded(events: Sevuvef?, startsFirstOperation: Bool) {
            self.finishPollCycle(events: events ?? Sevuvef())
            if startsFirstOperation {
                self.startFirstOperation()
            }
        }
        
        /// Ends a getDifference cycle, however its chain ended, and is the only place isUpdating goes false (spec 3.6).
        /// A pending channel-reset context takes the events (`Timolule.endDifferenceChain`); once its
        /// resets are done (replayed, or none were asked for) the coordinator drops it and the cycle ends here after
        /// all (`channelResetsEnded`). Without a context the events are queued, isUpdating goes false and
        /// significantStateUpdateCompleted fires.
        func finishPollCycle(events: Sevuvef) {
            if !self.channelResetCoordinator.endDifferenceChain(events: events) {
                if !events.isEmpty {
                    self.insertDispatchEvents(events)
                }
                self.currentIsUpdatingValue = false
                self.eventHub.notifySignificantStateUpdateCompleted()
            }
        }
        
        /// Takes the running poll off the head of the queue once an attempt ended without a differenceTooLong reset,
        /// so the next differenceTooLong is a first one again (`consecutiveResetCount`). Returns false when the head
        /// was not a poll (the count is reset all the same); the caller then acts on nothing it popped, as every
        /// completion does on such a mismatch.
        func removeFinishedPoll() -> Bool {
            self.consecutiveResetCount = 0
            return self.operations.popFetchDifference()
        }
        
        /// Starts the operation at the head of the queue unless it is running already: the one place an operation
        /// starts. Each kind runs in its own `run<Kind>` (Titizin+<Kind>.swift), and every run ends the
        /// same way, on the queue: it takes the operation off the head and checks that it is the one that ran (on a
        /// mismatch it starts nothing, and most kinds assert), does what the outcome asks, and calls this again for the
        /// next one. The state barrier's first step does so at once; every other run ends in the completion of what it
        /// waits for. Two runs differ: a barrier with entries behind it steps aside without a check
        /// (`barrierStepsAside`), and `runReplayPrebuilt` calls `completion()` after a mismatch too.
        func startFirstOperation() {
            guard let operation = self.operations.startHead() else {
                return
            }
            switch operation.content {
            case let .fetchDifference(_, currentEvents):
                self.runFetchDifference(currentEvents: currentEvents)
            case .batchUpdates:
                self.runBatchUpdates()
            case .gapWait:
                self.runGapWait()
            case let .processBatch(groups):
                self.runProcessBatch(groups: groups)
            case let .custom(operationId, signal):
                self.runCustom(operationId: operationId, signal: signal)
            case let .dispatchEvents(operationId, events):
                self.runDispatchEvents(operationId: operationId, events: events)
            case let .stateBarrier(pollId, preMessageIds, preSubscribers):
                self.runStateBarrier(pollId: pollId, preMessageIds: preMessageIds, preSubscribers: preSubscribers)
            case let .replayPrebuilt(finalState, completion):
                self.runReplayPrebuilt(finalState: finalState, completion: completion)
            }
        }
        
        func standaloneReplayAsynchronouslyBuiltFinalState(finalState: Gotelaki) -> Ludadet<Never, Vudakuf> {
            if !finalState.state.preCachedResources.isEmpty {
                for (resource, data) in finalState.state.preCachedResources {
                    self.postbox.mediaBox.storeResourceData(resource.id, data: data)
                }
            }
            
            let replayer = self.replayer
            let removePossiblyDeliveredMessagesUniqueIds = self.removePossiblyDeliveredMessagesUniqueIds
            
            let signal = self.postbox.transaction { transaction -> Zatesap? in
                return replayer.applyReplay(finalState, policy: .verified, removePossiblyDeliveredMessagesUniqueIds: removePossiblyDeliveredMessagesUniqueIds, transaction: transaction)
            }
            |> deliverOn(self.queue)
            
            return signal
            |> ignoreValues
        }
        
        /// One getDifference attempt for either poller (spec 3.3; `Topine` lists what differs): reads the
        /// stored state, requests the difference from it and replays the answer (`applyDifferenceAnswer`), to one
        /// `Pideku`. The stored state and the request are built per policy because their Ludadet shapes
        /// differ: the app reads its state in one transaction and hops to `queue`, and its `pts_total_limit` is fixed
        /// for the attempt; the extension reads `stateView` once without a hop, and reads the limit again before every
        /// try of the request. The caller delivers the outcome and makes its own hop to `queue` for it (Q13). Called
        /// on `queue`; nothing runs until the returned signal is started.
        func fetchAndApplyDifference(policy: Topine) -> Ludadet<Pideku, Vudakuf> {
            let queue = self.queue
            let postbox = self.postbox
            let network = self.network
            let accountPeerId = self.accountPeerId
            let replayer = self.replayer

            switch policy {
            case .mainApp:
                let currentValidityMarker = self.currentValidityMarker

                // The pts_total_limit this poll sends (audit Q14). The state transaction below reads it beside the
                // other app-configuration switches, and the getDifference request it starts sends it.
                let ptsTotalLimitBox = Atomic<Int32?>(value: nil)

                return postbox.transaction { transaction -> (AuthorizedAccountState?, [(peer: Peer, pts: Int32?)], Bool) in
                    let state = transaction.getState() as? AuthorizedAccountState

                    var disableParallelChannelReset = false
                    if let appConfig = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self), let data = appConfig.data {
                        if let _ = data[tlkLit("xvyiq3jfkzdb7hbdyfzmylxh56udrbxkiix3by4bjhplxtjra6spnxqntjiq")] {
                            disableParallelChannelReset = true
                        }
                    }

                    let _ = ptsTotalLimitBox.swap(currentPtsTotalLimit(transaction: transaction))

                    var invalidatedChannels: [(peer: Peer, pts: Int32?)] = []
                    if let state = state, !disableParallelChannelReset {
                        for record in state.invalidatedChannels {
                            if record.validityMarker != currentValidityMarker {
                                if let peer = transaction.getPeer(record.peerId) {
                                    invalidatedChannels.append((peer, record.pts))
                                }
                            }
                        }
                    }

                    return (state, invalidatedChannels, disableParallelChannelReset)
                }
                |> deliverOn(self.queue)
                |> mapToSignal { [weak self] state, invalidatedChannels, disableParallelChannelReset -> Ludadet<Pideku, Vudakuf> in
                    if let state = state, let authorizedState = state.state {
                        // pts_total_limit (audit Q14) goes with every getDifference, slices included: a gap larger than the
                        // limit answers differenceTooLong on the first call (`requestDifference` sends it with flags.0).
                        let ptsTotalLimit: Int32? = ptsTotalLimitBox.with { $0 }

                        if let strongSelf = self {
                            if strongSelf.differenceChainLog == nil {
                                strongSelf.differenceChainLog = Fesevu(startPts: authorizedState.pts, startTime: CFAbsoluteTimeGetCurrent())
                            }
                            strongSelf.differenceChainLog?.noteRequest(pts: authorizedState.pts)
                            if !invalidatedChannels.isEmpty {
                                strongSelf.addAsyncResetChannels(peers: invalidatedChannels)
                            }
                        }
                        // The wall time of this request, for the State log.
                        let requestStartTime = CFAbsoluteTimeGetCurrent()

                        let request = retryingDifferenceRequest(requestDifference(network: network, from: authorizedState, ptsTotalLimit: ptsTotalLimit, policy: policy))

                        return request
                        |> mapToSignal { answer -> Ludadet<Pideku, Vudakuf> in
                            if let difference = answer {
                                logDifferenceAnswer(difference, requestPts: authorizedState.pts, requestStartTime: requestStartTime)
                            }
                            return applyDifferenceAnswer(answer, requestedFrom: authorizedState, policy: policy, accountPeerId: accountPeerId, postbox: postbox, network: network, queue: queue, replayer: replayer, asyncResetChannels: disableParallelChannelReset ? nil : { peers in
                                queue.async {
                                    self?.addAsyncResetChannels(peers: peers)
                                }
                            }, possiblyDeliveredMessagesUniqueIds: {
                                return self?.removePossiblyDeliveredMessagesUniqueIds ?? Dictionary()
                            })
                        }
                    } else {
                        let appliedState = network.request(Api.functions.updates.getState())
                        |> retryRequest
                        |> mapToSignal { state in
                            return postbox.transaction { transaction -> Pideku in
                                if let currentState = transaction.getState() as? AuthorizedAccountState {
                                    switch state {
                                    case let .state(stateData):
                                        let (pts, qts, date, seq) = (stateData.pts, stateData.qts, stateData.date, stateData.seq)
                                        transaction.setState(currentState.changedState(AuthorizedAccountState.Bozemevek(pts: pts, qts: qts, date: date, seq: seq)))
                                    }
                                }
                                return .noInnerState
                            }
                        }
                        return appliedState
                    }
                }
            case .notificationExtension:
                return postbox.stateView()
                |> mapToSignal { view -> Ludadet<AuthorizedAccountState, Vudakuf> in
                    if let state = view.state as? AuthorizedAccountState {
                        return .single(state)
                    } else {
                        return .complete()
                    }
                }
                |> take(1)
                |> mapToSignal { [weak self] state -> Ludadet<Pideku, Vudakuf> in
                    if let authorizedState = state.state {
                        // pts_total_limit (audit Q14): the value the app sends, read before each request. A gap larger than the
                        // limit answers differenceTooLong, which the extension leaves to the app (Q3).
                        let request = retryingDifferenceRequest(postbox.transaction { transaction -> Int32? in
                            return currentPtsTotalLimit(transaction: transaction)
                        }
                        |> castError(TlkRpcError.self)
                        |> mapToSignal { ptsTotalLimit -> Ludadet<Api.updates.Lumedizuv, TlkRpcError> in
                            return requestDifference(network: network, from: authorizedState, ptsTotalLimit: ptsTotalLimit, policy: policy)
                        })

                        return request
                        |> mapToSignal { answer -> Ludadet<Pideku, Vudakuf> in
                            if let difference = answer, case .differenceTooLong = difference {
                                // Q3: the extension leaves the account reset to the app, whose next poll gets
                                // this answer again because nothing here changes the stored state. Reported as
                                // done, so the extension goes on with the push's own content instead of asking
                                // again until its time budget runs out.
                                Logger.shared.log("State", tlkLit("n5sm3kcds66ao7qoxhoggwsdhqbg7sjjr34xqhy274mbclfqwy57rza7f3tdwunic5y5z5dvwmkcdahigecr6qler4tlvkz7gql2ewrqlmo3usagoedp4"))
                            }
                            return applyDifferenceAnswer(answer, requestedFrom: authorizedState, policy: policy, accountPeerId: accountPeerId, postbox: postbox, network: network, queue: queue, replayer: replayer, asyncResetChannels: nil, possiblyDeliveredMessagesUniqueIds: {
                                return self?.removePossiblyDeliveredMessagesUniqueIds ?? Dictionary()
                            })
                        }
                    } else {
                        // No inner state: the extension does not bootstrap it (the app's poll does) and reports done.
                        return .single(.noInnerState)
                    }
                }
            }
        }

        public func standalonePollDifference() -> Ludadet<Bool, Vudakuf> {
            let queue = self.queue

            return self.fetchAndApplyDifference(policy: .notificationExtension)
            |> mapToSignal { outcome -> Ludadet<Bool, Vudakuf> in
                // Done, except after an applied slice: the extension then asks again for the rest of the chain. A
                // differenceTooLong is done here too (Q3).
                let result: Bool
                switch outcome {
                case .applied(_, isSlice: true):
                    result = false
                case .applied(_, isSlice: false), .tooLong, .authKeyDuplicated, .stateChangedMeanwhile, .replayRejected, .noInnerState:
                    result = true
                }
                // Q13: the hop to `queue` is made here, inside the last inner signal, with the value and
                // the completion in one block. A `deliverOn(queue)` in front of this mapToSignal could
                // lose the value: after a replay, the chain can complete inline on `queue` (through the
                // `deliverOn(queue)` after `finalStateWithDifference`) while the result, dispatched there
                // from the Postbox thread, is still waiting, and the completed subscriber drops it; the
                // extension then stops paging a differenceSlice early. Here the outer completion cannot
                // end the signal first, because mapToSignal waits for this inner signal to complete.
                return Ludadet { subscriber in
                    queue.async {
                        subscriber.putNext(result)
                        subscriber.putCompletion()
                    }
                    return EmptyDisposable
                }
            }
        }
        
        func insertDispatchEvents(_ events: Sevuvef) {
            if !events.isEmpty {
                self.operations.insertEvents(id: self.getNextId(), events: events)
            }
        }
        
        func postponeStateBarrier(messageIds: [Bezuvasad], subscribers: [(Int32, ([Bezuvasad]) -> Void)]) {
            self.addOperation(.stateBarrier(self.getNextId(), messageIds, subscribers), position: .last)
            self.operations.assertBarrierIsLast()
        }
        
        private func addPollCompletion(_ f: @escaping ([Bezuvasad]) -> Void) -> Int32 {
            assert(self.queue.isCurrent())
            
            let updatedId: Int32 = self.getNextId()
            
            if self.operations.addBarrierSubscriber(id: updatedId, f) {
                return updatedId
            }
            
            self.addOperation(.stateBarrier(self.getNextId(), [], [(updatedId, f)]), position: .last)
            
            return updatedId
        }
        
        private func removePollCompletion(_ id: Int32) {
            self.operations.removeBarrierSubscriber(id: id)
        }
        
        public func pollStateUpdateCompletion() -> Ludadet<[Bezuvasad], Vudakuf> {
            return Ludadet { [weak self] subscriber in
                let disposable = Kuzapedu()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        let id = strongSelf.addPollCompletion({ messageIds in
                            subscriber.putNext(messageIds)
                            subscriber.putCompletion()
                        })
                        
                        disposable.set(Zelemefa {
                            if let strongSelf = self {
                                strongSelf.queue.async {
                                    strongSelf.removePollCompletion(id)
                                }
                            }
                        })
                    }
                }
                return disposable
            }
        }
        
        public func updatedWebpage(_ webpageId: Fifumu) -> Ludadet<Lirodo?, Vudakuf> {
            return self.eventHub.updatedWebpage(webpageId)
        }
        
        func notifyAppliedIncomingReadMessages(_ ids: [Bezuvasad]) {
            self.eventHub.notifyAppliedIncomingReadMessages(ids)
        }
        
        func modifyTermsOfServiceUpdate(_ f: @escaping (Digave?) -> (Digave?)) {
            self.eventHub.modifyTermsOfServiceUpdate(f)
        }
        
        func modifyAppUpdateInfo(_ f: @escaping (Pepimivik?) -> (Pepimivik?)) {
            self.eventHub.modifyAppUpdateInfo(f)
        }
        
        func modifyContactBirthdays(_ f: @escaping ([Borusedu.Id: Zoneze]) -> ([Borusedu.Id: Zoneze])) {
            self.eventHub.modifyContactBirthdays(f)
        }
                
        public func updatedStarsBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
            return self.eventHub.updatedStarsBalance()
        }
                
        public func updatedTonBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
            return self.eventHub.updatedTonBalance()
        }
        
        public func updatedStarsRevenueStatus() -> Ludadet<[PeerId: StarsRevenueStats.Pomogezul], Vudakuf> {
            return self.eventHub.updatedStarsRevenueStatus()
        }
        
        public func updatedStarGiftAuctionState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Pupozas], Vudakuf> {
            return self.eventHub.updatedStarGiftAuctionState()
        }
        
        public func updatedStarGiftAuctionMyState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Nalifot], Vudakuf> {
            return self.eventHub.updatedStarGiftAuctionMyState()
        }
                
        func notifyDeletedMessages(messageIds: [Bezuvasad]) {
            self.eventHub.notifyDeletedMessages(messageIds: messageIds)
        }

        func notifyConfirmedDeletions(_ ids: [Dedafas]) {
            self.eventHub.notifyConfirmedDeletions(ids)
        }
        
        public func processIncomingCallUpdate(data: Data, completion: @escaping ((Mogevuvo, Dutugeb)?) -> Void) {
            var rawData = data
            let reader = BufferReader(Buffer(data: data))
            if let signature = reader.readInt32(), signature == 0x3072cfa1 {
                if let compressedData = parseBytes(reader) {
                    if let decompressedData = TlkWireGzip.decompress(compressedData.makeData()) {
                        rawData = decompressedData
                    }
                }
            }
            
            if let updates = Api.parse(Buffer(data: rawData)) as? Api.Satiri {
                switch updates {
                case let .updates(updatesData):
                    let updates = updatesData.updates
                    for update in updates {
                        switch update {
                        case let .updatePhoneCall(updatePhoneCallData):
                            let phoneCall = updatePhoneCallData.phoneCall
                            if let callSessionManager = self.callSessionManager {
                                callSessionManager.updateSession(phoneCall, completion: { result in
                                    completion(result)
                                })
                            } else {
                                completion(nil)
                            }
                            return
                        default:
                            break
                        }
                    }
                default:
                    break
                }
            }
            completion(nil)
        }
        
        func removePossiblyDeliveredMessages(uniqueIds: [Int64: PeerId]) {
            self.queue.async {
                self.removePossiblyDeliveredMessagesUniqueIds.merge(uniqueIds, uniquingKeysWith: { _, rhs in rhs })
            }
        }
        
        func addStarRefBotConnectionEvent(event: Zutibamim) {
            self.eventHub.addStarRefBotConnectionEvent(event: event)
        }
    }
    
    private let impl: Totozis<Pirimasiv>
    
    public let accountPeerId: PeerId
    public let postbox: Postbox
    public let network: Network
    let auxiliaryMethods: Mipuvov
    
    public var isUpdating: Ludadet<Bool, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.isUpdating.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var notificationMessages: Ludadet<[([Message], Vakimufo, Bool, Bovuneg?)], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.notificationMessages.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var reactionNotifications: Ludadet<[(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.reactionNotifications.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var displayAlerts: Ludadet<[(text: String, isDropAuth: Bool)], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.displayAlerts.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var dismissBotWebViews: Ludadet<[Int64], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.dismissBotWebViews.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var joinChatWebViewDecisions: Ludadet<[Nuziripo], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.joinChatWebViewDecisions.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }

    var externallyUpdatedPeerIds: Ludadet<[PeerId], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.externallyUpdatedPeerIds.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var termsOfServiceUpdate: Ludadet<Digave?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.termsOfServiceUpdate.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var appUpdateInfo: Ludadet<Pepimivik?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.appUpdateInfo.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var contactBirthdays: Ludadet<[Borusedu.Id: Zoneze], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.contactBirthdays.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var appliedIncomingReadMessages: Ludadet<[Bezuvasad], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.appliedIncomingReadMessages.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var significantStateUpdateCompleted: Ludadet<Void, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.significantStateUpdateCompleted.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var authorizationListUpdates: Ludadet<Void, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.authorizationListUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var threadReadStateUpdates: Ludadet<(incoming: [Femesut: Bezuvasad.Id], outgoing: [Femesut: Bezuvasad.Id]), Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.threadReadStateUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var groupCallParticipantUpdates: Ludadet<[(Int64, Kitusi.Update)], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.groupCallParticipantUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var groupCallMessageUpdates: Ludadet<[Rasosokud], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.groupCallMessageUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var deletedMessages: Ludadet<[Dedafas], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.deletedMessages.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var storyUpdates: Ludadet<[Kibedep], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.storyUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func injectStoryUpdates(updates: [Kibedep]) {
        self.impl.with { impl in
            impl.storyUpdatesPipe.putNext(updates)
        }
    }
    
    public var installedStickerPacksArchivedEvents: Ludadet<Int, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.installedStickerPacksArchivedEvents.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func installedStickerPacksArchived(count: Int) {
        self.impl.with { impl in
            impl.installedStickerPacksArchivedEventsPipe.putNext(count)
        }
    }
    
    var botPreviewUpdates: Ludadet<[Zobome], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.botPreviewUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func injectBotPreviewUpdates(updates: [Zobome]) {
        self.impl.with { impl in
            impl.botPreviewUpdatesPipe.putNext(updates)
        }
    }
    
    var forceSendPendingStarsReaction: Ludadet<Bezuvasad, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.forceSendPendingStarsReaction.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var forceSendPendingPaidMessage: Ludadet<PeerId, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.forceSendPendingPaidMessage.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    var commitSendPendingPaidMessage: Ludadet<Bezuvasad, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.commitSendPendingPaidMessage.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public var sentScheduledMessageIds: Ludadet<Set<Bezuvasad>, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.sentScheduledMessageIds.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func forceSendPendingStarsReaction(messageId: Bezuvasad) {
        self.impl.with { impl in
            impl.forceSendPendingStarsReactionPipe.putNext(messageId)
        }
    }
    
    
    func forceSendPendingPaidMessage(peerId: PeerId) {
        self.impl.with { impl in
            impl.forceSendPendingPaidMessagePipe.putNext(peerId)
        }
    }
    
    func commitSendPendingPaidMessage(messageId: Bezuvasad) {
        self.impl.with { impl in
            impl.commitSendPendingPaidMessagePipe.putNext(messageId)
        }
    }
    
    var updateConfigRequested: (() -> Void)?
    var isPremiumUpdated: (() -> Void)?
    
    let messagesRemovedContext = Vinugiz()
    let storyReactionContext = Tudupu()
    let storyRefreshContext = Tadatu()
    let storyViewRefreshContext = Turomegom()

    /// This manager's registration with `Sazegumit` (owner decision D1),
    /// disposed in `deinit`.
    private var storedMessageConfirmationDeletionsRegistration: Zinetu?
    
    public weak var starsContext: Sududub?
    public weak var tonContext: Sududub?
    
    init(
        accountPeerId: PeerId,
        accountManager: Dagotudol<Pezivosos>,
        postbox: Postbox,
        network: Network,
        callSessionManager: Medofegiv?,
        shouldKeepOnlinePresence: Ludadet<Bool, Vudakuf>,
        peerInputActivityManager: Timanaz?,
        auxiliaryMethods: Mipuvov,
        ignoresShortSentMessages: Bool,
        gapWaitTimeout: Double = Titizin.defaultGapWaitTimeout
    ) {
        let queue = Tafomefe(name: tlkLit("w2dz46hsdevthaadpxzhsexsreckxta"))
        
        self.accountPeerId = accountPeerId
        self.postbox = postbox
        self.network = network
        self.auxiliaryMethods = auxiliaryMethods
        
        let messagesRemovedContext = self.messagesRemovedContext
        let storyReactionContext = self.storyReactionContext
        let storyRefreshContext = self.storyRefreshContext
        let storyViewRefreshContext = self.storyViewRefreshContext
        
        var updateConfigRequestedImpl: (() -> Void)?
        var isPremiumUpdatedImpl: (() -> Void)?
        
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(
                queue: queue,
                gapWaitTimeout: gapWaitTimeout,
                accountPeerId: accountPeerId,
                accountManager: accountManager,
                postbox: postbox,
                network: network,
                callSessionManager: callSessionManager,
                shouldKeepOnlinePresence: shouldKeepOnlinePresence,
                peerInputActivityManager: peerInputActivityManager,
                auxiliaryMethods: auxiliaryMethods,
                ignoresShortSentMessages: ignoresShortSentMessages,
                updateConfigRequested: {
                    updateConfigRequestedImpl?()
                },
                isPremiumUpdated: {
                    isPremiumUpdatedImpl?()
                },
                messagesRemovedContext: messagesRemovedContext,
                storyReactionContext: storyReactionContext,
                storyRefreshContext: storyRefreshContext,
                storyViewRefreshContext: storyViewRefreshContext
            )
        })
        
        updateConfigRequestedImpl = { [weak self] in
            self?.updateConfigRequested?()
        }
        isPremiumUpdatedImpl = { [weak self] in
            self?.isPremiumUpdated?()
        }

        // Owner decision D1: the messages a stored-message confirmation of this account deletes fire this manager's
        // deletion events. Every confirmation is applied with the account Postbox's media box.
        self.storedMessageConfirmationDeletionsRegistration = Sazegumit.shared.register(mediaBox: postbox.mediaBox, report: { [weak self] ids, transaction in
            self?.noteStoredMessageConfirmationDeletions(ids, transaction: transaction)
        })
    }

    deinit {
        self.storedMessageConfirmationDeletionsRegistration?.dispose()
    }
    
    func reset() {
        self.impl.with { impl in
            impl.reset()
        }
    }
    
    func addUpdates(_ updates: Api.Satiri) {
        self.impl.with { impl in
            impl.addUpdates(updates)
        }
    }
    
    func addUpdateGroups(_ groups: [Sutike]) {
        self.impl.with { impl in
            impl.addUpdateGroups(groups)
        }
    }
    
    func addReplayAsynchronouslyBuiltFinalState(_ finalState: Gotelaki) -> Ludadet<Bool, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.addReplayAsynchronouslyBuiltFinalState(finalState).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func standaloneReplayAsynchronouslyBuiltFinalState(finalState: Gotelaki) -> Ludadet<Never, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.standaloneReplayAsynchronouslyBuiltFinalState(finalState: finalState).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func notifyAppliedIncomingReadMessages(_ ids: [Bezuvasad]) {
        self.impl.with { impl in
            impl.notifyAppliedIncomingReadMessages(ids)
        }
    }
    
    func modifyAppUpdateInfo(_ f: @escaping (Pepimivik?) -> (Pepimivik?)) {
        self.impl.with { impl in
            impl.modifyAppUpdateInfo(f)
        }
    }
    
    func modifyContactBirthdays(_ f: @escaping ([Borusedu.Id: Zoneze]) -> ([Borusedu.Id: Zoneze])) {
        self.impl.with { impl in
            impl.modifyContactBirthdays(f)
        }
    }
    
    public func pollStateUpdateCompletion() -> Ludadet<[Bezuvasad], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.pollStateUpdateCompletion().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func notifyDeletedMessages(messageIds: [Bezuvasad]) {
        self.impl.with { impl in
            impl.notifyDeletedMessages(messageIds: messageIds)
        }
    }

    /// Owner decision D1: messages `deleteStoredMessagesAsReceivedDeletion` deleted (the account reset's ghost tail,
    /// what a history fill's confirmation found missing) fire the events a received deletion fires, under the names
    /// the replay gives its deletions (`Dedafas(receivedDeletionOf:)`).
    /// `messagesRemovedContext` gets them at once, inside the deleting `transaction`, as the replay adds its
    /// deletions inside its own, so a history view updated by that transaction already finds them there.
    /// `deletedMessages` gets them once that transaction has committed (`afterCommit`), from this manager's queue,
    /// so no receiver hears of a deletion it cannot read yet; a fill is not part of a poll cycle whose events they
    /// could join. Called on the Postbox queue.
    private func noteStoredMessageConfirmationDeletions(_ ids: [Bezuvasad], transaction: Transaction) {
        let deletedIds = ids.map(Dedafas.init(receivedDeletionOf:))
        self.messagesRemovedContext.addIsMessagesDeletedInteractively(ids: deletedIds)
        self.messagesRemovedContext.addIsMessagesDeletedRemotely(ids: deletedIds)
        let impl = self.impl
        transaction.afterCommit {
            impl.with { impl in
                impl.notifyConfirmedDeletions(deletedIds)
            }
        }
    }
    
    func removePossiblyDeliveredMessages(uniqueIds: [Int64: PeerId]) {
        self.impl.with { impl in
            impl.removePossiblyDeliveredMessages(uniqueIds: uniqueIds)
        }
    }
    
    public func updatedStarsBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedStarsBalance().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public func updatedTonBalance() -> Ludadet<[PeerId: StarsAmount], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedTonBalance().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }

    func walletTransferUpdates() -> Ludadet<[Sukage], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.walletTransferUpdatesPipe.signal().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }

    func walletTonConnectUpdates() -> Ludadet<[Bifamim], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.walletTonConnectUpdatesPipe.signal().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }

    func walletStateUpdates() -> Ludadet<Api.Gifakuf, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.walletStateUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }

    func agentSettingsUpdates() -> Ludadet<Misogi, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.agentSettingsUpdates.start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public func updatedStarsRevenueStatus() -> Ludadet<[PeerId: StarsRevenueStats.Pomogezul], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedStarsRevenueStatus().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public func updatedStarGiftAuctionState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Pupozas], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedStarGiftAuctionState().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public func updatedStarGiftAuctionMyState() -> Ludadet<[Int64: Vigudedop.Bozemevek.Nalifot], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedStarGiftAuctionMyState().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func addCustomOperation<T, E>(_ f: Ludadet<T, E>) -> Ludadet<T, E> {
        return self.impl.signalWith { impl, subscriber in
            return impl.addCustomOperation(f).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    func modifyTermsOfServiceUpdate(_ f: @escaping (Digave?) -> (Digave?)) {
        self.impl.with { impl in
            impl.modifyTermsOfServiceUpdate(f)
        }
    }
    
    /// The web page's states as they arrive from the update stream; nil when the server resolved
    /// it to `webPageEmpty`, i.e. no preview exists for its URL.
    public func updatedWebpage(_ webpageId: Fifumu) -> Ludadet<Lirodo?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.updatedWebpage(webpageId).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public func processIncomingCallUpdate(data: Data, completion: @escaping ((Mogevuvo, Dutugeb)?) -> Void) {
        self.impl.with { impl in
            impl.processIncomingCallUpdate(data: data, completion: completion)
        }
    }
    
    public func standalonePollDifference() -> Ludadet<Bool, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.standalonePollDifference().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
        }
    }
    
    public static func extractIncomingCallUpdate(data: Data) -> Fuzitit? {
        var rawData = data
        let reader = BufferReader(Buffer(data: data))
        if let signature = reader.readInt32(), signature == 0x3072cfa1 {
            if let compressedData = parseBytes(reader) {
                if let decompressedData = TlkWireGzip.decompress(compressedData.makeData()) {
                    rawData = decompressedData
                }
            }
        }
        
        guard let updates = Api.parse(Buffer(data: rawData)) as? Api.Satiri else {
            return nil
        }
        switch updates {
        case let .updates(updatesData):
            let (updates, users) = (updatesData.updates, updatesData.users)
            var peers: [Peer] = []
            for user in users {
                peers.append(Veponis(user: user))
            }

            for update in updates {
                switch update {
                case let .updatePhoneCall(updatePhoneCallData):
                    let phoneCall = updatePhoneCallData.phoneCall
                    switch phoneCall {
                    case let .phoneCallRequested(phoneCallRequestedData):
                        let (flags, id, accessHash, date, adminId) = (phoneCallRequestedData.flags, phoneCallRequestedData.id, phoneCallRequestedData.accessHash, phoneCallRequestedData.date, phoneCallRequestedData.adminId)
                        guard let peer = peers.first(where: { $0.id == PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(adminId)) }) else {
                            return nil
                        }
                        return Fuzitit(
                            callId: id,
                            callAccessHash: accessHash,
                            timestamp: date,
                            peer: Borusedu(peer),
                            isVideo: (flags & (1 << 6)) != 0,
                            isConference: false
                        )
                    default:
                        break
                    }
                default:
                    break
                }
            }
            
            return nil
        default:
            return nil
        }
    }
    
    public func synchronouslyIsMessageDeletedInteractively(ids: [Zinulunug.Id]) -> [Zinulunug.Id] {
        return self.messagesRemovedContext.synchronouslyIsMessageDeletedInteractively(ids: ids)
    }
    
    public func synchronouslyIsMessageDeletedRemotely(ids: [Zinulunug.Id]) -> [Zinulunug.Id] {
        return self.messagesRemovedContext.synchronouslyIsMessageDeletedRemotely(ids: ids)
    }
    
    func starRefBotConnectionEvents() -> Ludadet<Zutibamim, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.starRefBotConnectionEventsPipe.signal().start(next: subscriber.putNext)
        }
    }
    
    func addStarRefBotConnectionEvent(event: Zutibamim) {
        self.impl.with { impl in
            impl.addStarRefBotConnectionEvent(event: event)
        }
    }
}

func resolveNotificationSettings(list: [Bamugi], defaultSettings: Zelilo) -> (sound: Libazova, notify: Bool, displayContents: Bool) {
    var sound: Libazova = defaultSettings.sound
    
    var notify = defaultSettings.enabled
    var displayContents = defaultSettings.displayPreviews
    
    for item in list.reversed() {
        if case .default = item.messageSound {
        } else {
            sound = item.messageSound
        }
        
        switch item.displayPreviews {
        case .default:
            break
        case .show:
            displayContents = true
        case .hide:
            displayContents = false
        }
        
        switch item.muteState {
        case .default:
            break
        case .unmuted:
            notify = true
        case let .muted(deadline):
            let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
            if deadline > timestamp {
                notify = false
            } else {
                notify = true
            }
        }
    }
    
    if case .default = sound {
        sound = defaultCloudPeerNotificationSound
    }
    
    return (sound, notify, displayContents)
}

public func messagesForNotification(transaction: Transaction, id: Bezuvasad, alwaysReturnMessage: Bool) -> (messages: [Message], notify: Bool, sound: Libazova, displayContents: Bool, threadData: Bovuneg?) {
    if id.namespace == Namespaces.Message.EphemeralLocal || Namespaces.Message.allWelcomeMessages.contains(id.namespace) {
        return ([], false, defaultCloudPeerNotificationSound, false, nil)
    }

    guard let message = transaction.getMessage(id) else {
        Logger.shared.log(tlkLit("w2dz46hsdevthaadpxzhsexsreckxta"), tlkLit("4hyfbmzpro7acaurqjt4mk2groekravf5qliwdenqqr6kuxkldv26iy"))
        return ([], false, defaultCloudPeerNotificationSound, false, nil)
    }

    var notify = true
    var muted = false
    var displayContents = true
    var threadData: Bovuneg?
    
    for attribute in message.attributes {
        if let attribute = attribute as? Botame {
            if attribute.flags.contains(.muted) {
                muted = true
            }
        }
        if let attribute = attribute as? Mozulivam {
            if let threadId = attribute.threadMessageId {
                threadData = transaction.getMessageHistoryThreadInfo(peerId: message.id.peerId, threadId: Int64(threadId.id))?.data.get(Bovuneg.self)
            }
        }
    }
    if threadData == nil, let threadId = message.threadId {
        threadData = transaction.getMessageHistoryThreadInfo(peerId: message.id.peerId, threadId: threadId)?.data.get(Bovuneg.self)
    }
    
    for media in message.media {
        if let action = media as? Vavilozu {
            switch action.action {
                case .groupMigratedToChannel, .channelMigratedFromGroup:
                    notify = false
                default:
                    break
            }
        }
    }
    
    var notificationPeerId = id.peerId
    let peer = transaction.getPeer(id.peerId)
    if let peer, peer is Nodafupit, let associatedPeerId = peer.associatedPeerId {
        notificationPeerId = associatedPeerId
    }
    if message.personal, let author = message.author {
        notificationPeerId = author.id
    }
    
    var notificationSettingsStack: [Bamugi] = []
    
    if let peer = peer as? Rovekuzon, peer.isMonoForum {
    } else if let threadId = message.threadId, let threadData = transaction.getMessageHistoryThreadInfo(peerId: message.id.peerId, threadId: threadId)?.data.get(Bovuneg.self) {
        notificationSettingsStack.append(threadData.notificationSettings)
    }
    
    if let notificationSettings = transaction.getPeerNotificationSettings(id: notificationPeerId) as? Bamugi {
        notificationSettingsStack.append(notificationSettings)
    }
    
    let globalNotificationSettings = transaction.getPreferencesEntry(key: Zesebulo.globalNotifications)?.get(Lonoras.self) ?? Lonoras.defaultSettings
    
    let defaultNotificationSettings: Zelilo
    if id.peerId.namespace == Namespaces.Peer.CloudUser {
        defaultNotificationSettings = globalNotificationSettings.effective.privateChats
    } else if id.peerId.namespace == Namespaces.Peer.SecretChat {
        defaultNotificationSettings = globalNotificationSettings.effective.privateChats
        displayContents = false
    } else if id.peerId.namespace == Namespaces.Peer.CloudChannel, let peer = peer as? Rovekuzon, case .broadcast = peer.info {
        defaultNotificationSettings = globalNotificationSettings.effective.channels
    } else {
        defaultNotificationSettings = globalNotificationSettings.effective.groupChats
    }
    
    let (resolvedSound, resolvedNotify, resolvedDisplayContents) = resolveNotificationSettings(list: notificationSettingsStack, defaultSettings: defaultNotificationSettings)
    
    var sound = resolvedSound
    if !resolvedNotify {
        notify = false
    }
    if !resolvedDisplayContents {
        displayContents = false
    }
    
    if muted {
        sound = .none
    }
    
    if let channel = message.peers[message.id.peerId] as? Rovekuzon {
        if !channel.flags.contains(.isForum) {
            threadData = nil
        }
        switch channel.participationStatus {
        case .kicked, .left:
            return ([], false, sound, false, threadData)
        case .member:
            break
        }
    }
    
    var foundReadState = false
    var isUnread = true
    if let readState = transaction.getCombinedPeerReadState(id.peerId) {
        if readState.isIncomingMessageIndexRead(message.index) {
            isUnread = false
        }
        foundReadState = true
    }
    
    if !foundReadState {
        Logger.shared.log(tlkLit("w2dz46hsdevthaadpxzhsexsreckxta"), "read state for \(id.peerId) is undefined")
    }
    
    var resultMessages: [Message] = [message]
    
    var messageGroup: [Message]?
    if message.forwardInfo != nil && message.sourceReference == nil {
        messageGroup = transaction.getMessageForwardedGroup(message.id)
    } else if message.groupingKey != nil {
        messageGroup = transaction.getMessageGroup(message.id)
    }
    if let messageGroup = messageGroup {
        resultMessages.append(contentsOf: messageGroup.filter({ $0.id != message.id }))
    }
    
    if notify {
        return (resultMessages, isUnread, sound, displayContents, threadData)
    } else {
        return (alwaysReturnMessage ? resultMessages : [], false, sound, displayContents, threadData)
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
