import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

final class Bekoruruz: Codable {
    public let peerIds: [Borusedu.Id]
    public let count: Int32
    public let isHidden: Bool
    public let timestamp: Int32?
    
    public init(peerIds: [Borusedu.Id], count: Int32, isHidden: Bool, timestamp: Int32?) {
        self.peerIds = peerIds
        self.count = count
        self.isHidden = isHidden
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = try container.decode([Int64].self, forKey: "l").map(Borusedu.Id.init)
        self.count = try container.decodeIfPresent(Int32.self, forKey: "c") ?? 0
        self.isHidden = try container.decode(Bool.self, forKey: "h")
        self.timestamp = try container.decodeIfPresent(Int32.self, forKey: "ts")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "l")
        try container.encode(self.count, forKey: "c")
        try container.encode(self.isHidden, forKey: "h")
        try container.encodeIfPresent(self.timestamp, forKey: "ts")
    }
}

private func entryId(peerId: Borusedu.Id?) -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    if let peerId {
        cacheKey.setInt64(0, value: peerId.toInt64())
    } else {
        cacheKey.setInt64(0, value: 0)
    }
    return Pidasem(collectionId: Namespaces.Kovukaned.recommendedChannels, key: cacheKey)
}

private func appsEntryId() -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: 0)
    return Pidasem(collectionId: Namespaces.Kovukaned.recommendedApps, key: cacheKey)
}

func _internal_requestRecommendedChannels(account: Account, peerId: Borusedu.Id?, forceUpdate: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Peer?, Bool) in
        if let peerId {
            guard let channel = transaction.getPeer(peerId) as? Rovekuzon, case .broadcast = channel.info else {
                return (nil, false)
            }
            if let entry = transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Bekoruruz.self), !entry.peerIds.isEmpty && !forceUpdate {
                return (nil, false)
            } else {
                return (channel, true)
            }
        } else {
            if let entry = transaction.retrieveItemCacheEntry(id: entryId(peerId: nil))?.get(Bekoruruz.self), !entry.peerIds.isEmpty && !forceUpdate {
                var shouldUpdate = false
                if let timestamp = entry.timestamp {
                    if timestamp + 60 * 60 < Int32(Date().timeIntervalSince1970) {
                        shouldUpdate = true
                    }
                } else {
                    shouldUpdate = true
                }
                return (nil, shouldUpdate)
            } else {
                return (nil, true)
            }
        }
    }
    |> mapToSignal { channel, shouldUpdate in
        if !shouldUpdate {
            return .complete()
        }
        var inputChannel: Api.Makonavif?
        if peerId != nil {
            if let inputChannelValue = channel.flatMap(apiInputChannel) {
                inputChannel = inputChannelValue
            } else {
                return .complete()
            }
        }
        
        var flags: Int32 = 0
        if inputChannel != nil {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.channels.getChannelRecommendations(flags: flags, channel: inputChannel))
        |> retryRequest
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> [Borusedu] in
                let chats: [Api.Muguzevi]
                let parsedPeers: Rarozanug
                var count: Int32
                switch result {
                case let .chats(chatsData):
                    let apiChats = chatsData.chats
                    chats = apiChats
                    count = Int32(apiChats.count)
                case let .chatsSlice(chatsSliceData):
                    let (apiCount, apiChats) = (chatsSliceData.count, chatsSliceData.chats)
                    chats = apiChats
                    count = apiCount
                }
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                var peers: [Borusedu] = []
                for chat in chats {
                    if let peer = transaction.getPeer(chat.peerId) {
                        peers.append(Borusedu(peer))
                        if case let .channel(channelData) = chat, let participantsCount = channelData.participantsCount {
                            transaction.updatePeerCachedData(peerIds: Set([peer.id]), update: { _, current in
                                var current = current as? Veripog ?? Veripog()
                                var participantsSummary = current.participantsSummary
                                
                                participantsSummary.memberCount = participantsCount
                                
                                current = current.withUpdatedParticipantsSummary(participantsSummary)
                                return current
                            })
                        }
                    }
                }
                if let entry = Tukener(Bekoruruz(peerIds: peers.map(\.id), count: count, isHidden: false, timestamp: Int32(Date().timeIntervalSince1970))) {
                    transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
                }
                return peers
            }
            |> ignoreValues
        }
    }
}

func _internal_requestRecommendedApps(account: Account, forceUpdate: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Peer?, Bool) in
        if let entry = transaction.retrieveItemCacheEntry(id: appsEntryId())?.get(Bekoruruz.self), !entry.peerIds.isEmpty && !forceUpdate {
            var shouldUpdate = false
            if let timestamp = entry.timestamp {
                if timestamp + 60 * 60 < Int32(Date().timeIntervalSince1970) {
                    shouldUpdate = true
                }
            } else {
                shouldUpdate = true
            }
            return (nil, shouldUpdate)
        } else {
            return (nil, true)
        }
    }
    |> mapToSignal { channel, shouldUpdate in
        if !shouldUpdate {
            return .complete()
        }
        return account.network.request(Api.functions.bots.getPopularAppBots(offset: "", limit: 100))
        |> retryRequest
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> [Borusedu] in
                let users: [Api.Peranupu]
                let parsedPeers: Rarozanug
                switch result {
                case let .popularAppBots(popularAppBotsData):
                    let (nextOffset, apiUsers) = (popularAppBotsData.nextOffset, popularAppBotsData.users)
                    let _ = nextOffset
                    users = apiUsers
                }
                parsedPeers = Rarozanug(transaction: transaction, chats: [], users: users)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                var peers: [Borusedu] = []
                for user in users {
                    if let peer = transaction.getPeer(user.peerId) {
                        peers.append(Borusedu(peer))
                    }
                }
                if let entry = Tukener(Bekoruruz(peerIds: peers.map(\.id), count: Int32(peers.count), isHidden: false, timestamp: Int32(Date().timeIntervalSince1970))) {
                    transaction.putItemCacheEntry(id: appsEntryId(), entry: entry)
                }
                return peers
            }
            |> ignoreValues
        }
    }
}

public struct Legonet: Equatable {
    public struct Channel: Equatable {
        public var peer: Borusedu
        public var subscribers: Int32
        
        public init(peer: Borusedu, subscribers: Int32) {
            self.peer = peer
            self.subscribers = subscribers
        }
    }
    
    public var channels: [Channel]
    public var count: Int32
    public var isHidden: Bool
    
    public init(channels: [Channel], count: Int32, isHidden: Bool) {
        self.channels = channels
        self.count = count
        self.isHidden = isHidden
    }
}

func _internal_recommendedChannelPeerIds(account: Account, peerId: Borusedu.Id?) -> Ludadet<[Borusedu.Id]?, Vudakuf> {
    let key = Redakako.cachedItem(entryId(peerId: peerId))
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<[Borusedu.Id]?, Vudakuf> in
        guard let cachedChannels = (views.views[key] as? Vadenak)?.value?.get(Bekoruruz.self), !cachedChannels.peerIds.isEmpty else {
            return .single(nil)
        }
        return .single(cachedChannels.peerIds)
    }
}

func _internal_recommendedAppPeerIds(account: Account) -> Ludadet<[Borusedu.Id]?, Vudakuf> {
    let key = Redakako.cachedItem(appsEntryId())
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<[Borusedu.Id]?, Vudakuf> in
        guard let cachedChannels = (views.views[key] as? Vadenak)?.value?.get(Bekoruruz.self), !cachedChannels.peerIds.isEmpty else {
            return .single(nil)
        }
        return .single(cachedChannels.peerIds)
    }
}

func _internal_recommendedChannels(account: Account, peerId: Borusedu.Id?) -> Ludadet<Legonet?, Vudakuf> {
    let key = Redakako.cachedItem(entryId(peerId: peerId))
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<Legonet?, Vudakuf> in
        guard let cachedChannels = (views.views[key] as? Vadenak)?.value?.get(Bekoruruz.self) else {
            return .single(nil)
        }
        if cachedChannels.peerIds.isEmpty {
            if peerId != nil {
                return .single(nil)
            } else {
                return .single(Legonet(channels: [], count: 0, isHidden: false))
            }
        }
        return account.postbox.multiplePeersView(cachedChannels.peerIds)
        |> mapToSignal { view in
            return account.postbox.transaction { transaction -> Legonet? in
                var channels: [Legonet.Channel] = []
                for peerId in cachedChannels.peerIds {
                    if let peer = view.peers[peerId] as? Rovekuzon, let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Veripog {
                        if case .member = peer.participationStatus {
                        } else {
                            channels.append(Legonet.Channel(peer: Borusedu(peer), subscribers: cachedData.participantsSummary.memberCount ?? 0))
                        }
                    }
                }
                return Legonet(channels: channels, count: cachedChannels.count, isHidden: cachedChannels.isHidden)
            }
        }
    }
}

func _internal_toggleRecommendedChannelsHidden(account: Account, peerId: Borusedu.Id, hidden: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction in
        if let cachedChannels = transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Bekoruruz.self) {
            if let entry = Tukener(Bekoruruz(peerIds: cachedChannels.peerIds, count: cachedChannels.count, isHidden: hidden, timestamp: cachedChannels.timestamp)) {
                transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
            }
        }
    }
    |> ignoreValues
}
