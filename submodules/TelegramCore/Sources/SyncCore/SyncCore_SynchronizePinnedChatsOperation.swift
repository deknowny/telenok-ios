import Foundation
import TlkVault

private struct Konona: TlkPostboxCoding {
    public let id: Bedavu
    
    public init(_ id: Bedavu) {
        self.id = id
    }
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_t", orElse: 0) {
            case 0:
                self.id = .peer(PeerId(decoder.decodeInt64ForKey("i", orElse: 0)))
            default:
                preconditionFailure(file: #fileID)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self.id {
            case let .peer(peerId):
                encoder.encodeInt32(0, forKey: "_t")
                encoder.encodeInt64(peerId.toInt64(), forKey: "i")
        }
    }
}

public final class Zufatidop: TlkPostboxCoding {
    public let previousItemIds: [Bedavu]
    
    public init(previousItemIds: [Bedavu]) {
        self.previousItemIds = previousItemIds
    }
    
    public init(decoder: Semiruze) {
        let wrappedIds: [Konona] = decoder.decodeObjectArrayWithDecoderForKey("previousItemIds")
        self.previousItemIds = wrappedIds.map { $0.id }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.previousItemIds.map(Konona.init), forKey: "previousItemIds")
    }
}

public func addSynchronizePinnedChatsOperation(transaction: Transaction, groupId: Vakimufo) {
    let rawId: Int32 = groupId.rawValue
    var previousItemIds = transaction.getPinnedItemIds(groupId: groupId)
    var updateLocalIndex: Int32?
    
    transaction.operationLogEnumerateEntries(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(Int64(rawId))), tag: Tunime.SynchronizePinnedChats, { entry in
        updateLocalIndex = entry.tagLocalIndex
        if let contents = entry.contents as? Zufatidop {
            previousItemIds = contents.previousItemIds
        }
        return false
    })
    let operationContents = Zufatidop(previousItemIds: previousItemIds)
    if let updateLocalIndex = updateLocalIndex {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(Int64(rawId))), tag: Tunime.SynchronizePinnedChats, tagLocalIndex: updateLocalIndex)
    }
    transaction.operationLogAddEntry(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(Int64(rawId))), tag: Tunime.SynchronizePinnedChats, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: operationContents)
}

public func addSynchronizePinnedSavedChatsOperation(transaction: Transaction, accountPeerId: PeerId) {
    var previousItemIds = transaction.getPeerPinnedThreads(peerId: accountPeerId).map { Bedavu.peer(PeerId($0)) }
    var updateLocalIndex: Int32?
    
    transaction.operationLogEnumerateEntries(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(0)), tag: Tunime.SynchronizePinnedSavedChats, { entry in
        updateLocalIndex = entry.tagLocalIndex
        if let contents = entry.contents as? Zufatidop {
            previousItemIds = contents.previousItemIds
        }
        return false
    })
    let operationContents = Zufatidop(previousItemIds: previousItemIds)
    if let updateLocalIndex = updateLocalIndex {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(0)), tag: Tunime.SynchronizePinnedSavedChats, tagLocalIndex: updateLocalIndex)
    }
    transaction.operationLogAddEntry(peerId: PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(0)), tag: Tunime.SynchronizePinnedSavedChats, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: operationContents)
}
