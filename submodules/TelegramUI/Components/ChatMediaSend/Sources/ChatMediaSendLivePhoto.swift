import Foundation
import UIKit
import Photos
import TlkReactive
import TlkKernel
import CryptoKit
import Zipatela
import Sotezideb
import TlkVideoPreset

public enum Zovatut: Equatable {
    case off
    case live
    case loop
    case bounce

    // Raw values of the picker's stored live photo mode (TGMediaLivePhotoMode: off, live, loop, bounce);
    // the bridge to the ObjC enum lives in the modules that still talk to the old editing context.
    public init(legacyRawValue: UInt) {
        switch legacyRawValue {
        case 1:
            self = .live
        case 2:
            self = .loop
        case 3:
            self = .bounce
        default:
            self = .off
        }
    }

    public var legacyRawValue: UInt {
        switch self {
        case .off:
            return 0
        case .live:
            return 1
        case .loop:
            return 2
        case .bounce:
            return 3
        }
    }

    public var isLoopOrBounce: Bool {
        return self == .loop || self == .bounce
    }
}

public func chatMediaSendResolvedLivePhotoMode(stored: Zovatut?, isLiveAsset: Bool, forceLivePhotoEnabled: Bool) -> Zovatut {
    if let stored {
        return stored
    }
    guard isLiveAsset else {
        return .off
    }
    return forceLivePhotoEnabled ? .live : .off
}

public func chatMediaSendEffectiveLivePhotoMode(resolved: Zovatut, hasAnimatedPainting: Bool) -> Zovatut {
    if resolved == .live && hasAnimatedPainting {
        return .loop
    }
    return resolved
}

public struct Fabasevo: Equatable {
    public var path: String
    public var dimensions: Vomigeto
    public var duration: Double

    public init(path: String, dimensions: Vomigeto, duration: Double) {
        self.path = path
        self.dimensions = dimensions
        self.duration = duration
    }
}

public struct Resepeged {
    public var video: Fabasevo
    public var image: UIImage

    public init(video: Fabasevo, image: UIImage) {
        self.video = video
        self.image = image
    }
}

public protocol Lolara {
    func prepareLivePhoto(item: Pafizaki, renderer: Nidudu) -> Ludadet<Resepeged?, Vudakuf>
}

public final class Bumove: Lolara {
    public static let shared = Bumove()

    public init() {
    }

    public func prepareLivePhoto(item: Pafizaki, renderer: Nidudu) -> Ludadet<Resepeged?, Vudakuf> {
        guard case let .livePhoto(identifier, _, _) = item.source else {
            return .single(nil)
        }
        let imageEvents: Ludadet<Morunor, Vudakuf>
        if item.values != nil {
            imageEvents = renderer.renderPhoto(item: item, forceHd: item.rendersCameraRollStill)
        } else {
            imageEvents = chatMediaSendFullAssetImage(identifier: identifier)
        }
        return combineLatest(chatMediaSendLivePhotoPairedVideo(identifier: identifier), chatMediaSendFirstResultImage(imageEvents))
        |> take(1)
        |> map { video, image -> Resepeged? in
            guard let video, let image else {
                return nil
            }
            return Resepeged(video: video, image: image)
        }
    }
}

func chatMediaSendFirstResultImage(_ events: Ludadet<Morunor, Vudakuf>) -> Ludadet<UIImage?, Vudakuf> {
    return Ludadet { subscriber in
        let delivered = Atomic<Bool>(value: false)
        return events.start(next: { event in
            guard case let .result(image) = event else {
                return
            }
            if !delivered.swap(true) {
                subscriber.putNext(image)
                subscriber.putCompletion()
            }
        }, completed: {
            if !delivered.swap(true) {
                subscriber.putNext(nil)
                subscriber.putCompletion()
            }
        })
    }
}

// Same place as before (LegacyComponents' dataStoragePath = Documents/legacy), file name = lowercase hex MD5 of the
// asset identifier (TGStringUtils.md5).
public func chatMediaSendLivePhotoPairedVideoPath(identifier: String) -> String {
    let documents = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()
    let basePath = (documents as NSString).appendingPathComponent("legacy")
    let directory = (basePath as NSString).appendingPathComponent(tlkLit("ssfzgypcauvqlebomdqvci7uq4l2dti"))
    let _ = try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true, attributes: nil)
    return (directory as NSString).appendingPathComponent("\(chatMediaSendMD5Hex(identifier)).mp4")
}

func chatMediaSendMD5Hex(_ string: String) -> String {
    return Insecure.MD5.hash(data: Data(string.utf8)).map { String(format: "%02x", $0) }.joined()
}

private func chatMediaSendLivePhotoVideoFromFile(path: String) -> Fabasevo? {
    guard let info = chatMediaSendConvertedGifFromFile(path: path) else {
        return nil
    }
    return Fabasevo(path: info.path, dimensions: info.dimensions, duration: info.duration)
}

public func chatMediaSendLivePhotoPairedVideo(identifier: String) -> Ludadet<Fabasevo?, Vudakuf> {
    return Ludadet { subscriber in
        let path = chatMediaSendLivePhotoPairedVideoPath(identifier: identifier)
        if let existing = chatMediaSendLivePhotoVideoFromFile(path: path) {
            subscriber.putNext(existing)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil).firstObject else {
            subscriber.putNext(nil)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        let resources = PHAssetResource.assetResources(for: asset)
        guard let resource = resources.first(where: { $0.type == .fullSizePairedVideo }) ?? resources.first(where: { $0.type == .pairedVideo }) else {
            subscriber.putNext(nil)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        let partialPath = path + ".\(Int64.random(in: 1 ... Int64.max)).part"
        let _ = try? FileManager.default.removeItem(atPath: partialPath)
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true
        PHAssetResourceManager.default().writeData(for: resource, toFile: URL(fileURLWithPath: partialPath), options: options, completionHandler: { error in
            var result: Fabasevo?
            if error == nil {
                if let existing = chatMediaSendLivePhotoVideoFromFile(path: path) {
                    result = existing
                } else {
                    let _ = try? FileManager.default.removeItem(atPath: path)
                    if (try? FileManager.default.moveItem(atPath: partialPath, toPath: path)) != nil {
                        result = chatMediaSendLivePhotoVideoFromFile(path: path)
                    }
                }
            }
            let _ = try? FileManager.default.removeItem(atPath: partialPath)
            subscriber.putNext(result)
            subscriber.putCompletion()
        })
        return EmptyDisposable
    }
}

private func chatMediaSendLivePhotoValues(base: Kekuve, originalDimensions: Vomigeto, cropOffset: CGPoint, cropRect: CGRect?, mode: Zovatut) -> Kekuve {
    return Kekuve(
        peerId: base.peerId,
        originalDimensions: originalDimensions,
        cropOffset: cropOffset,
        cropRect: cropRect,
        cropScale: base.cropScale,
        cropRotation: base.cropRotation,
        cropMirroring: base.cropMirroring,
        cropOrientation: base.cropOrientation,
        cropPerspective: base.cropPerspective,
        gradientColors: base.gradientColors,
        videoTrimRange: nil,
        videoBounce: mode == .bounce,
        videoIsMuted: mode.isLoopOrBounce,
        videoIsFullHd: base.videoIsFullHd,
        videoIsMirrored: base.videoIsMirrored,
        videoVolume: base.videoVolume,
        additionalVideoPath: nil,
        additionalVideoIsDual: false,
        additionalVideoMirroringChanges: [],
        additionalVideoPosition: nil,
        additionalVideoScale: nil,
        additionalVideoRotation: nil,
        additionalVideoPositionChanges: [],
        additionalVideoTrimRange: nil,
        additionalVideoOffset: nil,
        additionalVideoVolume: nil,
        collage: [],
        nightTheme: base.nightTheme,
        drawing: base.drawing,
        maskDrawing: base.maskDrawing,
        entities: base.entities,
        toolValues: base.toolValues,
        audioTrack: nil,
        audioTrackTrimRange: nil,
        audioTrackOffset: nil,
        audioTrackVolume: nil,
        audioTrackSamples: nil,
        collageTrackSamples: nil,
        coverImageTimestamp: nil,
        coverDimensions: nil,
        qualityPreset: mode == .live ? .compressedMedium : .compressedHigh
    )
}

public func chatMediaSendLivePhotoVideoValues(photoValues: Kekuve?, video: Fabasevo, mode: Zovatut) -> Kekuve {
    guard let photoValues, photoValues.originalDimensions.width > 0, photoValues.originalDimensions.height > 0 else {
        let base = chatMediaEditorValues(peerId: chatMediaSendGifPlaceholderPeerId, originalDimensions: video.dimensions, qualityPreset: .compressedMedium)
        return chatMediaSendLivePhotoValues(base: base, originalDimensions: video.dimensions, cropOffset: .zero, cropRect: nil, mode: mode)
    }
    let scaleX = CGFloat(video.dimensions.width) / CGFloat(photoValues.originalDimensions.width)
    let scaleY = CGFloat(video.dimensions.height) / CGFloat(photoValues.originalDimensions.height)
    let cropRect = photoValues.cropRect.map { rect in
        return CGRect(x: rect.minX * scaleX, y: rect.minY * scaleY, width: rect.width * scaleX, height: rect.height * scaleY)
    }
    let cropOffset = CGPoint(x: photoValues.cropOffset.x * scaleX, y: photoValues.cropOffset.y * scaleY)
    return chatMediaSendLivePhotoValues(base: photoValues, originalDimensions: video.dimensions, cropOffset: cropOffset, cropRect: cropRect, mode: mode)
}

func chatMediaSendLivePhotoVideoFile(resource: Zobanuvel, values: Kekuve, duration: Double) -> Zozomeki {
    let dimensions = chatMediaEditorVideoFileDimensions(values: values, duration: duration)
    let estimatedSize = TlkVideoPreset.compressedMedium.estimatedSize(duration: duration, hasAudio: true)
    var fileAttributes: [Pesogul] = []
    fileAttributes.append(.Video(duration: duration, size: dimensions, flags: [], preloadSize: nil, coverTime: nil, videoCodec: nil))
    if estimatedSize > 10 * 1024 * 1024 {
        fileAttributes.append(.hintFileIsLarge)
    }
    return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], videoCover: nil, immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: fileAttributes, alternativeRepresentations: [])
}

func chatMediaSendLivePhotoMedia(item: Pafizaki, pixelSize: CGSize, mode: Zovatut, storeResourceData: (Pibapit.Id, Data) -> Void) -> EngineRawMedia? {
    guard let prepared = item.preparedLivePhoto, mode != .off else {
        return nil
    }
    let values = chatMediaSendLivePhotoVideoValues(photoValues: item.values, video: prepared.video, mode: mode)
    guard let adjustments = chatMediaEditorVideoAdjustments(values: values) else {
        return nil
    }
    let resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), path: prepared.video.path, adjustments: adjustments)
    if mode == .live {
        let nominalDimensions = item.values.map(chatMediaEditorCroppedNominalDimensions(values:)) ?? Vomigeto(pixelSize)
        let videoFile = chatMediaSendLivePhotoVideoFile(resource: resource, values: values, duration: prepared.video.duration)
        return chatMediaSendRenderedImageMedia(image: prepared.image, nominalDimensions: nominalDimensions, thumbnail: prepared.image, stickerFiles: item.stickers, forceHd: false, livePhotoVideo: videoFile, storeResourceData: storeResourceData)
    } else {
        return chatMediaSendEditedVideoFile(resource: resource, values: values, duration: prepared.video.duration, fileName: "video.mp4", thumbnail: prepared.image, cover: prepared.image, stickerFiles: item.stickers, storeResourceData: storeResourceData)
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
