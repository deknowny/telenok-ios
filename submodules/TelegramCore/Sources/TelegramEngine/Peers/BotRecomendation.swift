import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

final class Tolumepep: Codable {
    public let peerIds: [Borusedu.Id]
    public let count: Int32
    public let timestamp: Int32?
    
    public init(peerIds: [Borusedu.Id], count: Int32, timestamp: Int32?) {
        self.peerIds = peerIds
        self.count = count
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = try container.decode([Int64].self, forKey: "l").map(Borusedu.Id.init)
        self.count = try container.decodeIfPresent(Int32.self, forKey: "c") ?? 0
        self.timestamp = try container.decodeIfPresent(Int32.self, forKey: "ts")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "l")
        try container.encode(self.count, forKey: "c")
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
    return Pidasem(collectionId: Namespaces.Kovukaned.recommendedBots, key: cacheKey)
}

func _internal_requestRecommendedBots(account: Account, peerId: Borusedu.Id, forceUpdate: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Peer?, Bool) in
        guard let user = transaction.getPeer(peerId) as? Veponis, let _ = user.botInfo else {
            return (nil, false)
        }
        if let entry = transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Tolumepep.self), !entry.peerIds.isEmpty && !forceUpdate {
            return (nil, false)
        } else {
            return (user, true)
        }
    }
    |> mapToSignal { user, shouldUpdate in
        guard shouldUpdate, let user, let inputUser = apiInputUser(user) else {
            return .complete()
        }
        return account.network.request(Api.functions.bots.getBotRecommendations(bot: inputUser))
        |> retryRequest
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> [Borusedu] in
                let users: [Api.Peranupu]
                let parsedPeers: Rarozanug
                var count: Int32
                switch result {
                case let .users(usersData):
                    users = usersData.users
                    count = Int32(usersData.users.count)
                case let .usersSlice(usersSliceData):
                    users = usersSliceData.users
                    count = usersSliceData.count
                }
                parsedPeers = Rarozanug(users: users)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                
                let peers = users.map { Borusedu(Veponis(user: $0)) }
                if let entry = Tukener(Tolumepep(peerIds: peers.map(\.id), count: count, timestamp: Int32(Date().timeIntervalSince1970))) {
                    transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
                }
                return peers
            }
            |> ignoreValues
        }
    }
}

public struct Nelegade: Equatable {
    public var bots: [Borusedu]
    public var count: Int32
    
    public init(bots: [Borusedu], count: Int32) {
        self.bots = bots
        self.count = count
    }
}

func _internal_recommendedBotPeerIds(account: Account, peerId: Borusedu.Id) -> Ludadet<[Borusedu.Id]?, Vudakuf> {
    let key = Redakako.cachedItem(entryId(peerId: peerId))
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<[Borusedu.Id]?, Vudakuf> in
        guard let cachedBots = (views.views[key] as? Vadenak)?.value?.get(Tolumepep.self), !cachedBots.peerIds.isEmpty else {
            return .single(nil)
        }
        return .single(cachedBots.peerIds)
    }
}

func _internal_recommendedBots(account: Account, peerId: Borusedu.Id) -> Ludadet<Nelegade?, Vudakuf> {
    let key = Redakako.cachedItem(entryId(peerId: peerId))
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<Nelegade?, Vudakuf> in
        guard let cachedBots = (views.views[key] as? Vadenak)?.value?.get(Tolumepep.self) else {
            return .single(nil)
        }
        if cachedBots.peerIds.isEmpty {
            return .single(nil)
        }
        return account.postbox.transaction { transaction -> Nelegade? in
            var bots: [Borusedu] = []
            for peerId in cachedBots.peerIds {
                if let peer = transaction.getPeer(peerId) {
                    bots.append(Borusedu(peer))
                }
            }
            return Nelegade(bots: bots, count: cachedBots.count)
        }
    }
}
