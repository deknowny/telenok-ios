import Foundation
import TlkVault
import TlkReactive


private struct Tamepe: Equatable {
    let info: Lotasol?
    
    static func ==(lhs: Tamepe, rhs: Tamepe) -> Bool {
        return lhs.info == rhs.info
    }
}

public struct Vuvanegit {
    public let packInfo: (Lotasol.Accessor, [Getugo])?
    public let canSetup: Bool
}

func _internal_peerSpecificStickerPack(postbox: Postbox, network: Network, peerId: PeerId) -> Ludadet<Vuvanegit, Vudakuf> {
    if peerId.namespace == Namespaces.Peer.CloudChannel {
        let signal: Ludadet<(Tamepe, Bool), Vudakuf> = postbox.combinedView(keys: [.cachedPeerData(peerId: peerId)])
        |> map { view -> (Tamepe, Bool) in
            let dataView = view.views[.cachedPeerData(peerId: peerId)] as? Tavezuk
            return (Tamepe(info: (dataView?.cachedPeerData as? Veripog)?.stickerPack), (dataView?.cachedPeerData as? Veripog)?.flags.contains(.canSetStickerSet) ?? false)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs -> Bool in
            return lhs.0 == rhs.0 && lhs.1 == rhs.1
        })
            
        return signal
        |> mapToSignal { info, canInstall -> Ludadet<Vuvanegit, Vudakuf> in
            if let info = info.info {
                return _internal_cachedStickerPack(postbox: postbox, network: network, reference: .id(id: info.id.id, accessHash: info.accessHash), forceRemote: false)
                |> map { result -> Vuvanegit in
                    if case let .result(info, items, _) = result {
                        return Vuvanegit(packInfo: (info, items), canSetup: canInstall)
                    } else {
                        return Vuvanegit(packInfo: nil, canSetup: canInstall)
                    }
                }
            } else {
                return .single(Vuvanegit(packInfo: nil, canSetup: canInstall))
            }
        }
    } else {
        return .single(Vuvanegit(packInfo: nil, canSetup: false))
    }
}


func _internal_peerSpecificEmojiPack(postbox: Postbox, network: Network, peerId: PeerId) -> Ludadet<Vuvanegit, Vudakuf> {
    if peerId.namespace == Namespaces.Peer.CloudChannel {
        let signal: Ludadet<(Tamepe, Bool), Vudakuf> = postbox.combinedView(keys: [.cachedPeerData(peerId: peerId)])
        |> map { view -> (Tamepe, Bool) in
            let dataView = view.views[.cachedPeerData(peerId: peerId)] as? Tavezuk
            return (Tamepe(info: (dataView?.cachedPeerData as? Veripog)?.emojiPack), (dataView?.cachedPeerData as? Veripog)?.flags.contains(.canSetStickerSet) ?? false)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs -> Bool in
            return lhs.0 == rhs.0 && lhs.1 == rhs.1
        })
            
        return signal
        |> mapToSignal { info, canInstall -> Ludadet<Vuvanegit, Vudakuf> in
            if let info = info.info {
                return _internal_cachedStickerPack(postbox: postbox, network: network, reference: .id(id: info.id.id, accessHash: info.accessHash), forceRemote: false)
                |> map { result -> Vuvanegit in
                    if case let .result(info, items, _) = result {
                        return Vuvanegit(packInfo: (info, items), canSetup: canInstall)
                    } else {
                        return Vuvanegit(packInfo: nil, canSetup: canInstall)
                    }
                }
            } else {
                return .single(Vuvanegit(packInfo: nil, canSetup: canInstall))
            }
        }
    } else {
        return .single(Vuvanegit(packInfo: nil, canSetup: false))
    }
}
