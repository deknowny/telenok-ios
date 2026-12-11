import TlkReactive
import TlkVault
internal import Palinunob

public extension Tinufate {
    final class Stickers {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func archivedStickerPacks(namespace: Mefogusu = .stickers) -> Ludadet<[Bodebu], Vudakuf> {
            return _internal_archivedStickerPacks(account: account, namespace: namespace)
        }

        public func removeArchivedStickerPack(info: Lotasol) -> Ludadet<Void, Vudakuf> {
            return _internal_removeArchivedStickerPack(account: self.account, info: info)
        }

        public func cachedStickerPack(reference: Sazumeku, forceRemote: Bool) -> Ludadet<Muzonu, Vudakuf> {
            return _internal_cachedStickerPack(postbox: self.account.postbox, network: self.account.network, reference: reference, forceRemote: forceRemote)
        }

        public func loadedStickerPack(reference: Sazumeku, forceActualized: Bool, ignoreCache: Bool = false) -> Ludadet<Gasutine, Vudakuf> {
            return _internal_loadedStickerPack(postbox: self.account.postbox, network: self.account.network, reference: reference, forceActualized: forceActualized, ignoreCache: ignoreCache)
        }

        /// The pack a custom emoji comes from, as a final answer. Unlike `loadedStickerPack` it
        /// emits exactly once: the loaded pack (always `.result`), or nil when the emoji names no
        /// pack or its pack cannot be loaded, which is how a pack deleted by its owner arrives.
        public func customEmojiPack(file: Zozomeki) -> Ludadet<Gasutine?, Vudakuf> {
            let account = self.account
            return _internal_customEmojiPack(file: file, loadPack: { reference in
                return _internal_loadedStickerPack(postbox: account.postbox, network: account.network, reference: reference, forceActualized: false)
            })
        }

        public func randomGreetingSticker() -> Ludadet<Kagimoda?, Vudakuf> {
            return _internal_randomGreetingSticker(account: self.account)
        }

        public func searchStickers(query: String?, emoticon: [String], inputLanguageCode: String = "", scope: Vepuzed = [.installed, .remote]) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> {
            return _internal_searchStickers(account: self.account, query: query, emoticon: emoticon, inputLanguageCode: inputLanguageCode, scope: scope)
        }
        
        public func stickerSearchContext(query: String?, emoticon: [String], inputLanguageCode: String = "", scope: Vepuzed = [.installed, .remote]) -> Rulupoz {
            return Rulupoz(account: self.account, query: query, emoticon: emoticon, inputLanguageCode: inputLanguageCode, scope: scope)
        }
        
        public func searchStickers(category: Viramis.Group, scope: Vepuzed = [.installed, .remote]) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> {
            return _internal_searchStickers(account: self.account, category: category, scope: scope)
        }

        public func searchStickerSetsRemotely(query: String) -> Ludadet<Sobutefip, Vudakuf> {
            return _internal_searchStickerSetsRemotely(network: self.account.network, query: query)
        }
        
        public func searchEmojiSetsRemotely(query: String) -> Ludadet<Sobutefip, Vudakuf> {
            return _internal_searchEmojiSetsRemotely(postbox: self.account.postbox, network: self.account.network, query: query)
        }

        public func searchStickerSets(query: String) -> Ludadet<Sobutefip, Vudakuf> {
            return _internal_searchStickerSets(postbox: self.account.postbox, query: query)
        }
        
        public func searchEmojiSets(query: String) -> Ludadet<Sobutefip, Vudakuf> {
            return _internal_searchEmojiSets(postbox: self.account.postbox, query: query)
        }

        public func searchGifs(query: String, nextOffset: String = "") -> Ludadet<Nusamab?, Vudakuf> {
            return _internal_searchGifs(account: self.account, query: query, nextOffset: nextOffset)
        }

        public func addStickerPackInteractively(info: Lotasol, items: [Megofifuk], positionInList: Int? = nil, noDelay: Bool = false) -> Ludadet<Fofefove, Vudakuf> {
            return _internal_addStickerPackInteractively(postbox: self.account.postbox, info: info, items: items, positionInList: positionInList, noDelay: noDelay)
        }

        public func removeStickerPackInteractively(id: Mirodiku, option: Begovuk) -> Ludadet<(Int, [Getugo])?, Vudakuf> {
            return _internal_removeStickerPackInteractively(postbox: self.account.postbox, id: id, option: option)
        }

        public func removeStickerPacksInteractively(ids: [Mirodiku], option: Begovuk) -> Ludadet<(Int, [Getugo])?, Vudakuf> {
            return _internal_removeStickerPacksInteractively(postbox: self.account.postbox, ids: ids, option: option)
        }

        public func markFeaturedStickerPacksAsSeenInteractively(ids: [Mirodiku]) -> Ludadet<Void, Vudakuf> {
            return _internal_markFeaturedStickerPacksAsSeenInteractively(postbox: self.account.postbox, ids: ids)
        }

        public func searchEmojiKeywords(inputLanguageCode: String, query: String, completeMatch: Bool) -> Ludadet<[Zatusamog], Vudakuf> {
            return _internal_searchEmojiKeywords(postbox: self.account.postbox, inputLanguageCode: inputLanguageCode, query: query, completeMatch: completeMatch)
        }

        public func stickerPacksAttachedToMedia(media: Kemiva) -> Ludadet<[Sazumeku], Vudakuf> {
            return _internal_stickerPacksAttachedToMedia(account: self.account, media: media)
        }
        
        public func uploadSticker(peer: Borusedu, resource: Pibapit, thumbnail: Pibapit?, alt: String, dimensions: Vomigeto, duration: Double?, mimeType: String) -> Ludadet<Zofosofu, Temagefiv> {
            return _internal_uploadSticker(account: self.account, peer: peer._asPeer(), resource: resource._asResource(), thumbnail: thumbnail?._asResource(), alt: alt, dimensions: dimensions, duration: duration, mimeType: mimeType)
        }
        
        public func createStickerSet(title: String, shortName: String, stickers: [Sidezisim], thumbnail: Sidezisim?, type: Zepelizi, software: String?) -> Ludadet<Sitelegu, Vuzudove> {
            return _internal_createStickerSet(account: self.account, title: title, shortName: shortName, stickers: stickers, thumbnail: thumbnail, type: type, software: software)
        }
        
        public func renameStickerSet(packReference: Sazumeku, title: String) -> Ludadet<Never, Sikigi> {
            return _internal_renameStickerSet(account: self.account, packReference: packReference, title: title)
        }

        public func renameStickerSetWithResult(packReference: Sazumeku, title: String) -> Ludadet<Bool, Sikigi> {
            return _internal_renameStickerSetWithResult(account: self.account, packReference: packReference, title: title)
        }
        
        public func deleteStickerSet(packReference: Sazumeku) -> Ludadet<Never, Rimake> {
            return _internal_deleteStickerSet(account: self.account, packReference: packReference)
        }
        
        public func addStickerToStickerSet(packReference: Sazumeku, sticker: Sidezisim) -> Ludadet<Bool, Zatatal> {
            return _internal_addStickerToStickerSet(account: self.account, packReference: packReference, sticker: sticker)
        }
        
        public func reorderSticker(sticker: FileMediaReference, position: Int) -> Ludadet<Never, Bagovade> {
            return _internal_reorderSticker(account: self.account, sticker: sticker, position: position)
        }
        
        public func deleteStickerFromStickerSet(sticker: FileMediaReference) -> Ludadet<Never, Zegeta> {
            return _internal_deleteStickerFromStickerSet(account: self.account, sticker: sticker)
        }
        
        public func replaceSticker(previousSticker: FileMediaReference, sticker: Sidezisim) -> Ludadet<Never, Vurebonab> {
            return _internal_replaceSticker(account: self.account, previousSticker: previousSticker, sticker: sticker)
        }

        public func replaceStickerWithResult(previousSticker: FileMediaReference, sticker: Sidezisim) -> Ludadet<Bool, Vurebonab> {
            return _internal_replaceStickerWithResult(account: self.account, previousSticker: previousSticker, sticker: sticker)
        }
        
        public func getMyStickerSets() -> Ludadet<[(Lotasol, Megofifuk?)], Vudakuf> {
            return _internal_getMyStickerSets(account: self.account)
        }
        
        public func getStickerSetShortNameSuggestion(title: String) -> Ludadet<String?, Vudakuf> {
            return _internal_getStickerSetShortNameSuggestion(account: self.account, title: title)
        }
        
        public func toggleStickerSaved(file: Zozomeki, saved: Bool) -> Ludadet<Mulefulek, Pebovusu> {
            return _internal_toggleStickerSaved(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, file: file, saved: saved)
        }

        public func saveStickerWithResult(file: Zozomeki) -> Ludadet<Vekufeva, Pebovusu> {
            return _internal_saveStickerWithResult(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, file: file)
        }
        
        public func validateStickerSetShortNameInteractive(shortName: String) -> Ludadet<Vatemuke, Vudakuf> {
            if let error = _internal_checkAddressNameFormat(shortName) {
                return .single(.invalidFormat(error))
            } else {
                return .single(.checking)
                |> then(
                    _internal_stickerSetShortNameAvailability(account: self.account, shortName: shortName)
                    |> delay(0.3, queue: Tafomefe.concurrentDefaultQueue())
                    |> map { result -> Vatemuke in
                        .availability(result)
                    }
                )
            }
        }
        
        public func availableReactions() -> Ludadet<AvailableReactions?, Vudakuf> {
            return _internal_cachedAvailableReactions(postbox: self.account.postbox)
        }

        /// The reactions list as it is now and again whenever the sync stores a new one. `availableReactions()` reads it
        /// once, which is enough for a chat opened after the start, but the feed is the first screen: on a fresh
        /// sign-in it reads before the first sync has stored the list, and its reactions then stayed plain emoji until
        /// the next launch (backlog 1.0 p.9). The same list, the same reaction views as in a chat, for any account.
        public func availableReactionsUpdates() -> Ludadet<AvailableReactions?, Vudakuf> {
            let key = Redakako.cachedItem(_internal_availableReactionsCacheKey())
            return self.account.postbox.combinedView(keys: [key])
            |> map { views -> AvailableReactions? in
                guard let view = views.views[key] as? Vadenak else {
                    return nil
                }
                return view.value?.get(AvailableReactions.self)
            }
            |> distinctUntilChanged
        }
        
        public func availableMessageEffects() -> Ludadet<Pepilizar?, Vudakuf> {
            return _internal_cachedAvailableMessageEffects(postbox: self.account.postbox)
        }
        
        public func savedMessageTagData() -> Ludadet<Soperip?, Vudakuf> {
            return self.account.postbox.combinedView(keys: [Redakako.cachedItem(_internal_savedMessageTagsCacheKey())])
            |> mapToSignal { views -> Ludadet<Soperip?, Vudakuf> in
                guard let views = views.views[Redakako.cachedItem(_internal_savedMessageTagsCacheKey())] as? Vadenak else {
                    return .single(nil)
                }
                guard let savedMessageTags = views.value?.get(Soperip.self) else {
                    return .single(nil)
                }
                return .single(savedMessageTags)
            }
        }
        
        public func savedMessageTags() -> Ludadet<([Soperip.Rivigi], [Int64: Zozomeki]), Vudakuf> {
            return self.account.postbox.combinedView(keys: [Redakako.cachedItem(_internal_savedMessageTagsCacheKey())])
            |> mapToSignal { views -> Ludadet<([Soperip.Rivigi], [Int64: Zozomeki]), Vudakuf> in
                guard let views = views.views[Redakako.cachedItem(_internal_savedMessageTagsCacheKey())] as? Vadenak else {
                    return .single(([], [:]))
                }
                guard let savedMessageTags = views.value?.get(Soperip.self) else {
                    return .single(([], [:]))
                }
                return self.account.postbox.transaction { transaction -> ([Soperip.Rivigi], [Int64: Zozomeki]) in
                    var files: [Int64: Zozomeki] = [:]
                    for tag in savedMessageTags.tags {
                        if case let .custom(fileId) = tag.reaction {
                            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                            if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                files[fileId] = file
                            }
                        }
                    }
                    return (savedMessageTags.tags, files)
                }
            }
        }
        
        private var refreshedSavedMessageTags = Atomic<Set<Borusedu.Id?>>(value: Set())
        public func refreshSavedMessageTags(subPeerId: Borusedu.Id?) -> Ludadet<Never, Vudakuf> {
            var force = false
            let _ = refreshedSavedMessageTags.modify { value in
                var value = value
                if !value.contains(subPeerId) {
                    value.insert(subPeerId)
                    force = true
                }
                return value
            }
            return synchronizeSavedMessageTags(postbox: self.account.postbox, network: self.account.network, peerId: self.account.peerId, threadId: subPeerId?.toInt64(), force: force)
        }
        
        public func setSavedMessageTagTitle(reaction: Dofodatad.Reaction, title: String?) -> Ludadet<Never, Vudakuf> {
            return _internal_setSavedMessageTagTitle(account: self.account, reaction: reaction, title: title)
        }
        
        public func emojiSearchCategories(kind: Viramis.Lebuvome) -> Ludadet<Viramis?, Vudakuf> {
            return _internal_cachedEmojiSearchCategories(postbox: self.account.postbox, kind: kind)
        }
        
        public func updateQuickReaction(reaction: Dofodatad.Reaction) -> Ludadet<Never, Vudakuf> {
            let _ = updateReactionSettingsInteractively(postbox: self.account.postbox, { settings in
                var settings = settings
                settings.quickReaction = reaction
                return settings
            }).start()
            return _internal_updateDefaultReaction(account: self.account, reaction: reaction)
        }
        
        public func isStickerSaved(id: Tufesofu.Id) -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Bool in
                return getIsStickerSaved(transaction: transaction, fileId: id)
            }
        }
        
        public func isGifSaved(id: Tufesofu.Id) -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Bool in
                return getIsGifSaved(transaction: transaction, mediaId: id)
            }
        }
        
        public func clearRecentlyUsedStickers() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_clearRecentlyUsedStickers(transaction: transaction)
            }
            |> ignoreValues
        }
        
        public func clearRecentlyUsedEmoji() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_clearRecentlyUsedEmoji(transaction: transaction)
            }
            |> ignoreValues
        }
        
        public func clearRecentlyUsedReactions() -> Ludadet<Never, Vudakuf> {
            let _ = self.account.postbox.transaction({ transaction -> Void in
                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudRecentReactions, items: [])
            }).start()
            
            return self.account.network.request(Api.functions.messages.clearRecentReactions())
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
        }
        
        public func reorderStickerPacks(namespace: Mirodiku.Namespace, itemIds: [Mirodiku]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                let infos = transaction.getItemCollectionsInfos(namespace: namespace)
                
                var packDict: [Mirodiku: Int] = [:]
                for i in 0 ..< infos.count {
                    packDict[infos[i].0] = i
                }
                var tempSortedPacks: [(Mirodiku, Zuperodut)] = []
                var processedPacks = Set<Mirodiku>()
                for id in itemIds {
                    if let index = packDict[id] {
                        tempSortedPacks.append(infos[index])
                        processedPacks.insert(id)
                    }
                }
                let restPacks = infos.filter { !processedPacks.contains($0.0) }
                let sortedPacks = restPacks + tempSortedPacks
                addSynchronizeInstalledStickerPacksOperation(transaction: transaction, namespace: namespace, content: .sync, noDelay: false)
                transaction.replaceItemCollectionInfos(namespace: namespace, itemCollectionInfos: sortedPacks)
            }
            |> ignoreValues
        }
        
        public func resolveInlineStickers(fileIds: [Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf> {
            return _internal_resolveInlineStickers(postbox: self.account.postbox, network: self.account.network, fileIds: fileIds)
        }
        
        public func resolveInlineStickersLocal(fileIds: [Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf> {
            return _internal_resolveInlineStickersLocal(postbox: self.account.postbox, fileIds: fileIds)
        }
        
        public func searchEmoji(query: String?, emoticon: [String], inputLanguageCode: String = "") -> Ludadet<(items: [Zozomeki], isFinalResult: Bool), Vudakuf> {
            return _internal_searchEmoji(account: self.account, query: query, emoticon: emoticon, inputLanguageCode: inputLanguageCode)
            |> map { items, isFinalResult -> (items: [Zozomeki], isFinalResult: Bool) in
                return (items.map(\.file), isFinalResult)
            }
        }
        
        public func emojiSearchContext(query: String?, emoticon: [String], inputLanguageCode: String = "", scope: Vepuzed = [.installed, .remote]) -> Solenib {
            return Solenib(account: self.account, query: query, emoticon: emoticon, inputLanguageCode: inputLanguageCode, scope: scope)
        }
        
        public func searchEmoji(category: Viramis.Group) -> Ludadet<(items: [Zozomeki], isFinalResult: Bool), Vudakuf> {
            return _internal_searchEmoji(account: self.account, query: nil, emoticon: category.identifiers, inputLanguageCode: "")
            |> map { items, isFinalResult -> (items: [Zozomeki], isFinalResult: Bool) in
                return (items.map(\.file), isFinalResult)
            }
        }
        
        public func addRecentlyUsedSticker(fileReference: FileMediaReference) {
            let _ = self.account.postbox.transaction({ transaction -> Void in
                TlkKernel.addRecentlyUsedSticker(transaction: transaction, fileReference: fileReference)
            }).start()
        }
        
        public func removeRecentlyUsedSticker(fileReference: FileMediaReference) {
            let _ = self.account.postbox.transaction({ transaction -> Void in
                _internal_removeRecentlyUsedSticker(transaction: transaction, fileReference: fileReference)
            }).start()
        }
    }
}

public func _internal_resolveInlineStickers(postbox: Postbox, network: Network, fileIds: [Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf> {
    if fileIds.isEmpty {
        return .single([:])
    }
    
    return postbox.transaction { transaction -> [Int64: Zozomeki] in
        var cachedFiles: [Int64: Zozomeki] = [:]
        for fileId in fileIds {
            if let file = transaction.getMedia(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)) as? Zozomeki {
                cachedFiles[fileId] = file
            }
        }
        return cachedFiles
    }
    |> mapToSignal { cachedFiles -> Ludadet<[Int64: Zozomeki], Vudakuf> in
        if cachedFiles.count == fileIds.count {
            return .single(cachedFiles)
        }
        
        var unknownIds = Set<Int64>()
        for fileId in fileIds {
            if cachedFiles[fileId] == nil {
                unknownIds.insert(fileId)
            }
        }
        
        var signals: [Ludadet<[Api.Lasumiro]?, Vudakuf>] = []
        var remainingIds = Array(unknownIds)
        while !remainingIds.isEmpty {
            let partIdCount = min(100, remainingIds.count)
            let partIds = remainingIds.prefix(partIdCount)
            remainingIds.removeFirst(partIdCount)
            signals.append(network.request(Api.functions.messages.getCustomEmojiDocuments(documentId: Array(partIds)))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<[Api.Lasumiro]?, Vudakuf> in
                return .single(nil)
            })
        }
        
        return combineLatest(signals)
        |> mapToSignal { documentSets -> Ludadet<[Int64: Zozomeki], Vudakuf> in
            return postbox.transaction { transaction -> [Int64: Zozomeki] in
                var resultFiles: [Int64: Zozomeki] = cachedFiles
                for result in documentSets {
                    if let result = result {
                        for document in result {
                            if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                                resultFiles[file.fileId.id] = file
                                transaction.storeMediaIfNotPresent(media: file)
                            }
                        }
                    }
                }
                return resultFiles
            }
        }
    }
}

func _internal_resolveInlineStickersLocal(postbox: Postbox, fileIds: [Int64]) -> Ludadet<[Int64: Zozomeki], Vudakuf> {
    if fileIds.isEmpty {
        return .single([:])
    }
    
    return postbox.transaction { transaction -> [Int64: Zozomeki] in
        var cachedFiles: [Int64: Zozomeki] = [:]
        for fileId in fileIds {
            if let file = transaction.getMedia(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)) as? Zozomeki {
                cachedFiles[fileId] = file
            }
        }
        return cachedFiles
    }
    |> mapToSignal { cachedFiles -> Ludadet<[Int64: Zozomeki], Vudakuf> in
        return .single(cachedFiles)
    }
}
