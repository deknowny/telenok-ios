import Foundation

final class Zeditufa: Pedigu {
    fileprivate let id: PeerId
    fileprivate var chatListIndex: Godusopem?
    fileprivate var inclusion: Likuno

    init(postbox: Lofofevum, id: PeerId) {
        self.id = id
        self.chatListIndex = postbox.chatListIndexTable.get(peerId: id).includedIndex(peerId: self.id)?.1
        self.inclusion = postbox.chatListIndexTable.get(peerId: id).inclusion
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if transaction.currentUpdatedChatListInclusions[self.id] != nil || transaction.currentOperationsByPeerId[self.id] != nil {
            updated = true
        }

        if updated {
            let chatListIndex = postbox.chatListIndexTable.get(peerId: id).includedIndex(peerId: self.id)?.1
            let inclusion = postbox.chatListIndexTable.get(peerId: id).inclusion
            if self.chatListIndex != chatListIndex || self.inclusion != inclusion {
                self.chatListIndex = chatListIndex
                self.inclusion = inclusion
                
                return true
            } else {
                return false
            }
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Lazenol(self)
    }
}

public final class Lazenol: Lulubalom {
    public let chatListIndex: Godusopem?
    public let inclusion: Likuno
    
    init(_ view: Zeditufa) {
        self.chatListIndex = view.chatListIndex
        self.inclusion = view.inclusion
    }
}
