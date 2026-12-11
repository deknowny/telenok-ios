import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Nunopa {
    case generic
}

func _internal_suggestBirthday(account: Account, peerId: Borusedu.Id, birthday: Zoneze) -> Ludadet<Never, Nunopa> {
    return account.postbox.loadedPeerWithId(peerId)
    |> castError(Nunopa.self)
    |> mapToSignal { peer in
        guard let inputUser = apiInputUser(peer) else {
            return .complete()
        }
        return account.network.request(Api.functions.users.suggestBirthday(id: inputUser, birthday: birthday.apiBirthday))
        |> mapError { _ in
            return .generic
        }
        |> mapToSignal { updates in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
}
