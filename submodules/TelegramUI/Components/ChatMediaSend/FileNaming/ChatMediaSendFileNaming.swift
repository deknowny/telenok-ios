import Foundation
import UniformTypeIdentifiers

// Names, MIME types and thresholds for sending picked media as files — Foundation only, so the rules are
// host-tested (ChatMediaSendFileNamingTests) against telenok-main 591d0d8f40: TGMediaAssetsController.m (file
// intent, pasted "IMG%03ld.jpg", grouped counter reset at 10), TGMediaAssetModernImageSignals.m (FullSizeRender →
// IMG_…, ".heic" → ".JPG"), TGFileUtils.m (TGMimeTypeForFileUTI), LegacyMediaPickers.swift (10 MB
// hintFileIsLarge, "video.mp4").

/// TGMimeTypeForFileUTI: the type's preferred MIME type, "application/octet-stream" when unknown.
public func chatMediaSendFileMimeType(uti: String?) -> String {
    if let uti, let mimeType = UTType(uti)?.preferredMIMEType {
        return mimeType
    }
    return tlkLit("ctfo5r7n7olmtqqrnpfunpvdxmqpqco6fuv7euy")
}

/// The first ".heic" (any case) becomes ".JPG", as the stock did for converted and iCloud photos.
public func chatMediaSendJpegFileName(_ fileName: String) -> String {
    guard let range = fileName.lowercased().range(of: ".heic") else {
        return fileName
    }
    let lower = fileName.lowercased()
    let start = lower.distance(from: lower.startIndex, to: range.lowerBound)
    let length = lower.distance(from: range.lowerBound, to: range.upperBound)
    let nsRange = NSRange(location: start, length: length)
    return (fileName as NSString).replacingCharacters(in: nsRange, with: ".JPG")
}

/// The sent photo file's name from the image data's file URL: an edited photo's "FullSizeRender.<ext>" takes the
/// "IMG_…" path component instead (else the asset's own name); no URL — the asset's own name.
public func chatMediaSendPhotoFileName(dataFileURL: URL?, assetFileName: String?) -> String? {
    guard let dataFileURL else {
        return assetFileName
    }
    let components = dataFileURL.absoluteString.components(separatedBy: "/")
    guard let fileName = components.last else {
        return assetFileName
    }
    let fileExtension = (fileName as NSString).pathExtension
    if fileName == "FullSizeRender.\(fileExtension)" {
        for component in components where component.hasPrefix("IMG_") {
            return "\(component).\(fileExtension)"
        }
        return assetFileName
    }
    return fileName
}

/// A pasted image sent as a file: "IMG000.jpg", "IMG001.jpg", … by its place among the sent items.
public func chatMediaSendPastedImageFileName(index: Int) -> String {
    return String(format: "IMG%03ld.jpg", index)
}

/// A library video sent as a file keeps its own name (last path component), else "video.mp4".
public func chatMediaSendVideoFileName(assetFileName: String?) -> String {
    if let assetFileName, !assetFileName.isEmpty {
        return (assetFileName as NSString).lastPathComponent
    }
    return "video.mp4"
}

/// Files above 10 MB carry `.hintFileIsLarge`.
public func chatMediaSendFileIsLarge(size: Int64) -> Bool {
    return size > 10 * 1024 * 1024
}

/// The stock's pasted-image counter: one per item, back to 0 every 10 items when grouped.
public func chatMediaSendPastedFileIndices(count: Int, grouped: Bool) -> [Int] {
    var result: [Int] = []
    var i = 0
    for _ in 0 ..< count {
        result.append(i)
        i += 1
        if grouped && i == 10 {
            i = 0
        }
    }
    return result
}

/// What an item picked in "send as file" mode becomes — the stock's rule (telenok-main 4586e98de3,
/// LegacyComponents/Sources/TGMediaAssetsController.m resultSignals/pasteboardResultSignals and
/// LegacyMediaPickerUI/Sources/LegacyMediaPickers.swift): a GIF asset ignores the intent and goes as an MP4
/// animation ("cameraVideo", Animation preset, no "document" key), a pasted video goes as a video ("cameraVideo"
/// whatever the intent); a library video is a passthrough document, everything else a file.
public enum ChatMediaSendFileModeKind: Equatable {
    case file
    case libraryVideoFile
    case animation
    case video
}

public func chatMediaSendFileModeKind(isGifAsset: Bool, isLibraryVideo: Bool, isPastedVideo: Bool) -> ChatMediaSendFileModeKind {
    if isGifAsset {
        return .animation
    }
    if isPastedVideo {
        return .video
    }
    if isLibraryVideo {
        return .libraryVideoFile
    }
    return .file
}

/// Which of the picker's edits a file-mode item carries, as the stock's dictionaries did: the GIF branch sets
/// timer, price and spoiler but never "groupedId"; the pasted video sets timer and spoiler, "groupedId" only
/// without a timer; a library video document keeps spoiler and price; a plain file none of them.
public struct ChatMediaSendFileModeAttributes: Equatable {
    public var isFile: Bool
    public var timer: Bool
    public var spoiler: Bool
    public var price: Bool
    public var grouping: Bool

    public init(isFile: Bool, timer: Bool, spoiler: Bool, price: Bool, grouping: Bool) {
        self.isFile = isFile
        self.timer = timer
        self.spoiler = spoiler
        self.price = price
        self.grouping = grouping
    }
}

public func chatMediaSendFileModeAttributes(_ kind: ChatMediaSendFileModeKind, hasTimer: Bool) -> ChatMediaSendFileModeAttributes {
    switch kind {
    case .file:
        return ChatMediaSendFileModeAttributes(isFile: true, timer: false, spoiler: false, price: false, grouping: true)
    case .libraryVideoFile:
        return ChatMediaSendFileModeAttributes(isFile: true, timer: false, spoiler: true, price: true, grouping: true)
    case .animation:
        return ChatMediaSendFileModeAttributes(isFile: false, timer: true, spoiler: true, price: true, grouping: false)
    case .video:
        return ChatMediaSendFileModeAttributes(isFile: false, timer: true, spoiler: true, price: true, grouping: !hasTimer)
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
