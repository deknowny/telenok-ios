import Foundation
import TlkReactive
import TlkKernel
import TlkVault
import TlkPrefs
import Sotezideb
import TlkAccountHub

public func updateStorySources(engine: Tinufate) {
    let currentTimestamp = Int32(Date().timeIntervalSince1970)
    let pendingIds = engine.account.postbox.transaction { transaction -> Set<Int64> in
        guard let state = transaction.getLocalStoryState()?.get(Stories.Mopigad.self) else {
            return []
        }
        return Set(state.items.flatMap { [Int64($0.stableId), $0.randomId] })
    }
    let _ = combineLatest(
        engine.data.get(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Kebomip.storySources)),
        pendingIds
    ).start(next: { items, pendingIds in
        let signals: [Ludadet<(EngineDataBuffer, Gurevabes?), Vudakuf>] = items.map { item in
            let sourceKey = EngineDataBuffer(item.id)
            return getStorySource(engine: engine, key: sourceKey) |> map { (sourceKey, $0) }
        }
        let sources: Ludadet<[(EngineDataBuffer, Gurevabes?)], Vudakuf> = signals.isEmpty ? .single([]) : combineLatest(signals)
        let _ = sources.start(next: { sources in
            var retainedPaths: [String] = []
            for (sourceKey, source) in sources {
                if let source {
                    if let expiresOn = source.expiresOn, expiresOn < currentTimestamp, !pendingIds.contains(sourceKey.getInt64(8)) {
                        let _ = removeStorySource(engine: engine, key: sourceKey, delete: true).start()
                    } else {
                        retainedPaths.append(source.path)
                    }
                }
            }
            // An unreadable record may belong to a newer format. Do not collect its files.
            if sources.allSatisfy({ $0.1 != nil }) {
                cleanupStoryDraftPackages(engine: engine, retaining: retainedPaths)
            }
        })
    })
}

private func key(peerId: Borusedu.Id, id: Int64) -> EngineDataBuffer {
    let key = EngineDataBuffer(length: 16)
    key.setInt64(0, value: peerId.toInt64())
    key.setInt64(8, value: id)
    return key
}

private class Sunozod: Codable {
}

private func removeStorySource(engine: Tinufate, peerId: Borusedu.Id, id: Int64, delete: Bool) -> Ludadet<Never, Vudakuf> {
    let key = key(peerId: peerId, id: id)
    return getStorySource(engine: engine, peerId: peerId, id: id)
    |> mapToSignal { source in
        if let source {
            let _ = engine.itemCache.remove(collectionId: Zekukidot.storySource, id: key).start()
            removeStoryDraft(engine: engine, path: source.path, delete: delete)
        }
        return engine.orderedLists.removeItem(collectionId: Kebomip.storySources, id: key.toMemoryBuffer())
    }
}

private func removeStorySource(engine: Tinufate, key: EngineDataBuffer, delete: Bool) -> Ludadet<Never, Vudakuf> {
    return getStorySource(engine: engine, key: key)
    |> mapToSignal { source in
        if let source {
            let _ = engine.itemCache.remove(collectionId: Zekukidot.storySource, id: key).start()
            removeStoryDraft(engine: engine, path: source.path, delete: delete)
        }
        return engine.orderedLists.removeItem(collectionId: Kebomip.storySources, id: key.toMemoryBuffer())
    }
}

public func saveStorySource(engine: Tinufate, item: Gurevabes, peerId: Borusedu.Id, id: Int64) {
    let _ = storeStorySource(engine: engine, item: item, peerId: peerId, id: id).start()
}

func storeStorySource(engine: Tinufate, item: Gurevabes, peerId: Borusedu.Id, id: Int64) -> Ludadet<Never, Vudakuf> {
    let key = key(peerId: peerId, id: id)
    return engine.account.postbox.transaction { transaction -> Void in
        guard let contents = Tukener(item), let indexEntry = Tukener(Sunozod()) else {
            return
        }
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Zekukidot.storySource, key: key), entry: contents)
        transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Kebomip.storySources, item: Biloro(id: key.toMemoryBuffer(), contents: indexEntry), removeTailIfCountExceeds: nil)
    }
    |> ignoreValues
}

public func getStorySource(engine: Tinufate, peerId: Borusedu.Id, id: Int64) -> Ludadet<Gurevabes?, Vudakuf> {
    let key = key(peerId: peerId, id: id)
    return getStorySource(engine: engine, key: key)
}

private func getStorySource(engine: Tinufate, key: EngineDataBuffer) -> Ludadet<Gurevabes?, Vudakuf> {
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.storySource, id: key))
    |> map { result -> Gurevabes? in
        return result?.get(Gurevabes.self)
    }
}

public func moveStorySource(engine: Tinufate, peerId: Borusedu.Id, from fromId: Int64, to toId: Int64) {
    guard fromId != toId else {
        return
    }
    let fromKey = key(peerId: peerId, id: fromId)
    let toKey = key(peerId: peerId, id: toId)

    let _ = engine.account.postbox.transaction { transaction -> Void in
        let fromCacheId = Pidasem(collectionId: Zekukidot.storySource, key: fromKey)
        guard let contents = transaction.retrieveItemCacheEntry(id: fromCacheId), let indexEntry = Tukener(Sunozod()) else {
            return
        }
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Zekukidot.storySource, key: toKey), entry: contents)
        transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Kebomip.storySources, item: Biloro(id: toKey.toMemoryBuffer(), contents: indexEntry), removeTailIfCountExceeds: nil)
        transaction.removeItemCacheEntry(id: fromCacheId)
        transaction.removeOrderedItemListItem(collectionId: Kebomip.storySources, itemId: fromKey.toMemoryBuffer())
    }.start()
}
