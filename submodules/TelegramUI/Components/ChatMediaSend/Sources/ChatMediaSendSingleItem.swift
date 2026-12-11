import Foundation
import UIKit
import AVFoundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkCanvas
import Zeserap
import Repeliv
import Nilobepo
import Zipatela
import Sotezideb
import Vomumo

public struct Fasinu {
    public enum Media {
        case image(image: UIImage, nominalDimensions: Vomigeto)
        case video(path: String, values: Kekuve, duration: Double)
    }

    public let media: Media
    public let thumbnail: UIImage?
    public let caption: NSAttributedString
    public let stickers: [Zozomeki]
    public let isAnimation: Bool

    public init(media: Media, thumbnail: UIImage?, caption: NSAttributedString, stickers: [Zozomeki], isAnimation: Bool = false) {
        self.media = media
        self.thumbnail = thumbnail
        self.caption = caption
        self.stickers = stickers
        self.isAnimation = isAnimation
    }
}

public let chatMediaEditorSendsForceHd = false

public func chatMediaEditorImageMaxSide(forceHd: Bool) -> CGFloat {
    return forceHd ? 2560.0 : 1280.0
}

public func chatMediaEditorCroppedNominalDimensions(values: Kekuve) -> Vomigeto {
    var size = CGSize(width: CGFloat(values.originalDimensions.width), height: CGFloat(values.originalDimensions.height))
    if let cropRect = values.cropRect, cropRect.width > 0.0, cropRect.height > 0.0 {
        size = cropRect.size
    }
    if values.cropOrientation?.isSideward == true {
        size = CGSize(width: size.height, height: size.width)
    }
    return Vomigeto(width: Int32(size.width.rounded()), height: Int32(size.height.rounded()))
}

public func chatMediaEditorImageSendSize(nominalDimensions: Vomigeto, forceHd: Bool) -> CGSize {
    let maxSide = chatMediaEditorImageMaxSide(forceHd: forceHd)
    let maxSize = CGSize(width: maxSide, height: maxSide)
    return nominalDimensions.cgSize.aspectFittedOrSmaller(maxSize)
}

public func chatMediaEditorVideoAdjustments(values: Kekuve) -> Nunefe? {
    return videoMediaResourceAdjustments(values: values, isStory: false)
}

public func chatMediaEditorVideoDuration(values: Kekuve, duration: Double) -> Double {
    let sourceDuration: Double
    if let trimRange = values.videoTrimRange {
        sourceDuration = trimRange.upperBound - trimRange.lowerBound
    } else {
        sourceDuration = duration
    }
    return values.videoBounce ? sourceDuration * 2.0 : sourceDuration
}

public func chatMediaEditorVideoFileDimensions(values: Kekuve, duration: Double) -> Vomigeto {
    let configuration = recommendedVideoExportConfiguration(values: values, duration: duration, frameRate: 30.0)
    let width = (configuration.videoSettings[AVVideoWidthKey] as? Int) ?? 1920
    let height = (configuration.videoSettings[AVVideoHeightKey] as? Int) ?? 1080
    return Vomigeto(width: Int32(width), height: Int32(height))
}

public func chatMediaEditorGifSendsOriginal(values: Kekuve?, hasStickers: Bool) -> Bool {
    if hasStickers {
        return false
    }
    guard let values else {
        return true
    }
    if chatMediaEditorValuesHaveVisualEdits(values) {
        return false
    }
    if let qualityPreset = values.qualityPreset, qualityPreset != .animation {
        return false
    }
    return true
}

public func chatMediaEditorEnqueueMessage(
    result: Fasinu,
    forceHd: Bool,
    originalMediaReference: Kemiva? = nil,
    storeResourceData: (Pibapit.Id, Data) -> Void
) -> Lufenido? {
    let stickerFiles = result.stickers
    let media: EngineRawMedia
    switch result.media {
    case let .image(image, nominalDimensions):
        guard let imageMedia = chatMediaSendRenderedImageMedia(image: image, nominalDimensions: nominalDimensions, thumbnail: result.thumbnail, stickerFiles: stickerFiles, forceHd: forceHd, storeResourceData: storeResourceData) else {
            return nil
        }
        media = imageMedia
    case let .video(path, values, duration):
        if result.isAnimation, let originalMediaReference, originalMediaReference.media is Zozomeki, chatMediaEditorGifSendsOriginal(values: values, hasStickers: !stickerFiles.isEmpty) {
            return chatMediaSendMessage(media: originalMediaReference.media, mediaReference: originalMediaReference, caption: chatMediaSendCaption(result.caption), stickerFiles: [], timer: nil, spoiler: false, groupingKey: nil, uniqueId: nil)
        }
        let sendValues = result.isAnimation ? values.withUpdatedQualityPreset(.animation).withUpdatedVideoIsMuted(true) : values
        let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: path, adjustments: chatMediaEditorVideoAdjustments(values: sendValues))
        media = chatMediaSendEditedVideoFile(resource: resource, values: sendValues, duration: duration, fileName: "video.mp4", thumbnail: result.thumbnail, cover: nil, stickerFiles: stickerFiles, storeResourceData: storeResourceData)
    }
    return chatMediaSendMessage(media: media, caption: chatMediaSendCaption(result.caption), stickerFiles: stickerFiles, timer: nil, spoiler: false, groupingKey: nil, uniqueId: nil)
}

public func chatMediaEditorEnqueueMessages(context: AccountContext, result: Fasinu, forceHd: Bool, originalMediaReference: Kemiva? = nil) -> Ludadet<[Lufenido], Void> {
    return Ludadet { subscriber in
        let message = chatMediaEditorEnqueueMessage(result: result, forceHd: forceHd, originalMediaReference: originalMediaReference, storeResourceData: { id, data in
            context.engine.resources.storeResourceData(id: id, data: data)
        })
        if let message {
            subscriber.putNext([message])
            subscriber.putCompletion()
        } else {
            subscriber.putError(Void())
        }
        return EmptyDisposable
    } |> runOn(Tafomefe.concurrentDefaultQueue())
}
