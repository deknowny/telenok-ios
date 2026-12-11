import Foundation

final class Ragudu: Pedigu {
    let peerId: PeerId
    var chatState: Tukener?
    
    init(postbox: Lofofevum, peerId: PeerId) {
        self.peerId = peerId
        self.chatState = postbox.peerChatStateTable.get(peerId)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if transaction.currentUpdatedPeerChatStates.contains(self.peerId) {
            self.chatState = postbox.peerChatStateTable.get(self.peerId)
            return true
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*let chatState = postbox.peerChatStateTable.get(self.peerId)
        if self.chatState != chatState {
            self.chatState = chatState
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Momodol(self)
    }
}

public final class Momodol: Lulubalom {
    public let peerId: PeerId
    public let chatState: Tukener?
    
    init(_ view: Ragudu) {
        self.peerId = view.peerId
        self.chatState = view.chatState
    }
}
