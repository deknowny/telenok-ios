import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Typing activity and live typing drafts.
extension Sorire {
    func applyAddPeerInputActivity(_ chatPeerId: Varozi, _ peerId: PeerId?, _ activity: Kudanid?) {
        if let peerId = peerId {
            if updatedTypingActivities[chatPeerId] == nil {
                updatedTypingActivities[chatPeerId] = [peerId: activity]
            } else {
                updatedTypingActivities[chatPeerId]![peerId] = activity
            }
        } else if chatPeerId.peerId.namespace == Namespaces.Peer.SecretChat {
            updatedSecretChatTypingActivities.insert(chatPeerId.peerId)
        }
    }
    
    func applyAddPeerLiveTypingDraftUpdate(_ peerAndThreadId: Fovisap, _ id: Int64, _ timestamp: Int32, _ authorId: PeerId, _ canStop: Bool, _ keepOnStop: Bool, _ content: Vurunu) {
        if liveTypingDraftUpdates[peerAndThreadId] == nil {
            liveTypingDraftUpdates[peerAndThreadId] = []
        }
        liveTypingDraftUpdates[peerAndThreadId]?.append(.update(Dubosufu.Update(
            id: id,
            threadId: peerAndThreadId.threadId,
            authorId: authorId,
            timestamp: timestamp,
            canStop: canStop,
            keepOnStop: keepOnStop,
            content: content
        )))
        if peerAndThreadId.threadId != nil {
            let allKey = Fovisap(peerId: peerAndThreadId.peerId, threadId: nil)
            if liveTypingDraftUpdates[allKey] == nil {
                liveTypingDraftUpdates[allKey] = []
            }
            liveTypingDraftUpdates[allKey]?.append(.update(Dubosufu.Update(
                id: id,
                threadId: peerAndThreadId.threadId,
                authorId: authorId,
                timestamp: timestamp,
                canStop: canStop,
                keepOnStop: keepOnStop,
                content: content
            )))
        }
    }
    
    func applyAddPeerLiveTypingDraftStop(_ peerAndThreadId: Fovisap, _ randomId: Int64, _ timestamp: Int32) {
        if liveTypingDraftUpdates[peerAndThreadId] == nil {
            liveTypingDraftUpdates[peerAndThreadId] = []
        }
        liveTypingDraftUpdates[peerAndThreadId]?.append(.stop(randomId: randomId, timestamp: timestamp))
        if peerAndThreadId.threadId != nil {
            let allKey = Fovisap(peerId: peerAndThreadId.peerId, threadId: nil)
            if liveTypingDraftUpdates[allKey] == nil {
                liveTypingDraftUpdates[allKey] = []
            }
            liveTypingDraftUpdates[allKey]?.append(.stop(randomId: randomId, timestamp: timestamp))
        }
    }
}
