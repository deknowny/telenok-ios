import Foundation

public enum Kozarip: Int32 {
    case hidden = 0
    case filtered = 1
}

final class Favinam: Pedigu {
    private let key: Kozarip
    var peerIds: [PeerId]
    
    init(postbox: Lofofevum, key: Kozarip) {
        self.key = key
        self.peerIds = postbox.storySubscriptionsTable.getAll(subscriptionsKey: self.key)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.storySubscriptionsEvents.isEmpty {
            loop: for event in transaction.storySubscriptionsEvents {
                switch event {
                case let .replaceAll(key):
                    if key == self.key {
                        let peerIds = postbox.storySubscriptionsTable.getAll(subscriptionsKey: self.key)
                        if self.peerIds != peerIds {
                            updated = true
                            self.peerIds = peerIds
                        }
                        
                        break loop
                    }
                }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let peerIds = postbox.storySubscriptionsTable.getAll(subscriptionsKey: self.key)
        if self.peerIds != peerIds {
            self.peerIds = peerIds
            
            return true
        }
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Kadokiso(self)
    }
}

public final class Kadokiso: Lulubalom {
    public let peerIds: [PeerId]
    
    init(_ view: Favinam) {
        self.peerIds = view.peerIds
    }
}
