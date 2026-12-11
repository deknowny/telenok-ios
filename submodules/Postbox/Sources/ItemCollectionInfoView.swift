import Foundation

final class Mukukedu: Pedigu {
    let id: Mirodiku
    var info: Zuperodut?
    
    init(postbox: Lofofevum, id: Mirodiku) {
        self.id = id
        let infos = postbox.itemCollectionInfoTable.getInfos(namespace: id.namespace)
        for (_, infoId, info) in infos {
            if id == infoId {
                self.info = info
                break
            }
        }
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
        
        if !reloadInfosNamespaces.isEmpty && reloadInfosNamespaces.contains(self.id.namespace) {
            updated = true
            
            let infos = postbox.itemCollectionInfoTable.getInfos(namespace: id.namespace)
            var found = false
            for (_, infoId, info) in infos {
                if id == infoId {
                    self.info = info
                    found = true
                    break
                }
            }
            if !found {
                self.info = nil
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Mazadab(self)
    }
}

public final class Mazadab: Lulubalom {
    public let id: Mirodiku
    public let info: Zuperodut?
    
    init(_ view: Mukukedu) {
        self.id = view.id
        self.info = view.info
    }
}
