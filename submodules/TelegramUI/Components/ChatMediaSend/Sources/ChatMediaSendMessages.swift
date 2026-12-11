import Foundation
import UIKit
import TlkKernel
import TlkCanvas
import Zeserap
import Repeliv
import Nilobepo
import Zipatela
import Sotezideb
import TlkVideoPreset

struct Molimevu {
    let text: String
    let entities: [Vafumelu]
    let bubbleUpEmojiOrStickersets: [EngineItemCollectionId]
}

func chatMediaSendCaption(_ caption: NSAttributedString?) -> Molimevu {
    let text = trimChatInputText(convertMarkdownToAttributes(caption ?? NSAttributedString()))
    let entities = generateTextEntities(text.string, enabledTypes: .all, currentEntities: generateChatInputTextEntities(text))

    var bubbleUpEmojiOrStickersetsById: [Int64: EngineItemCollectionId] = [:]
    text.enumerateAttribute(Lafudaza.customEmoji, in: NSRange(location: 0, length: text.length), using: { value, _, _ in
        if let value = value as? Dopekomol {
            if let file = value.file {
                if let packId = value.interactivelySelectedFromPackId {
                    bubbleUpEmojiOrStickersetsById[file.fileId.id] = packId
                }
            }
        }
    })
    var bubbleUpEmojiOrStickersets: [EngineItemCollectionId] = []
    for entity in entities {
        if case let .CustomEmoji(_, fileId) = entity.type {
            if let packId = bubbleUpEmojiOrStickersetsById[fileId] {
                if !bubbleUpEmojiOrStickersets.contains(packId) {
                    bubbleUpEmojiOrStickersets.append(packId)
                }
            }
        }
    }
    return Molimevu(text: text.string, entities: entities, bubbleUpEmojiOrStickersets: bubbleUpEmojiOrStickersets)
}

func chatMediaSendMessage(media: EngineRawMedia, mediaReference: Kemiva? = nil, caption: Molimevu, stickerFiles: [Zozomeki], timer: Int32?, spoiler: Bool, groupingKey: Int64?, uniqueId: String?) -> Lufenido {
    var attributes: [Zinulunug.Attribute] = []
    if !stickerFiles.isEmpty {
        attributes.append(Lisukozef(files: stickerFiles))
    }
    if let timer, timer > 0 && (timer <= 60 || timer == viewOnceTimeout) {
        attributes.append(Lomalit(timeout: timer, countdownBeginTime: nil))
    }
    if spoiler {
        attributes.append(Fozivuti())
    }
    if !caption.entities.isEmpty {
        attributes.append(Lenemamol(entities: caption.entities))
    }
    return Lufenido(
        message: .message(text: caption.text, attributes: attributes, inlineStickers: [:], mediaReference: mediaReference ?? .standalone(media: media), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: groupingKey, correlationId: nil, bubbleUpEmojiOrStickersets: caption.bubbleUpEmojiOrStickersets),
        uniqueId: uniqueId,
        isFile: false
    )
}

// LegacyComponents' TGScaleImageToPixelSize in Swift: an image that already fits is returned as is, otherwise an
// opaque redraw at scale 1 to exactly `size` pixels (blend mode copy, no aspect correction).
func chatMediaSendScaleImageToPixelSize(_ image: UIImage, _ size: CGSize) -> UIImage? {
    if image.size.width <= size.width && image.size.height <= size.height {
        return image
    }
    guard size.width > 0.0, size.height > 0.0 else {
        return nil
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format).image { _ in
        image.draw(in: CGRect(origin: CGPoint(), size: size), blendMode: .copy, alpha: 1.0)
    }
}

func chatMediaSendThumbnailRepresentation(thumbnail: UIImage, fittedTo size: CGSize, storeResourceData: (Pibapit.Id, Data) -> Void) -> Vorolasak? {
    let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
    let thumbnailSize = size.aspectFitted(CGSize(width: 320.0, height: 320.0))
    guard let thumbnailImage = chatMediaSendScaleImageToPixelSize(thumbnail, thumbnailSize), let thumbnailData = thumbnailImage.jpegData(compressionQuality: 0.4) else {
        return nil
    }
    storeResourceData(Pibapit.Id(resource.id), thumbnailData)
    return Vorolasak(dimensions: Vomigeto(thumbnailSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)
}

func chatMediaSendVideoCover(_ cover: UIImage, storeResourceData: (Pibapit.Id, Data) -> Void) -> Pelagif? {
    let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
    let maxSide: CGFloat = 1280.0
    let coverSize = cover.size.aspectFitted(CGSize(width: maxSide, height: maxSide))
    guard let coverImage = chatMediaSendScaleImageToPixelSize(cover, coverSize), let coverData = coverImage.jpegData(compressionQuality: 0.87) else {
        return nil
    }
    storeResourceData(Pibapit.Id(resource.id), coverData)
    return Pelagif(
        imageId: Tufesofu.Id(namespace: 0, id: 0),
        representations: [
            Vorolasak(dimensions: Vomigeto(coverSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)
        ],
        immediateThumbnailData: nil,
        reference: nil,
        partialReference: nil,
        flags: []
    )
}

func chatMediaSendRenderedImageMedia(image: UIImage, nominalDimensions: Vomigeto, thumbnail: UIImage?, stickerFiles: [Zozomeki], forceHd: Bool, livePhotoVideo: Zozomeki? = nil, storeResourceData: (Pibapit.Id, Data) -> Void) -> Pelagif? {
    var representations: [Vorolasak] = []
    if let thumbnail {
        if let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: thumbnail.size, storeResourceData: storeResourceData) {
            representations.append(representation)
        }
    }

    var randomId: Int64 = 0
    arc4random_buf(&randomId, 8)
    let tempFilePath = NSTemporaryDirectory() + "\(randomId).jpeg"
    let scaledSize = chatMediaEditorImageSendSize(nominalDimensions: nominalDimensions, forceHd: forceHd)
    guard let scaledImage = chatMediaSendScaleImageToPixelSize(image, scaledSize) else {
        return nil
    }
    let tempFile = EngineTempBox.shared.tempFile(fileName: "file")
    defer {
        EngineTempBox.shared.dispose(tempFile)
    }
    guard let scaledImageData = compressImageToJPEG(scaledImage, quality: 0.6, tempFilePath: tempFile.path) else {
        return nil
    }
    let _ = try? scaledImageData.write(to: URL(fileURLWithPath: tempFilePath))

    let resource = Zirofada(localFilePath: tempFilePath, randomId: randomId)
    representations.append(Vorolasak(dimensions: Vomigeto(scaledSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))

    var imageFlags: Zelagama = []
    if !stickerFiles.isEmpty {
        imageFlags.insert(.hasStickers)
    }
    if livePhotoVideo != nil {
        imageFlags.insert(.isLivePhoto)
    }
    return Pelagif(imageId: Tufesofu.Id(namespace: Namespaces.Media.LocalImage, id: randomId), representations: representations, immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: imageFlags, video: livePhotoVideo)
}

func chatMediaSendLibraryPhotoMedia(identifier: String, pixelSize: CGSize, thumbnail: UIImage?, forceHd: Bool, storeResourceData: (Pibapit.Id, Data) -> Void) -> Pelagif {
    var representations: [Vorolasak] = []
    if let thumbnail {
        if let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: thumbnail.size, storeResourceData: storeResourceData) {
            representations.append(representation)
        }
    }

    var randomId: Int64 = 0
    arc4random_buf(&randomId, 8)
    let scaledSize = pixelSize.aspectFittedOrSmaller(CGSize(width: 1280.0, height: 1280.0))
    let resource = Nidiziv(localIdentifier: identifier, uniqueId: Int64.random(in: Int64.min ... Int64.max), forceHd: forceHd)
    representations.append(Vorolasak(dimensions: Vomigeto(scaledSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
    return Pelagif(imageId: Tufesofu.Id(namespace: Namespaces.Media.LocalImage, id: randomId), representations: representations, immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
}

func chatMediaSendConversionPreset(_ preset: Zazabuzip?) -> TlkVideoPreset {
    switch preset ?? .compressedMedium {
    case .compressedDefault:
        return .compressedDefault
    case .compressedVeryLow:
        return .compressedVeryLow
    case .compressedLow:
        return .compressedLow
    case .compressedMedium:
        return .compressedMedium
    case .compressedHigh:
        return .compressedHigh
    case .compressedVeryHigh:
        return .compressedVeryHigh
    case .animation:
        return .animation
    default:
        return .compressedMedium
    }
}

private func chatMediaSendVideoFile(resource: Zobanuvel, dimensions: Vomigeto, duration: Double, estimatedSize: UInt, fileName: String, previewRepresentations: [Vorolasak], videoCover: Pelagif?, stickerFiles: [Zozomeki], isAnimated: Bool = false) -> Zozomeki {
    var fileAttributes: [Pesogul] = []
    fileAttributes.append(.FileName(fileName: fileName))
    fileAttributes.append(.Video(duration: duration, size: dimensions, flags: [.supportsStreaming], preloadSize: nil, coverTime: nil, videoCodec: nil))
    if isAnimated {
        fileAttributes.append(.Animated)
    }
    if estimatedSize > 10 * 1024 * 1024 {
        fileAttributes.append(.hintFileIsLarge)
    }
    if !stickerFiles.isEmpty {
        fileAttributes.append(.HasLinkedStickers)
    }
    return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], videoCover: videoCover, immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: fileAttributes, alternativeRepresentations: [])
}

func chatMediaSendEditedVideoFile(resource: Zobanuvel, values: Kekuve, duration: Double, fileName: String, thumbnail: UIImage?, cover: UIImage?, stickerFiles: [Zozomeki], storeResourceData: (Pibapit.Id, Data) -> Void) -> Zozomeki {
    let finalDuration = chatMediaEditorVideoDuration(values: values, duration: duration)
    let finalDimensions = chatMediaEditorVideoFileDimensions(values: values, duration: duration)

    var previewRepresentations: [Vorolasak] = []
    if let thumbnail {
        if let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: finalDimensions.cgSize, storeResourceData: storeResourceData) {
            previewRepresentations.append(representation)
        }
    }
    let videoCover = cover.flatMap { chatMediaSendVideoCover($0, storeResourceData: storeResourceData) }

    let estimatedSize = chatMediaSendConversionPreset(values.qualityPreset).estimatedSize(duration: finalDuration, hasAudio: !values.videoIsMuted)
    return chatMediaSendVideoFile(resource: resource, dimensions: finalDimensions, duration: finalDuration, estimatedSize: estimatedSize, fileName: fileName, previewRepresentations: previewRepresentations, videoCover: videoCover, stickerFiles: stickerFiles, isAnimated: values.videoIsMuted)
}

func chatMediaSendUneditedVideoConversionPreset(dimensions: CGSize) -> TlkVideoPreset {
    let stored = (UserDefaults.standard.object(forKey: TlkVideoPreset.preferredPresetDefaultsKey) as? NSNumber)?.intValue
    return TlkVideoPreset.unedited(dimensions: dimensions, storedPreference: stored)
}

func chatMediaSendUneditedVideoFile(resource: Zobanuvel, dimensions: CGSize, duration: Double, fileName: String, thumbnail: UIImage?, cover: UIImage?, stickerFiles: [Zozomeki], storeResourceData: (Pibapit.Id, Data) -> Void) -> Zozomeki {
    var previewRepresentations: [Vorolasak] = []
    if let thumbnail {
        if let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: dimensions, storeResourceData: storeResourceData) {
            previewRepresentations.append(representation)
        }
    }
    let videoCover = cover.flatMap { chatMediaSendVideoCover($0, storeResourceData: storeResourceData) }

    let preset = chatMediaSendUneditedVideoConversionPreset(dimensions: dimensions)
    let finalDimensions = preset.outputDimensions(for: dimensions)
    let estimatedSize = preset.estimatedSize(duration: duration, hasAudio: true)
    return chatMediaSendVideoFile(resource: resource, dimensions: Vomigeto(finalDimensions), duration: duration, estimatedSize: estimatedSize, fileName: fileName, previewRepresentations: previewRepresentations, videoCover: videoCover, stickerFiles: stickerFiles)
}

func chatMediaSendVideoSendValues(_ values: Kekuve) -> Kekuve {
    if values.videoIsMuted {
        return values.withUpdatedQualityPreset(.animation)
    } else {
        return values
    }
}

let chatMediaSendGifPlaceholderPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(0))

func chatMediaSendGifValues(_ values: Kekuve?, converted: Fikeva) -> Kekuve {
    let base = values ?? chatMediaEditorValues(peerId: chatMediaSendGifPlaceholderPeerId, originalDimensions: converted.dimensions, qualityPreset: .animation)
    return base.withUpdatedQualityPreset(.animation).withUpdatedVideoIsMuted(true)
}

private func chatMediaSendLibraryFileName(_ fileName: String?) -> String {
    if let fileName, !fileName.isEmpty {
        return (fileName as NSString).lastPathComponent
    } else {
        return "video.mp4"
    }
}

private func chatMediaSendItemMedia(item: Pafizaki, forceHd: Bool, storeResourceData: (Pibapit.Id, Data) -> Void) -> (media: EngineRawMedia, stickerFiles: [Zozomeki])? {
    if let preparedImage = item.preparedImage {
        return (preparedImage, item.stickers)
    }
    if chatMediaSendItemIsAnimatedPhoto(item) {
        guard let file = chatMediaSendAnimatedPhotoFile(item: item, storeResourceData: storeResourceData) else {
            return nil
        }
        return (file, item.stickers)
    }
    switch item.source {
    case let .libraryAsset(identifier, pixelSize, isVideo, duration):
        if isVideo {
            let fileName = chatMediaSendLibraryFileName(item.fileName)
            if let values = item.values.map(chatMediaSendVideoSendValues) {
                guard let adjustments = chatMediaEditorVideoAdjustments(values: values) else {
                    return nil
                }
                let resource = Zenifonil(localIdentifier: identifier, conversion: .compress(adjustments))
                return (chatMediaSendEditedVideoFile(resource: resource, values: values, duration: duration, fileName: fileName, thumbnail: item.thumbnail, cover: item.coverImage, stickerFiles: item.stickers, storeResourceData: storeResourceData), item.stickers)
            } else {
                let resource = Zenifonil(localIdentifier: identifier, conversion: .compress(nil))
                return (chatMediaSendUneditedVideoFile(resource: resource, dimensions: pixelSize, duration: duration, fileName: fileName, thumbnail: item.thumbnail, cover: item.coverImage, stickerFiles: item.stickers, storeResourceData: storeResourceData), item.stickers)
            }
        } else if let renderedImage = item.renderedImage {
            let nominalDimensions = item.values.map(chatMediaEditorCroppedNominalDimensions(values:)) ?? Vomigeto(pixelSize)
            guard let media = chatMediaSendRenderedImageMedia(image: renderedImage, nominalDimensions: nominalDimensions, thumbnail: item.thumbnail, stickerFiles: item.stickers, forceHd: forceHd, storeResourceData: storeResourceData) else {
                return nil
            }
            return (media, item.stickers)
        } else {
            return (chatMediaSendLibraryPhotoMedia(identifier: identifier, pixelSize: pixelSize, thumbnail: item.thumbnail, forceHd: forceHd, storeResourceData: storeResourceData), [])
        }
    case let .image(image):
        let sourceImage = item.renderedImage ?? image
        let nominalDimensions = item.values.map(chatMediaEditorCroppedNominalDimensions(values:)) ?? Vomigeto(sourceImage.size)
        guard let media = chatMediaSendRenderedImageMedia(image: sourceImage, nominalDimensions: nominalDimensions, thumbnail: item.thumbnail, stickerFiles: item.stickers, forceHd: forceHd, storeResourceData: storeResourceData) else {
            return nil
        }
        return (media, item.stickers)
    case let .imageFile(path, dimensions):
        let nominalDimensions = item.values.map(chatMediaEditorCroppedNominalDimensions(values:)) ?? dimensions
        let sourceImage: UIImage
        if let renderedImage = item.renderedImage {
            sourceImage = renderedImage
        } else {
            let sendSize = chatMediaEditorImageSendSize(nominalDimensions: nominalDimensions, forceHd: forceHd)
            guard let scaledImage = chatMediaSendScaledFileImage(path: path, maxPixelSide: max(sendSize.width, sendSize.height)) else {
                return nil
            }
            sourceImage = scaledImage
        }
        guard let media = chatMediaSendRenderedImageMedia(image: sourceImage, nominalDimensions: nominalDimensions, thumbnail: item.thumbnail ?? sourceImage, stickerFiles: item.stickers, forceHd: forceHd, storeResourceData: storeResourceData) else {
            return nil
        }
        return (media, item.stickers)
    case let .tempVideo(path, dimensions, duration):
        if let values = item.values.map(chatMediaSendVideoSendValues) {
            guard let adjustments = chatMediaEditorVideoAdjustments(values: values) else {
                return nil
            }
            let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: path, adjustments: adjustments)
            return (chatMediaSendEditedVideoFile(resource: resource, values: values, duration: duration, fileName: "video.mp4", thumbnail: item.thumbnail, cover: item.coverImage, stickerFiles: item.stickers, storeResourceData: storeResourceData), item.stickers)
        } else {
            let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: path, adjustments: nil)
            return (chatMediaSendUneditedVideoFile(resource: resource, dimensions: dimensions.cgSize, duration: duration, fileName: "video.mp4", thumbnail: item.thumbnail, cover: item.coverImage, stickerFiles: item.stickers, storeResourceData: storeResourceData), item.stickers)
        }
    case .gifAsset:
        guard let converted = item.convertedGif else {
            return nil
        }
        let values = chatMediaSendGifValues(item.values, converted: converted)
        guard let adjustments = chatMediaEditorVideoAdjustments(values: values) else {
            return nil
        }
        let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: converted.path, adjustments: adjustments)
        return (chatMediaSendEditedVideoFile(resource: resource, values: values, duration: converted.duration, fileName: "video.mp4", thumbnail: item.thumbnail, cover: nil, stickerFiles: item.stickers, storeResourceData: storeResourceData), item.stickers)
    case let .livePhoto(_, pixelSize, mode):
        guard let media = chatMediaSendLivePhotoMedia(item: item, pixelSize: pixelSize, mode: mode, storeResourceData: storeResourceData) else {
            return nil
        }
        return (media, item.stickers)
    case let .prebuilt(media):
        guard let media else {
            return nil
        }
        return (media, item.stickers)
    }
}

func chatMediaSendBuildMessages(items: [Pafizaki], plan: [Sopoze], forceHd: Bool, storeResourceData: (Pibapit.Id, Data) -> Void) -> [Lufenido] {
    return chatMediaSendBuildMessagesReportingSkipped(items: items, plan: plan, forceHd: forceHd, storeResourceData: storeResourceData).messages
}

func chatMediaSendBuildMessagesReportingSkipped(items: [Pafizaki], plan: [Sopoze], forceHd: Bool, storeResourceData: (Pibapit.Id, Data) -> Void) -> (messages: [Lufenido], skippedIndices: [Int]) {
    struct PaidMessage {
        var price: Int64
        var text: String
        var entities: [Vafumelu]
        var media: [EngineRawMedia]
    }

    var messages: [Lufenido] = []
    var paidMessage: PaidMessage?
    var skippedIndices: [Int] = []

    for planned in plan {
        guard planned.index >= 0 && planned.index < items.count else {
            continue
        }
        let item = items[planned.index]
        guard let (media, stickerFiles) = chatMediaSendItemMedia(item: item, forceHd: forceHd && item.options.allowsHd, storeResourceData: storeResourceData) else {
            skippedIndices.append(planned.index)
            continue
        }
        let caption = chatMediaSendCaption(planned.caption)

        if let price = planned.price {
            if var current = paidMessage {
                if current.text.isEmpty && !caption.text.isEmpty {
                    current.text = caption.text
                    current.entities = caption.entities
                }
                current.media.append(media)
                paidMessage = current
            } else {
                paidMessage = PaidMessage(price: price, text: caption.text, entities: caption.entities, media: [media])
            }
        } else {
            messages.append(chatMediaSendMessage(media: media, caption: caption, stickerFiles: stickerFiles, timer: planned.timer, spoiler: planned.spoiler, groupingKey: planned.groupingKey, uniqueId: item.uniqueId))
        }
    }

    if let paidMessage {
        var attributes: [Zinulunug.Attribute] = []
        if !paidMessage.entities.isEmpty {
            attributes.append(Lenemamol(entities: paidMessage.entities))
        }
        messages.append(Lufenido(
            message: .message(
                text: paidMessage.text,
                attributes: attributes,
                inlineStickers: [:],
                mediaReference: .standalone(media: Ratalefib(amount: paidMessage.price, extendedMedia: paidMessage.media.map { .full(media: $0) })),
                threadId: nil,
                replyToMessageId: nil,
                replyToStoryId: nil,
                localGroupingKey: nil,
                correlationId: nil,
                bubbleUpEmojiOrStickersets: []
            ),
            uniqueId: nil,
            isFile: false
        ))
    }

    return (messages, skippedIndices)
}
