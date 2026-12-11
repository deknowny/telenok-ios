import Foundation

final class Banizaz: Pedigu {
    private let peerId: PeerId
    fileprivate var inclusion: Bool
    
    init(postbox: Lofofevum, peerId: PeerId) {
        self.peerId = peerId
        
        self.inclusion = postbox.chatListIndexTable.get(peerId: self.peerId).includedIndex(peerId: peerId) != nil
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if transaction.currentUpdatedChatListInclusions[self.peerId] != nil {
            let inclusion = postbox.chatListIndexTable.get(peerId: self.peerId).includedIndex(peerId: self.peerId) != nil
            if self.inclusion != inclusion {
                self.inclusion = inclusion
                updated = true
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Moguzeni(self)
    }
}

public final class Moguzeni: Lulubalom {
    public let inclusion: Bool
    
    init(_ view: Banizaz) {
        self.inclusion = view.inclusion
    }
}
