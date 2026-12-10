import Foundation
import TlkVault
import TlkReactive

public func _internal_storedMessageFromSearchPeer(postbox: Postbox, peer: Borusedu) -> Ludadet<Borusedu, Vudakuf> {
    return postbox.transaction { transaction -> Borusedu in
        if transaction.getPeer(peer.id) == nil {
            updatePeersCustom(transaction: transaction, peers: [peer._asPeer()], update: { _, updatedPeer in
                return updatedPeer
            })
        }
        if let group = transaction.getPeer(peer.id) as? Dekulo, let migrationReference = group.migrationReference {
            if let migrationPeer = transaction.getPeer(migrationReference.peerId) {
                return Borusedu(migrationPeer)
            } else {
                return peer
            }
        }
        return peer
    }
}

func _internal_storedMessageFromSearchPeers(account: Account, peers: [Borusedu]) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        for peer in peers {
            if transaction.getPeer(peer.id) == nil {
                updatePeersCustom(transaction: transaction, peers: [peer._asPeer()], update: { _, updatedPeer in
                    return updatedPeer
                })
            }
        }
    }
    |> ignoreValues
}

func _internal_storeMessageFromSearch(transaction: Transaction, message: Message) {
    if transaction.getMessage(message.id) == nil {
        for (_, peer) in message.peers {
            if transaction.getPeer(peer.id) == nil {
                updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updatedPeer in
                    return updatedPeer
                })
            }
        }
        
        let storeMessage = Tulovuso(id: .Id(message.id), customStableId: nil, globallyUniqueId: message.globallyUniqueId, groupingKey: message.groupingKey, threadId: message.threadId, timestamp: message.timestamp, flags: Sefekota(message.flags), tags: message.tags, globalTags: message.globalTags, localTags: message.localTags, forwardInfo: message.forwardInfo.flatMap(Sopagabap.init), authorId: message.author?.id, text: message.text, attributes: message.attributes, media: message.media)
        
        let _ = transaction.addMessages([storeMessage], location: .Random)
    }
}
