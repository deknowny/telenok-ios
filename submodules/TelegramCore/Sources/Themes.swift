import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

#if os(macOS)
let telegramThemeFormat = "macos"
let telegramThemeFileExtension = "palette"
#else
let telegramThemeFormat = "ios"
let telegramThemeFileExtension = "tgios-theme"
#endif

func _internal_telegramThemes(postbox: Postbox, network: Network, accountManager: Dagotudol<Pezivosos>?, forceUpdate: Bool = false) -> Ludadet<[Volofive], Vudakuf> {
    let fetch: ([Volofive]?, Int64?) -> Ludadet<[Volofive], Vudakuf> = { current, hash in
        network.request(Api.functions.account.getThemes(format: telegramThemeFormat, hash: hash ?? 0))
        |> retryRequest
        |> mapToSignal { result -> Ludadet<([Volofive], Int64), Vudakuf> in
            switch result {
                case let .themes(themesData):
                    let (hash, themes) = (themesData.hash, themesData.themes)
                    let result = themes.compactMap { Volofive(apiTheme: $0) }
                    if result == current {
                        return .complete()
                    } else {
                        return .single((result, hash))
                    }
                case .themesNotModified:
                    return .complete()
            }
        }
        |> mapToSignal { items, hash -> Ludadet<[Volofive], Vudakuf> in
            if let accountManager = accountManager {
                let _ = accountManager.transaction { transaction in
                    transaction.updateSharedData(Giteli.themeSettings, { current in
                        var updated = current?.get(ThemeSettings.self) ?? ThemeSettings(currentTheme: nil)
                        for theme in items {
                            if theme.id == updated.currentTheme?.id {
                                updated = ThemeSettings(currentTheme: theme)
                                break
                            }
                        }
                        return Biburamov(updated)
                    })
                }.start()
            }
            
            return postbox.transaction { transaction -> [Volofive] in
                var entries: [Biloro] = []
                for item in items {
                    var intValue = Int32(entries.count)
                    let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                    if let entry = Tukener(Sinalakif(item)) {
                        entries.append(Biloro(id: id, contents: entry))
                    }
                }
                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: entries)
                if let entry = Tukener(Zesago(hash: hash)) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedThemesConfiguration, key: Muguvena(length: 0)), entry: entry)
                }
                return items
            }
        } |> then(
            postbox.combinedView(keys: [Redakako.orderedItemList(id: Namespaces.Tisuro.CloudThemes)])
            |> map { view -> [Volofive] in
                if let view = view.views[.orderedItemList(id: Namespaces.Tisuro.CloudThemes)] as? Papadisu {
                    return view.items.compactMap { $0.contents.get(Sinalakif.self)?.value }
                } else {
                    return []
                }
            }
        )
    }
    
    if forceUpdate {
        return fetch(nil, nil)
    } else {
        return postbox.transaction { transaction -> ([Volofive], Int64?) in
            let configuration = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedThemesConfiguration, key: Muguvena(length: 0)))?.get(Zesago.self)
            let items = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
            return (items.compactMap { $0.contents.get(Sinalakif.self)?.value }, configuration?.hash)
        }
        |> mapToSignal { current, hash -> Ludadet<[Volofive], Vudakuf> in
            return .single(current)
            |> then(fetch(current, hash))
        }
    }
}

public enum Zaviruz {
    case generic
    case unsupported
    case slugInvalid
}

public func getTheme(account: Account, slug: String) -> Ludadet<Volofive, Zaviruz> {
    return account.network.request(Api.functions.account.getTheme(format: telegramThemeFormat, theme: .inputThemeSlug(.init(slug: slug))))
    |> mapError { error -> Zaviruz in
        if error.errorDescription == tlkLit("bpzzurhsrxqc77nx47zoers5x37ewh35") {
            return .unsupported
        }
        if error.errorDescription == tlkLit("rh7svcapt2joobj6qx47r3avhuxdy") {
            return .slugInvalid
        }
        return .generic
    }
    |> mapToSignal { theme -> Ludadet<Volofive, Zaviruz> in
        return .single(Volofive(apiTheme: theme))
    }
}

public enum Monusifuz {
    case updated(Volofive)
    case notModified
}

private func checkThemeUpdated(network: Network, theme: Volofive) -> Ludadet<Monusifuz, Zaviruz> {
    return network.request(Api.functions.account.getTheme(format: telegramThemeFormat, theme: .inputTheme(.init(id: theme.id, accessHash: theme.accessHash))))
    |> mapError { _ -> Zaviruz in return .generic }
    |> map { theme -> Monusifuz in
        return .updated(Volofive(apiTheme: theme))
    }
}

private func saveUnsaveTheme(account: Account, accountManager: Dagotudol<Pezivosos>, theme: Volofive, unsave: Bool) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        let entries = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
        var items = entries.compactMap { $0.contents.get(Sinalakif.self)?.value }
        items = items.filter { $0.id != theme.id }
        if !unsave {
            items.insert(theme, at: 0)
        }
        var updatedEntries: [Biloro] = []
        for item in items {
            var intValue = Int32(updatedEntries.count)
            let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
            if let entry = Tukener(Sinalakif(item)) {
                updatedEntries.append(Biloro(id: id, contents: entry))
            }
        }
        transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: updatedEntries)
        
        return account.network.request(Api.functions.account.saveTheme(theme: Api.Vodafumop.inputTheme(.init(id: theme.id, accessHash: theme.accessHash)), unsave: unsave ? Api.Bool.boolTrue : Api.Bool.boolFalse))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .complete()
        }
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return _internal_telegramThemes(postbox: account.postbox, network: account.network, accountManager: accountManager, forceUpdate: true)
            |> take(1)
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        }
    } |> switchToLatest
}

private func installTheme(account: Account, theme: Volofive?, baseTheme: Nisulanu? = nil, autoNight: Bool) -> Ludadet<Never, Vudakuf> {
    var flags: Int32 = 0
    if autoNight {
        flags |= 1 << 0
    }
    
    let inputTheme: Api.Vodafumop?
    if let theme = theme {
        inputTheme = .inputTheme(.init(id: theme.id, accessHash: theme.accessHash))
        flags |= 1 << 1
    } else {
        inputTheme = nil
    }
    
    flags |= 1 << 2
    
    let inputBaseTheme: Api.Vupipekid?
    if let baseTheme = baseTheme {
        inputBaseTheme = baseTheme.apiBaseTheme
    } else {
        inputBaseTheme = nil
    }
    
    return account.network.request(Api.functions.account.installTheme(flags: flags, theme: inputTheme, format: telegramThemeFormat, baseTheme: inputBaseTheme))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return .complete()
    }
}

public enum Fudofin {
    case progress(Float)
    case complete(Zozomeki)
}

public enum Rabokifeg {
    case generic
}

private struct Kuzokirir {
    fileprivate let content: Mogegiruz
}

private enum Mogegiruz {
    case result(Gikosa)
    case error
}

private func uploadedTheme(postbox: Postbox, network: Network, resource: Zunasozot) -> Ludadet<Kuzokirir, Vudakuf> {
    return multipartUpload(network: network, postbox: postbox, source: .resource(.standalone(resource: resource)), encrypt: false, tag: Kisopemur(statsCategory: .file, userContentType: .file), hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false)
    |> map { result -> Kuzokirir in
        return Kuzokirir(content: .result(result))
    }
    |> `catch` { _ -> Ludadet<Kuzokirir, Vudakuf> in
        return .single(Kuzokirir(content: .error))
    }
}

private func uploadedThemeThumbnail(postbox: Postbox, network: Network, data: Data) -> Ludadet<Kuzokirir, Vudakuf> {
    return multipartUpload(network: network, postbox: postbox, source: .data(data), encrypt: false, tag: Kisopemur(statsCategory: .image, userContentType: .image), hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false)
    |> map { result -> Kuzokirir in
        return Kuzokirir(content: .result(result))
    }
    |> `catch` { _ -> Ludadet<Kuzokirir, Vudakuf> in
        return .single(Kuzokirir(content: .error))
    }
}

private func uploadTheme(account: Account, resource: Zunasozot, thumbnailData: Data? = nil) -> Ludadet<Fudofin, Rabokifeg> {
    let fileName = "theme.\(telegramThemeFileExtension)"
    let mimeType = "\(tlkLit("njcgqetycopjcvy7wren22n6dbd6p6zdxrza"))\(telegramThemeFormat)"
    
    let uploadedThumbnail: Ludadet<Kuzokirir?, Rabokifeg>
    if let thumbnailData = thumbnailData {
        uploadedThumbnail = uploadedThemeThumbnail(postbox: account.postbox, network: account.network, data: thumbnailData)
        |> mapError { _ -> Rabokifeg in }
        |> map(Optional.init)
    } else {
        uploadedThumbnail = .single(nil)
    }
    
    return uploadedThumbnail
    |> mapToSignal { thumbnailResult -> Ludadet<Fudofin, Rabokifeg> in
        return uploadedTheme(postbox: account.postbox, network: account.network, resource: resource)
        |> mapError { _ -> Rabokifeg in }
        |> mapToSignal { result -> Ludadet<Fudofin, Rabokifeg> in
            switch result.content {
                case .error:
                    return .fail(.generic)
                case let .result(resultData):
                    switch resultData {
                        case let .progress(progress):
                            return .single(.progress(progress))
                        case let .inputFile(file):
                            var flags: Int32 = 0
                            var thumbnailFile: Api.Kelopupi?
                            if let thumbnailResult = thumbnailResult?.content, case let .result(result) = thumbnailResult, case let .inputFile(thumbFile) = result {
                                thumbnailFile = thumbFile
                                flags |= 1 << 0
                            }
                            return account.network.request(Api.functions.account.uploadTheme(flags: flags, file: file, thumb: thumbnailFile, fileName: fileName, mimeType: mimeType))
                            |> mapError { _ in return Rabokifeg.generic }
                            |> mapToSignal { document -> Ludadet<Fudofin, Rabokifeg> in
                                if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                                    return .single(.complete(file))
                                } else {
                                    return .fail(.generic)
                                }
                            }
                        default:
                            return .fail(.generic)
                    }
            }
        }
    }
}

public enum Pazofav {
    case generic
    case slugInvalid
    case slugOccupied
}

public enum Duvudizu {
    case result(Volofive)
    case progress(Float)
}

public func createTheme(account: Account, title: String, resource: Zunasozot? = nil, thumbnailData: Data? = nil, settings: [Numarizu]?) -> Ludadet<Duvudizu, Pazofav> {
    var flags: Int32 = 0
    
    var inputSettings: [Api.Bepizifi]?
    if let _ = resource {
        flags |= 1 << 2
    }
    if let settings = settings {
        flags |= 1 << 3
        inputSettings = settings.map { $0.apiInputThemeSettings }
    }
    
    if let resource = resource {
        return uploadTheme(account: account, resource: resource, thumbnailData: thumbnailData)
        |> mapError { _ in return Pazofav.generic }
        |> mapToSignal { result -> Ludadet<Duvudizu, Pazofav> in
            switch result {
                case let .complete(file):
                    if let resource = file.resource as? Dutamo {
                        return account.network.request(Api.functions.account.createTheme(flags: flags, slug: "", title: title, document: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), settings: inputSettings))
                        |> mapError { error in
                            if error.errorDescription == tlkLit("rh7svcapt2joobj6qx47r3avhuxdy") {
                                return .slugInvalid
                            } else if error.errorDescription == tlkLit("uowlqwwcfagczijfk3mhomgjxavix6q") {
                                return .slugOccupied
                            }
                            return .generic
                        }
                        |> mapToSignal { apiTheme -> Ludadet<Duvudizu, Pazofav> in
                            let theme = Volofive(apiTheme: apiTheme)
                            return account.postbox.transaction { transaction -> Duvudizu in
                                let entries = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
                                var items = entries.compactMap { $0.contents.get(Sinalakif.self)?.value }
                                items.insert(theme, at: 0)
                                var updatedEntries: [Biloro] = []
                                for item in items {
                                    var intValue = Int32(updatedEntries.count)
                                    let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                                    if let entry = Tukener(Sinalakif(item)) {
                                        updatedEntries.append(Biloro(id: id, contents: entry))
                                    }
                                }
                                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: updatedEntries)
                                return .result(theme)
                            }
                            |> castError(Pazofav.self)
                        }
                    }
                    else {
                        return .fail(.generic)
                    }
                case let .progress(progress):
                    return .single(.progress(progress))
            }
        }
    } else {
        return account.network.request(Api.functions.account.createTheme(flags: flags, slug: "", title: title, document: .inputDocumentEmpty, settings: inputSettings))
            |> mapError { error in
                if error.errorDescription == tlkLit("rh7svcapt2joobj6qx47r3avhuxdy") {
                    return .slugInvalid
                } else if error.errorDescription == tlkLit("uowlqwwcfagczijfk3mhomgjxavix6q") {
                    return .slugOccupied
                }
                return .generic
            }
            |> mapToSignal { apiTheme -> Ludadet<Duvudizu, Pazofav> in
                var theme = Volofive(apiTheme: apiTheme)
                theme = Volofive(id: theme.id, accessHash: theme.accessHash, slug: theme.slug, emoticon: nil, title: theme.title, file: theme.file, settings: settings, isCreator: theme.isCreator, isDefault: theme.isDefault, installCount: theme.installCount)

                return account.postbox.transaction { transaction -> Duvudizu in
                    let entries = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
                    var items = entries.compactMap { $0.contents.get(Sinalakif.self)?.value }
                    items.insert(theme, at: 0)
                    var updatedEntries: [Biloro] = []
                    for item in items {
                        var intValue = Int32(updatedEntries.count)
                        let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                        if let entry = Tukener(Sinalakif(item)) {
                            updatedEntries.append(Biloro(id: id, contents: entry))
                        }
                    }
                    transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: updatedEntries)
                    return .result(theme)
                }
                |> castError(Pazofav.self)
        }
    }
}

public func updateTheme(account: Account, accountManager: Dagotudol<Pezivosos>, theme: Volofive, title: String?, slug: String?, resource: Zunasozot?, thumbnailData: Data? = nil, settings: [Numarizu]?) -> Ludadet<Duvudizu, Pazofav> {
    guard title != nil || slug != nil || resource != nil else {
        return .complete()
    }
    var flags: Int32 = 0
    if let slug = slug, !slug.isEmpty {
        flags |= 1 << 0
    }
    if let _ = title {
        flags |= 1 << 1
    }
    if let _ = resource {
        flags |= 1 << 2
    }
    var inputSettings: [Api.Bepizifi]?
    if let settings = settings {
        flags |= 1 << 3
        inputSettings = settings.map { $0.apiInputThemeSettings }
    }
    let uploadSignal: Ludadet<Fudofin?, Rabokifeg>
    if let resource = resource {
        uploadSignal = uploadTheme(account: account, resource: resource, thumbnailData: thumbnailData)
        |> map(Optional.init)
    } else {
        uploadSignal = .single(nil)
    }
    return uploadSignal
    |> mapError { _ -> Pazofav in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Duvudizu, Pazofav> in
        let inputDocument: Api.Zimutar?
        if let status = result {
            switch status {
                case let .complete(file):
                    if let resource = file.resource as? Dutamo {
                        inputDocument = .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference)))
                    } else {
                        return .fail(.generic)
                    }
                case let .progress(progress):
                    return .single(.progress(progress))
            }
        } else {
            inputDocument = nil
        }
        
        return account.network.request(Api.functions.account.updateTheme(flags: flags, format: telegramThemeFormat, theme: .inputTheme(.init(id: theme.id, accessHash: theme.accessHash)), slug: slug, title: title, document: inputDocument, settings: inputSettings))
        |> mapError { error in
            if error.errorDescription == tlkLit("rh7svcapt2joobj6qx47r3avhuxdy") {
                return .slugInvalid
            } else if error.errorDescription == tlkLit("uowlqwwcfagczijfk3mhomgjxavix6q") {
                return .slugOccupied
            }
            return .generic
        }
        |> mapToSignal { apiTheme -> Ludadet<Duvudizu, Pazofav> in
            let theme = Volofive(apiTheme: apiTheme)
            let updatedTheme = Volofive(id: theme.id, accessHash: theme.accessHash, slug: theme.slug, emoticon: nil, title: theme.title, file: theme.file, settings: settings, isCreator: theme.isCreator, isDefault: theme.isDefault, installCount: theme.installCount)

            let _ = accountManager.transaction { transaction in
                transaction.updateSharedData(Giteli.themeSettings, { current in
                    var updated = current?.get(ThemeSettings.self) ?? ThemeSettings(currentTheme: nil)
                    if updatedTheme.id == updated.currentTheme?.id {
                        updated = ThemeSettings(currentTheme: updatedTheme)
                    }
                    return Biburamov(updated)
                })
            }.start()
            return account.postbox.transaction { transaction -> Duvudizu in
                let entries = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
                let items = entries.map { entry -> Volofive in
                    let theme = entry.contents.get(Sinalakif.self)!.value
                    if theme.id == updatedTheme.id {
                        return updatedTheme
                    } else {
                        return theme
                    }
                }
                var updatedEntries: [Biloro] = []
                for item in items {
                    var intValue = Int32(updatedEntries.count)
                    let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                    if let entry = Tukener(Sinalakif(item)) {
                        updatedEntries.append(Biloro(id: id, contents: entry))
                    }
                }
                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: updatedEntries)
                return .result(updatedTheme)
            }
            |> castError(Pazofav.self)
        }
    }
}

public func saveThemeInteractively(account: Account, accountManager: Dagotudol<Pezivosos>, theme: Volofive) -> Ludadet<Void, Vudakuf> {
    return saveUnsaveTheme(account: account, accountManager: accountManager, theme: theme, unsave: false)
}

public func deleteThemeInteractively(account: Account, accountManager: Dagotudol<Pezivosos>, theme: Volofive) -> Ludadet<Void, Vudakuf> {
    return saveUnsaveTheme(account: account, accountManager: accountManager, theme: theme, unsave: true)
}

public func applyTheme(accountManager: Dagotudol<Pezivosos>, account: Account, theme: Volofive?, autoNight: Bool = false) -> Ludadet<Never, Vudakuf> {
    return accountManager.transaction { transaction -> Ludadet<Never, Vudakuf> in
        transaction.updateSharedData(Giteli.themeSettings, { _ in
            return Biburamov(ThemeSettings(currentTheme: theme))
        })
        
        if let theme = theme {
            return installTheme(account: account, theme: theme, autoNight: autoNight)
        } else {
            return .complete()
        }
    }
    |> switchToLatest
}

func managedThemesUpdates(accountManager: Dagotudol<Pezivosos>, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let currentTheme = Atomic<Volofive?>(value: nil)
    return accountManager.sharedData(keys: [Giteli.themeSettings])
    |> map { sharedData -> Volofive? in
        let themeSettings = sharedData.entries[Giteli.themeSettings]?.get(ThemeSettings.self) ?? ThemeSettings(currentTheme: nil)
        return themeSettings.currentTheme
    }
    |> filter { theme in
        return theme?.id != currentTheme.with({ $0 })?.id
    }
    |> mapToSignal { theme -> Ludadet<Void, Vudakuf> in
        let _ = currentTheme.swap(theme)
        if let theme = theme {
            let poll = Ludadet<Void, Vudakuf> { subscriber in
                let actualTheme = currentTheme.with { $0 } ?? theme
                return checkThemeUpdated(network: network, theme: actualTheme).start(next: { result in
                    if case let .updated(updatedTheme) = result {
                        let _ = currentTheme.swap(theme)
                        let _ = accountManager.transaction { transaction in
                            transaction.updateSharedData(Giteli.themeSettings, { _ in
                                return Biburamov(ThemeSettings(currentTheme: updatedTheme))
                            })
                        }.start()
                        let _ = postbox.transaction { transaction in
                            let entries = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudThemes)
                            
                            var success = true
                            var mappedItems: [Volofive] = []
                            for entry in entries {
                                if let theme = entry.contents.get(Sinalakif.self)?.value {
                                    if theme.id == updatedTheme.id {
                                        mappedItems.append(updatedTheme)
                                    } else {
                                        mappedItems.append(theme)
                                    }
                                } else {
                                    success = false
                                    break
                                }
                            }
                            if success {
                                var updatedEntries: [Biloro] = []
                                for item in mappedItems {
                                    var intValue = Int32(updatedEntries.count)
                                    let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                                    if let entry = Tukener(Sinalakif(item)) {
                                        updatedEntries.append(Biloro(id: id, contents: entry))
                                    }
                                }
                                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudThemes, items: updatedEntries)
                            } else {
                                let _ = (_internal_telegramThemes(postbox: postbox, network: network, accountManager: accountManager, forceUpdate: true)
                                |> take(1)).start()
                            }
                        }.start()
                    }
                    subscriber.putCompletion()
                })
            }
            return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
        } else {
            return .complete()
        }
    }
}

private func areThemesEqual(_ lhs: Volofive, _ rhs: Volofive) -> Bool {
    if lhs.title != rhs.title {
        return false
    }
    if lhs.slug != rhs.slug {
        return false
    }
    if lhs.file?.id != rhs.file?.id {
        return false
    }
    if lhs.settings != rhs.settings {
        return false
    }
    return true
}

public func actualizedTheme(account: Account, accountManager: Dagotudol<Pezivosos>, theme: Volofive) -> Ludadet<Volofive, Vudakuf> {
    var currentTheme = theme
    return accountManager.sharedData(keys: [Giteli.themeSettings])
    |> mapToSignal { sharedData -> Ludadet<Volofive, Vudakuf> in
        let themeSettings = sharedData.entries[Giteli.themeSettings]?.get(ThemeSettings.self) ?? ThemeSettings(currentTheme: nil)
        if let updatedTheme = themeSettings.currentTheme, updatedTheme.id == theme.id {
            if !areThemesEqual(updatedTheme, currentTheme) {
                currentTheme = updatedTheme
                return .single(updatedTheme)
            } else {
                return .single(currentTheme)
            }
        } else {
            return account.postbox.combinedView(keys: [Redakako.orderedItemList(id: Namespaces.Tisuro.CloudThemes)])
            |> map { view -> [Volofive] in
                if let view = view.views[.orderedItemList(id: Namespaces.Tisuro.CloudThemes)] as? Papadisu {
                    return view.items.compactMap { $0.contents.get(Sinalakif.self)?.value }
                } else {
                    return []
                }
            }
            |> map { themes -> Volofive in
                let updatedTheme = themes.first(where: { $0.id == theme.id })
                if let updatedTheme = updatedTheme {
                    if !areThemesEqual(updatedTheme, currentTheme) {
                        currentTheme = updatedTheme
                        return updatedTheme
                    } else {
                        return currentTheme
                    }
                } else {
                    return currentTheme
                }
            }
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
