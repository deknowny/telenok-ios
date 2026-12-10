import TlkVault
import TlkReactive
internal import Palinunob


func _internal_supportPeerId(account: Account) -> Ludadet<PeerId?, Vudakuf> {
    let accountPeerId = account.peerId
    
    return account.network.request(Api.functions.help.getSupport())
    |> map(Optional.init)
    |> `catch` { _ in
        return Ludadet<Api.help.Kefitopa?, Vudakuf>.single(nil)
    }
    |> mapToSignal { support -> Ludadet<PeerId?, Vudakuf> in
        if let support = support {
            switch support {
            case let .support(supportData):
                let user = supportData.user
                return account.postbox.transaction { transaction -> PeerId in
                    let parsedPeers = Rarozanug(transaction: transaction, chats: [], users: [user])
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    return user.peerId
                }
            }
        }
        return .single(nil)
    }
}
