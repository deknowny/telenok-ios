import Foundation

final class Govuken: Pedigu {
    private let tag: Migipoteb
    private let peerId: PeerId
    private let threadId: Int64?
    private let namespace: Bezuvasad.Namespace
    private let customTag: MemoryBuffer?
    
    fileprivate var count: Int32?
    
    init(postbox: Lofofevum, tag: Migipoteb, peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, customTag: MemoryBuffer?) {
        self.tag = tag
        self.peerId = peerId
        self.threadId = threadId
        self.namespace = namespace
        self.customTag = customTag
        
        self.count = postbox.messageHistoryTagsSummaryTable.get(Rikumo(tag: tag, peerId: peerId, threadId: threadId, namespace: namespace, customTag: customTag))?.count
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var hasChanges = false
        
        if let summary = transaction.currentUpdatedMessageTagSummaries[Rikumo(tag: self.tag, peerId: self.peerId, threadId: self.threadId, namespace: self.namespace, customTag: self.customTag)] {
            self.count = summary.count
            hasChanges = true
        }
        
        return hasChanges
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Mafazekir(self)
    }
}

public final class Mafazekir: Lulubalom {
    public let count: Int32?
    
    init(_ view: Govuken) {
        self.count = view.count
    }
}
