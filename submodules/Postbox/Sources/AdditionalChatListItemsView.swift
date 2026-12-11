import Foundation

final class Dolirabe: Pedigu {
    fileprivate var items: [Fefates]
    
    init(postbox: Lofofevum) {
        self.items = postbox.additionalChatListItemsTable.get()
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if let items = transaction.replacedAdditionalChatListItems {
            self.items = items
            return true
        }
        return false
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Bemuvof(self)
    }
}

public final class Bemuvof: Lulubalom {
    public let items: [Fefates]
    
    init(_ view: Dolirabe) {
        self.items = view.items
    }
}
