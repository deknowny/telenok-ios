import Foundation
import UIKit
import Photos
import TlkReactive
import TlkKernel
import TlkAccountHub
import Sotezideb
import Tosuzo
import Rokisela

/// What ChatMediaSend reads from the picker: the picked items in order and their send options (plan O3.6, group
/// 13 — over ChatMediaPickSelection / ChatMediaPickEdits; the old context read TGMediaSelectionContext /
/// TGMediaEditingContext). Snapshot of the order and globals at send time.
final class MediaPickerChatMediaSendContext: Pufomegug, Mitikunu {
    private let edits: ChatMediaPickEdits
    private let isPasteboard: Bool
    private let itemsById: [String: ChatMediaPickedItem]

    let selectedUniqueIds: [String]
    let grouping: Bool
    let forcedCaption: NSAttributedString?
    let isHighQualityPhoto: Bool

    init(selection: ChatMediaPickSelection?, edits: ChatMediaPickEdits, isPasteboard: Bool) {
        self.edits = edits
        self.isPasteboard = isPasteboard

        var itemsById: [String: ChatMediaPickedItem] = [:]
        for id in selection?.selectedIds ?? [] {
            if let item = selection?.item(for: id) {
                itemsById[id] = item
            }
        }
        self.selectedUniqueIds = (selection?.selectedIds ?? []).filter { itemsById[$0] != nil }
        self.itemsById = itemsById
        self.grouping = selection?.grouping ?? false
        self.forcedCaption = edits.forcedCaption
        self.isHighQualityPhoto = isPasteboard ? false : edits.highQualityPhoto
    }

    func item(for uniqueId: String) -> ChatMediaPickedItem? {
        return self.itemsById[uniqueId]
    }

    func caption(for uniqueId: String) -> NSAttributedString? {
        return self.edits.caption(for: uniqueId)
    }

    func timer(for uniqueId: String) -> Int32? {
        return self.edits.timer(for: uniqueId)
    }

    func spoiler(for uniqueId: String) -> Bool {
        return self.edits.spoiler(for: uniqueId)
    }

    func price(for uniqueId: String) -> Int64? {
        guard !self.isPasteboard else {
            return nil
        }
        return self.edits.price(for: uniqueId)
    }

    func coverImage(for uniqueId: String) -> UIImage? {
        return self.edits.coverImage(for: uniqueId)
    }

    // Editor results live in Dibalusa only; nothing is left for a legacy sender.
    func hasLegacyAdjustments(for uniqueId: String) -> Bool {
        return false
    }

    func livePhotoMode(_ asset: PHAsset) -> Zovatut {
        let stored = self.edits.livePhotoMode(for: asset.localIdentifier).map { Zovatut(legacyRawValue: $0) }
        let isLiveAsset = asset.mediaSubtypes.contains(.photoLive)
        return chatMediaSendResolvedLivePhotoMode(stored: stored, isLiveAsset: isLiveAsset, forceLivePhotoEnabled: self.edits.forceLivePhoto)
    }

    func source(for uniqueId: String, thumbnail: UIImage?) -> Sumudo? {
        guard let item = self.itemsById[uniqueId] else {
            return nil
        }
        switch item {
        case let .image(image, _):
            return .image(image)
        case let .video(url):
            guard let info = chatMediaPickedVideoInfo(url: url) else {
                return .unsupported(.capturedVideo)
            }
            if let identifier = MediaPickerSystemPickedGifs.shared.identifier(path: url.path) {
                // A GIF picked in the system picker without library access, already converted where the GIF converter
                // looks (garvis OD-347): sent as a GIF (animation), like a GIF from the library.
                return .gif(identifier: identifier, pixelSize: info.dimensions, thumbnail: thumbnail)
            }
            return .capturedVideo(path: url.path, dimensions: Vomigeto(width: Int32(info.dimensions.width), height: Int32(info.dimensions.height)), duration: info.duration, thumbnail: thumbnail)
        case let .asset(backingAsset):
            let pixelSize = CGSize(width: CGFloat(backingAsset.pixelWidth), height: CGFloat(backingAsset.pixelHeight))
            if chatMediaSendAssetIsGif(backingAsset) {
                return .gif(identifier: backingAsset.localIdentifier, pixelSize: pixelSize, thumbnail: thumbnail)
            }
            if backingAsset.mediaType == .video {
                return .video(identifier: backingAsset.localIdentifier, pixelSize: pixelSize, duration: backingAsset.duration, thumbnail: thumbnail)
            }
            let livePhotoMode = self.livePhotoMode(backingAsset)
            if livePhotoMode != .off {
                return .livePhoto(identifier: backingAsset.localIdentifier, pixelSize: pixelSize, mode: livePhotoMode, thumbnail: thumbnail)
            }
            return .photo(identifier: backingAsset.localIdentifier, pixelSize: pixelSize, thumbnail: thumbnail)
        }
    }

    func backingAsset(for uniqueId: String) -> PHAsset? {
        return self.itemsById[uniqueId]?.phAsset
    }
}

func mediaPickerAssetOriginalFileName(_ asset: PHAsset) -> String? {
    let resources = PHAssetResource.assetResources(for: asset)
    let preferredTypes: [PHAssetResourceType] = asset.mediaType == .video ? [.video, .fullSizeVideo] : [.photo, .fullSizePhoto]
    for type in preferredTypes {
        if let resource = resources.first(where: { $0.type == type }), !resource.originalFilename.isEmpty {
            return resource.originalFilename
        }
    }
    return resources.first(where: { !$0.originalFilename.isEmpty })?.originalFilename
}

let mediaPickerChatMediaSendAssetThumbnailSize = CGSize(width: 256.0, height: 256.0)

private func mediaPickerChatMediaSendAssetThumbnail(_ asset: PHAsset) -> Ludadet<UIImage?, Vudakuf> {
    return last(signal: assetImage(asset: asset, targetSize: mediaPickerChatMediaSendAssetThumbnailSize, exact: false, deliveryMode: .highQualityFormat))
    |> map { image -> UIImage? in
        return image ?? nil
    }
}

func mediaPickerChatMediaSendPrepareThumbnails(context: AccountContext, sendContext: MediaPickerChatMediaSendContext, store: Dibalusa) -> Ludadet<[String: UIImage], Vudakuf> {
    var signals: [Ludadet<(String, UIImage?, Bool), Vudakuf>] = []
    var editedVideoSignals: [Ludadet<(String, UIImage?, Bool), Vudakuf>] = []
    for uniqueId in sendContext.selectedUniqueIds {
        guard let asset = sendContext.backingAsset(for: uniqueId) else {
            if case let .video(url)? = sendContext.item(for: uniqueId), mediaPickerChatMediaSendEditedValues(store: store, uniqueId: uniqueId) == nil {
                signals.append(Ludadet<(String, UIImage?, Bool), Vudakuf> { subscriber in
                    subscriber.putNext((uniqueId, chatMediaPickedVideoThumbnail(url: url, maximumSize: mediaPickerChatMediaSendAssetThumbnailSize), false))
                    subscriber.putCompletion()
                    return EmptyDisposable
                }
                |> runOn(Tafomefe.concurrentDefaultQueue()))
            }
            continue
        }
        let editedValues = mediaPickerChatMediaSendEditedValues(store: store, uniqueId: uniqueId)
        if asset.mediaType == .video, let editedValues {
            editedVideoSignals.append(chatMediaSendEditedVideoThumbnail(context: context, identifier: asset.localIdentifier, values: editedValues)
            |> mapToSignal { image -> Ludadet<(String, UIImage?, Bool), Vudakuf> in
                if let image {
                    return .single((uniqueId, image, true))
                }
                return mediaPickerChatMediaSendAssetThumbnail(asset)
                |> map { image in
                    return (uniqueId, image, false)
                }
            })
        } else if editedValues == nil || store.entry(for: uniqueId)?.thumbnail == nil {
            signals.append(mediaPickerChatMediaSendAssetThumbnail(asset)
            |> map { image in
                return (uniqueId, image, false)
            })
        }
    }
    return combineLatest(combineLatest(signals), chatMediaSendBoundedCombine(editedVideoSignals, maxConcurrent: chatMediaSendMaxConcurrentVideoThumbnails))
    |> take(1)
    |> deliverOnMainQueue
    |> map { assetResults, editedVideoResults -> [String: UIImage] in
        let results = assetResults + editedVideoResults.compactMap { $0 }
        var assetThumbnails: [String: UIImage] = [:]
        for (uniqueId, image, isEditedVideo) in results {
            guard let image else {
                continue
            }
            if isEditedVideo {
                store.update(uniqueId) { entry in
                    entry.thumbnail = image
                }
            } else {
                assetThumbnails[uniqueId] = image
            }
        }
        return assetThumbnails
    }
}
