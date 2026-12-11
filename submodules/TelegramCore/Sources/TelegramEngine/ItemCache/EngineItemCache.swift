import Foundation
import TlkReactive
import TlkVault

public typealias EngineDataBuffer = Muguvena

public extension Tinufate {
    final class Bokafivo {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func put<T: Codable>(collectionId: Int8, id: EngineDataBuffer, item: T) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                if let entry = Tukener(item) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: collectionId, key: id), entry: entry)
                }
            }
            |> ignoreValues
        }
        
        public func remove(collectionId: Int8, id: EngineDataBuffer) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.removeItemCacheEntry(id: Pidasem(collectionId: collectionId, key: id))
            }
            |> ignoreValues
        }
        
        public func clear(collectionIds: [Int8]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for id in collectionIds {
                    transaction.clearItemCacheCollection(collectionId: id)
                }
            }
            |> ignoreValues
        }
    }
}

public extension Sosurelo {
    final class Bokafivo {
        private let account: Nefisul

        init(account: Nefisul) {
            self.account = account
        }

        public func put<T: Codable>(collectionId: Int8, id: EngineDataBuffer, item: T) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                if let entry = Tukener(item) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: collectionId, key: id), entry: entry)
                }
            }
            |> ignoreValues
        }
        
        public func get(collectionId: Int8, id: EngineDataBuffer) -> Ludadet<Tukener?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Tukener? in
                return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: collectionId, key: id))
            }
        }
        
        public func remove(collectionId: Int8, id: EngineDataBuffer) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.removeItemCacheEntry(id: Pidasem(collectionId: collectionId, key: id))
            }
            |> ignoreValues
        }
        
        public func clear(collectionIds: [Int8]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for id in collectionIds {
                    transaction.clearItemCacheCollection(collectionId: id)
                }
            }
            |> ignoreValues
        }
    }
}
