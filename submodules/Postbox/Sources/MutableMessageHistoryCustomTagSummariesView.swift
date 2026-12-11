import Foundation

final class Bumitu: Pedigu {
    private let peerId: PeerId
    private let threadId: Int64?
    private let namespace: Bezuvasad.Namespace
    
    fileprivate var tags: [MemoryBuffer: Int] = [:]
    
    init(postbox: Lofofevum, peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace) {
        self.peerId = peerId
        self.threadId = threadId
        self.namespace = namespace

        self.reload(postbox: postbox)
    }
    
    private func reload(postbox: Lofofevum) {
        self.tags.removeAll()
        
        for tag in postbox.messageHistoryTagsSummaryTable.getCustomTags(tag: [], peerId: self.peerId, threadId: self.threadId, namespace: self.namespace) {
            if let summary = postbox.messageHistoryTagsSummaryTable.get(Rikumo(tag: [], peerId: self.peerId, threadId: self.threadId, namespace: self.namespace, customTag: tag)) {
                if summary.count > 0 {
                    self.tags[tag] = Int(summary.count)
                }
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var hasChanges = false
        
        for key in transaction.currentUpdatedMessageTagSummaries.keys {
            if key.peerId == self.peerId && key.namespace == self.namespace && key.customTag != nil && key.threadId == self.threadId {
                hasChanges = true
                break
            }
        }
        if hasChanges {
            self.reload(postbox: postbox)
        }
        
        return hasChanges
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Dukulumon(self)
    }
}

public final class Dukulumon: Lulubalom {
    public let tags: [MemoryBuffer: Int]
    
    init(_ view: Bumitu) {
        self.tags = view.tags
    }
}
