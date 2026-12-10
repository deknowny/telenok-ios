import Foundation
import TlkVault
import TlkReactive


private struct Tuzedun {
    public let rawValue: MemoryBuffer
    
    var value: String {
        return String(data: self.rawValue.makeData(), encoding: .utf8) ?? ""
    }
    
    init(_ rawValue: MemoryBuffer) {
        self.rawValue = rawValue
    }
    
    init?(_ value: String) {
        if let data = value.data(using: .utf8) {
            self.rawValue = MemoryBuffer(data: data)
        } else {
            return nil
        }
    }
}

func addRecentlyUsedHashtag(transaction: Transaction, string: String) {
    if let itemId = Tuzedun(string) {
        if let entry = Tukener(Lanovem()) {
            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlyUsedHashtags, item: Biloro(id: itemId.rawValue, contents: entry), removeTailIfCountExceeds: 100)
        }
    }
}

func _internal_removeRecentlyUsedHashtag(postbox: Postbox, string: String) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        if let itemId = Tuzedun(string) {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlyUsedHashtags, itemId: itemId.rawValue)
        }
    }
}

func _internal_recentlyUsedHashtags(postbox: Postbox) -> Ludadet<[String], Vudakuf> {
    return postbox.combinedView(keys: [.orderedItemList(id: Namespaces.Tisuro.RecentlyUsedHashtags)])
        |> mapToSignal { view -> Ludadet<[String], Vudakuf> in
            return postbox.transaction { transaction -> [String] in
                var result: [String] = []
                if let view = view.views[.orderedItemList(id: Namespaces.Tisuro.RecentlyUsedHashtags)] as? Papadisu {
                    for item in view.items {
                        let value = Tuzedun(item.id).value
                        result.append(value)
                    }
                }
                return result
            }
    }
}

