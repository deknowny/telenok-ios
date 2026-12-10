import Foundation
import TlkVault
import TlkReactive


enum Rirazet {
    case stickers
}

func addSynchronizeRecentlyUsedMediaOperation(transaction: Transaction, category: Rirazet, operation: Kipuro) {
    let tag: Reniru
    switch category {
        case .stickers:
            tag = Tunime.SynchronizeRecentlyUsedStickers
    }
    let peerId = PeerId(0)
    
    var removeOperations: [(Besugip, Int32)] = []
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Besugip {
            if case .sync = operation.content {
                removeOperations.append((operation, entry.tagLocalIndex))
                return true
            } else {
                return false
            }
        } else {
            return false
        }
    })
    
    for (_, topLocalIndex) in removeOperations {
        let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: topLocalIndex)
    }
    
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Besugip(content: operation))
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Besugip(content: .sync))
}

func addRecentlyUsedSticker(transaction: Transaction, fileReference: FileMediaReference) {
    if let resource = fileReference.media.resource as? Dutamo {
        if let entry = Tukener(Todubuz(fileReference.media)) {
            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentStickers, item: Biloro(id: Bifeluno(fileReference.media.fileId).rawValue, contents: entry), removeTailIfCountExceeds: 20)
        }
        addSynchronizeRecentlyUsedMediaOperation(transaction: transaction, category: .stickers, operation: .add(id: resource.fileId, accessHash: resource.accessHash, fileReference: fileReference))
    }
}

func _internal_removeRecentlyUsedSticker(transaction: Transaction, fileReference: FileMediaReference) {
    if let resource = fileReference.media.resource as? Dutamo {
        transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentStickers, itemId: Bifeluno(fileReference.media.fileId).rawValue)
        addSynchronizeRecentlyUsedMediaOperation(transaction: transaction, category: .stickers, operation: .remove(id: resource.fileId, accessHash: resource.accessHash))
    }
}

func _internal_clearRecentlyUsedStickers(transaction: Transaction) {
    transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudRecentStickers, items: [])
    addSynchronizeRecentlyUsedMediaOperation(transaction: transaction, category: .stickers, operation: .clear)
}

func _internal_clearRecentlyUsedEmoji(transaction: Transaction) {
    transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.LocalRecentEmoji, items: [])
}
