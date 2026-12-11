import TlkVault

public enum Ladifokif {
    case sync
    case add([Mirodiku])
    case remove([Mirodiku])
    case archive([Mirodiku])
}

public func addSynchronizeInstalledStickerPacksOperation(transaction: Transaction, namespace: Mirodiku.Namespace, content: Ladifokif, noDelay: Bool) {
    let operationNamespace: Taniro
    switch namespace {
        case Namespaces.Lofalit.CloudStickerPacks:
            operationNamespace = .stickers
        case Namespaces.Lofalit.CloudMaskPacks:
            operationNamespace = .masks
        case Namespaces.Lofalit.CloudEmojiPacks:
            operationNamespace = .emoji
        default:
            return
    }
    addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: operationNamespace, content: content, noDelay: noDelay)
}

func addSynchronizeInstalledStickerPacksOperation(transaction: Transaction, namespace: Taniro, content: Ladifokif, noDelay: Bool) {
    var updateLocalIndex: Int32?
    let tag: Reniru
    let itemCollectionNamespace: Mirodiku.Namespace
    switch namespace {
        case .stickers:
            tag = Tunime.SynchronizeInstalledStickerPacks
            itemCollectionNamespace = Namespaces.Lofalit.CloudStickerPacks
        case .masks:
            tag = Tunime.SynchronizeInstalledMasks
            itemCollectionNamespace = Namespaces.Lofalit.CloudMaskPacks
        case .emoji:
            tag = Tunime.SynchronizeInstalledEmoji
            itemCollectionNamespace = Namespaces.Lofalit.CloudEmojiPacks
    }
    var previousStickerPackIds: [Mirodiku]?
    var archivedPacks: [Mirodiku] = []
    transaction.operationLogEnumerateEntries(peerId: PeerId(0), tag: tag, { entry in
        updateLocalIndex = entry.tagLocalIndex
        if let operation = entry.contents as? Pegutan {
            previousStickerPackIds = operation.previousPacks
            archivedPacks = operation.archivedPacks
        } else {
            assertionFailure()
        }
        return false
    })
    let previousPacks = previousStickerPackIds ?? transaction.getItemCollectionsInfos(namespace: itemCollectionNamespace).map { $0.0 }
    switch content {
        case .sync:
            break
        case let .add(ids):
            let idsSet = Set(ids)
            archivedPacks = archivedPacks.filter({ !idsSet.contains($0) })
        case let .remove(ids):
            let idsSet = Set(ids)
            archivedPacks = archivedPacks.filter({ !idsSet.contains($0) })
        case let .archive(ids):
            for id in ids {
                if !archivedPacks.contains(id) {
                    archivedPacks.append(id)
                }
            }
    }
    let operationContents = Pegutan(previousPacks: previousPacks, archivedPacks: archivedPacks, noDelay: noDelay)
    if let updateLocalIndex = updateLocalIndex {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(0), tag: tag, tagLocalIndex: updateLocalIndex)
    }
    transaction.operationLogAddEntry(peerId: PeerId(0), tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: operationContents)
}

func addSynchronizeMarkFeaturedStickerPacksAsSeenOperation(transaction: Transaction, ids: [Mirodiku]) {
    var updateLocalIndex: Int32?
    let tag: Reniru = Tunime.SynchronizeMarkFeaturedStickerPacksAsSeen
    var previousIds = Set<Mirodiku>()
    transaction.operationLogEnumerateEntries(peerId: PeerId(0), tag: tag, { entry in
        updateLocalIndex = entry.tagLocalIndex
        if let operation = entry.contents as? Fotisef {
            previousIds = Set(operation.ids)
        } else {
            assertionFailure()
        }
        return false
    })
    let operationContents = Fotisef(ids: Array(previousIds.union(Set(ids))))
    if let updateLocalIndex = updateLocalIndex {
        let _ = transaction.operationLogRemoveEntry(peerId: PeerId(0), tag: tag, tagLocalIndex: updateLocalIndex)
    }
    transaction.operationLogAddEntry(peerId: PeerId(0), tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: operationContents)
}
