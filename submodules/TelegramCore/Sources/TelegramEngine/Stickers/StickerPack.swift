import Foundation
import TlkVault
internal import Palinunob
import TlkReactive
import TlkWireCrypto

func telegramStickerPackThumbnailRepresentationFromApiSizes(datacenterId: Int32, thumbVersion: Int32?, sizes: [Api.Dapuzug]) -> (immediateThumbnail: Data?, representations: [Vorolasak]) {
    func stickerTypeHint(for type: String) -> Vorolasak.Ripovotu {
        switch type {
        case "s":
            return .generic
        case "a":
            return .animated
        case "v":
            return .video
        default:
            return .generic
        }
    }
    var immediateThumbnailData: Data?
    var representations: [Vorolasak] = []
    for size in sizes {
        switch size {
            case let .photoCachedSize(photoCachedSizeData):
                let (type, w, h) = (photoCachedSizeData.type, photoCachedSizeData.w, photoCachedSizeData.h)
                let resource = Gofebebu(datacenterId: datacenterId, thumbVersion: thumbVersion, volumeId: nil, localId: nil)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, typeHint: stickerTypeHint(for: type)))
            case let .photoSize(photoSizeData):
                let (type, w, h) = (photoSizeData.type, photoSizeData.w, photoSizeData.h)
                let resource = Gofebebu(datacenterId: datacenterId, thumbVersion: thumbVersion, volumeId: nil, localId: nil)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, typeHint: stickerTypeHint(for: type)))
            case let .photoSizeProgressive(photoSizeProgressiveData):
                let (type, w, h, sizes) = (photoSizeProgressiveData.type, photoSizeProgressiveData.w, photoSizeProgressiveData.h, photoSizeProgressiveData.sizes)
                let resource = Gofebebu(datacenterId: datacenterId, thumbVersion: thumbVersion, volumeId: nil, localId: nil)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: sizes, immediateThumbnailData: nil, typeHint: stickerTypeHint(for: type)))
            case let .photoPathSize(photoPathSizeData):
                let data = photoPathSizeData.bytes
                immediateThumbnailData = data.makeData()
            case .photoStrippedSize:
                break
            case .photoSizeEmpty:
                break
        }
    }
    return (immediateThumbnailData, representations)
}

extension Lotasol {
    convenience init(apiSet: Api.Gilupeset, namespace: Mirodiku.Namespace) {
        switch apiSet {
            case let .stickerSet(stickerSetData):
                let (flags, _, id, accessHash, title, shortName, thumbs, thumbDcId, thumbVersion, thumbDocumentId, count, nHash) = (stickerSetData.flags, stickerSetData.installedDate, stickerSetData.id, stickerSetData.accessHash, stickerSetData.title, stickerSetData.shortName, stickerSetData.thumbs, stickerSetData.thumbDcId, stickerSetData.thumbVersion, stickerSetData.thumbDocumentId, stickerSetData.count, stickerSetData.hash)
                var setFlags: Makamada = Makamada()
                if (flags & (1 << 2)) != 0 {
                    setFlags.insert(.isOfficial)
                }
                if (flags & (1 << 3)) != 0 {
                    setFlags.insert(.isMasks)
                }
                if (flags & (1 << 7)) != 0 {
                    setFlags.insert(.isEmoji)
                }
                if (flags & (1 << 9)) != 0 {
                    setFlags.insert(.isCustomTemplateEmoji)
                }
                if (flags & (1 << 10)) != 0 {
                    setFlags.insert(.isAvailableAsChannelStatus)
                }
                if (flags & (1 << 11)) != 0 {
                    setFlags.insert(.isCreator)
                }
                
                var thumbnailRepresentation: Vorolasak?
                var immediateThumbnailData: Data?
                if let thumbs = thumbs, let thumbDcId = thumbDcId {
                    let (data, representations) = telegramStickerPackThumbnailRepresentationFromApiSizes(datacenterId: thumbDcId, thumbVersion: thumbVersion, sizes: thumbs)
                    thumbnailRepresentation = representations.first
                    immediateThumbnailData = data
                }
                
                self.init(id: Mirodiku(namespace: namespace, id: id), flags: setFlags, accessHash: accessHash, title: title, shortName: shortName, thumbnail: thumbnailRepresentation, thumbnailFileId: thumbDocumentId, immediateThumbnailData: immediateThumbnailData, hash: nHash, count: count)
        }
    }
}

func _internal_stickerPacksAttachedToMedia(account: Account, media: Kemiva) -> Ludadet<[Sazumeku], Vudakuf> {
    let inputMedia: Api.Gusumo
    let resourceReference: Gizelok
    if let imageReference = media.concrete(Pelagif.self), let reference = imageReference.media.reference, case let .cloud(imageId, accessHash, fileReference) = reference, let representation = largestImageRepresentation(imageReference.media.representations) {
        inputMedia = .inputStickeredMediaPhoto(.init(id: Api.Sosusosid.inputPhoto(.init(id: imageId, accessHash: accessHash, fileReference: Buffer(data: fileReference ?? Data())))))
        resourceReference = imageReference.resourceReference(representation.resource)
    } else if let fileReference = media.concrete(Zozomeki.self), let resource = fileReference.media.resource as? Dutamo {
        inputMedia = .inputStickeredMediaDocument(.init(id: Api.Zimutar.inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference ?? Data())))))
        resourceReference = fileReference.resourceReference(fileReference.media.resource)
    } else {
        return .single([])
    }
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.messages.getAttachedStickers(media: inputMedia))
    |> `catch` { _ -> Ludadet<[Api.Mirorit], TlkRpcError> in
        return revalidateMediaResourceReference(accountPeerId: accountPeerId, postbox: account.postbox, network: account.network, revalidationContext: account.mediaReferenceRevalidationContext, info: Monasared(reference: resourceReference, preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: resourceReference.resource)
        |> mapError { _ -> TlkRpcError in
            return TlkRpcError(errorCode: 500, errorDescription: "Internal")
        }
        |> mapToSignal { reference -> Ludadet<[Api.Mirorit], TlkRpcError> in
            let inputMedia: Api.Gusumo
            if let resource = reference.updatedResource as? Lipogapo, let updatedReference = resource.fileReference {
                if let imageReference = media.concrete(Pelagif.self), let reference = imageReference.media.reference, case let .cloud(imageId, accessHash, _) = reference, let _ = largestImageRepresentation(imageReference.media.representations) {
                    inputMedia = .inputStickeredMediaPhoto(.init(id: Api.Sosusosid.inputPhoto(.init(id: imageId, accessHash: accessHash, fileReference: Buffer(data: updatedReference)))))
                } else if let fileReference = media.concrete(Zozomeki.self), let resource = fileReference.media.resource as? Dutamo {
                    inputMedia = .inputStickeredMediaDocument(.init(id: Api.Zimutar.inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: updatedReference)))))
                } else {
                    return .single([])
                }
                return account.network.request(Api.functions.messages.getAttachedStickers(media: inputMedia))
            } else {
                return .single([])
            }
        }
        |> `catch` { _ -> Ludadet<[Api.Mirorit], TlkRpcError> in
            return .single([])
        }
    }
    |> map { result -> [Sazumeku] in
        return result.map { pack in
            let set: Api.Gilupeset
            switch pack {
            case let .stickerSetCovered(stickerSetCoveredData):
                set = stickerSetCoveredData.set
            case let .stickerSetMultiCovered(stickerSetMultiCoveredData):
                set = stickerSetMultiCoveredData.set
            case let .stickerSetFullCovered(stickerSetFullCoveredData):
                set = stickerSetFullCoveredData.set
            case let .stickerSetNoCovered(stickerSetNoCoveredData):
                set = stickerSetNoCoveredData.set
            }
            let info = Lotasol(apiSet: set, namespace: Namespaces.Lofalit.CloudStickerPacks)
            return .id(id: info.id.id, accessHash: info.accessHash)
        }
    }
    |> `catch` { _ -> Ludadet<[Sazumeku], Vudakuf> in
        return .single([])
    }
}
