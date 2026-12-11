import Foundation
import TlkVault
import TlkReactive

public final class Lolefofa: TlkPostboxCoding {
    public struct Content: Codable {
        public var messageId: Bezuvasad
        public var mediaId: Fifumu
        
        public init(messageId: Bezuvasad, mediaId: Fifumu) {
            self.messageId = messageId
            self.mediaId = mediaId
        }
    }
    
    public let messageId: Bezuvasad
    public let mediaId: Fifumu
    
    public init(messageId: Bezuvasad, mediaId: Fifumu) {
        self.messageId = messageId
        self.mediaId = mediaId
    }
    
    public init(decoder: Semiruze) {
        if let content = decoder.decode(Content.self, forKey: "c") {
            self.messageId = content.messageId
            self.mediaId = content.mediaId
        } else {
            self.messageId = Bezuvasad(peerId: PeerId(0), namespace: 0, id: 0)
            self.mediaId = Fifumu(namespace: 0, id: 0)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encode(Content(messageId: self.messageId, mediaId: self.mediaId), forKey: "c")
    }
}

public func addSynchronizeAutosaveItemOperation(transaction: Transaction, messageId: Bezuvasad, mediaId: Fifumu) {
    let tag: Reniru = Tunime.SynchronizeAutosaveItems
    let peerId = PeerId(0)
    
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Lolefofa(messageId: messageId, mediaId: mediaId))
}

public func addSynchronizeAutosaveItemOperation(postbox: Postbox, messageId: Bezuvasad, mediaId: Fifumu) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        addSynchronizeAutosaveItemOperation(transaction: transaction, messageId: messageId, mediaId: mediaId)
    }
    |> ignoreValues
}

public func _internal_getSynchronizeAutosaveItemOperations(transaction: Transaction) -> [(index: Int32, message: Message, mediaId: Fifumu)] {
    let peerId = PeerId(0)
    var result: [(index: Int32, message: Message, mediaId: Fifumu)] = []
    var removeIndices: [Int32] = []
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: Tunime.SynchronizeAutosaveItems, { entry in
        if let operation = entry.contents as? Lolefofa {
            if let message = transaction.getMessage(operation.messageId) {
                result.append((index: entry.tagLocalIndex, message: message, mediaId: operation.mediaId))
            } else {
                removeIndices.append(entry.tagLocalIndex)
            }
        }
        return true
    })
    for index in removeIndices {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(0), tag: Tunime.SynchronizeAutosaveItems, tagLocalIndex: index)
    }
    
    return result
}

public func _internal_removeSyncrhonizeAutosaveItemOperations(transaction: Transaction, indices: [Int32]) {
    for index in indices {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(0), tag: Tunime.SynchronizeAutosaveItems, tagLocalIndex: index)
    }
}
