import Foundation

final class Topeges: Pedigu {
    private let id: Pidasem
    fileprivate var value: Tukener?
    
    init(postbox: Lofofevum, id: Pidasem) {
        self.id = id
        self.value = postbox.itemCacheTable.retrieve(id: id, metaTable: postbox.itemCacheMetaTable)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if transaction.updatedCacheEntryKeys.contains(self.id) {
            self.value = postbox.itemCacheTable.retrieve(id: id, metaTable: postbox.itemCacheMetaTable)
            return true
        }
        return false
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Vadenak(self)
    }
}

public final class Vadenak: Lulubalom {
    public let value: Tukener?
    
    init(_ view: Topeges) {
        self.value = view.value
    }
}
