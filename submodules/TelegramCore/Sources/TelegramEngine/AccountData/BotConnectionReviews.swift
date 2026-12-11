import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func _internal_confirmBotConnectionReview(account: Account, botId: PeerId) -> Ludadet<Never, Vudakuf> {
    return account.network.request(Api.functions.account.getConnectedBots())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.account.Sogaber?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result else {
            return .complete()
        }
        
        return account.postbox.transaction { transaction -> Api.Memumope? in
            switch result {
            case let .connectedBots(connectedBotsData):
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: connectedBotsData.users))
            }
            return transaction.getPeer(botId).flatMap(apiInputUser)
        }
        |> mapToSignal { inputUser -> Ludadet<Never, Vudakuf> in
            guard let inputUser else {
                return .complete()
            }
            return account.network.request(Api.functions.account.confirmBotConnection(botId: inputUser))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
        }
    }
}
