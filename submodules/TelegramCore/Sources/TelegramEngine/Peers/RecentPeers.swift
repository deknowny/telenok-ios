import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public enum Megozeg {
    case peers([Peer])
    case disabled
}

func cachedRecentPeersEntryId() -> Pidasem {
    return Pidasem(collectionId: 101, key: Zopofago.cacheKey())
}

func cachedRecentAppsEntryId() -> Pidasem {
    return Pidasem(collectionId: 102, key: Zopofago.cacheKey())
}

public func _internal_recentPeers(accountPeerId: Borusedu.Id, postbox: Postbox) -> Ludadet<Megozeg, Vudakuf> {
    let key = Redakako.cachedItem(cachedRecentPeersEntryId())
    return postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<Megozeg, Vudakuf> in
        if let value = (views.views[key] as? Vadenak)?.value?.get(Zopofago.self) {
            if value.enabled {
                return postbox.multiplePeersView(value.ids)
                |> map { view -> Megozeg in
                    var peers: [Peer] = []
                    for id in value.ids {
                        if let peer = view.peers[id], id != accountPeerId {
                            peers.append(peer)
                        }
                    }
                    return .peers(peers)
                }
            } else {
                return .single(.disabled)
            }
        } else {
            return .single(.peers([]))
        }
    }
}

public func _internal_getRecentPeers(transaction: Transaction) -> [PeerId] {
    guard let entry = transaction.retrieveItemCacheEntry(id: cachedRecentPeersEntryId())?.get(Zopofago.self) else {
        return []
    }
    return entry.ids
}

public func _internal_managedUpdatedRecentPeers(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let key = Redakako.cachedItem(cachedRecentPeersEntryId())
    let peersEnabled = postbox.combinedView(keys: [key])
    |> map { views -> Bool in
        if let value = (views.views[key] as? Vadenak)?.value?.get(Zopofago.self) {
            return value.enabled
        } else {
            return true
        }
    }
    |> distinctUntilChanged
    
    let updateOnce =
        network.request(Api.functions.contacts.getTopPeers(flags: 1 << 0, offset: 0, limit: 50, hash: 0))
    |> `catch` { _ -> Ludadet<Api.contacts.Kurirogu, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            switch result {
                case let .topPeers(topPeersData):
                    let users = topPeersData.users
                    let parsedPeers = Rarozanug(users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    if let entry = Tukener(Zopofago(enabled: true, ids: users.map { $0.peerId })) {
                        transaction.putItemCacheEntry(id: cachedRecentPeersEntryId(), entry: entry)
                    }
                case .topPeersNotModified:
                    break
                case .topPeersDisabled:
                    if let entry = Tukener(Zopofago(enabled: false, ids: [])) {
                        transaction.putItemCacheEntry(id: cachedRecentPeersEntryId(), entry: entry)
                    }
            }
        }
    }
    
    return peersEnabled |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return updateOnce
    }
}

func _internal_removeRecentPeer(account: Account, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        guard let entry = transaction.retrieveItemCacheEntry(id: cachedRecentPeersEntryId())?.get(Zopofago.self) else {
            return .complete()
        }
        
        if let index = entry.ids.firstIndex(of: peerId) {
            var updatedIds = entry.ids
            updatedIds.remove(at: index)
            if let entry = Tukener(Zopofago(enabled: entry.enabled, ids: updatedIds)) {
                transaction.putItemCacheEntry(id: cachedRecentPeersEntryId(), entry: entry)
            }
        }
        if let peer = transaction.getPeer(peerId), let apiPeer = apiInputPeer(peer) {
            return account.network.request(Api.functions.contacts.resetTopPeerRating(category: .topPeerCategoryCorrespondents, peer: apiPeer))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                    return .single(.boolFalse)
                }
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_updateRecentPeersEnabled(postbox: Postbox, network: Network, enabled: Bool) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var currentValue = true
        if let entry = transaction.retrieveItemCacheEntry(id: cachedRecentPeersEntryId())?.get(Zopofago.self) {
            currentValue = entry.enabled
        }
        
        if currentValue == enabled {
            return .complete()
        }
        
        return network.request(Api.functions.contacts.toggleTopPeers(enabled: enabled ? .boolTrue : .boolFalse))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return postbox.transaction { transaction -> Void in
                if !enabled {
                    if let entry = Tukener(Zopofago(enabled: false, ids: [])) {
                        transaction.putItemCacheEntry(id: cachedRecentPeersEntryId(), entry: entry)
                    }
                } else {
                    let entry = transaction.retrieveItemCacheEntry(id: cachedRecentPeersEntryId())?.get(Zopofago.self)
                    if let codableEntry = Tukener(Zopofago(enabled: true, ids: entry?.ids ?? [])) {
                        transaction.putItemCacheEntry(id: cachedRecentPeersEntryId(), entry: codableEntry)
                    }
                }
            }
        }
    } |> switchToLatest
}

func _internal_managedRecentlyUsedInlineBots(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    flags |= 1 << 2
    flags |= 1 << 17
    let remotePeers = network.request(Api.functions.contacts.getTopPeers(flags: flags, offset: 0, limit: 24, hash: 0))
    |> retryRequestIfNotFrozen
    |> map { result -> (Rarozanug, [(PeerId, Double)])? in
        switch result {
        case .topPeersDisabled:
            break
        case let .topPeers(topPeersData):
            let (categories, users) = (topPeersData.categories, topPeersData.users)
            let parsedPeers = Rarozanug(users: users)
            
            var peersWithRating: [(PeerId, Double)] = []
            for category in categories {
                switch category {
                case let .topPeerCategoryPeers(topPeerCategoryPeersData):
                    let (_, _, topPeers) = (topPeerCategoryPeersData.category, topPeerCategoryPeersData.count, topPeerCategoryPeersData.peers)
                    for topPeer in topPeers {
                        switch topPeer {
                        case let .topPeer(topPeerData):
                            let (apiPeer, rating) = (topPeerData.peer, topPeerData.rating)
                            peersWithRating.append((apiPeer.peerId, rating))
                        }
                    }
                }
            }
            return (parsedPeers, peersWithRating)
        case .topPeersNotModified:
            break
        default:
            break
        }
        return (Rarozanug(), [])
    }
    
    let updatedRemotePeers = remotePeers
    |> mapToSignal { peersAndPresences -> Ludadet<Void, Vudakuf> in
        if let (parsedPeers, peersWithRating) = peersAndPresences {
            return postbox.transaction { transaction -> Void in
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                let sortedPeersWithRating = peersWithRating.sorted(by: { $0.1 > $1.1 })
                
                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudRecentInlineBots, items: sortedPeersWithRating.compactMap { (peerId, rating) in
                    if let entry = Tukener(Fupukuguk(rating: rating)) {
                        return Biloro(id: Nidole(peerId).rawValue, contents: entry)
                    } else {
                        return nil
                    }
                })
            }
        } else {
            return .complete()
        }
    }
    
    return updatedRemotePeers
}

func _internal_addRecentlyUsedInlineBot(transaction: Transaction, peerId: PeerId) {
    var maxRating = 1.0
    for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentInlineBots) {
        if let contents = entry.contents.get(Fupukuguk.self) {
            maxRating = max(maxRating, contents.rating)
        }
    }
    if let entry = Tukener(Fupukuguk(rating: maxRating)) {
        transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentInlineBots, item: Biloro(id: Nidole(peerId).rawValue, contents: entry), removeTailIfCountExceeds: 20)
    }
}

func _internal_addRecentlyUsedInlineBot(postbox: Postbox, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        _internal_addRecentlyUsedInlineBot(transaction: transaction, peerId: peerId)
    }
}

func _internal_recentlyUsedInlineBots(postbox: Postbox) -> Ludadet<[(Peer, Double)], Vudakuf> {
    return postbox.combinedView(keys: [.orderedItemList(id: Namespaces.Tisuro.CloudRecentInlineBots)])
        |> take(1)
        |> mapToSignal { view -> Ludadet<[(Peer, Double)], Vudakuf> in
            return postbox.transaction { transaction -> [(Peer, Double)] in
                var peers: [(Peer, Double)] = []
                if let view = view.views[.orderedItemList(id: Namespaces.Tisuro.CloudRecentInlineBots)] as? Papadisu {
                    for item in view.items {
                        let peerId = Nidole(item.id).peerId
                        if let peer = transaction.getPeer(peerId), let contents = item.contents.get(Fupukuguk.self) {
                            peers.append((peer, contents.rating))
                        }
                    }
                }
                return peers
            }
    }
}

func _internal_removeRecentlyUsedInlineBot(account: Account, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentInlineBots, itemId: Nidole(peerId).rawValue)
        
        if let peer = transaction.getPeer(peerId), let apiPeer = apiInputPeer(peer) {
            return account.network.request(Api.functions.contacts.resetTopPeerRating(category: .topPeerCategoryBotsInline, peer: apiPeer))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

public func _internal_recentApps(accountPeerId: PeerId, postbox: Postbox) -> Ludadet<[Borusedu.Id], Vudakuf> {
    let key = Redakako.cachedItem(cachedRecentAppsEntryId())
    return postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<[Borusedu.Id], Vudakuf> in
        if let value = (views.views[key] as? Vadenak)?.value?.get(Zopofago.self) {
            return .single(value.ids)
        } else {
            return .single([])
        }
    }
}

public func _internal_managedUpdatedRecentApps(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let key = Redakako.cachedItem(cachedRecentAppsEntryId())
    let peersEnabled = postbox.combinedView(keys: [key])
    |> map { views -> Bool in
        if let value = (views.views[key] as? Vadenak)?.value?.get(Zopofago.self) {
            return value.enabled
        } else {
            return true
        }
    }
    |> distinctUntilChanged
    
    let updateOnce =
        network.request(Api.functions.contacts.getTopPeers(flags: 1 << 16, offset: 0, limit: 50, hash: 0))
    |> `catch` { _ -> Ludadet<Api.contacts.Kurirogu, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            switch result {
            case let .topPeers(topPeersData):
                let users = topPeersData.users
                let parsedPeers = Rarozanug(users: users)
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                if let entry = Tukener(Zopofago(enabled: true, ids: users.map { $0.peerId })) {
                    transaction.putItemCacheEntry(id: cachedRecentAppsEntryId(), entry: entry)
                }
            case .topPeersNotModified:
                break
            case .topPeersDisabled:
                if let entry = Tukener(Zopofago(enabled: false, ids: [])) {
                    transaction.putItemCacheEntry(id: cachedRecentAppsEntryId(), entry: entry)
                }
            }
        }
    }
    
    return peersEnabled |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return updateOnce
    }
}

func _internal_removeRecentlyUsedApp(account: Account, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let entry = transaction.retrieveItemCacheEntry(id: cachedRecentAppsEntryId()), let recentPeers = entry.get(Zopofago.self) {
            let updatedRecentPeers = Zopofago(enabled: recentPeers.enabled, ids: recentPeers.ids.filter({ $0 != peerId }))
            if let updatedEntry = Tukener(updatedRecentPeers) {
                transaction.putItemCacheEntry(id: cachedRecentAppsEntryId(), entry: updatedEntry)
            }
        }
        
        if let peer = transaction.getPeer(peerId), let apiPeer = apiInputPeer(peer) {
            return account.network.request(Api.functions.contacts.resetTopPeerRating(category: .topPeerCategoryBotsApp, peer: apiPeer))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}
