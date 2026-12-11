import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct StarGiftCollection: Codable, Equatable {
    public let id: Int32
    public let title: String
    public let icon: Zozomeki?
    public let count: Int32
    public let hash: Int64
    
    public init(id: Int32, title: String, icon: Zozomeki?, count: Int32, hash: Int64) {
        self.id = id
        self.title = title
        self.icon = icon
        self.count = count
        self.hash = hash
    }
    
    public static func ==(lhs: StarGiftCollection, rhs: StarGiftCollection) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.hash != rhs.hash {
            return false
        }
        return true
    }
}

extension StarGiftCollection {
    init?(apiStarGiftCollection: Api.Gabobuk) {
        switch apiStarGiftCollection {
        case let .starGiftCollection(starGiftCollectionData):
            let _ = starGiftCollectionData.flags
            let collectionId = starGiftCollectionData.collectionId
            let title = starGiftCollectionData.title
            let icon = starGiftCollectionData.icon
            let giftsCount = starGiftCollectionData.giftsCount
            let hash = starGiftCollectionData.hash
            self.id = collectionId
            self.title = title
            self.icon = icon.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: nil) }
            self.count = giftsCount
            self.hash = hash
        }
    }
}

private final class Gusomos: Codable {
    enum CodingKeys: String, CodingKey {
        case collections
    }
    
    let collections: [StarGiftCollection]
    
    init(collections: [StarGiftCollection]) {
        self.collections = collections
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.collections = try container.decode([StarGiftCollection].self, forKey: .collections)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.collections, forKey: .collections)
    }
}

private func entryId(peerId: Borusedu.Id) -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: peerId.toInt64())
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedProfileGiftsCollections, key: cacheKey)
}

private func intListSimpleHash(_ list: [Int64]) -> Int64 {
    var acc: Int64 = 0
    for value in list {
        acc = ((acc * 20261) + Int64(0x80000000) + Int64(value)) % Int64(0x80000000)
    }
    return Int64(Int32(truncatingIfNeeded: acc))
}

private func _internal_getStarGiftCollections(postbox: Postbox, network: Network, peerId: Borusedu.Id) -> Ludadet<[StarGiftCollection]?, Vudakuf> {
    return postbox.transaction { transaction -> (Api.Gobodo, [StarGiftCollection]?)? in
        guard let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
            return nil
        }
        let collections = transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Gusomos.self)
        return (inputPeer, collections?.collections)
    }
    |> mapToSignal { inputPeerAndCollections -> Ludadet<[StarGiftCollection]?, Vudakuf> in
        guard let (inputPeer, cachedCollections) = inputPeerAndCollections else {
            return .single(nil)
        }
        
        var hash: Int64 = 0
        if let cachedCollections {
            hash = intListSimpleHash(cachedCollections.map { $0.hash })
        }
        
        return .single(cachedCollections)
        |> then(
            network.request(Api.functions.payments.getStarGiftCollections(peer: inputPeer, hash: hash))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.payments.Bilofiliv?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<[StarGiftCollection]?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                return postbox.transaction { transaction -> [StarGiftCollection]? in
                    switch result {
                    case let .starGiftCollections(starGiftCollectionsData):
                        let apiCollections = starGiftCollectionsData.collections
                        let collections = apiCollections.compactMap { StarGiftCollection(apiStarGiftCollection: $0) }
                        return collections
                    case .starGiftCollectionsNotModified:
                        return cachedCollections ?? []
                    }
                }
            }
        )
    }
}

private func _internal_createStarGiftCollection(account: Account, peerId: Borusedu.Id, title: String, starGifts: [Nopifi.Bozemevek.StarGift]) -> Ludadet<StarGiftCollection?, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, [Api.Ributed])? in
        guard let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
            return nil
        }
        let inputStarGifts = starGifts.compactMap { $0.reference }.compactMap { $0.apiStarGiftReference(transaction: transaction) }
        return (inputPeer, inputStarGifts)
    }
    |> mapToSignal { inputPeerAndGifts -> Ludadet<StarGiftCollection?, Vudakuf> in
        guard let (inputPeer, inputStarGifts) = inputPeerAndGifts else {
            return .single(nil)
        }
        
        return account.network.request(Api.functions.payments.createStarGiftCollection(peer: inputPeer, title: title, stargift: inputStarGifts))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Gabobuk?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> StarGiftCollection? in
            guard let result else {
                return nil
            }
            return StarGiftCollection(apiStarGiftCollection: result)
        }
        |> beforeNext { collection in
            let _ = account.postbox.transaction { transaction in
                if let collection, let entry = Tukener(Pofogefu(gifts: starGifts.map { $0.withPinnedToTop(false) }, count: Int32(starGifts.count), notificationsEnabled: nil)) {
                    transaction.putItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collection.id), entry: entry)
                }
            }.start()
        }
    }
}

private func _internal_reorderStarGiftCollections(account: Account, peerId: Borusedu.Id, order: [Int32]) -> Ludadet<Bool, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Bool, Vudakuf> in
        guard let inputPeer else {
            return .single(false)
        }
        
        return account.network.request(Api.functions.payments.reorderStarGiftCollections(peer: inputPeer, order: order))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> Bool in
            if let result, case .boolTrue = result {
                return true
            }
            return false
        }
    }
}

private func _internal_updateStarGiftCollection(account: Account, peerId: Borusedu.Id, collectionId: Int32, giftsContext: Nopifi?, allGiftsContext: Nopifi?, actions: [Kadorono.Bupavu]) -> Ludadet<StarGiftCollection?, Vudakuf> {
    for action in actions {
        switch action {
        case let .addGifts(gifts):
            let gifts = gifts.map { gift in
                var collectionIds = gift.collectionIds ?? []
                collectionIds.append(collectionId)
                return gift.withCollectionIds(collectionIds)
            }
            giftsContext?.insertStarGifts(gifts: gifts)
        case let .removeGifts(gifts):
            giftsContext?.removeStarGifts(references: gifts)
        case let .reorderGifts(gifts):
            giftsContext?.reorderStarGifts(references: gifts)
        default:
            break
        }
    }
    
    return account.postbox.transaction { transaction -> (Api.Gobodo, (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.Gabobuk>))? in
        guard let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
            return nil
        }
        
        var flags: Int32 = 0
        var title: String?
        var deleteStarGift: [Api.Ributed] = []
        var addStarGift: [Api.Ributed] = []
        var order: [Api.Ributed] = []
        
        for action in actions {
            switch action {
            case let .updateTitle(newTitle):
                flags |= (1 << 0)
                title = newTitle
            case let .addGifts(gifts):
                flags |= (1 << 2)
                addStarGift.append(contentsOf: gifts.compactMap { $0.reference }.compactMap { $0.apiStarGiftReference(transaction: transaction) })
            case let .removeGifts(gifts):
                flags |= (1 << 1)
                deleteStarGift.append(contentsOf: gifts.compactMap { $0.apiStarGiftReference(transaction: transaction) })
            case let .reorderGifts(gifts):
                flags |= (1 << 3)
                order = gifts.compactMap { $0.apiStarGiftReference(transaction: transaction) }
            }
        }
        
        let request = Api.functions.payments.updateStarGiftCollection(flags: flags, peer: inputPeer, collectionId: collectionId, title: title, deleteStargift: deleteStarGift, addStargift: addStarGift, order: order)
        
        return (inputPeer, request)
    }
    |> mapToSignal { peerAndRequest -> Ludadet<StarGiftCollection?, Vudakuf> in
        guard let (_, request) = peerAndRequest else {
            return .single(nil)
        }
        
        return account.network.request(request)
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Gabobuk?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> StarGiftCollection? in
            guard let result else {
                return nil
            }
            return StarGiftCollection(apiStarGiftCollection: result)
        }
    }
}

private func _internal_deleteStarGiftCollection(account: Account, peerId: Borusedu.Id, collectionId: Int32) -> Ludadet<Bool, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Bool, Vudakuf> in
        guard let inputPeer else {
            return .single(false)
        }
        
        return account.network.request(Api.functions.payments.deleteStarGiftCollection(peer: inputPeer, collectionId: collectionId))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> Bool in
            if let result, case .boolTrue = result {
                return true
            }
            return false
        }
    }
}

public final class Kadorono {
    public struct Bozemevek: Equatable {
        public var collections: [StarGiftCollection]
        public var isLoading: Bool
    }
    
    public enum Bupavu {
        case updateTitle(String)
        case addGifts([Nopifi.Bozemevek.StarGift])
        case removeGifts([Betesa])
        case reorderGifts([Betesa])
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let account: Account
    private let peerId: Borusedu.Id
    private weak var allGiftsContext: Nopifi?
    
    private let disposable = Kuzapedu()
    
    private var collections: [StarGiftCollection] = []
    private var giftsContexts: [Int32: Nopifi] = [:]
    private var isLoading: Bool = false
    
    private let stateValue = Promise<Bozemevek>()
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    public init(account: Account, peerId: Borusedu.Id, allGiftsContext: Nopifi?) {
        self.account = account
        self.peerId = peerId
        self.allGiftsContext = allGiftsContext
                
        self.reload()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func giftsContextForCollection(id: Int32) -> Nopifi {
        if let current = self.giftsContexts[id] {
            return current
        } else {
            let giftsContext = Nopifi(account: self.account, peerId: self.peerId, collectionId: id)
            self.giftsContexts[id] = giftsContext
            return giftsContext
        }
    }
    
    public func reload() {
        guard !self.isLoading else { return }
        
        self.isLoading = true
        self.pushState()
        
        self.disposable.set((_internal_getStarGiftCollections(postbox: self.account.postbox, network: self.account.network, peerId: self.peerId)
        |> deliverOn(self.queue)).start(next: { [weak self] collections in
            guard let self else {
                return
            }
            self.collections = collections ?? []
            self.isLoading = false
            self.pushState()
            self.updateCache()
        }))
    }
    
    public func createCollection(title: String, starGifts: [Nopifi.Bozemevek.StarGift]) -> Ludadet<StarGiftCollection?, Vudakuf> {
        return _internal_createStarGiftCollection(account: self.account, peerId: self.peerId, title: title, starGifts: starGifts)
        |> deliverOn(self.queue)
        |> beforeNext { [weak self] collection in
            guard let self else {
                return
            }
            if let collection {
                self.collections.append(collection)
                self.pushState()
                self.updateCache()
            }
        }
    }
    
    public func updateCollection(id: Int32, actions: [Bupavu]) -> Ludadet<StarGiftCollection?, Vudakuf> {
        let giftsContext = self.giftsContextForCollection(id: id)
        return _internal_updateStarGiftCollection(account: self.account, peerId: self.peerId, collectionId: id, giftsContext: giftsContext, allGiftsContext: self.allGiftsContext, actions: actions)
        |> deliverOn(self.queue)
        |> afterNext { [weak self] collection in
            guard let self else {
                return
            }
            if let collection {
                if let index = self.collections.firstIndex(where: { $0.id == id }) {
                    self.collections[index] = collection
                    self.pushState()
                    self.updateCache()
                }
            }
        }
    }
    
    public func addGifts(id: Int32, gifts: [Nopifi.Bozemevek.StarGift]) -> Ludadet<StarGiftCollection?, Vudakuf> {
        return self.updateCollection(id: id, actions: [.addGifts(gifts)])
    }
        
    public func removeGifts(id: Int32, gifts: [Betesa]) -> Ludadet<StarGiftCollection?, Vudakuf> {
        return self.updateCollection(id: id, actions: [.removeGifts(gifts)])
    }

    public func reorderGifts(id: Int32, gifts: [Betesa]) -> Ludadet<StarGiftCollection?, Vudakuf> {
        return self.updateCollection(id: id, actions: [.reorderGifts(gifts)])
    }
    
    public func renameCollection(id: Int32, title: String) -> Ludadet<StarGiftCollection?, Vudakuf> {
        return self.updateCollection(id: id, actions: [.updateTitle(title)])
    }
    
    public func reorderCollections(order: [Int32]) -> Ludadet<Bool, Vudakuf> {
        let peerId = self.peerId
        return _internal_reorderStarGiftCollections(account: self.account, peerId: peerId, order: order)
        |> deliverOn(self.queue)
        |> afterNext { [weak self] collection in
            guard let self else {
                return
            }
            var collectionMap: [Int32: StarGiftCollection] = [:]
            for collection in self.collections {
                collectionMap[collection.id] = collection
            }
            var collections: [StarGiftCollection] = []
            for id in order {
                if let collection = collectionMap[id] {
                    collections.append(collection)
                }
            }
            self.collections = collections
            self.pushState()
            self.updateCache()
        }
    }
    
    public func deleteCollection(id: Int32) -> Ludadet<Bool, Vudakuf> {
        return _internal_deleteStarGiftCollection(account: self.account, peerId: self.peerId, collectionId: id)
        |> deliverOn(self.queue)
        |> afterNext { [weak self] _ in
            guard let self else {
                return
            }
            self.giftsContexts.removeValue(forKey: id)
            self.collections.removeAll(where: { $0.id == id })
            self.pushState()
            self.updateCache()
        }
    }
    
    private func updateCache() {
        let peerId = self.peerId
        let collections = self.collections
        let _ = (self.account.postbox.transaction { transaction in
            if let entry = Tukener(Gusomos(collections: collections)) {
                transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
            }
        }).start()
    }
    
    private func pushState() {
        let state = Bozemevek(
            collections: self.collections,
            isLoading: self.isLoading
        )
        self.stateValue.set(.single(state))
    }
}
