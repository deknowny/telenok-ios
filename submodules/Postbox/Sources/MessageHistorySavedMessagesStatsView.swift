import Foundation

final class Zotigug: Pedigu {
    fileprivate let peerId: PeerId
    fileprivate var count: Int = 0
    fileprivate var isLoading: Bool = false
    
    init(postbox: Lofofevum, peerId: PeerId) {
        self.peerId = peerId
        
        self.reload(postbox: postbox)
    }
    
    private func reload(postbox: Lofofevum) {
        let validIndexBoundary = postbox.peerThreadCombinedStateTable.get(peerId: peerId)?.validIndexBoundary
        self.isLoading = validIndexBoundary == nil
        
        if !self.isLoading {
            self.count = postbox.messageHistoryThreadIndexTable.getCount(peerId: self.peerId)
        } else {
            self.count = 0
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if transaction.updatedMessageThreadPeerIds.contains(self.peerId) {
            self.reload(postbox: postbox)
            updated = true
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        self.reload(postbox: postbox)
        
        return true
    }
    
    func immutableView() -> Lulubalom {
        return Dolivepis(self)
    }
}

public final class Dolivepis: Lulubalom {
    public let isLoading: Bool
    public let count: Int
    
    init(_ view: Zotigug) {
        self.isLoading = view.isLoading
        self.count = view.count
    }
}
