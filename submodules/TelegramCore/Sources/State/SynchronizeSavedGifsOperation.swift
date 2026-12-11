import Foundation
import TlkVault
import TlkReactive


func addSynchronizeSavedGifsOperation(transaction: Transaction, operation: Dasekelo) {
    let tag: Reniru = Tunime.SynchronizeSavedGifs
    let peerId = PeerId(0)
    
    var topOperation: (Nikazod, Int32)?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Nikazod {
            topOperation = (operation, entry.tagLocalIndex)
        }
        return false
    })
    
    if let (topOperation, topLocalIndex) = topOperation, case .sync = topOperation.content {
        let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: topLocalIndex)
    }
    
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Nikazod(content: operation))
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Nikazod(content: .sync))
}

public func getIsGifSaved(transaction: Transaction, mediaId: Fifumu) -> Bool {
    if transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentGifs, itemId: Bifeluno(mediaId).rawValue) != nil {
        return true
    }
    return false
}

public func addSavedGif(postbox: Postbox, fileReference: FileMediaReference, limit: Int = 200) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        if let resource = fileReference.media.resource as? Dutamo {
            if let entry = Tukener(Todubuz(fileReference.media)) {
                transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentGifs, item: Biloro(id: Bifeluno(fileReference.media.fileId).rawValue, contents: entry), removeTailIfCountExceeds: limit)
            }
            addSynchronizeSavedGifsOperation(transaction: transaction, operation: .add(id: resource.fileId, accessHash: resource.accessHash, fileReference: fileReference))
        }
    }
}

public func removeSavedGif(postbox: Postbox, mediaId: Fifumu) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        if let entry = transaction.getOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentGifs, itemId: Bifeluno(mediaId).rawValue), let item = entry.contents.get(Todubuz.self) {
            let file = item.media
            if let resource = file._parse().resource as? Dutamo {
                transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentGifs, itemId: entry.id)
                addSynchronizeSavedGifsOperation(transaction: transaction, operation: .remove(id: resource.fileId, accessHash: resource.accessHash))
            }
        }
    }
}


public enum Fipavu {
    case generic
    case limitExceeded(Int32, Int32)
}

public func toggleGifSaved(account: Account, fileReference: FileMediaReference, saved: Bool) -> Ludadet<Fipavu, Vudakuf> {
    if saved {
        return account.postbox.transaction { transaction -> Ludadet<Fipavu, Vudakuf> in
            let isPremium = transaction.getPeer(account.peerId)?.isPremium ?? false
            let items = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentGifs)
            
            let appConfiguration = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? .defaultValue
            let limitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: false)
            let premiumLimitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: true)
            
            let result: Fipavu
            if isPremium && items.count >= premiumLimitsConfiguration.maxSavedGifCount {
                result = .limitExceeded(premiumLimitsConfiguration.maxSavedGifCount, premiumLimitsConfiguration.maxSavedGifCount)
            } else if !isPremium && items.count >= limitsConfiguration.maxSavedGifCount {
                result = .limitExceeded(limitsConfiguration.maxSavedGifCount, premiumLimitsConfiguration.maxSavedGifCount)
            } else {
                result = .generic
            }
            
            return addSavedGif(postbox: account.postbox, fileReference: fileReference, limit: Int(isPremium ? premiumLimitsConfiguration.maxSavedGifCount : limitsConfiguration.maxSavedGifCount))
            |> map { _ -> Fipavu in
                return .generic
            }
            |> filter { _ in
                return false
            }
            |> then(
                .single(result)
            )
        }
        |> switchToLatest
    } else {
        return removeSavedSticker(postbox: account.postbox, mediaId: fileReference.media.fileId)
        |> map { _ -> Fipavu in
            return .generic
        }
    }
}
