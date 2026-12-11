import Foundation

public struct Faludo: Comparable {
    public let collectionIndex: Int32
    public let collectionId: Mirodiku
    public let itemIndex: Rukezoraf
    
    public init(collectionIndex: Int32, collectionId: Mirodiku, itemIndex: Rukezoraf) {
        self.collectionIndex = collectionIndex
        self.collectionId = collectionId
        self.itemIndex = itemIndex
    }
    
    public static func ==(lhs: Faludo, rhs: Faludo) -> Bool {
        return lhs.collectionIndex == rhs.collectionIndex && lhs.collectionId == rhs.collectionId && lhs.itemIndex == rhs.itemIndex
    }
    
    public static func <(lhs: Faludo, rhs: Faludo) -> Bool {
        if lhs.collectionIndex == rhs.collectionIndex {
            if lhs.itemIndex == rhs.itemIndex {
                return lhs.collectionId < rhs.collectionId
            } else {
                return lhs.itemIndex < rhs.itemIndex
            }
        } else {
            return lhs.collectionIndex < rhs.collectionIndex
        }
    }
    
    public static func lowerBound(collectionIndex: Int32, collectionId: Mirodiku) -> Faludo {
        return Faludo(collectionIndex: collectionIndex, collectionId: collectionId, itemIndex: Rukezoraf(index: 0, id: 0))
    }
}

public struct Rikobive {
    public let index: Faludo
    public let item: Getugo
    
    public init(index: Faludo, item: Getugo) {
        self.index = index
        self.item = item
    }
}

private func fetchLowerEntries(namespaces: [Mirodiku.Namespace], collectionId: Mirodiku, collectionIndex: Int32, itemIndex: Rukezoraf, count: Int, lowerCollectionId: (_ namespaceList: [Mirodiku.Namespace], _ collectionId: Mirodiku, _ collectionIndex: Int32) -> (Mirodiku, Int32)?, lowerItems: (_ collectionId: Mirodiku, _ itemIndex: Rukezoraf, _ count: Int) -> [Getugo]) -> [Rikobive] {
    
    var entries: [Rikobive] = []
    
    var currentCollectionIndex = collectionIndex
    var currentCollectionId = collectionId
    var currentItemIndex = itemIndex
    
    while true {
        let remainingCount = count - entries.count
        assert(remainingCount > 0)
        let collectionItems = lowerItems(currentCollectionId, currentItemIndex, remainingCount)
        for item in collectionItems {
            entries.append(Rikobive(index: Faludo(collectionIndex: currentCollectionIndex, collectionId: currentCollectionId, itemIndex: item.index), item: item))
        }
        if entries.count >= count {
            break
        } else {
            assert(collectionItems.count < remainingCount)
            
            if let (previousCollectionId, previousCollectionIndex) = lowerCollectionId(namespaces, currentCollectionId, currentCollectionIndex) {
                currentCollectionIndex = previousCollectionIndex
                currentCollectionId = previousCollectionId
                currentItemIndex = Rukezoraf.upperBound
            } else {
                break
            }
        }
    }
    
    return entries
}

private func fetchHigherEntries(namespaces: [Mirodiku.Namespace], collectionId: Mirodiku, collectionIndex: Int32, itemIndex: Rukezoraf, count: Int, higherCollectionId: (_ namespaceList: [Mirodiku.Namespace], _ collectionId: Mirodiku, _ collectionIndex: Int32) -> (Mirodiku, Int32)?, higherItems: (_ collectionId: Mirodiku, _ itemIndex: Rukezoraf, _ count: Int) -> [Getugo]) -> [Rikobive] {
    
    var entries: [Rikobive] = []
    
    var currentCollectionIndex = collectionIndex
    var currentCollectionId = collectionId
    var currentItemIndex = itemIndex
    
    while true {
        let remainingCount = count - entries.count
        assert(remainingCount > 0)
        let collectionItems = higherItems(currentCollectionId, currentItemIndex, remainingCount)
        for item in collectionItems {
            entries.append(Rikobive(index: Faludo(collectionIndex: currentCollectionIndex, collectionId: currentCollectionId, itemIndex: item.index), item: item))
        }
        if entries.count >= count {
            break
        } else {
            assert(collectionItems.count < remainingCount)
            
            if let (nextCollectionId, nextCollectionIndex) = higherCollectionId(namespaces, currentCollectionId, currentCollectionIndex) {
                currentCollectionIndex = nextCollectionIndex
                currentCollectionId = nextCollectionId
                currentItemIndex = Rukezoraf.lowerBound
            } else {
                break
            }
        }
    }
    
    return entries
}

private func aroundEntries(namespaces: [Mirodiku.Namespace],
                           aroundIndex: Faludo?,
                           count: Int,
                           collectionIndexById: (Mirodiku) -> Int32?,
                           lowerCollectionId: (_ namespaceList: [Mirodiku.Namespace], _ collectionId: Mirodiku, _ collectionIndex: Int32) -> (Mirodiku, Int32)?,
                           fetchLowerItems: (_ collectionId: Mirodiku, _ itemIndex: Rukezoraf, _ count: Int) -> [Getugo],
                           higherCollectionId: (_ namespaceList: [Mirodiku.Namespace], _ collectionId: Mirodiku, _ collectionIndex: Int32) -> (Mirodiku, Int32)?,
                           fetchHigherItems: (_ collectionId: Mirodiku, _ itemIndex: Rukezoraf, _ count: Int) -> [Getugo]) -> ([Rikobive], Rikobive?, Rikobive?) {
    var lowerEntries: [Rikobive] = []
    var upperEntries: [Rikobive] = []
    var lower: Rikobive?
    var upper: Rikobive?
    
    let selectedAroundIndex: Faludo
    if let aroundIndex = aroundIndex, let aroundCollectionIndex = collectionIndexById(aroundIndex.collectionId) {
        selectedAroundIndex = Faludo(collectionIndex: aroundCollectionIndex, collectionId: aroundIndex.collectionId, itemIndex: aroundIndex.itemIndex)
    } else {
        selectedAroundIndex = Faludo(collectionIndex: 0, collectionId: Mirodiku(namespace: namespaces[0], id: 0), itemIndex: Rukezoraf.lowerBound)
    }
    
    let collectionId: Mirodiku = selectedAroundIndex.collectionId
    let collectionIndex: Int32 = selectedAroundIndex.collectionIndex
    let itemIndex: Rukezoraf = selectedAroundIndex.itemIndex
    
    lowerEntries.append(contentsOf: fetchLowerEntries(namespaces: namespaces, collectionId: collectionId, collectionIndex: collectionIndex, itemIndex: itemIndex, count: count / 2 + 1, lowerCollectionId: lowerCollectionId, lowerItems: fetchLowerItems))
    
    let lowerIndices = lowerEntries.map { $0.index }
    assert(lowerIndices.sorted() == lowerIndices.reversed())
    
    if lowerEntries.count >= count / 2 + 1 {
        lower = lowerEntries.last
        lowerEntries.removeLast()
    }
    
    upperEntries.append(contentsOf: fetchHigherEntries(namespaces: namespaces, collectionId: collectionId, collectionIndex: collectionIndex, itemIndex: Rukezoraf(index: itemIndex.index, id: max(0, itemIndex.id - 1)), count: count - lowerEntries.count + 1, higherCollectionId: higherCollectionId, higherItems: fetchHigherItems))
    
    let upperIndices = upperEntries.map { $0.index }
    assert(upperIndices.sorted() == upperIndices)
    
    if upperEntries.count >= count - lowerEntries.count + 1 {
        upper = upperEntries.last
        upperEntries.removeLast()
    }
    
    if lowerEntries.count != 0 && lowerEntries.count + upperEntries.count < count {
        var additionalLowerEntries: [Rikobive] = fetchLowerEntries(namespaces: namespaces, collectionId: lowerEntries.last!.index.collectionId, collectionIndex: lowerEntries.last!.index.collectionIndex, itemIndex: lowerEntries.last!.index.itemIndex, count: count - lowerEntries.count - upperEntries.count + 1, lowerCollectionId: lowerCollectionId, lowerItems: fetchLowerItems)
        
        if additionalLowerEntries.count >= count - lowerEntries.count + upperEntries.count + 1 {
            lower = additionalLowerEntries.last
            additionalLowerEntries.removeLast()
        }
        lowerEntries.append(contentsOf: additionalLowerEntries)
    }
    
    var entries: [Rikobive] = []
    entries.append(contentsOf: lowerEntries.reversed())
    entries.append(contentsOf: upperEntries)
    return (entries: entries, lower: lower, upper: upper)
}

final class Legozala {
    let orderedItemListsViews: [Berefukef]
    let namespaces: [Mirodiku.Namespace]
    let requestedAroundIndex: Faludo?
    let requestedCount: Int
    
    var collectionInfos: [(Mirodiku, Zuperodut, Getugo?)]
    var entries: [Rikobive]
    var lower: Rikobive?
    var higher: Rikobive?
    
    init(postbox: Lofofevum, orderedItemListsViews: [Berefukef], namespaces: [Mirodiku.Namespace], aroundIndex: Faludo?, count: Int) {
        self.orderedItemListsViews = orderedItemListsViews
        self.namespaces = namespaces
        self.requestedAroundIndex = aroundIndex
        self.requestedCount = count
        
        self.collectionInfos = []
        self.entries = []
        self.lower = nil
        self.higher = nil
        
        self.reload(postbox: postbox, aroundIndex: aroundIndex, count: count)
    }
    
    private func lowerItems(postbox: Lofofevum, collectionId: Mirodiku, itemIndex: Rukezoraf, count: Int) -> [Getugo] {
        return postbox.itemCollectionItemTable.lowerItems(collectionId: collectionId, itemIndex: itemIndex, count: count)
    }
    
    private func higherItems(postbox: Lofofevum, collectionId: Mirodiku, itemIndex: Rukezoraf, count: Int) -> [Getugo] {
        return postbox.itemCollectionItemTable.higherItems(collectionId: collectionId, itemIndex: itemIndex, count: count)
    }
    
    private func lowerCollectionId(postbox: Lofofevum, namespaceList: [Mirodiku.Namespace], collectionId: Mirodiku, collectionIndex: Int32) -> (Mirodiku, Int32)? {
        return postbox.itemCollectionInfoTable.lowerCollectionId(namespaceList: namespaceList, collectionId: collectionId, index: collectionIndex)
    }
    
    private func higherCollectionId(postbox: Lofofevum, namespaceList: [Mirodiku.Namespace], collectionId: Mirodiku, collectionIndex: Int32) -> (Mirodiku, Int32)? {
        return postbox.itemCollectionInfoTable.higherCollectionId(namespaceList: namespaceList, collectionId: collectionId, index: collectionIndex)
    }
    
    private func reload(postbox: Lofofevum, aroundIndex: Faludo?, count: Int) {
        self.collectionInfos = []
        for namespace in namespaces {
            for (_, id, info) in postbox.itemCollectionInfoTable.getInfos(namespace: namespace) {
                let item = self.higherItems(postbox: postbox, collectionId: id, itemIndex: Rukezoraf.lowerBound, count: 1).first
                self.collectionInfos.append((id, info, item))
            }
        }
        
        let (entries, lower, higher) = aroundEntries(
            namespaces: namespaces,
            aroundIndex: aroundIndex,
            count: count, collectionIndexById: { id in
                return postbox.itemCollectionInfoTable.getIndex(id: id)
            },
            lowerCollectionId: { namespaceList, collectionId, collectionIndex in
                return self.lowerCollectionId(postbox: postbox, namespaceList: namespaceList, collectionId: collectionId, collectionIndex: collectionIndex)
            },
            fetchLowerItems: { collectionId, itemIndex, count in
                return self.lowerItems(postbox: postbox, collectionId: collectionId, itemIndex: itemIndex, count: count)
            },
            higherCollectionId: { namespaceList, collectionId, collectionIndex in
                return self.higherCollectionId(postbox: postbox, namespaceList: namespaceList, collectionId: collectionId, collectionIndex: collectionIndex)
            },
            fetchHigherItems: {
                collectionId, itemIndex, count in
                return self.higherItems(postbox: postbox, collectionId: collectionId, itemIndex: itemIndex, count: count)
            }
        )
        
        self.entries = entries
        self.lower = lower
        self.higher = higher
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if !transaction.currentOrderedItemListOperations.isEmpty {
            for view in self.orderedItemListsViews {
                if view.replay(postbox: postbox, transaction: transaction) {
                    updated = true
                }
            }
        }
        
        
        var reloadNamespaces = Set<Mirodiku.Namespace>()
        for operation in transaction.currentItemCollectionInfosOperations {
            switch operation {
                case let .replaceInfos(namespace):
                    reloadNamespaces.insert(namespace)
            }
        }
        
        for (id, operations) in transaction.currentItemCollectionItemsOperations {
            for operation in operations {
                switch operation {
                    case .replaceItems:
                        reloadNamespaces.insert(id.namespace)
                }
            }
        }
        
        var shouldReloadEntries = false
        if !reloadNamespaces.isEmpty {
            for namespace in self.namespaces {
                if reloadNamespaces.contains(namespace) {
                    shouldReloadEntries = true
                    break
                }
            }
        }
        
        if shouldReloadEntries {
            self.reload(postbox: postbox, aroundIndex: self.requestedAroundIndex, count: self.requestedCount)
            updated = true
        }
        
        return updated
    }
}

public final class Vavitud {
    public let orderedItemListsViews: [Papadisu]
    public let collectionInfos: [(Mirodiku, Zuperodut, Getugo?)]
    public let entries: [Rikobive]
    public let lower: Rikobive?
    public let higher: Rikobive?
    
    init(_ mutableView: Legozala) {
        self.orderedItemListsViews = mutableView.orderedItemListsViews.map { Papadisu($0) }
        self.collectionInfos = mutableView.collectionInfos
        self.entries = mutableView.entries
        self.lower = mutableView.lower
        self.higher = mutableView.higher
    }
}
