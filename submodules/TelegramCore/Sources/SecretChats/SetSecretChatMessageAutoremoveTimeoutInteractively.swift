import Foundation
import TlkVault
import TlkReactive

func _internal_setSecretChatMessageAutoremoveTimeoutInteractively(account: Account, peerId: PeerId, timeout: Int32?) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        _internal_setSecretChatMessageAutoremoveTimeoutInteractively(transaction: transaction, account: account, peerId: peerId, timeout: timeout)
    }
}

func _internal_setSecretChatMessageAutoremoveTimeoutInteractively(transaction: Transaction, account: Account, peerId: PeerId, timeout: Int32?) {
    if let peer = transaction.getPeer(peerId) as? Nodafupit, let state = transaction.getPeerChatState(peerId) as? Suzonu {
        if state.messageAutoremoveTimeout != timeout {
            let updatedPeer = peer.withUpdatedMessageAutoremoveTimeout(timeout)
            let updatedState = state.withUpdatedMessageAutoremoveTimeout(timeout)
            if !updatedPeer.isEqual(peer) {
                updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { $1 })
            }
            if updatedState != state {
                transaction.setPeerChatState(peerId, state: updatedState)
            }
            
            let _ = enqueueMessages(transaction: transaction, account: account, peerId: peerId, messages: [(true, .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: Vavilozu(action: Bobula.messageAutoremoveTimeoutUpdated(period: timeout == nil ? 0 : timeout!, autoSettingSource: nil))), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: []))])
        }
    }
}

func _internal_addSecretChatMessageScreenshot(account: Account, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        if let _ = transaction.getPeer(peerId) as? Nodafupit, let state = transaction.getPeerChatState(peerId) as? Suzonu {
            switch state.embeddedState {
            case .handshake, .terminated:
                return
            default:
                break
            }
            let _ = enqueueMessages(transaction: transaction, account: account, peerId: peerId, messages: [(true, .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: Vavilozu(action: Bobula.historyScreenshot)), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: []))])
        }
    }
}
