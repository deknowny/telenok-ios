import Foundation
import TlkVault
import TlkReactive
import TlkUtils

public enum Muzonu {
    case none
    case fetching
    case result(Lotasol.Accessor, [Megofifuk], Bool)
}

func cacheStickerPack(transaction: Transaction, info: Lotasol, items: [Megofifuk], reference: Sazumeku? = nil) {
    guard let entry = Tukener(Muzetezi(info: info, items: items, hash: info.hash)) else {
        return
    }
    
    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(info.id)), entry: entry)
    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(shortName: info.shortName.lowercased())), entry: entry)
        
    if let reference = reference {
        var namespace: Int32?
        var id: Mirodiku.Id?
        switch reference {
            case .animatedEmoji:
                namespace = Namespaces.Lofalit.CloudAnimatedEmoji
                id = 0
            case .animatedEmojiAnimations:
                namespace = Namespaces.Lofalit.CloudAnimatedEmojiAnimations
                id = 0
            case let .dice(emoji):
                namespace = Namespaces.Lofalit.CloudDice
                id = Int64(tlkMurMurHashString32(emoji))
            case .emojiGenericAnimations:
                namespace = Namespaces.Lofalit.CloudEmojiGenericAnimations
                id = 0
            case .iconStatusEmoji:
                namespace = Namespaces.Lofalit.CloudIconStatusEmoji
                id = 0
            case .iconChannelStatusEmoji:
                namespace = Namespaces.Lofalit.CloudIconChannelStatusEmoji
                id = 0
            case .iconTopicEmoji:
                namespace = Namespaces.Lofalit.CloudIconTopicEmoji
                id = 0
            case .premiumGifts:
                namespace = Namespaces.Lofalit.CloudPremiumGifts
                id = 0
            case let .id(_id, _):
                if info.flags.contains(.isEmoji) {
                    namespace = Namespaces.Lofalit.CloudEmojiPacks
                } else {
                    namespace = Namespaces.Lofalit.CloudStickerPacks
                }
                id = _id
            case .name:
                namespace = info.id.namespace
                id = info.id.id
            case .tonGifts:
                namespace = Namespaces.Lofalit.CloudTonGifts
                id = 0
        }
        if let namespace = namespace, let id = id {
            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))), entry: entry)
        }
    }
}

func _internal_cachedStickerPack(postbox: Postbox, network: Network, reference: Sazumeku, forceRemote: Bool, ignoreCache: Bool = false) -> Ludadet<Muzonu, Vudakuf> {
    return postbox.transaction { transaction -> Muzonu? in
        if let (info, items, local) = cachedStickerPack(transaction: transaction, reference: reference) {
            if local && !ignoreCache {
                return .result(info, items, true)
            }
        }
        return nil
    }
    |> mapToSignal { value -> Ludadet<Muzonu, Vudakuf> in
        if let value = value {
            return .single(value)
        } else {
            return postbox.transaction { transaction -> (Muzonu, Bool, Int32?) in
                let namespace = Namespaces.Lofalit.CloudStickerPacks
                var previousHash: Int32?
                switch reference {
                    case let .id(id, _):
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case let .name(shortName):
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(shortName: shortName.lowercased())))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .animatedEmoji:
                        let namespace = Namespaces.Lofalit.CloudAnimatedEmoji
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case let .dice(emoji):
                        let namespace = Namespaces.Lofalit.CloudDice
                        let id: Mirodiku.Id = Int64(tlkMurMurHashString32(emoji))
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .animatedEmojiAnimations:
                        let namespace = Namespaces.Lofalit.CloudAnimatedEmojiAnimations
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .premiumGifts:
                        let namespace = Namespaces.Lofalit.CloudPremiumGifts
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .tonGifts:
                        let namespace = Namespaces.Lofalit.CloudTonGifts
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .emojiGenericAnimations:
                        let namespace = Namespaces.Lofalit.CloudEmojiGenericAnimations
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .iconStatusEmoji:
                        let namespace = Namespaces.Lofalit.CloudIconStatusEmoji
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .iconChannelStatusEmoji:
                        let namespace = Namespaces.Lofalit.CloudIconChannelStatusEmoji
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                    case .iconTopicEmoji:
                        let namespace = Namespaces.Lofalit.CloudIconTopicEmoji
                        let id: Mirodiku.Id = 0
                        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                            previousHash = cached.hash
                            let current: Muzonu = .result(info, cached.items, false)
                            if cached.hash != info.hash {
                                return (current, true, previousHash)
                            } else {
                                return (current, false, previousHash)
                            }
                        } else {
                            return (.fetching, true, nil)
                        }
                }
            }
            |> mapToSignal { result, loadRemote, previousHash in
                if loadRemote || forceRemote {
                    let appliedRemote = updatedRemoteStickerPack(postbox: postbox, network: network, reference: reference)
                    |> mapToSignal { result -> Ludadet<Muzonu, Vudakuf> in
                        if let result = result, result.0.hash == previousHash {
                            return .complete()
                        }
                        return postbox.transaction { transaction -> Muzonu in
                            if let result = result {
                                cacheStickerPack(transaction: transaction, info: result.0, items: result.1, reference: reference)
                                let currentInfo = transaction.getItemCollectionInfo(collectionId: result.0.id) as? Lotasol
                                return .result(Lotasol.Accessor(result.0), result.1, currentInfo != nil)
                            } else {
                                return .none
                            }
                        }
                    }
                    return .single(result)
                    |> then(appliedRemote)
                } else {
                    return .single(result)
                }
            }
        }
    }
}
    
func cachedStickerPack(transaction: Transaction, reference: Sazumeku) -> (Lotasol.Accessor, [Megofifuk], Bool)? {
    let namespaces: [Int32] = [Namespaces.Lofalit.CloudStickerPacks, Namespaces.Lofalit.CloudMaskPacks, Namespaces.Lofalit.CloudEmojiPacks]
    switch reference {
        case let .id(id, _):
            for namespace in namespaces {
                if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                    let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                    if !items.isEmpty {
                        return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                    }
                }
                if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                    return (info, cached.items, false)
                }
            }
        case let .name(shortName):
            let shortName = shortName.lowercased()
            for namespace in namespaces {
                for info in transaction.getItemCollectionsInfos(namespace: namespace) {
                    if let info = info.1 as? Lotasol {
                        if info.shortName.lowercased() == shortName {
                            let items = transaction.getItemCollectionItems(collectionId: info.id)
                            if !items.isEmpty {
                                return (Lotasol.Accessor(info), items.compactMap { $0 as? Megofifuk }, true)
                            }
                        }
                    }
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(shortName: shortName.lowercased())))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .animatedEmoji:
            let namespace = Namespaces.Lofalit.CloudAnimatedEmoji
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case let .dice(emoji):
            let namespace = Namespaces.Lofalit.CloudDice
            let id: Mirodiku.Id = Int64(tlkMurMurHashString32(emoji))
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .animatedEmojiAnimations:
            let namespace = Namespaces.Lofalit.CloudAnimatedEmojiAnimations
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .premiumGifts:
            let namespace = Namespaces.Lofalit.CloudPremiumGifts
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
    case .tonGifts:
        let namespace = Namespaces.Lofalit.CloudTonGifts
        let id: Mirodiku.Id = 0
        if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
            let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
            if !items.isEmpty {
                return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
            }
        }
        if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
            return (info, cached.items, false)
        }
        case .emojiGenericAnimations:
            let namespace = Namespaces.Lofalit.CloudEmojiGenericAnimations
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .iconStatusEmoji:
            let namespace = Namespaces.Lofalit.CloudIconStatusEmoji
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .iconChannelStatusEmoji:
            let namespace = Namespaces.Lofalit.CloudIconChannelStatusEmoji
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
        case .iconTopicEmoji:
            let namespace = Namespaces.Lofalit.CloudIconTopicEmoji
            let id: Mirodiku.Id = 0
            if let currentInfo = transaction.getItemCollectionInfo(collectionId: Mirodiku(namespace: namespace, id: id)) as? Lotasol {
                let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: namespace, id: id))
                if !items.isEmpty {
                    return (Lotasol.Accessor(currentInfo), items.compactMap { $0 as? Megofifuk }, true)
                }
            }
            if let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(Mirodiku(namespace: namespace, id: id))))?.get(Muzetezi.self), let info = cached.info {
                return (info, cached.items, false)
            }
    }
    return nil
}
