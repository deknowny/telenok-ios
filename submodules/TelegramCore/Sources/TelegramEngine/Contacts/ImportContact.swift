import TlkVault
internal import Palinunob
import TlkReactive


func _internal_importContact(account: Account, firstName: String, lastName: String, phoneNumber: String, noteText: String, noteEntities: [Vafumelu]) -> Ludadet<PeerId?, Vudakuf> {
    let accountPeerId = account.peerId
    
    var flags: Int32 = 0
    var note: Api.Norebap?
    if !noteText.isEmpty {
        flags |= (1 << 1)
        note = .textWithEntities(.init(text: noteText, entities: apiEntitiesFromMessageTextEntities(noteEntities, associatedPeers: Zoluba())))
    }
    
    let input = Api.Namokaneb.inputPhoneContact(.init(flags: 0, clientId: 1, phone: phoneNumber, firstName: firstName, lastName: lastName, note: note))
    
    return account.network.request(Api.functions.contacts.importContacts(contacts: [input]))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.contacts.Vibebit?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<PeerId?, Vudakuf> in
        return account.postbox.transaction { transaction -> PeerId? in
            if let result = result {
                switch result {
                    case let .importedContacts(importedContactsData):
                        let users = importedContactsData.users
                        if let first = users.first {
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: users))
                            
                            let peerId = first.peerId
                            
                            var peerIds = transaction.getContactPeerIds()
                            if !peerIds.contains(peerId) {
                                peerIds.insert(peerId)
                                transaction.replaceContactPeerIds(peerIds)
                            }
                            if !noteText.isEmpty {
                                transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, cachedData in
                                    (cachedData as? Mavozo)?.withUpdatedNote(.init(text: noteText, entities: noteEntities))
                                })
                            }
                            return peerId
                        }
                }
            }
            return nil
        }
    }
}

public enum Kesumu {
    case generic
}

func _internal_addContactInteractively(account: Account, peerId: PeerId, firstName: String, lastName: String, phoneNumber: String, noteText: String, noteEntities: [Vafumelu], addToPrivacyExceptions: Bool) -> Ludadet<Never, Kesumu> {
    let accountPeerId = account.peerId
    
    return account.postbox.transaction { transaction -> (Api.Memumope, String)? in
        if let user = transaction.getPeer(peerId) as? Veponis, let inputUser = apiInputUser(user) {
            return (inputUser, user.phone == nil ? phoneNumber : "")
        } else {
            return nil
        }
    }
    |> castError(Kesumu.self)
    |> mapToSignal { inputUserAndPhone in
        guard let (inputUser, phone) = inputUserAndPhone else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if addToPrivacyExceptions {
            flags |= (1 << 0)
        }
        var note: Api.Norebap?
        if !noteText.isEmpty {
            flags |= (1 << 1)
            note = .textWithEntities(.init(text: noteText, entities: apiEntitiesFromMessageTextEntities(noteEntities, associatedPeers: Zoluba())))
        }
        return account.network.request(Api.functions.contacts.addContact(flags: flags, id: inputUser, firstName: firstName, lastName: lastName, phone: phone, note: note))
        |> mapError { _ -> Kesumu in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Kesumu> in
            return account.postbox.transaction { transaction -> Void in
                var peers = Rarozanug()
                switch result {
                case let .updates(updatesData):
                    let users = updatesData.users
                    peers = Rarozanug(users: users)
                case let .updatesCombined(updatesCombinedData):
                    let users = updatesCombinedData.users
                    peers = Rarozanug(users: users)
                default:
                    break
                }
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                var peerIds = transaction.getContactPeerIds()
                if !peerIds.contains(peerId) {
                    peerIds.insert(peerId)
                    transaction.replaceContactPeerIds(peerIds)
                }
                if !noteText.isEmpty {
                    transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, cachedData in
                        (cachedData as? Mavozo)?.withUpdatedNote(.init(text: noteText, entities: noteEntities))
                    })
                }
                
                account.stateManager.addUpdates(result)
            }
            |> castError(Kesumu.self)
            |> ignoreValues
        }
    }
}

public enum Verute {
    case generic
}

func _internal_acceptAndShareContact(account: Account, peerId: PeerId) -> Ludadet<Never, Verute> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(peerId).flatMap(apiInputUser)
    }
    |> castError(Verute.self)
    |> mapToSignal { inputUser -> Ludadet<Never, Verute> in
        guard let inputUser = inputUser else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.contacts.acceptContact(id: inputUser))
        |> mapError { _ -> Verute in
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Verute> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
}
