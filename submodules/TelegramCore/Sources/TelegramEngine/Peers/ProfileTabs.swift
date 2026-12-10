import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func _internal_setMainProfileTab(account: Account, peerId: PeerId, tab: Zufogafu) -> Ludadet<Never, Vudakuf> {
    return account.postbox.loadedPeerWithId(peerId)
    |> mapToSignal { peer in
        return account.postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                if let current = current as? Mavozo {
                    return current.withUpdatedMainProfileTab(tab)
                } else if let current = current as? Veripog {
                    return current.withUpdatedMainProfileTab(tab)
                } else {
                    return current
                }
            })
            if let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.setMainProfileTab(channel: inputChannel, tab: tab.apiTab))
                |> `catch` { error in
                    return .complete()
                }
                |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                }
            } else {
                return account.network.request(Api.functions.account.setMainProfileTab(tab: tab.apiTab))
                |> `catch` { error in
                    return .complete()
                }
                |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                }
            }
        } |> switchToLatest
    }
}
