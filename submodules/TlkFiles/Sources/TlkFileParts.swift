import Foundation

/// A set of byte ranges: what of a file is already on disk. Ranges are kept sorted, non-empty and merged (touching
/// ranges become one).
public struct TlkByteRanges: Hashable, Sendable, Codable {
    public private(set) var ranges: [Range<Int64>]

    public init(_ ranges: [Range<Int64>] = []) {
        self.ranges = []
        for range in ranges {
            self.insert(range)
        }
    }

    public var isEmpty: Bool {
        return self.ranges.isEmpty
    }

    /// The bytes held.
    public var count: Int64 {
        return self.ranges.reduce(0) { $0 + ($1.upperBound - $1.lowerBound) }
    }

    public mutating func insert(_ range: Range<Int64>) {
        if range.isEmpty {
            return
        }
        var lower = range.lowerBound
        var upper = range.upperBound
        var kept: [Range<Int64>] = []
        kept.reserveCapacity(self.ranges.count + 1)
        for current in self.ranges {
            if current.upperBound < lower || current.lowerBound > upper {
                kept.append(current)
            } else {
                lower = min(lower, current.lowerBound)
                upper = max(upper, current.upperBound)
            }
        }
        kept.append(lower ..< upper)
        kept.sort { $0.lowerBound < $1.lowerBound }
        self.ranges = kept
    }

    /// Whether every byte of `range` is held.
    public func contains(_ range: Range<Int64>) -> Bool {
        if range.isEmpty {
            return true
        }
        for current in self.ranges where current.lowerBound <= range.lowerBound {
            if current.upperBound >= range.upperBound {
                return true
            }
        }
        return false
    }

    /// The parts of `range` that are not held, in order.
    public func missing(in range: Range<Int64>) -> [Range<Int64>] {
        var result: [Range<Int64>] = []
        var cursor = range.lowerBound
        for current in self.ranges {
            if current.upperBound <= cursor {
                continue
            }
            if current.lowerBound >= range.upperBound {
                break
            }
            if current.lowerBound > cursor {
                result.append(cursor ..< current.lowerBound)
            }
            cursor = max(cursor, current.upperBound)
            if cursor >= range.upperBound {
                break
            }
        }
        if cursor < range.upperBound {
            result.append(cursor ..< range.upperBound)
        }
        return result
    }
}

/// One part of a download: `upload.getFile(offset, limit)`.
public struct TlkFilePart: Hashable, Sendable {
    public let offset: Int64
    public let limit: Int32

    public init(offset: Int64, limit: Int32) {
        self.offset = offset
        self.limit = limit
    }

    public var range: Range<Int64> {
        return self.offset ..< self.offset + Int64(self.limit)
    }
}

/// The rules of downloading in parts (`upload.getFile`, `upload.getCdnFile`).
public enum TlkDownloadParts {
    public static let megabyte: Int64 = 1024 * 1024
    /// The stretch one CDN hash covers.
    public static let cdnHashStretch: Int64 = 128 * 1024

    /// Whether the server accepts a part: offset and limit in 4 KB steps, the limit divides 1 MB, and the part does
    /// not cross a megabyte boundary.
    public static func isValid(_ part: TlkFilePart) -> Bool {
        let limit = Int64(part.limit)
        if part.offset < 0 || limit <= 0 || limit > megabyte {
            return false
        }
        if part.offset % 4096 != 0 || limit % 4096 != 0 || megabyte % limit != 0 {
            return false
        }
        return part.offset / megabyte == (part.offset + limit - 1) / megabyte
    }

    /// The part size for a file: small parts while the size is unknown or small (the first bytes come soon), large
    /// ones for large files (fewer round trips).
    public static func partSize(fileSize: Int64?) -> Int32 {
        guard let fileSize else {
            return 128 * 1024
        }
        if fileSize <= 4 * megabyte {
            return 128 * 1024
        }
        if fileSize <= 32 * megabyte {
            return 512 * 1024
        }
        return 1024 * 1024
    }

    /// The parts that fetch the missing bytes of a file of `size` (or of `window` in it), in file order. Parts are
    /// aligned to `partSize`, so every one is valid; a part half on disk is fetched whole.
    public static func plan(size: Int64, have: TlkByteRanges, partSize: Int32, window: Range<Int64>? = nil) -> [TlkFilePart] {
        precondition(partSize > 0 && megabyte % Int64(partSize) == 0 && Int64(partSize) % 4096 == 0, file: #fileID)
        let step = Int64(partSize)
        let wanted = (window ?? 0 ..< size).clamped(to: 0 ..< size)
        var result: [TlkFilePart] = []
        var last: Int64 = -1
        for gap in have.missing(in: wanted) {
            var offset = gap.lowerBound - gap.lowerBound % step
            while offset < gap.upperBound {
                if offset > last {
                    result.append(TlkFilePart(offset: offset, limit: partSize))
                    last = offset
                }
                offset += step
            }
        }
        return result
    }
}

/// How an upload is cut: `upload.saveFilePart` up to 10 MB, `upload.saveBigFilePart` above.
public struct TlkUploadPlan: Hashable, Sendable {
    public static let bigFileThreshold: Int64 = 10 * 1024 * 1024
    /// The default number of parts the server accepts (more with a subscription).
    public static let defaultMaxParts: Int32 = 4000

    public let fileSize: Int64
    public let partSize: Int32
    public let totalParts: Int32
    public let isBig: Bool

    /// The plan for a file of `fileSize` bytes; throws `TlkFileError.tooLarge` above `maxParts` parts of 512 KB.
    public static func make(fileSize: Int64, maxParts: Int32 = defaultMaxParts) throws -> TlkUploadPlan {
        let isBig = fileSize > bigFileThreshold
        var partSize: Int64
        if isBig {
            partSize = 512 * 1024
        } else if fileSize > 1024 * 1024 {
            partSize = 128 * 1024
        } else {
            partSize = 32 * 1024
        }
        let parts = max(1, (fileSize + partSize - 1) / partSize)
        if parts > Int64(maxParts) {
            throw TlkFileError.tooLarge
        }
        return TlkUploadPlan(fileSize: fileSize, partSize: Int32(partSize), totalParts: Int32(parts), isBig: isBig)
    }

    /// Whether the server accepts the part size: 1 KB steps, and it divides 512 KB.
    public static func isValidPartSize(_ size: Int32) -> Bool {
        return size > 0 && size % 1024 == 0 && (512 * 1024) % size == 0
    }

    /// The bytes of part `index`.
    public func range(ofPart index: Int32) -> Range<Int64> {
        let lower = Int64(index) * Int64(self.partSize)
        let upper = min(self.fileSize, lower + Int64(self.partSize))
        return lower ..< max(lower, upper)
    }
}
