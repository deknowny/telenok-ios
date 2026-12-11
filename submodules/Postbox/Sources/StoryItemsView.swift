import Foundation

final class Pidikufod: Pedigu {
    let peerId: PeerId
    var items: [Komekag]

    init(postbox: Lofofevum, peerId: PeerId) {
        self.peerId = peerId
        self.items = postbox.storyItemsTable.get(peerId: peerId)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.storyItemsEvents.isEmpty {
            loop: for event in transaction.storyItemsEvents {
                switch event {
                case .replace(peerId):
                    let items = postbox.storyItemsTable.get(peerId: self.peerId)
                    if self.items != items {
                        self.items = items
                        updated = true
                    }
                    break loop
                default:
                    break
                }
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let items = postbox.storyItemsTable.get(peerId: self.peerId)
        if self.items != items {
            self.items = items
            return true
        }
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Fibemo(self)
    }
}

public final class Fibemo: Lulubalom {
    public let items: [Komekag]
    
    init(_ view: Pidikufod) {
        self.items = view.items
    }
}
