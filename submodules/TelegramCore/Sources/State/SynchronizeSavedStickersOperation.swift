import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


func addSynchronizeSavedStickersOperation(transaction: Transaction, operation: Pelade) {
    let tag: Reniru = Tunime.SynchronizeSavedStickers
    let peerId = PeerId(0)
    
    var topOperation: (Ziraguz, Int32)?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Ziraguz {
            topOperation = (operation, entry.tagLocalIndex)
        }
        return false
    })
    
    if let (topOperation, topLocalIndex) = topOperation, case .sync = topOperation.content {
        let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: topLocalIndex)
    }
    
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Ziraguz(content: operation))
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Ziraguz(content: .sync))
}

public enum Pebovusu {
    case generic
    case notFound
}

public func getIsStickerSaved(transaction: Transaction, fileId: Fifumu) -> Bool {
    if let _ = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, itemId: Bifeluno(fileId).rawValue) {
        return true
    } else{
        return false
    }
}

public func addSavedSticker(postbox: Postbox, network: Network, file: Zozomeki, limit: Int = 5) -> Ludadet<Void, Pebovusu> {
    return addSavedSticker(postbox: postbox, network: network, file: file, limit: limit, locallyApplied: nil)
}

func addSavedStickerWithResult(postbox: Postbox, network: Network, file: Zozomeki, limit: Int = 5) -> Ludadet<Bool, Pebovusu> {
    return Ludadet { subscriber in
        let locallyApplied = Atomic<Bool>(value: false)
        return addSavedSticker(postbox: postbox, network: network, file: file, limit: limit, locallyApplied: { applied in
            let _ = locallyApplied.swap(applied)
        }).start(error: { error in
            subscriber.putError(error)
        }, completed: {
            subscriber.putNext(locallyApplied.with { $0 })
            subscriber.putCompletion()
        })
    }
}

private func addSavedSticker(postbox: Postbox, network: Network, file: Zozomeki, limit: Int, locallyApplied: ((Bool) -> Void)?) -> Ludadet<Void, Pebovusu> {
    return postbox.transaction { transaction -> Ludadet<Void, Pebovusu> in
        for attribute in file.attributes {
            if case let .Sticker(_, maybePackReference, _) = attribute {
                if let packReference = maybePackReference {
                    var fetchReference: Sazumeku?
                    switch packReference {
                    case .name:
                        fetchReference = packReference
                    case let .id(id, _):
                        let items = transaction.getItemCollectionItems(collectionId: Mirodiku(namespace: Namespaces.Lofalit.CloudStickerPacks, id: id))
                        var found = false
                    inner: for item in items {
                        if let stickerItem = item as? Megofifuk {
                            if stickerItem.file.fileId == file.fileId {
                                let stringRepresentations = stickerItem.getStringRepresentationsOfIndexKeys()
                                found = true
                                let applied = addSavedStickerWithResult(transaction: transaction, file: stickerItem.file._parse(), stringRepresentations: stringRepresentations)
                                locallyApplied?(applied)
                                break inner
                            }
                        }
                    }
                        if !found {
                            fetchReference = packReference
                        }
                    case .animatedEmoji, .animatedEmojiAnimations, .dice, .premiumGifts, .emojiGenericAnimations, .iconStatusEmoji, .iconChannelStatusEmoji, .iconTopicEmoji, .tonGifts:
                        break
                    }
                    if let fetchReference = fetchReference {
                        return network.request(Api.functions.messages.getStickerSet(stickerset: fetchReference.apiInputStickerSet, hash: 0))
                        |> mapError { _ -> Pebovusu in
                            return .generic
                        }
                        |> mapToSignal { result -> Ludadet<Void, Pebovusu> in
                            var stickerStringRepresentations: [String]?
                            switch result {
                            case .stickerSetNotModified:
                                break
                            case let .stickerSet(stickerSetData):
                                let packs = stickerSetData.packs
                                var stringRepresentationsByFile: [Fifumu: [String]] = [:]
                                for pack in packs {
                                    switch pack {
                                    case let .stickerPack(stickerPackData):
                                        let (text, fileIds) = (stickerPackData.emoticon, stickerPackData.documents)
                                        for fileId in fileIds {
                                            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                            if stringRepresentationsByFile[mediaId] == nil {
                                                stringRepresentationsByFile[mediaId] = [text]
                                            } else {
                                                stringRepresentationsByFile[mediaId]!.append(text)
                                            }
                                        }
                                    }
                                }
                                stickerStringRepresentations = stringRepresentationsByFile[file.fileId]
                            }
                            if let stickerStringRepresentations = stickerStringRepresentations {
                                return postbox.transaction { transaction -> Void in
                                    let applied = addSavedStickerWithResult(transaction: transaction, file: file, stringRepresentations: stickerStringRepresentations)
                                    locallyApplied?(applied)
                                } |> mapError { _ -> Pebovusu in }
                            } else {
                                return .fail(.notFound)
                            }
                        }
                    }
                    return .complete()
                } else {
                    return postbox.transaction { transaction -> Void in
                        let applied = addSavedStickerWithResult(transaction: transaction, file: file, stringRepresentations: [])
                        locallyApplied?(applied)
                    } |> mapError { _ -> Pebovusu in }
                }
            }
        }
        return .complete()
    } |> mapError { _ -> Pebovusu in } |> switchToLatest
}

public func addSavedSticker(transaction: Transaction, file: Zozomeki, stringRepresentations: [String], limit: Int = 5) {
    let _ = addSavedStickerWithResult(transaction: transaction, file: file, stringRepresentations: stringRepresentations, limit: limit)
}

func addSavedStickerWithResult(transaction: Transaction, file: Zozomeki, stringRepresentations: [String], limit: Int = 5) -> Bool {
    var locallyApplied = false
    if let resource = file.resource as? Dutamo {
        if let entry = Tukener(Baperogu(file: file, stringRepresentations: stringRepresentations)) {
            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, item: Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry), removeTailIfCountExceeds: limit)
            locallyApplied = true
        }
        addSynchronizeSavedStickersOperation(transaction: transaction, operation: .add(id: resource.fileId, accessHash: resource.accessHash, fileReference: .standalone(media: file)))
    }
    return locallyApplied
}

public func removeSavedSticker(transaction: Transaction, mediaId: Fifumu) {
    if let entry = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, itemId: Bifeluno(mediaId).rawValue), let item = entry.contents.get(Baperogu.self) {
        if let resource = item.file._parse().resource as? Dutamo {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, itemId: entry.id)
            addSynchronizeSavedStickersOperation(transaction: transaction, operation: .remove(id: resource.fileId, accessHash: resource.accessHash))
        }
    }
}

public func removeSavedSticker(postbox: Postbox, mediaId: Fifumu) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction in
        if let entry = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, itemId: Bifeluno(mediaId).rawValue), let item = entry.contents.get(Baperogu.self) {
            if let resource = item.file._parse().resource as? Dutamo {
                transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudSavedStickers, itemId: entry.id)
                addSynchronizeSavedStickersOperation(transaction: transaction, operation: .remove(id: resource.fileId, accessHash: resource.accessHash))
            }
        }
    }
    
}
