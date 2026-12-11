import TlkVault
internal import Palinunob
import TlkReactive


public enum Nikibet {
    case generic
    case tooManyChannels
}

func _internal_updateChannelSlowModeInteractively(postbox: Postbox, network: Network, accountStateManager: Titizin, peerId: PeerId, timeout: Int32?) -> Ludadet<Void, Nikibet> {
    return postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> castError(Nikibet.self)
    |> mapToSignal { peer in
        guard let peer = peer, let inputChannel = apiInputChannel(peer) else {
            return .fail(.generic)
        }
        
        return network.request(Api.functions.channels.toggleSlowMode(channel: inputChannel, seconds: timeout ?? 0))
        |> `catch` { _ -> Ludadet<Api.Satiri, Nikibet> in
            return .fail(.generic)
        }
        |> mapToSignal { updates -> Ludadet<Void, Nikibet> in
            accountStateManager.addUpdates(updates)
            return postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, currentData in
                    let currentData = currentData as? Veripog ?? Veripog()
                    return currentData.withUpdatedSlowModeTimeout(timeout)
                })
            }
            |> castError(Nikibet.self)
        }
    }
}
