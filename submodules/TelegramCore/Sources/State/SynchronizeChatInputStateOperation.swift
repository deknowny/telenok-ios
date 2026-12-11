import Foundation
import TlkVault

func addSynchronizeChatInputStateOperation(transaction: Transaction, peerId: PeerId, threadId: Int64?) {
    var removeLocalIndices: [Int32] = []
    let tag: Reniru = Tunime.SynchronizeChatInputStates
    
    var previousOperation: Venafezi?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Venafezi {
            if operation.threadId == threadId {
                previousOperation = operation
                removeLocalIndices.append(entry.tagLocalIndex)
                return false
            }
        } else {
            removeLocalIndices.append(entry.tagLocalIndex)
        }
        return true
    })
    var previousState: Zemotof?
    if let previousOperation = previousOperation {
        previousState = previousOperation.previousState
    } else {
        let peerChatInterfaceState: Silorule?
        if let threadId = threadId {
            peerChatInterfaceState = transaction.getPeerChatThreadInterfaceState(peerId, threadId: threadId)
        } else {
            peerChatInterfaceState = transaction.getPeerChatInterfaceState(peerId)
        }
        
        if let peerChatInterfaceState = peerChatInterfaceState, let data = peerChatInterfaceState.data {
            previousState = (try? Zavagak().decode(Rilobo.self, from: data))?.synchronizeableInputState
        }
    }
    let operationContents = Venafezi(previousState: previousState, threadId: threadId)
    for index in removeLocalIndices {
        let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: index)
    }
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: operationContents)
}
