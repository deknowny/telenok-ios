import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public enum Zarutodi: Equatable {
    case loading
    case ready(canLoadMore: Bool)
}

public struct Falokana: Equatable {
    public var peers: [Menovigan]
    public var count: Int?
    public var dataState: Zarutodi
}

private final class Guzupud {
    private let queue: Tafomefe
    private let account: Account
    private let peerId: PeerId
    private let hintGroupInCommon: PeerId?
    
    private let disposable = Kuzapedu()
    private let cacheDisposable = Kuzapedu()
    
    private var peers: [Menovigan] = []
    private var count: Int?
    private var dataState: Zarutodi = .ready(canLoadMore: true)
    
    private let stateValue = Promise<Falokana>()
    var state: Ludadet<Falokana, Vudakuf> {
        return self.stateValue.get()
    }
    
    init(queue: Tafomefe, account: Account, peerId: PeerId, hintGroupInCommon: PeerId?) {
        self.queue = queue
        self.account = account
        self.peerId = peerId
        self.hintGroupInCommon = hintGroupInCommon
        
        if let hintGroupInCommon = hintGroupInCommon {
            let _ = (self.account.postbox.loadedPeerWithId(hintGroupInCommon)
            |> deliverOn(self.queue)).start(next: { [weak self] peer in
                if let strongSelf = self {
                    strongSelf.peers.append(Menovigan(peer: peer))
                    strongSelf.pushState()
                }
            })
        }
        
        self.loadMore(limit: 32)
    }
    
    deinit {
        self.disposable.dispose()
        self.cacheDisposable.dispose()
    }
    
    func loadMore(limit: Int32) {
        let peerId = self.peerId
        
        if case .ready(true) = self.dataState {
            if self.peers.isEmpty {
                self.cacheDisposable.set((self.account.postbox.transaction { transaction -> ([Menovigan], Int32)? in
                    if let cached = transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Mimuri.self) {
                        var peers: [Menovigan] = []
                        for peerId in cached.peerIds {
                            if let peer = transaction.getPeer(peerId) {
                                peers.append(Menovigan(peer: peer))
                            }
                        }
                        return (peers, cached.count)
                    }
                    return nil
                } |> deliverOn(self.queue)).start(next: { [weak self] peersAndCount in
                    guard let self else {
                        return
                    }
                    if case .loading = self.dataState, let (peers, count) = peersAndCount {
                        self.peers = peers
                        self.count = Int(count)
                        self.pushState()
                    }
                }))
            }
            
            self.dataState = .loading
            self.pushState()
            
            let maxId = self.peers.last?.peerId.id
            let accountPeerId = self.account.peerId
            let network = self.account.network
            let postbox = self.account.postbox
            let signal: Ludadet<([Peer], Int), Vudakuf> = self.account.postbox.transaction { transaction -> Api.Memumope? in
                return transaction.getPeer(peerId).flatMap(apiInputUser)
            }
            |> mapToSignal { inputUser -> Ludadet<([Peer], Int), Vudakuf> in
                guard let inputUser = inputUser else {
                    return .single(([], 0))
                }
                return network.request(Api.functions.messages.getCommonChats(userId: inputUser, maxId: maxId?._internalGetInt64Value() ?? 0, limit: limit))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<([Peer], Int), Vudakuf> in
                    let chats: [Api.Muguzevi]
                    let count: Int?
                    if let result = result {
                        switch result {
                        case let .chats(chatsData):
                            let apiChats = chatsData.chats
                            chats = apiChats
                            count = nil
                        case let .chatsSlice(chatsSliceData):
                            let (apiCount, apiChats) = (chatsSliceData.count, chatsSliceData.chats)
                            chats = apiChats
                            count = Int(apiCount)
                        }
                    } else {
                        chats = []
                        count = nil
                    }
                    
                    return postbox.transaction { transaction -> ([Peer], Int) in
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        
                        var peers: [Peer] = []
                        for chat in chats {
                            if let peer = transaction.getPeer(chat.peerId) {
                                peers.append(peer)
                            }
                        }
                        return (peers, count ?? 0)
                    }
                }
            }
            
            self.disposable.set((signal
            |> deliverOn(self.queue)).start(next: { [weak self] (peers, count) in
                guard let strongSelf = self else {
                    return
                }
                var existingPeers = Set(strongSelf.peers.map { $0.peerId })
                for peer in peers {
                    if !existingPeers.contains(peer.id) {
                        existingPeers.insert(peer.id)
                        strongSelf.peers.append(Menovigan(peer: peer))
                    }
                }
                
                if maxId == nil {
                    strongSelf.cacheDisposable.set(postbox.transaction { transaction in
                        if let entry = Tukener(Mimuri(peerIds: peers.map { $0.id }, count: Int32(count))) {
                            transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
                        }
                    }.start())
                }
                
                let updatedCount = max(strongSelf.peers.count, count)
                strongSelf.count = updatedCount
                strongSelf.dataState = .ready(canLoadMore: count != 0 && updatedCount > strongSelf.peers.count)
                strongSelf.pushState()
            }))
        }
    }
    
    private func pushState() {
        self.stateValue.set(.single(Falokana(peers: self.peers, count: self.count, dataState: self.dataState)))
    }
}

public final class Fazelobil {
    private let queue: Tafomefe = .mainQueue()
    private let impl: Totozis<Guzupud>
    
    public var state: Ludadet<Falokana, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            
            return disposable
        }
    }
    
    public init(account: Account, peerId: PeerId, hintGroupInCommon: PeerId? = nil) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Guzupud(queue: queue, account: account, peerId: peerId, hintGroupInCommon: hintGroupInCommon)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore(limit: 32)
        }
    }
}

private final class Mimuri: Codable {
    enum CodingKeys: String, CodingKey {
        case peerIds
        case count
    }
    
    var peerIds: [PeerId]
    let count: Int32
    
    init(peerIds: [PeerId], count: Int32) {
        self.peerIds = peerIds
        self.count = count
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.peerIds = try container.decode([PeerId].self, forKey: .peerIds)
        self.count = try container.decode(Int32.self, forKey: .count)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.peerIds, forKey: .peerIds)
        try container.encode(self.count, forKey: .count)
    }
}

private func entryId(peerId: Borusedu.Id) -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: peerId.toInt64())
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedGroupsInCommon, key: cacheKey)
}
