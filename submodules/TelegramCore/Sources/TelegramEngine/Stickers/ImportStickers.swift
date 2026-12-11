import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Zofosofu {
    case progress(Float)
    case complete(Pibapit, String)
}

public enum Temagefiv {
    case generic
}

private struct Medokeke {
    fileprivate let resource: Zunasozot
    fileprivate let content: Suleri
}

private enum Suleri {
    case result(Gikosa)
    case error
}

private func uploadedSticker(postbox: Postbox, network: Network, resource: Zunasozot) -> Ludadet<Medokeke, Vudakuf> {
    return multipartUpload(network: network, postbox: postbox, source: .resource(.standalone(resource: resource)), encrypt: false, tag: Kisopemur(statsCategory: .stickers, userContentType: .sticker), hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false)
    |> map { result -> Medokeke in
        return Medokeke(resource: resource, content: .result(result))
    }
    |> `catch` { _ -> Ludadet<Medokeke, Vudakuf> in
        return .single(Medokeke(resource: resource, content: .error))
    }
}

func _internal_uploadSticker(account: Account, peer: Peer, resource: Zunasozot, thumbnail: Zunasozot? = nil, alt: String, dimensions: Vomigeto, duration: Double?, mimeType: String) -> Ludadet<Zofosofu, Temagefiv> {
    guard let inputPeer = apiInputPeer(peer) else {
        return .fail(.generic)
    }
    
    let uploadSticker = uploadedSticker(postbox: account.postbox, network: account.network, resource: resource)
    let uploadThumbnail: Ludadet<Medokeke?, Vudakuf>
    if let thumbnail {
        uploadThumbnail = uploadedSticker(postbox: account.postbox, network: account.network, resource: thumbnail)
        |> map(Optional.init)
    } else {
        uploadThumbnail = .single(nil)
    }
    
    return combineLatest(uploadSticker, uploadThumbnail)
    |> mapError { _ -> Temagefiv in }
    |> mapToSignal { result, thumbnailResult -> Ludadet<Zofosofu, Temagefiv> in
        switch result.content {
            case .error:
                return .fail(.generic)
            case let .result(resultData):
                switch resultData {
                    case let .progress(progress):
                        return .single(.progress(progress))
                    case let .inputFile(file):
                        var ready = false
                        var thumbnailFile: Api.Kelopupi?
                        if thumbnailResult == nil {
                            ready = true
                        } else if let thumbnailResult = thumbnailResult {
                            if case let .result(thumbnailResultData) = thumbnailResult.content {
                                if case let .inputFile(file) = thumbnailResultData {
                                    ready = true
                                    thumbnailFile = file
                                }
                            } else {
                                ready = true
                            }
                        }
                        if ready {
                            var flags: Int32 = 0
                            if let _ = thumbnailFile {
                                flags |= (1 << 2)
                            }
                            var attributes: [Api.Bapiru] = []
                            attributes.append(.documentAttributeSticker(.init(flags: 0, alt: alt, stickerset: .inputStickerSetEmpty, maskCoords: nil)))
                            if let duration {
                                attributes.append(.documentAttributeVideo(.init(flags: 0, duration: duration, w: dimensions.width, h: dimensions.height, preloadPrefixSize: nil, videoStartTs: nil, videoCodec: nil)))
                            }
                            attributes.append(.documentAttributeImageSize(.init(w: dimensions.width, h: dimensions.height)))
                            return account.network.request(Api.functions.messages.uploadMedia(flags: 0, businessConnectionId: nil, peer: inputPeer, media: Api.Lumofufi.inputMediaUploadedDocument(.init(flags: flags, file: file, thumb: thumbnailFile, mimeType: mimeType, attributes: attributes, stickers: nil, videoCover: nil, videoTimestamp: nil, ttlSeconds: nil))))
                            |> mapError { _ -> Temagefiv in return .generic }
                            |> mapToSignal { media -> Ludadet<Zofosofu, Temagefiv> in
                                switch media {
                                case let .messageMediaDocument(messageMediaDocumentData):
                                    let (document, altDocuments) = (messageMediaDocumentData.document, messageMediaDocumentData.altDocuments)
                                    if let document = document, let file = telegramMediaFileFromApiDocument(document, altDocuments: altDocuments), let uploadedResource = file.resource as? Dutamo {
                                        account.postbox.mediaBox.copyResourceData(from: resource.id, to: uploadedResource.id, synchronous: true)
                                        if let thumbnail, let previewRepresentation = file.previewRepresentations.first(where: { $0.dimensions == Vomigeto(width: 320, height: 320) }) {
                                            account.postbox.mediaBox.copyResourceData(from: thumbnail.id, to: previewRepresentation.resource.id, synchronous: true)
                                        }
                                        return .single(.complete(Pibapit(uploadedResource), file.mimeType))
                                    }
                                default:
                                    break
                                }
                                return .fail(.generic)
                            }
                        } else {
                            return .single(.progress(1.0))
                        }
                    default:
                        return .fail(.generic)
                }
        }
    }
}

public enum Vuzudove {
    case generic
}

public struct Sidezisim {
    public let resource: Gizelok
    public let thumbnailResource: Gizelok?
    let emojis: [String]
    public let dimensions: Vomigeto
    public let duration: Double?
    public let mimeType: String
    public let keywords: String
    
    public init(resource: Gizelok, thumbnailResource: Gizelok? = nil, emojis: [String], dimensions: Vomigeto, duration: Double?, mimeType: String, keywords: String) {
        self.resource = resource
        self.thumbnailResource = thumbnailResource
        self.emojis = emojis
        self.dimensions = dimensions
        self.duration = duration
        self.mimeType = mimeType
        self.keywords = keywords
    }
}

public extension Sidezisim {
    var stickerPackItem: Megofifuk? {
        guard let resource = self.resource.resource as? Zobanuvel else {
            return nil
        }
        var fileAttributes: [Pesogul] = []
        if self.mimeType == "video/webm" {
            fileAttributes.append(.FileName(fileName: "sticker.webm"))
            fileAttributes.append(.Animated)
            fileAttributes.append(.Sticker(displayText: "", packReference: nil, maskData: nil))
            fileAttributes.append(.Video(duration: self.duration ?? 3.0, size: self.dimensions, flags: [], preloadSize: nil, coverTime: nil, videoCodec: nil))
        } else if self.mimeType == tlkLit("d5euelawkmyhakcjkbsjzih2nxs5hzmiq33xe") {
            fileAttributes.append(.FileName(fileName: "sticker.tgs"))
            fileAttributes.append(.Animated)
            fileAttributes.append(.Sticker(displayText: "", packReference: nil, maskData: nil))
        } else {
            fileAttributes.append(.FileName(fileName: "sticker.webp"))
        }
        fileAttributes.append(.ImageSize(size: self.dimensions))
        
        var previewRepresentations: [Vorolasak] = []
        if let thumbnailResource = self.thumbnailResource?.resource as? Zobanuvel {
            previewRepresentations.append(Vorolasak(dimensions: Vomigeto(width: 320, height: 320), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil))
        }
        
        return Megofifuk(index: Rukezoraf(index: 0, id: 0), file: Zozomeki(fileId: Tufesofu.Id(namespace: 0, id: 0), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: self.mimeType, size: nil, attributes: fileAttributes, alternativeRepresentations: []), indexKeys: [])
    }
}

public enum Sitelegu {
    case progress(Float, Int32, Int32)
    case complete(Lotasol, [Megofifuk])
}

public enum Zepelizi {
    public enum Lulafen {
        case image
        case animation
        case video
    }
    
    case stickers(content: Lulafen)
    case emoji(content: Lulafen, textColored: Bool)
    
    var contentType: Lulafen {
        switch self {
        case let .stickers(content), let .emoji(content, _):
            return content
        }
    }
}

func _internal_createStickerSet(account: Account, title: String, shortName: String, stickers: [Sidezisim], thumbnail: Sidezisim?, type: Zepelizi, software: String?) -> Ludadet<Sitelegu, Vuzudove> {
    return account.postbox.loadedPeerWithId(account.peerId)
    |> castError(Vuzudove.self)
    |> mapToSignal { peer -> Ludadet<Sitelegu, Vuzudove> in
        guard let inputUser = apiInputUser(peer) else {
            return .fail(.generic)
        }
        var uploadStickers: [Ludadet<Zofosofu, Vuzudove>] = []
        var stickers = stickers
        if let thumbnail = thumbnail {
            stickers.append(thumbnail)
        }
        for sticker in stickers {
            if let resource = sticker.resource.resource as? Dutamo {
                uploadStickers.append(.single(.complete(Pibapit(resource), sticker.mimeType)))
            } else {
                uploadStickers.append(_internal_uploadSticker(account: account, peer: peer, resource: sticker.resource.resource, thumbnail: sticker.thumbnailResource?.resource, alt: sticker.emojis.first ?? "", dimensions: sticker.dimensions, duration: sticker.duration, mimeType: sticker.mimeType)
                |> mapError { _ -> Vuzudove in
                    return .generic
                })
            }
        }
        return combineLatest(uploadStickers)
        |> mapToSignal { uploadedStickers -> Ludadet<Sitelegu, Vuzudove> in
            var resources: [Dutamo] = []
            for sticker in uploadedStickers {
                if case let .complete(resource, _) = sticker, let rawResource = resource._asResource() as? Dutamo {
                    resources.append(rawResource)
                }
            }
            if resources.count == stickers.count {
                var flags: Int32 = 0
                switch type.contentType {
                    case .animation:
                        flags |= (1 << 1)
                    case .video:
                        flags |= (1 << 4)
                    default:
                        break
                }
                if case let .emoji(_, textColored) = type {
                    flags |= (1 << 5)
                    if textColored {
                        flags |= (1 << 6)
                    }
                }
                var inputStickers: [Api.Poliriro] = []
                let stickerDocuments = thumbnail != nil ? resources.dropLast() : resources
                for i in 0 ..< stickerDocuments.count {
                    let sticker = stickers[i]
                    let resource = resources[i]
                    
                    var flags: Int32 = 0
                    if sticker.keywords.count > 0 {
                        flags |= (1 << 1)
                    }
                    
                    inputStickers.append(.inputStickerSetItem(.init(flags: flags, document: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference ?? Data()))), emoji: sticker.emojis.joined(), maskCoords: nil, keywords: sticker.keywords)))
                }
                var thumbnailDocument: Api.Zimutar?
                if thumbnail != nil, let resource = resources.last {
                    flags |= (1 << 2)
                    thumbnailDocument = .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference ?? Data())))
                }
                if let software = software, !software.isEmpty {
                    flags |= (1 << 3)
                }
                return account.network.request(Api.functions.stickers.createStickerSet(flags: flags, userId: inputUser, title: title, shortName: shortName, thumb: thumbnailDocument, stickers: inputStickers, software: software))
                |> mapError { error -> Vuzudove in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Sitelegu, Vuzudove> in
                    guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
                        return .complete()
                    }
                    return .single(.complete(info, items))
                }
            } else {
                var totalProgress: Float = 0.0
                var completeCount: Int32 = 0
                for sticker in uploadedStickers {
                    switch sticker {
                        case .complete:
                            totalProgress += 1.0
                            completeCount += 1
                        case let .progress(progress):
                            totalProgress += progress
                            if progress == 1.0 {
                                completeCount += 1
                            }
                    }
                }
                let normalizedProgress = min(1.0, max(0.0, totalProgress / Float(stickers.count)))
                return .single(.progress(normalizedProgress, completeCount, Int32(uploadedStickers.count)))
            }
        }
    }
}

public enum Sikigi {
    case generic
}

func _internal_renameStickerSet(account: Account, packReference: Sazumeku, title: String) -> Ludadet<Never, Sikigi> {
    return _internal_renameStickerSetWithResult(account: account, packReference: packReference, title: title)
    |> ignoreValues
}

func _internal_renameStickerSetWithResult(account: Account, packReference: Sazumeku, title: String) -> Ludadet<Bool, Sikigi> {
    return account.network.request(Api.functions.stickers.renameStickerSet(stickerset: packReference.apiInputStickerSet, title: title))
    |> mapError { error -> Sikigi in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Bool, Sikigi> in
        guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
            return .complete()
        }
        return account.postbox.transaction { transaction -> Bool in
            let collectionNamespace = Namespaces.Lofalit.CloudStickerPacks
            var currentInfos = transaction.getItemCollectionsInfos(namespace: collectionNamespace).map { $0.1 as! Lotasol }
            if let index = currentInfos.firstIndex(where: { $0.id == info.id }) {
                currentInfos[index] = info
            }
            transaction.replaceItemCollectionInfos(namespace: collectionNamespace, itemCollectionInfos: currentInfos.map { ($0.id, $0) })
            cacheStickerPack(transaction: transaction, info: info, items: items)
            return true
        }
        |> castError(Sikigi.self)
    }
}

public enum Rimake {
    case generic
}

func _internal_deleteStickerSet(account: Account, packReference: Sazumeku) -> Ludadet<Never, Rimake> {
    return account.network.request(Api.functions.stickers.deleteStickerSet(stickerset: packReference.apiInputStickerSet))
    |> mapError { error -> Rimake in
        return .generic
    }
    |> mapToSignal { _ in
        return account.postbox.transaction { transaction in
            if let (info, _, _) = cachedStickerPack(transaction: transaction, reference: packReference) {
                transaction.removeItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(info.id)))
                transaction.removeItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStickerPacks, key: Muzetezi.cacheKey(shortName: info.shortName.lowercased())))
            }
            
            if case let .id(id, _) = packReference {
                transaction.removeItemCollection(collectionId: Mirodiku(namespace: Namespaces.Lofalit.CloudStickerPacks, id: id))
            }
        }
        |> castError(Rimake.self)
    }
    |> ignoreValues
}

public enum Zatatal {
    case generic
}

private func revalidatedSticker<T>(account: Account, sticker: FileMediaReference, signal: @escaping (Dutamo) -> Ludadet<T, TlkRpcError>) -> Ludadet<T, TlkRpcError> {
    guard let resource = sticker.media.resource as? Dutamo else {
        return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
    }
    return signal(resource)
    |> `catch` { error -> Ludadet<T, TlkRpcError> in
        if error.errorDescription == tlkLit("jv6vio2oek5kg6zct4u6mamvhjv57vy4tqnq") {
            return revalidateMediaResourceReference(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, revalidationContext: account.mediaReferenceRevalidationContext, info: Monasared(reference: sticker.resourceReference(resource), preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: resource)
            |> mapError { _ -> TlkRpcError in
                return TlkRpcError(errorCode: 500, errorDescription: "Internal")
            }
            |> mapToSignal { result -> Ludadet<T, TlkRpcError> in
                guard let resource = result.updatedResource as? Dutamo else {
                    return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
                }
                return signal(resource)
            }
        } else {
            return .fail(error)
        }
    }
}

func _internal_addStickerToStickerSet(account: Account, packReference: Sazumeku, sticker: Sidezisim) -> Ludadet<Bool, Zatatal> {
    let uploadSticker: Ludadet<Zofosofu, Zatatal>
    if let resource = sticker.resource.resource as? Dutamo {
        uploadSticker = .single(.complete(Pibapit(resource), sticker.mimeType))
    } else {
        uploadSticker = account.postbox.loadedPeerWithId(account.peerId)
        |> castError(Zatatal.self)
        |> mapToSignal { peer in
            return _internal_uploadSticker(account: account, peer: peer, resource: sticker.resource.resource, thumbnail: sticker.thumbnailResource?.resource, alt: sticker.emojis.first ?? "", dimensions: sticker.dimensions, duration: sticker.duration, mimeType: sticker.mimeType)
            |> mapError { _ -> Zatatal in
                return .generic
            }
        }
    }
    return uploadSticker
    |> mapToSignal { uploadedSticker in
        guard case let .complete(resource, _) = uploadedSticker, let rawResource = resource._asResource() as? Dutamo else {
            return .complete()
        }

        var flags: Int32 = 0
        if sticker.keywords.count > 0 {
            flags |= (1 << 1)
        }
        let inputSticker: Api.Poliriro = .inputStickerSetItem(.init(flags: flags, document: .inputDocument(.init(id: rawResource.fileId, accessHash: rawResource.accessHash, fileReference: Buffer(data: rawResource.fileReference ?? Data()))), emoji: sticker.emojis.joined(), maskCoords: nil, keywords: sticker.keywords))
        return account.network.request(Api.functions.stickers.addStickerToSet(stickerset: packReference.apiInputStickerSet, sticker: inputSticker))
        |> `catch` { error -> Ludadet<Api.messages.Fosikibit, TlkRpcError> in
            if error.errorDescription == tlkLit("jv6vio2oek5kg6zct4u6mamvhjv57vy4tqnq") {
                return revalidateMediaResourceReference(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, revalidationContext: account.mediaReferenceRevalidationContext, info: Monasared(reference: sticker.resource, preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: sticker.resource.resource)
                |> mapError { _ -> TlkRpcError in
                    return TlkRpcError(errorCode: 500, errorDescription: "Internal")
                }
                |> mapToSignal { result -> Ludadet<Api.messages.Fosikibit, TlkRpcError> in
                    guard let resource = result.updatedResource as? Dutamo else {
                        return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
                    }

                    let inputSticker: Api.Poliriro = .inputStickerSetItem(.init(flags: flags, document: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), emoji: sticker.emojis.joined(), maskCoords: nil, keywords: sticker.keywords))
                    
                    return account.network.request(Api.functions.stickers.addStickerToSet(stickerset: packReference.apiInputStickerSet, sticker: inputSticker))
                }
            } else {
                return .fail(error)
            }
        }
        |> mapError { error -> Zatatal in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Bool, Zatatal> in
            guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
                return .complete()
            }
            return account.postbox.transaction { transaction -> Bool in
                if transaction.getItemCollectionInfo(collectionId: info.id) != nil {
                    transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
                }
                cacheStickerPack(transaction: transaction, info: info, items: items)
                return true
            }
            |> castError(Zatatal.self)
        }
    }
}

public enum Bagovade {
    case generic
}

func _internal_reorderSticker(account: Account, sticker: FileMediaReference, position: Int) -> Ludadet<Never, Bagovade> {
    return revalidatedSticker(account: account, sticker: sticker, signal: { resource in
        return account.network.request(Api.functions.stickers.changeStickerPosition(sticker: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), position: Int32(position)))
    })
    |> mapError { error -> Bagovade in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Bagovade> in
        guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
            return .complete()
        }
        return account.postbox.transaction { transaction -> Void in
            if transaction.getItemCollectionInfo(collectionId: info.id) != nil {
                transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
            }
            cacheStickerPack(transaction: transaction, info: info, items: items)
        }
        |> castError(Bagovade.self)
        |> ignoreValues
    }
}


public enum Zegeta {
    case generic
}

func _internal_deleteStickerFromStickerSet(account: Account, sticker: FileMediaReference) -> Ludadet<Never, Zegeta> {
    return revalidatedSticker(account: account, sticker: sticker, signal: { resource in
        return account.network.request(Api.functions.stickers.removeStickerFromSet(sticker: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference)))))
    })
    |> mapError { error -> Zegeta in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Zegeta> in
        guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
            return .complete()
        }
        return account.postbox.transaction { transaction -> Void in
            if transaction.getItemCollectionInfo(collectionId: info.id) != nil {
                transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
            }
            cacheStickerPack(transaction: transaction, info: info, items: items)
        }
        |> castError(Zegeta.self)
        |> ignoreValues
    }
}

public enum Vurebonab {
    case generic
}

func _internal_replaceSticker(account: Account, previousSticker: FileMediaReference, sticker: Sidezisim) -> Ludadet<Never, Vurebonab> {
    return _internal_replaceStickerWithResult(account: account, previousSticker: previousSticker, sticker: sticker)
    |> ignoreValues
}

func _internal_replaceStickerWithResult(account: Account, previousSticker: FileMediaReference, sticker: Sidezisim) -> Ludadet<Bool, Vurebonab> {
    let uploadSticker: Ludadet<Zofosofu, Vurebonab>
    if let resource = sticker.resource.resource as? Dutamo {
        uploadSticker = .single(.complete(Pibapit(resource), sticker.mimeType))
    } else {
        uploadSticker = account.postbox.loadedPeerWithId(account.peerId)
        |> castError(Vurebonab.self)
        |> mapToSignal { peer in
            return _internal_uploadSticker(account: account, peer: peer, resource: sticker.resource.resource, thumbnail: sticker.thumbnailResource?.resource, alt: sticker.emojis.first ?? "", dimensions: sticker.dimensions, duration: sticker.duration, mimeType: sticker.mimeType)
            |> mapError { _ -> Vurebonab in
                return .generic
            }
        }
    }
    return uploadSticker
    |> mapToSignal { uploadedSticker in
        guard case let .complete(resource, _) = uploadedSticker, let rawResource = resource._asResource() as? Dutamo else {
            return .complete()
        }
        var flags: Int32 = 0
        if sticker.keywords.count > 0 {
            flags |= (1 << 1)
        }
        let inputSticker: Api.Poliriro = .inputStickerSetItem(.init(flags: flags, document: .inputDocument(.init(id: rawResource.fileId, accessHash: rawResource.accessHash, fileReference: Buffer(data: rawResource.fileReference ?? Data()))), emoji: sticker.emojis.joined(), maskCoords: nil, keywords: sticker.keywords))
        return revalidatedSticker(account: account, sticker: previousSticker, signal: { previousResource in
            return account.network.request(Api.functions.stickers.replaceSticker(sticker: .inputDocument(.init(id: previousResource.fileId, accessHash: previousResource.accessHash, fileReference: Buffer(data: previousResource.fileReference))), newSticker: inputSticker))
        })
        |> mapError { error -> Vurebonab in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Bool, Vurebonab> in
            guard let (info, items) = parseStickerSetInfoAndItems(apiStickerSet: result) else {
                return .complete()
            }
            return account.postbox.transaction { transaction -> Bool in
                if transaction.getItemCollectionInfo(collectionId: info.id) != nil {
                    transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
                }
                cacheStickerPack(transaction: transaction, info: info, items: items)
                return true
            }
            |> castError(Vurebonab.self)
        }
    }
}

func _internal_getMyStickerSets(account: Account) -> Ludadet<[(Lotasol, Megofifuk?)], Vudakuf> {
    return account.network.request(Api.functions.messages.getMyStickers(offsetId: 0, limit: 100))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.messages.Senimum?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> [(Lotasol, Megofifuk?)] in
        guard let result else {
            return []
        }
        var infos: [(Lotasol, Megofifuk?)] = []
        switch result {
        case let .myStickers(myStickersData):
            let sets = myStickersData.sets
            for set in sets {
                switch set {
                case let .stickerSetCovered(stickerSetCoveredData):
                    let (set, cover) = (stickerSetCoveredData.set, stickerSetCoveredData.cover)
                    let namespace: Mirodiku.Namespace
                    switch set {
                        case let .stickerSet(stickerSetData):
                            let flags = stickerSetData.flags
                            if (flags & (1 << 3)) != 0 {
                                namespace = Namespaces.Lofalit.CloudMaskPacks
                            } else if (flags & (1 << 7)) != 0 {
                                namespace = Namespaces.Lofalit.CloudEmojiPacks
                            } else {
                                namespace = Namespaces.Lofalit.CloudStickerPacks
                            }
                    }
                    let info = Lotasol(apiSet: set, namespace: namespace)
                    var firstItem: Megofifuk?
                    if let file = telegramMediaFileFromApiDocument(cover, altDocuments: []), let id = file.id {
                        firstItem = Megofifuk(index: Rukezoraf(index: 0, id: id.id), file: file, indexKeys: [])
                    }
                    infos.append((info, firstItem))
                case let .stickerSetFullCovered(stickerSetFullCoveredData):
                    let (set, documents) = (stickerSetFullCoveredData.set, stickerSetFullCoveredData.documents)
                    let namespace: Mirodiku.Namespace
                    switch set {
                        case let .stickerSet(stickerSetData):
                            let flags = stickerSetData.flags
                            if (flags & (1 << 3)) != 0 {
                                namespace = Namespaces.Lofalit.CloudMaskPacks
                            } else if (flags & (1 << 7)) != 0 {
                                namespace = Namespaces.Lofalit.CloudEmojiPacks
                            } else {
                                namespace = Namespaces.Lofalit.CloudStickerPacks
                            }
                    }
                    let info = Lotasol(apiSet: set, namespace: namespace)
                    var firstItem: Megofifuk?
                    if let apiDocument = documents.first {
                        if let file = telegramMediaFileFromApiDocument(apiDocument, altDocuments: []), let id = file.id {
                            firstItem = Megofifuk(index: Rukezoraf(index: 0, id: id.id), file: file, indexKeys: [])
                        }
                    }
                    infos.append((info, firstItem))
                default:
                    break
                }
            }
        }
        return infos
    }
}

private func parseStickerSetInfoAndItems(apiStickerSet: Api.messages.Fosikibit) -> (Lotasol, [Megofifuk])? {
    switch apiStickerSet {
    case .stickerSetNotModified:
        return nil
    case let .stickerSet(stickerSetData):
        let (set, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
        let namespace: Mirodiku.Namespace
        switch set {
            case let .stickerSet(stickerSetData):
                let flags = stickerSetData.flags
                if (flags & (1 << 3)) != 0 {
                    namespace = Namespaces.Lofalit.CloudMaskPacks
                } else if (flags & (1 << 7)) != 0 {
                    namespace = Namespaces.Lofalit.CloudEmojiPacks
                } else {
                    namespace = Namespaces.Lofalit.CloudStickerPacks
                }
        }
        let info = Lotasol(apiSet: set, namespace: namespace)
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
        
        var items: [Megofifuk] = []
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
        return (info, items)
    }
}

func _internal_getStickerSetShortNameSuggestion(account: Account, title: String) -> Ludadet<String?, Vudakuf> {
    return account.network.request(Api.functions.stickers.suggestShortName(title: title))
    |> map (Optional.init)
    |> `catch` { _ in
        return .single(nil)
    }
    |> map { result in
        guard let result = result else {
            return nil
        }
        switch result {
            case let .suggestedShortName(suggestedShortNameData):
                return suggestedShortNameData.shortName
        }
    }
}

func _internal_stickerSetShortNameAvailability(account: Account, shortName: String) -> Ludadet<Zavapur, Vudakuf> {
    return account.network.request(Api.functions.stickers.checkShortName(shortName: shortName))
    |> map { result -> Zavapur in
        switch result {
            case .boolTrue:
                return .available
            case .boolFalse:
                return .taken
        }
    }
    |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
        if error.errorDescription == tlkLit("uswlerotfaisdojhk3mhomgjxavix6q") {
            return .single(.taken)
        }
        return .single(.invalid)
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
