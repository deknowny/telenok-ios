import Foundation
import UIKit
import Photos
import CoreImage
import UniformTypeIdentifiers
import TlkReactive
import TlkKernel
import TlkAccountHub
import Zeserap
import Zipatela
import TlkMediaPick
import ChatMediaSendFileNaming

// Sending picked media "as files" in our code (plan O3.6, group 13) — replaces the old picker's
// TGMediaAssetsController.resultSignals/pasteboardResultSignals with TGMediaAssetsControllerSendFileIntent and
// legacyAssetPickerEnqueueMessages. Rules as in telenok-main 591d0d8f40:
// LegacyComponents/Sources/TGMediaAssetsController.m (file intent), TGMediaAssetModernImageSignals.m
// (imageDataForAsset:convertToJpeg:), TGFileUtils.m (TGMimeTypeForFileUTI) and
// LegacyMediaPickerEnqueue/Sources/LegacyMediaPickers.swift (.file / .video asFile messages).

/// One picked item to send as a file, with what the picker's edits give it.
public struct ChatMediaSendFileItem {
    public var item: ChatMediaPickedItem
    public var caption: NSAttributedString?
    public var timer: Int32?
    public var spoiler: Bool
    public var price: Int64?

    public init(item: ChatMediaPickedItem, caption: NSAttributedString?, timer: Int32?, spoiler: Bool, price: Int64?) {
        self.item = item
        self.caption = caption
        self.timer = timer
        self.spoiler = spoiler
        self.price = price
    }
}

/// The asset's own file name (PHAsset "filename", else its first resource's original name) — TGMediaAsset.fileName.
func chatMediaSendAssetFileName(_ asset: PHAsset) -> String? {
    if let fileName = asset.value(forKey: "filename") as? String {
        return fileName
    }
    return PHAssetResource.assetResources(for: asset).first?.originalFilename
}

/// The asset's last resource's byte size, when Photos knows it.
func chatMediaSendAssetResourceSize(_ asset: PHAsset) -> Int64? {
    guard let resource = PHAssetResource.assetResources(for: asset).last, let value = resource.value(forKey: "fileSize") as? CLong, value > 0 else {
        return nil
    }
    return Int64(bitPattern: UInt64(value))
}

private enum ChatMediaSendFilePrepared {
    case tempFile(path: String, fileName: String, mimeType: String, thumbnail: UIImage?)
    case libraryPhoto(localIdentifier: String, fileName: String, mimeType: String)
    case libraryVideo(asset: PHAsset, fileName: String, thumbnail: UIImage?)
    /// A GIF asset converted to MP4 — sent as the media mode's animation (stock "cameraVideo", Animation preset).
    case gifAnimation(converted: Fikeva, thumbnail: UIImage?)
    /// A pasted video — sent as the media mode's unedited video (stock "cameraVideo" in both intents).
    case pastedVideo(path: String, dimensions: Vomigeto, duration: Double, thumbnail: UIImage?)

    var kind: ChatMediaSendFileModeKind {
        switch self {
        case .tempFile, .libraryPhoto:
            return .file
        case .libraryVideo:
            return .libraryVideoFile
        case .gifAnimation:
            return .animation
        case .pastedVideo:
            return .video
        }
    }
}

private func chatMediaSendTempFilePath() -> String {
    var randomId: Int64 = 0
    arc4random_buf(&randomId, 8)
    return NSTemporaryDirectory() + "\(String(UInt64(bitPattern: randomId), radix: 16)).bin"
}

/// TGMediaAssetModernImageSignals imageDataForAsset (full size, local only) with optional HEIC → JPEG; nil when the
/// photo is only in iCloud.
private func chatMediaSendPhotoData(asset: PHAsset, convertToJpeg: Bool) -> Ludadet<(data: Data, uti: String?, fileName: String?)?, Vudakuf> {
    return Ludadet { subscriber in
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = false
        let token = PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options, resultHandler: { data, dataUTI, _, info in
            let inCloud = (info?[PHImageResultIsInCloudKey] as? NSNumber)?.boolValue ?? false
            guard var data, !(inCloud && data.isEmpty) else {
                subscriber.putNext(nil)
                subscriber.putCompletion()
                return
            }
            var uti = dataUTI
            var fileName = chatMediaSendPhotoFileName(dataFileURL: info?[tlkLit("xztkorfgttqwjkh53vgcoim2fv6a")] as? URL, assetFileName: chatMediaSendAssetFileName(asset))
            if convertToJpeg, let assetUti = asset.value(forKey: "uniformTypeIdentifier") as? String, assetUti.contains("heic") {
                let context = CIContext()
                if let image = CIImage(data: data), let colorSpace = image.colorSpace {
                    let url = URL(fileURLWithPath: NSTemporaryDirectory() + "\(String(arc4random(), radix: 16)).jpg")
                    if (try? context.writeJPEGRepresentation(of: image, to: url, colorSpace: colorSpace, options: [:])) != nil, let converted = try? Data(contentsOf: url, options: .alwaysMapped) {
                        data = converted
                        uti = "public.jpeg"
                        fileName = fileName.flatMap(chatMediaSendJpegFileName)
                    }
                }
            }
            subscriber.putNext((data, uti, fileName))
            subscriber.putCompletion()
        })
        return Zelemefa {
            PHImageManager.default().cancelImageRequest(token)
        }
    }
}

/// The stock's inline thumbnail: aspect-ratio thumbnail within 256×256, network allowed.
private func chatMediaSendAssetThumbnail(asset: PHAsset) -> Ludadet<UIImage?, Vudakuf> {
    return Ludadet { subscriber in
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        let token = PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: 256.0, height: 256.0), contentMode: .aspectFit, options: options, resultHandler: { image, _ in
            subscriber.putNext(image)
            subscriber.putCompletion()
        })
        return Zelemefa {
            PHImageManager.default().cancelImageRequest(token)
        }
    }
}

private func chatMediaSendPrepareFile(_ item: ChatMediaPickedItem, pastedIndex: Int, convertToJpeg: Bool) -> Ludadet<ChatMediaSendFilePrepared?, Vudakuf> {
    switch item {
    case let .asset(asset):
        if chatMediaSendFileModeKind(isGifAsset: chatMediaSendAssetIsGif(asset), isLibraryVideo: false, isPastedVideo: false) == .animation {
            // The stock's TGMediaAssetGifType branch ignores the file intent: the GIF goes as an MP4 animation.
            return combineLatest(Nofukon.shared.convertGif(identifier: asset.localIdentifier), chatMediaSendAssetThumbnail(asset: asset))
            |> take(1)
            |> mapToSignal { converted, thumbnail -> Ludadet<ChatMediaSendFilePrepared?, Vudakuf> in
                if let converted {
                    return .single(.gifAnimation(converted: converted, thumbnail: thumbnail))
                }
                // Not convertible (the stock's converter failed the item): the original data as a file.
                return chatMediaSendPhotoData(asset: asset, convertToJpeg: false)
                |> map { result -> ChatMediaSendFilePrepared? in
                    guard let result else {
                        return nil
                    }
                    let path = chatMediaSendTempFilePath()
                    guard (try? result.data.write(to: URL(fileURLWithPath: path), options: .atomic)) != nil else {
                        return nil
                    }
                    return .tempFile(path: path, fileName: result.fileName ?? "file", mimeType: chatMediaSendFileMimeType(uti: result.uti), thumbnail: nil)
                }
            }
        }
        if asset.mediaType == .video {
            let fileName = chatMediaSendVideoFileName(assetFileName: chatMediaSendAssetFileName(asset))
            return chatMediaSendAssetThumbnail(asset: asset)
            |> map { thumbnail -> ChatMediaSendFilePrepared? in
                return .libraryVideo(asset: asset, fileName: fileName, thumbnail: thumbnail)
            }
        }
        return chatMediaSendPhotoData(asset: asset, convertToJpeg: convertToJpeg)
        |> map { result -> ChatMediaSendFilePrepared? in
            if let result {
                let path = chatMediaSendTempFilePath()
                guard (try? result.data.write(to: URL(fileURLWithPath: path), options: .atomic)) != nil else {
                    return nil
                }
                return .tempFile(path: path, fileName: result.fileName ?? "file", mimeType: chatMediaSendFileMimeType(uti: result.uti), thumbnail: nil)
            }
            // Only in iCloud: the file is fetched from the library on upload.
            let assetUti = asset.value(forKey: "uniformTypeIdentifier") as? String
            let fileName = chatMediaSendAssetFileName(asset).flatMap(chatMediaSendJpegFileName) ?? "image.jpg"
            return .libraryPhoto(localIdentifier: asset.localIdentifier, fileName: fileName, mimeType: chatMediaSendFileMimeType(uti: assetUti))
        }
    case let .image(image, _):
        return Ludadet { subscriber in
            let path = chatMediaSendTempFilePath()
            if let data = image.jpegData(compressionQuality: 1.0), (try? data.write(to: URL(fileURLWithPath: path), options: .atomic)) != nil {
                subscriber.putNext(.tempFile(path: path, fileName: chatMediaSendPastedImageFileName(index: pastedIndex), mimeType: chatMediaSendFileMimeType(uti: UTType.jpeg.identifier), thumbnail: image))
            } else {
                subscriber.putNext(nil)
            }
            subscriber.putCompletion()
            return EmptyDisposable
        }
    case let .video(url):
        // As the stock: a pasted video goes as a video even in file mode (pasteboardResultSignals "cameraVideo").
        let thumbnail = chatMediaPickedVideoThumbnail(url: url, maximumSize: CGSize(width: 256.0, height: 256.0))
        if let info = chatMediaPickedVideoInfo(url: url) {
            return .single(.pastedVideo(path: url.path, dimensions: Vomigeto(width: Int32(info.dimensions.width), height: Int32(info.dimensions.height)), duration: info.duration, thumbnail: thumbnail))
        }
        let fileName = url.lastPathComponent.isEmpty ? "video.mp4" : url.lastPathComponent
        return .single(.tempFile(path: url.path, fileName: fileName, mimeType: chatMediaSendFileMimeType(uti: UTType(filenameExtension: url.pathExtension)?.identifier), thumbnail: thumbnail))
    }
}

private func chatMediaSendFileMedia(_ prepared: ChatMediaSendFilePrepared, storeResourceData: (Pibapit.Id, Data) -> Void) -> Zozomeki {
    var randomId: Int64 = 0
    arc4random_buf(&randomId, 8)
    switch prepared {
    case let .tempFile(path, fileName, mimeType, thumbnail):
        var previewRepresentations: [Vorolasak] = []
        if let thumbnail, let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: thumbnail.size, storeResourceData: storeResourceData) {
            previewRepresentations.append(representation)
        }
        let resource = Zirofada(localFilePath: path, randomId: randomId)
        return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: randomId), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: mimeType, size: engineFileSize(path), attributes: [.FileName(fileName: fileName)], alternativeRepresentations: [])
    case let .libraryPhoto(localIdentifier, fileName, mimeType):
        let resource = Nidiziv(localIdentifier: localIdentifier, uniqueId: Int64.random(in: Int64.min ... Int64.max))
        return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: randomId), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: mimeType, size: nil, attributes: [.FileName(fileName: fileName)], alternativeRepresentations: [])
    case let .libraryVideo(asset, fileName, thumbnail):
        var previewRepresentations: [Vorolasak] = []
        let dimensions = CGSize(width: CGFloat(asset.pixelWidth), height: CGFloat(asset.pixelHeight))
        if let thumbnail, let representation = chatMediaSendThumbnailRepresentation(thumbnail: thumbnail, fittedTo: dimensions, storeResourceData: storeResourceData) {
            previewRepresentations.append(representation)
        }
        var attributes: [Pesogul] = [.FileName(fileName: fileName)]
        if let size = chatMediaSendAssetResourceSize(asset), chatMediaSendFileIsLarge(size: size) {
            attributes.append(.hintFileIsLarge)
        }
        let resource = Zenifonil(localIdentifier: asset.localIdentifier, conversion: .passthrough)
        return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: attributes, alternativeRepresentations: [])
    case let .gifAnimation(converted, thumbnail):
        // The media mode's GIF (ChatMediaSendMessages .gifAsset): muted, Animation preset, ".Animated".
        let values = chatMediaSendGifValues(nil, converted: converted)
        let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: converted.path, adjustments: chatMediaEditorVideoAdjustments(values: values))
        return chatMediaSendEditedVideoFile(resource: resource, values: values, duration: converted.duration, fileName: "video.mp4", thumbnail: thumbnail, cover: nil, stickerFiles: [], storeResourceData: storeResourceData)
    case let .pastedVideo(path, dimensions, duration, thumbnail):
        // The media mode's unedited pasted video (ChatMediaSendMessages .tempVideo without values).
        let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: path, adjustments: nil)
        return chatMediaSendUneditedVideoFile(resource: resource, dimensions: dimensions.cgSize, duration: duration, fileName: "video.mp4", thumbnail: thumbnail, cover: nil, stickerFiles: [], storeResourceData: storeResourceData)
    }
}

/// Messages for `items` sent as files: photos as their original data (HEIC → JPEG when asked), iCloud-only photos
/// from the library on upload, videos untouched from the library, pasted images as JPEG. Caption placement and
/// grouping follow `chatMediaSendPlan` (the stock's rules); GIFs go as MP4 animations and pasted videos as videos,
/// and each kind keeps the edits the stock's dictionaries kept (`chatMediaSendFileModeAttributes`).
public func chatMediaSendFileMessages(context: AccountContext, items: [ChatMediaSendFileItem], global: Zovipuf, convertToJpeg: Bool) -> Ludadet<[Lufenido], Vudakuf> {
    if items.isEmpty {
        return .single([])
    }
    let resources = context.engine.resources
    let plan = chatMediaSendPlan(items: items.map { Zebapuba(caption: $0.caption, timer: $0.timer, spoiler: $0.spoiler, price: $0.price) }, global: global, makeGroupingKey: {
        return Int64.random(in: Int64.min ... Int64.max)
    })
    let pastedIndices = chatMediaSendPastedFileIndices(count: items.count, grouped: plan.contains(where: { $0.groupingKey != nil }))
    let prepared = combineLatest(items.enumerated().map { index, item in
        return chatMediaSendPrepareFile(item.item, pastedIndex: pastedIndices[index], convertToJpeg: convertToJpeg)
    })
    return prepared
    |> take(1)
    |> map { prepared -> [Lufenido] in
        let storeResourceData: (Pibapit.Id, Data) -> Void = { id, data in
            resources.storeResourceData(id: id, data: data)
        }
        var messages: [Lufenido] = []
        var paid: (price: Int64, caption: Molimevu, media: [EngineRawMedia])?
        for planned in plan {
            guard planned.index < prepared.count, let file = prepared[planned.index] else {
                continue
            }
            let item = items[planned.index]
            let media = chatMediaSendFileMedia(file, storeResourceData: storeResourceData)
            let caption = chatMediaSendCaption(planned.caption)
            let carried = chatMediaSendFileModeAttributes(file.kind, hasTimer: planned.timer != nil)
            let spoiler = carried.spoiler ? item.spoiler : false
            let price: Int64? = carried.price ? planned.price : nil
            if let price {
                if var current = paid {
                    if current.caption.text.isEmpty && !caption.text.isEmpty {
                        current.caption = caption
                    }
                    current.media.append(media)
                    paid = current
                } else {
                    paid = (price, caption, [media])
                }
                continue
            }
            var message = chatMediaSendMessage(media: media, caption: caption, stickerFiles: [], timer: carried.timer ? planned.timer : nil, spoiler: spoiler, groupingKey: carried.grouping ? planned.groupingKey : nil, uniqueId: item.item.uniqueId)
            message.isFile = carried.isFile
            messages.append(message)
        }
        if let paid {
            var attributes: [Zinulunug.Attribute] = []
            if !paid.caption.entities.isEmpty {
                attributes.append(Lenemamol(entities: paid.caption.entities))
            }
            messages.append(Lufenido(
                message: .message(text: paid.caption.text, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: Ratalefib(amount: paid.price, extendedMedia: paid.media.map { .full(media: $0) })), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: []),
                uniqueId: nil,
                isFile: false
            ))
        }
        return messages
    }
}

/// The picker's selection and edits as file items, in selection order: the item's own caption unless a caption is
/// forced (the plan places the forced one), its timer and spoiler, and its price except for pasted media — what
/// the old bridge copied into TGMediaEditingContext before the file intent.
public func mediaPickerFileSendItems(selection: ChatMediaPickSelection, edits: ChatMediaPickEdits, isPasteboard: Bool) -> [ChatMediaSendFileItem] {
    var result: [ChatMediaSendFileItem] = []
    for id in selection.selectedIds {
        guard let item = selection.item(for: id) else {
            continue
        }
        result.append(ChatMediaSendFileItem(
            item: item,
            caption: edits.isCaptionForced ? nil : edits.caption(for: id),
            timer: edits.timer(for: id),
            spoiler: edits.spoiler(for: id),
            price: isPasteboard ? nil : edits.price(for: id)
        ))
    }
    return result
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
