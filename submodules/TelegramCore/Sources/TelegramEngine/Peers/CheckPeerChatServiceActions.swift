import Foundation
import TlkVault
import TlkReactive


func _internal_checkPeerChatServiceActions(postbox: Postbox, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.applyMarkUnread(peerId: peerId, namespace: Namespaces.Message.SecretIncoming, value: false, interactive: true)
        
        if peerId.namespace == Namespaces.Peer.SecretChat {
            if let state = transaction.getPeerChatState(peerId) as? Suzonu {
                let updatedState = secretChatCheckLayerNegotiationIfNeeded(transaction: transaction, peerId: peerId, state: state)
                if state != updatedState {
                    transaction.setPeerChatState(peerId, state: updatedState)
                }
            }
        }
    }
}
