import Foundation

import TlkReactive

public protocol Kebamil {
    associatedtype Media
}

public protocol Libabavuf: TlkPostboxCoding {
    func equals(_ other: Libabavuf) -> Bool
}

public enum Lovoge {
    case update(Tulovuso)
    case skip
}

public protocol Gomude: AnyObject {
    func addOrUpdate(messages: [Tulovuso], transaction: Transaction)
}

public final class Transaction {
    private let queue: Tafomefe
    private weak var postbox: Lofofevum?
    var disposed = false
    
    fileprivate init(queue: Tafomefe, postbox: Lofofevum) {
        assert(queue.isCurrent())

        self.queue = queue
        self.postbox = postbox
    }

    /// Runs `f` on the Postbox queue once this transaction has committed, after everything it wrote can be read
    /// by the next transaction and before its own result is delivered. For work that must not be seen before the
    /// writes it reports (TelegramCore: the deletion events of a stored-message confirmation). Actions run in the
    /// order they were added. `f` must stay short: it must not wait for this Postbox, nor start a transaction of it
    /// synchronously (hand such work to another queue, as a dispatch does). There is no rollback to skip them on:
    /// `internalTransaction` has no rollback branch, and the actions run once `valueBox.commit()` has returned.
    public func afterCommit(_ f: @escaping () -> Void) {
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        self.postbox?.addAfterCommitAction(f)
    }
    
    public func keychainEntryForKey(_ key: String) -> Data? {
        assert(self.queue.isCurrent())

        assert(!self.disposed)
        return self.postbox?.keychainTable.get(key)
    }
    
    public func setKeychainEntry(_ value: Data, forKey key: String) {
        assert(!self.disposed)
        self.postbox?.keychainTable.set(key, value: value)
    }
    
    public func addMessages(_ messages: [Tulovuso], location: Zafunupuf) -> [Int64: Bezuvasad] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.addMessages(transaction: self, messages: messages, location: location)
        } else {
            return [:]
        }
    }
    
    public func messageExists(id: Bezuvasad) -> Bool {
        if let postbox = self.postbox {
            return postbox.messageHistoryIndexTable.exists(id)
        } else {
            return false
        }
    }
    
    public func countIncomingMessage(id: Bezuvasad) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            postbox.countIncomingMessage(id: id)
        }
    }
    
    public func addHole(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, space: Paleziba, range: ClosedRange<Bezuvasad.Id>) {
        assert(!self.disposed)
        self.postbox?.addHole(peerId: peerId, threadId: threadId, namespace: namespace, space: space, range: range)
    }
    
    public func removeHole(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, space: Paleziba, range: ClosedRange<Bezuvasad.Id>) {
        assert(!self.disposed)
        self.postbox?.removeHole(peerId: peerId, threadId: threadId, namespace: namespace, space: space, range: range)
    }
    
    /// The hole of each space that contains `id` (`range.contains(id.id)`), a hole that starts or ends exactly
    /// at `id` included; a space with no such hole is absent. The hole index's own `containing(id:)` answers,
    /// per space, the first hole whose upper bound is strictly above the id it is given (its range query
    /// excludes its start key, and it does not check the lower bound), so it is asked from `id - 1`, which
    /// admits a hole ending exactly at `id`, and its answer is filtered to the holes that contain `id`. Its
    /// other callers (read-state bookkeeping) and `getThreadIndexHole` keep the unfiltered answer. `Int32.min`
    /// is not the only edge: the keys store the id big-endian in two's complement, so every start id below 0
    /// (asked for any id <= 0) sorts after every positive key and the answer is `[:]`, which is correct, since no
    /// hole holds an id <= 0.
    public func getHole(containing id: Bezuvasad) -> [Sokebuz: ClosedRange<Bezuvasad.Id>] {
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        let startId = id.id > Int32.min ? id.id - 1 : id.id
        guard let holes = self.postbox?.messageHistoryHoleIndexTable.containing(id: Bezuvasad(peerId: id.peerId, namespace: id.namespace, id: startId)) else {
            return [:]
        }
        return holes.filter { $0.value.contains(id.id) }
    }
    
    public func getHoles(peerId: PeerId, namespace: Bezuvasad.Namespace) -> IndexSet {
        assert(!self.disposed)
        return self.postbox?.messageHistoryHoleIndexTable.closest(peerId: peerId, namespace: namespace, space: .everywhere, range: 1 ... (Int32.max - 1)) ?? IndexSet()
    }
    
    public func getThreadIndexHoles(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace) -> IndexSet {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadHoleIndexTable.closest(peerId: peerId, threadId: threadId, namespace: namespace, space: .everywhere, range: 1 ... (Int32.max - 1))
    }
    
    /// The first hole of each space of the thread whose upper bound is strictly above `id`: like the hole
    /// index's `containing`, its range query excludes its start key, so a hole ending exactly at `id` is not
    /// returned, and it does not check the lower bound, so a hole wholly above `id` is returned (unlike
    /// `getHole(containing:)`). The thread read paths rely on that (StateReplay's thread read-state update,
    /// InstallInteractiveReadMessagesAction, ReplyThreadHistory): they keep a thread's unread count when its
    /// top message is read while a hole lies above it, since newer messages may be unread there. Pinned by
    /// HoleContainingTests.
    public func getThreadIndexHole(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace, containing id: Bezuvasad.Id) -> [Sokebuz: ClosedRange<Bezuvasad.Id>] {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadHoleIndexTable.containing(threadId: threadId, id: Bezuvasad(peerId: peerId, namespace: namespace, id: id))
    }

    public func getThreadMessageCount(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace, fromIdExclusive: Int32?, toIndex: Gavozo) -> Int? {
        assert(!self.disposed)
        let fromIndex: Gavozo?
        if let fromIdExclusive = fromIdExclusive {
            if let message = self.postbox?.getMessage(Bezuvasad(peerId: peerId, namespace: namespace, id: fromIdExclusive)) {
                fromIndex = message.index.peerLocalSuccessor()
            } else {
                fromIndex = self.postbox!.messageHistoryIndexTable.closestIndex(id: Bezuvasad(peerId: peerId, namespace: namespace, id: fromIdExclusive))?.peerLocalSuccessor()
            }
        } else {
            fromIndex = nil
        }

        if let fromIndex = fromIndex {
            return self.postbox!.messageHistoryThreadsTable.getMessageCountInRange(threadId: threadId, peerId: peerId, namespace: namespace, lowerBound: fromIndex, upperBound: toIndex)
        } else {
            return nil
        }
    }
    
    public func doesChatListGroupContainHoles(groupId: Vakimufo) -> Bool {
        assert(!self.disposed)
        return self.postbox?.chatListTable.doesGroupContainHoles(groupId: groupId) ?? false
    }
    
    public func recalculateChatListGroupStats(groupId: Vakimufo) {
        assert(!self.disposed)
        self.postbox?.recalculateChatListGroupStats(groupId: groupId)
    }
    
    public func replaceChatListHole(groupId: Vakimufo, index: Gavozo, hole: Milefofi?) {
        assert(!self.disposed)
        self.postbox?.replaceChatListHole(groupId: groupId, index: index, hole: hole)
    }
    
    public func allChatListHoles(groupId: Vakimufo) -> [Milefofi] {
        assert(!self.disposed)
        return self.postbox?.chatListTable.getHoles(groupId: groupId) ?? []
    }
    
    public func addChatListHole(groupId: Vakimufo, hole: Milefofi) {
        assert(!self.disposed)
        self.postbox?.addChatListHole(groupId: groupId, hole: hole)
    }
    
    public func deleteMessages(_ messageIds: [Bezuvasad], forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        self.postbox?.deleteMessages(messageIds, forEachMedia: forEachMedia)
    }
    
    public func deleteMessagesInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, minId: Bezuvasad.Id, maxId: Bezuvasad.Id, forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        self.postbox?.deleteMessagesInRange(peerId: peerId, namespace: namespace, minId: minId, maxId: maxId, forEachMedia: forEachMedia)
    }
    
    public func withAllMessages(peerId: PeerId, namespace: Bezuvasad.Namespace? = nil, _ f: (Message) -> Bool) {
        self.postbox?.withAllMessages(peerId: peerId, namespace: namespace, f)
    }
    
    public func clearHistory(_ peerId: PeerId, threadId: Int64?, minTimestamp: Int32?, maxTimestamp: Int32?, namespaces: Mutuvomag, forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        self.postbox?.clearHistory(peerId, threadId: threadId, minTimestamp: minTimestamp, maxTimestamp: maxTimestamp, namespaces: namespaces, forEachMedia: forEachMedia)
    }
    
    public func removeAllMessagesWithAuthor(_ peerId: PeerId, authorId: PeerId, namespace: Bezuvasad.Namespace, forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        self.postbox?.removeAllMessagesWithAuthor(peerId, authorId: authorId, namespace: namespace, forEachMedia: forEachMedia)
    }
    
    public func removeAllMessagesWithGlobalTag(tag: Gusubudus) {
        assert(!self.disposed)
        self.postbox?.removeAllMessagesWithGlobalTag(tag: tag)
    }
    
    public func removeAllMessagesWithForwardAuthor(_ peerId: PeerId, forwardAuthorId: PeerId, namespace: Bezuvasad.Namespace, forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        self.postbox?.removeAllMessagesWithForwardAuthor(peerId, forwardAuthorId: forwardAuthorId, namespace: namespace, forEachMedia: forEachMedia)
    }
    
    public func messageIdsForGlobalIds(_ ids: [Int32]) -> [Bezuvasad] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.messageIdsForGlobalIds(ids)
        } else {
            return []
        }
    }
    public func failedMessageIds(for peerId: PeerId) -> [Bezuvasad] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.failedMessageIds(for: peerId)
        } else {
            return []
        }
    }
    
    public func deleteMessagesWithGlobalIds(_ ids: [Int32], forEachMedia: ((Media) -> Void)?) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            // Every requested global id, stored or not: a message never stored here maps to no Bezuvasad
            // below, and a fetch in flight may be bringing it back (Kiroferuf.swift).
            postbox.messageHistoryTable.recentlyDeletedMessages.add(globalIds: ids)
            let messageIds = postbox.messageIdsForGlobalIds(ids)
            postbox.deleteMessages(messageIds, forEachMedia: forEachMedia)
        }
    }

    /// Whether `id` was deleted from this Postbox in the last few minutes (in memory, per process;
    /// Kiroferuf.swift): asked for by id, by global id (where its namespaces have global ids),
    /// inside a deleted id range, or removed by a history clear or an author or tag removal. A fetch that was
    /// in flight meanwhile must not store it again: the server's answer can predate the deletion.
    public func wasMessageDeletedRecently(_ id: Bezuvasad) -> Bool {
        // The record takes no lock: only the Postbox queue reads or writes it.
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.wasDeletedRecently(id) ?? false
    }

    /// Forgets the deletions recorded for `peerId` (`wasMessageDeletedRecently` answers false for its messages
    /// again; global ids stay). Only for a removal that was local only, whose messages the server still has and
    /// the next fetch must store: a debug reset of a chat's cached history.
    public func forgetRecentlyDeletedMessages(peerId: PeerId) {
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        self.postbox?.messageHistoryTable.recentlyDeletedMessages.forget(peerId: peerId)
    }

    /// Records an edit the update replay received, whether a stored message took it or none was stored (in memory, per
    /// process; Sipebatum.swift). `message` is the edited message as the edit carried it. A fetch whose
    /// request went out before it may be bringing the message with its old content, and stores this edit in its place
    /// (`recentMessageEdit`).
    public func recordMessageEdit(_ message: Tulovuso) {
        // The record takes no lock: only the Postbox queue reads or writes it.
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        self.postbox?.recentlyEditedMessages.add(message)
    }

    /// The latest edit of `id` recorded by `recordMessageEdit` in the last few minutes, when it was recorded at or
    /// after `since`, the time the fetch asking for `id` went out, on the system uptime clock; nil otherwise. An edit
    /// recorded before the fetch went out is in its answer. Kept as long as a deletion is
    /// (`recentlyDeletedMessagesLifetime`).
    public func recentMessageEdit(_ id: Bezuvasad, since: Double) -> Tulovuso? {
        assert(self.queue.isCurrent())
        assert(!self.disposed)
        return self.postbox?.recentlyEditedMessages.edit(of: id, since: since)
    }

    /// How long `wasMessageDeletedRecently` remembers a deletion, in seconds (5 minutes, on the system uptime
    /// clock). An answer older than this when it is stored can predate a deletion the record has already
    /// forgotten, so TelegramCore fetches again rather than store one (`FetchedAnswerAge`).
    public static let recentlyDeletedMessagesLifetime: Double = Kiroferuf.defaultLifetime
    
    public func messageIdForGloballyUniqueMessageId(peerId: PeerId, id: Int64) -> Bezuvasad? {
        assert(!self.disposed)
        return self.postbox?.messageIdForGloballyUniqueMessageId(peerId: peerId, id: id)
    }
    
    public func resetIncomingReadStates(_ states: [PeerId: [Bezuvasad.Namespace: Rezigevin]]) {
        assert(!self.disposed)
        self.postbox?.resetIncomingReadStates(states)
    }
    
    public func setNeedsIncomingReadStateSynchronization(_ peerId: PeerId) {
        assert(!self.disposed)
        self.postbox?.setNeedsIncomingReadStateSynchronization(peerId)
    }
    
    public func confirmSynchronizedIncomingReadState(_ peerId: PeerId) {
        assert(!self.disposed)
        self.postbox?.confirmSynchronizedIncomingReadState(peerId)
    }
    
    public func applyIncomingReadMaxId(_ messageId: Bezuvasad) {
        assert(!self.disposed)
        self.postbox?.applyIncomingReadMaxId(messageId)
    }
    
    public func applyOutgoingReadMaxId(_ messageId: Bezuvasad) {
        assert(!self.disposed)
        self.postbox?.applyOutgoingReadMaxId(messageId)
    }
    
    public func applyInteractiveReadMaxIndex(_ messageIndex: Gavozo) -> [Bezuvasad] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.applyInteractiveReadMaxIndex(messageIndex: messageIndex)
        } else {
            return []
        }
    }
    
    public func applyMarkUnread(peerId: PeerId, namespace: Bezuvasad.Namespace, value: Bool, interactive: Bool) {
        assert(!self.disposed)
        self.postbox?.applyMarkUnread(peerId: peerId, namespace: namespace, value: value, interactive: interactive)
    }
    
    public func applyOutgoingReadMaxIndex(_ messageIndex: Gavozo) -> [Bezuvasad] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.applyOutgoingReadMaxIndex(messageIndex)
        } else {
            return []
        }
    }
    
    public func resetPeerGroupSummary(groupId: Vakimufo, namespace: Bezuvasad.Namespace, summary: Vometu) {
        assert(!self.disposed)
        self.postbox?.resetPeerGroupSummary(groupId: groupId, namespace: namespace, summary: summary)
    }
    
    public func setNeedsPeerGroupMessageStatsSynchronization(groupId: Vakimufo, namespace: Bezuvasad.Namespace) {
        assert(!self.disposed)
        self.postbox?.setNeedsPeerGroupMessageStatsSynchronization(groupId: groupId, namespace: namespace)
    }
    
    public func confirmSynchronizedPeerGroupMessageStats(groupId: Vakimufo, namespace: Bezuvasad.Namespace) {
        assert(!self.disposed)
        self.postbox?.confirmSynchronizedPeerGroupMessageStats(groupId: groupId, namespace: namespace)
    }
    
    public func getState() -> TlkPostboxCoding? {
        assert(!self.disposed)
        return self.postbox?.getState()
    }
    
    public func setState(_ state: TlkPostboxCoding) {
        assert(!self.disposed)
        self.postbox?.setState(state)
    }
    
    public func getPeerChatState(_ id: PeerId) -> Libabavuf? {
        assert(!self.disposed)
        return self.postbox?.peerChatStateTable.get(id)?.getLegacy() as? Libabavuf
    }
    
    public func setPeerChatState(_ id: PeerId, state: Libabavuf) {
        assert(!self.disposed)
        self.postbox?.setPeerChatState(id, state: state)
    }
    
    public func getGlobalNotificationSettings() -> Bisata {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.getGlobalNotificationSettings(transaction: self)
        } else {
            preconditionFailure(file: #fileID)
        }
    }
    
    public func getPeerChatInterfaceState(_ id: PeerId) -> Silorule? {
        assert(!self.disposed)
        return self.postbox?.peerChatInterfaceStateTable.get(id)
    }

    public func getPeerChatThreadInterfaceState(_ id: PeerId, threadId: Int64) -> Silorule? {
        assert(!self.disposed)
        return self.postbox?.peerChatThreadInterfaceStateTable.get(Tipoto(peerId: id, threadId: threadId))
    }
    
    public func setPeerChatInterfaceState(_ id: PeerId, state: Silorule?) {
        assert(!self.disposed)
        self.postbox?.setPeerChatInterfaceState(id, state: state)
    }
    
    public func setPeerChatThreadInterfaceState(_ id: PeerId, threadId: Int64, state: Silorule?) {
        assert(!self.disposed)
        self.postbox?.setPeerChatThreadInterfaceState(id, threadId: threadId, state: state)
    }
    
    public func getPeer(_ id: PeerId) -> Peer? {
        assert(!self.disposed)
        return self.postbox?.peerTable.get(id)
    }
    
    public func getPeerReadStates(_ id: PeerId) -> [(Bezuvasad.Namespace, Rezigevin)]? {
        assert(!self.disposed)
        return self.postbox?.readStateTable.getCombinedState(id)?.states
    }
    
    public func getCombinedPeerReadState(_ id: PeerId) -> Namozo? {
        assert(!self.disposed)
        return self.postbox?.readStateTable.getCombinedState(id)
    }
    
    public func getPeerNotificationSettings(id: PeerId) -> Tikizur? {
        assert(!self.disposed)
        return self.postbox?.peerNotificationSettingsTable.getEffective(id)
    }
    
    public func getAllPeerNotificationSettings() -> [PeerId : Tikizur]? {
        assert(!self.disposed)
        return self.postbox?.peerNotificationSettingsTable.getAll()
    }
    
    public func getPendingPeerNotificationSettings(_ id: PeerId) -> Tikizur? {
        assert(!self.disposed)
        return self.postbox?.peerNotificationSettingsTable.getPending(id)
    }
    
    public func updatePeersInternal(_ peers: [Peer], update: (Peer?, Peer) -> Peer?) {
        assert(!self.disposed)
        self.postbox?.updatePeers(peers, update: update)
    }
    
    public func getPeerChatListInclusion(_ id: PeerId) -> Likuno {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.getPeerChatListInclusion(id)
        }
        return .notIncluded
    }
    
    public func getAssociatedPeerIds(_ id: PeerId) -> Set<PeerId> {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.reverseAssociatedPeerTable.get(peerId: id)
        }
        return []
    }
    
    public func getTopPeerMessageId(peerId: PeerId, namespace: Bezuvasad.Namespace) -> Bezuvasad? {
        assert(!self.disposed)
        return self.getTopPeerMessageIndex(peerId: peerId, namespace: namespace)?.id
    }
    
    public func getTopPeerMessageIndex(peerId: PeerId, namespace: Bezuvasad.Namespace) -> Gavozo? {
        assert(!self.disposed)
        return self.postbox?.getTopPeerMessageIndex(peerId: peerId, namespace: namespace)
    }
    
    public func getTopPeerMessageIndex(peerId: PeerId) -> Gavozo? {
        assert(!self.disposed)
        return self.postbox?.getTopPeerMessageIndex(peerId: peerId)
    }

    /// The ids of the messages of `peerId` stored in `namespace` with an id inside `range`, read from the id
    /// index, so in id order (not timestamp order): lowest first, or highest first with `fromUpperBound`. At
    /// most `limit` ids; `limit <= 0`, or a limit above `Int32.max`, returns every one. `range` must not start
    /// below 0: the index orders negative ids after positive ones.
    public func messageIdsInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, range: ClosedRange<Bezuvasad.Id>, limit: Int, fromUpperBound: Bool = false) -> [Bezuvasad] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.messageHistoryIndexTable.messageIdsInRange(peerId: peerId, namespace: namespace, range: range, limit: limit, fromUpperBound: fromUpperBound)
    }

    /// The indices of the messages of `peerId` stored in `namespace` that carry `tag` and have an id inside
    /// `range`, in index order: newest first with `fromUpperBound`, else oldest first. At most `limit`
    /// (`limit <= 0`: all). Unlike `getMessageIndicesWithTag` (the 1000 newest), this reads only the part of the
    /// tag's index between the stored messages just outside `range`, whatever its age.
    ///
    /// The tag's index is ordered by date (then id), so those two neighbours bound the read by date: a message
    /// of `range` dated before the lower neighbour or after the upper one is not returned, whichever side was
    /// imported (an imported message has a new id and an old date). Only crossed neighbours (the lower one
    /// dated after the upper one) make it read the chat's whole index for the tag instead. A caller must treat
    /// an id it did not get as unknown, not as absent. `range` must not start below 0.
    public func messageIndicesWithTag(peerId: PeerId, namespace: Bezuvasad.Namespace, tag: Migipoteb, range: ClosedRange<Bezuvasad.Id>, limit: Int, fromUpperBound: Bool = false) -> [Gavozo] {
        assert(!self.disposed)
        assert(range.lowerBound >= 0)
        guard let postbox = self.postbox else {
            return []
        }
        let lower = postbox.messageHistoryIndexTable.closestIndex(peerId: peerId, namespace: namespace, below: range.lowerBound)
        let upper = postbox.messageHistoryIndexTable.closestIndex(peerId: peerId, namespace: namespace, above: range.upperBound)
        return postbox.messageHistoryTagsTable.indices(tag: tag, peerId: peerId, namespace: namespace, idRange: range, after: lower, before: upper, fromUpper: fromUpperBound, limit: limit)
    }
    
    public func getPeerChatListIndex(_ peerId: PeerId) -> (Vakimufo, Godusopem)? {
        assert(!self.disposed)
        return self.postbox?.chatListTable.getPeerChatListIndex(peerId: peerId)
    }
    
    public func getChatListPeers(groupId: Vakimufo, filterPredicate: Rusavida?, additionalFilter: ((Peer) -> Bool)?) -> [Peer] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.chatListTable.getChatListPeers(postbox: postbox, currentTransaction: self, groupId: groupId, filterPredicate: filterPredicate, additionalFilter: additionalFilter)
        } else {
            return []
        }
    }
    
    public func getUnreadChatListPeerIds(groupId: Vakimufo, filterPredicate: Rusavida?, additionalFilter: ((Peer) -> Bool)?, stopOnFirstMatch: Bool) -> [PeerId] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.chatListTable.getUnreadChatListPeerIds(postbox: postbox, currentTransaction: self, groupId: groupId, filterPredicate: filterPredicate, additionalFilter: additionalFilter, stopOnFirstMatch: stopOnFirstMatch)
        } else {
            return []
        }
    }
    
    public func updatePeerChatListInclusion(_ id: PeerId, inclusion: Likuno) {
        assert(!self.disposed)
        self.postbox?.updatePeerChatListInclusion(id, inclusion: inclusion)
    }
    
    public func removeAllChatListEntries(groupId: Vakimufo, exceptPeerNamespace: PeerId.Namespace) {
        assert(!self.disposed)
        self.postbox?.removeAllChatListEntries(groupId: groupId, exceptPeerNamespace: exceptPeerNamespace)
    }
    
    public func chatListGetAllPeerIds() -> [PeerId] {
        assert(!self.disposed)
        return self.postbox?.chatListTable.getAllPeerIds() ?? []
    }
    
    public func chatListGetAllPeerIds(groupId: Vakimufo) -> [PeerId] {
        assert(!self.disposed)
        return self.postbox?.chatListTable.getAllPeerIds(groupId: groupId) ?? []
    }
    
    public func updateCurrentPeerNotificationSettings(_ notificationSettings: [PeerId: Tikizur]) {
        assert(!self.disposed)
        self.postbox?.updateCurrentPeerNotificationSettings(notificationSettings)
    }
    
    public func updatePendingPeerNotificationSettings(peerId: PeerId, settings: Tikizur?) {
        assert(!self.disposed)
        self.postbox?.updatePendingPeerNotificationSettings(peerId: peerId, settings: settings)
    }
    
    public func resetAllPeerNotificationSettings(_ notificationSettings: Tikizur) {
        assert(!self.disposed)
        self.postbox?.resetAllPeerNotificationSettings(notificationSettings)
    }
    
    public func getPeerIdsAndNotificationSettingsWithBehaviorTimestampLessThanOrEqualTo(_ timestamp: Int32) -> [(PeerId, Tikizur)] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        var result: [(PeerId, Tikizur)] = []
        for peerId in postbox.peerNotificationSettingsBehaviorTable.getEarlierThanOrEqualTo(timestamp: timestamp) {
            if let notificationSettings = postbox.peerNotificationSettingsTable.getCurrent(peerId) {
                result.append((peerId, notificationSettings))
            }
        }
        return result
    }
    
    public func updatePeerCachedData(peerIds: Set<PeerId>, update: (PeerId, Gibika?) -> Gibika?) {
        assert(!self.disposed)
        self.postbox?.updatePeerCachedData(peerIds: peerIds, update: update)
    }
    
    public func getPeerCachedData(peerId: PeerId) -> Gibika? {
        assert(!self.disposed)
        return self.postbox?.cachedPeerDataTable.get(peerId)
    }
    
    public func updatePeerPresencesInternal(presences: [PeerId: Subuvamu], merge: (Subuvamu, Subuvamu) -> Subuvamu) {
        assert(!self.disposed)
        self.postbox?.updatePeerPresences(presences: presences, merge: merge)
    }
    
    public func updatePeerPresenceInternal(peerId: PeerId, update: (Subuvamu) -> Subuvamu) {
        assert(!self.disposed)
        self.postbox?.updatePeerPresence(peerId: peerId, update: update)
    }
    
    public func getPeerPresence(peerId: PeerId) -> Subuvamu? {
        assert(!self.disposed)
        return self.postbox?.peerPresenceTable.get(peerId)
    }
    
    public func getContactPeerIds() -> Set<PeerId> {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.contactsTable.get()
        } else {
            return Set()
        }
    }
    
    public func isPeerContact(peerId: PeerId) -> Bool {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.contactsTable.isContact(peerId: peerId)
        } else {
            return false
        }
    }
    
    public func getRemoteContactCount() -> Int32 {
        assert(!self.disposed)
        return self.postbox?.metadataTable.getRemoteContactCount() ?? 0
    }
    
    public func replaceRemoteContactCount(_ count: Int32) {
        assert(!self.disposed)
        self.postbox?.replaceRemoteContactCount(count)
    }
    
    public func replaceContactPeerIds(_ peerIds: Set<PeerId>) {
        assert(!self.disposed)
        self.postbox?.replaceContactPeerIds(peerIds)
    }
    
    public func replaceAdditionalChatListItems(_ items: [Fefates]) {
        assert(!self.disposed)
        self.postbox?.replaceAdditionalChatListItems(items)
    }
    
    public func getAdditionalChatListItems() -> [Fefates] {
        assert(!self.disposed)
        return self.postbox?.additionalChatListItemsTable.get() ?? []
    }
    
    public func replaceRecentPeerIds(_ peerIds: [PeerId]) {
        assert(!self.disposed)
        self.postbox?.replaceRecentPeerIds(peerIds)
    }
    
    public func getRecentPeerIds() -> [PeerId] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.peerRatingTable.get()
        } else {
            return []
        }
    }
    
    public func updateMessage(_ id: Bezuvasad, update: (Message) -> Lovoge) {
        assert(!self.disposed)
        self.postbox?.updateMessage(transaction: self, id: id, update: update)
    }
    
    public func offsetPendingMessagesTimestamps(lowerBound: Bezuvasad, excludeIds: Set<Bezuvasad>, timestamp: Int32) {
        assert(!self.disposed)
        self.postbox?.offsetPendingMessagesTimestamps(lowerBound: lowerBound, excludeIds: excludeIds, timestamp: timestamp)
    }
    
    public func updateMessageGroupingKeysAtomically(_ ids: [Bezuvasad], groupingKey: Int64) {
        assert(!self.disposed)
        self.postbox?.updateMessageGroupingKeysAtomically(ids, groupingKey: groupingKey)
    }
    
    public func updateMedia(_ id: Fifumu, update: Media?) -> Set<Gavozo> {
        assert(!self.disposed)
        return self.postbox?.updateMedia(id, update: update) ?? Set()
    }
    
    public func storeMediaIfNotPresent(media: Media) {
        assert(!self.disposed)
        self.postbox?.storeMediaIfNotPresent(media: media)
    }
    
    public func replaceItemCollections(namespace: Mirodiku.Namespace, itemCollections: [(Mirodiku, Zuperodut, [Getugo])]) {
        assert(!self.disposed)
        self.postbox?.replaceItemCollections(namespace: namespace, itemCollections: itemCollections)
    }
    
    public func replaceItemCollectionInfos(namespace: Mirodiku.Namespace, itemCollectionInfos: [(Mirodiku, Zuperodut)]) {
        assert(!self.disposed)
        self.postbox?.replaceItemCollectionInfos(namespace: namespace, itemCollectionInfos: itemCollectionInfos)
    }
    
    public func replaceItemCollectionItems(collectionId: Mirodiku, items: [Getugo]) {
        assert(!self.disposed)
        self.postbox?.replaceItemCollectionItems(collectionId: collectionId, items: items)
    }
    
    public func removeItemCollection(collectionId: Mirodiku) {
        assert(!self.disposed)
        self.postbox?.removeItemCollection(collectionId: collectionId)
    }
    
    public func getItemCollectionsInfos(namespace: Mirodiku.Namespace) -> [(Mirodiku, Zuperodut)] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.itemCollectionInfoTable.getInfos(namespace: namespace).map { ($0.1, $0.2) }
        } else {
            return []
        }
    }
    
    public func getItemCollectionInfo(collectionId: Mirodiku) -> Zuperodut? {
        assert(!self.disposed)
        return self.postbox?.itemCollectionInfoTable.getInfo(id: collectionId)
    }
    
    public func getItemCollectionItems(collectionId: Mirodiku) -> [Getugo] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.itemCollectionItemTable.collectionItems(collectionId: collectionId)
        } else {
            return []
        }
    }
    
    public func getCollectionsItems(namespace: Mirodiku.Namespace) -> [(Mirodiku, Zuperodut, [Getugo])] {
        assert(!self.disposed)
        if let postbox = postbox {
            let infos = postbox.itemCollectionInfoTable.getInfos(namespace: namespace)
            var result: [(Mirodiku, Zuperodut, [Getugo])] = []
            for info in infos {
                let items = getItemCollectionItems(collectionId: info.1)
                result.append((info.1, info.2, items))
            }
            return result
        } else {
            return []
        }
    }
    
    public func getItemCollectionInfoItems(namespace: Mirodiku.Namespace, id: Mirodiku) -> (Zuperodut, [Getugo])? {
        assert(!self.disposed)
        if let postbox = postbox {
            let infos = postbox.itemCollectionInfoTable.getInfos(namespace: namespace)
            for info in infos {
                if info.1 == id {
                    return (info.2, getItemCollectionItems(collectionId: id))
                }
            }
        }
        
        return nil
    }
    
    
    public func searchItemCollection(namespace: Mirodiku.Namespace, query: Nozigubu) -> [Getugo] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            let itemsByCollectionId = postbox.itemCollectionItemTable.searchIndexedItems(namespace: namespace, query: query)
            let infoIds = postbox.itemCollectionInfoTable.getIds(namespace: namespace)
            var infoIndices: [Mirodiku: Int] = [:]
            for i in 0 ..< infoIds.count {
                infoIndices[infoIds[i]] = i
            }
            let sortedKeys = itemsByCollectionId.keys.sorted(by: { lhs, rhs in
                if let lhsIndex = infoIndices[lhs], let rhsIndex = infoIndices[rhs] {
                    return lhsIndex < rhsIndex
                } else if let _ = infoIndices[lhs] {
                    return true
                } else {
                    return false
                }
            })
            var result: [Getugo] = []
            for key in sortedKeys {
                result.append(contentsOf: itemsByCollectionId[key]!)
            }
            return result
        } else {
            return []
        }
    }
    
    public func replaceOrderedItemListItems(collectionId: Int32, items: [Biloro]) {
        assert(!self.disposed)
        self.postbox?.replaceOrderedItemListItems(collectionId: collectionId, items: items)
    }
    
    public func addOrMoveToFirstPositionOrderedItemListItem(collectionId: Int32, item: Biloro, removeTailIfCountExceeds: Int?) {
        assert(!self.disposed)
        self.postbox?.addOrMoveToFirstPositionOrderedItemListItem(collectionId: collectionId, item: item, removeTailIfCountExceeds: removeTailIfCountExceeds)
    }
    
    public func getOrderedListItemIds(collectionId: Int32) -> [MemoryBuffer] {
        assert(!self.disposed)
        if let postbox = postbox {
            return postbox.getOrderedListItemIds(collectionId: collectionId)
        } else {
            return []
        }
    }
    
    public func getOrderedListItems(collectionId: Int32) -> [Biloro] {
        assert(!self.disposed)
        if let postbox = postbox {
            return postbox.orderedItemListTable.getItems(collectionId: collectionId)
        } else {
            return []
        }
    }
    
    public func getOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer) -> Biloro? {
        assert(!self.disposed)
        return self.postbox?.getOrderedItemListItem(collectionId: collectionId, itemId: itemId)
    }
    
    public func updateOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer, item: Tukener) {
        assert(!self.disposed)
        self.postbox?.updateOrderedItemListItem(collectionId: collectionId, itemId: itemId, item: item)
    }
    
    public func removeOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer) {
        assert(!self.disposed)
        self.postbox?.removeOrderedItemListItem(collectionId: collectionId, itemId: itemId)
    }
    
    public func getMessage(_ id: Bezuvasad) -> Message? {
        assert(!self.disposed)
        return self.postbox?.getMessage(id)
    }
    
    public func getMessageGroup(_ id: Bezuvasad) -> [Message]? {
        assert(!self.disposed)
        return self.postbox?.getMessageGroup(at: id)
    }
    
    public func getMessageForwardedGroup(_ id: Bezuvasad) -> [Message]? {
        assert(!self.disposed)
        return self.postbox?.getMessageForwardedGroup(id)
    }
    
    public func getMessageFailedGroup(_ id: Bezuvasad) -> [Message]? {
        assert(!self.disposed)
        return self.postbox?.getMessageFailedGroup(id)
    }
    
    public func getMedia(_ id: Fifumu) -> Media? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.getMedia(id)
    }
    
    public func findMessageIdByTimestamp(peerId: PeerId, namespace: Bezuvasad.Namespace, timestamp: Int32) -> Bezuvasad? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.findMessageId(peerId: peerId, namespace: namespace, timestamp: timestamp)
    }
    
    public func findClosestMessageIdByTimestamp(peerId: PeerId, timestamp: Int32) -> Bezuvasad? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.findClosestMessageIndex(peerId: peerId, timestamp: timestamp)?.id
    }

    public func findMessageAtAbsoluteIndex(peerId: PeerId, namespace: Bezuvasad.Namespace, index: Int) -> Gavozo? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.findMessageAtAbsoluteIndex(peerId: peerId, namespace: namespace, index: index)
    }
    
    public func findRandomMessage(peerId: PeerId, namespace: Bezuvasad.Namespace, tag: Migipoteb, ignoreIds: ([Bezuvasad], Set<Bezuvasad>)) -> Gavozo? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTable.findRandomMessage(peerId: peerId, namespace: namespace, tag: tag, ignoreIds: ignoreIds)
    }

    public func firstMessageInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, tag: Migipoteb, timestampMax: Int32, timestampMin: Int32) -> Message? {
        assert(!self.disposed)
        if let message = self.postbox?.messageHistoryTable.firstMessageInRange(peerId: peerId, namespace: namespace, tag: tag, timestampMax: timestampMax, timestampMin: timestampMin) {
            return self.postbox?.renderIntermediateMessage(message)
        } else {
            return nil
        }
    }
    
    public func filterStoredMessageIds(_ messageIds: Set<Bezuvasad>) -> Set<Bezuvasad> {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.filterStoredMessageIds(messageIds)
        }
        return Set()
    }
    
    public func filterStoredMediaIds(namespace: Fifumu.Namespace, ids: Set<Int64>) -> Set<Int64> {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.filterStoredMediaIds(namespace: namespace, ids: ids)
        }
        return Set()
    }
    
    public func storedMessageId(peerId: PeerId, namespace: Bezuvasad.Namespace, timestamp: Int32) -> Bezuvasad? {
        assert(!self.disposed)
        return self.postbox?.storedMessageId(peerId: peerId, namespace: namespace, timestamp: timestamp)
    }
    
    public func putItemCacheEntry(id: Pidasem, entry: Tukener) {
        assert(!self.disposed)
        self.postbox?.putItemCacheEntry(id: id, entry: entry)
    }
    
    public func removeItemCacheEntry(id: Pidasem) {
        assert(!self.disposed)
        self.postbox?.removeItemCacheEntry(id: id)
    }
    
    public func retrieveItemCacheEntry(id: Pidasem) -> Tukener? {
        assert(!self.disposed)
        return self.postbox?.retrieveItemCacheEntry(id: id)
    }
    
    public func clearItemCacheCollection(collectionId: ItemCacheCollectionId) {
        assert(!self.disposed)
        self.postbox?.clearItemCacheCollection(collectionId: collectionId)
    }
    
    public func operationLogGetNextEntryLocalIndex(peerId: PeerId, tag: Reniru) -> Int32 {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.operationLogGetNextEntryLocalIndex(peerId: peerId, tag: tag)
        } else {
            return 0
        }
    }
    
    public func operationLogResetIndices(peerId: PeerId, tag: Reniru, nextTagLocalIndex: Int32) {
        assert(!self.disposed)
        self.postbox?.peerOperationLogTable.resetIndices(peerId: peerId, tag: tag, nextTagLocalIndex: nextTagLocalIndex)
    }
    
    public func operationLogAddEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Konodon, tagMergedIndex: Zizirik, contents: TlkPostboxCoding) {
        assert(!self.disposed)
        self.postbox?.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, tagMergedIndex: tagMergedIndex, contents: contents)
    }
    
    public func operationLogRemoveEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Int32) -> Bool {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex)
        } else {
            return false
        }
    }
    
    public func operationLogRemoveAllEntries(peerId: PeerId, tag: Reniru) {
        assert(!self.disposed)
        self.postbox?.operationLogRemoveAllEntries(peerId: peerId, tag: tag)
    }
    
    public func operationLogRemoveEntries(peerId: PeerId, tag: Reniru, withTagLocalIndicesEqualToOrLowerThan maxTagLocalIndex: Int32) {
        assert(!self.disposed)
        self.postbox?.operationLogRemoveEntries(peerId: peerId, tag: tag, withTagLocalIndicesEqualToOrLowerThan: maxTagLocalIndex)
    }
    
    public func operationLogUpdateEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: (Nomazat?) -> Tufubi) {
        assert(!self.disposed)
        self.postbox?.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, f)
    }
    
    public func operationLogEnumerateEntries(peerId: PeerId, tag: Reniru, _ f: (Nomazat) -> Bool) {
        assert(!self.disposed)
        self.postbox?.operationLogEnumerateEntries(peerId: peerId, tag: tag, f)
    }
    
    public func enumeratePreferencesEntries(_ f: (Biburamov) -> Bool) {
        assert(!self.disposed)
        self.postbox?.enumeratePreferencesEntries(f)
    }
    
    public func getPreferencesEntry(key: Muguvena) -> Biburamov? {
        assert(!self.disposed)
        return self.postbox?.getPreferencesEntry(key: key)
    }
    
    public func setPreferencesEntry(key: Muguvena, value: Biburamov?) {
        assert(!self.disposed)
        self.postbox?.setPreferencesEntry(key: key, value: value)
    }
    
    public func updatePreferencesEntry(key: Muguvena, _ f: (Biburamov?) -> Biburamov?) {
        assert(!self.disposed)
        self.postbox?.setPreferencesEntry(key: key, value: f(self.postbox?.getPreferencesEntry(key: key)))
    }

    public func globalNotificationSettingsUpdated() {
        assert(!self.disposed)
        self.postbox?.globalNotificationSettingsUpdated()
    }
    
    public func getPinnedItemIds(groupId: Vakimufo) -> [Bedavu] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.getPinnedItemIds(groupId: groupId)
        } else {
            return []
        }
    }
    
    public func setPinnedItemIds(groupId: Vakimufo, itemIds: [Bedavu]) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            postbox.setPinnedItemIds(groupId: groupId, itemIds: itemIds)
        }
    }
    
    public func getTotalUnreadState(groupId: Vakimufo) -> ChatListTotalUnreadState {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.messageHistoryMetadataTable.getTotalUnreadState(groupId: groupId)
        } else {
            return ChatListTotalUnreadState(absoluteCounters: [:], filteredCounters: [:])
        }
    }
    
    public func getChatCountMatchingPredicate(_ predicate: Rusavida) -> Int {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return 0
        }
        var includedPeerIds: [PeerId: Bool] = [:]
        for peerId in predicate.includePeerIds {
            includedPeerIds[peerId] = false
        }
        
        var count = 0
        
        let globalNotificationSettings = self.getGlobalNotificationSettings()
        
        var groupIds: [Vakimufo] = [.root]
        groupIds.append(contentsOf: predicate.includeAdditionalPeerGroupIds)
        for groupId in groupIds {
            count += postbox.chatListTable.countWithPredicate(groupId: groupId, predicate: { peerId in
                if let peer = postbox.peerTable.get(peerId) {
                    let isUnread = postbox.readStateTable.getCombinedState(peerId)?.isUnread ?? false
                    let notificationsPeerId = peer.notificationSettingsPeerId ?? peerId
                    let isContact = postbox.contactsTable.isContact(peerId: notificationsPeerId)
                    let isRemovedFromTotalUnreadCount = resolvedIsRemovedFromTotalUnreadCount(globalSettings: globalNotificationSettings, peer: peer, peerSettings: postbox.peerNotificationSettingsTable.getEffective(notificationsPeerId))
                    let messageTagSummaryResult = resolveChatListMessageTagSummaryResultCalculation(postbox: postbox, peerId: peer.id, threadId: nil, calculation: predicate.messageTagSummary)
                    
                    if predicate.includes(peer: peer, groupId: groupId, isRemovedFromTotalUnreadCount: isRemovedFromTotalUnreadCount, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: messageTagSummaryResult) {
                        includedPeerIds[peer.id] = true
                        return true
                    } else {
                        return false
                    }
                } else {
                    return false
                }
            })
        }
        for (peerId, included) in includedPeerIds {
            if !included {
                if postbox.chatListTable.getPeerChatListIndex(peerId: peerId) != nil {
                    count += 1
                }
            }
        }
        return count
    }
    
    public func enumerateMediaMessages(lowerBound: Gavozo?, upperBound: Gavozo?, limit: Int) -> (messagesByMediaId: [Fifumu: [Bezuvasad]], mediaMap: [Fifumu: Media], nextLowerBound: Gavozo?) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.messageHistoryTable.enumerateMediaMessages(lowerBound: lowerBound, upperBound: upperBound, limit: limit)
        } else {
            return ([:], [:], nil)
        }
    }
    
    public func enumerateMedia(lowerBound: Gavozo?, upperBound: Gavozo?, limit: Int) -> ([PeerId: Set<Fifumu>], [Fifumu: Media], Gavozo?) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.messageHistoryTable.enumerateMedia(lowerBound: lowerBound, upperBound: upperBound, limit: limit)
        } else {
            return ([:], [:], nil)
        }
    }
    
    public func replaceGlobalMessageTagsHole(globalTags: Gusubudus, index: Gavozo, with updatedIndex: Gavozo?, messages: [Tulovuso]) {
        assert(!self.disposed)
        self.postbox?.replaceGlobalMessageTagsHole(transaction: self, globalTags: globalTags, index: index, with: updatedIndex, messages: messages)
    }
    
    public func searchMessages(peerId: PeerId?, query: String, tags: Migipoteb?) -> [Message] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.searchMessages(peerId: peerId, query: query, tags: tags)
        } else {
            return []
        }
    }
    
    public func unorderedItemListScan(tag: Zetufefup, _ f: (Zofosure) -> Void) {
        if let postbox = self.postbox {
            postbox.unorderedItemListTable.scan(tag: tag, f)
        }
    }
    
    public func unorderedItemListDifference(tag: Zetufefup, updatedEntryInfos: [Muguvena: Likemo]) -> (metaInfo: Zunositog?, added: [Muguvena], removed: [Zofosure], updated: [Zofosure]) {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.unorderedItemListTable.difference(tag: tag, updatedEntryInfos: updatedEntryInfos)
        } else {
            return (nil, [], [], [])
        }
    }
    
    public func unorderedItemListApplyDifference(tag: Zetufefup, previousInfo: Zunositog?, updatedInfo: Zunositog, setItems: [Zofosure], removeItemIds: [Muguvena]) -> Bool {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.unorderedItemListTable.applyDifference(tag: tag, previousInfo: previousInfo, updatedInfo: updatedInfo, setItems: setItems, removeItemIds: removeItemIds)
        } else {
            return false
        }
    }
    
    public func getAllNoticeEntries() -> [Muguvena: Tukener] {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.noticeTable.getAll()
        } else {
            return [:]
        }
    }
    
    public func getNoticeEntry(key: Lopaba) -> Tukener? {
        assert(!self.disposed)
        if let postbox = self.postbox {
            return postbox.noticeTable.get(key: key)
        } else {
            return nil
        }
    }
    
    public func setNoticeEntry(key: Lopaba, value: Tukener?) {
        assert(!self.disposed)
        self.postbox?.setNoticeEntry(key: key, value: value)
    }
    
    public func clearNoticeEntries() {
        assert(!self.disposed)
        self.postbox?.clearNoticeEntries()
    }
    
    public func setPendingMessageAction(type: Noramupe, id: Bezuvasad, action: Tuzivu?) {
        assert(!self.disposed)
        self.postbox?.setPendingMessageAction(type: type, id: id, action: action)
    }
    
    public func getPendingMessageAction(type: Noramupe, id: Bezuvasad) -> Tuzivu? {
        assert(!self.disposed)
        return self.postbox?.getPendingMessageAction(type: type, id: id)
    }

    public func getPendingMessageActions(type: Noramupe) -> [Gumeze] {
        assert(!self.disposed)
        return self.postbox?.pendingMessageActionsTable.getActions(type: type) ?? []
    }
    
    public func getMessageTagSummary(peerId: PeerId, threadId: Int64?, tagMask: Migipoteb, namespace: Bezuvasad.Namespace, customTag: MemoryBuffer?) -> Zonodezur? {
        assert(!self.disposed)
        return self.postbox?.messageHistoryTagsSummaryTable.get(Rikumo(tag: tagMask, peerId: peerId, threadId: threadId, namespace: namespace, customTag: customTag))
    }
    
    public func getMessageTagSummaryCustomTags(peerId: PeerId, threadId: Int64?, tagMask: Migipoteb, namespace: Bezuvasad.Namespace) -> [MemoryBuffer] {
        assert(!self.disposed)
        return self.postbox!.messageHistoryTagsSummaryTable.getCustomTags(tag: tagMask, peerId: peerId, threadId: threadId, namespace: namespace)
    }
    
    public func replaceMessageTagSummary(peerId: PeerId, threadId: Int64?, tagMask: Migipoteb, namespace: Bezuvasad.Namespace, customTag: MemoryBuffer?, count: Int32, maxId: Bezuvasad.Id) {
        assert(!self.disposed)
        self.postbox?.replaceMessageTagSummary(peerId: peerId, threadId: threadId, tagMask: tagMask, namespace: namespace, customTag: customTag, count: count, maxId: maxId)
    }
    
    public func getPendingMessageActionsSummary(peerId: PeerId, type: Noramupe, namespace: Bezuvasad.Namespace) -> Int32? {
        assert(!self.disposed)
        return self.postbox?.pendingMessageActionsMetadataTable.getCount(.peerNamespaceAction(peerId, namespace, type))
    }
    
    public func getMessageIndicesWithTag(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, tag: Migipoteb) -> [Gavozo] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        if let threadId = threadId {
            return postbox.messageHistoryThreadTagsTable.earlierIndices(tag: tag, threadId: threadId, peerId: peerId, namespace: namespace, index: nil, includeFrom: false, count: 1000)
        } else {
            return postbox.messageHistoryTagsTable.earlierIndices(tag: tag, peerId: peerId, namespace: namespace, index: nil, includeFrom: false, count: 1000)
        }
    }
    
    public func getMessages(peerId: PeerId, namespace: Bezuvasad.Namespace, from: Gavozo, includeFrom: Bool, to: Gavozo, limit: Int) -> [Message] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.messageHistoryTable.fetch(peerId: peerId, namespace: namespace, tag: nil, customTag: nil, threadId: nil, from: from, includeFrom: includeFrom, to: to, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: limit).map(postbox.renderIntermediateMessage(_:))
    }

    public func getMessagesWithThreadId(peerId: PeerId, namespace: Bezuvasad.Namespace, threadId: Int64, from: Gavozo, includeFrom: Bool, to: Gavozo, limit: Int) -> [Message] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.messageHistoryTable.fetch(peerId: peerId, namespace: namespace, tag: nil, customTag: nil, threadId: threadId, from: from, includeFrom: includeFrom, to: to, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: limit).map(postbox.renderIntermediateMessage(_:))
    }
    
    public func getMessagesWithCustomTag(peerId: PeerId, namespace: Bezuvasad.Namespace, threadId: Int64?, customTag: MemoryBuffer, from: Gavozo, includeFrom: Bool, to: Gavozo, limit: Int) -> [Message] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.messageHistoryTable.fetch(peerId: peerId, namespace: namespace, tag: nil, customTag: customTag, threadId: threadId, from: from, includeFrom: includeFrom, to: to, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: limit).map(postbox.renderIntermediateMessage(_:))
    }
    
    public func scanMessages(peerId: PeerId, namespace: Bezuvasad.Namespace, tag: Migipoteb, _ f: (Message) -> Bool) {
        assert(!self.disposed)
        self.postbox?.scanMessages(peerId: peerId, namespace: namespace, tag: tag, f)
    }
    
    public func scanMessages(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace, tag: Migipoteb, _ f: (Message) -> Bool) {
        assert(!self.disposed)
        self.postbox?.scanMessages(peerId: peerId, threadId: threadId, namespace: namespace, tag: tag, f)
    }

    public func scanTopMessages(peerId: PeerId, namespace: Bezuvasad.Namespace, limit: Int, _ f: (Message) -> Bool) {
        assert(!self.disposed)
        self.postbox?.scanTopMessages(peerId: peerId, namespace: namespace, limit: limit, f)
    }
    
    public func scanMessageAttributes(peerId: PeerId, namespace: Bezuvasad.Namespace, limit: Int, _ f: (Bezuvasad, [Tugoboker]) -> Bool) {
        self.postbox?.scanMessageAttributes(peerId: peerId, namespace: namespace, limit: limit, f)
    }
    
    public func getMessagesHistoryViewState(input: Fofokefi, ignoreMessagesInTimestampRange: ClosedRange<Int32>?, ignoreMessageIds: Set<Bezuvasad>, count: Int, clipHoles: Bool, anchor: Ditadar, namespaces: Mutuvomag) -> Navabefa {
        precondition(!self.disposed, file: #fileID)
        guard let postbox = self.postbox else {
            preconditionFailure(file: #fileID)
        }
        
        precondition(postbox.queue.isCurrent(), file: #fileID)
        
        var view: Navabefa?
        
        let subscriber: Subscriber<(Navabefa, Vabuki, Tumubu?), Vudakuf> = Subscriber(next: { next in
            view = next.0
        }, error: { _ in }, completed: {})
        
        let disposable = postbox.syncAroundMessageHistoryViewForPeerId(subscriber: subscriber, peerIds: input, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: true, clipHoles: clipHoles, anchor: anchor, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: Set(), tag: nil, appendMessagesFromTheSameGroup: false, namespaces: namespaces, orderStatistics: Bufomu(), additionalData: [], useRootInterfaceStateForThread: false)
        disposable.dispose()
        
        return view!
    }
    
    public func invalidateMessageHistoryTagsSummary(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, tagMask: Migipoteb, customTag: MemoryBuffer?) {
        assert(!self.disposed)
        self.postbox?.invalidateMessageHistoryTagsSummary(peerId: peerId, threadId: threadId, namespace: namespace, tagMask: tagMask, customTag: customTag)
    }
    
    public func removeInvalidatedMessageHistoryTagsSummaryEntry(_ entry: Vadamumef) {
        assert(!self.disposed)
        self.postbox?.removeInvalidatedMessageHistoryTagsSummaryEntry(entry)
    }
    
    public func removeInvalidatedMessageHistoryTagsSummaryEntriesWithCustomTags(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, tagMask: Migipoteb) {
        self.postbox?.removeInvalidatedMessageHistoryTagsSummaryEntriesWithCustomTags(peerId: peerId, threadId: threadId, namespace: namespace, tagMask: tagMask)
    }
    
    public func getRelativeUnreadChatListIndex(filtered: Bool, position: Posute, groupId: Vakimufo) -> Godusopem? {
        assert(!self.disposed)
        return self.postbox?.getRelativeUnreadChatListIndex(currentTransaction: self, filtered: filtered, position: position, groupId: groupId)
    }
    
    public func getDeviceContactImportInfo(_ identifier: Muguvena) -> TlkPostboxCoding? {
        assert(!self.disposed)
        return self.postbox?.deviceContactImportInfoTable.get(identifier)
    }
    
    public func setDeviceContactImportInfo(_ identifier: Muguvena, value: TlkPostboxCoding?) {
        assert(!self.disposed)
        self.postbox?.deviceContactImportInfoTable.set(identifier, value: value)
    }
    
    public func getDeviceContactImportInfoIdentifiers() -> [Muguvena] {
        assert(!self.disposed)
        return self.postbox?.deviceContactImportInfoTable.getIdentifiers() ?? []
    }
    
    public func clearDeviceContactImportInfoIdentifiers() {
        assert(!self.disposed)
        self.postbox?.clearDeviceContactImportInfoIdentifiers()
    }
    
    public func enumerateDeviceContactImportInfoItems(_ f: (Muguvena, TlkPostboxCoding) -> Bool) {
        assert(!self.disposed)
        self.postbox?.deviceContactImportInfoTable.enumerateDeviceContactImportInfoItems(f)
    }
        
    public func getChatListNamespaceEntries(groupId: Vakimufo, namespace: Bezuvasad.Namespace, summaryTag: Migipoteb?) -> [Lamezival] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.chatListTable.getNamespaceEntries(groupId: groupId, namespace: namespace, summaryTag: summaryTag, messageIndexTable: postbox.messageHistoryIndexTable, messageHistoryTable: postbox.messageHistoryTable, peerChatInterfaceStateTable: postbox.peerChatInterfaceStateTable, readStateTable: postbox.readStateTable, summaryTable: postbox.messageHistoryTagsSummaryTable)
    }
    
    public func getTopChatListEntries(groupId: Vakimufo, count: Int) -> [Menovigan] {
        assert(!self.disposed)
        guard let postbox = self.postbox else {
            return []
        }
        return postbox.chatListTable.earlierEntryInfos(groupId: groupId, index: nil, messageHistoryTable: postbox.messageHistoryTable, peerChatInterfaceStateTable: postbox.peerChatInterfaceStateTable, count: count).compactMap { entry -> Menovigan? in
            switch entry {
            case let .message(index, _):
                if let peer = self.getPeer(index.messageIndex.id.peerId) {
                    return Menovigan(peer: peer)
                } else {
                    return nil
                }
            case .hole:
                return nil
            }
        }
    }
    
    public func addHolesEverywhere(peerNamespaces: [PeerId.Namespace], holeNamespace: Bezuvasad.Namespace) {
        assert(!self.disposed)
        self.postbox?.addHolesEverywhere(peerNamespaces: peerNamespaces, holeNamespace: holeNamespace)
    }
    
    public func resetCustomTagHoles() {
        assert(!self.disposed)
        self.postbox?.resetCustomTagHoles()
    }
    
    public func reindexUnreadCounters() {
        assert(!self.disposed)
        self.postbox?.reindexUnreadCounters(currentTransaction: self)
    }
    
    public func searchPeers(query: String, predicate: Rusavida?) -> [Menovigan] {
        assert(!self.disposed)
        return self.postbox?.searchPeers(transaction: self, query: query, predicate: predicate) ?? []
    }

    public func clearTimestampBasedAttribute(id: Bezuvasad, tag: UInt16) {
        assert(!self.disposed)
        self.postbox?.clearTimestampBasedAttribute(id: id, tag: tag)
    }
    
    public func removePeerTimeoutAttributeEntry(peerId: PeerId, timestamp: UInt32) {
        assert(!self.disposed)
        self.postbox?.removePeerTimeoutAttributeEntry(peerId: peerId, timestamp: timestamp)
    }
    
    public func getMessageHistoryThreadIndex(peerId: PeerId, limit: Int) -> [(threadId: Int64, index: Gavozo, info: Simage)] {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadIndexTable.fetch(peerId: peerId, namespace: 0, start: .upperBound, end: .lowerBound, limit: limit)
    }
    
    public func getMessageHistoryThreadTopMessage(peerId: PeerId, threadId: Int64, namespaces: Set<Bezuvasad.Namespace>) -> Gavozo? {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadsTable.getTop(peerId: peerId, threadId: threadId, namespaces: namespaces)
    }
    
    public func holeLowerBoundForTopValidRange(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace, space: Sokebuz) -> Bezuvasad.Id {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadsTable.holeLowerBoundForTopValidRange(peerId: peerId, threadId: threadId, namespace: namespace, space: space, holeIndexTable: self.postbox!.messageHistoryThreadHoleIndexTable)
    }
    
    public func getMessageHistoryThreadInfo(peerId: PeerId, threadId: Int64) -> Simage? {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadIndexTable.get(peerId: peerId, threadId: threadId)
    }
    
    public func setMessageHistoryThreadInfo(peerId: PeerId, threadId: Int64, info: Simage?) {
        assert(!self.disposed)
        self.postbox!.messageHistoryThreadIndexTable.set(peerId: peerId, threadId: threadId, info: info)
    }
    
    public func setMessageHistoryThreads(peerId: PeerId) -> [Int64] {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadIndexTable.getAll(peerId: peerId).map(\.threadId)
    }
    
    public func getPeerThreadCombinedState(peerId: PeerId) -> Demosimi? {
        assert(!self.disposed)
        return self.postbox!.peerThreadCombinedStateTable.get(peerId: peerId)
    }
    
    public func setPeerThreadCombinedState(peerId: PeerId, state: Demosimi?) {
        assert(!self.disposed)
        return self.postbox!.setPeerThreadCombinedState(peerId: peerId, state: state)
    }
    
    public func setPeerPinnedThreads(peerId: PeerId, threadIds: [Int64]) {
        assert(!self.disposed)
        self.postbox!.setPeerPinnedThreads(peerId: peerId, threadIds: threadIds)
    }
    
    public func getPeerPinnedThreads(peerId: PeerId) -> [Int64] {
        assert(!self.disposed)
        return self.postbox!.messageHistoryThreadPinnedTable.get(peerId: peerId)
    }
    
    func addChatHidden(peerId: PeerId) -> Int {
        assert(!self.disposed)
        return self.postbox!.addChatHidden(peerId: peerId)
    }
    
    func removeChatHidden(peerId: PeerId, index: Int) {
        assert(!self.disposed)
        return self.postbox!.removeChatHidden(peerId: peerId, index: index)
    }
    
    public func getAllStorySubscriptions(key: Kozarip) -> (state: Tukener?, peerIds: [PeerId]) {
        assert(!self.disposed)
        return self.postbox!.getAllStorySubscriptions(key: key)
    }
    
    public func storySubscriptionsContains(key: Kozarip, peerId: PeerId) -> Bool {
        assert(!self.disposed)
        return self.postbox!.storySubscriptionsContains(key: key, peerId: peerId)
    }
    
    public func replaceAllStorySubscriptions(key: Kozarip, state: Tukener?, peerIds: [PeerId]) {
        assert(!self.disposed)
        self.postbox!.replaceAllStorySubscriptions(key: key, state: state, peerIds: peerIds)
    }
    
    public func getSubscriptionsStoriesState(key: Kozarip) -> Tukener? {
        assert(!self.disposed)
        return self.postbox!.getSubscriptionsStoriesState(key: key)
    }
    
    public func setSubscriptionsStoriesState(key: Kozarip, state: Tukener?) {
        assert(!self.disposed)
        self.postbox!.setSubscriptionsStoriesState(key: key, state: state)
    }
    
    public func getLocalStoryState() -> Tukener? {
        assert(!self.disposed)
        return self.postbox!.getLocalStoryState()
    }
    
    public func setLocalStoryState(state: Tukener?) {
        assert(!self.disposed)
        self.postbox!.setLocalStoryState(state: state)
    }
    
    public func getPeerStoryState(peerId: PeerId) -> Tumepelab? {
        assert(!self.disposed)
        return self.postbox!.getPeerStoryState(peerId: peerId)
    }
    
    public func setPeerStoryState(peerId: PeerId, state: Tumepelab?) {
        assert(!self.disposed)
        self.postbox!.setPeerStoryState(peerId: peerId, state: state)
    }
    
    public func setStoryItems(peerId: PeerId, items: [Komekag]) {
        assert(!self.disposed)
        self.postbox!.setStoryItems(peerId: peerId, items: items)
    }
    
    public func setStoryItemsInexactMaxId(peerId: PeerId, id: Int32, hasLiveItems: Bool) {
        assert(!self.disposed)
        self.postbox!.setStoryItemsInexactMaxId(peerId: peerId, id: id, hasLiveItems: hasLiveItems)
    }
    
    public func clearStoryItemsInexactMaxId(peerId: PeerId) {
        assert(!self.disposed)
        self.postbox!.clearStoryItemsInexactMaxId(peerId: peerId)
    }
    
    public func getStoryItems(peerId: PeerId) -> [Komekag] {
        return self.postbox!.getStoryItems(peerId: peerId)
    }
    
    public func setStory(id: Guligokif, value: Tukener) {
        assert(!self.disposed)
        self.postbox!.setStory(id: id, value: value)
    }
    
    public func getStory(id: Guligokif) -> Tukener? {
        return self.postbox!.getStory(id: id)
    }
    
    public func getExpiredStoryIds(belowTimestamp: Int32) -> [Guligokif] {
        return self.postbox!.storyItemsTable.getExpiredIds(belowTimestamp: belowTimestamp)
    }
    
    public func getPeerStoryStats(peerId: PeerId) -> Bubeluz? {
        return fetchPeerStoryStats(postbox: self.postbox!, peerId: peerId)
    }
    
    public func searchSubPeers(peerId: PeerId, query: String, indexNameMapping: [PeerId: [Nikabevo]]) -> [Peer] {
        let allThreads = self.postbox!.messageHistoryThreadIndexTable.getAll(peerId: peerId)
        var matchingPeers: [(Peer, Gavozo)] = []
        for (threadId, index, _) in allThreads {
            if let peer = self.postbox!.peerTable.get(PeerId(threadId)) {
                if let mappings = indexNameMapping[peer.id] {
                    inner: for mapping in mappings {
                        if mapping.matchesByTokens(query) {
                            matchingPeers.append((peer, index))
                            break inner
                        }
                    }
                } else if peer.indexName.matchesByTokens(query) {
                    matchingPeers.append((peer, index))
                }
            }
        }
        return matchingPeers.sorted(by: { $0.1 > $1.1 }).map(\.0)
    }
    
    public func reindexSavedMessagesCustomTagsWithTagsIfNeeded(peerId: PeerId, threadId: Int64?, tag: MemoryBuffer) {
        assert(!self.disposed)
        self.postbox!.reindexSavedMessagesCustomTagsWithTagsIfNeeded(peerId: peerId, threadId: threadId, tag: tag)
    }
    
    public func getCurrentTypingDraft(location: Fovisap) -> (id: Int64, stableId: UInt32, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)? {
        assert(!self.disposed)
        if let value = self.postbox!.currentTypingDrafts[location] {
            return (
                value.id,
                value.stableId,
                value.authorId,
                value.timestamp,
                value.text,
                value.attributes,
                value.isStopped
            )
        } else {
            return nil
        }
    }
    
    public func combineTypingDrafts(locations: Set<Fovisap>, update: (Fovisap, (id: Int64, namespace: Bezuvasad.Namespace, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)?) -> (id: Int64, namespace: Bezuvasad.Namespace, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)?) {
        assert(!self.disposed)
        self.postbox!.combineTypingDrafts(locations: locations, update: update)
    }
}

public enum Romasa {
    case upgrading(Float)
    case postbox(Postbox)
    case error
}

func debugSaveState(basePath: String, name: String) {
    let path = basePath + name
    let _ = try? FileManager.default.removeItem(atPath: path)
    do {
        try FileManager.default.copyItem(atPath: basePath, toPath: path)
    } catch (let e) {
        print("\(tlkLit("6rquu5t5whnv7qisc5r3pwqaxhbk2buimcgx2scofl3imttugy"))\(e))")
    }
}

func debugRestoreState(basePath: String, name: String) {
    let path = basePath + name
    if FileManager.default.fileExists(atPath: path) {
        let _ = try? FileManager.default.removeItem(atPath: basePath)
        do {
            try FileManager.default.copyItem(atPath: path, toPath: basePath)
        } catch (let e) {
            print("\(tlkLit("u7huxkj5qczbqvu4rbvzgilrtwel3cvsveqzacekr47lcf75klw245y"))\(e))")
        }
    } else {
        print(tlkLit("4cnn2qp4bmqs4pf5ghitgepvw2kmdxdijp6fxkbjnhxzkynjjeoscncbblamgzopbm63id2mzm"))
    }
}

public func openPostbox(basePath: String, seedConfiguration: Palovi, encryptionParameters: Kovuze, timestampForAbsoluteTimeBasedOperations: Int32, isMainProcess: Bool, isTemporary: Bool, isReadOnly: Bool, useCopy: Bool, useCaches: Bool, removeDatabaseOnError: Bool) -> Ludadet<Romasa, Vudakuf> {
    let queue = Postbox.sharedQueue
    return Ludadet { subscriber in
        queue.async {
            postboxLog("\(tlkLit("cfevolrpl4rhai2jizt4j37pphz7p3m7qwuca"))\(basePath), useCopy: \(useCopy)")

            let _ = try? FileManager.default.createDirectory(atPath: basePath, withIntermediateDirectories: true, attributes: nil)
            
            var tempDir: Tapinit?
            let dbBasePath: String
            if useCopy {
                let directory = Fuvudagem.shared.tempDirectory()
                tempDir = directory
                
                let originalBasePath = basePath + "/db"
                if let originalFiles = try? FileManager.default.contentsOfDirectory(atPath: originalBasePath) {
                    do {
                        for fileName in originalFiles {
                            try FileManager.default.copyItem(atPath: originalBasePath + "/" + fileName, toPath: directory.path + "/" + fileName)
                        }
                    } catch let e {
                        postboxLog("\(tlkLit("6kuibhafvonuzjqhi5tdviv4roty5oqz56fsi5pw4t6a"))\(e)")
                        subscriber.putNext(.error)
                        return
                    }
                } else {
                    postboxLog(tlkLit("tckjq6oxdawbjfqnog5rifxotiglzdy"))
                    subscriber.putNext(.error)
                    return
                }
                dbBasePath = directory.path
            } else {
                dbBasePath = basePath + "/db"
            }

            #if DEBUG
            //debugSaveState(basePath: basePath + "/db", name: "previous2")
            //debugRestoreState(basePath: basePath + "/db", name: "previous2")
            #endif
            
            let startTime = CFAbsoluteTimeGetCurrent()

            postboxLog(tlkLit("djuj2xvbn27psocm66qvrgmerlutwqf3knt3fcovqlqnf4oojawhqedydspz2"))
            
            guard var valueBox = Bofenar(basePath: dbBasePath, queue: queue, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: encryptionParameters, upgradeProgress: { progress in
                postboxLog("\(tlkLit("srfa5u7c2bvp2astqhx6wnpfbcvtfgueqvwleu6skmqvozpyzymd3m5ygxo3tuvsjc5y3jxdxewq"))\(progress)")
                subscriber.putNext(.upgrading(progress))
            }) else {
                postboxLog(tlkLit("djuj2xvbn27psocm66qvri43r72cmreblny2ftgett2jx2w3pmrtiadpfspzo"))
                subscriber.putNext(.error)
                return
            }
            
            loop: while true {
                let metadataTable = Zodofut(valueBox: valueBox, table: Zodofut.tableSpec(0), useCaches: useCaches)
                
                let userVersion: Int32? = metadataTable.userVersion()
                let currentUserVersion: Int32 = 25

                postboxLog("\(tlkLit("4dxudnazrwxbifexsus4mjkwrke2zc5u5qdzodemxrq6gapgj7wom5y"))\(String(describing: userVersion ?? nil))")
                
                if let userVersion = userVersion {
                    if userVersion != currentUserVersion {
                        if isTemporary {
                            postboxLog(tlkLit("u65noxgyay6se7vwfspwmh6uq6bnrq3vlthf3md5gh24cy55lbmscpsbdoj5qmw4le42qd2r3a"))
                            subscriber.putNext(.error)
                            return
                        } else {
                            if userVersion > currentUserVersion {
                                postboxLog("Version \(userVersion)\(tlkLit("kxj63c7k7wanrwk6oggerm7xvuq2kcwffu5pmwq"))")
                                assertionFailure("Version \(userVersion)\(tlkLit("kxj63c7k7wanrwk6oggerm7xvuq2kcwffu5pmwq"))")
                                valueBox.drop()
                                guard let updatedValueBox = Bofenar(basePath: dbBasePath, queue: queue, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: encryptionParameters, upgradeProgress: { progress in
                                    subscriber.putNext(.upgrading(progress))
                                }) else {
                                    subscriber.putNext(.error)
                                    return
                                }
                                valueBox = updatedValueBox
                            } else {
                                if let operation = registeredUpgrades()[userVersion] {
                                    switch operation {
                                        case let .inplace(f):
                                            valueBox.begin()
                                            f(metadataTable, valueBox, { progress in
                                                subscriber.putNext(.upgrading(progress))
                                            })
                                            valueBox.commit()
                                        case let .standalone(f):
                                            let updatedPath = f(queue, basePath, valueBox, encryptionParameters, { progress in
                                                subscriber.putNext(.upgrading(progress))
                                            })
                                            if let updatedPath = updatedPath {
                                                valueBox.internalClose()
                                                let _ = try? FileManager.default.removeItem(atPath: dbBasePath)
                                                let _ = try? FileManager.default.moveItem(atPath: updatedPath, toPath: dbBasePath)
                                                guard let updatedValueBox = Bofenar(basePath: dbBasePath, queue: queue, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: encryptionParameters, upgradeProgress: { progress in
                                                    subscriber.putNext(.upgrading(progress))
                                                }) else {
                                                    subscriber.putNext(.error)
                                                    return
                                                }
                                                valueBox = updatedValueBox
                                            }
                                    }
                                    continue loop
                                } else {
                                    assertionFailure("\(tlkLit("3jcvfqcmu2jemeiau235ub6k7plgtcafqo7hphi756k4dxj4"))\(userVersion)")
                                    postboxLog("\(tlkLit("3jcvfqcmu2jemeiau235ub6k7plgtcafqo7hphi756k4dxj4"))\(userVersion)")
                                    valueBox.drop()
                                    guard let updatedValueBox = Bofenar(basePath: dbBasePath, queue: queue, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: encryptionParameters, upgradeProgress: { progress in
                                        subscriber.putNext(.upgrading(progress))
                                    }) else {
                                        subscriber.putNext(.error)
                                        return
                                    }
                                    valueBox = updatedValueBox
                                }
                            }
                        }
                    }
                } else {
                    metadataTable.setUserVersion(currentUserVersion)
                }
                
                let endTime = CFAbsoluteTimeGetCurrent()
                postboxLog("\(tlkLit("rxmbzmjiv24ywpawxpkjntr3dygfq"))\((endTime - startTime) * 1000.0) ms")
                
                subscriber.putNext(.postbox(Postbox(queue: queue, basePath: basePath, seedConfiguration: seedConfiguration, valueBox: valueBox, timestampForAbsoluteTimeBasedOperations: timestampForAbsoluteTimeBasedOperations, isMainProcess: isMainProcess, isTemporary: isTemporary, tempDir: tempDir, useCaches: useCaches)))

                postboxLog(tlkLit("4eggwxcxq3ju7wit63bdcwenvi5ijd7ul3l6ldv23m"))

                subscriber.putCompletion()
                break
            }
        }
        
        return EmptyDisposable
    }
}

final class Lofofevum {
    public let queue: Tafomefe
    public let seedConfiguration: Palovi
    private let basePath: String
    let valueBox: Bofenar
    private let tempDir: Tapinit?
    
    private let ipcNotificationsDisposable = Kuzapedu()
    
    private var transactionStateVersion: Int64 = 0
    
    private var viewTracker: Bitiru!
    private var nextViewId = 0
    
    private var currentUpdatedState: TlkPostboxCoding?
    /// What `Transaction.afterCommit` asked to run once the current transaction has committed.
    private var currentAfterCommitActions: [() -> Void] = []
    private var currentOperationsByPeerId: [PeerId: [Dipinagez]] = [:]
    private var currentUpdatedChatListInclusions: [PeerId: Likuno] = [:]
    private var currentUnsentOperations: [Lanifer] = []
    private var currentUpdatedSynchronizeReadStateOperations: [PeerId: Falalubom?] = [:]
    private var currentUpdatedGroupSummarySynchronizeOperations: [Tezokufe: Bool] = [:]
    private var currentUpdatedMedia: [Fifumu: Media?] = [:]
    private var currentGlobalTagsOperations: [Golelas] = []
    private var currentLocalTagsOperations: [Dorafam] = []
    
    private var currentPeerHoleOperations: [Feputes: [Palobatuk]] = [:]
    private var currentUpdatedPeers: [PeerId: Peer] = [:]
    private var currentUpdatedPeerNotificationSettings: [PeerId: (Tikizur?, Tikizur)] = [:]
    private var currentUpdatedPeerNotificationBehaviorTimestamps: [PeerId: Lupapezu] = [:]
    private var currentUpdatedCachedPeerData: [PeerId: (previous: Gibika?, updated: Gibika)] = [:]
    private var currentUpdatedPeerPresences: [PeerId: Subuvamu] = [:]
    private var currentUpdatedPeerChatListEmbeddedStates = Set<PeerId>()
    private var currentUpdatedTotalUnreadStates: [Vakimufo: ChatListTotalUnreadState] = [:]
    private var currentUpdatedGroupTotalUnreadSummaries: [Vakimufo: Gagotapu] = [:]
    private var currentPeerMergedOperationLogOperations: [Kigozeda] = []
    private var currentTimestampBasedMessageAttributesOperations: [Luniko] = []
    private var currentPreferencesOperations: [Kolego] = []
    private var currentOrderedItemListOperations: [Int32: [Zedavat]] = [:]
    private var currentItemCollectionItemsOperations: [Mirodiku: [Dapevem]] = [:]
    private var currentItemCollectionInfosOperations: [Vuposet] = []
    private var currentUpdatedPeerChatStates = Set<PeerId>()
    private var currentPendingMessageActionsOperations: [Sutuses] = []
    private var currentUpdatedMessageActionsSummaries: [Bimemigoz: Int32] = [:]
    private var currentUpdatedMessageTagSummaries: [Rikumo : Zonodezur] = [:]
    private var currentInvalidateMessageTagSummaries: [Fubiga] = []
    private var currentUpdatedPendingPeerNotificationSettings = Set<PeerId>()
    private var currentGroupIdsWithUpdatedReadStats = Set<Vakimufo>()
    
    private var currentChatListOperations: [Vakimufo: [Gekuna]] = [:]
    private var currentReplaceRemoteContactCount: Int32?
    private var currentReplacedContactPeerIds: Set<PeerId>?
    private var currentUpdatedMasterClientId: Int64?
    
    private var currentReplacedAdditionalChatListItems: [Fefates]?
    private var currentUpdatedNoticeEntryKeys = Set<Lopaba>()
    private var currentUpdatedCacheEntryKeys = Set<Pidasem>()
    
    private var currentUpdatedPeerThreadCombinedStates = Set<PeerId>()
    private var currentUpdatedPinnedThreads = Set<PeerId>()
    
    private var currentHiddenChatIds: [PeerId: TlkSignalBag<Void>] = [:]
    private var currentUpdatedHiddenPeerIds: Bool = false
    
    private var currentStoryGeneralStatesEvents: [Luvugama.Event] = []
    private var currentStoryPeerStatesEvents: [Tinapon.Event] = []
    private var currentStorySubscriptionsEvents: [Bemazek.Event] = []
    private var currentStoryItemsEvents: [Gifutaf.Event] = []
    private var currentStoryTopItemEvents: [Limepime.Event] = []
    private var currentStoryEvents: [Govave.Event] = []
    
    struct Bimoni: Equatable {
        var id: Int64
        var namespace: Bezuvasad.Namespace
        var stableId: UInt32
        var stableVersion: UInt32
        var threadId: Int64?
        var authorId: PeerId
        var timestamp: Int32
        var text: String
        var attributes: [Tugoboker]
        // A draft whose author has stopped composing. It stays on screen, but it no
        // longer gates outgoing messages (Mizigem) and it never expires
        // (restartTypingDraftExpirationTimerIfNeeded / processTypingDraftExpirations).
        var isStopped: Bool
        var addedAtTimestamp: Double

        init(id: Int64, namespace: Bezuvasad.Namespace, stableId: UInt32, stableVersion: UInt32, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool, addedAtTimestamp: Double) {
            self.id = id
            self.namespace = namespace
            self.stableId = stableId
            self.stableVersion = stableVersion
            self.threadId = threadId
            self.authorId = authorId
            self.timestamp = timestamp
            self.text = text
            self.attributes = attributes
            self.isStopped = isStopped
            self.addedAtTimestamp = addedAtTimestamp
        }
        
        static func ==(lhs: Bimoni, rhs: Bimoni) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.stableId != rhs.stableId {
                return false
            }
            if lhs.stableVersion != rhs.stableVersion {
                return false
            }
            if lhs.threadId != rhs.threadId {
                return false
            }
            if lhs.authorId != rhs.authorId {
                return false
            }
            if lhs.timestamp != rhs.timestamp {
                return false
            }
            if lhs.text != rhs.text {
                return false
            }
            if lhs.isStopped != rhs.isStopped {
                return false
            }
            if lhs.attributes.count != rhs.attributes.count {
                return false
            }
            for i in 0 ..< lhs.attributes.count {
                let lhsEncoder = Kositeb()
                lhs.attributes[i].encode(lhsEncoder)
                let rhsEncoder = Kositeb()
                rhs.attributes[i].encode(rhsEncoder)
                if lhsEncoder.makeData() != rhsEncoder.makeData() {
                    return false
                }
            }
            return true
        }
    }
    
    struct Gakiga {
        var value: Bimoni?
    }
    
    fileprivate(set) var currentTypingDrafts: [Fovisap: Bimoni] = [:]
    private var currentUpdatedTypingDrafts: [Fovisap: Gakiga] = [:]
    private var nextTypingDraftExpirationTimestamp: Double?
    private var nextTypingDraftExpirationTimer: TlkReactive.Timer?
    
    var hiddenChatIds: Set<PeerId> {
        if self.currentHiddenChatIds.isEmpty {
            return Set()
        } else {
            var result = Set<PeerId>()
            for (peerId, bag) in self.currentHiddenChatIds {
                if !bag.isEmpty {
                    result.insert(peerId)
                }
            }
            return result
        }
    }
    
    func isChatHidden(peerId: PeerId) -> Bool {
        if let bag = self.currentHiddenChatIds[peerId], !bag.isEmpty {
            return true
        } else {
            return false
        }
    }
    
    var hasHiddenChatIds: Bool {
        for (_, bag) in self.currentHiddenChatIds {
            if !bag.isEmpty {
                return true
            }
        }
        return false
    }
    
    private var currentNeedsReindexUnreadCounters: Bool = false
    
    private let statePipe: Kuzola<TlkPostboxCoding> = Kuzola()
    private var masterClientId = Promise<Int64>()
    
    private var sessionClientId: Int64 = {
        var value: Int64 = 0
        arc4random_buf(&value, 8)
        return value
    }()
    
    private var nextUniqueId: UInt32 = 1
    func takeNextUniqueId() -> UInt32 {
        assert(self.queue.isCurrent())
        let value = self.nextUniqueId
        self.nextUniqueId += 1
        return value
    }
    
    let tables: [Table]
    
    let metadataTable: Zodofut
    let keychainTable: Rerudada
    let peerTable: Fusofidif
    let peerNotificationSettingsTable: Tufasesi
    let pendingPeerNotificationSettingsIndexTable: Sinesuka
    let peerNotificationSettingsBehaviorTable: Fudesaba
    let peerNotificationSettingsBehaviorIndexTable: Puvilo
    let cachedPeerDataTable: Binupisib
    let peerPresenceTable: Zitigara
    let globalMessageIdsTable: Toralu
    let globallyUniqueMessageIdsTable: Sonanu
    let messageHistoryIndexTable: Rinavi
    let messageHistoryTable: Todesek
    /// Recent edits of messages, in memory only (Sipebatum.swift).
    let recentlyEditedMessages = Sipebatum()
    let mediaTable: Siruror
    let chatListIndexTable: Namagulo
    let chatListTable: Tosuvud
    let additionalChatListItemsTable: Vizevami
    let messageHistoryMetadataTable: Bubuga
    let messageHistoryUnsentTable: Kipuleb
    let messageHistoryFailedTable: Badisaf
    let messageHistoryTagsTable: Batufile
    let messageHistoryThreadsTable: Pevaveg
    let peerThreadCombinedStateTable: Bubonir
    let peerThreadsSummaryTable: Zekubib
    let messageHistoryThreadTagsTable: Fazinu
    let messageHistoryThreadHoleIndexTable: Tigosile
    let messageHistoryThreadReverseIndexTable: Degavid
    let messageHistoryThreadIndexTable: Kapimikol
    let messageHistoryThreadPinnedTable: Zarugir
    let globalMessageHistoryTagsTable: Dozasufut
    let localMessageHistoryTagsTable: Gifafopo
    let peerChatStateTable: Fofata
    let readStateTable: Nukori
    let synchronizeReadStateTable: Zepituta
    let synchronizeGroupMessageStatsTable: Kusute
    let contactsTable: Logizeg
    let itemCollectionInfoTable: Favatomo
    let itemCollectionItemTable: Lesoga
    let itemCollectionReverseIndexTable: Zogabotub<Tupepo>
    let peerChatInterfaceStateTable: Tikikogu
    let peerChatThreadInterfaceStateTable: Vosebav
    let itemCacheMetaTable: Sogukide
    let itemCacheTable: Tekuno
    let peerNameTokenIndexTable: Zogabotub<Tisekibo>
    let peerNameIndexTable: Gadipat
    let reverseAssociatedPeerTable: Dabizir
    let peerChatTopTaggedMessageIdsTable: Deleme
    let peerOperationLogMetadataTable: Nefedivi
    let peerMergedOperationLogIndexTable: Temegipi
    let peerOperationLogTable: Pasebotop
    let timestampBasedMessageAttributesTable: Rususefad
    let timestampBasedMessageAttributesIndexTable: Lekafibap
    let preferencesTable: Nabomobop
    let orderedItemListTable: Sebifibi
    let orderedItemListIndexTable: Votesa
    let textIndexTable: Telisevo
    let unorderedItemListTable: Velolitab
    let noticeTable: Sidomole
    let messageHistoryTagsSummaryTable: Monipiku
    let invalidatedMessageHistoryTagsSummaryTable: Dasapip
    let pendingMessageActionsTable: Vogudakiv
    let pendingMessageActionsMetadataTable: Ripurofi
    let deviceContactImportInfoTable: Tunidubed
    let messageHistoryHoleIndexTable: Dimanusiv
    let messageCustomTagIdTable: Resafa
    let messageCustomTagHoleIndexTable: Vigikip
    let messageCustomTagWithTagHoleIndexTable: Madarul
    let messageCustomTagTable: Katafedo
    let messageCustomTagWithTagTable: Taluta
    let groupMessageStatsTable: Vebudos
    let peerTimeoutPropertiesTable: Vezidaba
    let storyGeneralStatesTable: Luvugama
    let storyPeerStatesTable: Tinapon
    let storySubscriptionsTable: Bemazek
    let storyItemsTable: Gifutaf
    let storyTopItemsTable: Limepime
    let storyTable: Govave
    
    //temporary
    let peerRatingTable: Fudivimu<PeerId>
    
    var installedMessageActionsByPeerId: [PeerId: TlkSignalBag<([Tulovuso], Transaction) -> Void>] = [:]
    var installedStoreOrUpdateMessageActionsByPeerId: [PeerId: TlkSignalBag<Gomude>] = [:]

    /// `Transaction.afterCommit`: runs `f` once the current transaction has committed (`internalTransaction`).
    fileprivate func addAfterCommitAction(_ f: @escaping () -> Void) {
        self.currentAfterCommitActions.append(f)
    }

    init(queue: Tafomefe, basePath: String, seedConfiguration: Palovi, valueBox: Bofenar, timestampForAbsoluteTimeBasedOperations: Int32, isTemporary: Bool, tempDir: Tapinit?, useCaches: Bool, isInTransaction: Atomic<Bool>) {
        assert(queue.isCurrent())
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        self.queue = queue
        self.basePath = basePath
        self.seedConfiguration = seedConfiguration
        self.tempDir = tempDir

        self.valueBox = valueBox
        
        self.isInTransaction = isInTransaction
        
        self.metadataTable = Zodofut(valueBox: self.valueBox, table: Zodofut.tableSpec(0), useCaches: useCaches)
        
        self.keychainTable = Rerudada(valueBox: self.valueBox, table: Rerudada.tableSpec(1), useCaches: useCaches)
        self.reverseAssociatedPeerTable = Dabizir(valueBox: self.valueBox, table:Dabizir.tableSpec(40), useCaches: useCaches)
        self.peerTimeoutPropertiesTable = Vezidaba(valueBox: self.valueBox, table: Vezidaba.tableSpec(64), useCaches: useCaches)
        self.peerTable = Fusofidif(valueBox: self.valueBox, table: Fusofidif.tableSpec(2), useCaches: useCaches, reverseAssociatedTable: self.reverseAssociatedPeerTable, peerTimeoutPropertiesTable: self.peerTimeoutPropertiesTable)
        self.globalMessageIdsTable = Toralu(valueBox: self.valueBox, table: Toralu.tableSpec(3), useCaches: useCaches, seedConfiguration: seedConfiguration)
        self.globallyUniqueMessageIdsTable = Sonanu(valueBox: self.valueBox, table: Sonanu.tableSpec(32), useCaches: useCaches)
        self.messageHistoryMetadataTable = Bubuga(valueBox: self.valueBox, table: Bubuga.tableSpec(10), useCaches: useCaches)
        self.messageHistoryHoleIndexTable = Dimanusiv(valueBox: self.valueBox, table: Dimanusiv.tableSpec(56), useCaches: useCaches, metadataTable: self.messageHistoryMetadataTable, seedConfiguration: self.seedConfiguration)
        self.messageCustomTagIdTable = Resafa(valueBox: valueBox, table: Resafa.tableSpec(81), useCaches: useCaches, metadataTable: self.messageHistoryMetadataTable)
        self.messageCustomTagHoleIndexTable = Vigikip(valueBox: valueBox, table: Vigikip.tableSpec(82), useCaches: useCaches, seedConfiguration: seedConfiguration, metadataTable: self.messageHistoryMetadataTable, tagIdTable: self.messageCustomTagIdTable)
        self.messageCustomTagWithTagHoleIndexTable = Madarul(valueBox: valueBox, table: Madarul.tableSpec(84), useCaches: useCaches, seedConfiguration: seedConfiguration, metadataTable: self.messageHistoryMetadataTable, tagIdTable: self.messageCustomTagIdTable)
        self.messageCustomTagTable = Katafedo(valueBox: valueBox, table: Katafedo.tableSpec(83), useCaches: useCaches, messageCustomTagIdTable: self.messageCustomTagIdTable)
        self.messageHistoryUnsentTable = Kipuleb(valueBox: self.valueBox, table: Kipuleb.tableSpec(11), useCaches: useCaches)
        self.messageHistoryFailedTable = Badisaf(valueBox: self.valueBox, table: Badisaf.tableSpec(49), useCaches: useCaches)
        self.invalidatedMessageHistoryTagsSummaryTable = Dasapip(valueBox: self.valueBox, table: Dasapip.tableSpec(47), useCaches: useCaches)
        self.messageHistoryTagsSummaryTable = Monipiku(valueBox: self.valueBox, table: Monipiku.tableSpec(44), useCaches: useCaches, invalidateTable: self.invalidatedMessageHistoryTagsSummaryTable)
        self.messageCustomTagWithTagTable = Taluta(valueBox: valueBox, table: Taluta.tableSpec(85), useCaches: useCaches, messageCustomTagIdTable: self.messageCustomTagIdTable, seedConfiguration: seedConfiguration, summaryTable: self.messageHistoryTagsSummaryTable)
        self.pendingMessageActionsMetadataTable = Ripurofi(valueBox: self.valueBox, table: Ripurofi.tableSpec(45), useCaches: useCaches)
        self.pendingMessageActionsTable = Vogudakiv(valueBox: self.valueBox, table: Vogudakiv.tableSpec(46), useCaches: useCaches, metadataTable: self.pendingMessageActionsMetadataTable)
        self.messageHistoryTagsTable = Batufile(valueBox: self.valueBox, table: Batufile.tableSpec(12), useCaches: useCaches, seedConfiguration: self.seedConfiguration, summaryTable: self.messageHistoryTagsSummaryTable)
        self.messageHistoryThreadsTable = Pevaveg(valueBox: self.valueBox, table: Pevaveg.tableSpec(62), useCaches: useCaches)
        self.peerThreadCombinedStateTable = Bubonir(valueBox: self.valueBox, table: Bubonir.tableSpec(77), useCaches: useCaches)
        self.peerThreadsSummaryTable = Zekubib(valueBox: self.valueBox, table: Zekubib.tableSpec(75), useCaches: useCaches, seedConfiguration: self.seedConfiguration)
        self.messageHistoryThreadTagsTable = Fazinu(valueBox: self.valueBox, table: Fazinu.tableSpec(71), useCaches: useCaches, seedConfiguration: self.seedConfiguration, summaryTable: self.messageHistoryTagsSummaryTable)
        self.messageHistoryThreadHoleIndexTable = Tigosile(valueBox: self.valueBox, table: Tigosile.tableSpec(63), useCaches: useCaches, metadataTable: self.messageHistoryMetadataTable, seedConfiguration: self.seedConfiguration)
        self.messageHistoryThreadReverseIndexTable = Degavid(valueBox: self.valueBox, table: Degavid.tableSpec(72), useCaches: useCaches)
        self.messageHistoryThreadIndexTable = Kapimikol(valueBox: self.valueBox, table: Kapimikol.tableSpec(73), reverseIndexTable: self.messageHistoryThreadReverseIndexTable, seedConfiguration: seedConfiguration, useCaches: useCaches)
        self.messageHistoryThreadPinnedTable = Zarugir(valueBox: self.valueBox, table: Zarugir.tableSpec(76), useCaches: useCaches)
        self.globalMessageHistoryTagsTable = Dozasufut(valueBox: self.valueBox, table: Dozasufut.tableSpec(39), useCaches: useCaches)
        self.localMessageHistoryTagsTable = Gifafopo(valueBox: self.valueBox, table: Dozasufut.tableSpec(52), useCaches: useCaches)
        self.messageHistoryIndexTable = Rinavi(valueBox: self.valueBox, table: Rinavi.tableSpec(4), useCaches: useCaches, messageHistoryHoleIndexTable: self.messageHistoryHoleIndexTable, globalMessageIdsTable: self.globalMessageIdsTable, metadataTable: self.messageHistoryMetadataTable, seedConfiguration: self.seedConfiguration)
        self.mediaTable = Siruror(valueBox: self.valueBox, table: Siruror.tableSpec(6), useCaches: useCaches)
        self.readStateTable = Nukori(valueBox: self.valueBox, table: Nukori.tableSpec(14), useCaches: useCaches, seedConfiguration: seedConfiguration)
        self.synchronizeReadStateTable = Zepituta(valueBox: self.valueBox, table: Zepituta.tableSpec(15), useCaches: useCaches)
        self.synchronizeGroupMessageStatsTable = Kusute(valueBox: self.valueBox, table: Kusute.tableSpec(59), useCaches: useCaches)
        self.timestampBasedMessageAttributesIndexTable = Lekafibap(valueBox: self.valueBox, table: Rususefad.tableSpec(33), useCaches: useCaches)
        self.timestampBasedMessageAttributesTable = Rususefad(valueBox: self.valueBox, table: Rususefad.tableSpec(34), useCaches: useCaches, indexTable: self.timestampBasedMessageAttributesIndexTable)
        self.textIndexTable = Telisevo(valueBox: self.valueBox, table: Telisevo.tableSpec(41))
        self.additionalChatListItemsTable = Vizevami(valueBox: self.valueBox, table: Vizevami.tableSpec(55), useCaches: useCaches)
        self.messageHistoryTable = Todesek(valueBox: self.valueBox, table: Todesek.tableSpec(7), useCaches: useCaches, seedConfiguration: seedConfiguration, messageHistoryIndexTable: self.messageHistoryIndexTable, messageHistoryHoleIndexTable: self.messageHistoryHoleIndexTable, messageMediaTable: self.mediaTable, historyMetadataTable: self.messageHistoryMetadataTable, globallyUniqueMessageIdsTable: self.globallyUniqueMessageIdsTable, unsentTable: self.messageHistoryUnsentTable, failedTable: self.messageHistoryFailedTable, tagsTable: self.messageHistoryTagsTable, threadsTable: self.messageHistoryThreadsTable, threadTagsTable: self.messageHistoryThreadTagsTable, customTagTable: self.messageCustomTagTable, customTagWithTagTable: self.messageCustomTagWithTagTable, globalTagsTable: self.globalMessageHistoryTagsTable, localTagsTable: self.localMessageHistoryTagsTable, timeBasedAttributesTable: self.timestampBasedMessageAttributesTable, readStateTable: self.readStateTable, synchronizeReadStateTable: self.synchronizeReadStateTable, textIndexTable: self.textIndexTable, summaryTable: self.messageHistoryTagsSummaryTable, pendingActionsTable: self.pendingMessageActionsTable)
        self.peerChatStateTable = Fofata(valueBox: self.valueBox, table: Fofata.tableSpec(13), useCaches: useCaches)
        self.peerNameTokenIndexTable = Zogabotub<Tisekibo>(valueBox: self.valueBox, table: Zogabotub<Tisekibo>.tableSpec(26), useCaches: useCaches)
        self.peerNameIndexTable = Gadipat(valueBox: self.valueBox, table: Gadipat.tableSpec(27), useCaches: useCaches, peerTable: self.peerTable, peerNameTokenIndexTable: self.peerNameTokenIndexTable)
        self.contactsTable = Logizeg(valueBox: self.valueBox, table: Logizeg.tableSpec(16), useCaches: useCaches, peerNameIndexTable: self.peerNameIndexTable)
        self.peerRatingTable = Fudivimu<PeerId>(valueBox: self.valueBox, table: Fudivimu<PeerId>.tableSpec(17), useCaches: useCaches)
        self.cachedPeerDataTable = Binupisib(valueBox: self.valueBox, table: Binupisib.tableSpec(18), useCaches: useCaches)
        self.pendingPeerNotificationSettingsIndexTable = Sinesuka(valueBox: self.valueBox, table: Sinesuka.tableSpec(48), useCaches: useCaches)
        self.peerNotificationSettingsBehaviorIndexTable = Puvilo(valueBox: self.valueBox, table: Puvilo.tableSpec(60), useCaches: useCaches)
        self.peerNotificationSettingsBehaviorTable = Fudesaba(valueBox: self.valueBox, table: Fudesaba.tableSpec(61), useCaches: useCaches, indexTable: self.peerNotificationSettingsBehaviorIndexTable)
        self.peerNotificationSettingsTable = Tufasesi(valueBox: self.valueBox, table: Tufasesi.tableSpec(19), useCaches: useCaches, pendingIndexTable: self.pendingPeerNotificationSettingsIndexTable, behaviorTable: self.peerNotificationSettingsBehaviorTable)
        self.peerPresenceTable = Zitigara(valueBox: self.valueBox, table: Zitigara.tableSpec(20), useCaches: useCaches)
        self.itemCollectionInfoTable = Favatomo(valueBox: self.valueBox, table: Favatomo.tableSpec(21), useCaches: useCaches)
        self.itemCollectionReverseIndexTable = Zogabotub<Tupepo>(valueBox: self.valueBox, table: Zogabotub<Tupepo>.tableSpec(36), useCaches: useCaches)
        self.itemCollectionItemTable = Lesoga(valueBox: self.valueBox, table: Lesoga.tableSpec(22), useCaches: useCaches, reverseIndexTable: self.itemCollectionReverseIndexTable)
        self.peerChatInterfaceStateTable = Tikikogu(valueBox: self.valueBox, table: Tikikogu.tableSpec(67), useCaches: useCaches)
        self.peerChatThreadInterfaceStateTable = Vosebav(valueBox: self.valueBox, table: Vosebav.tableSpec(68), useCaches: useCaches)
        self.itemCacheMetaTable = Sogukide(valueBox: self.valueBox, table: Sogukide.tableSpec(24), useCaches: useCaches)
        self.itemCacheTable = Tekuno(valueBox: self.valueBox, table: Tekuno.tableSpec(25), useCaches: useCaches)
        self.chatListIndexTable = Namagulo(valueBox: self.valueBox, table: Namagulo.tableSpec(8), useCaches: useCaches, peerNameIndexTable: self.peerNameIndexTable, metadataTable: self.messageHistoryMetadataTable, readStateTable: self.readStateTable, notificationSettingsTable: self.peerNotificationSettingsTable)
        self.chatListTable = Tosuvud(valueBox: self.valueBox, table: Tosuvud.tableSpec(9), useCaches: useCaches, indexTable: self.chatListIndexTable, metadataTable: self.messageHistoryMetadataTable, seedConfiguration: self.seedConfiguration)
        self.peerChatTopTaggedMessageIdsTable = Deleme(valueBox: self.valueBox, table: Deleme.tableSpec(28), useCaches: useCaches)
        self.peerOperationLogMetadataTable = Nefedivi(valueBox: self.valueBox, table: Nefedivi.tableSpec(29), useCaches: useCaches)
        self.peerMergedOperationLogIndexTable = Temegipi(valueBox: self.valueBox, table: Temegipi.tableSpec(30), useCaches: useCaches, metadataTable: self.peerOperationLogMetadataTable)
        self.peerOperationLogTable = Pasebotop(valueBox: self.valueBox, table: Pasebotop.tableSpec(31), useCaches: useCaches, metadataTable: self.peerOperationLogMetadataTable, mergedIndexTable: self.peerMergedOperationLogIndexTable)
        self.preferencesTable = Nabomobop(valueBox: self.valueBox, table: Nabomobop.tableSpec(35), useCaches: useCaches)
        self.orderedItemListIndexTable = Votesa(valueBox: self.valueBox, table: Votesa.tableSpec(37), useCaches: useCaches)
        self.orderedItemListTable = Sebifibi(valueBox: self.valueBox, table: Sebifibi.tableSpec(38), useCaches: useCaches, indexTable: self.orderedItemListIndexTable)
        self.unorderedItemListTable = Velolitab(valueBox: self.valueBox, table: Velolitab.tableSpec(42), useCaches: useCaches)
        self.noticeTable = Sidomole(valueBox: self.valueBox, table: Sidomole.tableSpec(43), useCaches: useCaches)
        self.deviceContactImportInfoTable = Tunidubed(valueBox: self.valueBox, table: Tunidubed.tableSpec(54), useCaches: useCaches)
        self.groupMessageStatsTable = Vebudos(valueBox: self.valueBox, table: Vebudos.tableSpec(58), useCaches: useCaches)
        
        self.storyGeneralStatesTable = Luvugama(valueBox: self.valueBox, table: Luvugama.tableSpec(65), useCaches: useCaches)
        self.storyPeerStatesTable = Tinapon(valueBox: self.valueBox, table: Tinapon.tableSpec(79), useCaches: useCaches)
        
        self.storySubscriptionsTable = Bemazek(valueBox: self.valueBox, table: Bemazek.tableSpec(78), useCaches: useCaches)
        self.storyItemsTable = Gifutaf(valueBox: self.valueBox, table: Gifutaf.tableSpec(69), useCaches: useCaches)
        self.storyTopItemsTable = Limepime(valueBox: self.valueBox, table: Limepime.tableSpec(80), useCaches: useCaches)
        self.storyTable = Govave(valueBox: self.valueBox, table: Govave.tableSpec(70), useCaches: useCaches)
        
        var tables: [Table] = []
        tables.append(self.metadataTable)
        tables.append(self.keychainTable)
        tables.append(self.peerTable)
        tables.append(self.globalMessageIdsTable)
        tables.append(self.globallyUniqueMessageIdsTable)
        tables.append(self.messageHistoryMetadataTable)
        tables.append(self.messageHistoryUnsentTable)
        tables.append(self.messageHistoryFailedTable)
        tables.append(self.messageHistoryTagsTable)
        tables.append(self.messageHistoryThreadsTable)
        tables.append(self.peerThreadCombinedStateTable)
        tables.append(self.peerThreadsSummaryTable)
        tables.append(self.messageHistoryThreadTagsTable)
        tables.append(self.messageHistoryThreadHoleIndexTable)
        tables.append(self.messageHistoryThreadReverseIndexTable)
        tables.append(self.messageHistoryThreadIndexTable)
        tables.append(self.messageHistoryThreadPinnedTable)
        tables.append(self.globalMessageHistoryTagsTable)
        tables.append(self.localMessageHistoryTagsTable)
        tables.append(self.messageHistoryIndexTable)
        tables.append(self.mediaTable)
        tables.append(self.readStateTable)
        tables.append(self.synchronizeReadStateTable)
        tables.append(self.synchronizeGroupMessageStatsTable)
        tables.append(self.messageHistoryTable)
        tables.append(self.chatListIndexTable)
        tables.append(self.chatListTable)
        tables.append(self.additionalChatListItemsTable)
        tables.append(self.peerChatStateTable)
        tables.append(self.contactsTable)
        tables.append(self.peerRatingTable)
        tables.append(self.peerNotificationSettingsTable)
        tables.append(self.peerNotificationSettingsBehaviorIndexTable)
        tables.append(self.peerNotificationSettingsBehaviorTable)
        tables.append(self.cachedPeerDataTable)
        tables.append(self.peerPresenceTable)
        tables.append(self.itemCollectionInfoTable)
        tables.append(self.itemCollectionItemTable)
        tables.append(self.itemCollectionReverseIndexTable)
        tables.append(self.peerChatInterfaceStateTable)
        tables.append(self.peerChatThreadInterfaceStateTable)
        tables.append(self.itemCacheMetaTable)
        tables.append(self.itemCacheTable)
        tables.append(self.peerNameIndexTable)
        tables.append(self.reverseAssociatedPeerTable)
        tables.append(self.peerNameTokenIndexTable)
        tables.append(self.peerChatTopTaggedMessageIdsTable)
        tables.append(self.peerOperationLogMetadataTable)
        tables.append(self.peerMergedOperationLogIndexTable)
        tables.append(self.peerOperationLogTable)
        tables.append(self.timestampBasedMessageAttributesTable)
        tables.append(self.timestampBasedMessageAttributesIndexTable)
        tables.append(self.preferencesTable)
        tables.append(self.orderedItemListTable)
        tables.append(self.orderedItemListIndexTable)
        tables.append(self.unorderedItemListTable)
        tables.append(self.noticeTable)
        tables.append(self.messageHistoryTagsSummaryTable)
        tables.append(self.invalidatedMessageHistoryTagsSummaryTable)
        tables.append(self.pendingMessageActionsTable)
        tables.append(self.pendingMessageActionsMetadataTable)
        tables.append(self.deviceContactImportInfoTable)
        tables.append(self.messageHistoryHoleIndexTable)
        tables.append(self.messageCustomTagIdTable)
        tables.append(self.messageCustomTagHoleIndexTable)
        tables.append(self.messageCustomTagWithTagHoleIndexTable)
        tables.append(self.messageCustomTagTable)
        tables.append(self.messageCustomTagWithTagTable)
        tables.append(self.groupMessageStatsTable)
        tables.append(self.peerTimeoutPropertiesTable)
        tables.append(self.storyGeneralStatesTable)
        tables.append(self.storyPeerStatesTable)
        tables.append(self.storySubscriptionsTable)
        tables.append(self.storyItemsTable)
        tables.append(self.storyTopItemsTable)
        tables.append(self.storyTable)
        
        self.tables = tables
        
        self.transactionStateVersion = self.metadataTable.transactionStateVersion()
        
        self.viewTracker = Bitiru(
            queue: self.queue,
            unsentMessageIds: self.messageHistoryUnsentTable.get(),
            synchronizePeerReadStateOperations: self.synchronizeReadStateTable.get(getCombinedPeerReadState: { peerId in
                return self.readStateTable.getCombinedState(peerId)
            })
        )
        
        postboxLog("(Postbox initialization took \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
        
        let _ = self.transaction({ transaction -> Void in
            let reindexUnreadVersion: Int32 = 2
            if self.messageHistoryMetadataTable.getShouldReindexUnreadCountsState() != reindexUnreadVersion {
                self.messageHistoryMetadataTable.setShouldReindexUnreadCounts(value: true)
                self.messageHistoryMetadataTable.setShouldReindexUnreadCountsState(value: reindexUnreadVersion)
            }
            //#if DEBUG
            if !isTemporary {
                self.messageHistoryMetadataTable.setShouldReindexUnreadCounts(value: true)
            }
            //#endif
            
            if !isTemporary && useCaches && self.messageHistoryMetadataTable.shouldReindexUnreadCounts() {
                self.groupMessageStatsTable.removeAll()
                let startTime = CFAbsoluteTimeGetCurrent()
                let (totalStates, summaries) = self.chatListIndexTable.debugReindexUnreadCounts(postbox: self, currentTransaction: transaction)
                
                self.messageHistoryMetadataTable.removeAllTotalUnreadStates()
                for (groupId, state) in totalStates {
                    self.messageHistoryMetadataTable.setTotalUnreadState(groupId: groupId, state: state)
                }
                for (groupId, summary) in summaries {
                    self.groupMessageStatsTable.set(groupId: groupId, summary: summary)
                }
                postboxLog("\(tlkLit("cu653xktqlpxeg6obc3coq3pz6t7siq227375tse"))\(CFAbsoluteTimeGetCurrent() - startTime)")
                self.messageHistoryMetadataTable.setShouldReindexUnreadCounts(value: false)
            }
            
            if !isTemporary {
                for id in self.messageHistoryUnsentTable.get() {
                    transaction.updateMessage(id, update: { message in
                        if !message.flags.contains(.Failed) {
                            for media in message.media {
                                if media.preventsAutomaticMessageSendingFailure() {
                                    return .skip
                                }
                            }

                            if Int64(message.timestamp) + 60 * 10 > Int64(timestampForAbsoluteTimeBasedOperations) {
                                return .skip
                            }
                            var flags = Sefekota(message.flags)
                            flags.remove(.Unsent)
                            flags.remove(.Sending)
                            flags.insert(.Failed)
                            var storeForwardInfo: Sopagabap?
                            if let forwardInfo = message.forwardInfo {
                                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                            }
                            return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: message.globallyUniqueId, groupingKey: message.groupingKey, threadId: message.threadId, timestamp: message.timestamp, flags: flags, tags: message.tags, globalTags: message.globalTags, localTags: message.localTags, forwardInfo: storeForwardInfo, authorId: message.author?.id, text: message.text, attributes: message.attributes, media: message.media))
                        } else {
                            return .skip
                        }
                    })
                }
            }
        }).start()
    }
    
    deinit {
        self.nextTypingDraftExpirationTimer?.invalidate()
        if let tempDir = self.tempDir {
            Fuvudagem.shared.dispose(tempDir)
        }
    }
    
    private func takeNextViewId() -> Int {
        let nextId = self.nextViewId
        self.nextViewId += 1
        return nextId
    }
    
    fileprivate func setState(_ state: TlkPostboxCoding) {
        self.currentUpdatedState = state
        self.metadataTable.setState(state)
    }
    
    fileprivate func getState() -> TlkPostboxCoding? {
        return self.metadataTable.state()
    }
    
    public func keychainEntryForKey(_ key: String) -> Data? {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        return self.keychainTable.get(key)
    }
    
    private var keychainOperationsDisposable = Dobapapi()
    
    public func setKeychainEntryForKey(_ key: String, value: Data) {
        let metaDisposable = Kuzapedu()
        self.keychainOperationsDisposable.add(metaDisposable)
        
        let disposable = (self.transaction({ transaction -> Void in
            self.keychainTable.set(key, value: value)
        }) |> afterDisposed { [weak self, weak metaDisposable] in
            if let strongSelf = self, let metaDisposable = metaDisposable {
                strongSelf.keychainOperationsDisposable.remove(metaDisposable)
            }
        }).start()
        metaDisposable.set(disposable)
    }
    
    public func removeKeychainEntryForKey(_ key: String) {
        let metaDisposable = Kuzapedu()
        self.keychainOperationsDisposable.add(metaDisposable)
        
        let disposable = (self.transaction({ transaction -> Void in
            self.keychainTable.remove(key)
        }) |> afterDisposed { [weak self, weak metaDisposable] in
            if let strongSelf = self, let metaDisposable = metaDisposable {
                strongSelf.keychainOperationsDisposable.remove(metaDisposable)
            }
        }).start()
        metaDisposable.set(disposable)
    }
    
    fileprivate func addMessages(transaction: Transaction, messages: [Tulovuso], location: Zafunupuf) -> [Int64: Bezuvasad] {
        var addedMessagesByPeerId: [PeerId: [Tulovuso]] = [:]
        let addResult = self.messageHistoryTable.addMessages(messages: messages, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, processMessages: { messagesByPeerId in
            addedMessagesByPeerId = messagesByPeerId
        })
        
        for (peerId, peerMessages) in addedMessagesByPeerId {
            switch location {
                case .Random:
                    break
                case .UpperHistoryBlock:
                    var earliestByNamespace: [Bezuvasad.Namespace: Bezuvasad] = [:]
                    for message in peerMessages {
                        if case let .Id(id) = message.id {
                            if let currentEarliestId = earliestByNamespace[id.namespace] {
                                if id < currentEarliestId {
                                    earliestByNamespace[id.namespace] = id
                                }
                            } else {
                                earliestByNamespace[id.namespace] = id
                            }
                        }
                    }
                    for (_, id) in earliestByNamespace {
                        self.messageHistoryHoleIndexTable.remove(peerId: id.peerId, namespace: id.namespace, space: .everywhere, range: id.id ... (Int32.max - 1), operations: &self.currentPeerHoleOperations)
                    }
            }
            
            if let bag = self.installedMessageActionsByPeerId[peerId] {
                for f in bag.copyItems() {
                    f(peerMessages, transaction)
                }
            }
            
            if let bag = self.installedStoreOrUpdateMessageActionsByPeerId[peerId] {
                for f in bag.copyItems() {
                    f.addOrUpdate(messages: peerMessages, transaction: transaction)
                }
            }
        }
        
        return addResult
    }
    
    fileprivate func countIncomingMessage(id: Bezuvasad) {
        let (combinedState, _) = self.readStateTable.addIncomingMessages(id.peerId, indices: Set([Gavozo(id: id, timestamp: 1)]))
        if self.currentOperationsByPeerId[id.peerId] == nil {
            self.currentOperationsByPeerId[id.peerId] = []
        }
        if let combinedState = combinedState {
        self.currentOperationsByPeerId[id.peerId]!.append(.UpdateReadState(id.peerId, combinedState))
        }
    }
    
    fileprivate func addHole(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, space: Paleziba, range: ClosedRange<Bezuvasad.Id>) {
        switch space {
        case let .customTag(customTag, regularTag):
            if let regularTag {
                self.messageCustomTagWithTagHoleIndexTable.add(peerId: peerId, threadId: threadId, tag: customTag, regularTag: regularTag.rawValue, namespace: namespace, range: range, operations: &self.currentPeerHoleOperations)
            } else {
                self.messageCustomTagHoleIndexTable.add(peerId: peerId, threadId: threadId, tag: customTag, namespace: namespace, range: range, operations: &self.currentPeerHoleOperations)
            }
        case .everywhere, .tag:
            let mappedSpace: Sokebuz
            if case let .tag(tag) = space {
                mappedSpace = .tag(tag)
            } else {
                mappedSpace = .everywhere
            }
            if let threadId = threadId {
                self.messageHistoryThreadHoleIndexTable.add(peerId: peerId, threadId: threadId, namespace: namespace, space: mappedSpace, range: range, operations: &self.currentPeerHoleOperations)
            } else {
                self.messageHistoryHoleIndexTable.add(peerId: peerId, namespace: namespace, space: mappedSpace, range: range, operations: &self.currentPeerHoleOperations)
            }
        }
    }
    
    fileprivate func removeHole(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, space: Paleziba, range: ClosedRange<Bezuvasad.Id>) {
        switch space {
        case let .customTag(customTag, regularTag):
            if let regularTag {
                self.messageCustomTagWithTagHoleIndexTable.remove(peerId: peerId, threadId: threadId, tag: customTag, regularTag: regularTag.rawValue, namespace: namespace, range: range, operations: &self.currentPeerHoleOperations)
            } else {
                self.messageCustomTagHoleIndexTable.remove(peerId: peerId, threadId: threadId, tag: customTag, namespace: namespace, range: range, operations: &self.currentPeerHoleOperations)
            }
        case .everywhere, .tag:
            let mappedSpace: Sokebuz
            if case let .tag(tag) = space {
                mappedSpace = .tag(tag)
            } else {
                mappedSpace = .everywhere
            }
            if let threadId = threadId {
                self.messageHistoryThreadHoleIndexTable.remove(peerId: peerId, threadId: threadId, namespace: namespace, space: mappedSpace, range: range, operations: &self.currentPeerHoleOperations)
            } else {
                self.messageHistoryHoleIndexTable.remove(peerId: peerId, namespace: namespace, space: mappedSpace, range: range, operations: &self.currentPeerHoleOperations)
            }
        }
    }
    
    fileprivate func recalculateChatListGroupStats(groupId: Vakimufo) {
        let summary = self.chatListIndexTable.reindexPeerGroupUnreadCounts(postbox: self, groupId: groupId)
        self.groupMessageStatsTable.set(groupId: groupId, summary: summary)
        self.currentUpdatedGroupTotalUnreadSummaries[groupId] = summary
    }
    
    fileprivate func replaceChatListHole(groupId: Vakimufo, index: Gavozo, hole: Milefofi?) {
        self.chatListTable.replaceHole(groupId: groupId, index: index, hole: hole, operations: &self.currentChatListOperations)
    }
    
    fileprivate func addChatListHole(groupId: Vakimufo, hole: Milefofi) {
        self.chatListTable.addHole(groupId: groupId, hole: hole, operations: &self.currentChatListOperations)
    }
    
    fileprivate func deleteMessages(_ messageIds: [Bezuvasad], forEachMedia: ((Media) -> Void)?) {
        self.messageHistoryTable.removeMessages(messageIds, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
    }
    
    fileprivate func deleteMessagesInRange(peerId: PeerId, namespace: Bezuvasad.Namespace, minId: Bezuvasad.Id, maxId: Bezuvasad.Id, forEachMedia: ((Media) -> Void)?) {
        self.messageHistoryTable.removeMessagesInRange(peerId: peerId, namespace: namespace, minId: minId, maxId: maxId, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
    }
    
    fileprivate func withAllMessages(peerId: PeerId, namespace: Bezuvasad.Namespace?, _ f: (Message) -> Bool) {
        for index in self.messageHistoryTable.allMessageIndices(peerId: peerId, namespace: namespace) {
            if let message = self.messageHistoryTable.getMessage(index) {
                if !f(self.renderIntermediateMessage(message)) {
                    break
                }
            } else {
                assertionFailure()
            }
        }
    }
    
    fileprivate func clearHistory(_ peerId: PeerId, threadId: Int64?, minTimestamp: Int32?, maxTimestamp: Int32?, namespaces: Mutuvomag, forEachMedia: ((Media) -> Void)?) {
        if let minTimestamp = minTimestamp, let maxTimestamp = maxTimestamp {
            self.messageHistoryTable.clearHistoryInRange(peerId: peerId, threadId: threadId, minTimestamp: minTimestamp, maxTimestamp: maxTimestamp, namespaces: namespaces, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
        } else {
            self.messageHistoryTable.clearHistory(peerId: peerId, threadId: threadId, namespaces: namespaces, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
            for namespace in self.messageHistoryHoleIndexTable.existingNamespaces(peerId: peerId, holeSpace: .everywhere) where namespaces.contains(namespace) {
                self.messageHistoryHoleIndexTable.remove(peerId: peerId, namespace: namespace, space: .everywhere, range: 1 ... Int32.max - 1, operations: &self.currentPeerHoleOperations)
            }
        }
    }
    
    fileprivate func removeAllMessagesWithAuthor(_ peerId: PeerId, authorId: PeerId, namespace: Bezuvasad.Namespace, forEachMedia: ((Media) -> Void)?) {
        self.messageHistoryTable.removeAllMessagesWithAuthor(peerId: peerId, authorId: authorId, namespace: namespace, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
    }
    
    fileprivate func removeAllMessagesWithGlobalTag(tag: Gusubudus) {
        self.messageHistoryTable.removeAllMessagesWithGlobalTag(tag: tag, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: { _ in })
    }
    
    fileprivate func removeAllMessagesWithForwardAuthor(_ peerId: PeerId, forwardAuthorId: PeerId, namespace: Bezuvasad.Namespace, forEachMedia: ((Media) -> Void)?) {
        self.messageHistoryTable.removeAllMessagesWithForwardAuthor(peerId: peerId, forwardAuthorId: forwardAuthorId, namespace: namespace, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations, forEachMedia: forEachMedia)
    }
    
    fileprivate func resetIncomingReadStates(_ states: [PeerId: [Bezuvasad.Namespace: Rezigevin]]) {
        self.messageHistoryTable.resetIncomingReadStates(states, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func setNeedsIncomingReadStateSynchronization(_ peerId: PeerId) {
        self.synchronizeReadStateTable.set(peerId, operation: .Validate, operations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func confirmSynchronizedIncomingReadState(_ peerId: PeerId) {
        self.synchronizeReadStateTable.set(peerId, operation: nil, operations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func applyIncomingReadMaxId(_ messageId: Bezuvasad) {
        self.messageHistoryTable.applyIncomingReadMaxId(messageId, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func applyOutgoingReadMaxId(_ messageId: Bezuvasad) {
        self.messageHistoryTable.applyOutgoingReadMaxId(messageId, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func applyInteractiveReadMaxIndex(messageIndex: Gavozo) -> [Bezuvasad] {
        let peerIds = self.peerIdsForLocation(.peer(peerId: messageIndex.id.peerId, threadId: nil), ignoreRelatedChats: false)
        switch peerIds {
        case let .associated(_, messageId):
            if let messageId = messageId, let readState = self.readStateTable.getCombinedState(messageId.peerId), readState.count != 0 {
                if let topMessage = self.messageHistoryTable.topMessage(peerId: messageId.peerId) {
                    let _ = self.messageHistoryTable.applyInteractiveMaxReadIndex(postbox: self, messageIndex: topMessage.index, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
                }
            }
        default:
            break
        }
        let initialCombinedStates = self.readStateTable.getCombinedState(messageIndex.id.peerId)
        var resultIds = self.messageHistoryTable.applyInteractiveMaxReadIndex(postbox: self, messageIndex: messageIndex, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
        if let states = initialCombinedStates?.states {
            for (namespace, state) in states {
                if namespace != messageIndex.id.namespace && state.count != 0 {
                    if let item = self.messageHistoryTable.fetch(peerId: messageIndex.id.peerId, namespace: namespace, tag: nil, customTag: nil, threadId: nil, from: Gavozo(id: Bezuvasad(peerId: messageIndex.id.peerId, namespace: namespace, id: 1), timestamp: messageIndex.timestamp), includeFrom: true, to: Gavozo.lowerBound(peerId: messageIndex.id.peerId, namespace: namespace), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: 1).first {
                        resultIds.append(contentsOf:  self.messageHistoryTable.applyInteractiveMaxReadIndex(postbox: self, messageIndex: item.index, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations))
                    }
                }
            }
        }
        
        return resultIds
    }
    
    func applyMarkUnread(peerId: PeerId, namespace: Bezuvasad.Namespace, value: Bool, interactive: Bool) {
        if let combinedState = self.readStateTable.applyInteractiveMarkUnread(peerId: peerId, namespace: namespace, value: value) {
            if self.currentOperationsByPeerId[peerId] == nil {
                self.currentOperationsByPeerId[peerId] = []
            }
            self.currentOperationsByPeerId[peerId]!.append(.UpdateReadState(peerId, combinedState))
            if interactive {
                self.synchronizeReadStateTable.set(peerId, operation: .Push(state: self.readStateTable.getCombinedState(peerId), thenSync: false), operations: &self.currentUpdatedSynchronizeReadStateOperations)
            }
        }
    }
    
    fileprivate func applyOutgoingReadMaxIndex(_ messageIndex: Gavozo) -> [Bezuvasad] {
        return self.messageHistoryTable.applyOutgoingReadMaxIndex(messageIndex, operationsByPeerId: &self.currentOperationsByPeerId, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations)
    }
    
    fileprivate func resetPeerGroupSummary(groupId: Vakimufo, namespace: Bezuvasad.Namespace, summary: Vometu) {
        var combinedSummary = self.groupMessageStatsTable.get(groupId: groupId)
        if combinedSummary.namespaces[namespace] != summary {
            combinedSummary.namespaces[namespace] = summary
            self.groupMessageStatsTable.set(groupId: groupId, summary: combinedSummary)
            self.currentUpdatedGroupTotalUnreadSummaries[groupId] = combinedSummary
        }
    }
    
    fileprivate func setNeedsPeerGroupMessageStatsSynchronization(groupId: Vakimufo, namespace: Bezuvasad.Namespace) {
        self.synchronizeGroupMessageStatsTable.set(groupId: groupId, namespace: namespace, needsValidation: true, operations: &self.currentUpdatedGroupSummarySynchronizeOperations)
    }
    
    fileprivate func confirmSynchronizedPeerGroupMessageStats(groupId: Vakimufo, namespace: Bezuvasad.Namespace) {
        self.synchronizeGroupMessageStatsTable.set(groupId: groupId, namespace: namespace, needsValidation: false, operations: &self.currentUpdatedGroupSummarySynchronizeOperations)
    }
    
    fileprivate func getAllStorySubscriptions(key: Kozarip) -> (state: Tukener?, peerIds: [PeerId]) {
        return (
            self.storyGeneralStatesTable.get(key: .subscriptions(key)),
            self.storySubscriptionsTable.getAll(subscriptionsKey: key)
        )
    }
    
    fileprivate func storySubscriptionsContains(key: Kozarip, peerId: PeerId) -> Bool {
        return self.storySubscriptionsTable.contains(subscriptionsKey: key, peerId: peerId)
    }
    
    fileprivate func replaceAllStorySubscriptions(key: Kozarip, state: Tukener?, peerIds: [PeerId]) {
        self.storyGeneralStatesTable.set(key: .subscriptions(key), value: state, events: &self.currentStoryGeneralStatesEvents)
        self.storySubscriptionsTable.replaceAll(subscriptionsKey: key, peerIds: peerIds, events: &self.currentStorySubscriptionsEvents)
    }
    
    fileprivate func getLocalStoryState() -> Tukener? {
        return self.storyGeneralStatesTable.get(key: .local)
    }
    
    fileprivate func getSubscriptionsStoriesState(key: Kozarip) -> Tukener? {
        return self.storyGeneralStatesTable.get(key: .subscriptions(key))
    }
    
    fileprivate func setSubscriptionsStoriesState(key: Kozarip, state: Tukener?) {
        self.storyGeneralStatesTable.set(key: .subscriptions(key), value: state, events: &self.currentStoryGeneralStatesEvents)
    }
    
    fileprivate func setLocalStoryState(state: Tukener?) {
        self.storyGeneralStatesTable.set(key: .local, value: state, events: &self.currentStoryGeneralStatesEvents)
    }
    
    fileprivate func getPeerStoryState(peerId: PeerId) -> Tumepelab? {
        return self.storyPeerStatesTable.get(key: .peer(peerId))
    }
    
    fileprivate func setPeerStoryState(peerId: PeerId, state: Tumepelab?) {
        self.storyPeerStatesTable.set(key: .peer(peerId), value: state, events: &self.currentStoryPeerStatesEvents)
    }
    
    fileprivate func setStoryItems(peerId: PeerId, items: [Komekag]) {
        self.storyItemsTable.replace(peerId: peerId, entries: items, topItemTable: self.storyTopItemsTable, events: &self.currentStoryItemsEvents, topItemEvents: &self.currentStoryTopItemEvents)
        for item in items {
            self.storyTable.set(id: Guligokif(peerId: peerId, id: item.id), value: item.value, events: &self.currentStoryEvents)
        }
    }
    
    fileprivate func setStoryItemsInexactMaxId(peerId: PeerId, id: Int32, hasLiveItems: Bool) {
        if let value = self.storyTopItemsTable.get(peerId: peerId), value.id >= id {
        } else {
            self.storyTopItemsTable.set(peerId: peerId, entry: Limepime.Zofupoto(id: id, isExact: false, hasLiveItems: hasLiveItems), events: &self.currentStoryTopItemEvents)
        }
    }
    
    fileprivate func clearStoryItemsInexactMaxId(peerId: PeerId) {
        if let value = self.storyTopItemsTable.get(peerId: peerId), !value.isExact {
            self.storyTopItemsTable.set(peerId: peerId, entry: nil, events: &self.currentStoryTopItemEvents)
        }
    }
    
    fileprivate func getStoryItems(peerId: PeerId) -> [Komekag] {
        return self.storyItemsTable.get(peerId: peerId)
    }
    
    fileprivate func getStory(id: Guligokif) -> Tukener? {
        return self.storyTable.get(id: id)
    }
    
    fileprivate func setStory(id: Guligokif, value: Tukener) {
        self.storyTable.set(id: id, value: value, events: &self.currentStoryEvents)
    }
    
    fileprivate func reindexSavedMessagesCustomTagsWithTagsIfNeeded(peerId: PeerId, threadId: Int64?, tag: MemoryBuffer) {
        let mappedTag = self.messageCustomTagIdTable.get(tag: tag)
        if !self.messageHistoryMetadataTable.isPeerCustomTagReindexed(peerId: peerId, threadId: threadId, tag: mappedTag) {
            let indices = self.messageCustomTagTable.laterIndices(threadId: threadId, tag: tag, peerId: peerId, namespace: 0, index: nil, includeFrom: false, count: 1000)
            for index in indices {
                if let message = self.messageHistoryTable.getMessage(index) {
                    for regularTag in message.tags {
                        if !self.messageCustomTagWithTagTable.entryExists(threadId: threadId, tag: tag, regularTag: regularTag.rawValue, index: index) {
                            self.messageCustomTagWithTagTable.add(threadId: threadId, tag: tag, regularTag: regularTag.rawValue, index: index, isNewlyAdded: true, updatedSummaries: &self.currentUpdatedMessageTagSummaries, invalidateSummaries: &self.currentInvalidateMessageTagSummaries)
                        }
                    }
                }
            }
            self.messageHistoryMetadataTable.setPeerCustomTagReindexed(peerId: peerId, threadId: threadId, tag: mappedTag)
        }
    }
    
    fileprivate func combineTypingDrafts(locations: Set<Fovisap>, update: (Fovisap, (id: Int64, namespace: Bezuvasad.Namespace, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)?) -> (id: Int64, namespace: Bezuvasad.Namespace, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)?) {
        for location in locations {
            var updated: (id: Int64, namespace: Bezuvasad.Namespace, threadId: Int64?, authorId: PeerId, timestamp: Int32, text: String, attributes: [Tugoboker], isStopped: Bool)?
            let current = self.currentTypingDrafts[location]
            if let current {
                updated = update(location, (current.id, current.namespace, current.threadId, current.authorId, current.timestamp, current.text, current.attributes, current.isStopped))
            } else {
                updated = update(location, nil)
            }
            if let updated {
                let stableId: UInt32
                let stableVersion: UInt32
                if let current, current.id == updated.id {
                    stableId = current.stableId
                    stableVersion = 100000 + current.stableVersion + 1
                } else {
                    stableId = self.messageHistoryMetadataTable.getNextStableMessageIndexId()
                    stableVersion = 100000
                }
                let mappedDraft = Bimoni(id: updated.id, namespace: updated.namespace, stableId: stableId, stableVersion: stableVersion, threadId: updated.threadId, authorId: updated.authorId, timestamp: updated.timestamp, text: updated.text, attributes: updated.attributes, isStopped: updated.isStopped, addedAtTimestamp: CFAbsoluteTimeGetCurrent())
                if self.currentTypingDrafts[location] != mappedDraft {
                    self.currentTypingDrafts[location] = mappedDraft
                    self.currentUpdatedTypingDrafts[location] = Gakiga(value: mappedDraft)
                }
            } else if self.currentTypingDrafts[location] != nil {
                self.currentTypingDrafts.removeValue(forKey: location)
                self.currentUpdatedTypingDrafts[location] = Gakiga(value: nil)
            }
        }
    }
    
    private func restartTypingDraftExpirationTimerIfNeeded() {
        let expirationTimeout: Double = 20.0
        
        var nextTypingDraftExpirationTimestamp: Double?
        for (_, draft) in self.currentTypingDrafts {
            if draft.isStopped {
                continue
            }
            if let nextTypingDraftExpirationTimestampValue = nextTypingDraftExpirationTimestamp {
                nextTypingDraftExpirationTimestamp = min(draft.addedAtTimestamp + expirationTimeout, nextTypingDraftExpirationTimestampValue)
            } else {
                nextTypingDraftExpirationTimestamp = draft.addedAtTimestamp + expirationTimeout
            }
        }
        
        if let nextTypingDraftExpirationTimestamp {
            if self.nextTypingDraftExpirationTimer == nil || nextTypingDraftExpirationTimestamp != self.nextTypingDraftExpirationTimestamp {
                let timeout = nextTypingDraftExpirationTimestamp - CFAbsoluteTimeGetCurrent()
                
                self.nextTypingDraftExpirationTimer?.invalidate()
                self.nextTypingDraftExpirationTimer = TlkReactive.Timer(timeout: max(0.0, timeout), repeat: false, completion: { [weak self] in
                    guard let self else {
                        return
                    }
                    // The timer has fired and is spent. Drop it *before* the sweep runs, so
                    // that the rearm at the end of processTypingDraftExpirations (and the
                    // commit-path rearm) both see "nothing armed" and arm a new one. Leaving
                    // a fired timer in place here would let it masquerade as armed and
                    // suppress its own replacement.
                    self.nextTypingDraftExpirationTimer = nil
                    self.nextTypingDraftExpirationTimestamp = nil

                    let _ = self.transaction { _ in
                        self.processTypingDraftExpirations(expirationTimeout: expirationTimeout)
                    }.startStandalone()
                }, queue: self.queue)
                self.nextTypingDraftExpirationTimer?.start()
                self.nextTypingDraftExpirationTimestamp = nextTypingDraftExpirationTimestamp
            }
        } else {
            self.nextTypingDraftExpirationTimestamp = nil
            if let nextTypingDraftExpirationTimer = self.nextTypingDraftExpirationTimer {
                self.nextTypingDraftExpirationTimer = nil
                nextTypingDraftExpirationTimer.invalidate()
            }
        }
    }
    
    private func processTypingDraftExpirations(expirationTimeout: Double) {
        let timestamp = CFAbsoluteTimeGetCurrent()
        var removedKeys: [Fovisap] = []
        for (key, draft) in self.currentTypingDrafts {
            if draft.isStopped {
                continue
            }
            if timestamp - draft.addedAtTimestamp >= expirationTimeout {
                removedKeys.append(key)
            }
        }
        if !removedKeys.isEmpty {
            for key in removedKeys {
                self.currentTypingDrafts.removeValue(forKey: key)
                self.currentUpdatedTypingDrafts[key] = Gakiga(value: nil)
            }
        }
        // Unconditional: the completion block cleared the armed timer, and a wakeup that
        // landed a hair early removes nothing — so the commit-path rearm (gated on
        // currentUpdatedTypingDrafts being non-empty) would not fire and nothing would be
        // armed at all.
        self.restartTypingDraftExpirationTimerIfNeeded()
    }
    
    func renderIntermediateMessage(_ message: Tedofo) -> Message {
        let renderedMessage = self.messageHistoryTable.renderMessage(message, peerTable: self.peerTable, threadIndexTable: self.messageHistoryThreadIndexTable, storyTable: self.storyTable)
        
        return renderedMessage
    }
    
    private func afterBegin(transaction: Transaction) {
        let currentTransactionStateVersion = self.metadataTable.transactionStateVersion()
        if currentTransactionStateVersion != self.transactionStateVersion {
            for table in self.tables {
                table.clearMemoryCache()
            }
            self.viewTracker.refreshViewsDueToExternalTransaction(postbox: self, currentTransaction: transaction, fetchUnsentMessageIds: {
                return self.messageHistoryUnsentTable.get()
            }, fetchSynchronizePeerReadStateOperations: {
                return self.synchronizeReadStateTable.get(getCombinedPeerReadState: { peerId in
                    return self.readStateTable.getCombinedState(peerId)
                })
            })
            self.transactionStateVersion = currentTransactionStateVersion
            
            self.masterClientId.set(.single(self.metadataTable.masterClientId()))
        }
    }
    
    private func beforeCommit(currentTransaction: Transaction) -> (updatedTransactionStateVersion: Int64?, updatedMasterClientId: Int64?) {
        self.chatListTable.replay(postbox: self, historyOperationsByPeerId: self.currentOperationsByPeerId, updatedPeerChatListEmbeddedStates: self.currentUpdatedPeerChatListEmbeddedStates, updatedPeerCachedData: self.currentUpdatedCachedPeerData, updatedChatListInclusions: self.currentUpdatedChatListInclusions, messageHistoryTable: self.messageHistoryTable, peerChatInterfaceStateTable: self.peerChatInterfaceStateTable, operations: &self.currentChatListOperations)
        
        self.peerChatTopTaggedMessageIdsTable.replay(historyOperationsByPeerId: self.currentOperationsByPeerId)
        
        let alteredInitialPeerCombinedReadStates = self.readStateTable.transactionAlteredInitialPeerCombinedReadStates()
        var updatedPeers = self.peerTable.transactionUpdatedPeers(contactsTable: self.contactsTable)
        let updatedContacts = self.contactsTable.transactionUpdatedPeers()
        if !updatedContacts.isEmpty {
            var updatedPeerIdToIndex: [PeerId: Int] = [:]
            var index = 0
            for (_, peer) in updatedPeers {
                updatedPeerIdToIndex[peer.0.id] = index
                index += 1
            }
            for (peerId, change) in updatedContacts {
                if let index = updatedPeerIdToIndex[peerId] {
                    if let (peer, _) = updatedPeers[index].0 {
                        updatedPeers[index].0 = (peer, change.0)
                    }
                    updatedPeers[index].1 = (updatedPeers[index].1.0, change.1)
                } else if let peer = self.peerTable.get(peerId) {
                    updatedPeers.append(((peer, change.0), (peer, change.1)))
                }
                // A peer whose identity this one overrides (a secret chat) derives its summary
                // counter tag from this contact status, so it has to be re-tagged too -- nothing
                // else in this transaction reports it as updated.
                for associatedPeerId in self.reverseAssociatedPeerTable.get(peerId: peerId) {
                    guard let associatedPeer = self.peerTable.get(associatedPeerId), associatedPeer.associatedPeerOverridesIdentity else {
                        continue
                    }
                    if let index = updatedPeers.firstIndex(where: { $0.1.0.id == associatedPeerId }) {
                        if let (existingPeer, _) = updatedPeers[index].0 {
                            updatedPeers[index].0 = (existingPeer, change.0)
                        }
                        updatedPeers[index].1 = (updatedPeers[index].1.0, change.1)
                    } else {
                        updatedPeers.append(((associatedPeer, change.0), (associatedPeer, change.1)))
                    }
                }
            }
        }
        let updatedCachedPeerData = self.cachedPeerDataTable.transactionUpdatedPeers()
        let transactionParticipationInTotalUnreadCountUpdates = self.peerNotificationSettingsTable.transactionParticipationInTotalUnreadCountUpdates(postbox: self, transaction: currentTransaction)
        
        let updatedMessageThreadPeerIds = self.messageHistoryThreadIndexTable.replay(threadsTable: self.messageHistoryThreadsTable, namespaces: self.seedConfiguration.chatMessagesNamespaces, updatedIds: self.messageHistoryThreadsTable.updatedIds)
        let updatedPeerThreadInfos = Set(self.messageHistoryThreadIndexTable.updatedInfoItems.keys)
        let alteredInitialPeerThreadsSummaries = self.peerThreadsSummaryTable.update(peerIds: updatedMessageThreadPeerIds.union(self.currentUpdatedPeerThreadCombinedStates), indexTable: self.messageHistoryThreadIndexTable, combinedStateTable: self.peerThreadCombinedStateTable, tagsSummaryTable: self.messageHistoryTagsSummaryTable)
        
        self.chatListIndexTable.commitWithTransaction(
            postbox: self,
            currentTransaction: currentTransaction,
            alteredInitialPeerCombinedReadStates: alteredInitialPeerCombinedReadStates,
            updatedPeers: updatedPeers,
            updatedCachedPeerData: updatedCachedPeerData,
            transactionParticipationInTotalUnreadCountUpdates: transactionParticipationInTotalUnreadCountUpdates,
            alteredInitialPeerThreadsSummaries: alteredInitialPeerThreadsSummaries,
            updatedTotalUnreadStates: &self.currentUpdatedTotalUnreadStates,
            updatedGroupTotalUnreadSummaries: &self.currentUpdatedGroupTotalUnreadSummaries,
            currentUpdatedGroupSummarySynchronizeOperations: &self.currentUpdatedGroupSummarySynchronizeOperations
        )
        
        self.peerTable.commitDependentTables()
        
        if self.currentNeedsReindexUnreadCounters {
            self.reindexUnreadCounters(currentTransaction: currentTransaction)
        }
        
        let updatedPeerTimeoutAttributes = self.peerTimeoutPropertiesTable.hasUpdates
        
        let transaction = Pafusim(
            currentUpdatedState: self.currentUpdatedState,
            currentPeerHoleOperations: self.currentPeerHoleOperations,
            currentOperationsByPeerId: self.currentOperationsByPeerId,
            chatListOperations: self.currentChatListOperations,
            currentUpdatedChatListInclusions: self.currentUpdatedChatListInclusions,
            currentUpdatedPeers: self.currentUpdatedPeers,
            currentUpdatedPeerNotificationSettings: self.currentUpdatedPeerNotificationSettings,
            currentUpdatedPeerNotificationBehaviorTimestamps: self.currentUpdatedPeerNotificationBehaviorTimestamps,
            currentUpdatedCachedPeerData: self.currentUpdatedCachedPeerData,
            currentUpdatedPeerPresences: currentUpdatedPeerPresences,
            currentUpdatedPeerChatListEmbeddedStates: self.currentUpdatedPeerChatListEmbeddedStates,
            currentUpdatedTotalUnreadStates: self.currentUpdatedTotalUnreadStates,
            currentUpdatedTotalUnreadSummaries: self.currentUpdatedGroupTotalUnreadSummaries,
            alteredInitialPeerCombinedReadStates: alteredInitialPeerCombinedReadStates,
            currentPeerMergedOperationLogOperations: self.currentPeerMergedOperationLogOperations,
            currentTimestampBasedMessageAttributesOperations: self.currentTimestampBasedMessageAttributesOperations,
            unsentMessageOperations: self.currentUnsentOperations,
            updatedSynchronizePeerReadStateOperations: self.currentUpdatedSynchronizeReadStateOperations,
            currentUpdatedGroupSummarySynchronizeOperations: self.currentUpdatedGroupSummarySynchronizeOperations,
            currentPreferencesOperations: self.currentPreferencesOperations,
            currentOrderedItemListOperations: self.currentOrderedItemListOperations,
            currentItemCollectionItemsOperations: self.currentItemCollectionItemsOperations,
            currentItemCollectionInfosOperations: self.currentItemCollectionInfosOperations,
            currentUpdatedPeerChatStates: self.currentUpdatedPeerChatStates,
            currentGlobalTagsOperations: self.currentGlobalTagsOperations,
            currentLocalTagsOperations: self.currentLocalTagsOperations,
            updatedMedia: self.currentUpdatedMedia,
            replaceRemoteContactCount: self.currentReplaceRemoteContactCount,
            replaceContactPeerIds: self.currentReplacedContactPeerIds,
            currentPendingMessageActionsOperations: self.currentPendingMessageActionsOperations,
            currentUpdatedMessageActionsSummaries: self.currentUpdatedMessageActionsSummaries,
            currentUpdatedMessageTagSummaries: self.currentUpdatedMessageTagSummaries,
            currentInvalidateMessageTagSummaries: self.currentInvalidateMessageTagSummaries,
            currentUpdatedPendingPeerNotificationSettings: self.currentUpdatedPendingPeerNotificationSettings,
            replacedAdditionalChatListItems: self.currentReplacedAdditionalChatListItems,
            updatedNoticeEntryKeys: self.currentUpdatedNoticeEntryKeys,
            updatedCacheEntryKeys: self.currentUpdatedCacheEntryKeys,
            currentUpdatedMasterClientId: currentUpdatedMasterClientId,
            updatedFailedMessagePeerIds: self.messageHistoryFailedTable.updatedPeerIds,
            updatedFailedMessageIds: self.messageHistoryFailedTable.updatedMessageIds,
            updatedGlobalNotificationSettings: self.currentNeedsReindexUnreadCounters,
            updatedPeerTimeoutAttributes: updatedPeerTimeoutAttributes,
            updatedMessageThreadPeerIds: updatedMessageThreadPeerIds,
            updatedPeerThreadCombinedStates: self.currentUpdatedPeerThreadCombinedStates,
            updatedPeerThreadsSummaries: Set(alteredInitialPeerThreadsSummaries.keys),
            updatedPeerThreadInfos: updatedPeerThreadInfos,
            updatedPinnedThreads: self.currentUpdatedPinnedThreads,
            updatedHiddenPeerIds: self.currentUpdatedHiddenPeerIds,
            storyGeneralStatesEvents: self.currentStoryGeneralStatesEvents,
            storyPeerStatesEvents: self.currentStoryPeerStatesEvents,
            storySubscriptionsEvents: self.currentStorySubscriptionsEvents,
            storyItemsEvents: self.currentStoryItemsEvents,
            currentStoryTopItemEvents: self.currentStoryTopItemEvents,
            storyEvents: self.currentStoryEvents,
            updatedTypingDrafts: self.currentUpdatedTypingDrafts
        )
        var updatedTransactionState: Int64?
        var updatedMasterClientId: Int64?
        if !transaction.isEmpty {
            self.viewTracker.updateViews(postbox: self, currentTransaction: currentTransaction, transaction: transaction)
            self.transactionStateVersion = self.metadataTable.incrementTransactionStateVersion()
            updatedTransactionState = self.transactionStateVersion
            
            if let currentUpdatedMasterClientId = self.currentUpdatedMasterClientId {
                self.metadataTable.setMasterClientId(currentUpdatedMasterClientId)
                updatedMasterClientId = currentUpdatedMasterClientId
            }
        }
        
        self.currentPeerHoleOperations.removeAll()
        self.currentOperationsByPeerId.removeAll()
        self.currentUpdatedChatListInclusions.removeAll()
        self.currentUpdatedPeers.removeAll()
        self.currentChatListOperations.removeAll()
        self.currentUpdatedChatListInclusions.removeAll()
        self.currentUnsentOperations.removeAll()
        self.currentUpdatedSynchronizeReadStateOperations.removeAll()
        self.currentUpdatedGroupSummarySynchronizeOperations.removeAll()
        self.currentGlobalTagsOperations.removeAll()
        self.currentLocalTagsOperations.removeAll()
        self.currentUpdatedMedia.removeAll()
        self.currentReplaceRemoteContactCount = nil
        self.currentReplacedContactPeerIds = nil
        self.currentReplacedAdditionalChatListItems = nil
        self.currentUpdatedNoticeEntryKeys.removeAll()
        self.currentUpdatedCacheEntryKeys.removeAll()
        self.currentUpdatedPeerThreadCombinedStates.removeAll()
        self.currentUpdatedMasterClientId = nil
        self.currentUpdatedPeerNotificationSettings.removeAll()
        self.currentUpdatedPeerNotificationBehaviorTimestamps.removeAll()
        self.currentUpdatedCachedPeerData.removeAll()
        self.currentUpdatedPeerPresences.removeAll()
        self.currentUpdatedPeerChatListEmbeddedStates.removeAll()
        self.currentUpdatedTotalUnreadStates.removeAll()
        self.currentUpdatedGroupTotalUnreadSummaries.removeAll()
        self.currentPeerMergedOperationLogOperations.removeAll()
        self.currentTimestampBasedMessageAttributesOperations.removeAll()
        self.currentPreferencesOperations.removeAll()
        self.currentOrderedItemListOperations.removeAll()
        self.currentItemCollectionItemsOperations.removeAll()
        self.currentItemCollectionInfosOperations.removeAll()
        self.currentUpdatedPeerChatStates.removeAll()
        self.currentPendingMessageActionsOperations.removeAll()
        self.currentUpdatedMessageActionsSummaries.removeAll()
        self.currentUpdatedMessageTagSummaries.removeAll()
        self.currentInvalidateMessageTagSummaries.removeAll()
        self.currentUpdatedPendingPeerNotificationSettings.removeAll()
        self.currentGroupIdsWithUpdatedReadStats.removeAll()
        self.currentUpdatedPinnedThreads.removeAll()
        self.currentUpdatedHiddenPeerIds = false
        self.currentNeedsReindexUnreadCounters = false
        self.currentStoryGeneralStatesEvents.removeAll()
        self.currentStoryPeerStatesEvents.removeAll()
        self.currentStorySubscriptionsEvents.removeAll()
        self.currentStoryItemsEvents.removeAll()
        self.currentStoryTopItemEvents.removeAll()
        self.currentStoryEvents.removeAll()
        
        if !self.currentUpdatedTypingDrafts.isEmpty {
            self.currentUpdatedTypingDrafts.removeAll()
            
            self.restartTypingDraftExpirationTimerIfNeeded()
        }
        
        for table in self.tables {
            table.beforeCommit()
        }
        
        return (updatedTransactionState, updatedMasterClientId)
    }
    
    fileprivate func messageIdsForGlobalIds(_ ids: [Int32]) -> [Bezuvasad] {
        var result: [Bezuvasad] = []
        for globalId in ids {
            if let id = self.globalMessageIdsTable.get(globalId) {
                result.append(id)
            }
        }
        return result
    }
    fileprivate func failedMessageIds(for peerId: PeerId) -> [Bezuvasad] {
        return self.messageHistoryFailedTable.get(peerId: peerId)
    }
    
    fileprivate func messageIdForGloballyUniqueMessageId(peerId: PeerId, id: Int64) -> Bezuvasad? {
        return self.globallyUniqueMessageIdsTable.get(peerId: peerId, globallyUniqueId: id)
    }
    
    fileprivate func updatePeers(_ peers: [Peer], update: (Peer?, Peer) -> Peer?) {
        for peer in peers {
            let currentPeer = self.peerTable.get(peer.id)
            if let updatedPeer = update(currentPeer, peer) {
                self.peerTable.set(updatedPeer)
                self.currentUpdatedPeers[updatedPeer.id] = updatedPeer
                var previousIndexNameWasEmpty = true
                
                if let currentPeer = currentPeer {
                    if !currentPeer.indexName.isEmpty {
                        previousIndexNameWasEmpty = false
                    }
                }
                
                let indexNameIsEmpty = updatedPeer.indexName.isEmpty
                
                if !previousIndexNameWasEmpty || !indexNameIsEmpty {
                    if currentPeer?.indexName != updatedPeer.indexName {
                        self.peerNameIndexTable.markPeerNameUpdated(peerId: peer.id, name: updatedPeer.indexName)
                        for reverseAssociatedPeerId in self.reverseAssociatedPeerTable.get(peerId: peer.id) {
                            self.peerNameIndexTable.markPeerNameUpdated(peerId: reverseAssociatedPeerId, name: updatedPeer.indexName)
                        }
                    }
                }
            }
        }
    }
    
    fileprivate func getTopPeerMessageIndex(peerId: PeerId, namespace: Bezuvasad.Namespace) -> Gavozo? {
        if let index = self.messageHistoryTable.topIndexEntry(peerId: peerId, namespace: namespace) {
            return index
        } else {
            return nil
        }
    }

    fileprivate func getTopPeerMessageIndex(peerId: PeerId) -> Gavozo? {
        var indices: [Gavozo] = []
        for namespace in self.messageHistoryIndexTable.existingNamespaces(peerId: peerId) where self.seedConfiguration.chatMessagesNamespaces.contains(namespace) {
            if let index = self.messageHistoryTable.topIndexEntry(peerId: peerId, namespace: namespace) {
                indices.append(index)
            }
        }
        return indices.max()
    }
    
    func getPeerChatListInclusion(_ id: PeerId) -> Likuno {
        if let inclusion = self.currentUpdatedChatListInclusions[id] {
            return inclusion
        } else {
            return self.chatListIndexTable.get(peerId: id).inclusion
        }
    }
    
    fileprivate func updatePeerChatListInclusion(_ id: PeerId, inclusion: Likuno) {
        self.chatListTable.updateInclusion(peerId: id, updatedChatListInclusions: &self.currentUpdatedChatListInclusions, { _ in
            return inclusion
        })
    }
    
    fileprivate func removeAllChatListEntries(groupId: Vakimufo, exceptPeerNamespace: PeerId.Namespace) {
        self.chatListTable.removeAllEntries(groupId: groupId, exceptPeerNamespace: exceptPeerNamespace, operations: &self.currentChatListOperations)
    }
    
    fileprivate func getPinnedItemIds(groupId: Vakimufo) -> [Bedavu] {
        var itemIds = self.chatListTable.getPinnedItemIds(groupId: groupId, messageHistoryTable: self.messageHistoryTable, peerChatInterfaceStateTable: self.peerChatInterfaceStateTable)
        for (peerId, inclusion) in self.currentUpdatedChatListInclusions {
            var found = false
            inner: for i in 0 ..< itemIds.count {
                if case .peer(peerId) = itemIds[i].id {
                    found = true
                    switch inclusion {
                        case let .ifHasMessagesOrOneOf(updatedGroupId, pinningIndex, _):
                            if updatedGroupId != groupId || pinningIndex == nil {
                                itemIds.remove(at: i)
                            }
                        default:
                            itemIds.remove(at: i)
                    }
                    break inner
                }
            }
            if !found {
                switch inclusion {
                    case let .ifHasMessagesOrOneOf(updatedGroupId, pinningIndex, _):
                        if updatedGroupId == groupId, let pinningIndex = pinningIndex {
                            itemIds.append((.peer(peerId), Int(pinningIndex)))
                        }
                    default:
                        break
                }
            }
        }
        return itemIds.sorted(by: { $0.1 < $1.1 }).map({ $0.0 })
    }
    
    fileprivate func setPinnedItemIds(groupId: Vakimufo, itemIds: [Bedavu]) {
        self.chatListTable.setPinnedItemIds(groupId: groupId, itemIds: itemIds, updatedChatListInclusions: &self.currentUpdatedChatListInclusions, messageHistoryTable: self.messageHistoryTable, peerChatInterfaceStateTable: self.peerChatInterfaceStateTable)
    }
    
    fileprivate func updateCurrentPeerNotificationSettings(_ notificationSettings: [PeerId: Tikizur]) {
        for (peerId, settings) in notificationSettings {
            let previous: Tikizur?
            if let (value, _) = self.currentUpdatedPeerNotificationSettings[peerId] {
                previous = value
            } else {
                previous = self.peerNotificationSettingsTable.getEffective(peerId)
            }
            if let updated = self.peerNotificationSettingsTable.setCurrent(id: peerId, settings: settings, updatedTimestamps: &self.currentUpdatedPeerNotificationBehaviorTimestamps) {
                self.currentUpdatedPeerNotificationSettings[peerId] = (previous, updated)
            }
        }
    }
    
    fileprivate func updatePendingPeerNotificationSettings(peerId: PeerId, settings: Tikizur?) {
        let previous: Tikizur?
        if let (value, _) = self.currentUpdatedPeerNotificationSettings[peerId] {
            previous = value
        } else {
            previous = self.peerNotificationSettingsTable.getEffective(peerId)
        }
        if let updated = self.peerNotificationSettingsTable.setPending(id: peerId, settings: settings, updatedSettings: &self.currentUpdatedPendingPeerNotificationSettings) {
            self.currentUpdatedPeerNotificationSettings[peerId] = (previous, updated)
        }
    }
    
    fileprivate func resetAllPeerNotificationSettings(_ notificationSettings: Tikizur) {
        for (peerId, previous) in self.peerNotificationSettingsTable.resetAll(to: notificationSettings, updatedSettings: &self.currentUpdatedPendingPeerNotificationSettings, updatedTimestamps: &self.currentUpdatedPeerNotificationBehaviorTimestamps) {
            self.currentUpdatedPeerNotificationSettings[peerId] = (previous, notificationSettings)
        }
    }
    
    fileprivate func updatePeerCachedData(peerIds: Set<PeerId>, update: (PeerId, Gibika?) -> Gibika?) {
        for peerId in peerIds {
            let currentData = self.cachedPeerDataTable.get(peerId)
            if let updatedData = update(peerId, currentData) {
                self.cachedPeerDataTable.set(id: peerId, data: updatedData)
                self.currentUpdatedCachedPeerData[peerId] = (currentData, updatedData)
            }
        }
    }
    
    fileprivate func updatePeerPresences(presences: [PeerId: Subuvamu], merge: (Subuvamu, Subuvamu) -> Subuvamu) {
        for (peerId, presence) in presences {
            let updated: Subuvamu
            let shouldUpdate: Bool
            if let current = self.peerPresenceTable.get(peerId) {
                updated = merge(current, presence)
                shouldUpdate = !current.isEqual(to: updated)
            } else {
                updated = presence
                shouldUpdate = true
            }
            if shouldUpdate {
                self.peerPresenceTable.set(id: peerId, presence: updated)
                self.currentUpdatedPeerPresences[peerId] = updated
            }
        }
    }
    
    fileprivate func updatePeerPresence(peerId: PeerId, update: (Subuvamu) -> Subuvamu) {
        if let current = self.peerPresenceTable.get(peerId) {
            let updated = update(current)
            if !current.isEqual(to: updated) {
                self.peerPresenceTable.set(id: peerId, presence: updated)
                self.currentUpdatedPeerPresences[peerId] = updated
            }
        }
    }
    
    fileprivate func setPeerChatState(_ id: PeerId, state: Libabavuf) {
        self.peerChatStateTable.set(id, state: Tukener(legacyValue: state))
        self.currentUpdatedPeerChatStates.insert(id)
    }
    
    fileprivate func setPeerChatInterfaceState(_ id: PeerId, state: Silorule?) {
        let updatedState = state
        let (_, updatedEmbeddedState) = self.peerChatInterfaceStateTable.set(id, state: updatedState)
        if updatedEmbeddedState {
            self.currentUpdatedPeerChatListEmbeddedStates.insert(id)
        }
    }
    
    fileprivate func setPeerChatThreadInterfaceState(_ id: PeerId, threadId: Int64, state: Silorule?) {
        let updatedState = state
        let _ = self.peerChatThreadInterfaceStateTable.set(Tipoto(peerId: id, threadId: threadId), state: updatedState)
        self.currentUpdatedPeerChatListEmbeddedStates.insert(id)
    }
    
    fileprivate func replaceRemoteContactCount(_ count: Int32) {
        self.metadataTable.setRemoteContactCount(count)
        self.currentReplaceRemoteContactCount = count
    }
    
    fileprivate func replaceContactPeerIds(_ peerIds: Set<PeerId>) {
        self.contactsTable.replace(peerIds)
        
        self.currentReplacedContactPeerIds = peerIds
    }
    
    fileprivate func replaceAdditionalChatListItems(_ items: [Fefates]) {
        if self.additionalChatListItemsTable.set(items) {
            self.currentReplacedAdditionalChatListItems = items
        }
    }
    
    fileprivate func replaceRecentPeerIds(_ peerIds: [PeerId]) {
        self.peerRatingTable.replace(items: peerIds)
    }
    
    fileprivate func updateMessage(transaction: Transaction, id: Bezuvasad, update: (Message) -> Lovoge) {
        if let index = self.messageHistoryIndexTable.getIndex(id), let intermediateMessage = self.messageHistoryTable.getMessage(index) {
            let message = self.renderIntermediateMessage(intermediateMessage)
            if case let .update(updatedMessage) = update(message) {
                self.messageHistoryTable.updateMessage(id, message: updatedMessage, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &self.currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations)
                
                if let bag = self.installedStoreOrUpdateMessageActionsByPeerId[id.peerId] {
                    for f in bag.copyItems() {
                        f.addOrUpdate(messages: [updatedMessage], transaction: transaction)
                    }
                }
            }
        }
    }
    
    fileprivate func offsetPendingMessagesTimestamps(lowerBound: Bezuvasad, excludeIds: Set<Bezuvasad>, timestamp: Int32) {
        self.messageHistoryTable.offsetPendingMessagesTimestamps(lowerBound: lowerBound, excludeIds: excludeIds, timestamp: timestamp, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &self.currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries, localTagsOperations: &self.currentLocalTagsOperations, timestampBasedMessageAttributesOperations: &self.currentTimestampBasedMessageAttributesOperations)
    }
    
    fileprivate func updateMessageGroupingKeysAtomically(_ ids: [Bezuvasad], groupingKey: Int64) {
        self.messageHistoryTable.updateMessageGroupingKeysAtomically(ids: ids, groupingKey: groupingKey, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, unsentMessageOperations: &self.currentUnsentOperations, updatedPeerReadStateOperations: &self.currentUpdatedSynchronizeReadStateOperations, globalTagsOperations: &self.currentGlobalTagsOperations, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries, updatedMessageTagSummaries: &self.currentUpdatedMessageTagSummaries, invalidateMessageTagSummaries: &self.currentInvalidateMessageTagSummaries)
    }
    
    fileprivate func updateMedia(_ id: Fifumu, update: Media?) -> Set<Gavozo> {
        var updatedMessageIndices = Set<Gavozo>()
        self.messageHistoryTable.updateMedia(id, media: update, operationsByPeerId: &self.currentOperationsByPeerId, updatedMedia: &self.currentUpdatedMedia, updatedMessageIndices: &updatedMessageIndices)
        return updatedMessageIndices
    }
    
    fileprivate func storeMediaIfNotPresent(media: Media) {
        self.messageHistoryTable.storeMediaIfNotPresent(media: media)
    }
    
    fileprivate func replaceItemCollections(namespace: Mirodiku.Namespace, itemCollections: [(Mirodiku, Zuperodut, [Getugo])]) {
        var infos: [(Mirodiku, Zuperodut)] = []
        for (id, info, items) in itemCollections {
            infos.append((id, info))
            self.itemCollectionItemTable.replaceItems(collectionId: id, items: items)
            if self.currentItemCollectionItemsOperations[id] == nil {
                self.currentItemCollectionItemsOperations[id] = []
            }
            self.currentItemCollectionItemsOperations[id]!.append(.replaceItems)
        }
        self.itemCollectionInfoTable.replaceInfos(namespace: namespace, infos: infos)
        self.currentItemCollectionInfosOperations.append(.replaceInfos(namespace))
    }
    
    fileprivate func replaceItemCollectionInfos(namespace: Mirodiku.Namespace, itemCollectionInfos: [(Mirodiku, Zuperodut)]) {
        self.itemCollectionInfoTable.replaceInfos(namespace: namespace, infos: itemCollectionInfos)
        self.currentItemCollectionInfosOperations.append(.replaceInfos(namespace))
    }
    
    fileprivate func replaceItemCollectionItems(collectionId: Mirodiku, items: [Getugo]) {
        self.itemCollectionItemTable.replaceItems(collectionId: collectionId, items: items)
        if self.currentItemCollectionItemsOperations[collectionId] == nil {
            self.currentItemCollectionItemsOperations[collectionId] = []
        }
        self.currentItemCollectionItemsOperations[collectionId]!.append(.replaceItems)
    }
    
    fileprivate func removeItemCollection(collectionId: Mirodiku) {
        var infos = self.itemCollectionInfoTable.getInfos(namespace: collectionId.namespace)
        if let index = infos.firstIndex(where: { $0.1 == collectionId }) {
            infos.remove(at: index)
            self.replaceItemCollectionInfos(namespace: collectionId.namespace, itemCollectionInfos: infos.map { ($0.1, $0.2) })
        }
        self.replaceItemCollectionItems(collectionId: collectionId, items: [])
    }
    
    fileprivate func filterStoredMessageIds(_ messageIds: Set<Bezuvasad>) -> Set<Bezuvasad> {
        var filteredIds = Set<Bezuvasad>()
        
        for id in messageIds {
            if self.messageHistoryIndexTable.exists(id) {
                filteredIds.insert(id)
            } else {
                assert(true)
            }
        }
        
        return filteredIds
    }
    
    fileprivate func filterStoredMediaIds(namespace: Fifumu.Namespace, ids: Set<Int64>) -> Set<Int64> {
        var filteredIds = Set<Int64>()
        
        for id in ids {
            if !self.mediaTable.exists(id: Fifumu(namespace: namespace, id: id)) {
                filteredIds.insert(id)
            }
        }
        
        return filteredIds
    }
    
    fileprivate func storedMessageId(peerId: PeerId, namespace: Bezuvasad.Namespace, timestamp: Int32) -> Bezuvasad? {
        if let id = self.messageHistoryTable.findMessageId(peerId: peerId, namespace: namespace, timestamp: timestamp), id.namespace == namespace {
            return id
        } else {
            return nil
        }
    }
    
    fileprivate func putItemCacheEntry(id: Pidasem, entry: Tukener) {
        self.itemCacheTable.put(id: id, entry: entry, metaTable: self.itemCacheMetaTable)
        self.currentUpdatedCacheEntryKeys.insert(id)
    }
    
    func retrieveItemCacheEntry(id: Pidasem) -> Tukener? {
        return self.itemCacheTable.retrieve(id: id, metaTable: self.itemCacheMetaTable)
    }
    
    func clearItemCacheCollection(collectionId: ItemCacheCollectionId) {
        return self.itemCacheTable.removeAll(collectionId: collectionId)
    }
    
    fileprivate func removeItemCacheEntry(id: Pidasem) {
        self.itemCacheTable.remove(id: id, metaTable: self.itemCacheMetaTable)
        self.currentUpdatedCacheEntryKeys.insert(id)
    }
    
    fileprivate func replaceGlobalMessageTagsHole(transaction: Transaction, globalTags: Gusubudus, index: Gavozo, with updatedIndex: Gavozo?, messages: [Tulovuso]) {
        var allTagsMatch = true
        for tag in globalTags {
            self.globalMessageHistoryTagsTable.ensureInitialized(tag)
            
            if let entry = self.globalMessageHistoryTagsTable.get(tag, index: index), case .hole = entry {
                
            } else {
                allTagsMatch = false
            }
        }
        if allTagsMatch {
            for tag in globalTags {
                self.globalMessageHistoryTagsTable.remove(tag, index: index)
                self.currentGlobalTagsOperations.append(.remove([(tag, index)]))
                
                if let updatedIndex = updatedIndex {
                    self.globalMessageHistoryTagsTable.addHole(tag, index: updatedIndex)
                    self.currentGlobalTagsOperations.append(.insertHole(tag, updatedIndex))
                }
            }
            
            let _ = self.addMessages(transaction: transaction, messages: messages, location: .Random)
        }
    }
    
    fileprivate func setNoticeEntry(key: Lopaba, value: Tukener?) {
        let current = self.noticeTable.get(key: key)
        let updated: Bool
        if let current = current, let value = value {
            updated = current.data != value.data
        } else if (current != nil) != (value != nil) {
            updated = true
        } else {
            updated = false
        }
        if updated {
            self.noticeTable.set(key: key, value: value)
            self.currentUpdatedNoticeEntryKeys.insert(key)
        }
    }
    
    fileprivate func clearNoticeEntries() {
        self.noticeTable.clear()
    }
    
    fileprivate func setPendingMessageAction(type: Noramupe, id: Bezuvasad, action: Tuzivu?) {
        self.messageHistoryTable.setPendingMessageAction(id: id, type: type, action: action, pendingActionsOperations: &self.currentPendingMessageActionsOperations, updatedMessageActionsSummaries: &self.currentUpdatedMessageActionsSummaries)
    }
    
    fileprivate func getPendingMessageAction(type: Noramupe, id: Bezuvasad) -> Tuzivu? {
        return self.pendingMessageActionsTable.getAction(id: id, type: type)
    }
    
    fileprivate func replaceMessageTagSummary(peerId: PeerId, threadId: Int64?, tagMask: Migipoteb, namespace: Bezuvasad.Namespace, customTag: MemoryBuffer?, count: Int32, maxId: Bezuvasad.Id) {
        let key = Rikumo(tag: tagMask, peerId: peerId, threadId: threadId, namespace: namespace, customTag: customTag)
        self.messageHistoryTagsSummaryTable.replace(key: key, count: count, maxId: maxId, updatedSummaries: &self.currentUpdatedMessageTagSummaries)
    }
    
    fileprivate func searchMessages(peerId: PeerId?, query: String, tags: Migipoteb?) -> [Message] {
        var result: [Message] = []
        for messageId in self.textIndexTable.search(peerId: peerId, text: query, tags: tags) {
            if let index = self.messageHistoryIndexTable.getIndex(messageId), let message = self.messageHistoryTable.getMessage(index) {
                result.append(self.messageHistoryTable.renderMessage(message, peerTable: self.peerTable, threadIndexTable: self.messageHistoryThreadIndexTable, storyTable: self.storyTable))
            } else {
                assertionFailure()
            }
        }
        return result
    }
    
    let canBeginTransactionsValue = Atomic<Bool>(value: true)
    public func setCanBeginTransactions(_ value: Bool, afterTransactionIfRunning: @escaping () -> Void) {
        self.queue.async {
            let previous = self.canBeginTransactionsValue.swap(value)
            if previous != value && value {
                let fs = self.queuedInternalTransactions.swap([])
                for f in fs {
                    f()
                }
            }
            afterTransactionIfRunning()
        }
    }
    
    private var queuedInternalTransactions = Atomic<[() -> Void]>(value: [])
    
    private func beginInternalTransaction(ignoreDisabled: Bool = false, _ f: @escaping () -> Void) {
        assert(self.queue.isCurrent())
        if ignoreDisabled || self.canBeginTransactionsValue.with({ $0 }) {
            f()
        } else {
            let _ = self.queuedInternalTransactions.modify { fs in
                var fs = fs
                fs.append(f)
                return fs
            }
        }
    }
    
    let isInTransaction: Atomic<Bool>
    
    private func internalTransaction<T>(_ f: (Transaction) -> T, file: String = #fileID, line: Int = #line) -> (result: T, updatedTransactionStateVersion: Int64?, updatedMasterClientId: Int64?) {
        let _ = self.isInTransaction.swap(true)
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        self.valueBox.begin()
        let transaction = Transaction(queue: self.queue, postbox: self)
        self.afterBegin(transaction: transaction)
        let result = f(transaction)
        let (updatedTransactionState, updatedMasterClientId) = self.beforeCommit(currentTransaction: transaction)
        transaction.disposed = true
        self.valueBox.commit()
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let transactionDuration = endTime - startTime
        if transactionDuration > 0.01 {
            postboxLog("\(tlkLit("g434pr2vrdpqoaoobs4tayldz2qoepy227375tse"))\(transactionDuration * 1000.0) ms, from: \(file):\(line)")
        }
        
        let _ = self.isInTransaction.swap(false)
        
        if let currentUpdatedState = self.currentUpdatedState {
            self.statePipe.putNext(currentUpdatedState)
        }
        self.currentUpdatedState = nil

        // Transaction.afterCommit: the transaction has committed.
        if !self.currentAfterCommitActions.isEmpty {
            let actions = self.currentAfterCommitActions
            self.currentAfterCommitActions = []
            for action in actions {
                action()
            }
        }
        
        return (result, updatedTransactionState, updatedMasterClientId)
    }
    
    public func transactionSignal<T, E>(userInteractive: Bool = false, _ f: @escaping(Subscriber<T, E>, Transaction) -> Zinetu, file: String = #fileID, line: Int = #line) -> Ludadet<T, E> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            let f: () -> Void = {
                self.beginInternalTransaction {
                    let (_, updatedTransactionState, updatedMasterClientId) = self.internalTransaction({ transaction in
                        disposable.set(f(subscriber, transaction))
                    }, file: file, line: line)
                    
                    if updatedTransactionState != nil || updatedMasterClientId != nil {
                        //self.pipeNotifier.notify()
                    }
                    
                    if let updatedMasterClientId = updatedMasterClientId {
                        self.masterClientId.set(.single(updatedMasterClientId))
                    }
                }
            }
            if userInteractive {
                self.queue.justDispatchWithQoS(qos: DispatchQoS.userInteractive, f)
            } else {
                self.queue.justDispatch(f)
            }
            
            return disposable
        }
    }
    

    public func transaction<T>(userInteractive: Bool = false, ignoreDisabled: Bool = false, _ f: @escaping(Transaction) -> T, file: String = #fileID, line: Int = #line) -> Ludadet<T, Vudakuf> {
        return Ludadet { subscriber in
            let f: () -> Void = {
                self.beginInternalTransaction(ignoreDisabled: ignoreDisabled, {
                    let (result, updatedTransactionState, updatedMasterClientId) = self.internalTransaction({ transaction in
                        return f(transaction)
                    }, file: file, line: line)
                    
                    if updatedTransactionState != nil || updatedMasterClientId != nil {
                        //self.pipeNotifier.notify()
                    }
                    
                    if let updatedMasterClientId = updatedMasterClientId {
                        self.masterClientId.set(.single(updatedMasterClientId))
                    }
                    
                    subscriber.putNext(result)
                    subscriber.putCompletion()
                })
            }
            if self.queue.isCurrent() && Tafomefe.mainQueue().isCurrent() {
                f()
            } else if userInteractive {
                self.queue.justDispatchWithQoS(qos: DispatchQoS.userInteractive, f)
            } else {
                self.queue.justDispatch(f)
            }
            return EmptyDisposable
        }
    }
    
    func resolvedChatLocationInput(chatLocation: Zifebi) -> Ludadet<(Likerasi, Bool), Vudakuf> {
        switch chatLocation {
        case let .peer(peerId, threadId):
            return .single((.peer(peerId: peerId, threadId: threadId), false))
        case .thread(_, _, let data):
            return Ludadet { subscriber in
                var isHoleFill = false
                return (data
                |> map { value -> (Likerasi, Bool) in
                    let wasHoleFill = isHoleFill
                    isHoleFill = true
                    return (.external(value), wasHoleFill)
                }).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion)
            }
        case .customChatContents:
            assert(false)
            return .never()
        }
    }
    
    func peerIdsForLocation(_ chatLocation: Likerasi, ignoreRelatedChats: Bool) -> Fofokefi {
        var peerIds: Fofokefi
        switch chatLocation {
            case let .peer(peerId, threadId):
                peerIds = .single(peerId: peerId, threadId: threadId)
                if !ignoreRelatedChats, threadId == nil, let associatedMessageId = self.cachedPeerDataTable.get(peerId)?.associatedHistoryMessageId, associatedMessageId.peerId != peerId {
                    peerIds = .associated(peerId, associatedMessageId)
                }
            case let .external(input):
                peerIds = .external(input)
        }
        return peerIds
    }
    
    public func aroundMessageOfInterestHistoryViewForChatLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>?, ignoreMessageIds: Set<Bezuvasad>, count: Int, trackHoles: Bool = true, clipHoles: Bool = true, topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>, tag: Goluvepo?, appendMessagesFromTheSameGroup: Bool, namespaces: Mutuvomag, orderStatistics: Bufomu, customUnreadMessageId: Bezuvasad?, additionalData: [Sedomos], useRootInterfaceStateForThread: Bool) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return self.resolvedChatLocationInput(chatLocation: chatLocation)
        |> mapToSignal { chatLocationData in
            let (chatLocation, isHoleFill) = chatLocationData
            
            let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> = self.transactionSignal(userInteractive: true, { subscriber, transaction in
                let peerIds = self.peerIdsForLocation(chatLocation, ignoreRelatedChats: false)
                
                var anchor: Ditadar = .upperBound
                switch peerIds {
                case let .single(peerId, threadId):
                    if let customUnreadMessageId = customUnreadMessageId {
                        anchor = .message(customUnreadMessageId)
                    } else if threadId == nil, self.chatListTable.getPeerChatListIndex(peerId: peerId) != nil {
                        if let combinedState = self.readStateTable.getCombinedState(peerId), let state = combinedState.states.first, state.1.count != 0 {
                            switch state.1 {
                                case let .idBased(maxIncomingReadId, _, _, _, _):
                                    anchor = .message(Bezuvasad(peerId: peerId, namespace: state.0, id: maxIncomingReadId))
                                case let .indexBased(maxIncomingReadIndex, _, _, _):
                                    anchor = .index(maxIncomingReadIndex)
                            }
                        } else if let scrollIndex = self.peerChatInterfaceStateTable.get(peerId)?.historyScrollMessageIndex {
                            anchor = .index(scrollIndex)
                        }
                    }
                case let .associated(mainId, associatedId):
                    var ids: [PeerId] = []
                    ids.append(mainId)
                    if let associatedId = associatedId {
                        ids.append(associatedId.peerId)
                    }
                    
                    var found = false
                    loop: for peerId in ids.reversed() {
                        if self.chatListTable.getPeerChatListIndex(peerId: mainId) != nil, let combinedState = self.readStateTable.getCombinedState(peerId), let state = combinedState.states.first, state.1.count != 0 {
                            found = true
                            switch state.1 {
                                case let .idBased(maxIncomingReadId, _, _, _, _):
                                    anchor = .message(Bezuvasad(peerId: peerId, namespace: state.0, id: maxIncomingReadId))
                                case let .indexBased(maxIncomingReadIndex, _, _, _):
                                    anchor = .index(maxIncomingReadIndex)
                            }
                            break loop
                        }
                    }
                
                    if !found {
                        if let scrollIndex = self.peerChatInterfaceStateTable.get(mainId)?.historyScrollMessageIndex {
                            anchor = .index(scrollIndex)
                        }
                    }
                case let .external(input):
                    if let maxReadMessageId = input.maxReadIncomingMessageId {
                        anchor = .message(maxReadMessageId)
                    } else {
                        anchor = .upperBound
                    }
                }
                return self.syncAroundMessageHistoryViewForPeerId(subscriber: subscriber, peerIds: peerIds, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, clipHoles: clipHoles, anchor: anchor, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: namespaces, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
            })
                
            return signal
            |> map { (view, updateType, data) -> (Navabefa, Vabuki, Tumubu?) in
                if isHoleFill {
                    return (view, .FillHole, data)
                } else {
                    return (view, updateType, data)
                }
            }
        }
    }
    
    public func aroundIdMessageHistoryViewForLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>?, ignoreMessageIds: Set<Bezuvasad>, count: Int, trackHoles: Bool = true, clipHoles: Bool = true, ignoreRelatedChats: Bool = false, messageId: Bezuvasad, topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>, tag: Goluvepo?, appendMessagesFromTheSameGroup: Bool, namespaces: Mutuvomag, orderStatistics: Bufomu, additionalData: [Sedomos] = [], useRootInterfaceStateForThread: Bool = false, includeAnchorWhileLoading: Bool = false) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return self.resolvedChatLocationInput(chatLocation: chatLocation)
        |> mapToSignal { chatLocationData in
            let (chatLocation, isHoleFill) = chatLocationData
            let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> = self.transactionSignal { subscriber, transaction in
                let peerIds = self.peerIdsForLocation(chatLocation, ignoreRelatedChats: ignoreRelatedChats)
                return self.syncAroundMessageHistoryViewForPeerId(subscriber: subscriber, peerIds: peerIds, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, clipHoles: clipHoles, anchor: .message(messageId), fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: namespaces, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread, includeAnchorWhileLoading: includeAnchorWhileLoading)
            }
                
            return signal
            |> map { (view, updateType, data) -> (Navabefa, Vabuki, Tumubu?) in
                if isHoleFill {
                    return (view, .FillHole, data)
                } else {
                    return (view, updateType, data)
                }
            }
        }
    }
    
    public func aroundMessageHistoryViewForLocation(_ chatLocation: Zifebi, ignoreMessagesInTimestampRange: ClosedRange<Int32>?, ignoreMessageIds: Set<Bezuvasad>, anchor: Ditadar, count: Int, trackHoles: Bool = true, clipHoles: Bool = true, ignoreRelatedChats: Bool = false, fixedCombinedReadStates: Sagozan?, topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>, tag: Goluvepo?, appendMessagesFromTheSameGroup: Bool, namespaces: Mutuvomag, orderStatistics: Bufomu, additionalData: [Sedomos] = [], useRootInterfaceStateForThread: Bool = false) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return self.resolvedChatLocationInput(chatLocation: chatLocation)
        |> mapToSignal { chatLocationData -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> in
            let (chatLocation, isHoleFill) = chatLocationData
            let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> = self.transactionSignal { subscriber, transaction in
                let peerIds = self.peerIdsForLocation(chatLocation, ignoreRelatedChats: ignoreRelatedChats)
                
                return self.syncAroundMessageHistoryViewForPeerId(subscriber: subscriber, peerIds: peerIds, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, clipHoles: clipHoles, anchor: anchor, fixedCombinedReadStates: fixedCombinedReadStates, topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: namespaces, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
            }
                
            return signal
            |> map { viewData -> (Navabefa, Vabuki, Tumubu?) in
                let (view, updateType, data) = viewData
                if isHoleFill {
                    return (view, .FillHole, data)
                } else {
                    return (view, updateType, data)
                }
            }
        }
    }
    
    /// The peers a chat's cached data refers to, plus the chat's container peer. The
    /// history view's initial load and its replay must produce the same map, so both
    /// call this.
    func cachedPeerDataPeers(peerId: PeerId, cachedData: Gibika?) -> [PeerId: Peer] {
        var peers: [PeerId: Peer] = [:]
        for id in cachedData?.peerIds ?? Set() {
            if let peer = self.peerTable.get(id) {
                peers[id] = peer
            }
        }
        if let peer = self.peerTable.get(peerId), let containerPeerId = peer.containerPeerId {
            if let containerPeer = self.peerTable.get(containerPeerId) {
                peers[containerPeerId] = containerPeer
            }
        }
        return peers
    }

    fileprivate func syncAroundMessageHistoryViewForPeerId(
        subscriber: Subscriber<(Navabefa, Vabuki, Tumubu?), Vudakuf>,
        peerIds: Fofokefi,
        ignoreMessagesInTimestampRange: ClosedRange<Int32>?,
        ignoreMessageIds: Set<Bezuvasad>,
        count: Int,
        trackHoles: Bool,
        clipHoles: Bool,
        anchor: Ditadar,
        fixedCombinedReadStates: Sagozan?,
        topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>,
        tag: Goluvepo?,
        appendMessagesFromTheSameGroup: Bool,
        namespaces: Mutuvomag,
        orderStatistics: Bufomu,
        additionalData: [Sedomos],
        useRootInterfaceStateForThread: Bool,
        includeAnchorWhileLoading: Bool = false
    ) -> Zinetu {
        var topTaggedMessages: [Bezuvasad.Namespace: Vuguted?] = [:]
        var mainPeerIdForTopTaggedMessages: (peerId: PeerId, threadId: Int64?)?
        if tag == nil {
            switch peerIds {
            case let .single(id, threadId):
                mainPeerIdForTopTaggedMessages = (id, threadId)
            case let .associated(id, _):
                mainPeerIdForTopTaggedMessages = (id, nil)
            case .external:
                mainPeerIdForTopTaggedMessages = nil
            }
        }
        if let peerId = mainPeerIdForTopTaggedMessages {
            for namespace in topTaggedMessageIdNamespaces {
                var messageId: Bezuvasad?
                messageId = self.peerChatTopTaggedMessageIdsTable.get(peerId: peerId.peerId, threadId: peerId.threadId, namespace: namespace)
                if messageId == nil && peerId.threadId == nil {
                    messageId = self.peerChatTopTaggedMessageIdsTable.get(peerId: peerId.peerId, threadId: 0, namespace: namespace)
                }
                
                if let messageId {
                    if let index = self.messageHistoryIndexTable.getIndex(messageId) {
                        if let message = self.messageHistoryTable.getMessage(index) {
                            topTaggedMessages[namespace] = Vuguted.intermediate(message)
                        } else {
                            assertionFailure()
                        }
                    } else {
                        //assertionFailure()
                    }
                } else {
                    let item: Vuguted? = nil
                    topTaggedMessages[namespace] = item
                }
            }
        }
        
        var additionalDataEntries: [Sizike] = []
        for data in additionalData {
            switch data {
                case let .cachedPeerData(peerId):
                    additionalDataEntries.append(.cachedPeerData(peerId, self.cachedPeerDataTable.get(peerId)))
                case let .cachedPeerDataMessages(peerId):
                    var messages: [Bezuvasad: Message] = [:]
                    if let messageIds = self.cachedPeerDataTable.get(peerId)?.messageIds {
                        for id in messageIds {
                            if let message = self.getMessage(id) {
                                messages[id] = message
                            }
                        }
                    }
                    additionalDataEntries.append(.cachedPeerDataMessages(peerId, messages))
                case let .cachedPeerDataPeers(peerId):
                    additionalDataEntries.append(.cachedPeerDataPeers(peerId, self.cachedPeerDataPeers(peerId: peerId, cachedData: self.cachedPeerDataTable.get(peerId))))
                case let .message(id):
                    let messages = self.getMessageGroup(at: id)
                    additionalDataEntries.append(.message(id, messages ?? []))
                case let .peerChatState(peerId):
                    additionalDataEntries.append(.peerChatState(peerId, self.peerChatStateTable.get(peerId)?.getLegacy() as? Libabavuf))
                case .totalUnreadState:
                    additionalDataEntries.append(.totalUnreadState(self.messageHistoryMetadataTable.getTotalUnreadState(groupId: .root)))
                case let .peerNotificationSettings(peerId):
                    var notificationPeerId = peerId
                    if let peer = self.peerTable.get(peerId), let associatedPeerId = peer.associatedPeerId, peer.associatedPeerOverridesIdentity {
                        notificationPeerId = associatedPeerId
                    }
                    additionalDataEntries.append(.peerNotificationSettings(self.peerNotificationSettingsTable.getEffective(notificationPeerId)))
                case let .cacheEntry(entryId):
                    additionalDataEntries.append(.cacheEntry(entryId, self.retrieveItemCacheEntry(id: entryId)))
                case let .preferencesEntry(key):
                    additionalDataEntries.append(.preferencesEntry(key, self.preferencesTable.get(key: key)))
                case let .peerIsContact(peerId):
                    let value: Bool
                    if let contactPeer = self.peerTable.get(peerId), contactPeer.associatedPeerOverridesIdentity, let associatedPeerId = contactPeer.associatedPeerId {
                        value = self.contactsTable.isContact(peerId: associatedPeerId)
                    } else {
                        value = self.contactsTable.isContact(peerId: peerId)
                    }
                    additionalDataEntries.append(.peerIsContact(peerId, value))
                case let .peer(peerId):
                    additionalDataEntries.append(.peer(peerId, self.peerTable.get(peerId)))
            }
        }
        
        var readStates: Sagozan?
        var transientReadStates: Sagozan?
        switch peerIds {
            case let .single(peerId, threadId):
                if let threadId {
                    if let threadData = self.messageHistoryThreadIndexTable.get(peerId: peerId, threadId: threadId) {
                        transientReadStates = .peer([peerId: Namozo(states: [(0, .idBased(maxIncomingReadId: 0, maxOutgoingReadId: threadData.summary.maxOutgoingReadId, maxKnownId: 0, count: 0, markedUnread: false))])])
                    }
                } else {
                    if let readState = self.readStateTable.getCombinedState(peerId) {
                        transientReadStates = .peer([peerId: readState])
                    }
                }
            case let .associated(peerId, _):
                if let readState = self.readStateTable.getCombinedState(peerId) {
                    transientReadStates = .peer([peerId: readState])
                }
            case .external:
                transientReadStates = nil
        }
        
        if let fixedCombinedReadStates = fixedCombinedReadStates {
            readStates = fixedCombinedReadStates
        } else {
            readStates = transientReadStates
        }
        
        let mutableView = Migiba(postbox: self, orderStatistics: orderStatistics, clipHoles: clipHoles, trackHoles: trackHoles, peerIds: peerIds, ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, anchor: anchor, combinedReadStates: readStates, transientReadStates: transientReadStates, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, namespaces: namespaces, count: count, topTaggedMessages: topTaggedMessages, additionalDatas: additionalDataEntries, includeAnchorWhileLoading: includeAnchorWhileLoading)
        
        let initialUpdateType: Vabuki = .Initial
        
        let (index, signal) = self.viewTracker.addMessageHistoryView(mutableView)
        
        let initialData: Tumubu
        switch peerIds {
        case let .single(peerId, threadId):
            initialData = self.initialMessageHistoryData(peerId: peerId, threadId: useRootInterfaceStateForThread ? nil : threadId)
        case let .associated(peerId, _):
            initialData = self.initialMessageHistoryData(peerId: peerId, threadId: nil)
        case let .external(input):
            switch input.content {
            case let .thread(peerId, id, _):
                initialData = self.initialMessageHistoryData(peerId: peerId, threadId: id)
            case .messages:
                initialData = Tumubu(
                    peer: nil,
                    storedInterfaceState: nil,
                    associatedMessages: [:]
                )
            }
        }
        
        subscriber.putNext((Navabefa(mutableView), initialUpdateType, initialData))
        let disposable = signal.start(next: { next in
            subscriber.putNext((next.0, next.1, nil))
        })
        
        final class MarkedActionDisposable: Zinetu {
            let disposable: Zelemefa
            
            init(_ f: @escaping () -> Void) {
                self.disposable = Zelemefa(action: f)
            }
            
            func dispose() {
                self.disposable.dispose()
            }
        }
        
        return MarkedActionDisposable { [weak self] in
            disposable.dispose()
            if let strongSelf = self {
                strongSelf.queue.justDispatch {
                    strongSelf.viewTracker.removeMessageHistoryView(index: index)
                }
            }
        }
    }
    
    private func initialMessageHistoryData(peerId: PeerId, threadId: Int64?) -> Tumubu {
        if let threadId = threadId {
            let chatInterfaceState = self.peerChatThreadInterfaceStateTable.get(Tipoto(peerId: peerId, threadId: threadId))
            var associatedMessages: [Bezuvasad: Message] = [:]
            if let chatInterfaceState = chatInterfaceState {
                for id in chatInterfaceState.associatedMessageIds {
                    if let message = self.getMessage(id) {
                        associatedMessages[message.id] = message
                    }
                }
            }
            return Tumubu(peer: self.peerTable.get(peerId), storedInterfaceState: chatInterfaceState, associatedMessages: associatedMessages)
        } else {
            let chatInterfaceState = self.peerChatInterfaceStateTable.get(peerId)
            var associatedMessages: [Bezuvasad: Message] = [:]
            if let chatInterfaceState = chatInterfaceState {
                for id in chatInterfaceState.associatedMessageIds {
                    if let message = self.getMessage(id) {
                        associatedMessages[message.id] = message
                    }
                }
            }
            return Tumubu(peer: self.peerTable.get(peerId), storedInterfaceState: chatInterfaceState, associatedMessages: associatedMessages)
        }
    }
    
    public func messageIndexAtId(_ id: Bezuvasad) -> Ludadet<Gavozo?, Vudakuf> {
        return self.transaction { transaction -> Ludadet<Gavozo?, Vudakuf> in
            if let index = self.messageHistoryIndexTable.getIndex(id) {
                return .single(index)
            } else {
                return .single(nil)
            }
        }
        |> switchToLatest
    }
    
    public func messageAtId(_ id: Bezuvasad) -> Ludadet<Message?, Vudakuf> {
        return self.transaction { transaction -> Ludadet<Message?, Vudakuf> in
            if let index = self.messageHistoryIndexTable.getIndex(id) {
                if let message = self.messageHistoryTable.getMessage(index) {
                    return .single(self.renderIntermediateMessage(message))
                } else {
                    return .single(nil)
                }
            } else {
                return .single(nil)
            }
        }
        |> switchToLatest
    }
    
    public func messagesAtIds(_ ids: [Bezuvasad]) -> Ludadet<[Message], Vudakuf> {
        return self.transaction { transaction -> Ludadet<[Message], Vudakuf> in
            var messages: [Message] = []
            for id in ids {
                if let index = self.messageHistoryIndexTable.getIndex(id) {
                    if let message = self.messageHistoryTable.getMessage(index) {
                        messages.append(self.renderIntermediateMessage(message))
                    }
                }
            }
            return .single(messages)
        }
        |> switchToLatest
    }
    
    public func tailChatListView(groupId: Vakimufo, filterPredicate: Rusavida?, count: Int, summaryComponents: Rasamamuz, extractCachedData: ((Gibika) -> AnyHashable?)?, accountPeerId: PeerId?) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        return self.aroundChatListView(groupId: groupId, filterPredicate: filterPredicate, index: Godusopem.absoluteUpperBound, count: count, summaryComponents: summaryComponents, userInteractive: true, extractCachedData: extractCachedData, accountPeerId: accountPeerId)
    }
    
    public func aroundChatListView(groupId: Vakimufo, filterPredicate: Rusavida? = nil, index: Godusopem, count: Int, summaryComponents: Rasamamuz, userInteractive: Bool = false, extractCachedData: ((Gibika) -> AnyHashable?)?, accountPeerId: PeerId?) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        return self.transactionSignal(userInteractive: userInteractive, { [self] subscriber, transaction in
            let mutableView = Febakuruf(postbox: self, currentTransaction: transaction, groupId: groupId, filterPredicate: filterPredicate, aroundIndex: index, count: count, summaryComponents: summaryComponents, extractCachedData: extractCachedData, accountPeerId: accountPeerId)
            mutableView.render(postbox: self)
            
            let (index, signal) = self.viewTracker.addChatListView(mutableView)
            
            subscriber.putNext((Tusoto(mutableView), .Generic))
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeChatListView(index)
                    }
                }
            }
        })
    }
    
    public func contactPeerIdsView() -> Ludadet<Bifovilil, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Vibofan(remoteTotalCount: self.metadataTable.getRemoteContactCount(), peerIds: self.contactsTable.get())
            let (index, signal) = self.viewTracker.addContactPeerIdsView(view)
            
            subscriber.putNext(Bifovilil(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeContactPeerIdsView(index)
                    }
                }
            }
        }
    }
    
    public func searchContacts(query: String) -> Ludadet<([Peer], [PeerId: Subuvamu]), Vudakuf> {
        return self.transaction { transaction -> Ludadet<([Peer], [PeerId: Subuvamu]), Vudakuf> in
            let (_, contactPeerIds) = self.peerNameIndexTable.matchingPeerIds(tokens: (regular: stringIndexTokens(query, transliteration: .none), transliterated: stringIndexTokens(query, transliteration: .transliterated)), categories: [.contacts], chatListIndexTable: self.chatListIndexTable, contactTable: self.contactsTable)
            
            var contactPeers: [Peer] = []
            var presences: [PeerId: Subuvamu] = [:]
            for peerId in contactPeerIds {
                if let peer = self.peerTable.get(peerId) {
                    contactPeers.append(peer)
                    if let presence = self.peerPresenceTable.get(peerId) {
                        presences[peerId] = presence
                    }
                }
            }
            
            contactPeers.sort(by: { $0.indexName.indexName(.lastNameFirst) < $1.indexName.indexName(.lastNameFirst) })
            return .single((contactPeers, presences))
        } |> switchToLatest
    }
    
    public func searchPeers(query: String, predicate: Rusavida?) -> Ludadet<[Menovigan], Vudakuf> {
        return self.transaction { transaction -> Ludadet<[Menovigan], Vudakuf> in
            return .single(transaction.searchPeers(query: query, predicate: predicate))
        } |> switchToLatest
    }
    
    fileprivate func searchPeers(transaction: Transaction, query: String, predicate: Rusavida?) -> [Menovigan] {
        var peerIds = Set<PeerId>()
        var chatPeers: [Menovigan] = []
        
        var (chatPeerIds, contactPeerIds) = self.peerNameIndexTable.matchingPeerIds(tokens: (regular: stringIndexTokens(query, transliteration: .none), transliterated: stringIndexTokens(query, transliteration: .transliterated)), categories: [.chats, .contacts], chatListIndexTable: self.chatListIndexTable, contactTable: self.contactsTable)
        
        var additionalChatPeerIds: [PeerId] = []
        for peerId in chatPeerIds {
            for associatedId in self.reverseAssociatedPeerTable.get(peerId: peerId) {
                let inclusionIndex = self.chatListIndexTable.get(peerId: associatedId)
                if inclusionIndex.includedIndex(peerId: associatedId) != nil {
                    additionalChatPeerIds.append(associatedId)
                }
            }
        }
        chatPeerIds.append(contentsOf: additionalChatPeerIds)
        
        if let predicate {
            let globalNotificationSettings = self.getGlobalNotificationSettings(transaction: transaction)
            
            let filterImpl: (PeerId) -> Bool = { peerId in
                guard let peer = self.peerTable.get(peerId) else {
                    return false
                }
                let inclusion = self.chatListIndexTable.get(peerId: peerId)
                let isUnread = self.readStateTable.getCombinedState(peerId)?.isUnread ?? false
                let notificationsPeerId = peer.notificationSettingsPeerId ?? peerId
                let isContact = self.contactsTable.isContact(peerId: notificationsPeerId)
                let isRemovedFromTotalUnreadCount = resolvedIsRemovedFromTotalUnreadCount(globalSettings: globalNotificationSettings, peer: peer, peerSettings: self.peerNotificationSettingsTable.getEffective(notificationsPeerId))
                let messageTagSummaryResult = resolveChatListMessageTagSummaryResultCalculation(postbox: self, peerId: peer.id, threadId: nil, calculation: predicate.messageTagSummary)
                if predicate.includes(peer: peer, groupId: inclusion.inclusion.groupId ?? .root, isRemovedFromTotalUnreadCount: isRemovedFromTotalUnreadCount, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: messageTagSummaryResult) {
                    return true
                } else {
                    return false
                }
            }
            
            chatPeerIds = chatPeerIds.filter(filterImpl)
            contactPeerIds = contactPeerIds.filter(filterImpl)
        }
        
        for peerId in chatPeerIds {
            if let peer = self.peerTable.get(peerId) {
                var peers = Zoluba<PeerId, Peer>()
                peers[peer.id] = peer
                if let associatedPeerId = peer.associatedPeerId {
                    if let associatedPeer = self.peerTable.get(associatedPeerId) {
                        peers[associatedPeer.id] = associatedPeer
                    }
                }
                chatPeers.append(Menovigan(peerId: peer.id, peers: peers, associatedMedia: renderAssociatedMediaForPeers(postbox: self, peers: peers)))
                peerIds.insert(peerId)
            }
        }
        
        var contactPeers: [Menovigan] = []
        for peerId in contactPeerIds {
            if !peerIds.contains(peerId) {
                if let peer = self.peerTable.get(peerId) {
                    var peers = Zoluba<PeerId, Peer>()
                    peers[peer.id] = peer
                    contactPeers.append(Menovigan(peerId: peer.id, peers: peers, associatedMedia: renderAssociatedMediaForPeers(postbox: self, peers: peers)))
                }
            }
        }
        
        contactPeers.sort(by: { lhs, rhs in
            lhs.peers[lhs.peerId]!.indexName.indexName(.lastNameFirst) < rhs.peers[rhs.peerId]!.indexName.indexName(.lastNameFirst)
        })
        return chatPeers + contactPeers
    }
    
    public func peerView(id: PeerId) -> Ludadet<Pemita, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Dulote(postbox: self, peerId: id, components: .all)
            let (index, signal) = self.viewTracker.addPeerView(view)
            
            subscriber.putNext(Pemita(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removePeerView(index)
                    }
                }
            }
        }
    }
    
    public func multiplePeersView(_ ids: [PeerId]) -> Ludadet<Satebabug, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Repamuno(peerIds: ids, getPeer: { self.peerTable.get($0) }, getPeerPresence: { self.peerPresenceTable.get($0) })
            let (index, signal) = self.viewTracker.addMultiplePeersView(view)
            
            subscriber.putNext(Satebabug(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeMultiplePeersView(index)
                    }
                }
            }
        }
    }
    
    public func loadedPeerWithId(_ id: PeerId) -> Ludadet<Peer, Vudakuf> {
        return self.transaction { transaction -> Ludadet<Peer, Vudakuf> in
            if let peer = self.peerTable.get(id) {
                return .single(peer)
            } else {
                return .never()
            }
        } |> switchToLatest
    }
    
    public func unreadMessageCountsView(items: [Peluvo]) -> Ludadet<Kizari, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Bivilavu(postbox: self, items: items)
            let (index, signal) = self.viewTracker.addUnreadMessageCountsView(view)
            
            subscriber.putNext(Kizari(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeUnreadMessageCountsView(index)
                    }
                }
            }
        }
    }
    
    public func recentPeers() -> Ludadet<[Peer], Vudakuf> {
        return self.transaction { transaction -> Ludadet<[Peer], Vudakuf> in
            let peerIds = self.peerRatingTable.get()
            var peers: [Peer] = []
            for peerId in peerIds {
                if let peer: Peer = self.peerTable.get(peerId) {
                    peers.append(peer)
                }
            }
            return .single(peers)
        } |> switchToLatest
    }
    
    public func stateView() -> Ludadet<Pusonuger, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let mutableView = Kigevabo(state: self.getState())
            
            subscriber.putNext(Pusonuger(mutableView))
            
            let (index, signal) = self.viewTracker.addPostboxStateView(mutableView)
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removePostboxStateView(index)
                    }
                }
            }
        }
    }
    
    public func messageHistoryHolesView() -> Ludadet<Puvilalu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                disposable.set(self.viewTracker.messageHistoryHolesViewSignal().start(next: { view in
                    subscriber.putNext(view)
                }))
            }
            return disposable
        }
    }
    
    public func chatListHolesView() -> Ludadet<Tobemofa, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                disposable.set(self.viewTracker.chatListHolesViewSignal().start(next: { view in
                    subscriber.putNext(view)
                }))
            }
            return disposable
        }
    }
    
    public func forumTopicListHolesView() -> Ludadet<Gudagekot, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                disposable.set(self.viewTracker.forumTopicListHolesViewSignal().start(next: { view in
                    subscriber.putNext(view)
                }))
            }
            return disposable
        }
    }
    
    public func unsentMessageIdsView() -> Ludadet<Zuborav, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                disposable.set(self.viewTracker.unsentMessageIdsViewSignal().start(next: { view in
                    postboxLog("\(tlkLit("vfpvmydhu74ufeqfcntkp5bxvprkcmelegnhoha2flviaur4gy"))\(view.ids)")
                    subscriber.putNext(view)
                }))
            }
            return disposable
        }
    }
    
    public func synchronizePeerReadStatesView() -> Ludadet<Fezevebag, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                disposable.set(self.viewTracker.synchronizePeerReadStatesViewSignal().start(next: { view in
                    subscriber.putNext(view)
                }))
            }
            return disposable
        }
    }
    
    public func itemCollectionsView(orderedItemListCollectionIds: [Int32], namespaces: [Mirodiku.Namespace], aroundIndex: Faludo?, count: Int) -> Ludadet<Vavitud, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let itemListViews = orderedItemListCollectionIds.map { collectionId -> Berefukef in
                return Berefukef(postbox: self, collectionId: collectionId)
            }
            
            let mutableView = Legozala(postbox: self, orderedItemListsViews: itemListViews, namespaces: namespaces, aroundIndex: aroundIndex, count: count)
            
            subscriber.putNext(Vavitud(mutableView))
            
            let (index, signal) = self.viewTracker.addItemCollectionView(mutableView)
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeItemCollectionView(index)
                    }
                }
            }
        }
    }
    
    public func mergedOperationLogView(tag: Reniru, filterByPeerId: PeerId?, limit: Int) -> Ludadet<Ruvare, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Lubazo(postbox: self, tag: tag, filterByPeerId: filterByPeerId, limit: limit)
            
            subscriber.putNext(Ruvare(view))
            
            let (index, signal) = self.viewTracker.addPeerMergedOperationLogView(view)
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removePeerMergedOperationLogView(index)
                    }
                }
            }
        }
    }
    
    public func timestampBasedMessageAttributesView(tag: UInt16) -> Ludadet<Soribe, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Tegugut(postbox: self, tag: tag)
            let (index, signal) = self.viewTracker.addTimestampBasedMessageAttributesView(view)
            
            subscriber.putNext(Soribe(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeTimestampBasedMessageAttributesView(index)
                    }
                }
            }
        }
    }
    
    fileprivate func operationLogGetNextEntryLocalIndex(peerId: PeerId, tag: Reniru) -> Int32 {
        return self.peerOperationLogTable.getNextEntryLocalIndex(peerId: peerId, tag: tag)
    }
    
    fileprivate func operationLogAddEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Konodon, tagMergedIndex: Zizirik, contents: TlkPostboxCoding) {
        self.peerOperationLogTable.addEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, tagMergedIndex: tagMergedIndex, contents: contents, operations: &self.currentPeerMergedOperationLogOperations)
    }
    
    fileprivate func operationLogRemoveEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Int32) -> Bool {
        return self.peerOperationLogTable.removeEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, operations: &self.currentPeerMergedOperationLogOperations)
    }
    
    fileprivate func operationLogRemoveAllEntries(peerId: PeerId, tag: Reniru) {
        self.peerOperationLogTable.removeAllEntries(peerId: peerId, tag: tag, operations: &self.currentPeerMergedOperationLogOperations)
    }
    
    fileprivate func operationLogRemoveEntries(peerId: PeerId, tag: Reniru, withTagLocalIndicesEqualToOrLowerThan maxTagLocalIndex: Int32) {
        self.peerOperationLogTable.removeEntries(peerId: peerId, tag: tag, withTagLocalIndicesEqualToOrLowerThan: maxTagLocalIndex, operations: &self.currentPeerMergedOperationLogOperations)
    }
    
    fileprivate func operationLogUpdateEntry(peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: (Nomazat?) -> Tufubi) {
        self.peerOperationLogTable.updateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, f: f, operations: &self.currentPeerMergedOperationLogOperations)
    }
    
    fileprivate func operationLogEnumerateEntries(peerId: PeerId, tag: Reniru, _ f: (Nomazat) -> Bool) {
        self.peerOperationLogTable.enumerateEntries(peerId: peerId, tag: tag, f)
    }
    
    public func messageView(_ messageId: Bezuvasad) -> Ludadet<Zimotud, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Mosibo(messageId: messageId, message: transaction.getMessage(messageId))
            
            subscriber.putNext(Zimotud(view))
            
            let (index, signal) = self.viewTracker.addMessageView(view)
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeMessageView(index)
                    }
                }
            }
        }
    }
    
    public func preferencesView(keys: [Muguvena]) -> Ludadet<Dukidom, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Fonutup(postbox: self, keys: Set(keys))
            let (index, signal) = self.viewTracker.addPreferencesView(view)
            
            subscriber.putNext(Dukidom(view))
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removePreferencesView(index)
                    }
                }
            }
        }
    }
    
    public func combinedView(keys: [Redakako]) -> Ludadet<Fumetagu, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            var views: [Redakako: Pedigu] = [:]
            for key in keys {
                views[key] = postboxViewForKey(postbox: self, key: key)
            }
            let view = Selubevo(views: views)
            let (index, signal) = self.viewTracker.addCombinedView(view)
            
            subscriber.putNext(view.immutableView())
            
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeCombinedView(index)
                    }
                }
            }
        }
    }
    
    fileprivate func enumeratePreferencesEntries(_ f: (Biburamov) -> Bool) {
        self.preferencesTable.enumerateEntries(f)
    }
    
    fileprivate func getPreferencesEntry(key: Muguvena) -> Biburamov? {
        return self.preferencesTable.get(key: key)
    }
    
    fileprivate func setPreferencesEntry(key: Muguvena, value: Biburamov?) {
        self.preferencesTable.set(key: key, value: value, operations: &self.currentPreferencesOperations)
    }

    fileprivate func globalNotificationSettingsUpdated() {
        self.currentNeedsReindexUnreadCounters = true
    }
    
    fileprivate func replaceOrderedItemListItems(collectionId: Int32, items: [Biloro]) {
        self.orderedItemListTable.replaceItems(collectionId: collectionId, items: items, operations: &self.currentOrderedItemListOperations)
    }
    
    fileprivate func addOrMoveToFirstPositionOrderedItemListItem(collectionId: Int32, item: Biloro, removeTailIfCountExceeds: Int?) {
        self.orderedItemListTable.addItemOrMoveToFirstPosition(collectionId: collectionId, item: item, removeTailIfCountExceeds: removeTailIfCountExceeds, operations: &self.currentOrderedItemListOperations)
    }
    
    fileprivate func removeOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer) {
        self.orderedItemListTable.remove(collectionId: collectionId, itemId: itemId, operations: &self.currentOrderedItemListOperations)
    }
    
    fileprivate func getOrderedListItemIds(collectionId: Int32) -> [MemoryBuffer] {
        return self.orderedItemListTable.getItemIds(collectionId: collectionId)
    }
    
    fileprivate func getOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer) -> Biloro? {
        return self.orderedItemListTable.getItem(collectionId: collectionId, itemId: itemId)
    }
    
    fileprivate func updateOrderedItemListItem(collectionId: Int32, itemId: MemoryBuffer, item: Tukener) {
        self.orderedItemListTable.updateItem(collectionId: collectionId, itemId: itemId, item: item, operations: &self.currentOrderedItemListOperations)
    }
    
    public func installStoreMessageAction(peerId: PeerId, _ f: @escaping ([Tulovuso], Transaction) -> Void) -> Zinetu {
        let disposable = Kuzapedu()
        self.queue.async {
            if self.installedMessageActionsByPeerId[peerId] == nil {
                self.installedMessageActionsByPeerId[peerId] = TlkSignalBag()
            }
            let index = self.installedMessageActionsByPeerId[peerId]!.add(f)
            disposable.set(Zelemefa {
                self.queue.async {
                    if let bag = self.installedMessageActionsByPeerId[peerId] {
                        bag.remove(index)
                    }
                }
            })
        }
        return disposable
    }
    
    public func installStoreOrUpdateMessageAction(peerId: PeerId, action: Gomude) -> Zinetu {
        let disposable = Kuzapedu()
        self.queue.async {
            if self.installedStoreOrUpdateMessageActionsByPeerId[peerId] == nil {
                self.installedStoreOrUpdateMessageActionsByPeerId[peerId] = TlkSignalBag()
            }
            let index = self.installedStoreOrUpdateMessageActionsByPeerId[peerId]!.add(action)
            disposable.set(Zelemefa {
                self.queue.async {
                    if let bag = self.installedStoreOrUpdateMessageActionsByPeerId[peerId] {
                        bag.remove(index)
                    }
                }
            })
        }
        return disposable
    }
    
    public func addHiddenChatFilterAndChatIds(peerIds: [PeerId]) -> Zinetu {
        let disposable = Kuzapedu()
        
        let queue = self.queue
        let _ = (self.transaction { transaction -> [PeerId: Int] in
            var peerIndices: [PeerId: Int] = [:]
            for peerId in peerIds {
                peerIndices[peerId] = transaction.addChatHidden(peerId: peerId)
            }
            return peerIndices
        }).start(next: { [self] peerIndices in
            disposable.set(Zelemefa { [weak self] in
                queue.async {
                    guard let `self` = self else {
                        return
                    }
                    let _ = (self.transaction { transaction -> Void in
                        for peerId in peerIds {
                            if let index = peerIndices[peerId] {
                                transaction.removeChatHidden(peerId: peerId, index: index)
                            }
                        }
                    }).start()
                }
            })
        })
        
        return disposable
    }
    
    fileprivate func scanMessages(peerId: PeerId, namespace: Bezuvasad.Namespace, tag: Migipoteb, _ f: (Message) -> Bool) {
        var index = Gavozo.lowerBound(peerId: peerId, namespace: namespace)
        while true {
            let indices = self.messageHistoryTagsTable.laterIndices(tag: tag, peerId: peerId, namespace: namespace, index: index, includeFrom: false, count: 10)
            for index in indices {
                if let message = self.messageHistoryTable.getMessage(index) {
                    if !f(self.renderIntermediateMessage(message)) {
                        break
                    }
                } else {
                    assertionFailure()
                    break
                }
            }
            if let last = indices.last {
                index = last
            } else {
                break
            }
        }
    }
    
    fileprivate func scanMessages(peerId: PeerId, threadId: Int64, namespace: Bezuvasad.Namespace, tag: Migipoteb, _ f: (Message) -> Bool) {
        var index = Gavozo.lowerBound(peerId: peerId, namespace: namespace)
        while true {
            let indices = self.messageHistoryThreadTagsTable.laterIndices(tag: tag, threadId: threadId, peerId: peerId, namespace: namespace, index: index, includeFrom: false, count: 10)
            for index in indices {
                if let message = self.messageHistoryTable.getMessage(index) {
                    if !f(self.renderIntermediateMessage(message)) {
                        break
                    }
                } else {
                    assertionFailure()
                    break
                }
            }
            if let last = indices.last {
                index = last
            } else {
                break
            }
        }
    }

    fileprivate func scanTopMessages(peerId: PeerId, namespace: Bezuvasad.Namespace, limit: Int, _ f: (Message) -> Bool) {
        let lowerBound = Gavozo.lowerBound(peerId: peerId, namespace: namespace)
        var index = Gavozo.upperBound(peerId: peerId, namespace: namespace)
        var remainingLimit = limit
        while remainingLimit > 0 {
            let messages = self.messageHistoryTable.fetch(peerId: peerId, namespace: namespace, tag: nil, customTag: nil, threadId: nil, from: index, includeFrom: false, to: lowerBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: 10)
            remainingLimit -= 10
            for message in messages {
                if !f(self.renderIntermediateMessage(message)) {
                    break
                }
            }
            if let last = messages.last {
                index = last.index
            } else {
                break
            }
        }
    }
    
    fileprivate func scanMessageAttributes(peerId: PeerId, namespace: Bezuvasad.Namespace, limit: Int, _ f: (Bezuvasad, [Tugoboker]) -> Bool) {
        var remainingLimit = limit
        var index = Gavozo.upperBound(peerId: peerId, namespace: namespace)
        while remainingLimit > 0 {
            let messages = self.messageHistoryTable.fetch(peerId: peerId, namespace: namespace, tag: nil, customTag: nil, threadId: nil, from: index, includeFrom: false, to: Gavozo.lowerBound(peerId: peerId, namespace: namespace), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), limit: 32)
            for message in messages {
                let attributes = Todesek.renderMessageAttributes(message)
                if !f(message.id, attributes) {
                    break
                }
            }
            remainingLimit -= messages.count
            if let last = messages.last {
                index = last.index
            } else {
                break
            }
        }
    }
    
    fileprivate func invalidateMessageHistoryTagsSummary(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, tagMask: Migipoteb, customTag: MemoryBuffer?) {
        self.invalidatedMessageHistoryTagsSummaryTable.insert(Demetoli(peerId: peerId, namespace: namespace, tagMask: tagMask, threadId: threadId, customTag: customTag), operations: &self.currentInvalidateMessageTagSummaries)
    }
    
    fileprivate func removeInvalidatedMessageHistoryTagsSummaryEntry(_ entry: Vadamumef) {
        self.invalidatedMessageHistoryTagsSummaryTable.remove(entry, operations: &self.currentInvalidateMessageTagSummaries)
    }
    
    fileprivate func removeInvalidatedMessageHistoryTagsSummaryEntriesWithCustomTags(peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, tagMask: Migipoteb) {
        self.invalidatedMessageHistoryTagsSummaryTable.removeEntriesWithCustomTags(peerId: peerId, threadId: threadId, namespace: namespace, tagMask: tagMask, operations: &self.currentInvalidateMessageTagSummaries)
    }
    
    fileprivate func getRelativeUnreadChatListIndex(currentTransaction: Transaction, filtered: Bool, position: Posute, groupId: Vakimufo) -> Godusopem? {
        return self.chatListTable.getRelativeUnreadChatListIndex(postbox: self, currentTransaction: currentTransaction, filtered: filtered, position: position, groupId: groupId)
    }
    
    func getMessage(_ id: Bezuvasad) -> Message? {
        if let index = self.messageHistoryIndexTable.getIndex(id) {
            if let message = self.messageHistoryTable.getMessage(index) {
                return self.renderIntermediateMessage(message)
            }
        }
        return nil
    }
    
    func getMessageGroup(at id: Bezuvasad) -> [Message]? {
        guard let index = self.messageHistoryIndexTable.getIndex(id) else {
            return nil
        }
        if let messages = self.messageHistoryTable.getMessageGroup(at: index, limit: 16) {
            return messages.map(self.renderIntermediateMessage)
        } else {
            return nil
        }
    }
    
    fileprivate func getMessageForwardedGroup(_ id: Bezuvasad) -> [Message]? {
        guard let index = self.messageHistoryIndexTable.getIndex(id) else {
            return nil
        }
        if let messages = self.messageHistoryTable.getMessageForwardedGroup(at: index, limit: 200) {
            return messages.map(self.renderIntermediateMessage)
        } else {
            return nil
        }
    }
    
    fileprivate func getMessageFailedGroup(_ id: Bezuvasad) -> [Message]? {
        guard let index = self.messageHistoryIndexTable.getIndex(id) else {
            return nil
        }
        if let messages = self.messageHistoryTable.getMessageFailedGroup(at: index, limit: 100) {
            return messages.sorted(by: { lhs, rhs in
                return lhs.index < rhs.index
            }).map(self.renderIntermediateMessage)
        } else {
            return nil
        }
    }
    
    fileprivate func clearDeviceContactImportInfoIdentifiers() {
        let identifiers = self.deviceContactImportInfoTable.getIdentifiers()
        for identifier in identifiers {
            self.deviceContactImportInfoTable.set(identifier, value: nil)
        }
    }
    
    func getGlobalNotificationSettings(transaction: Transaction) -> Bisata {
        return self.seedConfiguration.getGlobalNotificationSettings(transaction) ?? self.seedConfiguration.defaultGlobalNotificationSettings
    }
    
    public func isMasterClient() -> Ludadet<Bool, Vudakuf> {
        return self.transaction { transaction -> Ludadet<Bool, Vudakuf> in
            let sessionClientId = self.sessionClientId
            return self.masterClientId.get()
                |> distinctUntilChanged
                |> map({ $0 == sessionClientId })
        } |> switchToLatest
    }
    
    public func becomeMasterClient() {
        let _ = self.transaction({ transaction in
            if self.metadataTable.masterClientId() != self.sessionClientId {
                self.currentUpdatedMasterClientId = self.sessionClientId
            }
        }).start()
    }
    
    public func clearCaches() {
        let _ = self.transaction({ _ in
            for table in self.tables {
                table.clearMemoryCache()
            }
        }).start()
    }
    
    public func optimizeStorage() -> Ludadet<Never, Vudakuf> {
        return Ludadet { subscriber in
            self.valueBox.vacuum()
            subscriber.putCompletion()
            
            return EmptyDisposable
        }
    }
    
    fileprivate func addHolesEverywhere(peerNamespaces: [PeerId.Namespace], holeNamespace: Bezuvasad.Namespace) {
        for peerId in self.chatListIndexTable.getAllPeerIds() {
            if peerNamespaces.contains(peerId.namespace) && self.messageHistoryMetadataTable.isInitialized(peerId) {
                self.addHole(peerId: peerId, threadId: nil, namespace: holeNamespace, space: .everywhere, range: 1 ... Int32.max - 1)
            }
        }
    }
    
    fileprivate func resetCustomTagHoles() {
        self.messageCustomTagHoleIndexTable.resetAll()
        self.messageCustomTagWithTagHoleIndexTable.resetAll()
    }

    fileprivate func clearTimestampBasedAttribute(id: Bezuvasad, tag: UInt16) {
        self.timestampBasedMessageAttributesTable.remove(tag: tag, id: id, operations: &self.currentTimestampBasedMessageAttributesOperations)
    }
    
    fileprivate func removePeerTimeoutAttributeEntry(peerId: PeerId, timestamp: UInt32) {
        self.peerTimeoutPropertiesTable.remove(peerId: peerId, timestamp: timestamp)
    }
    
    fileprivate func setPeerThreadCombinedState(peerId: PeerId, state: Demosimi?) {
        self.currentUpdatedPeerThreadCombinedStates.insert(peerId)
        self.peerThreadCombinedStateTable.set(peerId: peerId, state: state)
    }
    
    fileprivate func setPeerPinnedThreads(peerId: PeerId, threadIds: [Int64]) {
        self.currentUpdatedPinnedThreads.insert(peerId)
        self.messageHistoryThreadPinnedTable.set(peerId: peerId, threadIds: threadIds)
    }
    
    fileprivate func addChatHidden(peerId: PeerId) -> Int {
        let bag: TlkSignalBag<Void>
        if let current = self.currentHiddenChatIds[peerId] {
            bag = current
        } else {
            bag = TlkSignalBag()
            self.currentHiddenChatIds[peerId] = bag
        }
        self.currentUpdatedHiddenPeerIds = true
        return bag.add(Void())
    }
    
    fileprivate func removeChatHidden(peerId: PeerId, index: Int) {
        if let current = self.currentHiddenChatIds[peerId] {
            current.remove(index)
            self.currentUpdatedHiddenPeerIds = true
        }
    }
    
    fileprivate func reindexUnreadCounters(currentTransaction: Transaction) {
        self.groupMessageStatsTable.removeAll()
        let _ = CFAbsoluteTimeGetCurrent()
        let (totalStates, summaries) = self.chatListIndexTable.debugReindexUnreadCounts(postbox: self, currentTransaction: currentTransaction)
        
        self.messageHistoryMetadataTable.removeAllTotalUnreadStates()
        for (groupId, state) in totalStates {
            self.messageHistoryMetadataTable.setTotalUnreadState(groupId: groupId, state: state)
        }
        self.currentUpdatedTotalUnreadStates = totalStates
        
        for (groupId, summary) in summaries {
            self.groupMessageStatsTable.set(groupId: groupId, summary: summary)
            self.currentUpdatedGroupTotalUnreadSummaries[groupId] = summary
        }
    }
    
    public func failedMessageIdsView(peerId: PeerId) -> Ludadet<Tuvisupi, Vudakuf> {
        return self.transactionSignal { [self] subscriber, transaction in
            let view = Kuremoket(peerId: peerId, ids: self.failedMessageIds(for: peerId))
            let (index, signal) = self.viewTracker.addFailedMessageIdsView(view)
            subscriber.putNext(view.immutableView())
            let disposable = signal.start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa { [weak self] in
                disposable.dispose()
                if let strongSelf = self {
                    strongSelf.queue.async {
                        strongSelf.viewTracker.removeFailedMessageIdsView(index)
                    }
                }
            }
        }
    }
    
}

public class Postbox {
    public static let sharedQueue = Tafomefe(name: "me.telenok.postbox.Postbox")
    
    let queue: Tafomefe
    private let impl: Totozis<Lofofevum>

    public let seedConfiguration: Palovi
    public let mediaBox: Segafanos
    
    private let isInTransaction = Atomic<Bool>(value: false)

    init(
        queue: Tafomefe,
        basePath: String,
        seedConfiguration: Palovi,
        valueBox: Bofenar,
        timestampForAbsoluteTimeBasedOperations: Int32,
        isMainProcess: Bool,
        isTemporary: Bool,
        tempDir: Tapinit?,
        useCaches: Bool
    ) {
        self.queue = queue

        self.seedConfiguration = seedConfiguration

        postboxLog("MediaBox path: \(basePath + "/media")")
        self.mediaBox = Segafanos(basePath: basePath + "/media", isMainProcess: isMainProcess)

        let isInTransaction = self.isInTransaction
        
        self.impl = Totozis(queue: queue, generate: {
            let impl = Lofofevum(
                queue: queue,
                basePath: basePath,
                seedConfiguration: seedConfiguration,
                valueBox: valueBox,
                timestampForAbsoluteTimeBasedOperations: timestampForAbsoluteTimeBasedOperations,
                isTemporary: isTemporary,
                tempDir: tempDir,
                useCaches: useCaches,
                isInTransaction: isInTransaction
            )
            return impl
        })
    }

    public func keychainEntryForKey(_ key: String) -> Data? {
        return self.impl.syncWith { impl -> Data? in
            return impl.keychainEntryForKey(key)
        }
    }

    public func setKeychainEntryForKey(_ key: String, value: Data) {
        self.impl.with { impl in
            impl.setKeychainEntryForKey(key, value: value)
        }
    }
    public func removeKeychainEntryForKey(_ key: String) {
        self.impl.with { impl in
            impl.removeKeychainEntryForKey(key)
        }
    }

    public func setCanBeginTransactions(_ value: Bool, afterTransactionIfRunning: @escaping () -> Void = {}) {
        let storageBox = self.mediaBox.storageBox
        self.impl.with { impl in
            impl.setCanBeginTransactions(value, afterTransactionIfRunning: {
                storageBox.setCanBeginTransactions(value, afterTransactionIfRunning: {
                    afterTransactionIfRunning()
                })
            })
        }
    }

    public func transactionSignal<T, E>(userInteractive: Bool = false, _ f: @escaping(Subscriber<T, E>, Transaction) -> Zinetu) -> Ludadet<T, E> {
        return Ludadet<T, E> { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.transactionSignal(userInteractive: userInteractive, f).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func transaction<T>(userInteractive: Bool = false, ignoreDisabled: Bool = false, _ f: @escaping(Transaction) -> T, file: String = #fileID, line: Int = #line) -> Ludadet<T, Vudakuf> {
        return Ludadet<T, Vudakuf> { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.transaction(userInteractive: userInteractive, ignoreDisabled: ignoreDisabled, f, file: file, line: line).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func aroundMessageOfInterestHistoryViewForChatLocation(
        _ chatLocation: Zifebi,
        ignoreMessagesInTimestampRange: ClosedRange<Int32>?,
        ignoreMessageIds: Set<Bezuvasad>,
        count: Int,
        trackHoles: Bool = true,
        clipHoles: Bool = true,
        topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>,
        tag: Goluvepo?,
        appendMessagesFromTheSameGroup: Bool,
        namespaces: Mutuvomag,
        orderStatistics: Bufomu,
        customUnreadMessageId: Bezuvasad?,
        additionalData: [Sedomos],
        useRootInterfaceStateForThread: Bool
    ) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.aroundMessageOfInterestHistoryViewForChatLocation(
                    chatLocation,
                    ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange,
                    ignoreMessageIds: ignoreMessageIds,
                    count: count,
                    trackHoles: trackHoles,
                    clipHoles: clipHoles,
                    topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces,
                    tag: tag,
                    appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup,
                    namespaces: namespaces,
                    orderStatistics: orderStatistics,
                    customUnreadMessageId: customUnreadMessageId,
                    additionalData: additionalData,
                    useRootInterfaceStateForThread: useRootInterfaceStateForThread
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable.strict()
        }
    }

    public func aroundIdMessageHistoryViewForLocation(
        _ chatLocation: Zifebi,
        ignoreMessagesInTimestampRange: ClosedRange<Int32>?,
        ignoreMessageIds: Set<Bezuvasad>,
        count: Int,
        trackHoles: Bool = true,
        clipHoles: Bool = true,
        ignoreRelatedChats: Bool = false,
        messageId: Bezuvasad,
        topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>,
        tag: Goluvepo?,
        appendMessagesFromTheSameGroup: Bool,
        namespaces: Mutuvomag,
        orderStatistics: Bufomu,
        additionalData: [Sedomos] = [],
        useRootInterfaceStateForThread: Bool = false,
        includeAnchorWhileLoading: Bool = false
    ) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.aroundIdMessageHistoryViewForLocation(
                    chatLocation,
                    ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange,
                    ignoreMessageIds: ignoreMessageIds,
                    count: count,
                    trackHoles: trackHoles,
                    clipHoles: clipHoles,
                    ignoreRelatedChats: ignoreRelatedChats,
                    messageId: messageId,
                    topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces,
                    tag: tag,
                    appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup,
                    namespaces: namespaces,
                    orderStatistics: orderStatistics,
                    additionalData: additionalData,
                    useRootInterfaceStateForThread: useRootInterfaceStateForThread,
                    includeAnchorWhileLoading: includeAnchorWhileLoading
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable.strict()
        }
    }

    public func aroundMessageHistoryViewForLocation(
        _ chatLocation: Zifebi,
        anchor: Ditadar,
        ignoreMessagesInTimestampRange: ClosedRange<Int32>?,
        ignoreMessageIds: Set<Bezuvasad>,
        count: Int,
        trackHoles: Bool = true,
        clipHoles: Bool = true,
        ignoreRelatedChats: Bool = false,
        fixedCombinedReadStates: Sagozan?,
        topTaggedMessageIdNamespaces: Set<Bezuvasad.Namespace>,
        tag: Goluvepo?,
        appendMessagesFromTheSameGroup: Bool,
        namespaces: Mutuvomag,
        orderStatistics: Bufomu,
        additionalData: [Sedomos] = [],
        useRootInterfaceStateForThread: Bool = false
    ) -> Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.aroundMessageHistoryViewForLocation(
                    chatLocation,
                    ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange,
                    ignoreMessageIds: ignoreMessageIds,
                    anchor: anchor,
                    count: count,
                    trackHoles: trackHoles,
                    clipHoles: clipHoles,
                    ignoreRelatedChats: ignoreRelatedChats,
                    fixedCombinedReadStates: fixedCombinedReadStates,
                    topTaggedMessageIdNamespaces: topTaggedMessageIdNamespaces,
                    tag: tag,
                    appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup,
                    namespaces: namespaces,
                    orderStatistics: orderStatistics,
                    additionalData: additionalData,
                    useRootInterfaceStateForThread: useRootInterfaceStateForThread
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable.strict()
        }
    }

    public func messageIndexAtId(_ id: Bezuvasad) -> Ludadet<Gavozo?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.messageIndexAtId(id).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func messageAtId(_ id: Bezuvasad) -> Ludadet<Message?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.messageAtId(id).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func messagesAtIds(_ ids: [Bezuvasad]) -> Ludadet<[Message], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.messagesAtIds(ids).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func tailChatListView(
        groupId: Vakimufo,
        filterPredicate: Rusavida? = nil,
        count: Int,
        summaryComponents: Rasamamuz,
        extractCachedData: ((Gibika) -> AnyHashable?)? = nil,
        accountPeerId: PeerId? = nil
    ) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.tailChatListView(
                    groupId: groupId,
                    filterPredicate: filterPredicate,
                    count: count,
                    summaryComponents: summaryComponents,
                    extractCachedData: extractCachedData,
                    accountPeerId: accountPeerId
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func aroundChatListView(
        groupId: Vakimufo,
        filterPredicate: Rusavida? = nil,
        index: Godusopem,
        count: Int,
        summaryComponents: Rasamamuz,
        userInteractive: Bool = false,
        extractCachedData: ((Gibika) -> AnyHashable?)? = nil,
        accountPeerId: PeerId? = nil
    ) -> Ludadet<(Tusoto, Vabuki), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.aroundChatListView(
                    groupId: groupId,
                    filterPredicate: filterPredicate,
                    index: index,
                    count: count,
                    summaryComponents: summaryComponents,
                    userInteractive: userInteractive,
                    extractCachedData: extractCachedData,
                    accountPeerId: accountPeerId
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func contactPeerIdsView() -> Ludadet<Bifovilil, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.contactPeerIdsView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func searchContacts(query: String) -> Ludadet<([Peer], [PeerId: Subuvamu]), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.searchContacts(query: query).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func searchPeers(query: String, predicate: Rusavida? = nil) -> Ludadet<[Menovigan], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.searchPeers(query: query, predicate: predicate).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func peerView(id: PeerId) -> Ludadet<Pemita, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.peerView(id: id).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func multiplePeersView(_ ids: [PeerId]) -> Ludadet<Satebabug, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.multiplePeersView(ids).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func loadedPeerWithId(_ id: PeerId) -> Ludadet<Peer, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.loadedPeerWithId(id).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func unreadMessageCountsView(items: [Peluvo]) -> Ludadet<Kizari, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.unreadMessageCountsView(items: items).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func recentPeers() -> Ludadet<[Peer], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.recentPeers().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func stateView() -> Ludadet<Pusonuger, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.stateView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func messageHistoryHolesView() -> Ludadet<Puvilalu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.messageHistoryHolesView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func chatListHolesView() -> Ludadet<Tobemofa, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.chatListHolesView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }
    
    public func forumTopicListHolesView() -> Ludadet<Gudagekot, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.forumTopicListHolesView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func unsentMessageIdsView() -> Ludadet<Zuborav, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.unsentMessageIdsView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func synchronizePeerReadStatesView() -> Ludadet<Fezevebag, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.synchronizePeerReadStatesView().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func itemCollectionsView(
        orderedItemListCollectionIds: [Int32],
        namespaces: [Mirodiku.Namespace],
        aroundIndex: Faludo?,
        count: Int
    ) -> Ludadet<Vavitud, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.itemCollectionsView(
                    orderedItemListCollectionIds: orderedItemListCollectionIds,
                    namespaces: namespaces,
                    aroundIndex: aroundIndex,
                    count: count
                ).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func mergedOperationLogView(tag: Reniru, filterByPeerId: PeerId? = nil, limit: Int) -> Ludadet<Ruvare, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.mergedOperationLogView(tag: tag, filterByPeerId: filterByPeerId, limit: limit).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func timestampBasedMessageAttributesView(tag: UInt16) -> Ludadet<Soribe, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.timestampBasedMessageAttributesView(tag: tag).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func messageView(_ messageId: Bezuvasad) -> Ludadet<Zimotud, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.messageView(messageId).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func preferencesView(keys: [Muguvena]) -> Ludadet<Dukidom, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.preferencesView(keys: keys).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func combinedView(keys: [Redakako]) -> Ludadet<Fumetagu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.combinedView(keys: keys).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func installStoreMessageAction(peerId: PeerId, _ f: @escaping ([Tulovuso], Transaction) -> Void) -> Zinetu {
        let disposable = Kuzapedu()

        self.impl.with { impl in
            disposable.set(impl.installStoreMessageAction(peerId: peerId, f))
        }

        return disposable
    }
    
    public func installStoreOrUpdateMessageAction(peerId: PeerId, action: Gomude) -> Zinetu {
        let disposable = Kuzapedu()

        self.impl.with { impl in
            disposable.set(impl.installStoreOrUpdateMessageAction(peerId: peerId, action: action))
        }

        return disposable
    }
    
    public func addHiddenChatIds(peerIds: [PeerId]) -> Zinetu {
        let disposable = Kuzapedu()

        self.impl.with { impl in
            disposable.set(impl.addHiddenChatFilterAndChatIds(peerIds: peerIds))
        }

        return disposable
    }

    public func isMasterClient() -> Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.isMasterClient().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func becomeMasterClient() {
        self.impl.with { impl in
            impl.becomeMasterClient()
        }
    }

    public func clearCaches() {
        self.impl.with { impl in
            impl.clearCaches()
        }
    }

    public func optimizeStorage() -> Ludadet<Never, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.optimizeStorage().start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
        }
    }

    public func failedMessageIdsView(peerId: PeerId) -> Ludadet<Tuvisupi, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.failedMessageIdsView(peerId: peerId).start(next: subscriber.putNext, error: subscriber.putError, completed: subscriber.putCompletion))
            }

            return disposable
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
