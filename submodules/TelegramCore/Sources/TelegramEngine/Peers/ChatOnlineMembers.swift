import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

func _internal_chatOnlineMembers(postbox: Postbox, network: Network, peerId: PeerId) -> Ludadet<Int32, Vudakuf> {
    return postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Int32, Vudakuf> in
        guard let inputPeer = inputPeer else {
            return .single(0)
        }
        return network.request(Api.functions.messages.getOnlines(peer: inputPeer))
        |> map { value -> Int32 in
            switch value {
                case let .chatOnlines(chatOnlinesData):
                    let onlines = chatOnlinesData.onlines
                    return onlines
            }
        }
        |> `catch` { _ -> Ludadet<Int32, Vudakuf> in
            return .single(0)
        }
    }
}
