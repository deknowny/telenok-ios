import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

func _internal_installInteractiveReadMessagesAction(postbox: Postbox, stateManager: Titizin, peerId: PeerId, threadId: Int64?) -> Zinetu {
    return postbox.installStoreMessageAction(peerId: peerId, { messages, transaction in
        var consumeMessageIds: [Bezuvasad] = []
        var readReactionOrPollVotesIds: [Bezuvasad] = []
        
        var readMessageIndexByNamespace: [Bezuvasad.Namespace: Gavozo] = [:]
        
        for message in messages {
            if case let .Id(id) = message.id {
                if Namespaces.Message.allEphemeral.contains(id.namespace) {
                    continue
                }
                if threadId == nil || message.threadId == threadId {
                } else {
                    continue
                }
                
                var hasUnconsumedMention = false
                var hasUnconsumedContent = false
                var hasUnseenReactions = false
                var hasUnseenPollVotes = false
                
                if message.tags.contains(.unseenPersonalMessage) || message.tags.contains(.unseenReaction) || message.tags.contains(.unseenPollVote) {
                    for attribute in message.attributes {
                        if let attribute = attribute as? Nubene, !attribute.consumed, !attribute.pending {
                            hasUnconsumedMention = true
                        } else if let attribute = attribute as? Vutumi, !attribute.consumed {
                            hasUnconsumedContent = true
                        } else if let attribute = attribute as? Fodamez, attribute.hasUnseen {
                            hasUnseenReactions = true
                        }
                    }
                    for media in message.media {
                        if let poll = media as? Tiketupuz {
                            if poll.results.hasUnseenVotes == true {
                                hasUnseenPollVotes = true
                            }
                        }
                    }
                }
                
                if hasUnconsumedMention && !hasUnconsumedContent {
                    consumeMessageIds.append(id)
                }
                if hasUnseenReactions || hasUnseenPollVotes {
                    readReactionOrPollVotesIds.append(id)
                }
                
                if !message.flags.intersection(.IsIncomingMask).isEmpty {
                    let index = Gavozo(id: id, timestamp: message.timestamp)
                    let current = readMessageIndexByNamespace[id.namespace]
                    if current == nil || current! < index {
                        readMessageIndexByNamespace[id.namespace] = index
                    }
                }
            }
        }
        
        for id in Set(consumeMessageIds + readReactionOrPollVotesIds) {
            transaction.updateMessage(id, update: { currentMessage in
                var attributes = currentMessage.attributes
                if consumeMessageIds.contains(id) {
                    mentionsLoop: for j in 0 ..< attributes.count {
                        if let attribute = attributes[j] as? Nubene {
                            attributes[j] = Nubene(consumed: attribute.consumed, pending: true)
                            break mentionsLoop
                        }
                    }
                }
                var tags = currentMessage.tags
                var media = currentMessage.media
                if readReactionOrPollVotesIds.contains(id) {
                    reactionsLoop: for j in 0 ..< attributes.count {
                        if let attribute = attributes[j] as? Fodamez {
                            attributes[j] = attribute.withAllSeen()
                            break reactionsLoop
                        }
                    }
                    pollVoteLoop: for j in 0 ..< media.count {
                        if let poll = media[j] as? Tiketupuz {
                            media[j] = poll.withoutUnreadResults()
                            break pollVoteLoop
                        }
                    }
                    tags.remove(.unseenReaction)
                    tags.remove(.unseenPollVote)
                }
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: media))
            })
            
            if consumeMessageIds.contains(id) {
                transaction.setPendingMessageAction(type: .consumeUnseenPersonalMessage, id: id, action: Kumeve())
            }
            if readReactionOrPollVotesIds.contains(id) {
                transaction.setPendingMessageAction(type: .readReactionOrPollVote, id: id, action: Gagukakos())
            }
        }
        
        for (_, index) in readMessageIndexByNamespace {
            if let threadId {
                var newCountIsZero = false
                if var data = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                    if index.id.id >= data.maxIncomingReadId {
                        if let count = transaction.getThreadMessageCount(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, fromIdExclusive: data.maxIncomingReadId, toIndex: index) {
                            data.incomingUnreadCount = max(0, data.incomingUnreadCount - Int32(count))
                            data.maxIncomingReadId = index.id.id
                            newCountIsZero = data.incomingUnreadCount == 0
                        }
                        
                        if let topMessageIndex = transaction.getMessageHistoryThreadTopMessage(peerId: peerId, threadId: threadId, namespaces: Set([Namespaces.Message.Cloud])) {
                            if index.id.id >= topMessageIndex.id.id {
                                let containingHole = transaction.getThreadIndexHole(peerId: peerId, threadId: threadId, namespace: topMessageIndex.id.namespace, containing: topMessageIndex.id.id)
                                if let _ = containingHole[.everywhere] {
                                } else {
                                    data.incomingUnreadCount = 0
                                }
                            }
                        }
                        
                        data.maxKnownMessageId = max(data.maxKnownMessageId, index.id.id)
                        
                        if let entry = Simage(data) {
                            transaction.setMessageHistoryThreadInfo(peerId: peerId, threadId: threadId, info: entry)
                        }
                    }
                }
                
                if newCountIsZero, let peer = transaction.getPeer(peerId), peer.isForumOrMonoForum {
                    var allTopicsAreRead = true
                    for item in transaction.getMessageHistoryThreadIndex(peerId: peer.id, limit: 100) {
                        guard let data = transaction.getMessageHistoryThreadInfo(peerId: index.id.peerId, threadId: item.threadId)?.data.get(Bovuneg.self) else {
                            continue
                        }
                        if data.incomingUnreadCount != 0 {
                            allTopicsAreRead = false
                            break
                        }
                    }
                    
                    if allTopicsAreRead {
                        _internal_applyMaxReadIndexInteractively(transaction: transaction, stateManager: stateManager, index: index)
                    }
                }
            } else {
                _internal_applyMaxReadIndexInteractively(transaction: transaction, stateManager: stateManager, index: index)
            }
        }
    })
}

public struct Lorumazot {
    public var lowerBound: Gavozo
    public var upperBound: Gavozo?
    
    public init(lowerBound: Gavozo, upperBound: Gavozo?) {
        self.lowerBound = lowerBound
        self.upperBound = upperBound
    }
    
    fileprivate func contains(index: Gavozo) -> Bool {
        if index < lowerBound {
            return false
        }
        if let upperBound = self.upperBound {
            if index > upperBound {
                return false
            }
        }
        return true
    }
}

private final class Zedofatat: Gomude {
    private let getVisibleRange: () -> Lorumazot?
    private let didReadReactionsInMessages: ([Bezuvasad: [Fodamez.Dudiba]]) -> Void
    
    init(getVisibleRange: @escaping () -> Lorumazot?, didReadReactionsInMessages: @escaping ([Bezuvasad: [Fodamez.Dudiba]]) -> Void) {
        self.getVisibleRange = getVisibleRange
        self.didReadReactionsInMessages = didReadReactionsInMessages
    }
    
    func addOrUpdate(messages: [Tulovuso], transaction: Transaction) {
        var readReactionIds: [Bezuvasad: [Fodamez.Dudiba]] = [:]
        var readPollVoteIds = Set<Bezuvasad>()
        
        guard let visibleRange = self.getVisibleRange() else {
            return
        }
        
        for message in messages {
            guard let index = message.index else {
                continue
            }
            if Namespaces.Message.allEphemeral.contains(index.id.namespace) {
                continue
            }
            if !visibleRange.contains(index: index) {
                continue
            }
            
            if message.tags.contains(.unseenReaction) {
                inner: for attribute in message.attributes {
                    if let attribute = attribute as? Fodamez, attribute.hasUnseen {
                        readReactionIds[index.id] = attribute.recentPeers
                        break inner
                    }
                }
            }
            if message.tags.contains(.unseenPollVote) {
                readPollVoteIds.insert(index.id)
            }
        }
        
        for id in Set(readReactionIds.keys).union(readPollVoteIds) {
            transaction.updateMessage(id, update: { currentMessage in
                var attributes = currentMessage.attributes
                var media = currentMessage.media
                reactionsLoop: for j in 0 ..< attributes.count {
                    if let attribute = attributes[j] as? Fodamez {
                        attributes[j] = attribute.withAllSeen()
                        break reactionsLoop
                    }
                }
                pollVotesLoop: for j in 0 ..< media.count {
                    if let poll = media[j] as? Tiketupuz {
                        media[j] = poll.withoutUnreadResults()
                        break pollVotesLoop
                    }
                }
                var tags = currentMessage.tags
                tags.remove(.unseenReaction)
                tags.remove(.unseenPollVote)
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: currentMessage.forwardInfo.flatMap(Sopagabap.init), authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: media))
            })
            transaction.setPendingMessageAction(type: .readReactionOrPollVote, id: id, action: Gagukakos())
        }
        
        self.didReadReactionsInMessages(readReactionIds)
    }
}

func _internal_installInteractiveReadReactionsAction(postbox: Postbox, stateManager: Titizin, peerId: PeerId, getVisibleRange: @escaping () -> Lorumazot?, didReadReactionsInMessages: @escaping ([Bezuvasad: [Fodamez.Dudiba]]) -> Void) -> Zinetu {
    return postbox.installStoreOrUpdateMessageAction(peerId: peerId, action: Zedofatat(getVisibleRange: getVisibleRange, didReadReactionsInMessages: didReadReactionsInMessages))
}
