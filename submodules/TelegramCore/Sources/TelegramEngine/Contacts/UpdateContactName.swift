import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Tegafa {
    case generic
}

func _internal_updateContactName(account: Account, peerId: PeerId, firstName: String, lastName: String) -> Ludadet<Void, Tegafa> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Tegafa> in
        if let peer = transaction.getPeer(peerId) as? Veponis, let inputUser = apiInputUser(peer) {
            return account.network.request(Api.functions.contacts.addContact(flags: 0, id: inputUser, firstName: firstName, lastName: lastName, phone: "", note: nil))
            |> mapError { _ -> Tegafa in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Tegafa> in
                account.stateManager.addUpdates(result)
                return .complete()
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Tegafa in }
    |> switchToLatest
}

public enum Gimeris {
    case generic
}

func _internal_updateContactNote(account: Account, peerId: PeerId, text: String, entities: [Vafumelu]) -> Ludadet<Never, Gimeris> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Gimeris> in
        if let peer = transaction.getPeer(peerId) as? Veponis, let inputUser = apiInputUser(peer) {
            return account.network.request(Api.functions.contacts.updateContactNote(id: inputUser, note: .textWithEntities(.init(text: text, entities: apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())))))
            |> mapError { _ -> Gimeris in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Gimeris> in
                return account.postbox.transaction { transaction in
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { peerId, cachedData in
                        let cachedData = cachedData as? Mavozo ?? Mavozo()
                        return cachedData.withUpdatedNote(!text.isEmpty ? Mavozo.Demakapaf(text: text, entities: entities) : nil)
                    })
                }
                |> castError(Gimeris.self)
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Gimeris in }
    |> switchToLatest
    |> ignoreValues
}
