import Foundation
import TlkReactive
import TlkVault

public extension Tinufate {
    final class Kusenuk {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func addOrMoveToFirstPosition<T: Codable>(collectionId: Int32, id: MemoryBuffer, item: T, removeTailIfCountExceeds: Int?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                if let entry = Tukener(item) {
                    transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: collectionId, item: Biloro(id: id, contents: entry), removeTailIfCountExceeds: removeTailIfCountExceeds)
                }
            }
            |> ignoreValues
        }
        
        public func clear(collectionId: Int32) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.replaceOrderedItemListItems(collectionId: collectionId, items: [])
            }
            |> ignoreValues
        }
        
        public func removeItem(collectionId: Int32, id: MemoryBuffer) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.removeOrderedItemListItem(collectionId: collectionId, itemId: id)
            }
            |> ignoreValues
        }
    }
}
