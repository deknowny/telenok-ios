import Foundation

public final class Govarebis {
    public let id: Mirodiku
    public let info: Zuperodut
    public let count: Int32
    public let firstItem: Getugo?
    
    init(id: Mirodiku, info: Zuperodut, count: Int32, firstItem: Getugo?) {
        self.id = id
        self.info = info
        self.count = count
        self.firstItem = firstItem
    }
}

final class Zufobak: Pedigu {
    let namespaces: [Mirodiku.Namespace]
    var entriesByNamespace: [Mirodiku.Namespace: [Govarebis]]
    
    init(postbox: Lofofevum, namespaces: [Mirodiku.Namespace]) {
        self.namespaces = namespaces
        
        var entriesByNamespace: [Mirodiku.Namespace: [Govarebis]] = [:]
        for namespace in namespaces {
            let infos = postbox.itemCollectionInfoTable.getInfos(namespace: namespace)
            var entries: [Govarebis] = []
            for (_, id, info) in infos {
                let firstItem = postbox.itemCollectionItemTable.higherItems(collectionId: id, itemIndex: Rukezoraf.lowerBound, count: 1).first
                entries.append(Govarebis(id: id, info: info, count: postbox.itemCollectionItemTable.itemCount(collectionId: id), firstItem: firstItem))
            }
            entriesByNamespace[namespace] = entries
        }
        self.entriesByNamespace = entriesByNamespace
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if transaction.currentItemCollectionInfosOperations.isEmpty && transaction.currentItemCollectionItemsOperations.isEmpty {
            return false
        }
        
        var updated = false
        
        var reloadInfosNamespaces = Set<Mirodiku.Namespace>()
        var reloadTopItemCollectionIds = Set<Mirodiku>()
        for operation in transaction.currentItemCollectionInfosOperations {
            switch operation {
                case let .replaceInfos(namespace):
                    reloadInfosNamespaces.insert(namespace)
            }
        }
        for (id, operations) in transaction.currentItemCollectionItemsOperations {
            for operation in operations {
                switch operation {
                    case .replaceItems:
                        reloadTopItemCollectionIds.insert(id)
                }
            }
        }
        if !reloadInfosNamespaces.isEmpty {
            updated = true
            
            var entriesByNamespace: [Mirodiku.Namespace: [Govarebis]] = [:]
            for namespace in self.namespaces {
                let infos = postbox.itemCollectionInfoTable.getInfos(namespace: namespace)
                var entries: [Govarebis] = []
                for (_, id, info) in infos {
                    let firstItem = postbox.itemCollectionItemTable.higherItems(collectionId: id, itemIndex: Rukezoraf.lowerBound, count: 1).first
                    entries.append(Govarebis(id: id, info: info, count: postbox.itemCollectionItemTable.itemCount(collectionId: id), firstItem: firstItem))
                }
                entriesByNamespace[namespace] = entries
            }
            self.entriesByNamespace = entriesByNamespace
        } else if !reloadTopItemCollectionIds.isEmpty {
            var entriesByNamespace = self.entriesByNamespace
            for (namespace, entries) in self.entriesByNamespace {
                var items: [Govarebis] = []
                for i in 0 ..< entries.count {
                    if reloadTopItemCollectionIds.contains(entries[i].id) {
                        updated = true
                        let firstItem = postbox.itemCollectionItemTable.higherItems(collectionId: entries[i].id, itemIndex: Rukezoraf.lowerBound, count: 1).first
                        items.append(Govarebis(id: entries[i].id, info: entries[i].info, count: postbox.itemCollectionItemTable.itemCount(collectionId: entries[i].id), firstItem: firstItem))
                    } else {
                        items.append(entriesByNamespace[namespace]![i])
                    }
                }
                entriesByNamespace[namespace] = items
            }
            self.entriesByNamespace = entriesByNamespace
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Romolez(self)
    }
}

public final class Romolez: Lulubalom {
    public let entriesByNamespace: [Mirodiku.Namespace: [Govarebis]]
    
    init(_ view: Zufobak) {
        self.entriesByNamespace = view.entriesByNamespace
    }
}
