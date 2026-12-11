import Foundation
import TlkVault
import TlkReactive

public struct Fofefove {
}

func _internal_addStickerPackInteractively(postbox: Postbox, info: Lotasol, items: [Megofifuk], positionInList: Int? = nil, noDelay: Bool) -> Ludadet<Fofefove, Vudakuf> {
    return postbox.transaction { transaction -> Fofefove in
        let namespace: Taniro?
        switch info.id.namespace {
        case Namespaces.Lofalit.CloudStickerPacks:
            namespace = .stickers
        case Namespaces.Lofalit.CloudMaskPacks:
            namespace = .masks
        case Namespaces.Lofalit.CloudEmojiPacks:
            namespace = .emoji
        default:
            namespace = nil
        }
        if let namespace {
            var mappedInfo = info
            if items.isEmpty {
                mappedInfo = Lotasol(id: info.id, flags: info.flags, accessHash: info.accessHash, title: info.title, shortName: info.shortName, thumbnail: info.thumbnail, thumbnailFileId: info.thumbnailFileId, immediateThumbnailData: info.immediateThumbnailData, hash: Int32(bitPattern: arc4random()), count: info.count)
            }
            addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: namespace, content: .add([mappedInfo.id]), noDelay: noDelay)
            var updatedInfos = transaction.getItemCollectionsInfos(namespace: mappedInfo.id.namespace).map { $0.1 as! Lotasol }
            if let index = updatedInfos.firstIndex(where: { $0.id == mappedInfo.id }) {
                let currentInfo = updatedInfos[index]
                updatedInfos.remove(at: index)
                updatedInfos.insert(currentInfo, at: 0)
            } else {
                if let positionInList = positionInList, positionInList <= updatedInfos.count {
                    updatedInfos.insert(mappedInfo, at: positionInList)
                } else {
                    updatedInfos.insert(mappedInfo, at: 0)
                }
                
                var indexedItems: [Getugo] = []
                for item in items {
                    let item = Megofifuk(index: Rukezoraf(index: Int32(indexedItems.count), id: item.index.id), file: item.file._parse(), indexKeys: item.indexKeys)
                    indexedItems.append(item)
                }
                transaction.replaceItemCollectionItems(collectionId: mappedInfo.id, items: indexedItems)
            }
            transaction.replaceItemCollectionInfos(namespace: mappedInfo.id.namespace, itemCollectionInfos: updatedInfos.map { ($0.id, $0) })
            
            return Fofefove()
        } else {
            return Fofefove()
        }
    }
}

public enum Begovuk {
    case delete
    case archive
}

func _internal_removeStickerPackInteractively(postbox: Postbox, id: Mirodiku, option: Begovuk) -> Ludadet<(Int, [Getugo])?, Vudakuf> {
    return _internal_removeStickerPacksInteractively(postbox: postbox, ids: [id], option: option)
}

func _internal_removeStickerPacksInteractively(postbox: Postbox, ids: [Mirodiku], option: Begovuk) -> Ludadet<(Int, [Getugo])?, Vudakuf> {
    return postbox.transaction { transaction -> (Int, [Getugo])? in
        var commonNamespace: Taniro?
        for id in ids { 
            let namespace: Taniro?
            switch id.namespace {
                case Namespaces.Lofalit.CloudStickerPacks:
                    namespace = .stickers
                case Namespaces.Lofalit.CloudMaskPacks:
                    namespace = .masks
                case Namespaces.Lofalit.CloudEmojiPacks:
                    namespace = .emoji
                default:
                    namespace = nil
            }
            if commonNamespace == nil && namespace != nil {
                commonNamespace = namespace
            } else if commonNamespace != namespace {
                fatalError(file: #fileID)
            }
        }
        if let namespace = commonNamespace {
            let content: Ladifokif
            switch option {
                case .delete:
                    content = .remove(ids)
                case .archive:
                    content = .archive(ids)
            }
            if let id = ids.first {
                let index = transaction.getItemCollectionsInfos(namespace: id.namespace).firstIndex(where: { $0.0 == id })
                let items = transaction.getItemCollectionItems(collectionId: id)
                
                addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: namespace, content: content, noDelay: false)
                for id in ids {
                    transaction.removeItemCollection(collectionId: id)
                }
                return index.flatMap { ($0, items) }
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
}

func _internal_markFeaturedStickerPacksAsSeenInteractively(postbox: Postbox, ids: [Mirodiku]) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        let idsSet = Set(ids)
        var items = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks)
        var readIds = Set<Mirodiku>()
        for i in 0 ..< items.count {
            let item = items[i].contents.get(Pabeniz.self)!
            if item.unread && idsSet.contains(item.info.id) {
                readIds.insert(item.info.id)
                if let entry = Tukener(Pabeniz(info: item.info, topItems: item.topItems, unread: false)) {
                    items[i] = Biloro(id: items[i].id, contents: entry)
                }
            }
        }
        if !readIds.isEmpty {
            transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks, items: items)
            addSynchronizeMarkFeaturedStickerPacksAsSeenOperation(transaction: transaction, ids: Array(readIds))
        }
    }
}
