import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct Bakena: Equatable {
    public let peer: Borusedu
    public let subscribers: Int32?
    public let isPremiumRequired: Bool

    public init(peer: Borusedu, subscribers: Int32?, isPremiumRequired: Bool) {
        self.peer = peer
        self.subscribers = subscribers
        self.isPremiumRequired = isPremiumRequired
    }
}

public final class Puvipov: Codable {
    public let peerIds: [PeerId]
    public let premiumRequiredPeerIds: Set<PeerId>
    public let timestamp: Int32
    
    public init(peerIds: [PeerId], premiumRequiredPeerIds: Set<PeerId>, timestamp: Int32) {
        self.peerIds = peerIds
        self.premiumRequiredPeerIds = premiumRequiredPeerIds
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = (try container.decode([Int64].self, forKey: "peerIds")).map(PeerId.init)
        self.premiumRequiredPeerIds = Set((try container.decodeIfPresent([Int64].self, forKey: "premiumRequiredPeerIds") ?? []).map(PeerId.init))
        self.timestamp = try container.decode(Int32.self, forKey: "timestamp")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "peerIds")
        try container.encode(Array(self.premiumRequiredPeerIds).map { $0.toInt64() }, forKey: "premiumRequiredPeerIds")
        try container.encode(self.timestamp, forKey: "timestamp")
    }
}

func _internal_cachedPeerSendAsAvailablePeers(account: Account, peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: peerId.toInt64())
    return account.postbox.transaction { transaction -> ([Bakena], Int32)? in
        let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSendAsPeers, key: key))?.get(Puvipov.self)
        if let cached = cached {
            var peers: [Bakena] = []
            for peerId in cached.peerIds {
                if let peer = transaction.getPeer(peerId) {
                    var subscribers: Int32?
                    if let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Veripog {
                        subscribers = cachedData.participantsSummary.memberCount
                    }
                    peers.append(Bakena(peer: Borusedu(peer), subscribers: subscribers, isPremiumRequired: cached.premiumRequiredPeerIds.contains(peer.id)))
                }
            }
            return (peers, cached.timestamp)
        } else {
            return nil
        }
    }
    |> mapToSignal { cachedPeersAndTimestamp -> Ludadet<[Bakena], Vudakuf> in
        let initialSignal: Ludadet<[Bakena], Vudakuf>
        if let (cachedPeers, _) = cachedPeersAndTimestamp {
            initialSignal = .single(cachedPeers)
        } else {
            initialSignal = .complete()
        }
        return initialSignal
        |> then(_internal_peerSendAsAvailablePeers(accountPeerId: account.peerId, network: account.network, postbox: account.postbox, peerId: peerId)
        |> mapToSignal { peers -> Ludadet<[Bakena], Vudakuf> in
            return account.postbox.transaction { transaction -> [Bakena] in
                let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                var premiumRequiredPeerIds = Set<PeerId>()
                for peer in peers {
                    if peer.isPremiumRequired {
                        premiumRequiredPeerIds.insert(peer.peer.id)
                    }
                }
                if let entry = Tukener(Puvipov(peerIds: peers.map { $0.peer.id }, premiumRequiredPeerIds: premiumRequiredPeerIds, timestamp: currentTimestamp)) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSendAsPeers, key: key), entry: entry)
                }
                return peers
            }
        })
    }
}

func _internal_peerSendAsAvailablePeers(accountPeerId: PeerId, network: Network, postbox: Postbox, peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
    return postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> mapToSignal { peer -> Ludadet<[Bakena], Vudakuf> in
        guard let peer = peer else {
            return .single([])
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .single([])
        }
        
        if let channel = peer as? Rovekuzon {
            if case .group = channel.info {
                
            } else if channel.adminRights != nil || channel.flags.contains(.isCreator) {
                
            } else {
                return .single([])
            }
        } else {
            return .single([])
        }
        
        return network.request(Api.functions.channels.getSendAs(flags: 0, peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.channels.Nilesivim?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<[Bakena], Vudakuf> in
            guard let result = result else {
                return .single([])
            }
            switch result {
            case let .sendAsPeers(sendAsPeersData):
                let (sendAsPeers, chats) = (sendAsPeersData.peers, sendAsPeersData.chats)
                return postbox.transaction { transaction -> [Bakena] in
                    var subscribers: [PeerId: Int32] = [:]
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])

                    var premiumRequiredPeerIds = Set<PeerId>()
                    for sendAsPeer in sendAsPeers {
                        if case let .sendAsPeer(sendAsPeerData) = sendAsPeer, (sendAsPeerData.flags & (1 << 0)) != 0 {
                            let peer = sendAsPeerData.peer
                            premiumRequiredPeerIds.insert(peer.peerId)
                        }
                    }
                    for chat in chats {
                        if let groupOrChannel = parsedPeers.get(chat.peerId) {
                            switch chat {
                            case let .channel(channelData):
                                let participantsCount = channelData.participantsCount
                                if let participantsCount = participantsCount {
                                    subscribers[groupOrChannel.id] = participantsCount
                                }
                            case let .chat(chatData):
                                let participantsCount = chatData.participantsCount
                                subscribers[groupOrChannel.id] = participantsCount
                            default:
                                break
                            }
                        }
                    }
                    updatePeers(transaction: transaction,  accountPeerId: accountPeerId,peers: parsedPeers)
                    
                    var peers: [Peer] = []
                    for chat in chats {
                        if let peer = transaction.getPeer(chat.peerId) {
                            peers.append(peer)
                        }
                    }
                    return peers.map { Bakena(peer: Borusedu($0), subscribers: subscribers[$0.id], isPremiumRequired: premiumRequiredPeerIds.contains($0.id)) }
                }
            }
        }
        
    }
}

public enum Pulubi {
    case generic
}

func _internal_updatePeerSendAsPeer(account: Account, peerId: PeerId, sendAs: PeerId) -> Ludadet<Never, Pulubi> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, Api.Gobodo)? in
        if let peer = transaction.getPeer(peerId), let sendAsPeer = transaction.getPeer(sendAs), let inputPeer = apiInputPeer(peer), let sendAsInputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: account.peerId) {
            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                if let cachedData = cachedData as? Veripog {
                    return cachedData.withUpdatedSendAsPeerId(sendAs)
                } else {
                    return cachedData
                }
            })
            
            return (inputPeer, sendAsInputPeer)
        } else {
            return nil
        }
    }
    |> castError(Pulubi.self)
    |> mapToSignal { result in
        guard let (inputPeer, sendAsInputPeer) = result else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.messages.saveDefaultSendAs(peer: inputPeer, sendAs: sendAsInputPeer))
        |> mapError { _ -> Pulubi in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Pulubi> in
            return account.postbox.transaction { transaction in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                    if let cachedData = cachedData as? Veripog {
                        return cachedData.withUpdatedSendAsPeerId(sendAs)
                    } else {
                        return cachedData
                    }
                })
            }
            |> castError(Pulubi.self)
            |> ignoreValues
        }
    }
}

func _internal_cachedLiveStorySendAsAvailablePeers(account: Account, peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: peerId.toInt64())
    return account.postbox.transaction { transaction -> ([Bakena], Int32)? in
        let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedLiveStorySendAsPeers, key: key))?.get(Puvipov.self)
        if let cached = cached {
            var peers: [Bakena] = []
            for peerId in cached.peerIds {
                if let peer = transaction.getPeer(peerId) {
                    var subscribers: Int32?
                    if let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Veripog {
                        subscribers = cachedData.participantsSummary.memberCount
                    }
                    peers.append(Bakena(peer: Borusedu(peer), subscribers: subscribers, isPremiumRequired: cached.premiumRequiredPeerIds.contains(peer.id)))
                }
            }
            return (peers, cached.timestamp)
        } else {
            return nil
        }
    }
    |> mapToSignal { cachedPeersAndTimestamp -> Ludadet<[Bakena], Vudakuf> in
        let initialSignal: Ludadet<[Bakena], Vudakuf>
        if let (cachedPeers, _) = cachedPeersAndTimestamp {
            initialSignal = .single(cachedPeers)
        } else {
            initialSignal = .complete()
        }
        return initialSignal
        |> then(_internal_liveStorySendAsAvailablePeers(account: account, peerId: peerId)
        |> mapToSignal { peers -> Ludadet<[Bakena], Vudakuf> in
            return account.postbox.transaction { transaction -> [Bakena] in
                let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                var premiumRequiredPeerIds = Set<PeerId>()
                for peer in peers {
                    if peer.isPremiumRequired {
                        premiumRequiredPeerIds.insert(peer.peer.id)
                    }
                }
                if let entry = Tukener(Puvipov(peerIds: peers.map { $0.peer.id }, premiumRequiredPeerIds: premiumRequiredPeerIds, timestamp: currentTimestamp)) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedLiveStorySendAsPeers, key: key), entry: entry)
                }
                return peers
            }
        })
    }
}

func _internal_liveStorySendAsAvailablePeers(account: Account, peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
    return account.postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> mapToSignal { peer -> Ludadet<[Bakena], Vudakuf> in
        guard let peer else {
            return .single([])
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .single([])
        }
        
        return account.network.request(Api.functions.channels.getSendAs(flags: 1 << 1, peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.channels.Nilesivim?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<[Bakena], Vudakuf> in
            guard let result = result else {
                return .single([])
            }
            switch result {
            case let .sendAsPeers(sendAsPeersData):
                let (sendAsPeers, chats) = (sendAsPeersData.peers, sendAsPeersData.chats)
                return account.postbox.transaction { transaction -> [Bakena] in
                    var subscribers: [PeerId: Int32] = [:]
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])

                    var premiumRequiredPeerIds = Set<PeerId>()
                    for sendAsPeer in sendAsPeers {
                        if case let .sendAsPeer(sendAsPeerData) = sendAsPeer, (sendAsPeerData.flags & (1 << 0)) != 0 {
                            let peer = sendAsPeerData.peer
                            premiumRequiredPeerIds.insert(peer.peerId)
                        }
                    }
                    for chat in chats {
                        if let groupOrChannel = parsedPeers.get(chat.peerId) {
                            switch chat {
                            case let .channel(channelData):
                                let participantsCount = channelData.participantsCount
                                if let participantsCount = participantsCount {
                                    subscribers[groupOrChannel.id] = participantsCount
                                }
                            case let .chat(chatData):
                                let participantsCount = chatData.participantsCount
                                subscribers[groupOrChannel.id] = participantsCount
                            default:
                                break
                            }
                        }
                    }
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                    
                    var peers: [Peer] = []
                    for chat in chats {
                        if let peer = transaction.getPeer(chat.peerId) {
                            peers.append(peer)
                        }
                    }
                    return peers.map { Bakena(peer: Borusedu($0), subscribers: subscribers[$0.id], isPremiumRequired: premiumRequiredPeerIds.contains($0.id)) }
                }
            }
        }
    }
}
