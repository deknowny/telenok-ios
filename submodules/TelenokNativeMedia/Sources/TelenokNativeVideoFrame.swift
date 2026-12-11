import Foundation
import AVFoundation
import CoreGraphics

// t-telenok-ios-media-no-ffmpeg, stage 1: the first frame of a fully downloaded MP4/MOV comes from AVFoundation
// instead of ffmpeg. Everything else (a partial download, WebM/MKV/other containers, a file AVFoundation refuses)
// keeps the ffmpeg path, so no format is lost.

/// Container family judged by the first bytes of a file.
public enum TelenokVideoContainer: Equatable {
    /// ISO base media file format (MP4, MOV, M4V, 3GP): box size, then a known top-level box type at offset 4.
    case isoBaseMedia
    /// Anything else (Matroska/WebM, AVI, FLV, too short to tell).
    case other

    static let isoTopLevelBoxTypes: Set<String> = ["ftyp", "moov", "mdat", "free", "skip", "wide", "pnot"]

    public init(header: Data) {
        guard header.count >= 8 else {
            self = .other
            return
        }
        let start = header.startIndex
        let typeBytes = header[(start + 4) ..< (start + 8)]
        if let type = String(bytes: typeBytes, encoding: .ascii), TelenokVideoContainer.isoTopLevelBoxTypes.contains(type) {
            self = .isoBaseMedia
        } else {
            self = .other
        }
    }
}

/// Which decoder takes the first frame of a video.
public enum TelenokVideoFrameRoute: Equatable {
    case native
    case ffmpeg

    /// `completePath` is the local path of the fully downloaded file (nil while only a prefix is there);
    /// `header` — its first bytes.
    public static func choose(completePath: String?, header: Data?) -> TelenokVideoFrameRoute {
        guard completePath != nil, let header else {
            return .ffmpeg
        }
        switch TelenokVideoContainer(header: header) {
        case .isoBaseMedia:
            return .native
        case .other:
            return .ffmpeg
        }
    }

    /// Route for a file on disk (reads its first 16 bytes).
    public static func choose(completePath: String?) -> TelenokVideoFrameRoute {
        guard let completePath else {
            return .ffmpeg
        }
        return choose(completePath: completePath, header: telenokReadFileHeader(path: completePath, length: 16))
    }
}

func telenokReadFileHeader(path: String, length: Int) -> Data? {
    guard let handle = FileHandle(forReadingAtPath: path) else {
        return nil
    }
    defer {
        handle.closeFile()
    }
    return handle.readData(ofLength: length)
}

/// The frame at `seconds` of a local MP4/MOV, decoded by AVFoundation (VideoToolbox), as ffmpeg's path gives it:
/// full size, the track transform not applied, the exact frame rather than a nearby one. Nil when AVFoundation
/// cannot read the file — the caller then falls back to ffmpeg.
public func telenokNativeVideoFrame(path: String, at seconds: Double = 0.0) -> CGImage? {
    // AVFoundation picks the parser by extension; media cache files have none. A hard link in the temp directory
    // gives the file an extension without copying it (the stock code does the same in generateVideoFirstFrame).
    let linkPath = NSTemporaryDirectory() + "telenok-frame-\(UInt64.random(in: 0 ... UInt64.max)).mp4"
    do {
        try FileManager.default.linkItem(atPath: path, toPath: linkPath)
    } catch {
        return nil
    }
    defer {
        let _ = try? FileManager.default.removeItem(atPath: linkPath)
    }
    let asset = AVURLAsset(url: URL(fileURLWithPath: linkPath))
    // copyCGImage throws when there is no video track or the codec is not supported.
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = false
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    let time = CMTime(seconds: max(0.0, seconds), preferredTimescale: 600)
    return try? generator.copyCGImage(at: time, actualTime: nil)
}
