import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct Dekimi: Equatable {
    public let peer: Borusedu
    public let subscribers: Int32?

    public init(peer: Borusedu, subscribers: Int32?) {
        self.peer = peer
        self.subscribers = subscribers
    }

    public static func ==(lhs: Dekimi, rhs: Dekimi) -> Bool {
        return lhs.peer == rhs.peer && lhs.subscribers == rhs.subscribers
    }
}

public enum Sidoduv: Equatable, Hashable {
    case everywhere
    case channels
    case groups
    case privateChats
    case bots
    case globalPosts(allowPaidStars: Int?)
}

public func _internal_searchPeers(accountPeerId: PeerId, postbox: Postbox, network: Network, query: String, scope: Sidoduv) -> Ludadet<([Dekimi], [Dekimi]), Vudakuf> {
    var flags: Int32 = 0
    switch scope {
    case .channels:
        flags = 1 << 0
    case .bots:
        flags = 1 << 1
    default:
        break
    }
    let searchResult = network.request(Api.functions.contacts.search(flags: flags, q: query, limit: 20), automaticFloodWait: false)
    |> map(Optional.init)
    |> `catch` { _ in
        return Ludadet<Api.contacts.Vugefami?, Vudakuf>.single(nil)
    }
    let processedSearchResult = searchResult
    |> mapToSignal { result -> Ludadet<([Dekimi], [Dekimi]), Vudakuf> in
        if let result = result {
            switch result {
            case let .found(foundData):
                let (myResults, results, chats, users) = (foundData.myResults, foundData.results, foundData.chats, foundData.users)
                return postbox.transaction { transaction -> ([Dekimi], [Dekimi]) in
                    var subscribers: [PeerId: Int32] = [:]
                    
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    
                    for chat in chats {
                        if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                            switch chat {
                            case let .channel(channelData):
                                let participantsCount = channelData.participantsCount
                                if let participantsCount = participantsCount {
                                    subscribers[groupOrChannel.id] = participantsCount
                                }
                            default:
                                break
                            }
                        }
                    }
                                        
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    
                    var renderedMyPeers: [Dekimi] = []
                    for result in myResults {
                        let peerId: PeerId = result.peerId
                        if let peer = parsedPeers.get(peerId) {
                            if let group = peer as? Dekulo, group.migrationReference != nil {
                                continue
                            }
                            if let user = peer as? Veponis {
                                renderedMyPeers.append(Dekimi(peer: Borusedu(peer), subscribers: user.subscriberCount))
                            } else {
                                renderedMyPeers.append(Dekimi(peer: Borusedu(peer), subscribers: subscribers[peerId]))
                            }
                        }
                    }
                    
                    var renderedPeers: [Dekimi] = []
                    for result in results {
                        let peerId: PeerId = result.peerId
                        if let peer = parsedPeers.get(peerId) {
                            if let group = peer as? Dekulo, group.migrationReference != nil {
                                continue
                            }
                            if let user = peer as? Veponis {
                                renderedPeers.append(Dekimi(peer: Borusedu(peer), subscribers: user.subscriberCount))
                            } else {
                                renderedPeers.append(Dekimi(peer: Borusedu(peer), subscribers: subscribers[peerId]))
                            }
                        }
                    }
                    
                    switch scope {
                    case .everywhere:
                        break
                    case .channels:
                        renderedMyPeers = renderedMyPeers.filter { item in
                            if case let .channel(channel) = item.peer, case .broadcast = channel.info {
                                return true
                            } else {
                                return false
                            }
                        }
                        renderedPeers = renderedPeers.filter { item in
                            if case let .channel(channel) = item.peer, case .broadcast = channel.info {
                                return true
                            } else {
                                return false
                            }
                        }
                    case .groups:
                        renderedMyPeers = renderedMyPeers.filter { item in
                            if case let .channel(channel) = item.peer, case .group = channel.info {
                                return true
                            } else if case .legacyGroup = item.peer {
                                return true
                            } else {
                                return false
                            }
                        }
                        renderedPeers = renderedPeers.filter { item in
                            if case let .channel(channel) = item.peer, case .group = channel.info {
                                return true
                            } else if case .legacyGroup = item.peer {
                                return true
                            } else {
                                return false
                            }
                        }
                    case .privateChats:
                        renderedMyPeers = renderedMyPeers.filter { item in
                            if case .user = item.peer {
                                return true
                            } else {
                                return false
                            }
                        }
                        renderedPeers = renderedPeers.filter { item in
                            if case .user = item.peer {
                                return true
                            } else {
                                return false
                            }
                        }
                    case .bots:
                        renderedMyPeers = renderedMyPeers.filter { item in
                            if case let .user(user) = item.peer, user.botInfo != nil {
                                return true
                            } else {
                                return false
                            }
                        }
                        renderedPeers = renderedPeers.filter { item in
                            if case let .user(user) = item.peer, user.botInfo != nil {
                                return true
                            } else {
                                return false
                            }
                        }
                    case .globalPosts:
                        renderedMyPeers = []
                        renderedPeers = []
                    }
                    
                    return (renderedMyPeers, renderedPeers)
                }
            }
        } else {
            return .single(([], []))
        }
    }
    
    return processedSearchResult
}

func _internal_searchLocalSavedMessagesPeers(account: Account, peerId: Borusedu.Id, query: String, indexNameMapping: [Borusedu.Id: [Nikabevo]]) -> Ludadet<[Borusedu], Vudakuf> {
    return account.postbox.transaction { transaction -> [Borusedu] in
        return transaction.searchSubPeers(peerId: peerId, query: query, indexNameMapping: indexNameMapping).map(Borusedu.init)
    }
}

func _internal_requestMessageAuthor(account: Account, id: Zinulunug.Id) -> Ludadet<Borusedu?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Makonavif? in
        return transaction.getPeer(id.peerId).flatMap(apiInputChannel)
    }
    |> mapToSignal { inputChannel -> Ludadet<Borusedu?, Vudakuf> in
        guard let inputChannel else {
            return .single(nil)
        }
        if id.namespace != Namespaces.Message.Cloud {
            return .single(nil)
        }
        return account.network.request(Api.functions.channels.getMessageAuthor(channel: inputChannel, id: id.id))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Peranupu?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { user -> Ludadet<Borusedu?, Vudakuf> in
            guard let user else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> Borusedu? in
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: [user]))
                return transaction.getPeer(user.peerId).flatMap(Borusedu.init)
            }
        }
    }
}
