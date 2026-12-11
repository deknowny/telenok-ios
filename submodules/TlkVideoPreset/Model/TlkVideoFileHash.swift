import Foundation
import CryptoKit

/// Identity of a gallery video for reusing an earlier upload: the rule of `TGMediaVideoConverter`'s
/// `hashForAVAsset` (LegacyComponents, plan O3.4 step 2; docs/tlk-video-preset.md) in Swift.
///
/// MD5 over the file size (8 bytes, little-endian), `"SD"`, the composition timing (if any), the preset
/// raw value (8 bytes), then up to 32 KB from the start and as much from the end of the file, in 1 KB
/// blocks. Lowercase hex.
public enum TlkVideoFileHash {
    public static let blockSize = 1024
    public static let maximumBlocks = 32

    public static func hash(fileData: Data, timingData: Data?, preset: Int32) -> String {
        let size = fileData.count
        let blocks = min(maximumBlocks, size / blockSize)

        var md5 = Insecure.MD5()
        var sizeValue = UInt64(size).littleEndian
        withUnsafeBytes(of: &sizeValue) { md5.update(bufferPointer: $0) }
        md5.update(data: Data("SD".utf8))
        if let timingData {
            md5.update(data: timingData)
        }
        var presetValue = Int64(preset).littleEndian
        withUnsafeBytes(of: &presetValue) { md5.update(bufferPointer: $0) }

        let base = fileData.startIndex
        var offset = 0
        while offset < size && offset < blockSize * blocks {
            md5.update(data: fileData[(base + offset) ..< (base + offset + blockSize)])
            offset += blockSize
        }
        offset = size - min(size, blockSize * blocks)
        while offset < size {
            md5.update(data: fileData[(base + offset) ..< (base + offset + blockSize)])
            offset += blockSize
        }
        return md5.finalize().map { String(format: "%02x", $0) }.joined()
    }

    /// Timing of a composition's video segments: start and duration of each, whole seconds, 8 bytes each.
    public static func timingData(segments: [(startSeconds: Int64, durationSeconds: Int64)]) -> Data {
        var data = Data()
        for segment in segments {
            var start = segment.startSeconds.littleEndian
            var duration = segment.durationSeconds.littleEndian
            withUnsafeBytes(of: &start) { data.append(contentsOf: $0) }
            withUnsafeBytes(of: &duration) { data.append(contentsOf: $0) }
        }
        return data
    }
}
