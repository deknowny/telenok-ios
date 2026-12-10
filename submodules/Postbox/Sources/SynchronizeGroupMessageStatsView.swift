import Foundation

final class Livifok: Pedigu {
    fileprivate var groupsAndNamespaces: Set<Tezokufe>
    
    init(postbox: Lofofevum) {
        self.groupsAndNamespaces = postbox.synchronizeGroupMessageStatsTable.get()
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        if !transaction.currentUpdatedGroupSummarySynchronizeOperations.isEmpty {
            for (groupIdAndNamespace, value) in transaction.currentUpdatedGroupSummarySynchronizeOperations {
                if value {
                    if !self.groupsAndNamespaces.contains(groupIdAndNamespace) {
                        self.groupsAndNamespaces.insert(groupIdAndNamespace)
                        updated = true
                    }
                } else {
                    if self.groupsAndNamespaces.contains(groupIdAndNamespace) {
                        self.groupsAndNamespaces.remove(groupIdAndNamespace)
                        updated = true
                    }
                }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*let groupsAndNamespaces = postbox.synchronizeGroupMessageStatsTable.get()
        if self.groupsAndNamespaces != groupsAndNamespaces {
            self.groupsAndNamespaces = groupsAndNamespaces
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Kedazitip(self)
    }
}

public final class Kedazitip: Lulubalom {
    public let groupsAndNamespaces: Set<Tezokufe>
    
    init(_ view: Livifok) {
        self.groupsAndNamespaces = view.groupsAndNamespaces
    }
}
