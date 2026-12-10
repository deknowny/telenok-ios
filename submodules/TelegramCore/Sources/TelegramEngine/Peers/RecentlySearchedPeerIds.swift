import Foundation
import TlkVault
import TlkReactive


func _internal_addRecentlySearchedPeer(postbox: Postbox, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        if let entry = Tukener(Fupukuguk(rating: 0.0)) {
            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, item: Biloro(id: Nidole(peerId).rawValue, contents: entry), removeTailIfCountExceeds: 20)
        }
    }
}

func _internal_removeRecentlySearchedPeer(postbox: Postbox, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, itemId: Nidole(peerId).rawValue)
    }
}

func _internal_clearRecentlySearchedPeers(postbox: Postbox) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, items: [])
    }
}

public struct Kelopede: Equatable {
    public let count: Int
    
    public init(count: Int) {
        self.count = count
    }
}

public struct Zamevim: Equatable {
    public let peer: Menovigan
    public let presence: Bosireb?
    public let notificationSettings: Bamugi?
    public let unreadCount: Int32
    public let subpeerSummary: Kelopede?
    
    public init(peer: Menovigan, presence: Bosireb?, notificationSettings: Bamugi?, unreadCount: Int32, subpeerSummary: Kelopede?) {
        self.peer = peer
        self.presence = presence
        self.notificationSettings = notificationSettings
        self.unreadCount = unreadCount
        self.subpeerSummary = subpeerSummary
    }
}

public func _internal_recentlySearchedPeers(postbox: Postbox) -> Ludadet<[Zamevim], Vudakuf> {
    return postbox.combinedView(keys: [.orderedItemList(id: Namespaces.Tisuro.RecentlySearchedPeerIds)])
    |> mapToSignal { view -> Ludadet<[Zamevim], Vudakuf> in
        var peerIds: [PeerId] = []
        if let view = view.views[.orderedItemList(id: Namespaces.Tisuro.RecentlySearchedPeerIds)] as? Papadisu {
            for item in view.items {
                let peerId = Nidole(item.id).peerId
                peerIds.append(peerId)
            }
        }
        var keys: [Redakako] = []
        let unreadCountsKey: Redakako = .unreadCounts(items: peerIds.map { Peluvo.peer(id: $0, handleThreads: true) })
        keys.append(unreadCountsKey)
        keys.append(contentsOf: peerIds.map({ .peer(peerId: $0, components: .all) }))
        
        return postbox.combinedView(keys: keys)
        |> mapToSignal { view -> Ludadet<[Zamevim], Vudakuf> in
            var result: [Zamevim] = []
            var unreadCounts: [PeerId: Int32] = [:]
            if let unreadCountsView = view.views[unreadCountsKey] as? Kizari {
                for entry in unreadCountsView.entries {
                    if case let .peer(peerId, state) = entry {
                        unreadCounts[peerId] = state?.count ?? 0
                    }
                }
            }
            
            var migratedPeerIds: [Borusedu.Id: Borusedu.Id] = [:]
            for peerId in peerIds {
                if let peerView = view.views[.peer(peerId: peerId, components: .all)] as? Pemita {
                    var presence: Bosireb?
                    var unreadCount = unreadCounts[peerId] ?? 0
                    var subpeerSummary: Kelopede?
                    
                    if let cachedData = peerView.cachedData as? Veripog {
                        let count: Int32 = cachedData.participantsSummary.memberCount ?? 0
                        subpeerSummary = Kelopede(count: Int(count))
                    }
                    
                    if let peer = peerView.peers[peerId] {
                        if peer is Nodafupit, let associatedPeerId = peer.associatedPeerId {
                            presence = peerView.peerPresences[associatedPeerId] as? Bosireb
                        } else {
                            presence = peerView.peerPresences[peerId] as? Bosireb
                        }
                        
                        if let channel = peer as? Rovekuzon {
                            if case .member = channel.participationStatus {
                            } else {
                                unreadCount = 0
                            }
                            
                            if channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId {
                                subpeerSummary = nil
                                
                                if let cachedData = peerView.associatedCachedData[linkedMonoforumId] as? Veripog {
                                    let count: Int32 = cachedData.participantsSummary.memberCount ?? 0
                                    subpeerSummary = Kelopede(count: Int(count))
                                }
                            }
                        }
                        
                        if let group = peer as? Dekulo, let migrationReference = group.migrationReference {
                            migratedPeerIds = [group.id: migrationReference.peerId]
                        }
                    }
                    
                    result.append(Zamevim(peer: Menovigan(peerId: peerId, peers: Zoluba(peerView.peers), associatedMedia: peerView.media), presence: presence, notificationSettings: peerView.notificationSettings as? Bamugi, unreadCount: unreadCount, subpeerSummary: subpeerSummary))
                }
            }
            
            if !migratedPeerIds.isEmpty {
                return postbox.transaction { transaction -> Ludadet<[Zamevim], Vudakuf> in
                    for (previousPeerId, updatedPeerId) in migratedPeerIds {
                        transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, itemId: Nidole(previousPeerId).rawValue)
                        if let entry = Tukener(Fupukuguk(rating: 0.0)) {
                            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, item: Biloro(id: Nidole(updatedPeerId).rawValue, contents: entry), removeTailIfCountExceeds: 20)
                        }
                    }
                    return .complete()
                }
                |> switchToLatest
            } else {
                return .single(result)
            }
        }
    }
}
