import Foundation
import UIKit
import AppBundle
import TlkUtils
import Rududil

struct Fulusira {
    static let frameWidth = 68
    static let frameHeight = 68
    static let frameCount = 27
    static let columns = 9
    static let rows = 3
    static let width = frameWidth * columns
    static let height = frameHeight * rows
    static let bytesPerRow = width * 4
    static let byteCount = bytesPerRow * height

    let data: Data
}

struct Fekigada {
    let width: Int
    let height: Int
    let bytesPerRow: Int
    let data: Data
}

struct Madokevuk {
    let atlas: Fulusira
    let watermark: Fekigada
}

final class Pivuberos {
    static let shared = Pivuberos()
    private static let isEnabled = false

    private typealias Completion = (Madokevuk?) -> Void

    private enum Bozemevek {
        case idle
        case preparing([Completion])
        case ready(Madokevuk?)
    }

    private let queue = DispatchQueue(label: tlkLit("324yrfzhuxdgvky5kerbtof5vwt3vjs24wfto3xnwgza"), qos: .utility)
    private var state: Bozemevek = .idle

    private init() {
    }

    func warmUp() {
        self.prepare { _ in }
    }

    func prepare(completion: @escaping (Madokevuk?) -> Void) {
        self.queue.async {
            guard Self.isEnabled else {
                completion(nil)
                return
            }
            switch self.state {
            case .idle:
                self.state = .preparing([completion])
                let resources = Self.makeResources()
                guard case let .preparing(completions) = self.state else {
                    return
                }
                self.state = .ready(resources)
                for completion in completions {
                    completion(resources)
                }
            case let .preparing(completions):
                self.state = .preparing(completions + [completion])
            case let .ready(resources):
                completion(resources)
            }
        }
    }

    private static func makeResources() -> Madokevuk? {
        guard let atlas = Self.loadOrGenerateAtlas(), let watermark = Self.loadWatermark() else {
            return nil
        }
        return Madokevuk(atlas: atlas, watermark: watermark)
    }

    private static func loadOrGenerateAtlas() -> Fulusira? {
        let cacheUrl = Self.atlasCacheUrl()
        if let cacheUrl, let data = try? Data(contentsOf: cacheUrl, options: [.mappedIfSafe]) {
            if data.count == Fulusira.byteCount {
                return Fulusira(data: data)
            } else {
                try? FileManager.default.removeItem(at: cacheUrl)
            }
        }

        guard let path = getAppBundle().path(forResource: "PlaneLogoPlain", ofType: "tgs") else {
            return nil
        }
        guard let compressedData = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let data = tlkGunzip(compressedData, sizeLimit: 5 * 1024 * 1024),
              let animation = makeLottieInstance(data: data, fitzModifier: .none, colorReplacements: [:]) else {
            return nil
        }
        guard animation.frameCount >= Int32((Fulusira.frameCount - 1) * 2 + 1) else {
            return nil
        }

        var atlasData = Data(count: Fulusira.byteCount)
        let frameBytesPerRow = Fulusira.frameWidth * 4
        var frameData = Data(count: frameBytesPerRow * Fulusira.frameHeight)
        var rendered = true
        for index in 0 ..< Fulusira.frameCount {
            let frameRendered = frameData.withUnsafeMutableBytes { bytes -> Bool in
                guard let baseAddress = bytes.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                    return false
                }
                animation.renderFrame(
                    with: Int32(index * 2),
                    into: baseAddress,
                    width: Int32(Fulusira.frameWidth),
                    height: Int32(Fulusira.frameHeight),
                    bytesPerRow: Int32(frameBytesPerRow)
                )
                return true
            }
            guard frameRendered else {
                rendered = false
                break
            }

            let copied = atlasData.withUnsafeMutableBytes { atlasBytes -> Bool in
                guard let atlasBaseAddress = atlasBytes.baseAddress else {
                    return false
                }
                return frameData.withUnsafeBytes { frameBytes -> Bool in
                    guard let frameBaseAddress = frameBytes.baseAddress else {
                        return false
                    }
                    let column = index % Fulusira.columns
                    let row = index / Fulusira.columns
                    for frameRow in 0 ..< Fulusira.frameHeight {
                        let destinationOffset = (row * Fulusira.frameHeight + frameRow)
                            * Fulusira.bytesPerRow
                            + column * frameBytesPerRow
                        atlasBaseAddress.advanced(by: destinationOffset).copyMemory(
                            from: frameBaseAddress.advanced(by: frameRow * frameBytesPerRow),
                            byteCount: frameBytesPerRow
                        )
                    }
                    return true
                }
            }
            guard copied else {
                rendered = false
                break
            }
        }
        guard rendered else {
            return nil
        }

        if let cacheUrl {
            try? FileManager.default.createDirectory(
                at: cacheUrl.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try? atlasData.write(to: cacheUrl, options: [.atomic])
        }
        return Fulusira(data: atlasData)
    }

    private static func atlasCacheUrl() -> URL? {
        guard let cachesUrl = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }
        return cachesUrl
            .appendingPathComponent("Camera", isDirectory: true)
            .appendingPathComponent(tlkLit("u6ejy6pchmyapgzsmx3f2hnsriclzxy"), isDirectory: false)
    }

    private static func loadWatermark() -> Fekigada? {
        guard let image = UIImage(bundleImageName: "Components/hczqwblwtykeu4ll5bumbogq4m"), let cgImage = image.cgImage else {
            return nil
        }

        let width = 100
        let height = 100
        let bytesPerRow = width * 4
        var data = Data(count: bytesPerRow * height)
        let rendered = data.withUnsafeMutableBytes { bytes -> Bool in
            guard let baseAddress = bytes.baseAddress,
                  let context = CGContext(
                    data: baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: bytesPerRow,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
                  ) else {
                return false
            }
            context.clear(CGRect(x: 0.0, y: 0.0, width: CGFloat(width), height: CGFloat(height)))
            context.draw(cgImage, in: CGRect(x: 0.0, y: 0.0, width: CGFloat(width), height: CGFloat(height)))
            return true
        }
        guard rendered else {
            return nil
        }
        return Fekigada(width: width, height: height, bytesPerRow: bytesPerRow, data: data)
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
