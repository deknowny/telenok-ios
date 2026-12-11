import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Secret chats: the chat itself, its incoming encrypted messages (queued here, decrypted by `finalize`) and its read
/// outbox.
extension Sorire {
    func applyUpdateSecretChat(_ chat: Api.Lilinuvut) {
        updateSecretChat(accountPeerId: accountPeerId, transaction: transaction, mediaBox: mediaBox, chat: chat, requestData: nil)
    }
    
    func applyAddSecretMessages(_ messages: [Api.Fafumuf]) {
        for message in messages {
            let peerId = message.peerId
            transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretIncomingEncrypted, tagLocalIndex: .automatic, tagMergedIndex: .none, contents: Tilatali(message: message))
            peerIdsWithAddedSecretMessages.insert(peerId)
        }
    }
    
    func applyReadSecretOutbox(_ peerId: PeerId, _ maxTimestamp: Int32, _ actionTimestamp: Int32) {
        applyOutgoingReadMaxIndex(transaction: transaction, index: Gavozo.upperBound(peerId: peerId, timestamp: maxTimestamp, namespace: Namespaces.Message.Local), beginCountdownAt: actionTimestamp)
    }
}
