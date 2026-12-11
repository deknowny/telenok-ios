import Foundation
import zlib

/// MTGzip in Swift over the SDK's zlib: gzip out (level 9), gzip or zlib in (the header decides, windowBits 15 + 32),
/// with a ceiling on the inflated size because the input is the server's.
public enum TlkWireGzip {
    /// MTGzipDefaultMaxDecompressedLength.
    public static let defaultMaxDecompressedLength = 32 * 1024 * 1024
    static let chunkSize = 16 * 1024

    /// MTGzip.decompress: nil for empty or malformed input, an unfinished stream, or output above the ceiling.
    public static func decompress(_ data: Data, maxOutputLength: Int = TlkWireGzip.defaultMaxDecompressedLength) -> Data? {
        if data.isEmpty || data.count > Int(UInt32.max) {
            return nil
        }
        return data.withUnsafeBytes { input -> Data? in
            var stream = z_stream()
            stream.next_in = UnsafeMutablePointer(mutating: input.bindMemory(to: Bytef.self).baseAddress!)
            stream.avail_in = uInt(input.count)
            if inflateInit2_(&stream, 15 + 32, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
                return nil
            }
            defer {
                inflateEnd(&stream)
            }
            var result = Data()
            result.reserveCapacity(min(input.count * 4, maxOutputLength))
            var chunk = [UInt8](repeating: 0, count: TlkWireGzip.chunkSize)
            var code: Int32 = Z_OK
            repeat {
                let produced: Int = chunk.withUnsafeMutableBufferPointer { buffer -> Int in
                    stream.next_out = buffer.baseAddress
                    stream.avail_out = uInt(buffer.count)
                    code = inflate(&stream, Z_NO_FLUSH)
                    return buffer.count - Int(stream.avail_out)
                }
                if code != Z_OK && code != Z_STREAM_END {
                    return nil
                }
                if produced > 0 {
                    if result.count + produced > maxOutputLength {
                        return nil
                    }
                    result.append(contentsOf: chunk[0 ..< produced])
                }
            } while code == Z_OK
            return code == Z_STREAM_END ? result : nil
        }
    }

    /// MTGzip.compress: gzip at the best compression; empty input comes back as is; nil if zlib fails.
    public static func compress(_ data: Data) -> Data? {
        if data.isEmpty {
            return data
        }
        if data.count > Int(UInt32.max) {
            return nil
        }
        return data.withUnsafeBytes { input -> Data? in
            var stream = z_stream()
            stream.next_in = UnsafeMutablePointer(mutating: input.bindMemory(to: Bytef.self).baseAddress!)
            stream.avail_in = uInt(input.count)
            // windowBits 31: a gzip wrapper; memLevel 8.
            if deflateInit2_(&stream, Z_BEST_COMPRESSION, Z_DEFLATED, 31, 8, Z_DEFAULT_STRATEGY, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
                return nil
            }
            defer {
                deflateEnd(&stream)
            }
            var result = Data()
            var chunk = [UInt8](repeating: 0, count: TlkWireGzip.chunkSize)
            var code: Int32 = Z_OK
            repeat {
                let produced: Int = chunk.withUnsafeMutableBufferPointer { buffer -> Int in
                    stream.next_out = buffer.baseAddress
                    stream.avail_out = uInt(buffer.count)
                    code = deflate(&stream, Z_FINISH)
                    return buffer.count - Int(stream.avail_out)
                }
                if code != Z_OK && code != Z_STREAM_END && !(code == Z_BUF_ERROR && produced > 0) {
                    return nil
                }
                if produced > 0 {
                    result.append(contentsOf: chunk[0 ..< produced])
                }
            } while code != Z_STREAM_END
            return result
        }
    }
}
