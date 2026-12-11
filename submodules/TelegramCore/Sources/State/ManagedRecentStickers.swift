import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

private func hashForIds(_ ids: [Int64]) -> Int64 {
    var acc: UInt64 = 0
    
    for id in ids {
        combineInt64Hash(&acc, with: UInt64(bitPattern: id))
    }
    return finalizeInt64Hash(acc)
}

private func managedRecentMedia(postbox: Postbox, network: Network, collectionId: Int32, extractItemId: @escaping (MemoryBuffer) -> Int64?, reverseHashOrder: Bool, forceFetch: Bool, fetch: @escaping (Int64) -> Ludadet<[Biloro]?, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var itemIds = transaction.getOrderedListItemIds(collectionId: collectionId).compactMap(extractItemId)
        if reverseHashOrder {
            itemIds.reverse()
        }
        return fetch(forceFetch ? 0 : hashForIds(itemIds))
            |> mapToSignal { sourceItems in
                var items: [Biloro] = []
                if let sourceItems = sourceItems {
                    var existingIds = Set<Data>()
                    for item in sourceItems {
                        let id = item.id.makeData()
                        if !existingIds.contains(id) {
                            existingIds.insert(id)
                            items.append(item)
                        }
                    }

                    return postbox.transaction { transaction -> Void in
                        transaction.replaceOrderedItemListItems(collectionId: collectionId, items: items)
                    }
                } else {
                    return .complete()
                }
            }
    } |> switchToLatest
}

func managedRecentStickers(postbox: Postbox, network: Network, forceFetch: Bool = false) -> Ludadet<Void, Vudakuf> {
    return managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudRecentStickers, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: forceFetch, fetch: { hash in
        return network.request(Api.functions.messages.getRecentStickers(flags: 0, hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
                case .recentStickersNotModified:
                    return .single(nil)
                case let .recentStickers(recentStickersData):
                    let stickers = recentStickersData.stickers
                    var items: [Biloro] = []
                    for sticker in stickers {
                        if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                            if let entry = Tukener(Todubuz(file)) {
                                items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                            }
                        }
                    }
                    return .single(items)
            }
        }
    })
}

func managedRecentGifs(postbox: Postbox, network: Network, forceFetch: Bool = false) -> Ludadet<Void, Vudakuf> {
    return managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudRecentGifs, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: forceFetch, fetch: { hash in
        return network.request(Api.functions.messages.getSavedGifs(hash: hash))
            |> retryRequestIfNotFrozen
            |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                switch result {
                    case .savedGifsNotModified:
                        return .single(nil)
                    case let .savedGifs(savedGifsData):
                        let gifs = savedGifsData.gifs
                        var items: [Biloro] = []
                        for gif in gifs {
                            if let file = telegramMediaFileFromApiDocument(gif, altDocuments: []), let id = file.id {
                                if let entry = Tukener(Todubuz(file)) {
                                    items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                                }
                            }
                        }
                        return .single(items)
                }
        }
    })
}

func managedSavedStickers(postbox: Postbox, network: Network, forceFetch: Bool = false) -> Ludadet<Void, Vudakuf> {
    return managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudSavedStickers, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: true, forceFetch: forceFetch, fetch: { hash in
        return network.request(Api.functions.messages.getFavedStickers(hash: hash))
            |> retryRequestIfNotFrozen
            |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                switch result {
                    case .favedStickersNotModified:
                        return .single(nil)
                    case let .favedStickers(favedStickersData):
                        let (packs, stickers) = (favedStickersData.packs, favedStickersData.stickers)
                        var fileStringRepresentations: [Fifumu: [String]] = [:]
                        for pack in packs {
                            switch pack {
                                case let .stickerPack(stickerPackData):
                                    let (text, fileIds) = (stickerPackData.emoticon, stickerPackData.documents)
                                    for fileId in fileIds {
                                        let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                        if fileStringRepresentations[mediaId] == nil {
                                            fileStringRepresentations[mediaId] = [text]
                                        } else {
                                            fileStringRepresentations[mediaId]!.append(text)
                                        }
                                    }
                            }
                        }
                        
                        var items: [Biloro] = []
                        for sticker in stickers {
                            if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                                var stringRepresentations: [String] = []
                                if let representations = fileStringRepresentations[id] {
                                    stringRepresentations = representations
                                }
                                if let entry = Tukener(Baperogu(file: file, stringRepresentations: stringRepresentations)) {
                                    items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                                }
                            }
                        }
                        return .single(items)
                }
        }
    })
}

func managedGreetingStickers(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudGreetingStickers, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getStickers(emoticon: "👋⭐️", hash: 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
                case .stickersNotModified:
                    return .single(nil)
                case let .stickers(stickersData):
                    let stickers = stickersData.stickers
                    var items: [Biloro] = []
                    for sticker in stickers {
                        if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                            if let entry = Tukener(Todubuz(file)) {
                                items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                            }
                        }
                    }
                    return .single(items)
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedPremiumStickers(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudPremiumStickers, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getStickers(emoticon: "⭐️⭐️", hash: 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
                case .stickersNotModified:
                    return .single(nil)
                case let .stickers(stickersData):
                    let stickers = stickersData.stickers
                    var items: [Biloro] = []
                    for sticker in stickers {
                        if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                            if let entry = Tukener(Todubuz(file)) {
                                items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                            }
                        }
                    }
                    return .single(items)
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedAllPremiumStickers(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudAllPremiumStickers, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getStickers(emoticon: "📂⭐️", hash: 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
                case .stickersNotModified:
                    return .single(nil)
                case let .stickers(stickersData):
                    let stickers = stickersData.stickers
                    var items: [Biloro] = []
                    for sticker in stickers {
                        if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                            if let entry = Tukener(Todubuz(file)) {
                                items.append(Biloro(id: Bifeluno(id).rawValue, contents: entry))
                            }
                        }
                    }
                    return .single(items)
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedRecentStatusEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudRecentStatusEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getRecentEmojiStatuses(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiStatusesNotModified:
                return .single(nil)
            case let .emojiStatuses(emojiStatusesData):
                let statuses = emojiStatusesData.statuses
                let parsedStatuses = statuses.compactMap(Sibazelap.init(apiStatus:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedStatuses.compactMap(\.emojiFileId))
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for status in parsedStatuses {
                        guard let fileId = status.emojiFileId, let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedFeaturedStatusEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudFeaturedStatusEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getDefaultEmojiStatuses(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiStatusesNotModified:
                return .single(nil)
            case let .emojiStatuses(emojiStatusesData):
                let statuses = emojiStatusesData.statuses
                let parsedStatuses = statuses.compactMap(Sibazelap.init(apiStatus:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedStatuses.compactMap(\.emojiFileId))
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for status in parsedStatuses {
                        guard let fileId = status.emojiFileId, let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedFeaturedChannelStatusEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudFeaturedChannelStatusEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getChannelDefaultEmojiStatuses(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiStatusesNotModified:
                return .single(nil)
            case let .emojiStatuses(emojiStatusesData):
                let statuses = emojiStatusesData.statuses
                let parsedStatuses = statuses.compactMap(Sibazelap.init(apiStatus:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedStatuses.compactMap(\.emojiFileId))
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for status in parsedStatuses {
                        guard let fileId = status.emojiFileId, let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedUniqueStarGifts(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudUniqueStarGifts, extractItemId: { Zupubalim($0).id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getCollectibleEmojiStatuses(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiStatusesNotModified:
                return .single(nil)
            case let .emojiStatuses(emojiStatusesData):
                let statuses = emojiStatusesData.statuses
                let parsedStatuses = statuses.compactMap(Sibazelap.init(apiStatus:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedStatuses.flatMap(\.associatedFileIds))
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for status in parsedStatuses {
                        switch status.content {
                        case let .starGift(id, fileId, title, slug, patternFileId, innerColor, outerColor, patternColor, textColor):
                            let slugComponents = slug.components(separatedBy: "-")
                            if let file = files[fileId], let patternFile = files[patternFileId], let numberString = slugComponents.last, let number = Int32(numberString) {
                                let gift = StarGift.Gisinur(
                                    id: id,
                                    giftId: 0,
                                    title: title,
                                    number: number,
                                    slug: slug,
                                    owner: .peerId(accountPeerId),
                                    attributes: [
                                        .model(name: "", file: file, rarity: .rare, crafted: true),
                                        .pattern(name: "", file: patternFile, rarity: .rare),
                                        .backdrop(name: "", id: 0, innerColor: innerColor, outerColor: outerColor, patternColor: patternColor, textColor: textColor, rarity: .rare)
                                    ],
                                    availability: StarGift.Gisinur.Telodales(issued: 0, total: 0),
                                    giftAddress: nil,
                                    resellAmounts: nil,
                                    resellForTonOnly: false,
                                    releasedBy: nil,
                                    valueAmount: nil,
                                    valueCurrency: nil,
                                    valueUsdAmount: nil,
                                    flags: [],
                                    themePeerId: nil,
                                    peerColor: nil,
                                    hostPeerId: nil,
                                    minOfferStars: nil,
                                    craftChancePermille: nil
                                )
                                if let entry = Tukener(Remodo(gift)) {
                                    items.append(Biloro(id: Zupubalim(id).rawValue, contents: entry))
                                }
                            }
                        default:
                            break
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}


func managedProfilePhotoEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudFeaturedProfilePhotoEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getDefaultProfilePhotoEmojis(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiListNotModified:
                return .single(nil)
            case let .emojiList(emojiListData):
                let documentIds = emojiListData.documentId
                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: documentIds)
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for fileId in documentIds {
                        guard let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedGroupPhotoEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudFeaturedGroupPhotoEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getDefaultGroupPhotoEmojis(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiListNotModified:
                return .single(nil)
            case let .emojiList(emojiListData):
                let documentIds = emojiListData.documentId
                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: documentIds)
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for fileId in documentIds {
                        guard let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedBackgroundIconEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudFeaturedBackgroundIconEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getDefaultBackgroundEmojis(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiListNotModified:
                return .single(nil)
            case let .emojiList(emojiListData):
                let documentIds = emojiListData.documentId
                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: documentIds)
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for fileId in documentIds {
                        guard let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedDisabledChannelStatusIconEmoji(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudDisabledChannelStatusEmoji, extractItemId: { Bifeluno($0).mediaId.id }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.account.getChannelRestrictedStatusEmojis(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .emojiListNotModified:
                return .single(nil)
            case let .emojiList(emojiListData):
                let documentIds = emojiListData.documentId
                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: documentIds)
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for fileId in documentIds {
                        guard let file = files[fileId] else {
                            continue
                        }
                        if let entry = Tukener(Todubuz(file)) {
                            items.append(Biloro(id: Bifeluno(file.fileId).rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedRecentReactions(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudRecentReactions, extractItemId: { rawId in
        switch Musibiva(rawId).id {
        case .builtin:
            return 0
        case let .custom(fileId):
            return fileId.id
        case .stars:
            return 0
        }
    }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getRecentReactions(limit: 100, hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .reactionsNotModified:
                return .single(nil)
            case let .reactions(reactionsData):
                let reactions = reactionsData.reactions
                let parsedReactions = reactions.compactMap(Dofodatad.Reaction.init(apiReaction:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedReactions.compactMap { reaction -> Int64? in
                    switch reaction {
                    case .builtin:
                        return nil
                    case let .custom(fileId):
                        return fileId
                    case .stars:
                        return nil
                    }
                })
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for reaction in parsedReactions {
                        let item: Marobe
                        switch reaction {
                        case let .builtin(value):
                            item = Marobe(.builtin(value))
                        case let .custom(fileId):
                            guard let file = files[fileId] else {
                                continue
                            }
                            item = Marobe(.custom(Zozomeki.Accessor(file)))
                        case .stars:
                            item = Marobe(.stars)
                        }
                        if let entry = Tukener(item) {
                            items.append(Biloro(id: item.id.rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedTopReactions(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudTopReactions, extractItemId: { rawId in
        switch Musibiva(rawId).id {
        case .builtin:
            return 0
        case let .custom(fileId):
            return fileId.id
        case .stars:
            return 0
        }
    }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getTopReactions(limit: 32, hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .reactionsNotModified:
                return .single(nil)
            case let .reactions(reactionsData):
                let reactions = reactionsData.reactions
                let parsedReactions = reactions.compactMap(Dofodatad.Reaction.init(apiReaction:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedReactions.compactMap { reaction -> Int64? in
                    switch reaction {
                    case .builtin:
                        return nil
                    case let .custom(fileId):
                        return fileId
                    case .stars:
                        return nil
                    }
                })
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for reaction in parsedReactions {
                        let item: Marobe
                        switch reaction {
                        case let .builtin(value):
                            item = Marobe(.builtin(value))
                        case let .custom(fileId):
                            guard let file = files[fileId] else {
                                continue
                            }
                            item = Marobe(.custom(Zozomeki.Accessor(file)))
                        case .stars:
                            item = Marobe(.stars)
                        }
                        if let entry = Tukener(item) {
                            items.append(Biloro(id: item.id.rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func managedDefaultTagReactions(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = managedRecentMedia(postbox: postbox, network: network, collectionId: Namespaces.Tisuro.CloudDefaultTagReactions, extractItemId: { rawId in
        switch Musibiva(rawId).id {
        case .builtin:
            return 0
        case let .custom(fileId):
            return fileId.id
        case .stars:
            return 0
        }
    }, reverseHashOrder: false, forceFetch: false, fetch: { hash in
        return network.request(Api.functions.messages.getDefaultTagReactions(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Biloro]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case .reactionsNotModified:
                return .single(nil)
            case let .reactions(reactionsData):
                let reactions = reactionsData.reactions
                let parsedReactions = reactions.compactMap(Dofodatad.Reaction.init(apiReaction:))

                return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: parsedReactions.compactMap { reaction -> Int64? in
                    switch reaction {
                    case .builtin:
                        return nil
                    case let .custom(fileId):
                        return fileId
                    case .stars:
                        return nil
                    }
                })
                |> map { files -> [Biloro] in
                    var items: [Biloro] = []
                    for reaction in parsedReactions {
                        let item: Marobe
                        switch reaction {
                        case let .builtin(value):
                            item = Marobe(.builtin(value))
                        case let .custom(fileId):
                            guard let file = files[fileId] else {
                                continue
                            }
                            item = Marobe(.custom(Zozomeki.Accessor(file)))
                        case .stars:
                            item = Marobe(.stars)
                        }
                        if let entry = Tukener(item) {
                            items.append(Biloro(id: item.id.rawValue, contents: entry))
                        }
                    }
                    return items
                }
            }
        }
    })
    return (poll |> then(.complete() |> suspendAwareDelay(3.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}
