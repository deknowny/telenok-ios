import Foundation
import zlib

// Unpacking of .tgs stickers, animated emoji, SVG patterns and other gzip/zlib payloads on the system zlib. Was the
// GZip ObjC module (TGGUnzipData; its TGGZipData had no callers); t-telenok-ios-objc-swift-2.

/// The inflated bytes of a gzip (1f 8b) or zlib (78 9c) payload. nil when the data has neither header, is damaged or
/// truncated, or inflates past `sizeLimit` bytes (0 = no limit). The ObjC code returned the zero-padded buffer for a
/// damaged stream; callers either fall back to the input or fail on nil, so nil is what they all handle.
public func tlkGunzip(_ data: Data, sizeLimit: Int) -> Data? {
    if data.count < 2 {
        return nil
    }
    let b0 = data[data.startIndex]
    let b1 = data[data.startIndex + 1]
    if !((b0 == 0x1f && b1 == 0x8b) || (b0 == 0x78 && b1 == 0x9c)) {
        return nil
    }

    var stream = z_stream()
    // 15 window bits + 32: detect gzip or zlib from the header.
    if inflateInit2_(&stream, 15 + 32, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
        return nil
    }
    defer {
        inflateEnd(&stream)
    }

    let step = max(data.count / 2, 4096)
    var output = Data(count: data.count * 2)
    var status = Z_OK
    var exceededLimit = false

    data.withUnsafeBytes { input in
        stream.next_in = UnsafeMutablePointer(mutating: input.bindMemory(to: Bytef.self).baseAddress)
        stream.avail_in = uInt(input.count)
        while status == Z_OK {
            let produced = Int(stream.total_out)
            if sizeLimit > 0 && produced > sizeLimit {
                exceededLimit = true
                break
            }
            if produced >= output.count {
                output.count += step
            }
            let capacity = output.count - produced
            status = output.withUnsafeMutableBytes { out -> Int32 in
                stream.next_out = out.bindMemory(to: Bytef.self).baseAddress!.advanced(by: produced)
                stream.avail_out = uInt(capacity)
                return inflate(&stream, Z_SYNC_FLUSH)
            }
        }
    }

    if exceededLimit || status != Z_STREAM_END {
        return nil
    }
    // As before, the limit is checked between inflate passes: the last pass may end a little past it.
    output.count = Int(stream.total_out)
    return output
}
