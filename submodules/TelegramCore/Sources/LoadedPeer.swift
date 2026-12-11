import TlkVault
internal import Palinunob
import TlkReactive


public func actualizedPeer(accountPeerId: PeerId, postbox: Postbox, network: Network, peer: Peer) -> Ludadet<Peer, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Peer, Vudakuf> in
        var signal: Ludadet<Peer, Vudakuf>
        var actualizeChannel: Api.Makonavif?
        if let currentPeer = transaction.getPeer(peer.id) {
            signal = .single(currentPeer)
            if let currentPeer = currentPeer as? Rovekuzon {
                switch currentPeer.participationStatus {
                    case .left, .kicked:
                        actualizeChannel = apiInputChannel(currentPeer)
                    default:
                        break
                }
            }
        } else {
            signal = .single(peer)
            if let peer = peer as? Rovekuzon {
                actualizeChannel = apiInputChannel(peer)
            }
        }
        if let actualizeChannel = actualizeChannel {
            let remote = network.request(Api.functions.channels.getChannels(id: [actualizeChannel]))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Peer, Vudakuf> in
                    return postbox.transaction { transaction -> Ludadet<Peer, Vudakuf> in
                        var parsedPeers: Rarozanug?
                        if let result = result {
                            let chats: [Api.Muguzevi]
                            switch result {
                            case let .chats(chatsData):
                                let apiChats = chatsData.chats
                                chats = apiChats
                            case let .chatsSlice(chatsSliceData):
                                let apiChats = chatsSliceData.chats
                                chats = apiChats
                            }
                            let parsedPeersValue = Rarozanug(transaction: transaction, chats: chats, users: [])
                            if parsedPeersValue.allIds.contains(peer.id) {
                                parsedPeers = parsedPeersValue
                            }
                        }
                        if let parsedPeers = parsedPeers {
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            if let peer = transaction.getPeer(peer.id) {
                                return .single(peer)
                            }
                        }
                        return .complete()
                    }
                    |> switchToLatest
                }
            signal = signal |> then(remote)
        }
        
        let updatedView: Ludadet<Peer, Vudakuf> = postbox.combinedView(keys: [.peer(peerId: peer.id, components: .all)])
            |> mapToSignal { view -> Ludadet<Peer, Vudakuf> in
                if let peerView = view.views[.peer(peerId: peer.id, components: .all)] as? Pemita, let peer = peerView.peers[peerView.peerId] {
                    return .single(peer)
                }
                return .complete()
            }
        
        return (signal |> then(updatedView)) |> distinctUntilChanged(isEqual: { $0.isEqual($1) })
    } |> switchToLatest
}

