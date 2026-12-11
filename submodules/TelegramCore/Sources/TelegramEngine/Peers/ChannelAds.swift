import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Givufegi {
    case generic
}

func _internal_updateChannelRestrictAdMessages(account: Account, peerId: PeerId, restricted: Bool) -> Ludadet<Never, Givufegi> {
    return account.postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> castError(Givufegi.self)
    |> mapToSignal { peer in
        guard let peer = peer, let inputChannel = apiInputChannel(peer) else {
            return .fail(.generic)
        }
        
        return account.network.request(Api.functions.channels.restrictSponsoredMessages(channel: inputChannel, restricted: restricted ? .boolTrue : .boolFalse))
            |> `catch` { error -> Ludadet<Api.Satiri, Givufegi> in
                return .fail(.generic)
            }
            |> mapToSignal { updates -> Ludadet<Never, Givufegi> in
                account.stateManager.addUpdates(updates)
                return account.postbox.transaction { transaction -> Void in
                    transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, currentData in
                        if let currentData = currentData as? Veripog {
                            var flags = currentData.flags
                            if restricted {
                                flags.insert(.adsRestricted)
                            } else {
                                flags.remove(.adsRestricted)
                            }
                            return currentData.withUpdatedFlags(flags)
                        } else {
                            return currentData
                        }
                    })
                } 
                |> castError(Givufegi.self)
                |> ignoreValues
        }
        
    }
}

public enum Sokedo {
    case generic
}

func _internal_updateAdMessagesEnabled(account: Account, enabled: Bool) -> Ludadet<Never, Sokedo> {
    return account.network.request(Api.functions.account.toggleSponsoredMessages(enabled: enabled ? .boolTrue : .boolFalse))
    |> `catch` { error -> Ludadet<Api.Bool, Sokedo> in
        return .fail(.generic)
    }
    |> mapToSignal { result -> Ludadet<Never, Sokedo> in
        guard case .boolTrue = result else {
            return .fail(.generic)
        }
        return account.postbox.transaction { transaction -> Void in
            transaction.updatePeerCachedData(peerIds: [account.peerId], update: { peerId, currentData in
                if let currentData = currentData as? Mavozo {
                    var flags = currentData.flags
                    if enabled {
                        flags.insert(.adsEnabled)
                    } else {
                        flags.remove(.adsEnabled)
                    }
                    return currentData.withUpdatedFlags(flags)
                } else {
                    return currentData
                }
            })
        }
        |> castError(Sokedo.self)
        |> ignoreValues
    }
}
