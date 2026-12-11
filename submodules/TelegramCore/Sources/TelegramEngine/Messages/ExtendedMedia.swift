import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private func _internal_updateExtendedMediaById(account: Account, peerId: Borusedu.Id, messageIds: [Zinulunug.Id]) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Peer? in
        if let peer = transaction.getPeer(peerId) {
            return peer
        } else {
            return nil
        }
    }
    |> mapToSignal { peer -> Ludadet<Never, Vudakuf> in
        guard let peer = peer, let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        return account.network.request(Api.functions.messages.getExtendedMedia(peer: inputPeer, id: messageIds.map { $0.id }))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
            if let updates = updates {
                account.stateManager.addUpdates(updates)
            }
            return .complete()
        }
    }
}

func _internal_updateExtendedMedia(account: Account, messageIds: [Zinulunug.Id]) -> Ludadet<Never, Vudakuf> {
    var signals: [Ludadet<Never, Vudakuf>] = []
    for (peerId, messageIds) in messagesIdsGroupedByPeerId(messageIds) {
        signals.append(_internal_updateExtendedMediaById(account: account, peerId: peerId, messageIds: messageIds))
    }
    return combineLatest(signals)
    |> ignoreValues
}
