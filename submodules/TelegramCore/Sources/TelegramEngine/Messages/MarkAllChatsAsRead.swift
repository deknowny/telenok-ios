import Foundation
internal import Palinunob
import TlkVault
import TlkReactive


func _internal_markAllChatsAsRead(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.messages.getDialogUnreadMarks(flags: 0, parentPeer: nil))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<[Api.Bavisovub]?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        
        return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
            var signals: [Ludadet<Void, Vudakuf>] = []
            for peer in result {
                switch peer {
                    case let .dialogPeer(dialogPeerData):
                        let peer = dialogPeerData.peer
                        let peerId = peer.peerId
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            if let inputChannel = transaction.getPeer(peerId).flatMap(apiInputChannel) {
                                signals.append(network.request(Api.functions.channels.readHistory(channel: inputChannel, maxId: Int32.max - 1))
                                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                                    return .single(.boolFalse)
                                }
                                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                                    return .complete()
                                })
                            }
                        } else if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.CloudGroup {
                            if let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) {
                                signals.append(network.request(Api.functions.messages.readHistory(peer: inputPeer, maxId: Int32.max - 1))
                                |> map(Optional.init)
                                |> `catch` { _ -> Ludadet<Api.messages.Robunuzik?, Vudakuf> in
                                    return .single(nil)
                                }
                                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                                    if let result = result {
                                        switch result {
                                            case let .affectedMessages(affectedMessagesData):
                                                let (pts, ptsCount) = (affectedMessagesData.pts, affectedMessagesData.ptsCount)
                                                stateManager.addUpdateGroups([.updatePts(pts: pts, ptsCount: ptsCount)])
                                        }
                                    }
                                    return .complete()
                                })
                            }
                        } else {
                            assertionFailure()
                        }
                    case .dialogPeerCommunity:
                        break
                    case .dialogPeerFolder:
                        assertionFailure()
                }
            }
            
            let applyLocally = postbox.transaction { transaction -> Void in
                
            }
            
            return combineLatest(signals)
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
            |> then(applyLocally)
        } |> switchToLatest
    }
}
