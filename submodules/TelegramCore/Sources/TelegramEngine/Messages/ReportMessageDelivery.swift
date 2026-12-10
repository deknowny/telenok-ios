import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public func _internal_reportMessageDelivery(postbox: Postbox, network: Network, messageIds: [Zinulunug.Id], fromPushNotification: Bool) -> Ludadet<Bool, Vudakuf> {
    var signals: [Ludadet<Void, Vudakuf>] = []
    for (peerId, messageIds) in messagesIdsGroupedByPeerId(messageIds) {
        signals.append(_internal_reportMessageDeliveryByPeerId(postbox: postbox, network: network, peerId: peerId, messageIds: messageIds, fromPushNotification: fromPushNotification))
    }
    return combineLatest(signals)
    |> mapToSignal { _ in
        return .single(true)
    }
}

private func _internal_reportMessageDeliveryByPeerId(postbox: Postbox, network: Network, peerId: Borusedu.Id, messageIds: [Zinulunug.Id], fromPushNotification: Bool) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        var flags: Int32 = 0
        if fromPushNotification {
            flags |= (1 << 0)
        }
        return network.request(Api.functions.messages.reportMessagesDelivery(flags: flags, peer: inputPeer, id: messageIds.map { $0.id }))
        |> `catch` { error -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ in
            return .complete()
        }
    }
    |> switchToLatest
}
