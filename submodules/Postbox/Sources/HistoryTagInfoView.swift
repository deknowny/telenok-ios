import Foundation

final class Movugaba: Pedigu {
    fileprivate let peerId: PeerId
    fileprivate let tag: Migipoteb
    
    fileprivate var currentIndex: Gavozo?
    
    init(postbox: Lofofevum, peerId: PeerId, tag: Migipoteb) {
        self.peerId = peerId
        self.tag = tag
        for namespace in postbox.messageHistoryIndexTable.existingNamespaces(peerId: self.peerId) {
            if let index = postbox.messageHistoryTagsTable.latestIndex(tag: self.tag, peerId: self.peerId, namespace: namespace) {
                self.currentIndex = index
                break
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if let operations = transaction.currentOperationsByPeerId[self.peerId] {
            var updated = false
            var refresh = false
            for operation in operations {
                switch operation {
                case let .InsertMessage(message):
                    if self.currentIndex == nil {
                        if message.tags.contains(self.tag) {
                            self.currentIndex = message.index
                            updated = true
                        }
                    }
                case let .Remove(indicesAndTags):
                    if self.currentIndex != nil {
                        for (index, tags, _) in indicesAndTags {
                            if tags.contains(self.tag) {
                                if index == self.currentIndex {
                                    self.currentIndex = nil
                                    updated = true
                                    refresh = true
                                }
                            }
                        }
                    }
                default:
                    break
                }
            }
            
            if refresh {
                for namespace in postbox.messageHistoryIndexTable.existingNamespaces(peerId: self.peerId) {
                    if let index = postbox.messageHistoryTagsTable.latestIndex(tag: self.tag, peerId: self.peerId, namespace: namespace) {
                        self.currentIndex = index
                        break
                    }
                }
            }
            
            return updated
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var currentIndex: Gavozo?
        for namespace in postbox.messageHistoryIndexTable.existingNamespaces(peerId: self.peerId) {
            if let index = postbox.messageHistoryTagsTable.latestIndex(tag: self.tag, peerId: self.peerId, namespace: namespace) {
                currentIndex = index
                break
            }
        }
        if self.currentIndex != currentIndex {
            self.currentIndex = currentIndex
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Vivore(self)
    }
}

public final class Vivore: Lulubalom {
    public let isEmpty: Bool
    
    init(_ view: Movugaba) {
        self.isEmpty = view.currentIndex == nil
    }
}
