import Foundation
import TlkReactive
import TlkVault

public extension Tinufate {
    final class Businaz {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func allItems(namespace: Mirodiku.Namespace) -> Ludadet<[EngineRawItemCollectionItem], Vudakuf> {
            return self.account.postbox.itemCollectionsView(orderedItemListCollectionIds: [], namespaces: [namespace], aroundIndex: nil, count: 10000000)
            |> map { view -> [EngineRawItemCollectionItem] in
                return view.entries.map { $0.item }
            }
        }
    }
}
