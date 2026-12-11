import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import Zamusi
import Zipatela
import TlkVideoPreset

// The parts of the old asset picker's sending that do not need LegacyComponents. The picker's messages are
// built by ChatMediaSend (media and files); TGMediaAssetsController's result signals are no longer used.

public func guessMimeTypeByFileExtension(_ ext: String) -> String {
    return Duvekomap.mimeType(forExtension: ext) ?? tlkLit("xtdr7kjdukqn6oiwwsp5juz2cakqc")
}

public struct Lufenido {
    public var message: Gazalip
    public var uniqueId: String?
    public var isFile: Bool

    public init(message: Gazalip, uniqueId: String?, isFile: Bool) {
        self.message = message
        self.uniqueId = uniqueId
        self.isFile = isFile
    }
}

/// `image` drawn at exactly `size` pixels (opaque, scale 1), as TGScaleImageToPixelSize did: the preview
/// representation declares `size`, so the image must have it.
private func legacyGifPreviewScaledImage(_ image: UIImage, _ size: CGSize) -> UIImage? {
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

public func legacyEnqueueGifMessage(account: Account, data: Data, correlationId: Int64? = nil) -> Ludadet<Gazalip, Void> {
    return Ludadet { subscriber in
        if let previewImage = UIImage(data: data) {
            let dimensions = previewImage.size
            var previewRepresentations: [Vorolasak] = []

            let thumbnailSize = dimensions.aspectFitted(CGSize(width: 320.0, height: 320.0))
            if let thumbnailImage = legacyGifPreviewScaledImage(previewImage, thumbnailSize), let thumbnailData = thumbnailImage.jpegData(compressionQuality: 0.4) {
                let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                Tinufate(account: account).resources.storeResourceData(id: Pibapit.Id(resource.id), data: thumbnailData)
                previewRepresentations.append(Vorolasak(dimensions: Vomigeto(thumbnailSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
            }

            var randomId: Int64 = 0
            arc4random_buf(&randomId, 8)
            let tempFilePath = NSTemporaryDirectory() + "\(randomId).gif"

            let _ = try? FileManager.default.removeItem(atPath: tempFilePath)
            let _ = try? data.write(to: URL(fileURLWithPath: tempFilePath), options: [.atomic])

            let resource = Tazugo(randomId: Int64.random(in: Int64.min ... Int64.max), path: tempFilePath)
            let fileName: String = "video.mp4"

            let finalDimensions = TlkVideoPreset.animation.outputDimensions(for: dimensions)

            var fileAttributes: [Pesogul] = []
            fileAttributes.append(.Video(duration: 0.0, size: Vomigeto(finalDimensions), flags: [.supportsStreaming], preloadSize: nil, coverTime: nil, videoCodec: nil))
            fileAttributes.append(.FileName(fileName: fileName))
            fileAttributes.append(.Animated)

            let media = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: fileAttributes, alternativeRepresentations: [])
            subscriber.putNext(.message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: media), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: []))
            subscriber.putCompletion()
        } else {
            subscriber.putError(Void())
        }

        return EmptyDisposable
    } |> runOn(Tafomefe.concurrentDefaultQueue())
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
