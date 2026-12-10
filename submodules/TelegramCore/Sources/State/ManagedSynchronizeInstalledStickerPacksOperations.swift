import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

private final class Posorugo {
    var operationDisposables: [Int32: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.peerId) {
                hasRunningOperationForPeerId.insert(entry.peerId)
                validMergedIndices.insert(entry.mergedIndex)
                
                if self.operationDisposables[entry.mergedIndex] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.mergedIndex] = disposable
                }
            }
        }
        
        var removeMergedIndices: [Int32] = []
        for (mergedIndex, disposable) in self.operationDisposables {
            if !validMergedIndices.contains(mergedIndex) {
                removeMergedIndices.append(mergedIndex)
                disposeOperations.append(disposable)
            }
        }
        
        for mergedIndex in removeMergedIndices {
            self.operationDisposables.removeValue(forKey: mergedIndex)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Pegutan  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
        } |> switchToLatest
}

func managedSynchronizeInstalledStickerPacksOperations(postbox: Postbox, network: Network, stateManager: Titizin, namespace: Taniro) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let tag: Reniru
        switch namespace {
            case .stickers:
                tag = Tunime.SynchronizeInstalledStickerPacks
            case .masks:
                tag = Tunime.SynchronizeInstalledMasks
            case .emoji:
                tag = Tunime.SynchronizeInstalledEmoji
        }
        
        let helper = Atomic<Posorugo>(value: Posorugo())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Pegutan {
                            return stateManager.isUpdating
                            |> filter { !$0 }
                            |> take(1)
                            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                                return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
                                    return synchronizeInstalledStickerPacks(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, namespace: namespace, operation: operation)
                                }
                                |> switchToLatest
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
                })
                
                disposable.set((signal |> delay(0.0, queue: Tafomefe.concurrentDefaultQueue())).start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

private func hashForStickerPackInfos(_ infos: [Lotasol]) -> Int64 {
    var acc: UInt64 = 0
    
    for info in infos {
        combineInt64Hash(&acc, with: UInt64(bitPattern: Int64(info.hash)))
    }
    
    return finalizeInt64Hash(acc)
}

private enum Miraru {
    case restart
    case done
    case frozen
}

private func fetchStickerPack(network: Network, info: Lotasol) -> Ludadet<(Lotasol, [Getugo]), Vudakuf> {
    return network.request(Api.functions.messages.getStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash)), hash: 0))
    |> map { result -> (Lotasol, [Getugo]) in
        var items: [Getugo] = []
        var updatedInfo = info
        switch result {
        case .stickerSetNotModified:
            break
        case let .stickerSet(stickerSetData):
            let (stickerSet, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
            updatedInfo = Lotasol(apiSet: stickerSet, namespace: info.id.namespace)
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
            
            for apiDocument in documents {
                if let file = telegramMediaFileFromApiDocument(apiDocument, altDocuments: []), let id = file.id {
                    let fileIndexKeys: [MemoryBuffer]
                    if let indexKeys = indexKeysByFile[id] {
                        fileIndexKeys = indexKeys
                    } else {
                        fileIndexKeys = []
                    }
                    items.append(Megofifuk(index: Rukezoraf(index: Int32(items.count), id: id.id), file: file, indexKeys: fileIndexKeys))
                }
            }
            break
        }
        return (updatedInfo, items)
    }
    |> `catch` { _ -> Ludadet<(Lotasol, [Getugo]), Vudakuf> in
        return .single((info, []))
    }
}

private func resolveStickerPacks(network: Network, remoteInfos: [Mirodiku: (Lotasol, Bool)], localInfos: [Mirodiku: Lotasol]) -> Ludadet<[Mirodiku: [Getugo]], Vudakuf> {
    var signals: [Ludadet<(Mirodiku, [Getugo]), Vudakuf>] = []
    for (id, remoteInfoAndIsStale) in remoteInfos {
        let (remoteInfo, isStale) = remoteInfoAndIsStale
        let localInfo = localInfos[id]
        if localInfo == nil || localInfo!.hash != remoteInfo.hash || isStale {
            signals.append(fetchStickerPack(network: network, info: remoteInfo)
            |> map { (info, items) in
                return (info.id, items)
            })
        }
    }
    return combineLatest(signals)
        |> map { result -> [Mirodiku: [Getugo]] in
            var dict: [Mirodiku: [Getugo]] = [:]
            for (id, items) in result {
                dict[id] = items
            }
            return dict
        }
}

private struct Giridotu {
    var ids: Set<Mirodiku>
    var archivedCount: Int
    
    init(ids: Set<Mirodiku>, archivedCount: Int) {
        self.ids = ids
        self.archivedCount = archivedCount
    }
}

private func installRemoteStickerPacks(network: Network, infos: [Lotasol]) -> Ludadet<Giridotu, Vudakuf> {
    var signals: [Ludadet<Giridotu, Vudakuf>] = []
    for info in infos {
        let install = network.request(Api.functions.messages.installStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash)), archived: .boolFalse))
        |> map { result -> Giridotu in
            switch result {
            case .stickerSetInstallResultSuccess:
                return Giridotu(ids: Set(), archivedCount: 0)
            case let .stickerSetInstallResultArchive(stickerSetInstallResultArchiveData):
                let archivedSets = stickerSetInstallResultArchiveData.sets
                var archivedIds = Set<Mirodiku>()
                for archivedSet in archivedSets {
                    switch archivedSet {
                    case let .stickerSetCovered(stickerSetCoveredData):
                        let set = stickerSetCoveredData.set
                        archivedIds.insert(Lotasol(apiSet: set, namespace: info.id.namespace).id)
                    case let .stickerSetMultiCovered(stickerSetMultiCoveredData):
                        let set = stickerSetMultiCoveredData.set
                        archivedIds.insert(Lotasol(apiSet: set, namespace: info.id.namespace).id)
                    case let .stickerSetFullCovered(stickerSetFullCoveredData):
                        let set = stickerSetFullCoveredData.set
                        archivedIds.insert(Lotasol(apiSet: set, namespace: info.id.namespace).id)
                    case let .stickerSetNoCovered(stickerSetNoCoveredData):
                        let set = stickerSetNoCoveredData.set
                        archivedIds.insert(Lotasol(apiSet: set, namespace: info.id.namespace).id)
                    }
                }
                return Giridotu(ids: archivedIds, archivedCount: archivedIds.count)
            }
        }
        |> `catch` { _ -> Ludadet<Giridotu, Vudakuf> in
            return .single(Giridotu(ids: Set(), archivedCount: 0))
        }
        signals.append(install)
    }
    return combineLatest(signals)
    |> map { results -> Giridotu in
        var result = Giridotu(ids: Set(), archivedCount: 0)
        for resultValue in results {
            result.ids.formUnion(resultValue.ids)
            result.archivedCount += resultValue.archivedCount
        }
        return result
    }
}

private func removeRemoteStickerPacks(network: Network, infos: [Lotasol]) -> Ludadet<Void, Vudakuf> {
    if infos.count > 0 {
        if infos.count > 1 {
            return network.request(Api.functions.messages.toggleStickerSets(flags: 1 << 0, stickersets: infos.map { .inputStickerSetID(.init(id: $0.id.id, accessHash: $0.accessHash)) }))
            |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                return .single(Void())
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .single(Void())
            }
        } else if let info = infos.first {
            return network.request(Api.functions.messages.uninstallStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash))))
            |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                return .single(Void())
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .single(Void())
            }
        }
    }
    return .single(Void())
}

private func archiveRemoteStickerPacks(network: Network, infos: [Lotasol]) -> Ludadet<Void, Vudakuf> {
    if infos.count > 0 {
        if infos.count > 1 {
            return network.request(Api.functions.messages.toggleStickerSets(flags: 1 << 1, stickersets: infos.map { .inputStickerSetID(.init(id: $0.id.id, accessHash: $0.accessHash)) }))
            |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                return .single(Void())
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .single(Void())
            }
        } else if let info = infos.first {
            return network.request(Api.functions.messages.installStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash)), archived: .boolTrue))
            |> mapToSignal { _ -> Ludadet<Void, TlkRpcError> in
                return .single(Void())
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .single(Void())
            }
        }
    }
    return .single(Void())
}

private func reorderRemoteStickerPacks(network: Network, namespace: Taniro, ids: [Mirodiku]) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    switch namespace {
        case .stickers:
            break
        case .masks:
            flags |= (1 << 0)
        case .emoji:
            flags |= (1 << 1)
    }
    return network.request(Api.functions.messages.reorderStickerSets(flags: flags, order: ids.map { $0.id }))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
        }
}

private func synchronizeInstalledStickerPacks(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, namespace: Taniro, operation: Pegutan) -> Ludadet<Void, Vudakuf> {
    let collectionNamespace: Mirodiku.Namespace
    switch namespace {
    case .stickers:
        collectionNamespace = Namespaces.Lofalit.CloudStickerPacks
    case .masks:
        collectionNamespace = Namespaces.Lofalit.CloudMaskPacks
    case .emoji:
        collectionNamespace = Namespaces.Lofalit.CloudEmojiPacks
    }
    
    let localCollectionInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
    let localStateCollectionOrder = localCollectionInfos.map({ $0.id })
    let localPreviousStateCollectionOrder = operation.previousPacks
    
    if localStateCollectionOrder == localPreviousStateCollectionOrder {
        return continueSynchronizeInstalledStickerPacks(
            transaction: transaction,
            postbox: postbox,
            network: network,
            stateManager: stateManager,
            namespace: namespace,
            operation: operation
        )
    }
    
    let locallyAddedInfos = localCollectionInfos.filter { !localPreviousStateCollectionOrder.contains($0.id) }
    
    if locallyAddedInfos.isEmpty {
        return continueSynchronizeInstalledStickerPacks(
            transaction: transaction,
            postbox: postbox,
            network: network,
            stateManager: stateManager,
            namespace: namespace,
            operation: operation
        )
    }
    
    var fetchSignals: [Ludadet<(Lotasol, [Getugo]), Vudakuf>] = []
    for info in locallyAddedInfos {
        fetchSignals.append(fetchStickerPack(network: network, info: info))
    }
    let fetchedPacks = combineLatest(fetchSignals)
    
    return fetchedPacks
    |> mapToSignal { fetchedPacks -> Ludadet<Void, Vudakuf> in
        return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
            var currentInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
            for (info, items) in fetchedPacks {
                if let index = currentInfos.firstIndex(where: { $0.id == info.id }) {
                    currentInfos[index] = info
                    transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
                }
            }
            transaction.replaceItemCollectionInfos(namespace: collectionNamespace, itemCollectionInfos: currentInfos.map { ($0.id, $0) })
            
            return continueSynchronizeInstalledStickerPacks(
                transaction: transaction,
                postbox: postbox,
                network: network,
                stateManager: stateManager,
                namespace: namespace,
                operation: operation
            )
        }
        |> switchToLatest
    }
}

/*#if DEBUG

func debugFetchAllStickers(account: Account) -> Ludadet<Never, Vudakuf> {
    let orderedItemListCollectionIds: [Int32] = [Namespaces.Tisuro.CloudSavedStickers]
    let namespaces: [Mirodiku.Namespace] = [Namespaces.Lofalit.CloudStickerPacks]
    let stickerItems: Ludadet<[Zozomeki], Vudakuf> = account.postbox.itemCollectionsView(orderedItemListCollectionIds: orderedItemListCollectionIds, namespaces: namespaces, aroundIndex: nil, count: 10000000)
    |> map { view -> [Zozomeki] in
        var files: [Zozomeki] = []
        for entry in view.entries {
            guard let item = entry.item as? Megofifuk else {
                continue
            }
            if !item.file.isAnimatedSticker {
                continue
            }
            files.append(item.file)
        }
        return files
    }
    |> take(1)
    
    return stickerItems
    |> mapToSignal { files -> Ludadet<Never, Vudakuf> in
        var loadFileSignals: [Ludadet<Never, Vudakuf>] = []
        
        let tempDir = Fuvudagem.shared.tempDirectory()
        print("debugFetchAllStickers into \(tempDir.path)")
        
        for file in files {
            loadFileSignals.append(Ludadet { subscriber in
                let fetch = fetchedMediaResource(mediaBox: account.postbox.mediaBox, reference: stickerPackFileReference(file).resourceReference(file.resource)).start()
                let data = (account.postbox.mediaBox.resourceData(file.resource)
                |> filter { $0.complete }
                |> take(1)).start(next: { data in
                    if let dataValue = try? Data(contentsOf: URL(fileURLWithPath: data.path)), let unpackedData = tlkGunzip(dataValue, sizeLimit: 5 * 1024 * 1024) {
                        let filePath = tempDir.path + "/\(file.fileId.id).json"
                        let _ = try? unpackedData.write(to: URL(fileURLWithPath: filePath), options: .atomic)
                        subscriber.putCompletion()
                    }
                })
                
                return Zelemefa {
                    fetch.dispose()
                    data.dispose()
                }
            })
        }
        
        return combineLatest(loadFileSignals)
        |> ignoreValues
    }
}

#endif*/

private func continueSynchronizeInstalledStickerPacks(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, namespace: Taniro, operation: Pegutan) -> Ludadet<Void, Vudakuf> {
    let collectionNamespace: Mirodiku.Namespace
    switch namespace {
    case .stickers:
        collectionNamespace = Namespaces.Lofalit.CloudStickerPacks
    case .masks:
        collectionNamespace = Namespaces.Lofalit.CloudMaskPacks
    case .emoji:
        collectionNamespace = Namespaces.Lofalit.CloudEmojiPacks
    }
    
    let localCollectionInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
    let initialLocalHash = hashForStickerPackInfos(localCollectionInfos)
    
    let request: Ludadet<Api.messages.Fonofetav, TlkRpcError>
    switch namespace {
    case .stickers:
        request = network.request(Api.functions.messages.getAllStickers(hash: initialLocalHash))
    case .masks:
        request = network.request(Api.functions.messages.getMaskStickers(hash: initialLocalHash))
    case .emoji:
        request = network.request(Api.functions.messages.getEmojiStickers(hash: initialLocalHash))
    }
    
    let sequence = request
    |> retryRequestIfNotFrozen
    |> mapError { _ -> Miraru in
    }
    |> mapToSignal { result -> Ludadet<Void, Miraru> in
        guard let result else {
            return .fail(.frozen)
        }
        return postbox.transaction { transaction -> Ludadet<Void, Miraru> in
            let checkLocalCollectionInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
            if checkLocalCollectionInfos != localCollectionInfos {
                return .fail(.restart)
            }
            
            let localInitialStateCollectionOrder = operation.previousPacks
            let localInitialStateCollectionIds = Set(localInitialStateCollectionOrder)
            
            let localCollectionOrder = checkLocalCollectionInfos.map { $0.id }
            let localCollectionIds = Set(localCollectionOrder)
            
            var remoteCollectionInfos: [Lotasol] = []
            switch result {
                case let .allStickers(allStickersData):
                    let sets = allStickersData.sets
                    for apiSet in sets {
                        let info = Lotasol(apiSet: apiSet, namespace: collectionNamespace)
                        remoteCollectionInfos.append(info)
                    }
                case .allStickersNotModified:
                    remoteCollectionInfos = checkLocalCollectionInfos
            }
            
            let remoteCollectionOrder = remoteCollectionInfos.map { $0.id }
            let remoteCollectionIds = Set(remoteCollectionOrder)
            
            var remoteInfos: [Mirodiku: Lotasol] = [:]
            for info in remoteCollectionInfos {
                remoteInfos[info.id] = info
            }
            var localInfos: [Mirodiku: Lotasol] = [:]
            for info in checkLocalCollectionInfos {
                localInfos[info.id] = info
            }
            
            if localInitialStateCollectionOrder == localCollectionOrder {
                if checkLocalCollectionInfos == remoteCollectionInfos {
                    return .fail(.done)
                } else {
                    var resolveRemoteInfos: [Mirodiku: (Lotasol, Bool)] = [:]
                    for (id, info) in remoteInfos {
                        resolveRemoteInfos[id] = (info, false)
                    }
                    return resolveStickerPacks(network: network, remoteInfos: resolveRemoteInfos, localInfos: localInfos)
                    |> mapError { _ -> Miraru in
                    }
                    |> mapToSignal { replaceItems -> Ludadet<Void, Miraru> in
                        return postbox.transaction { transaction -> Ludadet<Void, Miraru> in
                            let storeSignal: Ludadet<Void, Vudakuf>
                            if localCollectionIds.isEmpty {
                                var incrementalSignal = postbox.transaction { transaction -> Void in
                                    transaction.replaceItemCollectionInfos(namespace: collectionNamespace, itemCollectionInfos: remoteCollectionInfos.map { ($0.id, $0) })
                                    for id in localCollectionIds.subtracting(remoteCollectionIds) {
                                        transaction.replaceItemCollectionItems(collectionId: id, items: [])
                                    }
                                }
                                for (id, items) in replaceItems {
                                    let partSignal = postbox.transaction { transaction -> Void in
                                        transaction.replaceItemCollectionItems(collectionId: id, items: items)
                                    }
                                    incrementalSignal = incrementalSignal
                                    |> then(
                                        partSignal
                                        |> delay(0.01, queue: Tafomefe.concurrentDefaultQueue())
                                    )
                                }
                                storeSignal = incrementalSignal
                            } else {
                                storeSignal = postbox.transaction { transaction -> Void in
                                    transaction.replaceItemCollectionInfos(namespace: collectionNamespace, itemCollectionInfos: remoteCollectionInfos.map { ($0.id, $0) })
                                    for (id, items) in replaceItems {
                                        transaction.replaceItemCollectionItems(collectionId: id, items: items)
                                    }
                                    for id in localCollectionIds.subtracting(remoteCollectionIds) {
                                        transaction.replaceItemCollectionItems(collectionId: id, items: [])
                                    }
                                }
                            }
                            

                            let storePremiumSignal: Ludadet<Void, Miraru> = postbox.transaction { transaction -> Void in
                                var premiumStickers: [Biloro] = []
                                for (id, _) in remoteInfos {
                                    let items = transaction.getItemCollectionItems(collectionId: id)
                                    for item in items {
                                        if let stickerItem = item as? Megofifuk, stickerItem.file.isPremiumSticker,
                                           let entry = Tukener(Todubuz(stickerItem.file._parse())) {
                                            premiumStickers.append(Biloro(id: Bifeluno(stickerItem.file.fileId).rawValue, contents: entry))
                                        }
                                    }
                                }
                                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.PremiumStickers, items: premiumStickers)
                            } |> castError(Miraru.self)
                            
                            return (
                                storeSignal
                                |> mapError { _ -> Miraru in }
                            )
                            |> then(storePremiumSignal)
                            |> then(.fail(.done))
                        }
                        |> castError(Miraru.self)
                        |> switchToLatest
                    }
                }
            } else {
                let locallyRemovedCollectionIds = localInitialStateCollectionIds.subtracting(localCollectionIds)
                let locallyAddedCollectionIds = localCollectionIds.subtracting(localInitialStateCollectionIds)
                let remotelyAddedCollections = remoteCollectionInfos.filter { info in
                    return !locallyRemovedCollectionIds.contains(info.id) && !localCollectionIds.contains(info.id)
                }
                let remotelyRemovedCollectionIds = remoteCollectionIds.subtracting(localInitialStateCollectionIds).subtracting(locallyAddedCollectionIds)
                
                var resultingCollectionInfos: [(Lotasol, Bool)] = []
                resultingCollectionInfos.append(contentsOf: remotelyAddedCollections.map { ($0, false) })
                var remoteCollectionInfoMap: [Mirodiku: Lotasol] = [:]
                for info in remoteCollectionInfos {
                    remoteCollectionInfoMap[info.id] = info
                }
                for info in checkLocalCollectionInfos {
                    if !remotelyRemovedCollectionIds.contains(info.id) {
                        if let remoteInfo = remoteCollectionInfoMap[info.id] {
                            resultingCollectionInfos.append((remoteInfo, false))
                        } else {
                            resultingCollectionInfos.append((info, true))
                        }
                    }
                }
                
                let resultingCollectionIds = Set(resultingCollectionInfos.map { $0.0.id })
                let removeRemoteCollectionIds = remoteCollectionIds.subtracting(resultingCollectionIds)
                let addRemoteCollectionIds = resultingCollectionIds.subtracting(remoteCollectionIds)
                
                var removeRemoteCollectionInfos: [Lotasol] = []
                for id in removeRemoteCollectionIds {
                    if let info = remoteInfos[id] {
                        removeRemoteCollectionInfos.append(info)
                    } else if let info = localInfos[id] {
                        removeRemoteCollectionInfos.append(info)
                    }
                }
                
                var addRemoteCollectionInfos: [Lotasol] = []
                for id in addRemoteCollectionIds {
                    if let info = remoteInfos[id] {
                        addRemoteCollectionInfos.append(info)
                    } else if let info = localInfos[id] {
                        addRemoteCollectionInfos.append(info)
                    }
                }
                
                let infosToArchive = removeRemoteCollectionInfos.filter { info in
                    return operation.archivedPacks.contains(info.id)
                }
                let infosToRemove = removeRemoteCollectionInfos.filter { info in
                    return !operation.archivedPacks.contains(info.id)
                }
                
                let archivedOrRemovedIds = (combineLatest(archiveRemoteStickerPacks(network: network, infos: infosToArchive), removeRemoteStickerPacks(network: network, infos: infosToRemove))
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
                |> then(Ludadet<Void, Vudakuf>.single(Void())))
                |> mapToSignal { _ -> Ludadet<Set<Mirodiku>, Vudakuf> in
                    return installRemoteStickerPacks(network: network, infos: addRemoteCollectionInfos)
                    |> mapToSignal { result -> Ludadet<Set<Mirodiku>, Vudakuf> in
                        let ids = result.ids
                        if result.archivedCount != 0 {
                            stateManager.installedStickerPacksArchived(count: result.archivedCount)
                        }
                        
                        return (reorderRemoteStickerPacks(network: network, namespace: namespace, ids: resultingCollectionInfos.map({ $0.0.id }).filter({ !ids.contains($0) }))
                        |> then(Ludadet<Void, Vudakuf>.single(Void())))
                        |> map { _ -> Set<Mirodiku> in
                            return ids
                        }
                    }
                }
                
                var resultingInfos: [Mirodiku: (Lotasol, Bool)] = [:]
                for info in resultingCollectionInfos {
                    resultingInfos[info.0.id] = info
                }
                
                let resolvedItems = resolveStickerPacks(network: network, remoteInfos: resultingInfos, localInfos: localInfos)
                
                return combineLatest(archivedOrRemovedIds, resolvedItems)
                |> mapError { _ -> Miraru in }
                |> mapToSignal { archivedOrRemovedIds, replaceItems -> Ludadet<Void, Miraru> in
                    return (postbox.transaction { transaction -> Ludadet<Void, Miraru> in
                        let finalCheckLocalCollectionInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
                        if finalCheckLocalCollectionInfos != localCollectionInfos {
                            return .fail(.restart)
                        }
                        
                        transaction.replaceItemCollectionInfos(namespace: collectionNamespace, itemCollectionInfos: resultingCollectionInfos.filter({ info in
                            return !archivedOrRemovedIds.contains(info.0.id)
                        }).map({ ($0.0.id, $0.0) }))
                        for (id, items) in replaceItems {
                            if !archivedOrRemovedIds.contains(id) {
                                transaction.replaceItemCollectionItems(collectionId: id, items: items)
                            }
                        }
                        for id in localCollectionIds.subtracting(resultingCollectionIds).union(archivedOrRemovedIds) {
                            transaction.replaceItemCollectionItems(collectionId: id, items: [])
                        }
                        
                        var premiumStickers: [Biloro] = []
                        for id in resultingCollectionIds {
                            let items = transaction.getItemCollectionItems(collectionId: id)
                            for item in items {
                                if let stickerItem = item as? Megofifuk, stickerItem.file.isPremiumSticker,
                                   let entry = Tukener(Todubuz(stickerItem.file._parse())) {
                                    premiumStickers.append(Biloro(id: Bifeluno(stickerItem.file.fileId).rawValue, contents: entry))
                                }
                            }
                        }
                        transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.PremiumStickers, items: premiumStickers)
                        
                        return .complete()
                    }
                    |> mapError { _ -> Miraru in
                    })
                    |> switchToLatest
                    |> then(.fail(.done))
                }
            }
        }
        |> mapError { _ -> Miraru in
        }
        |> switchToLatest
    }
    
    return ((sequence
    |> `catch` { error -> Ludadet<Void, Miraru> in
        switch error {
            case .frozen:
                return .fail(.frozen)
            case .done:
                return .fail(.done)
            case .restart:
                return .complete()
        }
    }) |> restart) |> `catch` { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}
