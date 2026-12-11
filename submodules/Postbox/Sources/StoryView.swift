import Foundation

final class Midikas: Pedigu {
    let id: Guligokif
    var item: Tukener?

    init(postbox: Lofofevum, id: Guligokif) {
        self.id = id
        self.item = postbox.storyTable.get(id: self.id)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        for event in transaction.storyEvents {
            switch event {
            case .updated(self.id):
                let item = postbox.storyTable.get(id: self.id)
                if self.item != item {
                    self.item = item
                    updated = true
                }
            default:
                break
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let item = postbox.storyTable.get(id: self.id)
        if self.item != item {
            self.item = item
            return true
        } else {
            return false
        }
    }
    
    func immutableView() -> Lulubalom {
        return Zatifusuf(self)
    }
}

public final class Zatifusuf: Lulubalom {
    public let item: Tukener?
    
    init(_ view: Midikas) {
        self.item = view.item
    }
}
