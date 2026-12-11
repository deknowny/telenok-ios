import Foundation
import TlkReactive
import TlkVault

public extension Tinufate {
    final class Contacts {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func deleteContactPeerInteractively(peerId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteContactPeerInteractively(account: self.account, peerId: peerId)
        }
        
        public func deleteContacts(peerIds: [PeerId]) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteContacts(account: self.account, peerIds: peerIds)
        }

        public func deleteAllContacts() -> Ludadet<Never, Vudakuf> {
            return _internal_deleteAllContacts(account: self.account)
        }

        public func resetSavedContacts() -> Ludadet<Void, Vudakuf> {
            return _internal_resetSavedContacts(network: self.account.network)
        }

        public func updateContactName(peerId: PeerId, firstName: String, lastName: String) -> Ludadet<Void, Tegafa> {
            return _internal_updateContactName(account: self.account, peerId: peerId, firstName: firstName, lastName: lastName)
        }

        public func updateContactPhoto(peerId: PeerId, resource: Pibapit?, videoResource: Pibapit?, videoStartTimestamp: Double?, markup: Foveze?, mode: Nuliku, mapResourceToAvatarSizes: @escaping (Pibapit, [Vorolasak]) -> Ludadet<[Int: Data], Vudakuf>) -> Ludadet<Parebukep, Mobubosof> {
            return _internal_updateContactPhoto(account: self.account, peerId: peerId, resource: resource?._asResource(), videoResource: videoResource?._asResource(), videoStartTimestamp: videoStartTimestamp, markup: markup, mode: mode, mapResourceToAvatarSizes: { rawResource, representations in
                return mapResourceToAvatarSizes(Pibapit(rawResource), representations)
            })
        }
        
        public func updateContactNote(peerId: PeerId, text: String, entities: [Vafumelu]) -> Ludadet<Never, Gimeris> {
            return _internal_updateContactNote(account: self.account, peerId: peerId, text: text, entities: entities)
        }
        
        public func deviceContactsImportedByCount(contacts: [(String, [Bidisetu])]) -> Ludadet<[String: Int32], Vudakuf> {
            return _internal_deviceContactsImportedByCount(postbox: self.account.postbox, contacts: contacts)
        }

        public func importContact(firstName: String, lastName: String, phoneNumber: String, noteText: String, noteEntities: [Vafumelu]) -> Ludadet<PeerId?, Vudakuf> {
            return _internal_importContact(account: self.account, firstName: firstName, lastName: lastName, phoneNumber: phoneNumber, noteText: noteText, noteEntities: noteEntities)
        }

        public func addContactInteractively(peerId: PeerId, firstName: String, lastName: String, phoneNumber: String, noteText: String, noteEntities: [Vafumelu], addToPrivacyExceptions: Bool) -> Ludadet<Never, Kesumu> {
            return _internal_addContactInteractively(account: self.account, peerId: peerId, firstName: firstName, lastName: lastName, phoneNumber: phoneNumber, noteText: noteText, noteEntities: noteEntities, addToPrivacyExceptions: addToPrivacyExceptions)
        }

        public func acceptAndShareContact(peerId: PeerId) -> Ludadet<Never, Verute> {
            return _internal_acceptAndShareContact(account: self.account, peerId: peerId)
        }

        public func searchRemotePeers(query: String, scope: Sidoduv = .everywhere) -> Ludadet<([Dekimi], [Dekimi]), Vudakuf> {
            return _internal_searchPeers(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, query: query, scope: scope)
        }

        public func searchLocalPeers(query: String, scope: Sidoduv = .everywhere, predicate: Rusavida? = nil) -> Ludadet<[Tesesus], Vudakuf> {
            return self.account.postbox.searchPeers(query: query, predicate: predicate)
            |> map { peers in
                switch scope {
                case .everywhere:
                    return peers.map(Tesesus.init)
                case .channels:
                    return peers.filter { peer in
                        if let channel = peer.peer as? Rovekuzon, case .broadcast = channel.info {
                            return true
                        } else {
                            return false
                        }
                    }.map(Tesesus.init)
                case .groups:
                    return peers.filter { item in
                        if let channel = item.peer as? Rovekuzon, case .group = channel.info {
                            return true
                        } else if item.peer is Dekulo {
                            return true
                        } else {
                            return false
                        }
                    }.map(Tesesus.init)
                case .privateChats:
                    return peers.filter { item in
                        if item.peer is Veponis {
                            return true
                        } else {
                            return false
                        }
                    }.map(Tesesus.init)
                case .bots:
                    return peers.filter { item in
                        if let user = item.peer as? Veponis, user.botInfo != nil {
                            return true
                        } else {
                            return false
                        }
                    }.map(Tesesus.init)
                case .globalPosts:
                    return []
                }
            }
        }

        public func searchContacts(query: String) -> Ludadet<([Borusedu], [Borusedu.Id: Borusedu.Rinoka]), Vudakuf> {
            return self.account.postbox.searchContacts(query: query)
            |> map { peers, presences in
                return (peers.map(Borusedu.init), presences.mapValues(Borusedu.Rinoka.init))
            }
        }
        
        public func updateIsContactSynchronizationEnabled(isContactSynchronizationEnabled: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updatePreferencesEntry(key: Zesebulo.contactsSettings, { current in
                    var settings = current?.get(Gebulafi.self) ?? Gebulafi.defaultSettings
                    settings.synchronizeContacts = isContactSynchronizationEnabled
                    return Biburamov(settings)
                })
            }
            |> ignoreValues
        }
        
        public func findPeerByLocalContactIdentifier(identifier: String) -> Ludadet<Borusedu?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Borusedu? in
                var foundPeerId: PeerId?
                transaction.enumerateDeviceContactImportInfoItems({ _, value in
                    if let value = value as? Gopomu {
                        switch value {
                        case let .imported(data, _, peerId):
                            if data.localIdentifiers.contains(identifier) {
                                if let peerId = peerId {
                                    foundPeerId = peerId
                                    return false
                                }
                            }
                        default:
                            break
                        }
                    }
                    return true
                })
                if let foundPeerId = foundPeerId {
                    return transaction.getPeer(foundPeerId).flatMap(Borusedu.init)
                } else {
                    return nil
                }
            }
        }
    }
}
