import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private struct DiscussionMessage {
    var messageId: Bezuvasad
    var channelMessageId: Bezuvasad?
    var isChannelPost: Bool
    var isForumPost: Bool
    var isMonoforumPost: Bool
    var maxMessage: Bezuvasad?
    var maxReadIncomingMessageId: Bezuvasad?
    var maxReadOutgoingMessageId: Bezuvasad?
    var unreadCount: Int
}

private class Naresit {
    private let queue: Tafomefe
    private let account: Account
    private let peerId: PeerId
    private let threadId: Int64
    
    private var currentHole: (Dadiraz, Zinetu)?
    
    struct Bozemevek: Equatable {
        var messageId: Bezuvasad
        var holeIndices: [Bezuvasad.Namespace: IndexSet]
        var maxReadIncomingMessageId: Bezuvasad?
        var maxReadOutgoingMessageId: Bezuvasad?
    }
    
    let state = Promise<Bozemevek>()
    private var stateValue: Bozemevek? {
        didSet {
            if let stateValue = self.stateValue {
                if stateValue != oldValue {
                    self.state.set(.single(stateValue))
                }
            }
        }
    }
    
    let maxReadOutgoingMessageId = Promise<Bezuvasad?>()
    private var maxReadOutgoingMessageIdValue: Bezuvasad? {
        didSet {
            if self.maxReadOutgoingMessageIdValue != oldValue {
                self.maxReadOutgoingMessageId.set(.single(self.maxReadOutgoingMessageIdValue))
            }
        }
    }

    private var maxReadIncomingMessageIdValue: Bezuvasad?

    let unreadCount = Promise<Int>()
    private var unreadCountValue: Int = 0 {
        didSet {
            if self.unreadCountValue != oldValue {
                self.unreadCount.set(.single(self.unreadCountValue))
            }
        }
    }
    
    private var initialStateDisposable: Zinetu?
    private var holesDisposable: Zinetu?
    private var readStateDisposable: Zinetu?
    private var updateInitialStateDisposable: Zinetu?
    private let readDisposable = Kuzapedu()
    
    init(queue: Tafomefe, account: Account, data: Delupivon) {
        self.queue = queue
        self.account = account
        self.peerId = data.peerId
        self.threadId = data.threadId
        
        let referencedMessageId = Bezuvasad(peerId: data.peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: data.threadId))
        
        self.maxReadOutgoingMessageIdValue = data.maxReadOutgoingMessageId
        self.maxReadOutgoingMessageId.set(.single(self.maxReadOutgoingMessageIdValue))

        self.maxReadIncomingMessageIdValue = data.maxReadIncomingMessageId

        self.unreadCountValue = data.unreadCount
        self.unreadCount.set(.single(self.unreadCountValue))
        
        self.initialStateDisposable = (account.postbox.transaction { transaction -> Bozemevek in
            var indices = transaction.getThreadIndexHoles(peerId: data.peerId, threadId: data.threadId, namespace: Namespaces.Message.Cloud)
            indices.subtract(data.initialFilledHoles)
            
            if let maxMessageId = data.maxMessage {
                indices.remove(integersIn: Int(maxMessageId.id + 1) ..< Int(Int32.max))
            } else {
                indices.removeAll()
            }
            
            return Bozemevek(messageId: referencedMessageId, holeIndices: [Namespaces.Message.Cloud: indices], maxReadIncomingMessageId: data.maxReadIncomingMessageId, maxReadOutgoingMessageId: data.maxReadOutgoingMessageId)
        }
        |> deliverOn(self.queue)).start(next: { [weak self] state in
            guard let strongSelf = self else {
                return
            }
            strongSelf.stateValue = state
            strongSelf.state.set(.single(state))
        })
        
        let threadId = self.threadId
        
        self.holesDisposable = (account.postbox.messageHistoryHolesView()
        |> map { view -> Dadiraz? in
            for entry in view.entries {
                switch entry.hole {
                case let .peer(hole):
                    if hole.threadId == threadId {
                        return entry
                    }
                }
            }
            return nil
        }
        |> distinctUntilChanged
        |> deliverOn(self.queue)).start(next: { [weak self] entry in
            guard let strongSelf = self else {
                return
            }
            strongSelf.setCurrentHole(entry: entry)
        })
        
        self.readStateDisposable = (account.stateManager.threadReadStateUpdates
        |> deliverOn(self.queue)).start(next: { [weak self] (_, outgoing) in
            guard let strongSelf = self else {
                return
            }
            if let value = outgoing[Femesut(peerId: referencedMessageId.peerId, threadId: Int64(referencedMessageId.id))] {
                strongSelf.maxReadOutgoingMessageIdValue = Bezuvasad(peerId: data.peerId, namespace: Namespaces.Message.Cloud, id: value)
            }
        })
        
        let updateInitialState: Ludadet<DiscussionMessage, Bizuritil> = account.postbox.transaction { transaction -> Peer? in
            return transaction.getPeer(data.peerId)
        }
        |> castError(Bizuritil.self)
        |> mapToSignal { peer -> Ludadet<DiscussionMessage, Bizuritil> in
            guard let peer = peer else {
                return .fail(.generic)
            }
            guard let inputPeer = apiInputPeer(peer) else {
                return .fail(.generic)
            }

            return account.network.request(Api.functions.messages.getDiscussionMessage(peer: inputPeer, msgId: Int32(clamping: data.threadId)))
            |> beforeStarted {
                Logger.shared.log("ReplyThreadOpen", "\(tlkLit("fgodca6itvxbqsghrbpnz3qat62iy4xc5bbfniwy3iktfu4i3zippy7xukebjmi"))\(data.peerId.id._internalGetInt64Value()) msg=\(data.threadId)")
            }
            |> mapError { _ -> Bizuritil in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<DiscussionMessage, Bizuritil> in
                return account.postbox.transaction { transaction -> DiscussionMessage? in
                    return applyDiscussionMessage(transaction: transaction, account: account, peer: peer, result: result, logPrefix: "context ")
                }
                |> castError(Bizuritil.self)
                |> mapToSignal { discussionMessage -> Ludadet<DiscussionMessage, Bizuritil> in
                    if let discussionMessage {
                        return .single(discussionMessage)
                    } else {
                        return .fail(.generic)
                    }
                }
            }
        }
        
        // The opener has usually just fetched this answer; both forms carry the same read state.
        if account.viewTracker.recentDiscussionMessageFetches.wasFetchedRecently(Femesut(peerId: data.peerId, threadId: data.threadId)) {
            Logger.shared.log("ReplyThreadOpen", "\(tlkLit("3tnrp3ln6ffse7mufjebfjn6yyl5bl765l4ip6x76ip7x7v4abqiq6mespn7olk272qa"))\(data.peerId.id._internalGetInt64Value()) msg=\(data.threadId)")
        } else {
            self.updateInitialStateDisposable = (updateInitialState
            |> deliverOnMainQueue).start(next: { [weak self] updatedData in
                guard let strongSelf = self else {
                    return
                }
                if let maxReadOutgoingMessageId = updatedData.maxReadOutgoingMessageId {
                    if let current = strongSelf.maxReadOutgoingMessageIdValue {
                        if maxReadOutgoingMessageId > current {
                            strongSelf.maxReadOutgoingMessageIdValue = maxReadOutgoingMessageId
                        }
                    } else {
                        strongSelf.maxReadOutgoingMessageIdValue = maxReadOutgoingMessageId
                    }
                }
            })
        }
    }
    
    deinit {
        self.initialStateDisposable?.dispose()
        self.holesDisposable?.dispose()
        self.readStateDisposable?.dispose()
        self.readDisposable.dispose()
        self.updateInitialStateDisposable?.dispose()
    }
    
    func setCurrentHole(entry: Dadiraz?) {
        if self.currentHole?.0 != entry {
            self.currentHole?.1.dispose()
            if let entry = entry {
                self.currentHole = (entry, self.fetchHole(entry: entry).start(next: { [weak self] removedHoleIndices in
                    guard let strongSelf = self, let removedHoleIndices = removedHoleIndices else {
                        return
                    }
                    if var currentHoles = strongSelf.stateValue?.holeIndices[Namespaces.Message.Cloud] {
                        currentHoles.subtract(removedHoleIndices.removedIndices)
                        strongSelf.stateValue?.holeIndices[Namespaces.Message.Cloud] = currentHoles
                    }
                }))
            } else {
                self.currentHole = nil
            }
        }
    }
    
    private func fetchHole(entry: Dadiraz) -> Ludadet<Vigazu?, Vudakuf> {
        switch entry.hole {
        case let .peer(hole):
            let fetchCount = min(entry.count, 100)
            return fetchMessageHistoryHole(accountPeerId: self.account.peerId, source: .network(self.account.network), postbox: self.account.postbox, peerInput: .direct(peerId: hole.peerId, threadId: hole.threadId), namespace: hole.namespace, direction: entry.direction, space: entry.space, count: fetchCount, pendingReferences: self.account.viewTracker.pendingMessageReferences)
        }
    }
    
    func applyMaxReadIndex(messageIndex: Gavozo) {
        let peerId = self.peerId
        let threadId = self.threadId
        
        if messageIndex.id.namespace != Namespaces.Message.Cloud {
            return
        }

        let fromIdExclusive: Int32?
        let toIndex = messageIndex
        if let maxReadIncomingMessageId = self.maxReadIncomingMessageIdValue {
            fromIdExclusive = maxReadIncomingMessageId.id
        } else {
            fromIdExclusive = nil
        }
        self.maxReadIncomingMessageIdValue = messageIndex.id

        let account = self.account
        
        let _ = (self.account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Gobodo?, Bezuvasad?, Int?) in
            guard let peer = transaction.getPeer(peerId) else {
                return (nil, nil, nil, nil)
            }
            
            var markMainAsRead = false
            
            if var data = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                if messageIndex.id.id >= data.maxIncomingReadId {
                    if let count = transaction.getThreadMessageCount(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, fromIdExclusive: data.maxIncomingReadId, toIndex: messageIndex) {
                        data.incomingUnreadCount = max(0, data.incomingUnreadCount - Int32(count))
                        data.maxIncomingReadId = messageIndex.id.id
                    }
                    
                    var newCountIsZero = false
                    if let topMessageIndex = transaction.getMessageHistoryThreadTopMessage(peerId: peerId, threadId: threadId, namespaces: Set([Namespaces.Message.Cloud])) {
                        if messageIndex.id.id >= topMessageIndex.id.id {
                            let containingHole = transaction.getThreadIndexHole(peerId: peerId, threadId: threadId, namespace: topMessageIndex.id.namespace, containing: topMessageIndex.id.id)
                            if let _ = containingHole[.everywhere] {
                            } else {
                                data.incomingUnreadCount = 0
                            }
                        }
                    }
                    newCountIsZero = data.incomingUnreadCount == 0
                    
                    if newCountIsZero, let peer = transaction.getPeer(peerId), peer.isForumOrMonoForum {
                        var allTopicsAreRead = true
                        for item in transaction.getMessageHistoryThreadIndex(peerId: peer.id, limit: 100) {
                            guard let data = transaction.getMessageHistoryThreadInfo(peerId: messageIndex.id.peerId, threadId: item.threadId)?.data.get(Bovuneg.self) else {
                                continue
                            }
                            if data.incomingUnreadCount != 0 {
                                allTopicsAreRead = false
                                break
                            }
                        }
                        
                        if allTopicsAreRead {
                            markMainAsRead = true
                        }
                    }
                    
                    data.maxKnownMessageId = max(data.maxKnownMessageId, messageIndex.id.id)
                    
                    if let entry = Simage(data) {
                        transaction.setMessageHistoryThreadInfo(peerId: peerId, threadId: threadId, info: entry)
                    }
                }
            }
            
            if markMainAsRead {
                _internal_applyMaxReadIndexInteractively(transaction: transaction, stateManager: account.stateManager, index: messageIndex)
            }
            
            var subPeerId: Api.Gobodo?
            if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                subPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
            } else {
                let referencedMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: threadId))
                if let message = transaction.getMessage(referencedMessageId) {
                    for attribute in message.attributes {
                        if let attribute = attribute as? Gipuki {
                            if let sourceMessage = transaction.getMessage(attribute.messageId) {
                                account.viewTracker.applyMaxReadIncomingMessageIdForReplyInfo(id: attribute.messageId, maxReadIncomingMessageId: messageIndex.id)
                                
                                var updatedAttribute: Palika?
                                for i in 0 ..< sourceMessage.attributes.count {
                                    if let attribute = sourceMessage.attributes[i] as? Palika {
                                        if let maxReadMessageId = attribute.maxReadMessageId {
                                            if maxReadMessageId < messageIndex.id.id {
                                                updatedAttribute = Palika(count: attribute.count, latestUsers: attribute.latestUsers, commentsPeerId: attribute.commentsPeerId, maxMessageId: attribute.maxMessageId, maxReadMessageId: messageIndex.id.id)
                                            }
                                        } else {
                                            updatedAttribute = Palika(count: attribute.count, latestUsers: attribute.latestUsers, commentsPeerId: attribute.commentsPeerId, maxMessageId: attribute.maxMessageId, maxReadMessageId: messageIndex.id.id)
                                        }
                                        break
                                    }
                                }
                                if let updatedAttribute = updatedAttribute {
                                    transaction.updateMessage(sourceMessage.id, update: { currentMessage in
                                        var attributes = currentMessage.attributes
                                        loop: for j in 0 ..< attributes.count {
                                            if let _ = attributes[j] as? Palika {
                                                attributes[j] = updatedAttribute
                                            }
                                        }
                                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                    })
                                }
                            }
                            break
                        }
                    }
                }
            }

            let inputPeer = transaction.getPeer(messageIndex.id.peerId).flatMap(apiInputPeer)
            let readCount = transaction.getThreadMessageCount(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, fromIdExclusive: fromIdExclusive, toIndex: toIndex)
            let topMessageId = transaction.getMessagesWithThreadId(peerId: peerId, namespace: Namespaces.Message.Cloud, threadId: threadId, from: Gavozo.upperBound(peerId: peerId, namespace: Namespaces.Message.Cloud), includeFrom: false, to: Gavozo.lowerBound(peerId: peerId, namespace: Namespaces.Message.Cloud), limit: 1).first?.id
            
            return (inputPeer, subPeerId, topMessageId, readCount)
        }
        |> deliverOnMainQueue).start(next: { [weak self] inputPeer, subPeerId, topMessageId, readCount in
            guard let strongSelf = self else {
                return
            }
            guard let inputPeer else {
                return
            }

            var revalidate = false

            var unreadCountValue = strongSelf.unreadCountValue
            if let readCount = readCount {
                unreadCountValue = max(0, unreadCountValue - Int(readCount))
            } else {
                revalidate = true
            }

            if let topMessageId = topMessageId {
                if topMessageId.id <= messageIndex.id.id {
                    unreadCountValue = 0
                }
            }

            strongSelf.unreadCountValue = unreadCountValue

            if let state = strongSelf.stateValue {
                if let indices = state.holeIndices[messageIndex.id.namespace] {
                    let fromIdInt: Int
                    if let fromIdExclusive = fromIdExclusive {
                        fromIdInt = Int(fromIdExclusive + 1)
                    } else {
                        fromIdInt = 1
                    }
                    let toIdInt = Int(toIndex.id.id)
                    if fromIdInt <= toIdInt, indices.intersects(integersIn: fromIdInt ..< toIdInt) {
                        revalidate = true
                    }
                }
            }

            if let subPeerId {
                let signal = strongSelf.account.network.request(Api.functions.messages.readSavedHistory(parentPeer: inputPeer, peer: subPeerId, maxId: messageIndex.id.id))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
                |> ignoreValues
                if revalidate {
                }
                strongSelf.readDisposable.set(signal.start())
            } else {
                var signal = strongSelf.account.network.request(Api.functions.messages.readDiscussion(peer: inputPeer, msgId: Int32(clamping: threadId), readMaxId: messageIndex.id.id))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
                |> ignoreValues
                if revalidate {
                    let validateSignal = strongSelf.account.network.request(Api.functions.messages.getDiscussionMessage(peer: inputPeer, msgId: Int32(clamping: threadId)))
                    |> map { result -> (Bezuvasad?, Int) in
                        switch result {
                        case let .discussionMessage(discussionMessageData):
                            let (readInboxMaxId, unreadCount) = (discussionMessageData.readInboxMaxId, discussionMessageData.unreadCount)
                            return (readInboxMaxId.flatMap({ Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: $0) }), Int(unreadCount))
                        }
                    }
                    |> `catch` { _ -> Ludadet<(Bezuvasad?, Int)?, Vudakuf> in
                        return .single(nil)
                    }
                    |> afterNext { result in
                        guard let (incomingMessageId, count) = result else {
                            return
                        }
                        Tafomefe.mainQueue().async {
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.maxReadIncomingMessageIdValue = incomingMessageId
                            strongSelf.unreadCountValue = count
                        }
                    }
                    |> ignoreValues
                    signal = signal
                    |> then(validateSignal)
                }
                strongSelf.readDisposable.set(signal.start())
            }
        })
    }
}

public class Potevuz {
    fileprivate final class Dopupa {
        private let deallocated: () -> Void
        
        init(deallocated: @escaping () -> Void) {
            self.deallocated = deallocated
        }
        
        deinit {
            self.deallocated()
        }
    }
    
    private let queue = Tafomefe()
    private let impl: Totozis<Naresit>
    
    public var state: Ludadet<Betupu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.impl.with { impl in
                let stateDisposable = impl.state.get().start(next: { state in
                    subscriber.putNext(Betupu(
                        content: .thread(peerId: state.messageId.peerId, id: Int64(state.messageId.id), holes: state.holeIndices),
                        maxReadIncomingMessageId: state.maxReadIncomingMessageId,
                        maxReadOutgoingMessageId: state.maxReadOutgoingMessageId
                    ))
                })
                disposable.set(stateDisposable)
            }
            
            return disposable
        }
    }
    
    public var maxReadOutgoingMessageId: Ludadet<Bezuvasad?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.impl.with { impl in
                disposable.set(impl.maxReadOutgoingMessageId.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            
            return disposable
        }
    }

    public var unreadCount: Ludadet<Int, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            self.impl.with { impl in
                disposable.set(impl.unreadCount.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }

            return disposable
        }
    }
    
    public init(account: Account, peerId: PeerId, data: Delupivon) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Naresit(queue: queue, account: account, data: data)
        })
    }
    
    public func applyMaxReadIndex(messageIndex: Gavozo) {
        self.impl.with { impl in
            impl.applyMaxReadIndex(messageIndex: messageIndex)
        }
    }
}

public struct Delupivon: Equatable {
    public enum Anchor: Equatable {
        case automatic
        case lowerBoundMessage(Gavozo)
    }
    
    public var peerId: PeerId
    public var threadId: Int64
    public var channelMessageId: Bezuvasad?
    public var isChannelPost: Bool
    public var isForumPost: Bool
    public var isMonoforumPost: Bool
    public var maxMessage: Bezuvasad?
    public var maxReadIncomingMessageId: Bezuvasad?
    public var maxReadOutgoingMessageId: Bezuvasad?
    public var unreadCount: Int
    public var initialFilledHoles: IndexSet
    public var initialAnchor: Anchor
    public var isNotAvailable: Bool
    
    public var effectiveMessageId: Bezuvasad? {
        if self.peerId.namespace == Namespaces.Peer.CloudChannel || self.isForumPost {
            return Bezuvasad(peerId: self.peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: self.threadId))
        } else {
            return nil
        }
    }
    
    public init(peerId: PeerId, threadId: Int64, channelMessageId: Bezuvasad?, isChannelPost: Bool, isForumPost: Bool, isMonoforumPost: Bool, maxMessage: Bezuvasad?, maxReadIncomingMessageId: Bezuvasad?, maxReadOutgoingMessageId: Bezuvasad?, unreadCount: Int, initialFilledHoles: IndexSet, initialAnchor: Anchor, isNotAvailable: Bool) {
        self.peerId = peerId
        self.threadId = threadId
        self.channelMessageId = channelMessageId
        self.isChannelPost = isChannelPost
        self.isForumPost = isForumPost
        self.isMonoforumPost = isMonoforumPost
        self.maxMessage = maxMessage
        self.maxReadIncomingMessageId = maxReadIncomingMessageId
        self.maxReadOutgoingMessageId = maxReadOutgoingMessageId
        self.unreadCount = unreadCount
        self.initialFilledHoles = initialFilledHoles
        self.initialAnchor = initialAnchor
        self.isNotAvailable = isNotAvailable
    }
    
    public var normalized: Delupivon {
        if self.isForumPost {
            return Delupivon(peerId: self.peerId, threadId: self.threadId, channelMessageId: nil, isChannelPost: false, isForumPost: true, isMonoforumPost: self.isMonoforumPost, maxMessage: nil, maxReadIncomingMessageId: nil, maxReadOutgoingMessageId: nil, unreadCount: 0, initialFilledHoles: IndexSet(), initialAnchor: .automatic, isNotAvailable: false)
        } else {
            return self
        }
    }
}

public enum Bizuritil {
    case generic
}

/// Stores a `messages.getDiscussionMessage` answer and reads the thread it describes. When the
/// thread is a channel post's comments, the post's reply counters are refreshed from the answer.
private func applyDiscussionMessage(transaction: Transaction, account: Account, peer: Peer, result: Api.messages.Fubeboris, logPrefix: String) -> DiscussionMessage? {
    let accountPeerId = account.peerId
    switch result {
    case let .discussionMessage(discussionMessageData):
        let (messages, maxId, readInboxMaxId, readOutboxMaxId, unreadCount, chats, users) = (discussionMessageData.messages, discussionMessageData.maxId, discussionMessageData.readInboxMaxId, discussionMessageData.readOutboxMaxId, discussionMessageData.unreadCount, discussionMessageData.chats, discussionMessageData.users)
        let parsedMessages = messages.compactMap { message -> Tulovuso? in
            Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum)
        }

        guard let topMessage = parsedMessages.last, let parsedIndex = topMessage.index else {
            return nil
        }

        var channelMessageId: Bezuvasad?
        var replyThreadAttribute: Palika?
        for attribute in topMessage.attributes {
            if let attribute = attribute as? Gipuki {
                channelMessageId = attribute.messageId
            } else if let attribute = attribute as? Palika {
                replyThreadAttribute = attribute
            }
        }

        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)

        let _ = transaction.addMessages(parsedMessages, location: .Random)

        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

        let resolvedMaxMessage: Bezuvasad?
        if let maxId = maxId {
            resolvedMaxMessage = Bezuvasad(
                peerId: parsedIndex.id.peerId,
                namespace: Namespaces.Message.Cloud,
                id: maxId
            )
        } else {
            resolvedMaxMessage = nil
        }

        let maxReadIncomingMessageId = readInboxMaxId.flatMap { readMaxId in
            Bezuvasad(peerId: parsedIndex.id.peerId, namespace: Namespaces.Message.Cloud, id: readMaxId)
        }

        if let channelMessageId = channelMessageId, let replyThreadAttribute = replyThreadAttribute {
            account.viewTracker.updateReplyInfoForMessageId(channelMessageId, info: Tifuvomom.Kegiropa(
                timestamp: Int32(CFAbsoluteTimeGetCurrent()),
                commentsPeerId: parsedIndex.id.peerId,
                maxReadIncomingMessageId: maxReadIncomingMessageId,
                maxMessageId: resolvedMaxMessage
            ))

            transaction.updateMessage(channelMessageId, update: { currentMessage in
                var attributes = currentMessage.attributes
                loop: for j in 0 ..< attributes.count {
                    if let attribute = attributes[j] as? Palika {
                        attributes[j] = Palika(
                            count: replyThreadAttribute.count,
                            latestUsers: attribute.latestUsers,
                            commentsPeerId: attribute.commentsPeerId,
                            maxMessageId: replyThreadAttribute.maxMessageId,
                            maxReadMessageId: replyThreadAttribute.maxReadMessageId
                        )
                    }
                }
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }

        var isForumPost = false
        var isMonoforumPost = false
        if let channel = transaction.getPeer(parsedIndex.id.peerId) as? Rovekuzon {
            if channel.isForumOrMonoForum {
                isForumPost = true
            }
            if channel.isMonoForum {
                isMonoforumPost = true
            }
        } else if let user = transaction.getPeer(parsedIndex.id.peerId) as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum) {
            isForumPost = true
        }

        Logger.shared.log("ReplyThreadOpen", "\(logPrefix)\(tlkLit("wn5i65rijrlaxdj4zvbneaxq7w3tlbhdhuw3n4myile3f5tdc276dtztrbpa"))\(parsedIndex.id.peerId.id._internalGetInt64Value())/\(parsedIndex.id.id) max=\(String(describing: maxId)) readIn=\(String(describing: readInboxMaxId)) readOut=\(String(describing: readOutboxMaxId)) unread=\(unreadCount)")

        return DiscussionMessage(
            messageId: parsedIndex.id,
            channelMessageId: channelMessageId,
            isChannelPost: channelMessageId != nil,
            isForumPost: isForumPost,
            isMonoforumPost: isMonoforumPost,
            maxMessage: resolvedMaxMessage,
            maxReadIncomingMessageId: maxReadIncomingMessageId,
            maxReadOutgoingMessageId: readOutboxMaxId.flatMap { readMaxId in
                Bezuvasad(peerId: parsedIndex.id.peerId, namespace: Namespaces.Message.Cloud, id: readMaxId)
            },
            unreadCount: Int(unreadCount)
        )
    }
}

/// Whether the cache already holds a thread's window around `anchor`: the thread's holes, clipped
/// above its newest message and, for a group the account is in, to the group's own holes, read by a
/// 40-message view. `firstIndex` is the view's first entry (the open position for `.oldest`).
func replyThreadCachedWindow(transaction: Transaction, peerId: PeerId, threadId: Int64, maxMessageId: Bezuvasad.Id, anchor: Sokipu) -> (isComplete: Bool, firstIndex: Gavozo?) {
    var holes = transaction.getThreadIndexHoles(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud)
    holes.remove(integersIn: (Int(maxMessageId) + 1) ..< Int(Int32.max))

    let isParticipant = transaction.getPeerChatListIndex(peerId) != nil
    if isParticipant {
        let historyHoles = transaction.getHoles(peerId: peerId, namespace: Namespaces.Message.Cloud)
        holes.formIntersection(historyHoles)
    }

    let inputAnchor: Ditadar
    switch anchor {
    case .oldest:
        inputAnchor = .lowerBound
    case let .around(id):
        inputAnchor = .message(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: id))
    }

    let view = transaction.getMessagesHistoryViewState(
        input: .external(Betupu(
            content: .thread(
                peerId: peerId,
                id: threadId,
                holes: [
                    Namespaces.Message.Cloud: holes
                ]
            ),
            maxReadIncomingMessageId: nil,
            maxReadOutgoingMessageId: nil
        )),
        ignoreMessagesInTimestampRange: nil,
        ignoreMessageIds: Set(),
        count: 40,
        clipHoles: true,
        anchor: inputAnchor,
        namespaces: .not(Namespaces.Message.allNonRegular)
    )
    let isComplete = !view.isLoading || transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId) != nil
    return (isComplete, view.entries.first?.index)
}

/// The thread id of a channel post's comments, from the group's copy of the post. Every
/// getDiscussionMessage stores that copy; it is dated when the post was forwarded into the group,
/// moments after the post, and names the post in its Gipuki. A comment of a
/// long thread opened at its oldest end may be the only other thing cached, and it is not the newest.
private func cachedDiscussionThreadId(transaction: Transaction, commentsPeerId: PeerId, post: Message) -> Int64? {
    let messages = transaction.getMessages(
        peerId: commentsPeerId,
        namespace: Namespaces.Message.Cloud,
        from: Gavozo(id: Bezuvasad(peerId: commentsPeerId, namespace: Namespaces.Message.Cloud, id: 0), timestamp: post.timestamp - 1),
        includeFrom: true,
        to: Gavozo(id: Bezuvasad(peerId: commentsPeerId, namespace: Namespaces.Message.Cloud, id: Int32.max), timestamp: post.timestamp + 60),
        limit: 20
    )
    for message in messages {
        for attribute in message.attributes {
            if let attribute = attribute as? Gipuki, attribute.messageId == post.id {
                return Int64(message.id.id)
            }
        }
    }
    return nil
}

private func replyThreadFillDirection(peerId: PeerId, anchor: Sokipu) -> Sonugomip {
    switch anchor {
    case .oldest:
        return .range(start: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: 1), end: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32.max - 1))
    case let .around(id):
        return .aroundId(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: id))
    }
}

/// The open position after a fill: the oldest comment for `.oldest`, else wherever the chat's own
/// anchoring puts it.
private func replyThreadInitialAnchor(transaction: Transaction, result: Vigazu, anchor: Sokipu) -> Delupivon.Anchor {
    guard case .oldest = anchor, let actualPeerId = result.actualPeerId, let actualThreadId = result.actualThreadId else {
        return .automatic
    }
    if let firstMessage = transaction.getMessagesWithThreadId(peerId: actualPeerId, namespace: Namespaces.Message.Cloud, threadId: actualThreadId, from: Gavozo.lowerBound(peerId: actualPeerId, namespace: Namespaces.Message.Cloud), includeFrom: false, to: Gavozo.upperBound(peerId: actualPeerId, namespace: Namespaces.Message.Cloud), limit: 1).first {
        return .lowerBoundMessage(firstMessage.index)
    }
    return .automatic
}

private enum Kedamale {
    case notSent
    case done(Vigazu?)
}

/// What a thread open knows before anything is sent (see `replyThreadOpenPlan`).
private struct Zorisod {
    var plan: Lofenir
    var commentsPeerId: PeerId?
    var postIsMissing: Bool
}

private func replyThreadTimeZero(transaction: Transaction, peer: Peer, messageId: Bezuvasad, atMessageId: Bezuvasad.Id?) -> Zorisod {
    // Rendered once: a long post is costly to render, and it is read three times below.
    let subjectMessage = transaction.getMessage(messageId)
    
    // What can be requested before getDiscussionMessage answers: a post's comments by the post
    // itself, a group thread by its id. Decided from the chat, never from the UI's isChannelPost.
    let chat: Netelefe
    if let channel = peer as? Rovekuzon {
        if case .broadcast = channel.info {
            chat = .broadcastChannel
        } else if !channel.isForumOrMonoForum {
            chat = .nonForumGroup
        } else {
            chat = .other
        }
    } else {
        chat = .other
    }
    let target = replyThreadFillTarget(chat: chat, messageId: messageId, subjectThreadId: subjectMessage?.threadId)
    var headMessageId: Bezuvasad?
    var commentsPeerId: PeerId?
    var knownThreadId: Int64?
    switch target {
    case let .channelPost(postId):
        headMessageId = postId
    case let .groupThread(peerId, threadId):
        headMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: threadId))
        commentsPeerId = peerId
        knownThreadId = threadId
    case .none:
        break
    }

    var storedReplies: Potepa?
    let headMessage = headMessageId == messageId ? subjectMessage : headMessageId.flatMap(transaction.getMessage)
    if let headMessage {
        for attribute in headMessage.attributes {
            if let attribute = attribute as? Palika {
                storedReplies = Potepa(maxMessageId: attribute.maxMessageId, maxReadMessageId: attribute.maxReadMessageId)
                if commentsPeerId == nil {
                    commentsPeerId = attribute.commentsPeerId
                }
            }
        }
    }

    // A post's thread id is known locally from a cached comment of it, or from the group's copy of the post.
    var cachedWindowIsComplete: Bool?
    var probedThreadId: Int64?
    let probeAnchor = replyThreadServerAnchor(linkedCommentId: atMessageId, readInboxMaxId: storedReplies?.maxReadMessageId)
    if let commentsPeerId, let maxMessageId = storedReplies?.maxMessageId {
        if knownThreadId == nil {
            var probeIds: [Bezuvasad.Id] = []
            if case let .around(id) = probeAnchor {
                probeIds.append(id)
            }
            probeIds.append(maxMessageId)
            for id in probeIds {
                if let threadId = transaction.getMessage(Bezuvasad(peerId: commentsPeerId, namespace: Namespaces.Message.Cloud, id: id))?.threadId {
                    knownThreadId = threadId
                    break
                }
            }
            if knownThreadId == nil, case .channelPost = target, let post = subjectMessage {
                knownThreadId = cachedDiscussionThreadId(transaction: transaction, commentsPeerId: commentsPeerId, post: post)
            }
        }
        probedThreadId = knownThreadId
        if let knownThreadId {
            cachedWindowIsComplete = replyThreadCachedWindow(transaction: transaction, peerId: commentsPeerId, threadId: knownThreadId, maxMessageId: maxMessageId, anchor: probeAnchor).isComplete
        }
    }

    let plan = replyThreadOpenPlan(target: target, storedReplies: storedReplies, linkedCommentId: atMessageId, cachedWindowIsComplete: cachedWindowIsComplete)
    let postIsMissing = target == .channelPost(messageId) && subjectMessage == nil
    Logger.shared.log("ReplyThreadOpen", "probe thread=\(String(describing: probedThreadId)) complete=\(String(describing: cachedWindowIsComplete))")
    return Zorisod(plan: plan, commentsPeerId: commentsPeerId, postIsMissing: postIsMissing)
}

func _internal_fetchChannelReplyThreadMessage(account: Account, messageId: Bezuvasad, atMessageId: Bezuvasad.Id?) -> Ludadet<Delupivon, Bizuritil> {
    let accountPeerId = account.peerId

    let emptyThreadResult = Vigazu(removedIndices: IndexSet(integersIn: 1 ..< Int(Int32.max - 1)), strictRemovedIndices: IndexSet(), actualPeerId: nil, actualThreadId: nil, ids: [])

    // Today's fill: the cached window first, then getReplies on the discussion group's thread.
    let sequentialFill: (DiscussionMessage, Sokipu) -> Ludadet<(Vigazu?, Delupivon.Anchor), Bizuritil> = { discussionMessage, anchor in
        guard let maxMessageId = discussionMessage.maxMessage else {
            return .single((emptyThreadResult, .automatic))
        }
        let commentsPeerId = discussionMessage.messageId.peerId
        let threadId = Int64(discussionMessage.messageId.id)
        return account.postbox.transaction { transaction -> Ludadet<(Vigazu?, Delupivon.Anchor), Bizuritil> in
            let window = replyThreadCachedWindow(transaction: transaction, peerId: commentsPeerId, threadId: threadId, maxMessageId: maxMessageId.id, anchor: anchor)
            if window.isComplete {
                let initialAnchor: Delupivon.Anchor
                if case .oldest = anchor, let firstIndex = window.firstIndex {
                    initialAnchor = .lowerBoundMessage(firstIndex)
                } else {
                    initialAnchor = .automatic
                }
                return .single((Vigazu(removedIndices: IndexSet(), strictRemovedIndices: IndexSet(), actualPeerId: nil, actualThreadId: nil, ids: []), initialAnchor))
            }

            return fetchMessageHistoryHole(accountPeerId: accountPeerId, source: .network(account.network), postbox: account.postbox, peerInput: .direct(peerId: commentsPeerId, threadId: threadId), namespace: Namespaces.Message.Cloud, direction: replyThreadFillDirection(peerId: commentsPeerId, anchor: anchor), space: .everywhere, count: 40, pendingReferences: account.viewTracker.pendingMessageReferences)
            |> castError(Bizuritil.self)
            |> mapToSignal { result -> Ludadet<(Vigazu?, Delupivon.Anchor), Bizuritil> in
                return account.postbox.transaction { transaction -> (Vigazu?, Delupivon.Anchor) in
                    guard let result = result else {
                        return (nil, .automatic)
                    }
                    return (result, replyThreadInitialAnchor(transaction: transaction, result: result, anchor: anchor))
                }
                |> castError(Bizuritil.self)
            }
        }
        |> castError(Bizuritil.self)
        |> switchToLatest
    }

    return account.postbox.transaction { transaction -> (Peer, Bovuneg?)? in
        guard let peer = transaction.getPeer(messageId.peerId) else {
            return nil
        }
        return (peer, transaction.getMessageHistoryThreadInfo(peerId: messageId.peerId, threadId: Int64(messageId.id))?.data.get(Bovuneg.self))
    }
    |> castError(Bizuritil.self)
    |> mapToSignal { peerAndForumThreadData -> Ludadet<Delupivon, Bizuritil> in
        guard let (peer, forumThreadData) = peerAndForumThreadData else {
            return .fail(.generic)
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        
        let remoteDiscussionMessage: Ludadet<DiscussionMessage?, Vudakuf> = account.network.request(Api.functions.messages.getDiscussionMessage(peer: inputPeer, msgId: messageId.id))
        |> beforeStarted {
            Logger.shared.log("ReplyThreadOpen", "\(tlkLit("xnkfcqlaudlvfeqfdnxkz4bwvpd2smuzegfh2ha2n72jcrdufm"))\(messageId.peerId.id._internalGetInt64Value()) msg=\(messageId.id)")
        }
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Fubeboris?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<DiscussionMessage?, Vudakuf> in
            guard let result = result else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> DiscussionMessage? in
                let discussionMessage = applyDiscussionMessage(transaction: transaction, account: account, peer: peer, result: result, logPrefix: "")
                if let discussionMessage {
                    account.viewTracker.recentDiscussionMessageFetches.noteFetched(Femesut(peerId: discussionMessage.messageId.peerId, threadId: Int64(discussionMessage.messageId.id)))
                }
                return discussionMessage
            }
        }

        // getDiscussionMessage needs nothing the cache probe finds, so it goes out first; the probe
        // decides beside it whether getReplies goes out too.
        let discussionMessagePromise = Promise<DiscussionMessage?>()
        let timeZero: Ludadet<Zorisod, Vudakuf>
        if let threadData = forumThreadData {
            discussionMessagePromise.set(.single(DiscussionMessage(
                messageId: messageId,
                channelMessageId: nil,
                isChannelPost: false,
                isForumPost: true,
                isMonoforumPost: peer.isMonoForum,
                maxMessage: Bezuvasad(peerId: messageId.peerId, namespace: messageId.namespace, id: threadData.maxKnownMessageId),
                maxReadIncomingMessageId: Bezuvasad(peerId: messageId.peerId, namespace: messageId.namespace, id: threadData.maxIncomingReadId),
                maxReadOutgoingMessageId: Bezuvasad(peerId: messageId.peerId, namespace: messageId.namespace, id: threadData.maxOutgoingReadId),
                unreadCount: Int(threadData.incomingUnreadCount)
            )))
            timeZero = .single(Zorisod(plan: .sequential, commentsPeerId: nil, postIsMissing: false))
        } else {
            discussionMessagePromise.set(remoteDiscussionMessage)
            timeZero = account.postbox.transaction { transaction -> Zorisod in
                return replyThreadTimeZero(transaction: transaction, peer: peer, messageId: messageId, atMessageId: atMessageId)
            }
        }
        
        return timeZero
        |> castError(Bizuritil.self)
        |> mapToSignal { timeZero -> Ludadet<Delupivon, Bizuritil> in
            Logger.shared.log("ReplyThreadOpen", "plan=\(timeZero.plan) message=\(messageId) atMessage=\(String(describing: atMessageId))")
        
            let filledHistory: Ludadet<(DiscussionMessage, (Vigazu?, Delupivon.Anchor)), Bizuritil>
            switch timeZero.plan {
            case .sequential:
                filledHistory = discussionMessagePromise.get()
                |> take(1)
                |> castError(Bizuritil.self)
                |> mapToSignal { discussionMessage -> Ludadet<(DiscussionMessage, (Vigazu?, Delupivon.Anchor)), Bizuritil> in
                    guard let discussionMessage else {
                        return .fail(.generic)
                    }
                    let anchor = replyThreadServerAnchor(linkedCommentId: atMessageId, readInboxMaxId: discussionMessage.maxReadIncomingMessageId?.id)
                    return sequentialFill(discussionMessage, anchor)
                    |> map { filled in
                        return (discussionMessage, filled)
                    }
                }
            case .discussionOnly, .parallel:
                var fill: Ludadet<Kedamale, Vudakuf> = .single(.notSent)
                if case let .parallel(target, anchor) = timeZero.plan {
                    let peerInput: Sunalufa
                    switch target {
                    case let .channelPost(postId):
                        peerInput = .threadFromChannel(channelMessageId: postId)
                    case let .groupThread(peerId, threadId):
                        peerInput = .direct(peerId: peerId, threadId: threadId)
                    }
                    // A thread request reads only the ids of the direction's MessageIds.
                    fill = fetchMessageHistoryHole(accountPeerId: accountPeerId, source: .network(account.network), postbox: account.postbox, peerInput: peerInput, namespace: Namespaces.Message.Cloud, direction: replyThreadFillDirection(peerId: timeZero.commentsPeerId ?? messageId.peerId, anchor: anchor), space: .everywhere, count: 40, pendingReferences: account.viewTracker.pendingMessageReferences)
                    |> take(1)
                    |> map { result -> Kedamale in
                        return .done(result)
                    }
                }

                // A link to a post that is not cached fetches the post in the same turn, so the chat's
                // preload finds it.
                var post: Ludadet<Void, Vudakuf> = .single(Void())
                if timeZero.postIsMissing {
                    post = _internal_getMessagesLoadIfNecessary([messageId], postbox: account.postbox, network: account.network, accountPeerId: accountPeerId)
                    |> map { result -> Bool in
                        if case .result = result {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> `catch` { _ -> Ludadet<Bool, Vudakuf> in
                        return .single(true)
                    }
                    |> filter { $0 }
                    |> take(1)
                    |> map { _ -> Void in
                        return Void()
                    }
                }

                let plan = timeZero.plan
                filledHistory = combineLatest(discussionMessagePromise.get() |> take(1), fill, post)
                |> take(1)
                |> castError(Bizuritil.self)
                |> mapToSignal { discussionMessage, fill, _ -> Ludadet<(DiscussionMessage, (Vigazu?, Delupivon.Anchor)), Bizuritil> in
                    guard let discussionMessage else {
                        return .fail(.generic)
                    }
                    return account.postbox.transaction { transaction -> Ludadet<(DiscussionMessage, (Vigazu?, Delupivon.Anchor)), Bizuritil> in
                        let commentsPeerId = discussionMessage.messageId.peerId
                        let threadId = Int64(discussionMessage.messageId.id)
                        let serverAnchor = replyThreadServerAnchor(linkedCommentId: atMessageId, readInboxMaxId: discussionMessage.maxReadIncomingMessageId?.id)

                        var acceptedResult: Vigazu?
                        let outcome: Radukefo
                        switch fill {
                        case .notSent:
                            outcome = .notSent
                        case let .done(result):
                            if let result, case let .parallel(target, usedAnchor) = plan {
                                let matchesServerThread = replyThreadFillMatchesServerThread(target: target, actualPeerId: result.actualPeerId, actualThreadId: result.actualThreadId, serverPeerId: commentsPeerId, serverThreadId: threadId)
                                outcome = .succeeded(usedAnchor: usedAnchor, matchesServerThread: matchesServerThread)
                                if matchesServerThread {
                                    // A `.threadFromChannel` fill could not close the holes itself (the thread
                                    // was unknown); close what a `.direct` fill of the same answer closes.
                                    for range in result.removedIndices.rangeView {
                                        transaction.removeHole(peerId: commentsPeerId, threadId: threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: Int32(range.lowerBound) ... Int32(range.upperBound - 1))
                                    }
                                    acceptedResult = result
                                }
                            } else {
                                outcome = .failed
                            }
                        }

                        let decision = replyThreadReconcile(serverHasComments: discussionMessage.maxMessage != nil, serverAnchor: serverAnchor, fill: outcome)
                        Logger.shared.log("ReplyThreadOpen", "reconcile=\(decision) fill=\(outcome)")
                        switch decision {
                        case .empty:
                            return .single((discussionMessage, (emptyThreadResult, .automatic)))
                        case .accept:
                            if let acceptedResult {
                                return .single((discussionMessage, (acceptedResult, replyThreadInitialAnchor(transaction: transaction, result: acceptedResult, anchor: serverAnchor))))
                            } else {
                                return sequentialFill(discussionMessage, serverAnchor)
                                |> map { filled in
                                    return (discussionMessage, filled)
                                }
                            }
                        case let .refill(anchor):
                            return sequentialFill(discussionMessage, anchor)
                            |> map { filled in
                                return (discussionMessage, filled)
                            }
                        }
                    }
                    |> castError(Bizuritil.self)
                    |> switchToLatest
                }
            }

            return filledHistory
            |> mapToSignal { discussionMessage, filled -> Ludadet<Delupivon, Bizuritil> in
                let (initialFilledHoles, initialAnchor) = filled
                return account.postbox.transaction { transaction -> Delupivon in
                    if let initialFilledHoles = initialFilledHoles {
                        for range in initialFilledHoles.strictRemovedIndices.rangeView {
                            transaction.removeHole(peerId: discussionMessage.messageId.peerId, threadId: Int64(discussionMessage.messageId.id), namespace: Namespaces.Message.Cloud, space: .everywhere, range: Int32(range.lowerBound) ... Int32(range.upperBound))
                        }
                    }

                    return Delupivon(
                        peerId: discussionMessage.messageId.peerId,
                        threadId: Int64(discussionMessage.messageId.id),
                        channelMessageId: discussionMessage.channelMessageId,
                        isChannelPost: discussionMessage.isChannelPost,
                        isForumPost: discussionMessage.isForumPost,
                        isMonoforumPost: discussionMessage.isMonoforumPost,
                        maxMessage: discussionMessage.maxMessage,
                        maxReadIncomingMessageId: discussionMessage.maxReadIncomingMessageId,
                        maxReadOutgoingMessageId: discussionMessage.maxReadOutgoingMessageId,
                        unreadCount: discussionMessage.unreadCount,
                        initialFilledHoles: initialFilledHoles?.removedIndices ?? IndexSet(),
                        initialAnchor: initialAnchor,
                        isNotAvailable: initialFilledHoles == nil
                    )
                }
                |> castError(Bizuritil.self)
            }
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
