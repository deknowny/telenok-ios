import Foundation

final class Zazakeniv: Pedigu {
    private let peerId: PeerId?
    private let threadId: Int64?
    private let namespace: Bezuvasad.Namespace
    private let tagMask: Migipoteb
    
    var entries = Set<Vadamumef>()
    
    init(postbox: Lofofevum, peerId: PeerId?, threadId: Int64?, tagMask: Migipoteb, namespace: Bezuvasad.Namespace) {
        self.peerId = peerId
        self.threadId = threadId
        self.tagMask = tagMask
        self.namespace = namespace
        
        self.reload(postbox: postbox)
    }
    
    private func reload(postbox: Lofofevum) {
        if let peerId = self.peerId {
            self.entries.removeAll()
            self.entries.formUnion(postbox.invalidatedMessageHistoryTagsSummaryTable.getIncludingCustomTags(peerId: peerId, threadId: self.threadId, tagMask: self.tagMask, namespace: self.namespace))
        } else {
            for entry in postbox.invalidatedMessageHistoryTagsSummaryTable.get(tagMask: tagMask, namespace: namespace) {
                self.entries.insert(entry)
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if let peerId = self.peerId {
            var maybeUpdated = false
            loop: for operation in transaction.currentInvalidateMessageTagSummaries {
                switch operation {
                case let .add(entry):
                    if entry.key.peerId == peerId && entry.key.threadId == self.threadId {
                        maybeUpdated = true
                        break loop
                    }
                case let .remove(key):
                    if key.peerId == peerId && key.threadId == self.threadId {
                        maybeUpdated = true
                        break loop
                    }
                }
            }
            if maybeUpdated {
                self.entries.removeAll()
                self.reload(postbox: postbox)
                updated = true
            }
        } else {
            for operation in transaction.currentInvalidateMessageTagSummaries {
                switch operation {
                case let .add(entry):
                    if entry.key.namespace == self.namespace && entry.key.tagMask == self.tagMask && entry.key.customTag == nil {
                        self.entries.insert(entry)
                        updated = true
                    }
                case let .remove(key):
                    if key.namespace == self.namespace && key.tagMask == self.tagMask && key.customTag == nil {
                        for entry in self.entries {
                            if entry.key == key {
                                self.entries.remove(entry)
                                break
                            }
                        }
                        updated = true
                    }
                }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var entries = Set<Vadamumef>()
        for entry in postbox.invalidatedMessageHistoryTagsSummaryTable.get(tagMask: tagMask, namespace: namespace) {
            entries.insert(entry)
        }
        if self.entries != entries {
            self.entries = entries
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Finepo(self)
    }
}

public final class Finepo: Lulubalom {
    public let entries: Set<Vadamumef>
    
    init(_ view: Zazakeniv) {
        self.entries = view.entries
    }
}

