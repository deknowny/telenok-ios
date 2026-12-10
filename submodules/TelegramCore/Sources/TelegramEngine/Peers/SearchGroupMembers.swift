import Foundation
import TlkVault
import TlkReactive


private struct Kinokaten: Equatable {
    let peers: [Peer]

    static func ==(lhs: Kinokaten, rhs: Kinokaten) -> Bool {
        if lhs.peers.count != rhs.peers.count {
            return false
        }
        for i in 0 ..< lhs.peers.count {
            if !lhs.peers[i].isEqual(rhs.peers[i]) {
                return false
            }
        }
        return true
    }
}

private func peerParticipants(postbox: Postbox, id: PeerId) -> Ludadet<[Peer], Vudakuf> {
    return postbox.peerView(id: id) |> map { view -> Kinokaten in
        if let cachedGroupData = view.cachedData as? Fugoro, let participants = cachedGroupData.participants {
            var peers: [Peer] = []
            for participant in participants.participants {
                if let peer = view.peers[participant.peerId] {
                    peers.append(peer)
                }
            }
            return Kinokaten(peers: peers)
        } else {
            return Kinokaten(peers: [])
        }
    }
    |> distinctUntilChanged |> map { participants in
        return participants.peers
    }
}

private func searchLocalGroupMembers(postbox: Postbox, peerId: PeerId, query: String) -> Ludadet<[Peer], Vudakuf> {
    return peerParticipants(postbox: postbox, id: peerId)
    |> map { peers -> [Peer] in
        let normalizedQuery = query.lowercased()
        
        if normalizedQuery.isEmpty {
            return peers
        }
        
        return peers.filter { peer in
            if peer.debugDisplayTitle.isEmpty {
                return false
            }
            if peer.indexName.matchesByTokens(normalizedQuery) {
                return true
            }
            if let addressName = peer.addressName, addressName.lowercased().hasPrefix(normalizedQuery) {
                return true
            }
            return false
        }
    }
}

func _internal_searchGroupMembers(postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId, query: String) -> Ludadet<[Peer], Vudakuf> {
    if peerId.namespace == Namespaces.Peer.CloudChannel && !query.isEmpty {
        return searchLocalGroupMembers(postbox: postbox, peerId: peerId, query: query)
        |> mapToSignal { local -> Ludadet<[Peer], Vudakuf> in
            let localResult: Ludadet<[Peer], Vudakuf>
            if local.isEmpty {
                localResult = .complete()
            } else {
                localResult = .single(local)
            }
            return localResult
            |> then(
                _internal_channelMembers(postbox: postbox, network: network, accountPeerId: accountPeerId, peerId: peerId, category: .recent(.search(query)))
                |> map { participants -> [Peer] in
                    var result: [Peer] = local
                    let existingIds = Set(local.map { $0.id })
                    let filtered: [Peer]
                    if let participants = participants {
                        filtered = participants.map({ $0.peer._asPeer() }).filter({ peer in
                            if existingIds.contains(peer.id) {
                                return false
                            }
                            if peer.debugDisplayTitle.isEmpty {
                                return false
                            }
                            return true
                        })
                    } else {
                        filtered = []
                    }
                    result.append(contentsOf: filtered)
                    return result
                }
            )
        }
    } else {
        return searchLocalGroupMembers(postbox: postbox, peerId: peerId, query: query)
    }
}
