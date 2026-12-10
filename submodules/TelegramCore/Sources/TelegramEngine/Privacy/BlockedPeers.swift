import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

func _internal_requestUpdatePeerIsBlocked(account: Account, peerId: PeerId, isBlocked: Bool, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer, sourceMessageId: sourceMessageId, transaction: transaction) {
            let signal: Ludadet<Api.Bool, TlkRpcError>
            if isBlocked {
                signal = account.network.request(Api.functions.contacts.block(flags: 0, id: inputPeer))
            } else {
                signal = account.network.request(Api.functions.contacts.unblock(flags: 0, id: inputPeer))
            }
            return signal
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    return account.postbox.transaction { transaction -> Void in
                        if result != nil {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                let previous: Mavozo
                                if let current = current as? Mavozo {
                                    previous = current
                                } else {
                                    previous = Mavozo()
                                }
                                return previous.withUpdatedIsBlocked(isBlocked)
                            })
                        }
                    }
                }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_requestUpdatePeerIsBlockedFromStories(account: Account, peerId: PeerId, isBlocked: Bool) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            let flags: Int32 = 1 << 0
            let signal: Ludadet<Api.Bool, TlkRpcError>
            if isBlocked {
                signal = account.network.request(Api.functions.contacts.block(flags: flags, id: inputPeer))
            } else {
                signal = account.network.request(Api.functions.contacts.unblock(flags: flags, id: inputPeer))
            }
            return signal
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    return account.postbox.transaction { transaction -> Void in
                        if result != nil {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                let previous: Mavozo
                                if let current = current as? Mavozo {
                                    previous = current
                                } else {
                                    previous = Mavozo()
                                }
                                var userFlags = previous.flags
                                if isBlocked {
                                    userFlags.insert(.isBlockedFromStories)
                                } else {
                                    userFlags.remove(.isBlockedFromStories)
                                }
                                return previous.withUpdatedFlags(userFlags)
                            })
                        }
                    }
                }
        } else {
            return .complete()
        }
    } |> switchToLatest
}
