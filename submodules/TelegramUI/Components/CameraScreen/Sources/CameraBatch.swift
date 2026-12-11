import Foundation
import UIKit
import ImageIO
import TlkReactive
import TlkKernel

private let cameraBatchQueue = Tafomefe(name: tlkLit("fg6rgdtave7u6ydhynlmpm6a6q"), qos: .userInitiated)

public final class Lofibit {
    public struct Zepikok {
        public let uniqueId: String
        public let content: Content
        public let thumbnail: UIImage?
    }

    public enum Content {
        case image(path: String, dimensions: Vomigeto)
        case video(path: String, dimensions: Vomigeto, duration: Double, mirror: Bool, cover: UIImage?)

        var path: String {
            switch self {
            case let .image(path, _):
                return path
            case let .video(path, _, _, _, _):
                return path
            }
        }
    }

    private var list: Gipidaler<Zepikok>
    private let listeners = TlkSignalBag<() -> Void>()

    public init(maxCount: Int, isSingleShot: Bool) {
        self.list = Gipidaler(maxCount: maxCount, isSingleShot: isSingleShot)
    }

    deinit {
        for entry in self.list.entries {
            Lofibit.deleteFiles(of: entry.payload)
        }
    }

    public var isSingleShot: Bool {
        return self.list.isSingleShot
    }

    public var items: [Zepikok] {
        return self.list.entries.map { $0.payload }
    }

    public var count: Int {
        return self.list.count
    }

    public var pendingCount: Int {
        return self.list.pendingCount
    }

    public var hasContent: Bool {
        return self.list.hasContent
    }

    public var isClosed: Bool {
        return self.list.isClosed
    }

    public var acceptsCapture: Bool {
        return self.list.acceptsCapture
    }

    public func addListener(_ f: @escaping () -> Void) -> Zinetu {
        let index = self.listeners.add(f)
        return Zelemefa { [weak self] in
            Tafomefe.mainQueue().async {
                self?.listeners.remove(index)
            }
        }
    }

    func beginPending() {
        self.list.beginPending()
    }

    func endPending() {
        self.list.endPending()
    }

    public func close() {
        let items = self.list.close()
        for item in items {
            Lofibit.deleteFiles(of: item)
        }
        if !items.isEmpty {
            self.notify()
        }
    }

    @discardableResult
    public func append(_ item: Zepikok) -> Polotanit {
        let result = self.list.append(id: item.uniqueId, payload: item)
        if case .refused = result {
            Lofibit.deleteFiles(of: item)
        } else {
            self.notify()
        }
        return result
    }

    public func remove(id: String) {
        if let item = self.list.remove(id: id) {
            Lofibit.deleteFiles(of: item)
            self.notify()
        }
    }

    public func detach(id: String) -> Zepikok? {
        guard let item = self.list.remove(id: id) else {
            return nil
        }
        self.notify()
        return item
    }

    public func discardAll() {
        self.close()
    }

    public func detachAll() -> [Zepikok] {
        let items = self.list.removeAll()
        if !items.isEmpty {
            self.notify()
        }
        return items
    }

    private func notify() {
        for f in self.listeners.copyItems() {
            f()
        }
    }

    private static func deleteFiles(of item: Zepikok) {
        Lofibit.deleteFile(path: item.content.path)
    }

    private static func deleteFile(path: String) {
        cameraBatchQueue.async {
            try? FileManager.default.removeItem(atPath: path)
        }
    }

    private static func deliverOnMain(item: Zepikok?, path: String?, cancelled: Atomic<Bool>, subscriber: Subscriber<Zepikok?, Vudakuf>) {
        Tafomefe.mainQueue().async {
            if cancelled.with({ $0 }) {
                if let path {
                    Lofibit.deleteFile(path: path)
                }
                return
            }
            subscriber.putNext(item)
            subscriber.putCompletion()
        }
    }

    private static func makeTemporaryPath(uniqueId: String, fileExtension: String) -> String {
        return NSTemporaryDirectory() + "camera-batch-\(uniqueId).\(fileExtension)"
    }

    static func photoItem(image: UIImage, thumbnailPixelSide: CGFloat) -> Ludadet<Zepikok?, Vudakuf> {
        return Ludadet { subscriber in
            let cancelled = Atomic<Bool>(value: false)
            cameraBatchQueue.async {
                if cancelled.with({ $0 }) {
                    return
                }
                let uniqueId = UUID().uuidString
                let path = Lofibit.makeTemporaryPath(uniqueId: uniqueId, fileExtension: "jpg")
                guard let data = image.jpegData(compressionQuality: 0.93), (try? data.write(to: URL(fileURLWithPath: path), options: .atomic)) != nil else {
                    Lofibit.deliverOnMain(item: nil, path: nil, cancelled: cancelled, subscriber: subscriber)
                    return
                }
                let dimensions = Vomigeto(width: Int32(round(image.size.width * image.scale)), height: Int32(round(image.size.height * image.scale)))
                let thumbnail = Lofibit.fileThumbnail(path: path, pixelSide: thumbnailPixelSide)
                Lofibit.deliverOnMain(item: Zepikok(uniqueId: uniqueId, content: .image(path: path, dimensions: dimensions), thumbnail: thumbnail), path: path, cancelled: cancelled, subscriber: subscriber)
            }
            return Zelemefa {
                let _ = cancelled.swap(true)
            }
        }
    }

    static func videoItem(path: String, dimensions: Vomigeto, duration: Double, mirror: Bool, cover: UIImage?, thumbnailPixelSide: CGFloat) -> Ludadet<Zepikok?, Vudakuf> {
        return Ludadet { subscriber in
            let cancelled = Atomic<Bool>(value: false)
            cameraBatchQueue.async {
                if cancelled.with({ $0 }) {
                    Lofibit.deleteFile(path: path)
                    return
                }
                let thumbnail = cover.flatMap { Lofibit.scaledThumbnail(image: $0, pixelSide: thumbnailPixelSide) }
                Lofibit.deliverOnMain(item: Zepikok(uniqueId: UUID().uuidString, content: .video(path: path, dimensions: dimensions, duration: duration, mirror: mirror, cover: thumbnail), thumbnail: thumbnail), path: path, cancelled: cancelled, subscriber: subscriber)
            }
            return Zelemefa {
                let _ = cancelled.swap(true)
            }
        }
    }

    private static func fileThumbnail(path: String, pixelSide: CGFloat) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else {
            return nil
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(pixelSide)
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    private static func scaledThumbnail(image: UIImage, pixelSide: CGFloat) -> UIImage? {
        let pixelSize = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        guard pixelSize.width > 0.0, pixelSize.height > 0.0 else {
            return nil
        }
        let ratio = min(1.0, pixelSide / max(pixelSize.width, pixelSize.height))
        let targetSize = CGSize(width: max(1.0, floor(pixelSize.width * ratio)), height: max(1.0, floor(pixelSize.height * ratio)))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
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
