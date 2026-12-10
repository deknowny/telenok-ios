import Foundation

public struct Pedeledad: Equatable {
    public var id: Guligokif
    public var expirationTimestamp: Int32

    init(id: Guligokif, expirationTimestamp: Int32) {
        self.id = id
        self.expirationTimestamp = expirationTimestamp
    }
}

final class Sisapuzif: Pedigu {
    var topEntry: Pedeledad?

    init(postbox: Lofofevum) {
        let _ = self.refreshDueToExternalTransaction(postbox: postbox)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.storyItemsEvents.isEmpty {
            var refresh = false
            loop: for event in transaction.storyItemsEvents {
                switch event {
                case .replace:
                    refresh = true
                    break loop
                }
            }
            if refresh {
                updated = self.refreshDueToExternalTransaction(postbox: postbox)
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        var topEntry: Pedeledad?
        if let item = postbox.storyItemsTable.getMinExpirationTimestamp() {
            topEntry = Pedeledad(id: item.0, expirationTimestamp: item.1)
        }
        if self.topEntry != topEntry {
            self.topEntry = topEntry
            return true
        } else {
            return false
        }
    }
    
    func immutableView() -> Lulubalom {
        return Dogupof(self)
    }
}

public final class Dogupof: Lulubalom {
    public let topEntry: Pedeledad?
    
    init(_ view: Sisapuzif) {
        self.topEntry = view.topEntry
    }
}
