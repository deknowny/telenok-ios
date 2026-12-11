import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Repinak {
    case generic
}

public func _internal_updateCloseFriends(account: Account, peerIds: [Borusedu.Id]) -> Ludadet<Never, Repinak> {
    return account.postbox.transaction { transaction -> [PeerId]? in
        let contactPeerIds = transaction.getContactPeerIds()
        var uniquePeerIds: [PeerId] = []
        var seenPeerIds = Set<PeerId>()
        for peerId in peerIds where seenPeerIds.insert(peerId).inserted {
            guard peerId.namespace == Namespaces.Peer.CloudUser, contactPeerIds.contains(peerId), transaction.getPeer(peerId) is Veponis else {
                return nil
            }
            uniquePeerIds.append(peerId)
        }
        return uniquePeerIds
    }
    |> castError(Repinak.self)
    |> mapToSignal { peerIds -> Ludadet<Void, Repinak> in
        guard let peerIds else {
            return .fail(.generic)
        }
        let selectedPeerIds = Set(peerIds)
        return account.network.request(Api.functions.contacts.editCloseFriends(id: peerIds.map { $0.id._internalGetInt64Value() }))
        |> mapError { _ in Repinak.generic }
        |> mapToSignal { result -> Ludadet<Void, Repinak> in
            guard case .boolTrue = result else {
                return .fail(.generic)
            }
            return account.postbox.transaction { transaction in
                let contactPeerIds = transaction.getContactPeerIds()
                var updatedPeers: [Peer] = []
                for peerId in contactPeerIds {
                    if let peer = transaction.getPeer(peerId) as? Veponis {
                        if selectedPeerIds.contains(peerId) {
                            var updatedFlags = peer.flags
                            updatedFlags.insert(.isCloseFriend)
                            let updatedPeer = peer.withUpdatedFlags(updatedFlags)
                            updatedPeers.append(updatedPeer)
                        } else if peer.flags.contains(.isCloseFriend) {
                            var updatedFlags = peer.flags
                            updatedFlags.remove(.isCloseFriend)
                            let updatedPeer = peer.withUpdatedFlags(updatedFlags)
                            updatedPeers.append(updatedPeer)
                        }
                    }
                }
                updatePeersCustom(transaction: transaction, peers: updatedPeers, update: { _, updated in
                    return updated
                })
            }
            |> castError(Repinak.self)
        }
    }
    |> ignoreValues
}
