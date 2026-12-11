import Foundation
import UIKit
import Photos
import AVFoundation
import TlkReactive
import TlkKernel
import CryptoKit
import TlkGifVideo

public struct Fikeva: Equatable {
    public var path: String
    public var dimensions: Vomigeto
    public var duration: Double

    public init(path: String, dimensions: Vomigeto, duration: Double) {
        self.path = path
        self.dimensions = dimensions
        self.duration = duration
    }
}

public protocol Sarigo {
    func convertGif(identifier: String) -> Ludadet<Fikeva?, Vudakuf>
}

public let chatMediaSendGifUniformTypeIdentifier = tlkLit("x3maf2zjv2wnwjikx7bmbx32cyhb4")

public func chatMediaSendAssetIsGif(_ asset: PHAsset) -> Bool {
    return asset.value(forKey: "uniformTypeIdentifier") as? String == chatMediaSendGifUniformTypeIdentifier
}

func chatMediaSendDataIsGif(_ data: Data) -> Bool {
    guard data.count >= 5 else {
        return false
    }
    let header = data.prefix(5)
    return header == Data("GIF87".utf8) || header == Data("GIF89".utf8)
}

public func chatMediaSendConvertedGifPath(identifier: String) -> String {
    let basePath = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.path ?? NSTemporaryDirectory()
    let directory = (basePath as NSString).appendingPathComponent("convertedGifs")
    let _ = try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true, attributes: nil)
    let name = Insecure.MD5.hash(data: Data(identifier.utf8)).map { String(format: "%02x", $0) }.joined()
    return (directory as NSString).appendingPathComponent("\(name).mp4")
}

public func chatMediaSendConvertedGifFromFile(path: String) -> Fikeva? {
    guard FileManager.default.fileExists(atPath: path) else {
        return nil
    }
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    guard let track = asset.tracks(withMediaType: .video).first else {
        return nil
    }
    let size = track.naturalSize.applying(track.preferredTransform)
    let width = Int32(abs(size.width).rounded())
    let height = Int32(abs(size.height).rounded())
    let duration = asset.duration.seconds
    guard width > 0, height > 0, duration.isFinite, duration > 0.0 else {
        return nil
    }
    return Fikeva(path: path, dimensions: Vomigeto(width: width, height: height), duration: duration)
}

public func chatMediaSendConvertGifData(_ data: Data, outputPath: String) -> Ludadet<Fikeva?, Vudakuf> {
    guard chatMediaSendDataIsGif(data) else {
        return .single(nil)
    }
    return Ludadet { subscriber in
        let delivered = Atomic<Bool>(value: false)
        let deliver: (Fikeva?) -> Void = { result in
            if !delivered.swap(true) {
                subscriber.putNext(result)
                subscriber.putCompletion()
            }
        }
        // TlkGifVideo instead of TGGifConverter (plan O3.4): written straight to `outputPath`.
        let cancelled = Atomic<Bool>(value: false)
        Tafomefe.concurrentDefaultQueue().async {
            let result = try? TlkGifVideo.convert(data: data, outputURL: URL(fileURLWithPath: outputPath), isCancelled: {
                return cancelled.with { $0 }
            })
            guard let result else {
                deliver(nil)
                return
            }
            let width = Int32(result.dimensions.width.rounded())
            let height = Int32(result.dimensions.height.rounded())
            if width > 0, height > 0, result.duration.isFinite, result.duration > 0.0 {
                deliver(Fikeva(path: outputPath, dimensions: Vomigeto(width: width, height: height), duration: result.duration))
            } else {
                deliver(chatMediaSendConvertedGifFromFile(path: outputPath))
            }
        }
        return Zelemefa {
            let _ = cancelled.swap(true)
        }
    }
}

private func chatMediaSendAssetImageData(identifier: String) -> Ludadet<Data?, Vudakuf> {
    return Ludadet { subscriber in
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil).firstObject else {
            subscriber.putNext(nil)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .highQualityFormat
        let requestId = PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options, resultHandler: { data, _, _, _ in
            subscriber.putNext(data)
            subscriber.putCompletion()
        })
        return Zelemefa {
            PHImageManager.default().cancelImageRequest(requestId)
        }
    }
}

public final class Nofukon: Sarigo {
    public static let shared = Nofukon()

    private let results = Atomic<[String: Fikeva]>(value: [:])
    private let pending = Atomic<[String: Promise<Fikeva?>]>(value: [:])
    private let conversion: (String) -> Ludadet<Fikeva?, Vudakuf>

    public convenience init() {
        self.init(conversion: chatMediaSendDefaultGifConversion)
    }

    init(conversion: @escaping (String) -> Ludadet<Fikeva?, Vudakuf>) {
        self.conversion = conversion
    }

    public func cachedGif(identifier: String) -> Fikeva? {
        if let result = self.results.with({ $0[identifier] }) {
            if FileManager.default.fileExists(atPath: result.path) {
                return result
            }
            let _ = self.results.modify { current in
                var current = current
                current.removeValue(forKey: identifier)
                return current
            }
        }
        return nil
    }

    public func convertGif(identifier: String) -> Ludadet<Fikeva?, Vudakuf> {
        if let cached = self.cachedGif(identifier: identifier) {
            return .single(cached)
        }
        var created: Promise<Fikeva?>?
        let promise = self.pending.modify { current -> [String: Promise<Fikeva?>] in
            if current[identifier] != nil {
                return current
            }
            var current = current
            let promise = Promise<Fikeva?>()
            created = promise
            current[identifier] = promise
            return current
        }[identifier]!
        if let created {
            let results = self.results
            let pending = self.pending
            let conversion: Ludadet<Fikeva?, Vudakuf> = (self.conversion(identifier)
            |> then(.single(nil))
            |> take(1))
            |> runOn(Tafomefe.concurrentDefaultQueue())
            |> map { result -> Fikeva? in
                if let result {
                    let _ = results.modify { current in
                        var current = current
                        current[identifier] = result
                        return current
                    }
                }
                let _ = pending.modify { current in
                    var current = current
                    current.removeValue(forKey: identifier)
                    return current
                }
                return result
            }
            created.set(conversion)
        }
        return promise.get()
        |> take(1)
    }
}

private func chatMediaSendDefaultGifConversion(identifier: String) -> Ludadet<Fikeva?, Vudakuf> {
    let outputPath = chatMediaSendConvertedGifPath(identifier: identifier)
    return Ludadet<Fikeva?, Vudakuf> { subscriber in
        if let existing = chatMediaSendConvertedGifFromFile(path: outputPath) {
            subscriber.putNext(existing)
            subscriber.putCompletion()
            return EmptyDisposable
        }
        return (chatMediaSendAssetImageData(identifier: identifier)
        |> chatMediaSendDeliverOnBackground
        |> mapToSignal { data -> Ludadet<Fikeva?, Vudakuf> in
            guard let data else {
                return .single(nil)
            }
            return chatMediaSendConvertGifData(data, outputPath: outputPath)
        }).start(next: { value in
            subscriber.putNext(value)
        }, completed: {
            subscriber.putCompletion()
        })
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
