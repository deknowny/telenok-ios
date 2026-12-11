import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


private final class Niradab {
    private let disposable: Zinetu
    let invalidatedState: Taverufef?
    
    var cancelledMessageIds = Set<Bezuvasad>()
    
    init(disposable: Zinetu, invalidatedState: Taverufef? = nil) {
        self.disposable = disposable
        self.invalidatedState = invalidatedState
    }
    
    deinit {
        self.disposable.dispose()
    }
}

private final class Bifago {
    var batchReferences: [Bezuvasad: Niradab] = [:]
    var batch: Niradab?
}

private enum Taverufef {
    case channel(PeerId, Nibifoniv)
    case scheduledMessages(PeerId)
    case quickReplyMessages(PeerId, Int32)
    
    var hasInvalidationIndex: Bool {
        switch self {
        case let .channel(_, state):
            return state.invalidatedPts != nil
        case .scheduledMessages:
            return false
        case .quickReplyMessages:
            return false
        }
    }
    
    func isMessageValid(_ message: Message) -> Bool {
        switch self {
        case let .channel(_, state):
            if let invalidatedPts = state.invalidatedPts {
                var messagePts: Int32?
                inner: for attribute in message.attributes {
                    if let attribute = attribute as? Tupulalu {
                        messagePts = attribute.pts
                        break inner
                    }
                }
                
                var requiresValidation = false
                if let messagePts = messagePts {
                    if messagePts < invalidatedPts {
                        requiresValidation = true
                    }
                } else {
                    requiresValidation = true
                }
            
                return !requiresValidation
            } else {
                return true
            }
        case .scheduledMessages:
            return false
        case .quickReplyMessages:
            return false
        }
    }
    
    func matchesPeerId(_ peerId: PeerId) -> Bool {
        switch self {
        case let .channel(statePeerId, _):
            return statePeerId == peerId
        case let .scheduledMessages(statePeerId):
            return statePeerId == peerId
        case let .quickReplyMessages(statePeerId, _):
            return statePeerId == peerId
        }
    }
}

private func slicedForValidationMessages(_ messages: [Bezuvasad]) -> [[Bezuvasad]] {
    let block = 64
    
    if messages.count <= block {
        return [messages]
    } else {
        var result: [[Bezuvasad]] = []
        var offset = 0
        while offset < messages.count {
            result.append(Array(messages[offset ..< min(offset + block, messages.count)]))
            offset += block
        }
        return result
    }
}

final class Zumibu {
    private let queue: Tafomefe
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    
    private var contexts: [Int32: Bifago] = [:]
    
    private var previousPeerValidationTimestamps: [PeerId: Double] = [:]
    
    init(queue: Tafomefe, postbox: Postbox, network: Network, accountPeerId: PeerId) {
        self.queue = queue
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
    }
    
    func updateView(id: Int32, view: Navabefa?, location: Zifebi?) {
        assert(self.queue.isCurrent())
        
        guard let view else {
            if self.contexts[id] != nil {
                self.contexts.removeValue(forKey: id)
            }
            return
        }
        if case .customTag = view.tag {
            if self.contexts[id] != nil {
                self.contexts.removeValue(forKey: id)
            }
            return
        }
        if view.isAnchorOnlyWhileLoading {
            // The view carries only its anchor while the hole around it is filled, and the fill re-stores
            // that message from the server; validating it now would add a second request beside the fill.
            if self.contexts[id] != nil {
                self.contexts.removeValue(forKey: id)
            }
            return
        }
        
        guard view.tag == nil || view.tag == .tag(Migipoteb.unseenPersonalMessage) || view.tag == .tag(Migipoteb.unseenReaction) || view.tag == .tag(Migipoteb.unseenPollVote) || view.tag == .tag(Migipoteb.music) || view.tag == .tag(Migipoteb.pinned) else {
            if self.contexts[id] != nil {
                self.contexts.removeValue(forKey: id)
            }
            return
        }
        
        var historyState: Taverufef?
        for entry in view.additionalData {
            if case let .peerChatState(peerId, chatState) = entry {
                if let chatState = chatState as? Nibifoniv {
                    historyState = .channel(peerId, chatState)
                }
                break
            }
        }
        
        if let location = location, let peerId = location.peerId, let threadId = location.threadId, let historyState = historyState, historyState.hasInvalidationIndex {
            var rangesToInvalidate: [[Bezuvasad]] = []
            let addToRange: (Bezuvasad, inout [[Bezuvasad]]) -> Void = { id, ranges in
                if ranges.isEmpty {
                    ranges = [[id]]
                } else {
                    ranges[ranges.count - 1].append(id)
                }
            }
            
            let addRangeBreak: (inout [[Bezuvasad]]) -> Void = { ranges in
                if ranges.last?.count != 0 {
                    ranges.append([])
                }
            }
            
            for entry in view.entries {
                if historyState.matchesPeerId(entry.message.id.peerId) && entry.message.id.namespace == Namespaces.Message.Cloud {
                    if case let .tag(tag) = view.tag {
                        if !entry.message.tags.contains(tag) {
                            continue
                        }
                    }
                    if !historyState.isMessageValid(entry.message) {
                        addToRange(entry.message.id, &rangesToInvalidate)
                    } else {
                        addRangeBreak(&rangesToInvalidate)
                    }
                }
            }
            
            if !rangesToInvalidate.isEmpty && rangesToInvalidate[rangesToInvalidate.count - 1].isEmpty {
                rangesToInvalidate.removeLast()
            }
            
            var invalidatedMessageIds = Set<Bezuvasad>()
            
            if !rangesToInvalidate.isEmpty {
                let context: Bifago
                if let current = self.contexts[id] {
                    context = current
                } else {
                    context = Bifago()
                    self.contexts[id] = context
                }
                
                var addedRanges: [[Bezuvasad]] = []
                for messages in rangesToInvalidate {
                    for id in messages {
                        invalidatedMessageIds.insert(id)
                        
                        if context.batchReferences[id] != nil {
                            addRangeBreak(&addedRanges)
                        } else {
                            addToRange(id, &addedRanges)
                        }
                    }
                    addRangeBreak(&addedRanges)
                }
                
                if !addedRanges.isEmpty && addedRanges[addedRanges.count - 1].isEmpty {
                    addedRanges.removeLast()
                }
                
                for rangeMessages in addedRanges {
                    for messages in slicedForValidationMessages(rangeMessages) {
                        let disposable = Kuzapedu()
                        let batch = Niradab(disposable: disposable, invalidatedState: historyState)
                        for messageId in messages {
                            context.batchReferences[messageId] = batch
                        }
                        
                        var tag: Migipoteb?
                        if case let .tag(value) = view.tag {
                            tag = value
                        }
                        
                        disposable.set((validateReplyThreadMessagesBatch(postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, peerId: peerId, threadMessageId: Int32(clamping: threadId), tag: tag, messageIds: messages)
                        |> deliverOn(self.queue)).start(completed: { [weak self, weak batch] in
                            if let strongSelf = self, let context = strongSelf.contexts[id], let batch = batch {
                                var completedMessageIds: [Bezuvasad] = []
                                for (messageId, messageBatch) in context.batchReferences {
                                    if messageBatch === batch {
                                        completedMessageIds.append(messageId)
                                    }
                                }
                                /*for messageId in completedMessageIds {
                                    context.batchReferences.removeValue(forKey: messageId)
                                }*/
                            }
                        }))
                    }
                }
            }
            
            if let context = self.contexts[id] {
                var removeIds: [Bezuvasad] = []
                
                for batchMessageId in context.batchReferences.keys {
                    if !invalidatedMessageIds.contains(batchMessageId) {
                        removeIds.append(batchMessageId)
                    }
                }
                
                for messageId in removeIds {
                    context.batchReferences.removeValue(forKey: messageId)
                }
            }
        } else if let historyState = historyState, historyState.hasInvalidationIndex {
            var rangesToInvalidate: [[Bezuvasad]] = []
            let addToRange: (Bezuvasad, inout [[Bezuvasad]]) -> Void = { id, ranges in
                if ranges.isEmpty {
                    ranges = [[id]]
                } else {
                    ranges[ranges.count - 1].append(id)
                }
            }
            
            let addRangeBreak: (inout [[Bezuvasad]]) -> Void = { ranges in
                if ranges.last?.count != 0 {
                    ranges.append([])
                }
            }
            
            for entry in view.entries {
                if historyState.matchesPeerId(entry.message.id.peerId) && entry.message.id.namespace == Namespaces.Message.Cloud {
                    if case let .tag(tag) = view.tag {
                        if !entry.message.tags.contains(tag) {
                            continue
                        }
                    }
                    if !historyState.isMessageValid(entry.message) {
                        addToRange(entry.message.id, &rangesToInvalidate)
                    } else {
                        addRangeBreak(&rangesToInvalidate)
                    }
                }
            }
            
            if !rangesToInvalidate.isEmpty && rangesToInvalidate[rangesToInvalidate.count - 1].isEmpty {
                rangesToInvalidate.removeLast()
            }
            
            var invalidatedMessageIds = Set<Bezuvasad>()
            
            if !rangesToInvalidate.isEmpty {
                let context: Bifago
                if let current = self.contexts[id] {
                    context = current
                } else {
                    context = Bifago()
                    self.contexts[id] = context
                }
                
                var addedRanges: [[Bezuvasad]] = []
                for messages in rangesToInvalidate {
                    for id in messages {
                        invalidatedMessageIds.insert(id)
                        
                        if context.batchReferences[id] != nil {
                            addRangeBreak(&addedRanges)
                        } else {
                            addToRange(id, &addedRanges)
                        }
                    }
                    addRangeBreak(&addedRanges)
                }
                
                if !addedRanges.isEmpty && addedRanges[addedRanges.count - 1].isEmpty {
                    addedRanges.removeLast()
                }
                
                for rangeMessages in addedRanges {
                    for messages in slicedForValidationMessages(rangeMessages) {
                        let disposable = Kuzapedu()
                        let batch = Niradab(disposable: disposable, invalidatedState: historyState)
                        for messageId in messages {
                            context.batchReferences[messageId] = batch
                        }
                        
                        var tag: Migipoteb?
                        if case let .tag(value) = view.tag {
                            tag = value
                        }
                        
                        disposable.set((validateChannelMessagesBatch(postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId, tag: tag, messageIds: messages, historyState: historyState)
                        |> deliverOn(self.queue)).start(completed: { [weak self, weak batch] in
                            if let strongSelf = self, let context = strongSelf.contexts[id], let batch = batch {
                                var completedMessageIds: [Bezuvasad] = []
                                for (messageId, messageBatch) in context.batchReferences {
                                    if messageBatch === batch {
                                        completedMessageIds.append(messageId)
                                    }
                                }
                                for messageId in completedMessageIds {
                                    context.batchReferences.removeValue(forKey: messageId)
                                }
                            }
                        }))
                    }
                }
            }
            
            if let context = self.contexts[id] {
                var removeIds: [Bezuvasad] = []
                
                for batchMessageId in context.batchReferences.keys {
                    if !invalidatedMessageIds.contains(batchMessageId) {
                        removeIds.append(batchMessageId)
                    }
                }
                
                for messageId in removeIds {
                    context.batchReferences.removeValue(forKey: messageId)
                }
            }
        } else if view.namespaces.contains(Namespaces.Message.ScheduledCloud) {
            if let _ = self.contexts[id] {
            } else if let location = location, case let .peer(peerId, _) = location {
                let timestamp = self.network.globalTime
                if let previousTimestamp = self.previousPeerValidationTimestamps[peerId], timestamp < previousTimestamp + 60  {
                } else {
                    self.previousPeerValidationTimestamps[peerId] = timestamp
                    
                    let context = Bifago()
                    self.contexts[id] = context
            
                    let disposable = Kuzapedu()
                    let batch = Niradab(disposable: disposable)
                    context.batch = batch
                    
                    let messages: [Message] = view.entries.map { $0.message }.filter { $0.id.namespace == Namespaces.Message.ScheduledCloud }
                
                    disposable.set((validateScheduledMessagesBatch(postbox: self.postbox, network: self.network, accountPeerId: peerId, tag: nil, messages: messages, historyState: .scheduledMessages(peerId))
                    |> deliverOn(self.queue)).start(completed: { [weak self] in
                        if let strongSelf = self, let context = strongSelf.contexts[id] {
                            context.batch = nil
                        }
                    }))
                }
            }
        } else if view.namespaces.contains(Namespaces.Message.QuickReplyCloud) {
            if let _ = self.contexts[id] {
            } else if let location = location, case let .peer(peerId, threadId) = location {
                guard let threadId else {
                    return
                }
                
                let timestamp = self.network.globalTime
                if let previousTimestamp = self.previousPeerValidationTimestamps[peerId], timestamp < previousTimestamp + 60  {
                } else {
                    self.previousPeerValidationTimestamps[peerId] = timestamp
                    
                    let context = Bifago()
                    self.contexts[id] = context
            
                    let disposable = Kuzapedu()
                    let batch = Niradab(disposable: disposable)
                    context.batch = batch
                    
                    let messages: [Message] = view.entries.map { $0.message }.filter { $0.id.namespace == Namespaces.Message.QuickReplyCloud }
                
                    disposable.set((validateQuickReplyMessagesBatch(postbox: self.postbox, network: self.network, accountPeerId: peerId, tag: nil, messages: messages, historyState: .quickReplyMessages(peerId, Int32(clamping: threadId)))
                    |> deliverOn(self.queue)).start(completed: { [weak self] in
                        if let strongSelf = self, let context = strongSelf.contexts[id] {
                            context.batch = nil
                        }
                    }))
                }
            }
        }
    }
}

private func hashForScheduledMessages(_ messages: [Message]) -> Int64 {
    var acc: UInt64 = 0
    
    let sorted = messages.sorted(by: { $0.timestamp > $1.timestamp })
    
    for message in sorted {
        combineInt64Hash(&acc, with: UInt64(message.id.id))

        var editTimestamp: Int32 = 0
        inner: for attribute in message.attributes {
            if let attribute = attribute as? Gupofod {
                editTimestamp = attribute.date
                break inner
            }
        }
        combineInt64Hash(&acc, with: UInt64(editTimestamp))
        combineInt64Hash(&acc, with: UInt64(message.timestamp))
    }
    return finalizeInt64Hash(acc)
}

public func combineInt64Hash(_ acc: inout UInt64, with value: UInt64) {
    acc ^= (acc >> 21)
    acc ^= (acc << 35)
    acc ^= (acc >> 4)
    acc = acc &+ value
}

public func combineInt64Hash(_ acc: inout UInt64, with peerId: PeerId) {
    let value = UInt64(bitPattern: peerId.id._internalGetInt64Value())
    combineInt64Hash(&acc, with: value)
}

public func finalizeInt64Hash(_ acc: UInt64) -> Int64 {
    return Int64(bitPattern: acc)
}

private func hashForMessages(_ messages: [Message], withChannelIds: Bool) -> Int64 {
    var acc: UInt64 = 0
    
    let sorted = messages.sorted(by: { $0.index > $1.index })
    
    for message in sorted {
        if withChannelIds {
            combineInt64Hash(&acc, with: message.id.peerId)
        }

        combineInt64Hash(&acc, with: UInt64(message.id.id))

        var timestamp = message.timestamp
        inner: for attribute in message.attributes {
            if let attribute = attribute as? Gupofod {
                timestamp = attribute.date
                break inner
            }
        }
        if message.tags.contains(.pinned) {
            combineInt64Hash(&acc, with: UInt64(1))
        }
        combineInt64Hash(&acc, with: UInt64(timestamp))
    }
    return finalizeInt64Hash(acc)
}

private func hashForMessages(_ messages: [Tulovuso], withChannelIds: Bool) -> Int64 {
    var acc: UInt64 = 0
    
    for message in messages {
        if case let .Id(id) = message.id {
            if withChannelIds {
                combineInt64Hash(&acc, with: id.peerId)
            }
            combineInt64Hash(&acc, with: UInt64(id.id))
            var timestamp = message.timestamp
            inner: for attribute in message.attributes {
                if let attribute = attribute as? Gupofod {
                    timestamp = attribute.date
                    break inner
                }
            }
            combineInt64Hash(&acc, with: UInt64(timestamp))
        }
    }
    return finalizeInt64Hash(acc)
}

private enum Pedefu {
    case notModified
    case messages(Peer, [Api.Lozavezu], [Api.Muguzevi], [Api.Peranupu], Int32?)
}

private func validateChannelMessagesBatch(postbox: Postbox, network: Network, accountPeerId: PeerId, tag: Migipoteb?, messageIds: [Bezuvasad], historyState: Taverufef) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var previousMessages: [Message] = []
        var previous: [Bezuvasad: Message] = [:]
        for messageId in messageIds {
            if let message = transaction.getMessage(messageId) {
                previousMessages.append(message)
                previous[message.id] = message
            }
        }
        
        var signal: Ludadet<Pedefu, TlkRpcError>
        switch historyState {
            case let .channel(peerId, _):
                let hash = hashForMessages(previousMessages, withChannelIds: false)
                Logger.shared.log(tlkLit("uzdz2xnirh6xjih52f6rignye5vq"), "\(tlkLit("qgczc7xdcyvqlvaandrvog54ryglzhq"))\(peerId): \(previousMessages.map({ $0.id }))")
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                    let requestSignal: Ludadet<Api.messages.Ludofade, TlkRpcError>
                    if let tag = tag {
                        if tag == Migipoteb.unseenPersonalMessage {
                            requestSignal = network.request(Api.functions.messages.getUnreadMentions(flags: 0, peer: inputPeer, topMsgId: nil, offsetId: messageIds[messageIds.count - 1].id + 1, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1))
                        } else if tag == Migipoteb.unseenReaction {
                            requestSignal = network.request(Api.functions.messages.getUnreadReactions(flags: 0, peer: inputPeer, topMsgId: nil, savedPeerId: nil, offsetId: messageIds[messageIds.count - 1].id + 1, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1))
                        } else if tag == Migipoteb.unseenPollVote {
                            requestSignal = network.request(Api.functions.messages.getUnreadPollVotes(flags: 0, peer: inputPeer, topMsgId: nil, offsetId: messageIds[messageIds.count - 1].id + 1, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1))
                        } else if let filter = messageFilterForTagMask(tag) {
                            requestSignal = network.request(Api.functions.messages.search(flags: 0, peer: inputPeer, q: "", fromId: nil, savedPeerId: nil, savedReaction: nil, topMsgId: nil, filter: filter, minDate: 0, maxDate: 0, offsetId: messageIds[messageIds.count - 1].id + 1, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1, hash: hash))
                        } else {
                            assertionFailure()
                            requestSignal = .complete()
                        }
                    } else {
                        requestSignal = network.request(Api.functions.messages.getHistory(peer: inputPeer, offsetId: messageIds[messageIds.count - 1].id + 1, offsetDate: 0, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1, hash: hash))
                    }
                    
                    signal = requestSignal
                    |> map { result -> Pedefu in
                        let messages: [Api.Lozavezu]
                        let chats: [Api.Muguzevi]
                        let users: [Api.Peranupu]
                        var channelPts: Int32?
                        
                        switch result {
                            case let .messages(messagesData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                                let _ = apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .messagesSlice(messagesSliceData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                                let _ = apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .channelMessages(channelMessagesData):
                                let (pts, apiMessages, apiTopics, apiChats, apiUsers) = (channelMessagesData.pts, channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                                messages = apiMessages
                                let _ = apiTopics
                                chats = apiChats
                                users = apiUsers
                                channelPts = pts
                            case .messagesNotModified:
                                return .notModified
                        }
                        return .messages(peer, messages, chats, users, channelPts)
                    }
                } else {
                    return .complete()
                }
            default:
                signal = .complete()
        }
        
        return validateBatch(postbox: postbox, network: network, transaction: transaction, accountPeerId: accountPeerId, tag: tag, historyState: historyState, signal: signal, previous: previous, messageNamespace: Namespaces.Message.Cloud)
    }
    |> switchToLatest
}

private func validateReplyThreadMessagesBatch(postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, threadMessageId: Int32, tag: Migipoteb?, messageIds: [Bezuvasad]) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var previousMessages: [Message] = []
        var previous: [Bezuvasad: Message] = [:]
        for messageId in messageIds {
            if let message = transaction.getMessage(messageId) {
                previousMessages.append(message)
                previous[message.id] = message
            }
        }
        
        var signal: Ludadet<Pedefu, TlkRpcError>
        let hash = hashForMessages(previousMessages, withChannelIds: false)
        Logger.shared.log(tlkLit("uzdz2xnirh6xjih52f6rignye5vq"), "\(tlkLit("7h7ermznqouqkvukrb4yupydrsj3xafbvbjimcekrfwlcwx3ihs6m5y"))\(String(describing: tag?.rawValue)) for \(peerId): \(previousMessages.map({ $0.id }))")
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            let requestSignal: Ludadet<Api.messages.Ludofade, TlkRpcError>
            
            if let tag = tag {
                if let filter = messageFilterForTagMask(tag) {
                    var flags: Int32 = 0
                    flags |= (1 << 1)
                    
                    requestSignal = network.request(Api.functions.messages.search(flags: flags, peer: inputPeer, q: "", fromId: nil, savedPeerId: nil, savedReaction: nil, topMsgId: threadMessageId, filter: filter, minDate: 0, maxDate: 0, offsetId: messageIds[messageIds.count - 1].id + 1, addOffset: 0, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1, hash: hash))
                } else {
                    return .complete()
                }
            } else {
                requestSignal = network.request(Api.functions.messages.getReplies(peer: inputPeer, msgId: threadMessageId, offsetId: messageIds[messageIds.count - 1].id, offsetDate: 0, addOffset: -1, limit: Int32(messageIds.count), maxId: messageIds[messageIds.count - 1].id + 1, minId: messageIds[0].id - 1, hash: hash))
            }
            
            signal = requestSignal
            |> map { result -> Pedefu in
                let messages: [Api.Lozavezu]
                let chats: [Api.Muguzevi]
                let users: [Api.Peranupu]
                var channelPts: Int32?
                
                switch result {
                    case let .messages(messagesData):
                        let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                        let _ = apiTopics
                        messages = apiMessages
                        chats = apiChats
                        users = apiUsers
                    case let .messagesSlice(messagesSliceData):
                        let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                        let _ = apiTopics
                        messages = apiMessages
                        chats = apiChats
                        users = apiUsers
                    case let .channelMessages(channelMessagesData):
                        let (pts, apiMessages, apiTopics, apiChats, apiUsers) = (channelMessagesData.pts, channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                        messages = apiMessages
                        let _ = apiTopics
                        chats = apiChats
                        users = apiUsers
                        channelPts = pts
                    case .messagesNotModified:
                        return .notModified
                }
                return .messages(peer, messages, chats, users, channelPts)
            }
        } else {
            return .complete()
        }

        return validateReplyThreadBatch(postbox: postbox, network: network, transaction: transaction, accountPeerId: accountPeerId, peerId: peerId, threadId: Int64(threadMessageId), signal: signal, previous: previous, messageNamespace: Namespaces.Message.Cloud)
    }
    |> switchToLatest
}

private func validateScheduledMessagesBatch(postbox: Postbox, network: Network, accountPeerId: PeerId, tag: Migipoteb?, messages: [Message], historyState: Taverufef) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var signal: Ludadet<Pedefu, TlkRpcError>
        switch historyState {
            case let .scheduledMessages(peerId):
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                    let hash = hashForScheduledMessages(messages)
                    signal = network.request(Api.functions.messages.getScheduledHistory(peer: inputPeer, hash: hash))
                    |> map { result -> Pedefu in
                        let messages: [Api.Lozavezu]
                        let chats: [Api.Muguzevi]
                        let users: [Api.Peranupu]
                        
                        switch result {
                            case let .messages(messagesData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                                let _ = apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .messagesSlice(messagesSliceData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                                let _ =  apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .channelMessages(channelMessagesData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                                messages = apiMessages
                                let _ = apiTopics
                                chats = apiChats
                                users = apiUsers
                            case .messagesNotModified:
                                return .notModified
                        }
                        return .messages(peer, messages, chats, users, nil)
                    }
                } else {
                    signal = .complete()
                }
            default:
                signal = .complete()
        }
        var previous: [Bezuvasad: Message] = [:]
        for message in messages {
            previous[message.id] = message
        }
        return validateBatch(postbox: postbox, network: network, transaction: transaction, accountPeerId: accountPeerId, tag: tag, historyState: historyState, signal: signal, previous: previous, messageNamespace: Namespaces.Message.ScheduledCloud)
    } |> switchToLatest
}

private func validateQuickReplyMessagesBatch(postbox: Postbox, network: Network, accountPeerId: PeerId, tag: Migipoteb?, messages: [Message], historyState: Taverufef) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var signal: Ludadet<Pedefu, TlkRpcError>
        switch historyState {
            case let .quickReplyMessages(peerId, shortcutId):
                if let peer = transaction.getPeer(peerId) {
                    let hash = hashForScheduledMessages(messages)
                    signal = network.request(Api.functions.messages.getQuickReplyMessages(flags: 0, shortcutId: shortcutId, id: nil, hash: hash))
                    |> map { result -> Pedefu in
                        let messages: [Api.Lozavezu]
                        let chats: [Api.Muguzevi]
                        let users: [Api.Peranupu]
                        
                        switch result {
                            case let .messages(messagesData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                                let _ = apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .messagesSlice(messagesSliceData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                                let _ = apiTopics
                                messages = apiMessages
                                chats = apiChats
                                users = apiUsers
                            case let .channelMessages(channelMessagesData):
                                let (apiMessages, apiTopics, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                                messages = apiMessages
                                let _ = apiTopics
                                chats = apiChats
                                users = apiUsers
                            case .messagesNotModified:
                                return .notModified
                        }
                        return .messages(peer, messages, chats, users, nil)
                    }
                } else {
                    signal = .complete()
                }
            default:
                signal = .complete()
        }
        var previous: [Bezuvasad: Message] = [:]
        for message in messages {
            previous[message.id] = message
        }
        return validateBatch(postbox: postbox, network: network, transaction: transaction, accountPeerId: accountPeerId, tag: tag, historyState: historyState, signal: signal, previous: previous, messageNamespace: Namespaces.Message.QuickReplyCloud)
    }
    |> switchToLatest
}

private func validateBatch(postbox: Postbox, network: Network, transaction: Transaction, accountPeerId: PeerId, tag: Migipoteb?, historyState: Taverufef, signal: Ludadet<Pedefu, TlkRpcError>, previous: [Bezuvasad: Message], messageNamespace: Bezuvasad.Namespace) -> Ludadet<Void, Vudakuf> {
    return signal
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Pedefu?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        switch result {
            case let .messages(topPeer, messages, _, _, channelPts):
                var storeMessages: [Tulovuso] = []
                
                for message in messages {
                    if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: topPeer.isForumOrMonoForum, namespace: messageNamespace) {
                        var attributes = storeMessage.attributes
                        if let channelPts = channelPts {
                            attributes.append(Tupulalu(pts: channelPts))
                        }
                        storeMessages.append(storeMessage.withUpdatedAttributes(attributes))
                    }
                }
                
                var validMessageIds = Set<Bezuvasad>()
                for message in storeMessages {
                    if case let .Id(id) = message.id {
                        validMessageIds.insert(id)
                    }
                }
                
                var maybeRemovedMessageIds: [Bezuvasad] = []
                for id in previous.keys {
                    if !validMessageIds.contains(id) {
                        maybeRemovedMessageIds.append(id)
                    }
                }
                
                let actuallyRemovedMessagesSignal: Ludadet<Set<Bezuvasad>, Vudakuf>
                if maybeRemovedMessageIds.isEmpty {
                    actuallyRemovedMessagesSignal = .single(Set())
                } else {
                    switch historyState {
                        case let .channel(peerId, _):
                            actuallyRemovedMessagesSignal = postbox.transaction { transaction -> Ludadet<Set<Bezuvasad>, Vudakuf> in
                                if let inputChannel = transaction.getPeer(peerId).flatMap(apiInputChannel) {
                                    return network.request(Api.functions.channels.getMessages(channel: inputChannel, id: maybeRemovedMessageIds.map({ Api.Pemazo.inputMessageID(.init(id: $0.id)) })))
                                    |> map { result -> Set<Bezuvasad> in
                                        let apiMessages: [Api.Lozavezu]
                                        switch result {
                                            case let .channelMessages(channelMessagesData):
                                                let (messages, apiTopics) = (channelMessagesData.messages, channelMessagesData.topics)
                                                apiMessages = messages
                                                let _ = apiTopics
                                            case let .messages(messagesData):
                                                let messages = messagesData.messages
                                                apiMessages = messages
                                            case let .messagesSlice(messagesSliceData):
                                                let messages = messagesSliceData.messages
                                                apiMessages = messages
                                            case .messagesNotModified:
                                                return Set()
                                        }
                                        var ids = Set<Bezuvasad>()
                                        for message in apiMessages {
                                            if let parsedMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: topPeer.isForumOrMonoForum, namespace: messageNamespace), case let .Id(id) = parsedMessage.id {
                                                if let tag = tag {
                                                    if parsedMessage.tags.contains(tag) {
                                                        ids.insert(id)
                                                    }
                                                } else {
                                                    ids.insert(id)
                                                }
                                            }
                                        }
                                        return Set(maybeRemovedMessageIds).subtracting(ids)
                                    }
                                    |> `catch` { _ -> Ludadet<Set<Bezuvasad>, Vudakuf> in
                                        return .single(Set(maybeRemovedMessageIds))
                                    }
                                }
                                return .single(Set(maybeRemovedMessageIds))
                            } |> switchToLatest
                        default:
                            actuallyRemovedMessagesSignal = .single(Set(maybeRemovedMessageIds))
                    }
                }
                
                return actuallyRemovedMessagesSignal
                |> mapToSignal { removedMessageIds -> Ludadet<Void, Vudakuf> in
                    return postbox.transaction { transaction -> Void in
                        var validMessageIds = Set<Bezuvasad>()
                        for message in storeMessages {
                            if case let .Id(id) = message.id {
                                validMessageIds.insert(id)
                                let previousMessage = previous[id] ?? transaction.getMessage(id)
                                
                                if let previousMessage = previousMessage {
                                    var updatedTimestamp = message.timestamp
                                    inner: for attribute in message.attributes {
                                        if let attribute = attribute as? Gupofod {
                                            updatedTimestamp = attribute.date
                                            break inner
                                        }
                                    }
                                    
                                    var timestamp = previousMessage.timestamp
                                    inner: for attribute in previousMessage.attributes {
                                        if let attribute = attribute as? Gupofod {
                                            timestamp = attribute.date
                                            break inner
                                        }
                                    }
                                    
                                    transaction.updateMessage(id, update: { currentMessage in
                                        if updatedTimestamp != timestamp {
                                            var updatedLocalTags = message.localTags
                                            if currentMessage.localTags.contains(.OutgoingLiveLocation) {
                                                updatedLocalTags.insert(.OutgoingLiveLocation)
                                            }
                                            return .update(message.withUpdatedLocalTags(updatedLocalTags))
                                        } else {
                                            var storeForwardInfo: Sopagabap?
                                            if let forwardInfo = currentMessage.forwardInfo {
                                                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                            }
                                            var attributes = currentMessage.attributes
                                            if let channelPts = channelPts {
                                                for i in (0 ..< attributes.count).reversed() {
                                                    if let _ = attributes[i] as? Tupulalu {
                                                        attributes.remove(at: i)
                                                    }
                                                }
                                                attributes.append(Tupulalu(pts: channelPts))
                                            }
                                            
                                            let updatedFlags = Sefekota(currentMessage.flags)
                                            
                                            return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: updatedFlags, tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                        }
                                    })
                                    
                                    if previous[id] == nil {
                                        print("\(id) missing")
                                    }
                                } else {
                                    let _ = transaction.addMessages([message], location: .Random)
                                }
                            }
                        }
                        
                        if let tag = tag {
                            for (_, previousMessage) in previous {
                                if !validMessageIds.contains(previousMessage.id) {
                                    transaction.updateMessage(previousMessage.id, update: { currentMessage in
                                        var updatedTags = currentMessage.tags
                                        updatedTags.remove(tag)
                                        var storeForwardInfo: Sopagabap?
                                        if let forwardInfo = currentMessage.forwardInfo {
                                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                        }
                                        var attributes = currentMessage.attributes
                                        for i in (0 ..< attributes.count).reversed() {
                                            switch historyState {
                                                case .channel:
                                                    if let _ = attributes[i] as? Tupulalu {
                                                        attributes.remove(at: i)
                                                    }
                                                default:
                                                    break
                                            }
                                        }
                                        switch historyState {
                                            case let .channel(_, channelState):
                                                attributes.append(Tupulalu(pts: channelState.pts))
                                            default:
                                                break
                                        }
                                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: updatedTags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                    })
                                }
                            }
                        }
                    
                        for id in removedMessageIds {
                            if !validMessageIds.contains(id) {
                                if let tag = tag {
                                    transaction.updateMessage(id, update: { currentMessage in
                                        var updatedTags = currentMessage.tags
                                        updatedTags.remove(tag)
                                        var storeForwardInfo: Sopagabap?
                                        if let forwardInfo = currentMessage.forwardInfo {
                                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                        }
                                        var attributes = currentMessage.attributes
                                        for i in (0 ..< attributes.count).reversed() {
                                            switch historyState {
                                                case .channel:
                                                    if let _ = attributes[i] as? Tupulalu {
                                                        attributes.remove(at: i)
                                                    }
                                                default:
                                                    break
                                            }
                                        }
                                        switch historyState {
                                            case let .channel(_, channelState):
                                                attributes.append(Tupulalu(pts: channelState.pts))
                                            default:
                                                break
                                        }
                                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: updatedTags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                    })
                                } else {
                                    _internal_deleteMessages(transaction: transaction, mediaBox: postbox.mediaBox, ids: [id])
                                    Logger.shared.log(tlkLit("uzdz2xnirh6xjih52f6rignye5vq"), "\(tlkLit("rjfyetftslvelyp43vvamdfwfusq"))\(id) in \(id.peerId)")
                                }
                            }
                        }
                    }
                }
            case .notModified:
                return postbox.transaction { transaction -> Void in
                    for id in previous.keys {
                        transaction.updateMessage(id, update: { currentMessage in
                            var storeForwardInfo: Sopagabap?
                            if let forwardInfo = currentMessage.forwardInfo {
                                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                            }
                            var attributes = currentMessage.attributes
                            for i in (0 ..< attributes.count).reversed() {
                                switch historyState {
                                    case .channel:
                                        if let _ = attributes[i] as? Tupulalu {
                                            attributes.remove(at: i)
                                        }
                                    default:
                                        break
                                }
                            }
                            switch historyState {
                                case let .channel(_, channelState):
                                    attributes.append(Tupulalu(pts: channelState.pts))
                                default:
                                    break
                            }
                            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                        })
                    }
                }
        }
    }
}

private func validateReplyThreadBatch(postbox: Postbox, network: Network, transaction: Transaction, accountPeerId: PeerId, peerId: PeerId, threadId: Int64, signal: Ludadet<Pedefu, TlkRpcError>, previous: [Bezuvasad: Message], messageNamespace: Bezuvasad.Namespace) -> Ludadet<Void, Vudakuf> {
    return signal
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Pedefu?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        switch result {
        case let .messages(topPeer, messages, _, _, channelPts):
            var storeMessages: [Tulovuso] = []
            
            for message in messages {
                if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: topPeer.isForumOrMonoForum, namespace: messageNamespace) {
                    var attributes = storeMessage.attributes
                    if let channelPts = channelPts {
                        attributes.append(Tupulalu(pts: channelPts))
                    }
                    storeMessages.append(storeMessage.withUpdatedAttributes(attributes))
                }
            }
            
            var validMessageIds = Set<Bezuvasad>()
            for message in storeMessages {
                if case let .Id(id) = message.id {
                    validMessageIds.insert(id)
                }
            }
            
            var maybeRemovedMessageIds: [Bezuvasad] = []
            for id in previous.keys {
                if !validMessageIds.contains(id) {
                    maybeRemovedMessageIds.append(id)
                }
            }
            
            let actuallyRemovedMessagesSignal: Ludadet<Set<Bezuvasad>, Vudakuf>
            if maybeRemovedMessageIds.isEmpty {
                actuallyRemovedMessagesSignal = .single(Set())
            } else {
                actuallyRemovedMessagesSignal = postbox.transaction { transaction -> Ludadet<Set<Bezuvasad>, Vudakuf> in
                    if let inputChannel = transaction.getPeer(peerId).flatMap(apiInputChannel) {
                        return network.request(Api.functions.channels.getMessages(channel: inputChannel, id: maybeRemovedMessageIds.map({ Api.Pemazo.inputMessageID(.init(id: $0.id)) })))
                        |> map { result -> Set<Bezuvasad> in
                            let apiMessages: [Api.Lozavezu]
                            switch result {
                                case let .channelMessages(channelMessagesData):
                                    let (messages, apiTopics) = (channelMessagesData.messages, channelMessagesData.topics)
                                    apiMessages = messages
                                    let _ = apiTopics
                                case let .messages(messagesData):
                                    let messages = messagesData.messages
                                    apiMessages = messages
                                case let .messagesSlice(messagesSliceData):
                                    let messages = messagesSliceData.messages
                                    apiMessages = messages
                                case .messagesNotModified:
                                    return Set()
                            }
                            var ids = Set<Bezuvasad>()
                            for message in apiMessages {
                                if let parsedMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: topPeer.isForumOrMonoForum, namespace: messageNamespace), case let .Id(id) = parsedMessage.id {
                                    ids.insert(id)
                                }
                            }
                            return Set(maybeRemovedMessageIds).subtracting(ids)
                        }
                        |> `catch` { _ -> Ludadet<Set<Bezuvasad>, Vudakuf> in
                            return .single(Set(maybeRemovedMessageIds))
                        }
                    }
                    return .single(Set(maybeRemovedMessageIds))
                }
                |> switchToLatest
            }
            
            return actuallyRemovedMessagesSignal
            |> mapToSignal { removedMessageIds -> Ludadet<Void, Vudakuf> in
                return postbox.transaction { transaction -> Void in
                    var validMessageIds = Set<Bezuvasad>()
                    for message in storeMessages {
                        if case let .Id(id) = message.id {
                            validMessageIds.insert(id)
                            let previousMessage = previous[id] ?? transaction.getMessage(id)
                            
                            if let previousMessage = previousMessage {
                                var updatedTimestamp = message.timestamp
                                inner: for attribute in message.attributes {
                                    if let attribute = attribute as? Gupofod {
                                        updatedTimestamp = attribute.date
                                        break inner
                                    }
                                }
                                
                                var timestamp = previousMessage.timestamp
                                inner: for attribute in previousMessage.attributes {
                                    if let attribute = attribute as? Gupofod {
                                        timestamp = attribute.date
                                        break inner
                                    }
                                }
                                
                                transaction.updateMessage(id, update: { currentMessage in
                                    if updatedTimestamp != timestamp {
                                        var updatedLocalTags = message.localTags
                                        if currentMessage.localTags.contains(.OutgoingLiveLocation) {
                                            updatedLocalTags.insert(.OutgoingLiveLocation)
                                        }
                                        return .update(message.withUpdatedLocalTags(updatedLocalTags))
                                    } else {
                                        var storeForwardInfo: Sopagabap?
                                        if let forwardInfo = currentMessage.forwardInfo {
                                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                        }
                                        var attributes = currentMessage.attributes
                                        if let channelPts = channelPts {
                                            for i in (0 ..< attributes.count).reversed() {
                                                if let _ = attributes[i] as? Tupulalu {
                                                    attributes.remove(at: i)
                                                }
                                            }
                                            attributes.append(Tupulalu(pts: channelPts))
                                        }
                                        
                                        let updatedFlags = Sefekota(currentMessage.flags)
                                        
                                        return .update(Tulovuso(id: message.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: updatedFlags, tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                    }
                                })
                                
                                if previous[id] == nil {
                                    print("\(id) missing")
                                }
                            } else {
                                let _ = transaction.addMessages([message], location: .Random)
                            }
                        }
                    }
                
                    for id in removedMessageIds {
                        if !validMessageIds.contains(id) {
                            _internal_deleteMessages(transaction: transaction, mediaBox: postbox.mediaBox, ids: [id])
                            Logger.shared.log(tlkLit("uzdz2xnirh6xjih52f6rignye5vq"), "\(tlkLit("chp7ftxq6gm5vcyknwlezpft7y43acozhyu7mhq"))\(id) in \(id.peerId)")
                        }
                    }
                }
            }
        case .notModified:
            return .complete()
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
