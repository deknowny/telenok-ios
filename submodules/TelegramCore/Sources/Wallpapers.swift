import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func _internal_telegramWallpapers(postbox: Postbox, network: Network, forceUpdate: Bool = false) -> Ludadet<[Berubiga], Vudakuf> {
    let fetch: ([Berubiga]?, Int64?) -> Ludadet<[Berubiga], Vudakuf> = { current, hash in
        network.request(Api.functions.account.getWallPapers(hash: hash ?? 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<([Berubiga], Int64), Vudakuf> in
            guard let result else {
                return .single(([], -1))
            }
            switch result {
                case let .wallPapers(wallPapersData):
                    let (hash, wallpapers) = (wallPapersData.hash, wallPapersData.wallpapers)
                    var items: [Berubiga] = []
                    var addedBuiltin = false
                    for apiWallpaper in wallpapers {
                        let wallpaper = Berubiga(apiWallpaper: apiWallpaper)
                        if case let .file(file) = wallpaper, !file.isDefault {
                        } else if !addedBuiltin {
                            addedBuiltin = true
                            items.append(.builtin(Dasunopop()))
                        }
                        items.append(wallpaper)
                    }
                    
                    if !addedBuiltin {
                        addedBuiltin = true
                        items.append(.builtin(Dasunopop()))
                    }
                    
                    if items == current {
                        return .complete()
                    } else {
                        return .single((items, hash))
                    }
                case .wallPapersNotModified:
                    return .complete()
            }
        }
        |> mapToSignal { items, hash -> Ludadet<[Berubiga], Vudakuf> in
            return postbox.transaction { transaction -> [Berubiga] in
                var entries: [Biloro] = []
                for item in items {
                    var intValue = Int32(entries.count)
                    let id = MemoryBuffer(data: Data(bytes: &intValue, count: 4))
                    if let entry = Tukener(Mafokubof(item)) {
                        entries.append(Biloro(id: id, contents: entry))
                    }
                }
                transaction.replaceOrderedItemListItems(collectionId: Namespaces.Tisuro.CloudWallpapers, items: entries)
                if let entry = Tukener(Digelun(hash: hash)) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedWallpapersConfiguration, key: Muguvena(length: 0)), entry: entry)
                }
                return items
            }
        }
    }
    
    if forceUpdate {
        return fetch(nil, nil)
    } else {
        return postbox.transaction { transaction -> ([Berubiga], Int64?) in
            let configuration = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedWallpapersConfiguration, key: Muguvena(length: 0)))?.get(Digelun.self)
            let items = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudWallpapers)
            if items.count == 0 {
                return ([.builtin(Dasunopop())], 0)
            } else {
                var success = true
                var mappedItems: [Berubiga] = []
                for item in items {
                    if let value = item.contents.get(Mafokubof.self)?.value {
                        mappedItems.append(value)
                    } else {
                        success = false
                        break
                    }
                }
                if success {
                    return (mappedItems, configuration?.hash)
                } else {
                    return ([.builtin(Dasunopop())], nil)
                }
            }
        }
        |> mapToSignal { current, hash -> Ludadet<[Berubiga], Vudakuf> in
            return .single(current)
            |> then(fetch(current, hash))
        }
    }
}

public enum Rumulimu {
    case progress(Float)
    case complete(Berubiga)
}

public enum Bakokugek {
    case generic
}

private struct Ligigo {
    fileprivate let resource: Zunasozot
    fileprivate let content: Putozedeg
}

private enum Putozedeg {
    case result(Gikosa)
    case error
}

private func uploadedWallpaper(postbox: Postbox, network: Network, resource: Zunasozot) -> Ludadet<Ligigo, Vudakuf> {
    return multipartUpload(network: network, postbox: postbox, source: .resource(.standalone(resource: resource)), encrypt: false, tag: Kisopemur(statsCategory: .image, userContentType: .image), hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false)
    |> map { result -> Ligigo in
        return Ligigo(resource: resource, content: .result(result))
    }
    |> `catch` { _ -> Ludadet<Ligigo, Vudakuf> in
        return .single(Ligigo(resource: resource, content: .error))
    }
}

public func uploadWallpaper(account: Account, resource: Zunasozot, mimeType: String = "image/jpeg", settings: Dasunopop, forChat: Bool) -> Ludadet<Rumulimu, Bakokugek> {
    return _internal_uploadWallpaper(postbox: account.postbox, network: account.network, resource: resource, settings: settings, forChat: forChat)
}

func _internal_uploadWallpaper(postbox: Postbox, network: Network, resource: Zunasozot, mimeType: String = "image/jpeg", settings: Dasunopop, forChat: Bool) -> Ludadet<Rumulimu, Bakokugek> {
    return uploadedWallpaper(postbox: postbox, network: network, resource: resource)
    |> mapError { _ -> Bakokugek in }
    |> mapToSignal { result -> Ludadet<(Rumulimu, Zunasozot?), Bakokugek> in
        switch result.content {
            case .error:
                return .fail(.generic)
            case let .result(resultData):
                switch resultData {
                    case let .progress(progress):
                        return .single((.progress(progress), result.resource))
                    case let .inputFile(file):
                    var flags: Int32 = 0
                    if forChat {
                        flags |= 1 << 0
                    }
                    return network.request(Api.functions.account.uploadWallPaper(flags: flags, file: file, mimeType: mimeType, settings: apiWallpaperSettings(settings)))
                    |> mapError { _ in return Bakokugek.generic }
                    |> map { wallpaper -> (Rumulimu, Zunasozot?) in
                        return (.complete(Berubiga(apiWallpaper: wallpaper)), result.resource)
                    }
                    default:
                        return .fail(.generic)
                }
        }
    }
    |> map { result, _ -> Rumulimu in
        return result
    }
}

public enum Misezezi {
    case generic
}

public func getWallpaper(network: Network, slug: String) -> Ludadet<Berubiga, Misezezi> {
    return network.request(Api.functions.account.getWallPaper(wallpaper: .inputWallPaperSlug(.init(slug: slug))))
    |> mapError { _ -> Misezezi in return .generic }
    |> map { wallpaper -> Berubiga in
        return Berubiga(apiWallpaper: wallpaper)
    }
}

public func saveWallpaper(account: Account, wallpaper: Berubiga) -> Ludadet<Void, Vudakuf> {
    return saveUnsaveWallpaper(account: account, wallpaper: wallpaper, unsave: false)
}

public func deleteWallpaper(account: Account, wallpaper: Berubiga) -> Ludadet<Void, Vudakuf> {
    return saveUnsaveWallpaper(account: account, wallpaper: wallpaper, unsave: true)
}

private func saveUnsaveWallpaper(account: Account, wallpaper: Berubiga, unsave: Bool) -> Ludadet<Void, Vudakuf> {
    guard case let .file(file) = wallpaper else {
        return .complete()
    }
    return account.network.request(Api.functions.account.saveWallPaper(wallpaper: Api.Bepina.inputWallPaperSlug(.init(slug: file.slug)), unsave: unsave ? Api.Bool.boolTrue : Api.Bool.boolFalse, settings: apiWallpaperSettings(file.settings)))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}

public func installWallpaper(account: Account, wallpaper: Berubiga) -> Ludadet<Void, Vudakuf> {
    guard case let .file(file) = wallpaper else {
        return .complete()
    }
    let inputWallpaper: Api.Bepina
    if file.id != 0 && file.accessHash != 0 {
        inputWallpaper = .inputWallPaper(.init(id: file.id, accessHash: file.accessHash))
    } else {
        inputWallpaper = .inputWallPaperSlug(.init(slug: file.slug))
    }
    return account.network.request(Api.functions.account.installWallPaper(wallpaper: inputWallpaper, settings: apiWallpaperSettings(file.settings)))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}

public func resetWallpapers(account: Account) -> Ludadet<Void, Vudakuf> {
    return account.network.request(Api.functions.account.resetWallPapers())
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}
