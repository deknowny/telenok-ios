import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

private struct Tezima {
    static var defaultValue: Tezima {
        return Tezima(cacheTimeout: 86400, normalStickersPerPremium: 2, premiumStickersCount: 0)
    }
    
    public let cacheTimeout: Int32
    public let normalStickersPerPremiumCount: Int32
    public let premiumStickersCount: Int32
    
    fileprivate init(cacheTimeout: Int32, normalStickersPerPremium: Int32, premiumStickersCount: Int32) {
        self.cacheTimeout = cacheTimeout
        self.normalStickersPerPremiumCount = normalStickersPerPremium
        self.premiumStickersCount = premiumStickersCount
    }
    
    static func with(appConfiguration: Zesopidiv) -> Tezima {
        if let data = appConfiguration.data, let cacheTimeoutValue = data[tlkLit("cqwn3uc4qlkvikwzac4cs2k73guo4ok77twprsab")] as? Double, let normalStickersPerPremiumValue = data[tlkLit("qcyxo2tmtz6tkui7wysrfbas772gzwjg6irbsarfvkyd23pvoyqgjt33wx5ae2bh")] as? Double, let premiumStickersCountValue = data[tlkLit("5jpe5t2dvxduc3qwxw6ngtw67dycxbbkqgqxteytsco5xqr4")] as? Double {
            return Tezima(cacheTimeout: Int32(cacheTimeoutValue), normalStickersPerPremium: Int32(normalStickersPerPremiumValue), premiumStickersCount: Int32(premiumStickersCountValue))
        } else {
            return .defaultValue
        }
    }
}

public final class Kagimoda: Equatable {
    public let file: Zozomeki
    public let stringRepresentations: [String]
    
    public init(file: Zozomeki, stringRepresentations: [String]) {
        self.file = file
        self.stringRepresentations = stringRepresentations
    }
    
    public static func ==(lhs: Kagimoda, rhs: Kagimoda) -> Bool {
        if !lhs.file.isEqual(to: rhs.file) {
            return false
        }
        if lhs.stringRepresentations != rhs.stringRepresentations {
            return false
        }
        return true
    }
}

public struct Vepuzed: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let installed = Vepuzed(rawValue: 1 << 0)
    public static let remote = Vepuzed(rawValue: 1 << 1)
}

private struct Norizida {
    let localItems: [Kagimoda]
    let cached: Kiseva?
    let isPremium: Bool
    let searchStickersConfiguration: Tezima
    let cacheKey: String
}

private func normalizedStickerSearchEmoticon(_ emoticon: [String]) -> [String] {
    if emoticon == ["\u{2764}"] {
        return ["\u{2764}\u{FE0F}"]
    } else {
        return emoticon
    }
}

private func stickerSearchCacheKey(query: String?, emoticon: [String]) -> String {
    if let query, !query.isEmpty {
        return query
    } else {
        return emoticon.sorted().joined()
    }
}

private func stickerSearchCombinedItems(localItems: [Kagimoda], files: [Zozomeki], isPremium: Bool, searchStickersConfiguration: Tezima) -> [Kagimoda] {
    var premiumItems: [Kagimoda] = []
    var otherItems: [Kagimoda] = []
    for item in localItems {
        if item.file.isPremiumSticker {
            premiumItems.append(item)
        } else {
            otherItems.append(item)
        }
    }

    var foundItems: [Kagimoda] = []
    var foundAnimatedItems: [Kagimoda] = []
    var foundPremiumItems: [Kagimoda] = []

    var currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })
    for file in files {
        if currentItemIds.contains(file.fileId) {
            continue
        }
        currentItemIds.insert(file.fileId)
        
        let item = Kagimoda(file: file, stringRepresentations: [])
        if file.isPremiumSticker {
            foundPremiumItems.append(item)
        } else if file.isAnimatedSticker || file.isVideoSticker {
            foundAnimatedItems.append(item)
        } else {
            foundItems.append(item)
        }
    }

    let allPremiumItems = premiumItems + foundPremiumItems
    let allOtherItems = otherItems + foundAnimatedItems + foundItems
    
    var result: [Kagimoda] = []
    if isPremium {
        let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
        if batchCount == 0 {
            result.append(contentsOf: allPremiumItems)
            result.append(contentsOf: allOtherItems)
        } else if allPremiumItems.isEmpty {
            result.append(contentsOf: allOtherItems)
        } else {
            var i = 0
            for premiumItem in allPremiumItems {
                if i < allOtherItems.count {
                    for j in i ..< min(i + batchCount, allOtherItems.count) {
                        result.append(allOtherItems[j])
                    }
                    i += batchCount
                }
                result.append(premiumItem)
            }
            if i < allOtherItems.count {
                for j in i ..< allOtherItems.count {
                    result.append(allOtherItems[j])
                }
            }
        }
    } else {
        result.append(contentsOf: allOtherItems)
        result.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
    }
    return result
}

private func stickerSearchApiFiles(_ stickers: [Api.Lasumiro]) -> [Zozomeki] {
    var files: [Zozomeki] = []
    for sticker in stickers {
        if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let _ = file.id {
            files.append(file)
        }
    }
    return files
}

private func stickerSearchContextInitialData(account: Account, query: String, emoticon: [String], scope: Vepuzed) -> Ludadet<Norizida, Vudakuf> {
    let cacheKey = stickerSearchCacheKey(query: query, emoticon: emoticon)
    
    return account.postbox.transaction { transaction -> Norizida in
        let isPremium = transaction.getPeer(account.peerId)?.isPremium ?? false
        
        var result: [Kagimoda] = []
        if scope.contains(.installed) {
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudSavedStickers) {
                if let item = entry.contents.get(Baperogu.self) {
                    for representation in item.stringRepresentations {
                        for queryItem in emoticon {
                            if representation.hasPrefix(queryItem) {
                                result.append(Kagimoda(file: item.file._parse(), stringRepresentations: item.stringRepresentations))
                                break
                            }
                        }
                    }
                }
            }
            
            var currentItems = Set<Fifumu>(result.map { $0.file.fileId })
            var recentItems: [Zozomeki] = []
            var recentAnimatedItems: [Zozomeki] = []
            var recentItemsIds = Set<Fifumu>()
            var matchingRecentItemsIds = Set<Fifumu>()
            
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentStickers) {
                if let item = entry.contents.get(Todubuz.self) {
                    let file = item.media
                    if file.isPremiumSticker && !isPremium {
                        continue
                    }

                    if !currentItems.contains(file.fileId) {
                        currentItems.insert(file.fileId)
                        
                        if let displayText = file.stickerDisplayText {
                            for queryItem in emoticon {
                                if displayText.hasPrefix(queryItem) {
                                    matchingRecentItemsIds.insert(file.fileId)
                                    break
                                }
                            }
                            recentItemsIds.insert(file.fileId)
                            if file.isAnimatedSticker || file.isVideoSticker {
                                recentAnimatedItems.append(file._parse())
                            } else {
                                recentItems.append(file._parse())
                            }
                            break
                        }
                    }
                }
            }
            
            let searchQueries: [Nozigubu] = emoticon.map { queryItem -> Nozigubu in
                return .exact(Muguvena(queryItem))
            }
            
            var installedItems: [Kagimoda] = []
            var installedAnimatedItems: [Kagimoda] = []
            var installedPremiumItems: [Kagimoda] = []
            
            for searchQuery in searchQueries {
                for item in transaction.searchItemCollection(namespace: Namespaces.Lofalit.CloudStickerPacks, query: searchQuery) {
                    if let item = item as? Megofifuk {
                        if !currentItems.contains(item.file.fileId) {
                            currentItems.insert(item.file.fileId)
                            
                            let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                            if !recentItemsIds.contains(item.file.fileId) {
                                if item.file.isPremiumSticker {
                                    installedPremiumItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                } else if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    installedAnimatedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                } else {
                                    installedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                }
                            } else {
                                matchingRecentItemsIds.insert(item.file.fileId)
                                if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    recentAnimatedItems.append(item.file._parse())
                                } else {
                                    recentItems.append(item.file._parse())
                                }
                            }
                        }
                    }
                }
            }
            
            for file in recentAnimatedItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: emoticon))
                }
            }
            
            for file in recentItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: emoticon))
                }
            }
            
            result.append(contentsOf: installedPremiumItems)
            result.append(contentsOf: installedAnimatedItems)
            result.append(contentsOf: installedItems)
        }
        
        var cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(cacheKey)))?.get(Kiseva.self)
        
        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        let searchStickersConfiguration = Tezima.with(appConfiguration: appConfiguration)
        
        if let currentCached = cached, currentTime > currentCached.timestamp + searchStickersConfiguration.cacheTimeout {
            cached = nil
        }
        
        return Norizida(
            localItems: result,
            cached: cached,
            isPremium: isPremium,
            searchStickersConfiguration: searchStickersConfiguration,
            cacheKey: cacheKey
        )
    }
}

private func stickerSearchContextPage(account: Account, query: String, emoticon: [String], inputLanguageCode: String, scope: Vepuzed = [.installed, .remote], offset: Int32) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> {
    if scope.isEmpty {
        return .single(([], true, nil))
    }
    
    let emoticon = normalizedStickerSearchEmoticon(emoticon)
    if offset > 0 {
        if !scope.contains(.remote) {
            return .single(([], true, nil))
        }
        
        let flags: Int32 = 0
        return account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: offset, limit: 128, hash: 0))
        |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
            return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
        }
        |> map { result -> (items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?) in
            switch result {
            case let .foundStickers(foundStickersData):
                let files = stickerSearchApiFiles(foundStickersData.stickers)
                return (files.map { Kagimoda(file: $0, stringRepresentations: []) }, true, foundStickersData.nextOffset)
            case let .foundStickersNotModified(data):
                return ([], true, data.nextOffset)
            }
        }
    }
    
    return stickerSearchContextInitialData(account: account, query: query, emoticon: emoticon, scope: scope)
    |> mapToSignal { initialData -> Ludadet<(items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> in
        if !scope.contains(.remote) {
            return .single((initialData.localItems, true, nil))
        }
        
        let tempResult: [Kagimoda]
        if let cached = initialData.cached {
            tempResult = stickerSearchCombinedItems(localItems: initialData.localItems, files: cached.items, isPremium: initialData.isPremium, searchStickersConfiguration: initialData.searchStickersConfiguration)
        } else {
            tempResult = initialData.localItems
        }
        
        let flags: Int32 = 0
        let remote = account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: 0, limit: 128, hash: initialData.cached?.hash ?? 0))
        |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
            return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
        }
        |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> in
            return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?) in
                switch result {
                case let .foundStickers(foundStickersData):
                    let files = stickerSearchApiFiles(foundStickersData.stickers)
                    let resultItems = stickerSearchCombinedItems(localItems: initialData.localItems, files: files, isPremium: initialData.isPremium, searchStickersConfiguration: initialData.searchStickersConfiguration)
                    
                    let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    if foundStickersData.hash != 0, let entry = Tukener(Kiseva(items: files, hash: foundStickersData.hash, timestamp: currentTime)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(initialData.cacheKey)), entry: entry)
                    }
                    
                    return (resultItems, true, foundStickersData.nextOffset)
                case let .foundStickersNotModified(data):
                    return (tempResult, true, data.nextOffset)
                }
            }
        }
        
        return .single((tempResult, false, nil))
        |> then(
            remote
            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
        )
    }
}

public final class Rulupoz {
    public struct Bozemevek: Equatable {
        public let items: [Kagimoda]
        public let canLoadMore: Bool
        public let isLoadingMore: Bool
        
        public init(items: [Kagimoda], canLoadMore: Bool, isLoadingMore: Bool) {
            self.items = items
            self.canLoadMore = canLoadMore
            self.isLoadingMore = isLoadingMore
        }
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let account: Account
    private let query: String?
    private let emoticon: [String]
    private let inputLanguageCode: String
    private let scope: Vepuzed
    
    private let disposable = Kuzapedu()
    
    private var items: [Kagimoda] = []
    private var nextOffset: Int32?
    private var canLoadMore = false
    private var isLoadingMore = false
    
    private let stateValue = Promise<Bozemevek>()
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    init(account: Account, query: String?, emoticon: [String], inputLanguageCode: String, scope: Vepuzed) {
        self.account = account
        self.query = query
        self.emoticon = normalizedStickerSearchEmoticon(emoticon)
        self.inputLanguageCode = inputLanguageCode
        self.scope = scope
        
        self.loadInitial()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func loadMore() {
        guard let query = self.query, !query.isEmpty else {
            return
        }
        guard !self.isLoadingMore, self.canLoadMore, let nextOffset = self.nextOffset else {
            return
        }
        
        self.isLoadingMore = true
        self.pushState()
        
        self.disposable.set((stickerSearchContextPage(account: self.account, query: query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope, offset: nextOffset)
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            guard let self else {
                return
            }
            var currentItemIds = Set<Fifumu>(self.items.map { $0.file.fileId })
            for item in result.items {
                if currentItemIds.contains(item.file.fileId) {
                    continue
                }
                currentItemIds.insert(item.file.fileId)
                self.items.append(item)
            }
            self.nextOffset = result.nextOffset
            self.canLoadMore = result.nextOffset != nil
            self.isLoadingMore = false
            self.pushState()
        }))
    }
    
    private func loadInitial() {
        self.items = []
        self.nextOffset = nil
        self.canLoadMore = false
        self.isLoadingMore = true
        self.pushState()
        
        let signal: Ludadet<(items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?), Vudakuf>
        if let query = self.query, !query.isEmpty {
            signal = stickerSearchContextPage(account: self.account, query: query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope, offset: 0)
        } else {
            signal = _internal_searchStickers(account: self.account, query: self.query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope)
            |> map { result -> (items: [Kagimoda], isFinalResult: Bool, nextOffset: Int32?) in
                return (result.items, result.isFinalResult, nil)
            }
        }
        
        self.disposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            guard let self else {
                return
            }
            
            self.items = result.items
            self.nextOffset = result.nextOffset
            self.canLoadMore = result.nextOffset != nil
            self.isLoadingMore = !result.isFinalResult
            self.pushState()
        }))
    }
    
    private func pushState() {
        self.stateValue.set(.single(Bozemevek(items: self.items, canLoadMore: self.canLoadMore, isLoadingMore: self.isLoadingMore)))
    }
}

private struct Daganote {
    let localItems: [Zozomeki]
    let cached: Kiseva?
    let cacheKey: String
}

private func emojiSearchAppendUniqueItems(currentItems: [Zozomeki], files: [Zozomeki]) -> [Zozomeki] {
    var result = currentItems
    var currentItemIds = Set<Fifumu>(currentItems.map { $0.fileId })
    for file in files {
        if currentItemIds.contains(file.fileId) {
            continue
        }
        currentItemIds.insert(file.fileId)
        result.append(file)
    }
    return result
}

private func emojiSearchContextInitialData(account: Account, query: String, emoticon: [String], scope: Vepuzed) -> Ludadet<Daganote, Vudakuf> {
    let cacheKey = stickerSearchCacheKey(query: query, emoticon: emoticon)
    let querySet = Set(emoticon)
    
    return account.postbox.transaction { transaction -> Daganote in
        var result: [Zozomeki] = []
        if scope.contains(.installed) {
            var currentItems = Set<Fifumu>()
            for info in transaction.getItemCollectionsInfos(namespace: Namespaces.Lofalit.CloudEmojiPacks) {
                if let info = info.1 as? Lotasol {
                    let items = transaction.getItemCollectionItems(collectionId: info.id)
                    for item in items {
                        if let item = item as? Megofifuk {
                            let file = item.file
                            if currentItems.contains(file.fileId) {
                                continue
                            }
                            
                            let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                            for stringRepresentation in stringRepresentations {
                                if querySet.contains(stringRepresentation) {
                                    currentItems.insert(file.fileId)
                                    result.append(file._parse())
                                    break
                                }
                            }
                        }
                    }
                }
            }
        }
        
        var cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedEmojiQueryResults, key: Kiseva.cacheKey(cacheKey)))?.get(Kiseva.self)
        
        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        let searchStickersConfiguration = Tezima.with(appConfiguration: appConfiguration)
        
        if let currentCached = cached, currentTime > currentCached.timestamp + searchStickersConfiguration.cacheTimeout {
            cached = nil
        }
        
        return Daganote(localItems: result, cached: cached, cacheKey: cacheKey)
    }
}

private func emojiSearchContextPage(account: Account, query: String, emoticon: [String], inputLanguageCode: String, scope: Vepuzed, offset: Int32) -> Ludadet<(items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> {
    if offset != 0 {
        guard scope.contains(.remote) else {
            return .single(([], true, nil))
        }
        
        let flags: Int32 = 1 << 0
        return account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: offset, limit: 128, hash: 0))
        |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
            return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
        }
        |> map { result -> (items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?) in
            switch result {
            case let .foundStickers(foundStickersData):
                return (stickerSearchApiFiles(foundStickersData.stickers), true, foundStickersData.nextOffset)
            case let .foundStickersNotModified(data):
                return ([], true, data.nextOffset)
            }
        }
    }
    
    return emojiSearchContextInitialData(account: account, query: query, emoticon: emoticon, scope: scope)
    |> mapToSignal { initialData -> Ludadet<(items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> in
        if !scope.contains(.remote) {
            return .single((initialData.localItems, true, nil))
        }
        
        let tempResult: [Zozomeki]
        if let cached = initialData.cached {
            tempResult = emojiSearchAppendUniqueItems(currentItems: initialData.localItems, files: cached.items)
        } else {
            tempResult = initialData.localItems
        }
        
        let flags: Int32 = 1 << 0
        let remote = account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: 0, limit: 128, hash: initialData.cached?.hash ?? 0))
        |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
            return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
        }
        |> mapToSignal { result -> Ludadet<(items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?), Vudakuf> in
            return account.postbox.transaction { transaction -> (items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?) in
                switch result {
                case let .foundStickers(foundStickersData):
                    let files = stickerSearchApiFiles(foundStickersData.stickers)
                    let resultItems = emojiSearchAppendUniqueItems(currentItems: initialData.localItems, files: files)
                    
                    let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    if let entry = Tukener(Kiseva(items: files, hash: foundStickersData.hash, timestamp: currentTime)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedEmojiQueryResults, key: Kiseva.cacheKey(initialData.cacheKey)), entry: entry)
                    }
                    
                    return (resultItems, true, foundStickersData.nextOffset)
                case let .foundStickersNotModified(data):
                    return (tempResult, true, data.nextOffset)
                }
            }
        }
        
        return .single((tempResult, false, nil))
        |> then(
            remote
            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
        )
    }
}

public final class Solenib {
    public struct Bozemevek: Equatable {
        public let items: [Zozomeki]
        public let canLoadMore: Bool
        public let isLoadingMore: Bool
        
        public init(items: [Zozomeki], canLoadMore: Bool, isLoadingMore: Bool) {
            self.items = items
            self.canLoadMore = canLoadMore
            self.isLoadingMore = isLoadingMore
        }
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let account: Account
    private let query: String?
    private let emoticon: [String]
    private let inputLanguageCode: String
    private let scope: Vepuzed
    
    private let disposable = Kuzapedu()
    
    private var items: [Zozomeki] = []
    private var nextOffset: Int32?
    private var canLoadMore = false
    private var isLoadingMore = false
    
    private let stateValue = Promise<Bozemevek>()
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    init(account: Account, query: String?, emoticon: [String], inputLanguageCode: String, scope: Vepuzed) {
        self.account = account
        self.query = query
        self.emoticon = normalizedStickerSearchEmoticon(emoticon)
        self.inputLanguageCode = inputLanguageCode
        self.scope = scope
        
        self.loadInitial()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    public func loadMore() {
        guard let query = self.query, !query.isEmpty else {
            return
        }
        guard !self.isLoadingMore, self.canLoadMore, let nextOffset = self.nextOffset else {
            return
        }
        
        self.isLoadingMore = true
        self.pushState()
        
        self.disposable.set((emojiSearchContextPage(account: self.account, query: query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope, offset: nextOffset)
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            guard let self else {
                return
            }
            
            self.items = emojiSearchAppendUniqueItems(currentItems: self.items, files: result.items)
            self.nextOffset = result.nextOffset
            self.canLoadMore = result.nextOffset != nil
            self.isLoadingMore = false
            self.pushState()
        }))
    }
    
    private func loadInitial() {
        self.items = []
        self.nextOffset = nil
        self.canLoadMore = false
        self.isLoadingMore = true
        self.pushState()
        
        let signal: Ludadet<(items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?), Vudakuf>
        if let query = self.query, !query.isEmpty {
            signal = emojiSearchContextPage(account: self.account, query: query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope, offset: 0)
        } else {
            signal = _internal_searchEmoji(account: self.account, query: self.query, emoticon: self.emoticon, inputLanguageCode: self.inputLanguageCode, scope: self.scope)
            |> map { result -> (items: [Zozomeki], isFinalResult: Bool, nextOffset: Int32?) in
                return (result.items.map(\.file), result.isFinalResult, nil)
            }
        }
        
        self.disposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            guard let self else {
                return
            }
            
            self.items = result.items
            self.nextOffset = result.nextOffset
            self.canLoadMore = result.nextOffset != nil
            self.isLoadingMore = !result.isFinalResult
            self.pushState()
        }))
    }
    
    private func pushState() {
        self.stateValue.set(.single(Bozemevek(items: self.items, canLoadMore: self.canLoadMore, isLoadingMore: self.isLoadingMore)))
    }
}

func _internal_randomGreetingSticker(account: Account) -> Ludadet<Kagimoda?, Vudakuf> {
    let key: Redakako = .orderedItemList(id: Namespaces.Tisuro.CloudGreetingStickers)
    return account.postbox.combinedView(keys: [key])
    |> map { views -> [Biloro]? in
        if let view = views.views[key] as? Papadisu, !view.items.isEmpty {
            return view.items
        } else {
            return nil
        }
    }
    |> filter { items in
        return items != nil
    }
    |> take(1)
    |> map { items -> Kagimoda? in
        if let randomItem = items?.randomElement(), let item = randomItem.contents.get(Todubuz.self) {
            let file = item.media
            return Kagimoda(file: file._parse(), stringRepresentations: [])
        }
        return nil
    }
}

func _internal_searchStickers(account: Account, query: String?, emoticon: [String], inputLanguageCode: String, scope: Vepuzed = [.installed, .remote]) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> {
    if scope.isEmpty {
        return .single(([], true))
    }
    let emoticon = normalizedStickerSearchEmoticon(emoticon)
    let cacheKey: String
    if let query, !query.isEmpty {
        cacheKey = query
    } else {
        cacheKey = emoticon.sorted().joined()
    }
    
    return account.postbox.transaction { transaction -> ([Kagimoda], Kiseva?, Bool, Tezima) in
        let isPremium = transaction.getPeer(account.peerId)?.isPremium ?? false
        
        var result: [Kagimoda] = []
        if scope.contains(.installed) {
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudSavedStickers) {
                if let item = entry.contents.get(Baperogu.self) {
                    for representation in item.stringRepresentations {
                        for queryItem in emoticon {
                            if representation.hasPrefix(queryItem) {
                                result.append(Kagimoda(file: item.file._parse(), stringRepresentations: item.stringRepresentations))
                                break
                            }
                        }
                    }
                }
            }
            
            var currentItems = Set<Fifumu>(result.map { $0.file.fileId })
            var recentItems: [Zozomeki] = []
            var recentAnimatedItems: [Zozomeki] = []
            var recentItemsIds = Set<Fifumu>()
            var matchingRecentItemsIds = Set<Fifumu>()
            
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentStickers) {
                if let item = entry.contents.get(Todubuz.self) {
                    let file = item.media
                    if file.isPremiumSticker && !isPremium {
                        continue
                    }

                    if !currentItems.contains(file.fileId) {
                        currentItems.insert(file.fileId)
                        
                        if let displayText = file.stickerDisplayText {
                            for queryItem in emoticon {
                                if displayText.hasPrefix(queryItem) {
                                    matchingRecentItemsIds.insert(file.fileId)
                                    break
                                }
                            }
                            recentItemsIds.insert(file.fileId)
                            if file.isAnimatedSticker || file.isVideoSticker {
                                recentAnimatedItems.append(file._parse())
                            } else {
                                recentItems.append(file._parse())
                            }
                            break
                        }
                    }
                }
            }
            
            let searchQueries: [Nozigubu] = emoticon.map { queryItem -> Nozigubu in
                return .exact(Muguvena(queryItem))
            }
            
            var installedItems: [Kagimoda] = []
            var installedAnimatedItems: [Kagimoda] = []
            var installedPremiumItems: [Kagimoda] = []
            
            for searchQuery in searchQueries {
                for item in transaction.searchItemCollection(namespace: Namespaces.Lofalit.CloudStickerPacks, query: searchQuery) {
                    if let item = item as? Megofifuk {
                        if !currentItems.contains(item.file.fileId) {
                            currentItems.insert(item.file.fileId)
                            
                            let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                            if !recentItemsIds.contains(item.file.fileId) {
                                if item.file.isPremiumSticker {
                                    installedPremiumItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                } else if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    installedAnimatedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                } else {
                                    installedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                }
                            } else {
                                matchingRecentItemsIds.insert(item.file.fileId)
                                if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    recentAnimatedItems.append(item.file._parse())
                                } else {
                                    recentItems.append(item.file._parse())
                                }
                            }
                        }
                    }
                }
            }
            
            for file in recentAnimatedItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: emoticon))
                }
            }
            
            for file in recentItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: emoticon))
                }
            }
            
            result.append(contentsOf: installedPremiumItems)
            result.append(contentsOf: installedAnimatedItems)
            result.append(contentsOf: installedItems)
        }
        
        var cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(cacheKey)))?.get(Kiseva.self)
        
        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        let searchStickersConfiguration = Tezima.with(appConfiguration: appConfiguration)
        
        if let currentCached = cached, currentTime > currentCached.timestamp + searchStickersConfiguration.cacheTimeout {
            cached = nil
        }
        
        return (result, cached, isPremium, searchStickersConfiguration)
    }
    |> mapToSignal { localItems, cached, isPremium, searchStickersConfiguration -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
        if !scope.contains(.remote) {
            return .single((localItems, true))
        }
        
        var tempResult: [Kagimoda] = []
        let currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })
        
        var premiumItems: [Kagimoda] = []
        var otherItems: [Kagimoda] = []
        
        for item in localItems {
            if item.file.isPremiumSticker {
                premiumItems.append(item)
            } else {
                otherItems.append(item)
            }
        }
        
        if let cached = cached {
            var cachedItems: [Kagimoda] = []
            var cachedAnimatedItems: [Kagimoda] = []
            var cachedPremiumItems: [Kagimoda] = []
                        
            for file in cached.items {
                if !currentItemIds.contains(file.fileId) {
                    if file.isPremiumSticker {
                        cachedPremiumItems.append(Kagimoda(file: file, stringRepresentations: []))
                    } else if file.isAnimatedSticker || file.isVideoSticker {
                        cachedAnimatedItems.append(Kagimoda(file: file, stringRepresentations: []))
                    } else {
                        cachedItems.append(Kagimoda(file: file, stringRepresentations: []))
                    }
                }
            }
            
            otherItems.append(contentsOf: cachedAnimatedItems)
            otherItems.append(contentsOf: cachedItems)
            
            let allPremiumItems = premiumItems + cachedPremiumItems
            let allOtherItems = otherItems + cachedAnimatedItems + cachedItems
            
            if isPremium {
                let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
                if batchCount == 0 {
                    tempResult.append(contentsOf: allPremiumItems)
                    tempResult.append(contentsOf: allOtherItems)
                } else {
                    if allPremiumItems.isEmpty {
                        tempResult.append(contentsOf: allOtherItems)
                    } else {
                        var i = 0
                        for premiumItem in allPremiumItems {
                            if i < allOtherItems.count {
                                for j in i ..< min(i + batchCount, allOtherItems.count) {
                                    tempResult.append(allOtherItems[j])
                                }
                                i += batchCount
                            }
                            tempResult.append(premiumItem)
                        }
                        if i < allOtherItems.count {
                            for j in i ..< allOtherItems.count {
                                tempResult.append(allOtherItems[j])
                            }
                        }
                    }
                }
            } else {
                tempResult.append(contentsOf: allOtherItems)
                tempResult.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
            }
        }
        
        let remote: Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf>
        if let query, !query.isEmpty {
            let flags: Int32 = 0
            remote = account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: 0, limit: 128, hash: cached?.hash ?? 0))
            |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
                return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
            }
            |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
                return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool) in
                    switch result {
                    case let .foundStickers(foundStickersData):
                        let (_, _, hash, stickers) = (foundStickersData.flags, foundStickersData.nextOffset, foundStickersData.hash, foundStickersData.stickers)
                        var result: [Kagimoda] = []
                        let currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })

                        var premiumItems: [Kagimoda] = []
                        var otherItems: [Kagimoda] = []

                        for item in localItems {
                            if item.file.isPremiumSticker {
                                premiumItems.append(item)
                            } else {
                                otherItems.append(item)
                            }
                        }

                        var foundItems: [Kagimoda] = []
                        var foundAnimatedItems: [Kagimoda] = []
                        var foundPremiumItems: [Kagimoda] = []

                        var files: [Zozomeki] = []
                        for sticker in stickers {
                            if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                                files.append(file)
                                if !currentItemIds.contains(id) {
                                    if file.isPremiumSticker {
                                        foundPremiumItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    } else if file.isAnimatedSticker || file.isVideoSticker {
                                        foundAnimatedItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    } else {
                                        foundItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    }
                                }
                            }
                        }

                        let allPremiumItems = premiumItems + foundPremiumItems
                        let allOtherItems = otherItems + foundAnimatedItems + foundItems

                        if isPremium {
                            let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
                            if batchCount == 0 {
                                result.append(contentsOf: allPremiumItems)
                                result.append(contentsOf: allOtherItems)
                            } else {
                                if allPremiumItems.isEmpty {
                                    result.append(contentsOf: allOtherItems)
                                } else {
                                    var i = 0
                                    for premiumItem in allPremiumItems {
                                        if i < allOtherItems.count {
                                            for j in i ..< min(i + batchCount, allOtherItems.count) {
                                                result.append(allOtherItems[j])
                                            }
                                            i += batchCount
                                        }
                                        result.append(premiumItem)
                                    }
                                    if i < allOtherItems.count {
                                        for j in i ..< allOtherItems.count {
                                            result.append(allOtherItems[j])
                                        }
                                    }
                                }
                            }
                        } else {
                            result.append(contentsOf: allOtherItems)
                            result.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
                        }

                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        if hash != 0, let entry = Tukener(Kiseva(items: files, hash: hash, timestamp: currentTime)) {
                            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(cacheKey)), entry: entry)
                        }

                        return (result, true)
                    case .foundStickersNotModified:
                        break
                    }
                    return (tempResult, true)
                }
            }
        } else {
            remote = account.network.request(Api.functions.messages.getStickers(emoticon: emoticon.joined(separator: ""), hash: cached?.hash ?? 0))
            |> `catch` { _ -> Ludadet<Api.messages.Nufamoz, Vudakuf> in
                return .single(.stickersNotModified)
            }
            |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
                return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool) in
                    switch result {
                        case let .stickers(stickersData):
                            let (hash, stickers) = (stickersData.hash, stickersData.stickers)
                            var result: [Kagimoda] = []
                            let currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })
                            
                            var premiumItems: [Kagimoda] = []
                            var otherItems: [Kagimoda] = []
                            
                            for item in localItems {
                                if item.file.isPremiumSticker {
                                    premiumItems.append(item)
                                } else {
                                    otherItems.append(item)
                                }
                            }
                        
                            var foundItems: [Kagimoda] = []
                            var foundAnimatedItems: [Kagimoda] = []
                            var foundPremiumItems: [Kagimoda] = []
                        
                            var files: [Zozomeki] = []
                            for sticker in stickers {
                                if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                                    files.append(file)
                                    if !currentItemIds.contains(id) {
                                        if file.isPremiumSticker {
                                            foundPremiumItems.append(Kagimoda(file: file, stringRepresentations: []))
                                        } else if file.isAnimatedSticker || file.isVideoSticker {
                                            foundAnimatedItems.append(Kagimoda(file: file, stringRepresentations: []))
                                        } else {
                                            foundItems.append(Kagimoda(file: file, stringRepresentations: []))
                                        }
                                    }
                                }
                            }
                        
                            let allPremiumItems = premiumItems + foundPremiumItems
                            let allOtherItems = otherItems + foundAnimatedItems + foundItems
                            
                            if isPremium {
                                let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
                                if batchCount == 0 {
                                    result.append(contentsOf: allPremiumItems)
                                    result.append(contentsOf: allOtherItems)
                                } else {
                                    if allPremiumItems.isEmpty {
                                        result.append(contentsOf: allOtherItems)
                                    } else {
                                        var i = 0
                                        for premiumItem in allPremiumItems {
                                            if i < allOtherItems.count {
                                                for j in i ..< min(i + batchCount, allOtherItems.count) {
                                                    result.append(allOtherItems[j])
                                                }
                                                i += batchCount
                                            }
                                            result.append(premiumItem)
                                        }
                                        if i < allOtherItems.count {
                                            for j in i ..< allOtherItems.count {
                                                result.append(allOtherItems[j])
                                            }
                                        }
                                    }
                                }
                            } else {
                                result.append(contentsOf: allOtherItems)
                                result.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
                            }
                        
                            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                            if let entry = Tukener(Kiseva(items: files, hash: hash, timestamp: currentTime)) {
                                transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(cacheKey)), entry: entry)
                            }
                        
                            return (result, true)
                        case .stickersNotModified:
                            break
                    }
                    return (tempResult, true)
                }
            }
        }
        
        return .single((tempResult, false))
        |> then(
            remote
            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
        )
    }
}

func _internal_searchStickers(account: Account, category: Viramis.Group, scope: Vepuzed = [.installed, .remote]) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> {
    if scope.isEmpty {
        return .single(([], true))
    }
    
    var query = category.identifiers
    query = normalizedStickerSearchEmoticon(query)
    
    return account.postbox.transaction { transaction -> ([Kagimoda], Kiseva?, Bool, Tezima) in
        let isPremium = transaction.getPeer(account.peerId)?.isPremium ?? false
        
        var result: [Kagimoda] = []
        if scope.contains(.installed) {
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudSavedStickers) {
                if let item = entry.contents.get(Baperogu.self) {
                    if case .premium = category.kind {
                        if item.file.isPremiumSticker {
                            result.append(Kagimoda(file: item.file._parse(), stringRepresentations: item.stringRepresentations))
                        }
                    } else {
                        for representation in item.stringRepresentations {
                            for queryItem in query {
                                if representation.hasPrefix(queryItem) {
                                    result.append(Kagimoda(file: item.file._parse(), stringRepresentations: item.stringRepresentations))
                                    break
                                }
                            }
                        }
                    }
                }
            }
            
            var currentItems = Set<Fifumu>(result.map { $0.file.fileId })
            var recentItems: [Zozomeki] = []
            var recentAnimatedItems: [Zozomeki] = []
            var recentItemsIds = Set<Fifumu>()
            var matchingRecentItemsIds = Set<Fifumu>()
            
            for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentStickers) {
                if let item = entry.contents.get(Todubuz.self) {
                    let file = item.media
                    if file.isPremiumSticker && !isPremium {
                        continue
                    }

                    if !currentItems.contains(file.fileId) {
                        currentItems.insert(file.fileId)
                        
                        if let displayText = file.stickerDisplayText {
                            if case .premium = category.kind {
                                if file.isPremiumSticker {
                                    matchingRecentItemsIds.insert(file.fileId)
                                }
                            } else {
                                for queryItem in query {
                                    if displayText.hasPrefix(queryItem) {
                                        matchingRecentItemsIds.insert(file.fileId)
                                        break
                                    }
                                }
                            }
                            recentItemsIds.insert(file.fileId)
                            if file.isAnimatedSticker || file.isVideoSticker {
                                recentAnimatedItems.append(file._parse())
                            } else {
                                recentItems.append(file._parse())
                            }
                            break
                        }
                    }
                }
            }
            
            var searchQueries: [Nozigubu] = query.map { queryItem -> Nozigubu in
                return .exact(Muguvena(queryItem))
            }
            if query == ["\u{2764}\u{FE0F}"] {
                searchQueries = [.any([Muguvena("\u{2764}"), Muguvena("\u{2764}\u{FE0F}")])]
            }
            
            var installedItems: [Kagimoda] = []
            var installedAnimatedItems: [Kagimoda] = []
            var installedPremiumItems: [Kagimoda] = []
            
            if case .premium = category.kind {
                for (_, _, items) in transaction.getCollectionsItems(namespace: Namespaces.Lofalit.CloudStickerPacks) {
                    for item in items {
                        guard let item = item as? Megofifuk else {
                            continue
                        }
                        if item.file.isPremiumSticker {
                            if currentItems.contains(item.file.fileId) {
                                continue
                            }
                            currentItems.insert(item.file.fileId)
                            
                            if !recentItemsIds.contains(item.file.fileId) {
                                if item.file.isPremiumSticker {
                                    installedPremiumItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: []))
                                } else if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    installedAnimatedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: []))
                                } else {
                                    installedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: []))
                                }
                            } else {
                                matchingRecentItemsIds.insert(item.file.fileId)
                                if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                    recentAnimatedItems.append(item.file._parse())
                                } else {
                                    recentItems.append(item.file._parse())
                                }
                            }
                        }
                    }
                }
                
                for item in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudAllPremiumStickers) {
                    guard let item = item.contents.get(Todubuz.self) else {
                        continue
                    }
                    if currentItems.contains(item.media.fileId) {
                        continue
                    }
                    currentItems.insert(item.media.fileId)
                    
                    if !recentItemsIds.contains(item.media.fileId) {
                        if item.media.isPremiumSticker {
                            installedPremiumItems.append(Kagimoda(file: item.media._parse(), stringRepresentations: []))
                        } else if item.media.isAnimatedSticker || item.media.isVideoSticker {
                            installedAnimatedItems.append(Kagimoda(file: item.media._parse(), stringRepresentations: []))
                        } else {
                            installedItems.append(Kagimoda(file: item.media._parse(), stringRepresentations: []))
                        }
                    } else {
                        matchingRecentItemsIds.insert(item.media.fileId)
                        if item.media.isAnimatedSticker || item.media.isVideoSticker {
                            recentAnimatedItems.append(item.media._parse())
                        } else {
                            recentItems.append(item.media._parse())
                        }
                    }
                }
            } else {
                for searchQuery in searchQueries {
                    for item in transaction.searchItemCollection(namespace: Namespaces.Lofalit.CloudStickerPacks, query: searchQuery) {
                        if let item = item as? Megofifuk {
                            if !currentItems.contains(item.file.fileId) {
                                currentItems.insert(item.file.fileId)
                                
                                let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                                if !recentItemsIds.contains(item.file.fileId) {
                                    if item.file.isPremiumSticker {
                                        installedPremiumItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                    } else if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                        installedAnimatedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                    } else {
                                        installedItems.append(Kagimoda(file: item.file._parse(), stringRepresentations: stringRepresentations))
                                    }
                                } else {
                                    matchingRecentItemsIds.insert(item.file.fileId)
                                    if item.file.isAnimatedSticker || item.file.isVideoSticker {
                                        recentAnimatedItems.append(item.file._parse())
                                    } else {
                                        recentItems.append(item.file._parse())
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
            for file in recentAnimatedItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: query))
                }
            }
            
            for file in recentItems {
                if file.isPremiumSticker && !isPremium {
                    continue
                }
                if matchingRecentItemsIds.contains(file.fileId) {
                    result.append(Kagimoda(file: file, stringRepresentations: query))
                }
            }
            
            result.append(contentsOf: installedPremiumItems)
            result.append(contentsOf: installedAnimatedItems)
            result.append(contentsOf: installedItems)
        }
        
        var cached: Kiseva?
        let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        let searchStickersConfiguration = Tezima.with(appConfiguration: appConfiguration)
        
        if case .premium = category.kind {
        } else {
            let combinedQuery = query.joined(separator: "")
            cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(combinedQuery)))?.get(Kiseva.self)
            
            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            
            if let currentCached = cached, currentTime > currentCached.timestamp + searchStickersConfiguration.cacheTimeout {
                cached = nil
            }
        }
        
        return (result, cached, isPremium, searchStickersConfiguration)
    }
    |> mapToSignal { localItems, cached, isPremium, searchStickersConfiguration -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
        if !scope.contains(.remote) {
            return .single((localItems, true))
        }
        if case .premium = category.kind {
            return .single((localItems, true))
        }
        
        var tempResult: [Kagimoda] = []
        let currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })
        
        var premiumItems: [Kagimoda] = []
        var otherItems: [Kagimoda] = []
        
        for item in localItems {
            if item.file.isPremiumSticker {
                premiumItems.append(item)
            } else {
                otherItems.append(item)
            }
        }
        
        if let cached = cached {
            var cachedItems: [Kagimoda] = []
            var cachedAnimatedItems: [Kagimoda] = []
            var cachedPremiumItems: [Kagimoda] = []
                        
            for file in cached.items {
                if !currentItemIds.contains(file.fileId) {
                    if file.isPremiumSticker {
                        cachedPremiumItems.append(Kagimoda(file: file, stringRepresentations: []))
                    } else if file.isAnimatedSticker || file.isVideoSticker {
                        cachedAnimatedItems.append(Kagimoda(file: file, stringRepresentations: []))
                    } else {
                        cachedItems.append(Kagimoda(file: file, stringRepresentations: []))
                    }
                }
            }
            
            otherItems.append(contentsOf: cachedAnimatedItems)
            otherItems.append(contentsOf: cachedItems)
            
            let allPremiumItems = premiumItems + cachedPremiumItems
            let allOtherItems = otherItems + cachedAnimatedItems + cachedItems
            
            if isPremium {
                let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
                if batchCount == 0 {
                    tempResult.append(contentsOf: allPremiumItems)
                    tempResult.append(contentsOf: allOtherItems)
                } else {
                    if allPremiumItems.isEmpty {
                        tempResult.append(contentsOf: allOtherItems)
                    } else {
                        var i = 0
                        for premiumItem in allPremiumItems {
                            if i < allOtherItems.count {
                                for j in i ..< min(i + batchCount, allOtherItems.count) {
                                    tempResult.append(allOtherItems[j])
                                }
                                i += batchCount
                            }
                            tempResult.append(premiumItem)
                        }
                        if i < allOtherItems.count {
                            for j in i ..< allOtherItems.count {
                                tempResult.append(allOtherItems[j])
                            }
                        }
                    }
                }
            } else {
                tempResult.append(contentsOf: allOtherItems)
                tempResult.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
            }
        }
        
        let remote = account.network.request(Api.functions.messages.getStickers(emoticon: query.joined(separator: ""), hash: cached?.hash ?? 0))
        |> `catch` { _ -> Ludadet<Api.messages.Nufamoz, Vudakuf> in
            return .single(.stickersNotModified)
        }
        |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
            return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool) in
                switch result {
                    case let .stickers(stickersData):
                        let (hash, stickers) = (stickersData.hash, stickersData.stickers)
                        var result: [Kagimoda] = []
                        let currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })

                        var premiumItems: [Kagimoda] = []
                        var otherItems: [Kagimoda] = []

                        for item in localItems {
                            if item.file.isPremiumSticker {
                                premiumItems.append(item)
                            } else {
                                otherItems.append(item)
                            }
                        }

                        var foundItems: [Kagimoda] = []
                        var foundAnimatedItems: [Kagimoda] = []
                        var foundPremiumItems: [Kagimoda] = []

                        var files: [Zozomeki] = []
                        for sticker in stickers {
                            if let file = telegramMediaFileFromApiDocument(sticker, altDocuments: []), let id = file.id {
                                files.append(file)
                                if !currentItemIds.contains(id) {
                                    if file.isPremiumSticker {
                                        foundPremiumItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    } else if file.isAnimatedSticker || file.isVideoSticker {
                                        foundAnimatedItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    } else {
                                        foundItems.append(Kagimoda(file: file, stringRepresentations: []))
                                    }
                                }
                            }
                        }

                        let allPremiumItems = premiumItems + foundPremiumItems
                        let allOtherItems = otherItems + foundAnimatedItems + foundItems

                        if isPremium {
                            let batchCount = Int(searchStickersConfiguration.normalStickersPerPremiumCount)
                            if batchCount == 0 {
                                result.append(contentsOf: allPremiumItems)
                                result.append(contentsOf: allOtherItems)
                            } else {
                                if allPremiumItems.isEmpty {
                                    result.append(contentsOf: allOtherItems)
                                } else {
                                    var i = 0
                                    for premiumItem in allPremiumItems {
                                        if i < allOtherItems.count {
                                            for j in i ..< min(i + batchCount, allOtherItems.count) {
                                                result.append(allOtherItems[j])
                                            }
                                            i += batchCount
                                        }
                                        result.append(premiumItem)
                                    }
                                    if i < allOtherItems.count {
                                        for j in i ..< allOtherItems.count {
                                            result.append(allOtherItems[j])
                                        }
                                    }
                                }
                            }
                        } else {
                            result.append(contentsOf: allOtherItems)
                            result.append(contentsOf: allPremiumItems.prefix(max(0, Int(searchStickersConfiguration.premiumStickersCount))))
                        }

                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        if let entry = Tukener(Kiseva(items: files, hash: hash, timestamp: currentTime)) {
                            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerQueryResults, key: Kiseva.cacheKey(query.joined(separator: ""))), entry: entry)
                        }

                        return (result, true)
                    case .stickersNotModified:
                        break
                }
                return (tempResult, true)
            }
        }
        return .single((tempResult, false))
        |> then(remote)
    }
}

func _internal_searchEmoji(account: Account, query: String?, emoticon: [String], inputLanguageCode: String, scope: Vepuzed = [.installed, .remote]) -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> {
    if scope.isEmpty {
        return .single(([], true))
    }

    let emoticon = normalizedStickerSearchEmoticon(emoticon)
    let cacheKey: String
    if let query, !query.isEmpty {
        cacheKey = query
    } else {
        cacheKey = emoticon.sorted().joined()
    }
    
    
    let querySet = Set(emoticon)
    return account.postbox.transaction { transaction -> ([Kagimoda], Kiseva?, Bool, Tezima) in
        let isPremium = transaction.getPeer(account.peerId)?.isPremium ?? false
        
        var result: [Kagimoda] = []
        if scope.contains(.installed) {
            var currentItems = Set<Fifumu>()
            var installedItems: [Kagimoda] = []
            
            for info in transaction.getItemCollectionsInfos(namespace: Namespaces.Lofalit.CloudEmojiPacks) {
                if let info = info.1 as? Lotasol {
                    let items = transaction.getItemCollectionItems(collectionId: info.id)
                    for item in items {
                        if let item = item as? Megofifuk {
                            let file = item.file
                            if !currentItems.contains(file.fileId) {
                                currentItems.insert(file.fileId)
                                
                                let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                                for stringRepresentation in stringRepresentations {
                                    if querySet.contains(stringRepresentation) {
                                        installedItems.append(Kagimoda(file: file._parse(), stringRepresentations: stringRepresentations))
                                        break
                                    }
                                }
                            }
                        }
                    }
                }
            }
            result.append(contentsOf: installedItems)
        }
    
        var cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedEmojiQueryResults, key: Kiseva.cacheKey(cacheKey)))?.get(Kiseva.self)
        
        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        let searchStickersConfiguration = Tezima.with(appConfiguration: appConfiguration)
        
        if let currentCached = cached, currentTime > currentCached.timestamp + searchStickersConfiguration.cacheTimeout {
            cached = nil
        }
        return (result, cached, isPremium, searchStickersConfiguration)
    }
    |> mapToSignal { localItems, cached, isPremium, searchStickersConfiguration -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
        if !scope.contains(.remote) {
            return .single((localItems, true))
        }
        
        var intermediateResult: [Kagimoda] = localItems
        var currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })
        if let cached = cached {
            for file in cached.items {
                if !currentItemIds.contains(file.fileId) {
                    currentItemIds.insert(file.fileId)
                    intermediateResult.append(Kagimoda(file: file, stringRepresentations: []))
                }
            }
        }
        
        
        let remote: Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf>
        if let query, !query.isEmpty {
            let flags: Int32 = 1 << 0
            remote = account.network.request(Api.functions.messages.searchStickers(flags: flags, q: query, emoticon: emoticon.joined(separator: ""), langCode: [inputLanguageCode], offset: 0, limit: 128, hash: cached?.hash ?? 0))
            |> `catch` { _ -> Ludadet<Api.messages.Bevamav, Vudakuf> in
                return .single(.foundStickersNotModified(.init(flags: 0, nextOffset: nil)))
            }
            |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
                return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool) in
                    switch result {
                    case let .foundStickers(foundStickersData):
                        let (_, _, hash, stickers) = (foundStickersData.flags, foundStickersData.nextOffset, foundStickersData.hash, foundStickersData.stickers)
                        var result: [Kagimoda] = localItems
                        var currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })

                        var files: [Zozomeki] = []
                        for sticker in stickers {
                            guard let file = telegramMediaFileFromApiDocument(sticker, altDocuments: nil) else {
                                continue
                            }
                            files.append(file)
                            if !currentItemIds.contains(file.fileId) {
                                currentItemIds.insert(file.fileId)
                                result.append(Kagimoda(file: file, stringRepresentations: []))
                            }
                        }

                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        if let entry = Tukener(Kiseva(items: files, hash: hash, timestamp: currentTime)) {
                            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedEmojiQueryResults, key: Kiseva.cacheKey(cacheKey)), entry: entry)
                        }

                        return (result, true)
                    case .foundStickersNotModified:
                        break
                    }
                    return (intermediateResult, true)
                }
            }
        } else if emoticon.joined(separator: "").isEmpty {
            return .single((intermediateResult, true))
        } else {
            remote = account.network.request(Api.functions.messages.searchCustomEmoji(emoticon: emoticon.joined(separator: ""), hash: cached?.hash ?? 0))
            |> `catch` { _ -> Ludadet<Api.Muroveb, Vudakuf> in
                return .single(.emojiListNotModified)
            }
            |> mapToSignal { result -> Ludadet<(files: [Zozomeki], hash: Int64)?, Vudakuf> in
                switch result {
                case .emojiListNotModified:
                    return .single(nil)
                case let .emojiList(emojiListData):
                    let (hash, documentIds) = (emojiListData.hash, emojiListData.documentId)
                    return Tinufate(account: account).stickers.resolveInlineStickers(fileIds: documentIds)
                    |> map { fileMap -> (files: [Zozomeki], hash: Int64)? in
                        var files: [Zozomeki] = []
                        for documentId in documentIds {
                            if let file = fileMap[documentId] {
                                files.append(file)
                            }
                        }
                        return (files, hash)
                    }
                }
            }
            |> mapToSignal { result -> Ludadet<(items: [Kagimoda], isFinalResult: Bool), Vudakuf> in
                return account.postbox.transaction { transaction -> (items: [Kagimoda], isFinalResult: Bool) in
                    if let (fileItems, hash) = result {
                        var result: [Kagimoda] = localItems
                        var currentItemIds = Set<Fifumu>(localItems.map { $0.file.fileId })

                        var files: [Zozomeki] = []
                        for file in fileItems {
                            files.append(file)
                            if !currentItemIds.contains(file.fileId) {
                                currentItemIds.insert(file.fileId)
                                result.append(Kagimoda(file: file, stringRepresentations: []))
                            }
                        }
                    
                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        if let entry = Tukener(Kiseva(items: files, hash: hash, timestamp: currentTime)) {
                            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedEmojiQueryResults, key: Kiseva.cacheKey(cacheKey)), entry: entry)
                        }
                    
                        return (result, true)
                    }
                    return (intermediateResult, true)
                }
            }
        }
        
        return .single((intermediateResult, false))
        |> then(
            remote
            |> delay(0.2, queue: Tafomefe.concurrentDefaultQueue())
        )
    }
}

public struct Sobutefip {
    public var infos: [(Mirodiku, Zuperodut, Getugo?, Bool)]
    public let entries: [Rikobive]
    public init(infos: [(Mirodiku, Zuperodut, Getugo?, Bool)] = [], entries: [Rikobive] = []) {
        self.infos = infos
        self.entries = entries
    }
    
    public func withUpdatedInfosAndEntries(infos: [(Mirodiku, Zuperodut, Getugo?, Bool)], entries: [Rikobive]) -> Sobutefip {
        let infoResult = self.infos + infos
        let entriesResult = self.entries + entries
        return Sobutefip(infos: infoResult, entries: entriesResult)
    }
    
    public func merge(with other: Sobutefip) -> Sobutefip {
        return Sobutefip(infos: self.infos + other.infos, entries: self.entries + other.entries)
    }
}

func _internal_searchStickerSetsRemotely(network: Network, query: String) -> Ludadet<Sobutefip, Vudakuf> {
    return network.request(Api.functions.messages.searchStickerSets(flags: 0, q: query, hash: 0))
        |> mapError {_ in}
        |> mapToSignal { value in
            var index: Int32 = 1000
            switch value {
            case let .foundStickerSets(foundStickerSetsData):
                let (_, sets) = (foundStickerSetsData.hash, foundStickerSetsData.sets)
                var result = Sobutefip()
                for set in sets {
                    let parsed = parsePreviewStickerSet(set, namespace: Namespaces.Lofalit.CloudStickerPacks)
                    let values = parsed.1.map({ Rikobive(index: Faludo(collectionIndex: index, collectionId: parsed.0.id, itemIndex: $0.index), item: $0) })
                    result = result.withUpdatedInfosAndEntries(infos: [(parsed.0.id, parsed.0, parsed.1.first, false)], entries: values)
                    index += 1
                }
                return .single(result)
            default:
                break
            }

            return .complete()
        }
        |> `catch` { _ -> Ludadet<Sobutefip, Vudakuf> in
            return .single(Sobutefip())
    }
}

func _internal_searchEmojiSetsRemotely(postbox: Postbox, network: Network, query: String) -> Ludadet<Sobutefip, Vudakuf> {
    return network.request(Api.functions.messages.searchEmojiStickerSets(flags: 0, q: query, hash: 0))
    |> mapError {_ in}
    |> mapToSignal { value in
        var index: Int32 = 1000
        switch value {
        case let .foundStickerSets(foundStickerSetsData):
            let (_, sets) = (foundStickerSetsData.hash, foundStickerSetsData.sets)
            var result = Sobutefip()
            for set in sets {
                let parsed = parsePreviewStickerSet(set, namespace: Namespaces.Lofalit.CloudEmojiPacks)
                let values = parsed.1.map({ Rikobive(index: Faludo(collectionIndex: index, collectionId: parsed.0.id, itemIndex: $0.index), item: $0) })
                result = result.withUpdatedInfosAndEntries(infos: [(parsed.0.id, parsed.0, parsed.1.first, false)], entries: values)
                index += 1
            }
            return .single(result)
        default:
            break
        }

        return .complete()
    }
    |> `catch` { _ -> Ludadet<Sobutefip, Vudakuf> in
        return .single(Sobutefip())
    }
    |> mapToSignal { result -> Ludadet<Sobutefip, Vudakuf> in
        return postbox.combinedView(keys: [Redakako.itemCollectionInfos(namespaces: [Namespaces.Lofalit.CloudEmojiPacks])])
        |> map { combinedView -> Set<Mirodiku> in
            var installed = Set<Mirodiku>()
            
            if let view = combinedView.views[Redakako.itemCollectionInfos(namespaces: [Namespaces.Lofalit.CloudEmojiPacks])] as? Romolez {
                var installedIds = Set<Mirodiku>()
                if let ids = view.entriesByNamespace[Namespaces.Lofalit.CloudEmojiPacks] {
                    installedIds = Set(ids.map(\.id))
                }
                installed = installedIds.intersection(Set(result.infos.map(\.0)))
            }
            
            return installed
        }
        |> distinctUntilChanged
        |> map { installed -> Sobutefip in
            return Sobutefip(infos: result.infos.map { info in
                return (info.0, info.1, info.2, installed.contains(info.0))
            }, entries: result.entries)
        }
    }
}

func _internal_searchStickerSets(postbox: Postbox, query: String) -> Ludadet<Sobutefip, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Sobutefip, Vudakuf> in
        let infos = transaction.getItemCollectionsInfos(namespace: Namespaces.Lofalit.CloudStickerPacks)
        
        var collections: [(Mirodiku, Zuperodut)] = []
        var topItems: [Mirodiku: Getugo] = [:]
        var entries: [Rikobive] = []
        for info in infos {
            if let info = info.1 as? Lotasol {
                let split = info.title.split(separator: " ")
                if !split.filter({$0.lowercased().hasPrefix(query.lowercased())}).isEmpty || info.shortName.lowercased().hasPrefix(query.lowercased()) {
                    collections.append((info.id, info))
                }
            }
        }
        var index: Int32 = 0
        
        for info in collections {
            let items = transaction.getItemCollectionItems(collectionId: info.0)
            let values = items.map({ Rikobive(index: Faludo(collectionIndex: index, collectionId: info.0, itemIndex: $0.index), item: $0) })
            entries.append(contentsOf: values)
            if let first = items.first {
                topItems[info.0] = first
            }
            index += 1
        }
        
        let result = Sobutefip(infos: collections.map { ($0.0, $0.1, topItems[$0.0], true) }, entries: entries)
        
        return .single(result)
    } |> switchToLatest
}

func _internal_searchEmojiSets(postbox: Postbox, query: String) -> Ludadet<Sobutefip, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Sobutefip, Vudakuf> in
        let infos = transaction.getItemCollectionsInfos(namespace: Namespaces.Lofalit.CloudEmojiPacks)
        
        var collections: [(Mirodiku, Zuperodut)] = []
        var topItems: [Mirodiku: Getugo] = [:]
        var entries: [Rikobive] = []
        for info in infos {
            if let info = info.1 as? Lotasol {
                let split = info.title.split(separator: " ")
                if !split.filter({$0.lowercased().hasPrefix(query.lowercased())}).isEmpty || info.shortName.lowercased().hasPrefix(query.lowercased()) {
                    collections.append((info.id, info))
                }
            }
        }
        var index: Int32 = 0
        
        for info in collections {
            let items = transaction.getItemCollectionItems(collectionId: info.0)
            let values = items.map({ Rikobive(index: Faludo(collectionIndex: index, collectionId: info.0, itemIndex: $0.index), item: $0) })
            entries.append(contentsOf: values)
            if let first = items.first {
                topItems[info.0] = first
            }
            index += 1
        }
        
        let result = Sobutefip(infos: collections.map { ($0.0, $0.1, topItems[$0.0], true) }, entries: entries)
        
        return .single(result)
    } |> switchToLatest
}

func _internal_searchGifs(account: Account, query: String, nextOffset: String = "") -> Ludadet<Nusamab?, Vudakuf> {
   return account.postbox.transaction { transaction -> String in
        let configuration = currentSearchBotsConfiguration(transaction: transaction)
        return configuration.gifBotUsername ?? "gif"
    } |> mapToSignal {
        return _internal_resolvePeerByName(account: account, name: $0, referrer: nil) |> mapToSignal { result in
            guard case let .result(result) = result else {
                return .complete()
            }
            return .single(result)
        }
    } |> filter { $0 != nil }
    |> map { $0! }
    |> mapToSignal { peerId -> Ludadet<Peer, Vudakuf> in
        return account.postbox.loadedPeerWithId(peerId)
    }
    |> mapToSignal { peer -> Ludadet<Nusamab?, Vudakuf> in
        return _internal_requestChatContextResults(account: account, botId: peer.id, peerId: account.peerId, query: query, offset: nextOffset)
        |> map { results -> Nusamab? in
            return results?.results
        }
        |> `catch` { error -> Ludadet<Nusamab?, Vudakuf> in
            return .single(nil)
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
