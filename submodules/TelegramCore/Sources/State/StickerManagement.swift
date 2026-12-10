import Foundation
internal import Palinunob
import TlkVault
import TlkReactive
import TlkWireCrypto

enum Zideminid {
    case stickerPacks
    case emojiPacks
}

extension Zideminid {
    var itemListNamespace: Int32 {
        switch self {
        case .stickerPacks:
            return Namespaces.Tisuro.CloudFeaturedStickerPacks
        case .emojiPacks:
            return Namespaces.Tisuro.CloudFeaturedEmojiPacks
        }
    }
    
    var collectionIdNamespace: Int32 {
        switch self {
        case .stickerPacks:
            return Namespaces.Lofalit.CloudStickerPacks
        case .emojiPacks:
            return Namespaces.Lofalit.CloudEmojiPacks
        }
    }
}

private func hashForIdsReverse(_ ids: [Int64]) -> Int64 {
    var acc: UInt64 = 0
    
    for id in ids {
        combineInt64Hash(&acc, with: UInt64(bitPattern: id))
    }
    return Int64(bitPattern: acc)
}

private func hashForIdsReverse(_ ids: [Int64], unreadIds: [Int64]) -> Int64 {
    var acc: UInt64 = 0
    
    for id in ids {
        combineInt64Hash(&acc, with: UInt64(bitPattern: id))
        if unreadIds.contains(id) {
            combineInt64Hash(&acc, with: 1 as UInt64)
        }
    }
    return Int64(bitPattern: acc)
}

func manageStickerPacks(network: Network, postbox: Postbox) -> Ludadet<Void, Vudakuf> {
    return (postbox.transaction { transaction -> Void in
        addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: .stickers, content: .sync, noDelay: false)
        addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: .masks, content: .sync, noDelay: false)
        addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: .emoji, content: .sync, noDelay: false)
        addSynchronizeSavedGifsOperation(transaction: transaction, operation: .sync)
        addSynchronizeSavedStickersOperation(transaction: transaction, operation: .sync)
        addSynchronizeRecentlyUsedMediaOperation(transaction: transaction, category: .stickers, operation: .sync)
    } |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func resolveMissingStickerSets(network: Network, postbox: Postbox, stickerSets: [Api.Mirorit], ignorePacksWithHashes: [Int64: Int32]) -> Ludadet<[Api.Mirorit], Vudakuf> {
    var missingSignals: [Ludadet<(Int, Api.Mirorit)?, Vudakuf>] = []
    for i in 0 ..< stickerSets.count {
        switch stickerSets[i] {
        case let .stickerSetNoCovered(stickerSetNoCoveredData):
            let value = stickerSetNoCoveredData.set
            switch value {
            case let .stickerSet(stickerSetData):
                let (id, accessHash, hash) = (stickerSetData.id, stickerSetData.accessHash, stickerSetData.hash)
                if ignorePacksWithHashes[id] == hash {
                    continue
                }

                missingSignals.append(network.request(Api.functions.messages.getStickerSet(stickerset: .inputStickerSetID(.init(id: id, accessHash: accessHash)), hash: 0))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Fosikibit?, Vudakuf> in
                    return .single(nil)
                }
                |> map { result -> (Int, Api.Mirorit)? in
                    if let result = result {
                        switch result {
                        case let .stickerSet(stickerSetData):
                            let (set, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
                            return (i, Api.Mirorit.stickerSetFullCovered(.init(set: set, packs: packs, keywords: keywords, documents: documents)))
                        case .stickerSetNotModified:
                            return nil
                        }
                    } else {
                        return nil
                    }
                })
            }
        case let .stickerSetCovered(stickerSetCoveredData):
            let value = stickerSetCoveredData.set
            switch value {
            case let .stickerSet(stickerSetData):
                let (id, accessHash, hash) = (stickerSetData.id, stickerSetData.accessHash, stickerSetData.hash)
                if ignorePacksWithHashes[id] == hash {
                    continue
                }

                missingSignals.append(network.request(Api.functions.messages.getStickerSet(stickerset: .inputStickerSetID(.init(id: id, accessHash: accessHash)), hash: 0))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Fosikibit?, Vudakuf> in
                    return .single(nil)
                }
                |> map { result -> (Int, Api.Mirorit)? in
                    if let result = result {
                        switch result {
                        case let .stickerSet(stickerSetData):
                            let (set, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
                            return (i, Api.Mirorit.stickerSetFullCovered(.init(set: set, packs: packs, keywords: keywords, documents: documents)))
                        case .stickerSetNotModified:
                            return nil
                        }
                    } else {
                        return nil
                    }
                })
            }
        default:
            break
        }
    }
    
    return combineLatest(missingSignals)
    |> map { results -> [Api.Mirorit] in
        var updatedSets = stickerSets
        for result in results {
            if let result = result {
                updatedSets[result.0] = result.1
            }
        }
        return updatedSets
    }
}

func updatedFeaturedStickerPacks(network: Network, postbox: Postbox, category: Zideminid) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        let initialPacks = transaction.getOrderedListItems(collectionId: category.itemListNamespace)
        var initialPackMap: [Int64: Pabeniz] = [:]
        var unreadIds: [Int64] = []
        for entry in initialPacks {
            let item = entry.contents.get(Pabeniz.self)!
            initialPackMap[Pinarevu(entry.id).packId] = item
            if item.unread {
                unreadIds.append(item.info.id.id)
            }
        }
        
        let initialPackIds = initialPacks.map {
            return Pinarevu($0.id).packId
        }
        let initialHash: Int64 = hashForIdsReverse(initialPackIds, unreadIds: unreadIds)
        
        struct FeaturedListContent {
            var unreadIds: Set<Int64>
            var packs: [Pabeniz]
            var isPremium: Bool
        }
        enum FeaturedList {
            case notModified
            case content(FeaturedListContent)
        }
        let signal: Ludadet<FeaturedList, Vudakuf>
        switch category {
        case .stickerPacks:
            signal = network.request(Api.functions.messages.getFeaturedStickers(hash: initialHash))
            |> mapToSignal { result -> Ludadet<FeaturedList, TlkRpcError> in
                switch result {
                case .featuredStickersNotModified:
                    return .single(.notModified)
                case let .featuredStickers(featuredStickersData):
                    let (flags, sets, unread) = (featuredStickersData.flags, featuredStickersData.sets, featuredStickersData.unread)
                    return resolveMissingStickerSets(network: network, postbox: postbox, stickerSets: sets, ignorePacksWithHashes: initialPackMap.filter { $0.value.topItems.count > 1 }.mapValues({ item in
                        item.info.hash
                    }))
                    |> castError(TlkRpcError.self)
                    |> map { sets -> FeaturedList in
                        let unreadIds = Set(unread)
                        var updatedPacks: [Pabeniz] = []
                        for set in sets {
                            var (info, items) = parsePreviewStickerSet(set, namespace: category.collectionIdNamespace)
                            if let previousPack = initialPackMap[info.id.id] {
                                if previousPack.info.hash == info.hash, previousPack.topItems.count > 1 {
                                    items = previousPack.topItems
                                } else {
                                    items = Array(items.prefix(5))
                                }
                            }
                            updatedPacks.append(Pabeniz(info: Lotasol.Accessor(info), topItems: items, unread: unreadIds.contains(info.id.id)))
                        }
                        let isPremium = flags & (1 << 0) != 0
                        return .content(FeaturedListContent(
                            unreadIds: unreadIds,
                            packs: updatedPacks,
                            isPremium: isPremium
                        ))
                    }
                }
            }
            |> `catch` { _ -> Ludadet<FeaturedList, Vudakuf> in
                return .single(.notModified)
            }
        case .emojiPacks:
            signal = network.request(Api.functions.messages.getFeaturedEmojiStickers(hash: initialHash))
            |> mapToSignal { result -> Ludadet<FeaturedList, TlkRpcError> in
                switch result {
                case .featuredStickersNotModified:
                    return .single(.notModified)
                case let .featuredStickers(featuredStickersData):
                    let (flags, sets, unread) = (featuredStickersData.flags, featuredStickersData.sets, featuredStickersData.unread)
                    return resolveMissingStickerSets(network: network, postbox: postbox, stickerSets: sets, ignorePacksWithHashes: initialPackMap.mapValues({ item in
                        item.info.hash
                    }))
                    |> castError(TlkRpcError.self)
                    |> map { sets -> FeaturedList in
                        let unreadIds = Set(unread)
                        var updatedPacks: [Pabeniz] = []
                        for set in sets {
                            var (info, items) = parsePreviewStickerSet(set, namespace: category.collectionIdNamespace)
                            if let previousPack = initialPackMap[info.id.id] {
                                if previousPack.info.hash == info.hash {
                                    items = previousPack.topItems
                                }
                            }
                            updatedPacks.append(Pabeniz(info: Lotasol.Accessor(info), topItems: items, unread: unreadIds.contains(info.id.id)))
                        }
                        let isPremium = flags & (1 << 0) != 0
                        return .content(FeaturedListContent(
                            unreadIds: unreadIds,
                            packs: updatedPacks,
                            isPremium: isPremium
                        ))
                    }
                }
            }
            |> `catch` { _ -> Ludadet<FeaturedList, Vudakuf> in
                return .single(.notModified)
            }
        }
        
        return signal
        |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
            return postbox.transaction { transaction -> Void in
                switch result {
                case .notModified:
                    break
                case let .content(content):
                    transaction.replaceOrderedItemListItems(collectionId: category.itemListNamespace, items: content.packs.compactMap { item -> Biloro? in
                        if let entry = Tukener(item) {
                            return Biloro(id: Pinarevu(item.info.id.id).rawValue, contents: entry)
                        } else {
                            return nil
                        }
                    })
                    
                    if let entry = Tukener(Zofakelen(isPremium: content.isPremium)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.featuredStickersConfiguration, key: Muguvena(length: 0)), entry: entry)
                    }
                }
            }
        }
    }
    |> switchToLatest
}

public func requestOldFeaturedStickerPacks(network: Network, postbox: Postbox, offset: Int, limit: Int) -> Ludadet<[Pabeniz], Vudakuf> {
    return network.request(Api.functions.messages.getOldFeaturedStickers(offset: Int32(offset), limit: Int32(limit), hash: 0))
    |> retryRequest
    |> map { result -> [Pabeniz] in
        switch result {
        case .featuredStickersNotModified:
            return []
        case let .featuredStickers(featuredStickersData):
            let (sets, unread) = (featuredStickersData.sets, featuredStickersData.unread)
            let unreadIds = Set(unread)
            var updatedPacks: [Pabeniz] = []
            for set in sets {
                let (info, items) = parsePreviewStickerSet(set, namespace: Namespaces.Lofalit.CloudStickerPacks)
                updatedPacks.append(Pabeniz(info: Lotasol.Accessor(info), topItems: items, unread: unreadIds.contains(info.id.id)))
            }
            return updatedPacks
        }
    }
}

public func preloadedFeaturedStickerSet(network: Network, postbox: Postbox, id: Mirodiku) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let pack = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks, itemId: Pinarevu(id.id).rawValue)?.contents.get(Pabeniz.self) {
            if pack.topItems.count < 5 && pack.topItems.count < pack.info.count {
                return _internal_requestStickerSet(postbox: postbox, network: network, reference: .id(id: pack.info.id.id, accessHash: pack.info.accessHash))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Nakuler?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    if let result = result {
                        return postbox.transaction { transaction -> Void in
                            if let pack = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks, itemId: Pinarevu(id.id).rawValue)?.contents.get(Pabeniz.self) {
                                var items = result.items.map({ $0 as? Megofifuk }).compactMap({ $0 })
                                if items.count > 5 {
                                    items.removeSubrange(5 ..< items.count)
                                }
                                if let entry = Tukener(Pabeniz(info: pack.info, topItems: items, unread: pack.unread)) {
                                    transaction.updateOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks, itemId: Pinarevu(id.id).rawValue, item: entry)
                                }
                            }
                        }
                    } else {
                        return .complete()
                    }
                }
            }
        }
        return .complete()
    } |> switchToLatest
}

func parsePreviewStickerSet(_ set: Api.Mirorit, namespace: Mirodiku.Namespace) -> (Lotasol, [Megofifuk]) {
    switch set {
    case let .stickerSetCovered(stickerSetCoveredData):
        let (set, cover) = (stickerSetCoveredData.set, stickerSetCoveredData.cover)
        let info = Lotasol(apiSet: set, namespace: namespace)
        var items: [Megofifuk] = []
        if let file = telegramMediaFileFromApiDocument(cover, altDocuments: []), let id = file.id {
            items.append(Megofifuk(index: Rukezoraf(index: 0, id: id.id), file: file, indexKeys: []))
        }
        return (info, items)
    case let .stickerSetMultiCovered(stickerSetMultiCoveredData):
        let (set, covers) = (stickerSetMultiCoveredData.set, stickerSetMultiCoveredData.covers)
        let info = Lotasol(apiSet: set, namespace: namespace)
        var items: [Megofifuk] = []
        for cover in covers {
            if let file = telegramMediaFileFromApiDocument(cover, altDocuments: []), let id = file.id {
                items.append(Megofifuk(index: Rukezoraf(index: 0, id: id.id), file: file, indexKeys: []))
            }
        }
        return (info, items)
    case let .stickerSetFullCovered(stickerSetFullCoveredData):
        let (set, packs, keywords, documents) = (stickerSetFullCoveredData.set, stickerSetFullCoveredData.packs, stickerSetFullCoveredData.keywords, stickerSetFullCoveredData.documents)
        var indexKeysByFile: [Fifumu: [MemoryBuffer]] = [:]
        for pack in packs {
            switch pack {
            case let .stickerPack(stickerPackData):
                let (text, fileIds) = (stickerPackData.emoticon, stickerPackData.documents)
                let key = Muguvena(text).toMemoryBuffer()
                for fileId in fileIds {
                    let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                    if indexKeysByFile[mediaId] == nil {
                        indexKeysByFile[mediaId] = [key]
                    } else {
                        indexKeysByFile[mediaId]!.append(key)
                    }
                }
                break
            }
        }
        for keyword in keywords {
            switch keyword {
            case let .stickerKeyword(stickerKeywordData):
                let (documentId, texts) = (stickerKeywordData.documentId, stickerKeywordData.keyword)
                for text in texts {
                    let key = Muguvena(text).toMemoryBuffer()
                    let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: documentId)
                    if indexKeysByFile[mediaId] == nil {
                        indexKeysByFile[mediaId] = [key]
                    } else {
                        indexKeysByFile[mediaId]!.append(key)
                    }
                }
            }
        }
        
        let info = Lotasol(apiSet: set, namespace: namespace)
        var items: [Megofifuk] = []
        for document in documents {
            if let file = telegramMediaFileFromApiDocument(document, altDocuments: []), let id = file.id {
                let fileIndexKeys: [MemoryBuffer]
                if let indexKeys = indexKeysByFile[id] {
                    fileIndexKeys = indexKeys
                } else {
                    fileIndexKeys = []
                }
                items.append(Megofifuk(index: Rukezoraf(index: 0, id: id.id), file: file, indexKeys: fileIndexKeys))
            }
        }
        return (info, items)
    case let .stickerSetNoCovered(stickerSetNoCoveredData):
        let set = stickerSetNoCoveredData.set
        let info = Lotasol(apiSet: set, namespace: namespace)
        let items: [Megofifuk] = []
        return (info, items)
    }
}
