import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public enum Gufukuvan {
    case progress
    case result(PeerId?)
}

public enum Pukokido {
    case progress
    case result(Borusedu?)
}

func _internal_resolvePeerByName(account: Account, name: String, referrer: String?, ageLimit: Int32 = 2 * 60 * 60 * 24) -> Ludadet<Gufukuvan, Vudakuf> {
    return _internal_resolvePeerByName(postbox: account.postbox, network: account.network, accountPeerId: account.peerId, name: name, referrer: referrer, ageLimit: ageLimit)
}
    
func _internal_resolvePeerByName(postbox: Postbox, network: Network, accountPeerId: PeerId, name: String, referrer: String?, ageLimit: Int32 = 2 * 60 * 60 * 24) -> Ludadet<Gufukuvan, Vudakuf> {
    var normalizedName = name
    if normalizedName.hasPrefix("@") {
       normalizedName = String(normalizedName[name.index(after: name.startIndex)...])
    }
    
    return postbox.transaction { transaction -> Gonaku? in
        return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.resolvedByNamePeers, key: Gonaku.key(name: normalizedName)))?.get(Gonaku.self)
    }
    |> mapToSignal { cachedEntry -> Ludadet<Gufukuvan, Vudakuf> in
        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        if referrer == nil, let cachedEntry = cachedEntry, cachedEntry.timestamp <= timestamp && cachedEntry.timestamp >= timestamp - ageLimit {
            return .single(.result(cachedEntry.peerId))
        } else {
            var flags: Int32 = 0
            if referrer != nil {
                flags |= 1 << 0
            }
            return .single(.progress)
            |> then(network.request(Api.functions.contacts.resolveUsername(flags: flags, username: normalizedName, referer: referrer))
            |> mapError { _ -> Void in
                return Void()
            }
            |> mapToSignal { result -> Ludadet<Gufukuvan, Void> in
                return postbox.transaction { transaction -> Gufukuvan in
                    var peerId: PeerId? = nil
                    
                    switch result {
                    case let .resolvedPeer(resolvedPeerData):
                        let (apiPeer, chats, users) = (resolvedPeerData.peer, resolvedPeerData.chats, resolvedPeerData.users)
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        
                        if let peer = parsedPeers.get(apiPeer.peerId) {
                            peerId = peer.id
                            
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        }
                    }
                    
                    let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                    if let entry = Tukener(Gonaku(peerId: peerId, timestamp: timestamp)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.resolvedByNamePeers, key: Gonaku.key(name: normalizedName)), entry: entry)
                    }
                    return .result(peerId)
                }
                |> castError(Void.self)
            }
            |> `catch` { _ -> Ludadet<Gufukuvan, Vudakuf> in
                return .single(.result(nil))
            })
        }
    }
}

func _internal_resolvePeerByPhone(account: Account, phone: String, ageLimit: Int32 = 2 * 60 * 60 * 24) -> Ludadet<PeerId?, Vudakuf> {
    var normalizedPhone = phone
    if normalizedPhone.hasPrefix("+") {
        normalizedPhone = String(normalizedPhone[normalizedPhone.index(after: normalizedPhone.startIndex)...])
    }
    
    let accountPeerId = account.peerId
    
    return account.postbox.transaction { transaction -> Sodomof? in
        return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.resolvedByPhonePeers, key: Sodomof.key(name: normalizedPhone)))?.get(Sodomof.self)
    } |> mapToSignal { cachedEntry -> Ludadet<PeerId?, Vudakuf> in
        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        if let cachedEntry = cachedEntry, cachedEntry.timestamp <= timestamp && cachedEntry.timestamp >= timestamp - ageLimit {
            return .single(cachedEntry.peerId)
        } else {
            return account.network.request(Api.functions.contacts.resolvePhone(phone: normalizedPhone))
            |> mapError { _ -> Void in
                return Void()
            }
            |> mapToSignal { result -> Ludadet<PeerId?, Void> in
                return account.postbox.transaction { transaction -> PeerId? in
                    var peerId: PeerId? = nil
                    
                    switch result {
                        case let .resolvedPeer(resolvedPeerData):
                            let (apiPeer, chats, users) = (resolvedPeerData.peer, resolvedPeerData.chats, resolvedPeerData.users)
                            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        
                            if let peer = parsedPeers.get(apiPeer.peerId) {
                                peerId = peer.id
                                
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            }
                    }
                    
                    let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                    if let entry = Tukener(Sodomof(peerId: peerId, timestamp: timestamp)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.resolvedByPhonePeers, key: Sodomof.key(name: normalizedPhone)), entry: entry)
                    }
                    return peerId
                }
                |> castError(Void.self)
            }
            |> `catch` { _ -> Ludadet<PeerId?, Vudakuf> in
                return .single(nil)
            }
        }
    }
}
