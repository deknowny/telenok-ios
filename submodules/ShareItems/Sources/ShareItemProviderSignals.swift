import Foundation
import UIKit
import AVFoundation
import ImageIO
import UniformTypeIdentifiers
import PassKit
import TlkReactive
import Zamusi
import Fugatuz

// What the share extension reads from the host app's NSExtensionItems (was TGItemProviderSignals.m and
// TGShareLocationSignals.m in ShareItems/Impl, ObjC→Swift stage 2, plan 1.6). Each attachment becomes one signal of
// the same [String: Any] dictionary as before (keys and value types as preparedShareItem reads them).
//
// A provider that fails now completes without a value (the MTSignal errored, and preparedShareItems never got a
// completion, so the share hung); the item is skipped instead.

private func loadSignal(_ provider: NSItemProvider, typeIdentifier: String, options: [AnyHashable: Any]? = nil) -> Ludadet<NSSecureCoding, Vudakuf> {
    return Ludadet { subscriber in
        provider.loadItem(forTypeIdentifier: typeIdentifier, options: options, completionHandler: { item, error in
            if error == nil, let item {
                subscriber.putNext(item)
            }
            subscriber.putCompletion()
        })
        return EmptyDisposable
    }
}

private func fileMimeType(pathExtension: String) -> String {
    return Duvekomap.mimeType(forExtension: pathExtension.lowercased()) ?? tlkLit("ctfo5r7n7olmtqqrnpfunpvdxmqpqco6fuv7euy")
}

private func dataItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.data.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        if let data = item as? Data {
            return .single(["data": data])
        } else if let url = item as? URL, let data = try? Data(contentsOf: url, options: .mappedIfSafe) {
            return .single(["data": data])
        } else {
            return .complete()
        }
    }
}

private func fileUrlItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.fileURL.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let url = item as? URL, let data = try? Data(contentsOf: url, options: .mappedIfSafe) else {
            return .complete()
        }
        var fileName = url.lastPathComponent
        if fileName.isEmpty {
            fileName = "file.bin"
        }
        return .single(["data": data, "fileName": fileName, "mimeType": fileMimeType(pathExtension: (fileName as NSString).pathExtension)])
    }
}

/// An image shared by URL is scaled to at most 1280 px and re-encoded as JPEG 0.52; an in-memory image is passed on.
private func imageItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    let maxSide: CGFloat = 1280.0
    let options: [AnyHashable: Any] = [NSItemProviderPreferredImageSizeKey: NSValue(cgSize: CGSize(width: maxSide, height: maxSide))]
    return Ludadet { subscriber in
        provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: options, completionHandler: { item, error in
            if let url = item as? URL {
                guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
                    subscriber.putCompletion()
                    return
                }
                let thumbnailOptions: [CFString: Any] = [
                    kCGImageSourceCreateThumbnailWithTransform: true,
                    kCGImageSourceCreateThumbnailFromImageAlways: true,
                    kCGImageSourceThumbnailMaxPixelSize: maxSide
                ]
                guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
                    subscriber.putCompletion()
                    return
                }
                let encoded = NSMutableData()
                guard let destination = CGImageDestinationCreateWithData(encoded as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil) else {
                    subscriber.putCompletion()
                    return
                }
                CGImageDestinationSetProperties(destination, [kCGImageDestinationLossyCompressionQuality: 0.52] as CFDictionary)
                CGImageDestinationAddImage(destination, image, nil)
                if CGImageDestinationFinalize(destination) {
                    subscriber.putNext([
                        "scaledImageData": encoded as Data,
                        tlkLit("m66uwg3fq2f72xcyyza6gcdvk4xgxyi6jy"): NSValue(cgSize: CGSize(width: image.width, height: image.height))
                    ])
                }
                subscriber.putCompletion()
            } else if error == nil, let item {
                subscriber.putNext(["image": item])
                subscriber.putCompletion()
            } else {
                // Not loadable as an image: the raw data, as the C did.
                provider.loadItem(forTypeIdentifier: UTType.data.identifier, options: nil, completionHandler: { item, error in
                    if error == nil, let data = item as? Data {
                        subscriber.putNext(["data": data])
                    }
                    subscriber.putCompletion()
                })
            }
        })
        return EmptyDisposable
    }
}

private func metadataString(_ items: [AVMetadataItem], key: AVMetadataKey) -> String? {
    return AVMetadataItem.metadataItems(from: items, withKey: key, keySpace: .common).first?.stringValue
}

private func audioItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.audio.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let url = item as? URL else {
            return .complete()
        }
        let asset = AVURLAsset(url: url)
        let metadata = asset.commonMetadata
        let isVoice = metadataString(metadata, key: .commonKeySoftware)?.hasPrefix(tlkLit("htklej6wullazswu6de5i3dwuxnguokk")) ?? false
        var result: [String: Any] = [
            "audio": url,
            "mimeType": fileMimeType(pathExtension: url.pathExtension),
            "duration": NSNumber(value: CMTimeGetSeconds(asset.duration)),
            "isVoice": NSNumber(value: isVoice)
        ]
        if let artist = metadataString(metadata, key: .commonKeyArtist), !artist.isEmpty {
            result["artist"] = artist
        }
        if let title = metadataString(metadata, key: .commonKeyTitle), !title.isEmpty {
            result["title"] = title
        }
        return .single(result)
    }
}

/// A square video whose four corner pixels of the first frame are white is a round video message.
private func detectRoundVideo(_ asset: AVAsset) -> Ludadet<Bool, Vudakuf> {
    return Ludadet { subscriber in
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: .zero)], completionHandler: { _, image, _, _, error in
            if error == nil, let image {
                subscriber.putNext(cornersAreWhite(image))
            } else {
                subscriber.putNext(false)
            }
            subscriber.putCompletion()
        })
        return Zelemefa {
            generator.cancelAllCGImageGeneration()
        }
    }
}

/// Draws the frame into a known RGBA buffer first: the C read the source bytes as RGBA whatever their layout was.
private func cornersAreWhite(_ image: CGImage) -> Bool {
    let width = image.width
    let height = image.height
    if width < 1 || height < 1 {
        return false
    }
    let bytesPerRow = width * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
    let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return false
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return true
    }
    if !drawn {
        return false
    }
    func isWhite(_ x: Int, _ y: Int) -> Bool {
        let offset = y * bytesPerRow + x * 4
        return pixels[offset] > 250 && pixels[offset + 1] > 250 && pixels[offset + 2] > 250
    }
    return isWhite(0, 0) && isWhite(width - 1, 0) && isWhite(0, height - 1) && isWhite(width - 1, height - 1)
}

private func videoItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.movie.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let url = item as? URL else {
            return .complete()
        }
        let asset = AVURLAsset(url: url)
        guard let videoTrack = asset.tracks(withMediaType: .video).first else {
            return .complete()
        }
        let dimensions = CGRect(origin: .zero, size: videoTrack.naturalSize).applying(videoTrack.preferredTransform).size
        let mimeType = fileMimeType(pathExtension: url.pathExtension)
        let isAnimation = metadataString(asset.metadata, key: .commonKeySoftware)?.hasPrefix("Boomerang") ?? false
        let result: [String: Any] = [
            "video": asset,
            "mimeType": mimeType,
            "isAnimation": isAnimation,
            "width": dimensions.width,
            "height": dimensions.height
        ]
        if isAnimation || abs(dimensions.width - dimensions.height) > CGFloat(Float.ulpOfOne) {
            return .single(result)
        }
        return detectRoundVideo(asset)
        |> map { isRoundVideo -> [String: Any] in
            var result = result
            result["isRoundMessage"] = isRoundVideo
            return result
        }
    }
}

private func textItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.text.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        if let text = item as? String {
            return .single(["text": text])
        } else if let text = item as? NSAttributedString {
            return .single(["text": text.string])
        }
        return .complete()
    }
}

private func textUrlItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.url.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let url = item as? URL else {
            return .complete()
        }
        return .single(["url": url])
    }
}

private func vCardItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: UTType.vCard.identifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let data = item as? Data else {
            return .complete()
        }
        return .single(["contact": data])
    }
}

private let passKitTypeIdentifier = tlkLit("bgzrgrltxague4jk3nwmfn6g4i")

private func passKitItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return loadSignal(provider, typeIdentifier: passKitTypeIdentifier)
    |> mapToSignal { item -> Ludadet<[String: Any], Vudakuf> in
        guard let data = item as? Data, let pass = try? PKPass(data: data) else {
            return .complete()
        }
        return .single(["data": data, "fileName": "\(pass.serialNumber).pkpass", "mimeType": tlkLit("xlxzutudzpvl6zn27rr6g35ykucoqud7vnpjucwpdf7ki")])
    }
}

/// A file without a name gets one from the first of its registered types the MIME table knows.
private func namedDataItemSignal(_ provider: NSItemProvider) -> Ludadet<[String: Any], Vudakuf> {
    return dataItemSignal(provider)
    |> map { dict -> [String: Any] in
        if dict["fileName"] != nil {
            return dict
        }
        var updated = dict
        for typeIdentifier in provider.registeredTypeIdentifiers {
            let fileExtension = Duvekomap.extension(forMimeType: typeIdentifier) ?? Duvekomap.extension(forMimeType: "application/" + typeIdentifier)
            if let fileExtension {
                updated["fileName"] = "file." + fileExtension
                updated["mimeType"] = Duvekomap.mimeType(forExtension: fileExtension)
            }
        }
        return updated
    }
}

/// One signal per shareable attachment of the extension's input items, in the order and with the type priority of
/// the C: a web URL alone replaces everything before it in its item.
public func shareItemSignals(forInputItems inputItems: [Any]) -> [Ludadet<[String: Any], Vudakuf>] {
    var providers: [NSItemProvider] = []
    for case let item as NSExtensionItem in inputItems {
        for provider in item.attachments ?? [] {
            if provider.hasItemConformingToTypeIdentifier(UTType.movie.identifier)
                || provider.hasItemConformingToTypeIdentifier(UTType.audio.identifier)
                || provider.hasItemConformingToTypeIdentifier(UTType.image.identifier)
                || provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                providers.append(provider)
            } else if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                providers.removeAll()
                providers.append(provider)
                break
            } else if provider.hasItemConformingToTypeIdentifier(UTType.vCard.identifier)
                || provider.hasItemConformingToTypeIdentifier(UTType.text.identifier)
                || provider.hasItemConformingToTypeIdentifier(UTType.data.identifier)
                || provider.hasItemConformingToTypeIdentifier(passKitTypeIdentifier) {
                providers.append(provider)
            }
        }
    }

    var signals: [Ludadet<[String: Any], Vudakuf>] = []
    for provider in providers {
        if provider.hasItemConformingToTypeIdentifier(UTType.audio.identifier) {
            signals.append(audioItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
            signals.append(videoItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.gif.identifier) {
            signals.append(dataItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
            signals.append(imageItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            signals.append(fileUrlItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.vCard.identifier) {
            signals.append(vCardItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.text.identifier) {
            signals.append(textItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
            signals.append(textUrlItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(UTType.data.identifier) {
            signals.append(namedDataItemSignal(provider))
        } else if provider.hasItemConformingToTypeIdentifier(passKitTypeIdentifier) {
            signals.append(passKitItemSignal(provider))
        }
    }
    return signals
}

/// The 100-bar, 5-bit waveform of a shared audio file: 16-bit mono PCM peaks of every 100 samples, folded into 100
/// bars, clamped to 1.8 × the mean bar (at least 2500), packed by AudioWaveform. Nil when the file is not readable
/// audio or is silent.
func shareAudioWaveform(_ url: URL) -> Data? {
    let asset = AVURLAsset(url: url)
    guard let reader = try? AVAssetReader(asset: asset) else {
        return nil
    }
    let outputSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatLinearPCM,
        AVSampleRateKey: 44100.0,
        AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsNonInterleaved: false,
        AVLinearPCMIsFloatKey: false,
        AVLinearPCMIsBigEndianKey: false
    ]
    let output = AVAssetReaderAudioMixOutput(audioTracks: asset.tracks(withMediaType: .audio), audioSettings: outputSettings)
    if !reader.canAdd(output) {
        return nil
    }
    reader.add(output)
    if !reader.startReading() {
        return nil
    }

    var peaks: [Int16] = []
    var peak: Int16 = 0
    var peakCount = 0
    while reader.status == .reading, let sampleBuffer = output.copyNextSampleBuffer() {
        guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else {
            continue
        }
        let length = CMBlockBufferGetDataLength(blockBuffer)
        var bytes = [UInt8](repeating: 0, count: length)
        if CMBlockBufferCopyDataBytes(blockBuffer, atOffset: 0, dataLength: length, destination: &bytes) != kCMBlockBufferNoErr {
            continue
        }
        bytes.withUnsafeBytes { raw in
            for sample in raw.bindMemory(to: Int16.self) {
                let magnitude = sample == Int16.min ? Int16.max : abs(sample)
                if peak < magnitude {
                    peak = magnitude
                }
                peakCount += 1
                if peakCount >= 100 {
                    peaks.append(peak)
                    peak = 0
                    peakCount = 0
                }
            }
        }
    }
    return shareWaveformBitstream(peaks: peaks)
}

/// The folding and clamping of shareAudioWaveform, split out from the reading. The C clamped by reading its unscaled
/// peaks past their end; this clamps the 100 bars, which is what it meant.
func shareWaveformBitstream(peaks: [Int16]) -> Data? {
    var bars = [Int16](repeating: 0, count: 100)
    let count = peaks.count
    for i in 0 ..< count {
        let index = i * 100 / count
        if bars[index] < peaks[i] {
            bars[index] = peaks[i]
        }
    }
    var maxBar: Int16 = 0
    var sum: Int64 = 0
    for bar in bars {
        maxBar = max(maxBar, bar)
        sum += Int64(bar)
    }
    if maxBar == 0 {
        return nil
    }
    let clamp = max(Int16(2500), Int16(clamping: Int64(Float(sum) * 1.8 / 100.0)))
    for i in 0 ..< bars.count where bars[i] > clamp {
        bars[i] = clamp
    }
    let samples = bars.withUnsafeBytes { Data($0) }
    return AudioWaveform(samples: samples, peak: Int32(maxBar)).makeBitstream()
}

// MARK: - Locations

/// A place parsed from a shared Apple Maps link.
struct ShareLocationResult {
    let latitude: Double
    let longitude: Double
    let title: String?
    let address: String?
    let provider: String?
    let venueId: String?
    let venueType: String?
}

/// Only Apple Maps links: the Foursquare v2 venue lookup (with stock's API keys) is a retired API and the Google
/// shortener branch was never called.
func isShareLocationURL(_ url: URL) -> Bool {
    return url.host == "maps.apple.com" && url.path == "/maps"
}

func shareLocation(_ url: URL) -> ShareLocationResult? {
    guard isShareLocationURL(url), let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
        return nil
    }
    var latLon: String?
    var name: String?
    var address: String?
    var venueId: String?
    for item in components.queryItems ?? [] {
        switch item.name {
        case "ll":
            latLon = item.value
        case "q":
            if item.value != latLon {
                name = item.value
            }
        case "address":
            address = item.value
        case "auid":
            venueId = item.value
        default:
            break
        }
    }
    guard let latLon else {
        return nil
    }
    let coordinates = latLon.components(separatedBy: ",")
    guard coordinates.count == 2 else {
        return nil
    }
    // The C parsed with floatValue (single precision), kept so a shared pin lands where it did.
    let latitude = Double((coordinates[0] as NSString).floatValue)
    let longitude = Double((coordinates[1] as NSString).floatValue)
    return ShareLocationResult(latitude: latitude, longitude: longitude, title: name, address: address, provider: "apple", venueId: venueId, venueType: "")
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
