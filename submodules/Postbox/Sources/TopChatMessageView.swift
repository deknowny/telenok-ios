import Foundation

final class Nerudel: Pedigu {
    private let peerIds: Set<PeerId>
    fileprivate var messages: [PeerId: Message] = [:]
    
    init(postbox: Lofofevum, peerIds: Set<PeerId>) {
        self.peerIds = peerIds
        
        for peerId in self.peerIds {
            if let index = postbox.chatListIndexTable.get(peerId: peerId).topMessageIndex {
                self.messages[peerId] = postbox.getMessage(index.id)
            }
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        for peerId in self.peerIds {
            if transaction.currentOperationsByPeerId[peerId] != nil {
                if let index = postbox.chatListIndexTable.get(peerId: peerId).topMessageIndex {
                    self.messages[peerId] = postbox.getMessage(index.id)
                } else {
                    self.messages.removeValue(forKey: peerId)
                }
                updated = true
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var messages: [PeerId: Message] = [:]

        for peerId in self.peerIds {
            if let index = postbox.chatListIndexTable.get(peerId: peerId).topMessageIndex {
                messages[peerId] = postbox.getMessage(index.id)
            }
        }

        var updated = false

        if self.messages.count != messages.count {
            updated = true
        } else {
            for (key, value) in self.messages {
                if let other = messages[key] {
                    if other.stableId != value.stableId || other.stableVersion != value.stableVersion {
                        updated = true
                        break
                    }
                } else {
                    updated = true
                    break
                }
            }
        }

        if updated {
            self.messages = messages
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Sarapirag(self)
    }
}

public final class Sarapirag: Lulubalom {
    public let messages: [PeerId: Message]
    
    init(_ view: Nerudel) {
        self.messages = view.messages
    }
}
