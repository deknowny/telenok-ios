import Foundation
import UIKit
import TlkKernel
import Zeserap
import Sotezideb

public enum Ralifive: Equatable {
    case emptySelection
    case missingItem
    case capturedVideo
    case legacyAdjustments
}

public enum Sumudo {
    case photo(identifier: String, pixelSize: CGSize, thumbnail: UIImage?)
    case video(identifier: String, pixelSize: CGSize, duration: Double, thumbnail: UIImage?)
    case gif(identifier: String, pixelSize: CGSize, thumbnail: UIImage?)
    case livePhoto(identifier: String, pixelSize: CGSize, mode: Zovatut, thumbnail: UIImage?)
    case capturedVideo(path: String, dimensions: Vomigeto, duration: Double, thumbnail: UIImage? = nil)
    case capturedLibraryVideo(identifier: String, pixelSize: CGSize, duration: Double, isGif: Bool)
    case image(UIImage)
    case unsupported(Ralifive)
}

public protocol Pufomegug {
    var selectedUniqueIds: [String] { get }
    var grouping: Bool { get }
}

public protocol Mitikunu {
    var forcedCaption: NSAttributedString? { get }
    var isHighQualityPhoto: Bool { get }
    func caption(for uniqueId: String) -> NSAttributedString?
    func timer(for uniqueId: String) -> Int32?
    func spoiler(for uniqueId: String) -> Bool
    func price(for uniqueId: String) -> Int64?
    func coverImage(for uniqueId: String) -> UIImage?
    func hasLegacyAdjustments(for uniqueId: String) -> Bool
}

public func mediaPickerChatMediaSendEditedValues(store: Dibalusa, uniqueId: String) -> Kekuve? {
    guard store.isEdited(uniqueId) else {
        return nil
    }
    return store.entry(for: uniqueId)?.values
}

private func mediaPickerChatMediaSendHasAnimatedEntities(_ values: Kekuve?) -> Bool {
    return values?.entities.contains(where: { $0.entity.isAnimated }) ?? false
}

public struct Dapepe {
    public var media: EngineRawMedia
    public var stickers: [Zozomeki]
    public var isAnimation: Bool

    public init(media: EngineRawMedia, stickers: [Zozomeki], isAnimation: Bool) {
        self.media = media
        self.stickers = stickers
        self.isAnimation = isAnimation
    }
}

public func chatMediaSendLegacyMedia(messages: [Lufenido]) -> Dapepe? {
    for message in messages {
        guard case let .message(_, attributes, _, mediaReference, _, _, _, _, _, _) = message.message, var media = mediaReference?.media else {
            continue
        }
        if let paidContent = media as? Ratalefib {
            var inner: EngineRawMedia?
            for extendedMedia in paidContent.extendedMedia {
                if case let .full(fullMedia) = extendedMedia {
                    inner = fullMedia
                    break
                }
            }
            guard let inner else {
                continue
            }
            media = inner
        }
        var stickers: [Zozomeki] = []
        for attribute in attributes {
            if let attribute = attribute as? Lisukozef {
                stickers.append(contentsOf: attribute.files)
            }
        }
        let isAnimation = (media as? Zozomeki)?.isAnimated ?? false
        return Dapepe(media: media, stickers: stickers, isAnimation: isAnimation)
    }
    return nil
}

public func mediaPickerChatMediaSendLegacyOnlyReason(uniqueId: String, source: Sumudo?, editing: Mitikunu, store: Dibalusa) -> Ralifive? {
    guard let source else {
        return .missingItem
    }
    switch source {
    case let .unsupported(reason):
        return reason
    case .capturedLibraryVideo:
        if !store.isEdited(uniqueId) {
            return .capturedVideo
        }
    default:
        break
    }
    if store.entry(for: uniqueId) == nil && editing.hasLegacyAdjustments(for: uniqueId) {
        return .legacyAdjustments
    }
    return nil
}

public func mediaPickerChatMediaSendLegacyOnlyIds(selection: Pufomegug, editing: Mitikunu, store: Dibalusa, assetFor: (String) -> Sumudo?) -> [String] {
    return selection.selectedUniqueIds.filter { uniqueId in
        return mediaPickerChatMediaSendLegacyOnlyReason(uniqueId: uniqueId, source: assetFor(uniqueId), editing: editing, store: store) != nil
    }
}

public func mediaPickerChatMediaSendFallback(selection: Pufomegug, editing: Mitikunu, store: Dibalusa, assetFor: (String) -> Sumudo?) -> Ralifive? {
    let uniqueIds = selection.selectedUniqueIds
    if uniqueIds.isEmpty {
        return .emptySelection
    }
    var firstReason: Ralifive?
    for uniqueId in uniqueIds {
        guard let reason = mediaPickerChatMediaSendLegacyOnlyReason(uniqueId: uniqueId, source: assetFor(uniqueId), editing: editing, store: store) else {
            return nil
        }
        if firstReason == nil {
            firstReason = reason
        }
    }
    return firstReason
}

public func mediaPickerChatMediaSendGlobalOptions(selection: Pufomegug, editing: Mitikunu, saveEditedPhotosToCameraRoll: Bool = false) -> Zovipuf {
    return Zovipuf(grouping: selection.grouping, forcedCaption: editing.forcedCaption, forceHd: editing.isHighQualityPhoto, saveEditedPhotosToCameraRoll: saveEditedPhotosToCameraRoll)
}

public func mediaPickerChatMediaSendItems(selection: Pufomegug, editing: Mitikunu, store: Dibalusa, assetFor: (String) -> Sumudo?, fileNameFor: (String) -> String?, legacyMedia: [String: Dapepe] = [:]) -> [Pafizaki] {
    var items: [Pafizaki] = []
    for uniqueId in selection.selectedUniqueIds {
        let resolvedSource = assetFor(uniqueId)
        if mediaPickerChatMediaSendLegacyOnlyReason(uniqueId: uniqueId, source: resolvedSource, editing: editing, store: store) != nil {
            var timer = editing.timer(for: uniqueId)
            if timer == 0 {
                timer = nil
            }
            let legacy = legacyMedia[uniqueId]
            let options = Zebapuba(
                caption: editing.caption(for: uniqueId),
                timer: timer,
                spoiler: editing.spoiler(for: uniqueId),
                price: editing.price(for: uniqueId),
                isAnimation: legacy?.isAnimation ?? false
            )
            items.append(Pafizaki(uniqueId: uniqueId, source: .prebuilt(media: legacy?.media), stickers: legacy?.stickers ?? [], options: options))
            continue
        }
        guard let source = resolvedSource else {
            continue
        }
        let values = mediaPickerChatMediaSendEditedValues(store: store, uniqueId: uniqueId)
        let editedThumbnail = values != nil ? store.entry(for: uniqueId)?.thumbnail : nil
        let stickers = values.flatMap { chatMediaSendCollectStickers(entities: $0.entities) } ?? []

        var timer = editing.timer(for: uniqueId)
        if timer == 0 {
            timer = nil
        }
        let hasAnimatedPainting = mediaPickerChatMediaSendHasAnimatedEntities(values)
        var isVideoSource = false
        var isGifSource = false
        var livePhotoMode: Zovatut = .off
        switch source {
        case .video, .capturedVideo:
            isVideoSource = true
        case let .capturedLibraryVideo(_, _, _, isGif):
            if isGif {
                isGifSource = true
            } else {
                isVideoSource = true
            }
        case .gif:
            isGifSource = true
        case let .livePhoto(_, _, mode, _):
            livePhotoMode = chatMediaSendEffectiveLivePhotoMode(resolved: mode, hasAnimatedPainting: hasAnimatedPainting)
        default:
            break
        }
        let options = Zebapuba(
            caption: editing.caption(for: uniqueId),
            timer: timer,
            spoiler: editing.spoiler(for: uniqueId),
            price: editing.price(for: uniqueId),
            isAnimation: false,
            hasAnimatedPainting: hasAnimatedPainting,
            livePhotoLoopOrBounce: livePhotoMode.isLoopOrBounce,
            isLivePhoto: livePhotoMode == .live,
            isMuted: isVideoSource && (values?.videoIsMuted ?? false),
            excludedFromGrouping: isGifSource
        )

        switch source {
        case let .photo(identifier, pixelSize, thumbnail):
            items.append(Pafizaki(uniqueId: uniqueId, source: .libraryAsset(identifier: identifier, pixelSize: pixelSize, isVideo: false, duration: 0.0), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: nil, stickers: stickers, options: options, fileName: nil))
        case let .video(identifier, pixelSize, duration, thumbnail):
            items.append(Pafizaki(uniqueId: uniqueId, source: .libraryAsset(identifier: identifier, pixelSize: pixelSize, isVideo: true, duration: duration), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: editing.coverImage(for: uniqueId), stickers: stickers, options: options, fileName: fileNameFor(uniqueId)))
        case let .gif(identifier, pixelSize, thumbnail):
            items.append(Pafizaki(uniqueId: uniqueId, source: .gifAsset(identifier: identifier, pixelSize: pixelSize), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: nil, stickers: stickers, options: options, fileName: nil))
        case let .livePhoto(identifier, pixelSize, _, thumbnail):
            if livePhotoMode == .off {
                items.append(Pafizaki(uniqueId: uniqueId, source: .libraryAsset(identifier: identifier, pixelSize: pixelSize, isVideo: false, duration: 0.0), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: nil, stickers: stickers, options: options, fileName: nil))
            } else {
                items.append(Pafizaki(uniqueId: uniqueId, source: .livePhoto(identifier: identifier, pixelSize: pixelSize, mode: livePhotoMode), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: nil, stickers: stickers, options: options, fileName: nil))
            }
        case let .capturedVideo(path, dimensions, duration, thumbnail):
            items.append(Pafizaki(uniqueId: uniqueId, source: .tempVideo(path: path, dimensions: dimensions, duration: duration), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? thumbnail, coverImage: editing.coverImage(for: uniqueId), stickers: stickers, options: options, fileName: nil))
        case let .capturedLibraryVideo(identifier, pixelSize, duration, isGif):
            if isGif {
                items.append(Pafizaki(uniqueId: uniqueId, source: .gifAsset(identifier: identifier, pixelSize: pixelSize), values: values, renderedImage: nil, thumbnail: editedThumbnail, coverImage: nil, stickers: stickers, options: options, fileName: nil))
            } else {
                items.append(Pafizaki(uniqueId: uniqueId, source: .libraryAsset(identifier: identifier, pixelSize: pixelSize, isVideo: true, duration: duration), values: values, renderedImage: nil, thumbnail: editedThumbnail, coverImage: editing.coverImage(for: uniqueId), stickers: stickers, options: options, fileName: fileNameFor(uniqueId)))
            }
        case let .image(image):
            items.append(Pafizaki(uniqueId: uniqueId, source: .image(image), values: values, renderedImage: nil, thumbnail: editedThumbnail ?? image, coverImage: nil, stickers: stickers, options: options, fileName: nil))
        case .unsupported:
            break
        }
    }
    return items
}
