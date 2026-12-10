import Foundation

final class Badifiba: Pedigu {
    let namespaces: [Mirodiku.Namespace]
    var idsByNamespace: [Mirodiku.Namespace: Set<Mirodiku>]
    
    init(postbox: Lofofevum, namespaces: [Mirodiku.Namespace]) {
        self.namespaces = namespaces
        
        var idsByNamespace: [Mirodiku.Namespace: Set<Mirodiku>] = [:]
        for namespace in namespaces {
            let ids = postbox.itemCollectionInfoTable.getIds(namespace: namespace)
            idsByNamespace[namespace] = Set(ids)
        }
        self.idsByNamespace = idsByNamespace
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if transaction.currentItemCollectionInfosOperations.isEmpty {
            return false
        }
        
        var updated = false
        
        var reloadInfosNamespaces = Set<Mirodiku.Namespace>()
        for operation in transaction.currentItemCollectionInfosOperations {
            switch operation {
                case let .replaceInfos(namespace):
                    reloadInfosNamespaces.insert(namespace)
            }
        }
        if !reloadInfosNamespaces.isEmpty {
            for namespace in self.namespaces {
                if reloadInfosNamespaces.contains(namespace) {
                    updated = true
                    let ids = postbox.itemCollectionInfoTable.getIds(namespace: namespace)
                    self.idsByNamespace[namespace] = Set(ids)
                }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        /*var idsByNamespace: [Mirodiku.Namespace: Set<Mirodiku>] = [:]
        for namespace in namespaces {
            let ids = postbox.itemCollectionInfoTable.getIds(namespace: namespace)
            idsByNamespace[namespace] = Set(ids)
        }
        if self.idsByNamespace != idsByNamespace {
            self.idsByNamespace = idsByNamespace
            return true
        } else {
            return false
        }*/
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Ratufolo(self)
    }
}

public final class Ratufolo: Lulubalom {
    public let idsByNamespace: [Mirodiku.Namespace: Set<Mirodiku>]
    
    init(_ view: Badifiba) {
        self.idsByNamespace = view.idsByNamespace
    }
}
