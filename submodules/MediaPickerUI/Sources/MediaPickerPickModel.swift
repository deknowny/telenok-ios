import Foundation
import UIKit
import Photos
import TlkReactive
import TlkKernel
import TlkMediaPick
import Tosuzo
import Rokisela

// The media picker over Telenok's picked-media models (TlkPickSelection / TlkPickEdits of ChatMediaPickedItem)
// instead of LegacyComponents' TGMediaSelectionContext / TGMediaEditingContext / TGMediaAsset (plan O3.6,
// group 13). Editor results (crop, trim, paint) come from the chat media editor's Dibalusa.

extension ChatMediaPickedItem {
    /// Pixel size of the original (what TGMediaEditableItem.originalSize gave the selected list's mosaic).
    var mediaPickerOriginalSize: CGSize {
        switch self {
        case let .asset(asset):
            return CGSize(width: CGFloat(asset.pixelWidth), height: CGFloat(asset.pixelHeight))
        case let .image(image, _):
            return image.size
        case let .video(url):
            return chatMediaPickedVideoInfo(url: url)?.dimensions ?? CGSize()
        }
    }

    var mediaPickerOriginalDuration: Double {
        switch self {
        case let .asset(asset):
            return asset.duration
        case .image:
            return 0.0
        case let .video(url):
            return chatMediaPickedVideoInfo(url: url)?.duration ?? 0.0
        }
    }

    /// The original's picture for thumbnails (the grid's undo toast, the selected list).
    func mediaPickerImage(targetSize: CGSize) -> Ludadet<UIImage?, Vudakuf> {
        switch self {
        case let .asset(asset):
            return assetImage(asset: asset, targetSize: targetSize, exact: false)
        case let .image(image, _):
            return .single(image)
        case let .video(url):
            return Ludadet { subscriber in
                subscriber.putNext(chatMediaPickedVideoThumbnail(url: url, maximumSize: targetSize))
                subscriber.putCompletion()
                return EmptyDisposable
            }
            |> runOn(Tafomefe.concurrentDefaultQueue())
        }
    }
}

/// Size the selected list lays the item out with: the editor's crop if any, else the original.
func mediaPickerEditedDimensions(_ item: ChatMediaPickedItem, store: Dibalusa?) -> CGSize {
    if let store, let values = mediaPickerChatMediaSendEditedValues(store: store, uniqueId: item.uniqueId) {
        return chatMediaEditorCroppedNominalDimensions(values: values).cgSize
    }
    return item.mediaPickerOriginalSize
}

/// Duration the selected list shows for a video: the editor's trim if any, else the original.
func mediaPickerEditedDuration(_ item: ChatMediaPickedItem, store: Dibalusa?) -> Double {
    if let store, let values = mediaPickerChatMediaSendEditedValues(store: store, uniqueId: item.uniqueId), let range = values.videoTrimRange {
        return range.upperBound - range.lowerBound
    }
    return item.mediaPickerOriginalDuration
}

private func mediaPickerCancelOnMain(_ observation: TlkPickObservation) {
    if Thread.isMainThread {
        observation.cancel()
    } else {
        DispatchQueue.main.async {
            observation.cancel()
        }
    }
}

/// The current value of `read` now and after each matching change of `edits` (models live on the main thread).
func mediaPickerEditsSignal<T>(_ edits: ChatMediaPickEdits, matching: @escaping (TlkPickEditChange) -> Bool, read: @escaping () -> T) -> Ludadet<T, Vudakuf> {
    return Ludadet { subscriber in
        subscriber.putNext(read())
        let observation = edits.observe { change in
            if matching(change) {
                subscriber.putNext(read())
            }
        }
        return Zelemefa {
            mediaPickerCancelOnMain(observation)
        }
    }
    |> runOn(Tafomefe.mainQueue())
}

func mediaPickerThumbnailSignal(_ edits: ChatMediaPickEdits, id: String) -> Ludadet<UIImage?, Vudakuf> {
    return mediaPickerEditsSignal(edits, matching: { $0 == .thumbnail(id) }, read: { edits.thumbnail(for: id) })
}

func mediaPickerSpoilerSignal(_ edits: ChatMediaPickEdits, id: String) -> Ludadet<Bool, Vudakuf> {
    return mediaPickerEditsSignal(edits, matching: { $0 == .spoiler(id) }, read: { edits.spoiler(for: id) })
}

func mediaPickerPriceSignal(_ edits: ChatMediaPickEdits, id: String) -> Ludadet<Int64?, Vudakuf> {
    return mediaPickerEditsSignal(edits, matching: { $0 == .price(id) }, read: { edits.price(for: id) })
}

/// The item's stored live photo mode, re-read when it or the «force live photo» switch changes.
func mediaPickerLivePhotoModeSignal(_ edits: ChatMediaPickEdits, id: String) -> Ludadet<Zovatut?, Vudakuf> {
    return mediaPickerEditsSignal(edits, matching: { $0 == .livePhotoMode(id) || $0 == .forceLivePhoto }, read: {
        return edits.livePhotoMode(for: id).map { Zovatut(legacyRawValue: $0) }
    })
}

/// `animated` of each selection change (what TGMediaSelectionChange.animated gave the picker).
func mediaPickerSelectionChangedSignal(_ selection: ChatMediaPickSelection) -> Ludadet<Bool, Vudakuf> {
    return Ludadet { subscriber in
        let observation = selection.observe { change in
            subscriber.putNext(change.animated)
        }
        return Zelemefa {
            mediaPickerCancelOnMain(observation)
        }
    }
    |> runOn(Tafomefe.mainQueue())
}

/// Fires when the editor rewrote an item's thumbnail (its crop may have changed the item's size).
func mediaPickerEditedThumbnailsSignal(_ edits: ChatMediaPickEdits) -> Ludadet<Void, Vudakuf> {
    return Ludadet { subscriber in
        let observation = edits.observe { change in
            if case .thumbnail = change {
                subscriber.putNext(Void())
            }
        }
        return Zelemefa {
            mediaPickerCancelOnMain(observation)
        }
    }
    |> runOn(Tafomefe.mainQueue())
}

/// Ids of the selected items in order, with the first price set on any of them (a paid batch has one price).
func mediaPickerSelectedPrice(selection: ChatMediaPickSelection?, edits: ChatMediaPickEdits) -> Int64? {
    guard let selection else {
        return nil
    }
    return edits.firstPrice(in: selection.selectedIds)
}

func mediaPickerSetPrice(_ price: Int64?, selection: ChatMediaPickSelection?, edits: ChatMediaPickEdits) {
    for id in selection?.selectedIds ?? [] {
        edits.setPrice(price, for: id)
    }
}

/// HEIC originals among the selected library assets (the «convert to JPEG» question before sending as files).
func mediaPickerSelectionHasHeic(_ selection: ChatMediaPickSelection?) -> Bool {
    for item in selection?.selectedItems ?? [] {
        if case let .asset(asset) = item, let type = asset.value(forKey: "uniformTypeIdentifier") as? String, type.contains("heic") {
            return true
        }
    }
    return false
}
