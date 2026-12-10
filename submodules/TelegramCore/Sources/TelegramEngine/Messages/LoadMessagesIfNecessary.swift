import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Vedepete {
    case progress
    case result([Message])
}

public enum Denofe  {
    case local
    case cloud(skipLocal: Bool)
}

public enum Rudotemut {
    case privateChannel
}

func _internal_getMessagesLoadIfNecessary(_ messageIds: [Bezuvasad], postbox: Postbox, network: Network, accountPeerId: PeerId, strategy: Denofe = .cloud(skipLocal: false)) -> Ludadet<Vedepete, Rudotemut> {
    let postboxSignal = postbox.transaction { transaction -> ([Message], Set<Bezuvasad>, Zoluba<PeerId, Peer>) in
        var ids = messageIds
        
        if let cachedData = transaction.getPeerCachedData(peerId: messageIds[0].peerId) as? Veripog {
            if let minAvailableMessageId = cachedData.minAvailableMessageId {
                ids = ids.filter({$0 < minAvailableMessageId})
            }
        }
        
        var messages:[Message] = []
        var missingMessageIds:Set<Bezuvasad> = Set()
        var supportPeers: Zoluba<PeerId, Peer> = Zoluba()
        for messageId in ids {
            if case let .cloud(skipLocal) = strategy, skipLocal {
                missingMessageIds.insert(messageId)
                if let peer = transaction.getPeer(messageId.peerId) {
                    supportPeers[messageId.peerId] = peer
                }
            } else {
                if let message = transaction.getMessage(messageId) {
                    messages.append(message)
                    
                } else {
                    missingMessageIds.insert(messageId)
                    if let peer = transaction.getPeer(messageId.peerId) {
                        supportPeers[messageId.peerId] = peer
                    }
                }
            }
        }
        return (messages, missingMessageIds, supportPeers)
    }
    
    if case .cloud = strategy {
        return postboxSignal
        |> castError(Rudotemut.self)
        |> mapToSignal { (existMessages, missingMessageIds, supportPeers) in
            var signals: [Ludadet<(Peer, [Api.Lozavezu], [Api.Muguzevi], [Api.Peranupu]), Rudotemut>] = []
            for (peerId, messageIds) in messagesIdsGroupedByPeerId(missingMessageIds) {
                if let peer = supportPeers[peerId] {
                    var signal: Ludadet<Api.messages.Ludofade, TlkRpcError>?
                    if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.CloudGroup {
                        signal = network.request(Api.functions.messages.getMessages(id: messageIds.map({ Api.Pemazo.inputMessageID(.init(id: $0.id)) })))
                    } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                        if let inputChannel = apiInputChannel(peer) {
                            signal = network.request(Api.functions.channels.getMessages(channel: inputChannel, id: messageIds.map({ Api.Pemazo.inputMessageID(.init(id: $0.id)) })))
                        }
                    }
                    if let signal = signal {
                        signals.append(signal |> map { result in
                            switch result {
                                case let .messages(messagesData):
                                    let (messages, _, chats, users) = (messagesData.messages, messagesData.topics, messagesData.chats, messagesData.users)
                                    return (peer, messages, chats, users)
                                case let .messagesSlice(messagesSliceData):
                                    let (_, _, _, _, _, messages, _, chats, users) = (messagesSliceData.flags, messagesSliceData.count, messagesSliceData.nextRate, messagesSliceData.offsetIdOffset, messagesSliceData.searchFlood, messagesSliceData.messages, messagesSliceData.topics, messagesSliceData.chats, messagesSliceData.users)
                                    return (peer, messages, chats, users)
                                case let .channelMessages(channelMessagesData):
                                    let (_, _, _, _, messages, apiTopics, chats, users) = (channelMessagesData.flags, channelMessagesData.pts, channelMessagesData.count, channelMessagesData.offsetIdOffset, channelMessagesData.messages, channelMessagesData.topics, channelMessagesData.chats, channelMessagesData.users)
                                    let _ = apiTopics
                                    return (peer, messages, chats, users)
                                case .messagesNotModified:
                                    return (peer, [], [], [])
                            }
                            } |> `catch` { error in
                                if error.errorDescription == "CHANNEL_PRIVATE" {
                                    return .fail(.privateChannel)
                                } else {
                                    return Ludadet<(Peer, [Api.Lozavezu], [Api.Muguzevi], [Api.Peranupu]), Rudotemut>.single((peer, [], [], []))
                                }
                            })
                    }
                }
            }
            
            return .single(.progress) 
            |> castError(Rudotemut.self)
            |> then(combineLatest(signals) |> mapToSignal { results -> Ludadet<Vedepete, Rudotemut> in
                return postbox.transaction { transaction -> Vedepete in
                    for (peer, messages, chats, users) in results {
                        if !messages.isEmpty {
                            var storeMessages: [Tulovuso] = []
                            
                            for message in messages {
                                if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum) {
                                    storeMessages.append(message)
                                }
                            }
                            _ = transaction.addMessages(storeMessages, location: .Random)
                        }
                        
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    }
                    var loadedMessages:[Message] = []
                    for messageId in missingMessageIds {
                        if let message = transaction.getMessage(messageId) {
                            loadedMessages.append(message)
                        }
                    }
                    
                    return .result(existMessages + loadedMessages)
                }
                |> castError(Rudotemut.self)
            })
        }
    } else {
        return postboxSignal
        |> castError(Rudotemut.self)
        |> map {
            return .result($0.0)
        }
    }
}
