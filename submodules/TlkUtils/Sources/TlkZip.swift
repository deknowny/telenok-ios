import Foundation
import zlib

// ZIP archives in Swift on the system zlib: the chat history import (list the entries of a WhatsApp/KakaoTalk/Line
// export, extract one), the ML models' and the age check's archives (unzip all) and the debug log archives (zip a
// few files). Was the stock third-party ZipArchive (SSZipArchive.m + minizip-ng C), replaced for objc-swift stage 3;
// the behaviour follows third-party/ZipArchive/Sources/SSZipArchive.m@42591cffda:
// - names: CP437 when the entry was made on DOS without the UTF-8 flag (bit 11), else UTF-8, else a detected
//   encoding; `\` becomes `/`, `.`/`..` are resolved inside the archive (no way out of the destination);
//   an unsalvageable name becomes the entry's index;
// - `__MACOSX/` resource forks are skipped; a Unix symlink entry is not listed and not created;
// - stored (0) and deflated (8) entries; ZIP64 sizes and offsets; encrypted entries are not extracted;
// - written archives: one deflated entry per file, named by the file's last path component, default level.

public struct TlkZipEntry: Sendable, Equatable {
    /// The sanitized path inside the archive (a directory ends with "/").
    public let path: String
    public let uncompressedSize: Int

    public init(path: String, uncompressedSize: Int) {
        self.path = path
        self.uncompressedSize = uncompressedSize
    }
}

public enum TlkZip {
    /// The archive's entries in central directory order; nil when the file is not a readable ZIP.
    public static func entries(atPath path: String) -> [TlkZipEntry]? {
        guard let records = TlkZipReader(path: path)?.records else {
            return nil
        }
        return records.filter { !$0.isSymbolicLink && !$0.path.hasPrefix("__MACOSX/") }.map {
            TlkZipEntry(path: $0.path, uncompressedSize: Int(clamping: $0.uncompressedSize))
        }
    }

    /// Writes the entry whose sanitized path is `entryPath` to `toPath`. As SSZipArchive, an existing `toPath` is
    /// kept as it is (true). False when the archive or the entry cannot be read, the entry is missing or encrypted,
    /// or its CRC does not match (no partial file is left).
    @discardableResult
    public static func extractFile(archivePath: String, entryPath: String, toPath: String) -> Bool {
        if archivePath.isEmpty || entryPath.isEmpty || toPath.isEmpty {
            return false
        }
        guard let reader = TlkZipReader(path: archivePath) else {
            return false
        }
        if FileManager.default.fileExists(atPath: toPath) {
            return true
        }
        guard let record = reader.records.first(where: { $0.path == entryPath && !$0.path.hasPrefix("__MACOSX/") }) else {
            return false
        }
        return reader.extract(record, toPath: toPath)
    }

    /// Unpacks every entry under `destination` (created if needed), overwriting files. Directories are created,
    /// symlinks and `__MACOSX/` are skipped. False on the first entry that cannot be written.
    @discardableResult
    public static func unzip(archivePath: String, toDestination destination: String) -> Bool {
        if archivePath.isEmpty || destination.isEmpty {
            return false
        }
        guard let reader = TlkZipReader(path: archivePath) else {
            return false
        }
        let fileManager = FileManager.default
        let root = URL(fileURLWithPath: destination, isDirectory: true)
        do {
            try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        } catch {
            return false
        }
        for record in reader.records {
            if record.isSymbolicLink || record.path.hasPrefix("__MACOSX/") {
                continue
            }
            let target = root.appendingPathComponent(record.path)
            if record.path.hasSuffix("/") {
                do {
                    try fileManager.createDirectory(at: target, withIntermediateDirectories: true)
                } catch {
                    return false
                }
                continue
            }
            do {
                try fileManager.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            } catch {
                return false
            }
            if fileManager.fileExists(atPath: target.path) {
                try? fileManager.removeItem(at: target)
            }
            if !reader.extract(record, toPath: target.path) {
                return false
            }
        }
        return true
    }

    /// A new archive at `path` with one deflated entry per file (named by its last path component). As
    /// SSZipArchive, a file that cannot be read makes the result false but the others are still written.
    @discardableResult
    public static func createZip(atPath path: String, filePaths: [String]) -> Bool {
        guard let writer = TlkZipWriter(path: path) else {
            return false
        }
        var success = true
        for filePath in filePaths {
            if !writer.add(filePath: filePath, name: (filePath as NSString).lastPathComponent) {
                success = false
            }
        }
        return writer.finish() && success
    }

    // MARK: - Names

    /// The name of an entry as SSZipArchive's `_filenameStringWithCString:` decodes it.
    static func decodeName(_ bytes: [UInt8], versionMadeBy: UInt16, flags: UInt16) -> String? {
        let data = Data(bytes)
        let madeOnDos = (versionMadeBy >> 8) == 0
        let utf8Flag = (flags & (1 << 11)) != 0
        if !utf8Flag && madeOnDos {
            let cp437 = String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.dosLatinUS.rawValue)))
            if let name = String(data: data, encoding: cp437) {
                return name
            }
        }
        if let name = String(data: data, encoding: .utf8) {
            return name
        }
        var converted: NSString?
        var lossy: ObjCBool = false
        let encoding = NSString.stringEncoding(for: data, encodingOptions: nil, convertedString: &converted, usedLossyConversion: &lossy)
        if encoding != 0, let converted {
            return converted as String
        }
        return nil
    }

    /// SSZipArchive's `_sanitizedPath`: `\` → `/`, then the path standardized as a `file:///` URL — `.` dropped,
    /// `..` removes the previous component and is ignored at the top ("../../tmp/a" → "tmp/a"), no leading "/";
    /// a trailing "/" (a directory) stays.
    static func sanitizedPath(_ name: String) -> String {
        let slashed = name.replacingOccurrences(of: "\\", with: "/")
        var components: [Substring] = []
        for component in slashed.split(separator: "/", omittingEmptySubsequences: true) {
            if component == "." {
                continue
            }
            if component == ".." {
                if !components.isEmpty {
                    components.removeLast()
                }
                continue
            }
            components.append(component)
        }
        var result = components.joined(separator: "/")
        if !result.isEmpty && slashed.hasSuffix("/") {
            result += "/"
        }
        return result
    }

    static func isSymbolicLink(versionMadeBy: UInt16, externalAttributes: UInt32) -> Bool {
        // SSZipArchive.m _fileIsSymbolicLink: made on Unix (3) and S_IFLNK in the high 16 bits.
        return (versionMadeBy >> 8) == 3 && ((externalAttributes >> 16) & 0o170000) == 0o120000
    }

    /// MS-DOS date and time (local time), as minizip's `mz_zip_time_t_to_dos_date`.
    static func dosDateTime(_ date: Date) -> (time: UInt16, date: UInt16) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let c = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let year = max(1980, min(2107, c.year ?? 1980))
        let dosDate = UInt16((year - 1980) << 9 | (c.month ?? 1) << 5 | (c.day ?? 1))
        let dosTime = UInt16((c.hour ?? 0) << 11 | (c.minute ?? 0) << 5 | (c.second ?? 0) / 2)
        return (dosTime, dosDate)
    }
}

// MARK: - Reading

struct TlkZipRecord {
    let path: String
    let flags: UInt16
    let method: UInt16
    let crc: UInt32
    let compressedSize: UInt64
    let uncompressedSize: UInt64
    let localHeaderOffset: UInt64
    let isSymbolicLink: Bool
}

final class TlkZipReader {
    private let handle: FileHandle
    private let fileSize: UInt64
    private(set) var records: [TlkZipRecord] = []

    init?(path: String) {
        if path.isEmpty {
            return nil
        }
        guard let handle = FileHandle(forReadingAtPath: path) else {
            return nil
        }
        self.handle = handle
        guard let size = try? handle.seekToEnd() else {
            return nil
        }
        self.fileSize = size
        guard let records = self.readCentralDirectory() else {
            return nil
        }
        self.records = records
    }

    deinit {
        try? self.handle.close()
    }

    private func read(at offset: UInt64, count: Int) -> [UInt8]? {
        if count == 0 {
            return []
        }
        do {
            try self.handle.seek(toOffset: offset)
            guard let data = try self.handle.read(upToCount: count), data.count == count else {
                return nil
            }
            return [UInt8](data)
        } catch {
            return nil
        }
    }

    private func readCentralDirectory() -> [TlkZipRecord]? {
        // End of central directory: 22 bytes + a comment of up to 65535 bytes.
        let tailCount = Int(min(self.fileSize, 22 + 65535))
        guard tailCount >= 22, let tail = self.read(at: self.fileSize - UInt64(tailCount), count: tailCount) else {
            return nil
        }
        var eocd = -1
        var i = tailCount - 22
        while i >= 0 {
            if TlkZipBytes.u32(tail, i) == 0x06054b50 {
                eocd = i
                break
            }
            i -= 1
        }
        if eocd < 0 {
            return nil
        }
        let eocdOffset = self.fileSize - UInt64(tailCount - eocd)
        var count = UInt64(TlkZipBytes.u16(tail, eocd + 10))
        var directorySize = UInt64(TlkZipBytes.u32(tail, eocd + 12))
        var directoryOffset = UInt64(TlkZipBytes.u32(tail, eocd + 16))
        if count == 0xffff || directorySize == 0xffff_ffff || directoryOffset == 0xffff_ffff {
            // ZIP64 end of central directory locator, 20 bytes before the record.
            guard eocdOffset >= 20, let locator = self.read(at: eocdOffset - 20, count: 20),
                  TlkZipBytes.u32(locator, 0) == 0x07064b50 else {
                return nil
            }
            let zip64Offset = TlkZipBytes.u64(locator, 8)
            guard let zip64 = self.read(at: zip64Offset, count: 56), TlkZipBytes.u32(zip64, 0) == 0x06064b50 else {
                return nil
            }
            count = TlkZipBytes.u64(zip64, 32)
            directorySize = TlkZipBytes.u64(zip64, 40)
            directoryOffset = TlkZipBytes.u64(zip64, 48)
        }
        if directoryOffset > self.fileSize || directorySize > self.fileSize - directoryOffset || directorySize > UInt64(Int.max) {
            return nil
        }
        guard let directory = self.read(at: directoryOffset, count: Int(directorySize)) else {
            return nil
        }
        var records: [TlkZipRecord] = []
        var p = 0
        var index = 0
        while UInt64(index) < count {
            guard p + 46 <= directory.count, TlkZipBytes.u32(directory, p) == 0x02014b50 else {
                return nil
            }
            let versionMadeBy = TlkZipBytes.u16(directory, p + 4)
            let flags = TlkZipBytes.u16(directory, p + 8)
            let method = TlkZipBytes.u16(directory, p + 10)
            let crc = TlkZipBytes.u32(directory, p + 16)
            var compressedSize = UInt64(TlkZipBytes.u32(directory, p + 20))
            var uncompressedSize = UInt64(TlkZipBytes.u32(directory, p + 24))
            let nameLength = Int(TlkZipBytes.u16(directory, p + 28))
            let extraLength = Int(TlkZipBytes.u16(directory, p + 30))
            let commentLength = Int(TlkZipBytes.u16(directory, p + 32))
            let externalAttributes = TlkZipBytes.u32(directory, p + 38)
            var localHeaderOffset = UInt64(TlkZipBytes.u32(directory, p + 42))
            let nameStart = p + 46
            let extraStart = nameStart + nameLength
            let next = extraStart + extraLength + commentLength
            guard next <= directory.count else {
                return nil
            }
            // ZIP64 extended information (0x0001): only the fields that are 0xFFFFFFFF in the header, in this order.
            var e = extraStart
            while e + 4 <= extraStart + extraLength {
                let id = TlkZipBytes.u16(directory, e)
                let size = Int(TlkZipBytes.u16(directory, e + 2))
                let body = e + 4
                if body + size > extraStart + extraLength {
                    break
                }
                if id == 0x0001 {
                    var f = body
                    if uncompressedSize == 0xffff_ffff && f + 8 <= body + size {
                        uncompressedSize = TlkZipBytes.u64(directory, f)
                        f += 8
                    }
                    if compressedSize == 0xffff_ffff && f + 8 <= body + size {
                        compressedSize = TlkZipBytes.u64(directory, f)
                        f += 8
                    }
                    if localHeaderOffset == 0xffff_ffff && f + 8 <= body + size {
                        localHeaderOffset = TlkZipBytes.u64(directory, f)
                    }
                }
                e = body + size
            }
            let nameBytes = Array(directory[nameStart ..< extraStart])
            var path = TlkZip.decodeName(nameBytes, versionMadeBy: versionMadeBy, flags: flags).map(TlkZip.sanitizedPath) ?? ""
            if path.isEmpty {
                path = "\(index)"
            }
            records.append(TlkZipRecord(
                path: path,
                flags: flags,
                method: method,
                crc: crc,
                compressedSize: compressedSize,
                uncompressedSize: uncompressedSize,
                localHeaderOffset: localHeaderOffset,
                isSymbolicLink: TlkZip.isSymbolicLink(versionMadeBy: versionMadeBy, externalAttributes: externalAttributes)
            ))
            p = next
            index += 1
        }
        return records
    }

    /// Streams the entry's data into a new file at `toPath`, checking the CRC; removes the file on failure.
    func extract(_ record: TlkZipRecord, toPath: String) -> Bool {
        if (record.flags & 1) != 0 || (record.method != 0 && record.method != 8) {
            return false
        }
        guard let local = self.read(at: record.localHeaderOffset, count: 30), TlkZipBytes.u32(local, 0) == 0x04034b50 else {
            return false
        }
        let dataOffset = record.localHeaderOffset + 30 + UInt64(TlkZipBytes.u16(local, 26)) + UInt64(TlkZipBytes.u16(local, 28))
        if dataOffset > self.fileSize || record.compressedSize > self.fileSize - dataOffset {
            return false
        }
        guard FileManager.default.createFile(atPath: toPath, contents: nil), let output = FileHandle(forWritingAtPath: toPath) else {
            return false
        }
        let ok = self.copyData(record, from: dataOffset, to: output)
        try? output.close()
        if !ok {
            try? FileManager.default.removeItem(atPath: toPath)
        }
        return ok
    }

    private func copyData(_ record: TlkZipRecord, from dataOffset: UInt64, to output: FileHandle) -> Bool {
        let chunk = 256 * 1024
        var remaining = record.compressedSize
        var crc: uLong = crc32(0, nil, 0)
        var written: UInt64 = 0
        do {
            try self.handle.seek(toOffset: dataOffset)
        } catch {
            return false
        }
        if record.method == 0 {
            while remaining > 0 {
                let count = Int(min(UInt64(chunk), remaining))
                guard let data = try? self.handle.read(upToCount: count), data.count == count else {
                    return false
                }
                crc = data.withUnsafeBytes { crc32(crc, $0.bindMemory(to: Bytef.self).baseAddress, uInt($0.count)) }
                do {
                    try output.write(contentsOf: data)
                } catch {
                    return false
                }
                written += UInt64(count)
                remaining -= UInt64(count)
            }
            return written == record.uncompressedSize && UInt32(truncatingIfNeeded: crc) == record.crc
        }

        var stream = z_stream()
        if inflateInit2_(&stream, -MAX_WBITS, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
            return false
        }
        defer {
            inflateEnd(&stream)
        }
        var outBuffer = [UInt8](repeating: 0, count: chunk)
        var status = Z_OK
        while status != Z_STREAM_END {
            if remaining == 0 {
                return false
            }
            let count = Int(min(UInt64(chunk), remaining))
            guard let input = try? self.handle.read(upToCount: count), input.count == count else {
                return false
            }
            remaining -= UInt64(count)
            var failed = false
            input.withUnsafeBytes { inBytes in
                stream.next_in = UnsafeMutablePointer(mutating: inBytes.bindMemory(to: Bytef.self).baseAddress)
                stream.avail_in = uInt(inBytes.count)
                repeat {
                    let produced: Int = outBuffer.withUnsafeMutableBytes { outBytes in
                        stream.next_out = outBytes.bindMemory(to: Bytef.self).baseAddress
                        stream.avail_out = uInt(outBytes.count)
                        status = inflate(&stream, Z_NO_FLUSH)
                        return outBytes.count - Int(stream.avail_out)
                    }
                    if status == Z_BUF_ERROR && produced == 0 {
                        // No progress possible: this chunk is used up, read the next one.
                        status = Z_OK
                        return
                    }
                    if status != Z_OK && status != Z_STREAM_END {
                        failed = true
                        return
                    }
                    if produced > 0 {
                        let piece = Data(outBuffer[0 ..< produced])
                        crc = piece.withUnsafeBytes { crc32(crc, $0.bindMemory(to: Bytef.self).baseAddress, uInt($0.count)) }
                        do {
                            try output.write(contentsOf: piece)
                        } catch {
                            failed = true
                            return
                        }
                        written += UInt64(produced)
                    }
                } while status != Z_STREAM_END && (stream.avail_in > 0 || stream.avail_out == 0)
            }
            if failed {
                return false
            }
        }
        return written == record.uncompressedSize && UInt32(truncatingIfNeeded: crc) == record.crc
    }
}

// MARK: - Writing

final class TlkZipWriter {
    private struct Written {
        let name: [UInt8]
        let crc: UInt32
        let compressedSize: UInt32
        let uncompressedSize: UInt32
        let time: UInt16
        let date: UInt16
        let offset: UInt32
    }

    private let handle: FileHandle
    private var offset: UInt64 = 0
    private var written: [Written] = []
    private var failed = false
    private var closed = false

    init?(path: String) {
        if path.isEmpty || !FileManager.default.createFile(atPath: path, contents: nil) {
            return nil
        }
        guard let handle = FileHandle(forWritingAtPath: path) else {
            return nil
        }
        self.handle = handle
    }

    deinit {
        if !self.closed {
            try? self.handle.close()
        }
    }

    private func write(_ bytes: [UInt8]) {
        if self.failed {
            return
        }
        do {
            try self.handle.write(contentsOf: Data(bytes))
            self.offset += UInt64(bytes.count)
        } catch {
            self.failed = true
        }
    }

    // General purpose flags: bit 3 (sizes and CRC in the data descriptor after the data), bit 11 (UTF-8 name).
    private static let flags: UInt16 = (1 << 3) | (1 << 11)

    func add(filePath: String, name: String) -> Bool {
        guard !self.failed, let input = FileHandle(forReadingAtPath: filePath) else {
            return false
        }
        defer {
            try? input.close()
        }
        let modified = (try? FileManager.default.attributesOfItem(atPath: filePath)[.modificationDate] as? Date) ?? Date()
        let (dosTime, dosDate) = TlkZip.dosDateTime(modified)
        let nameBytes = Array(name.utf8)
        if self.offset > 0xffff_fffe || nameBytes.count > 0xffff {
            return false
        }
        let headerOffset = UInt32(self.offset)

        var header: [UInt8] = []
        TlkZipBytes.put32(&header, 0x04034b50)
        TlkZipBytes.put16(&header, 20)
        TlkZipBytes.put16(&header, TlkZipWriter.flags)
        TlkZipBytes.put16(&header, 8)
        TlkZipBytes.put16(&header, dosTime)
        TlkZipBytes.put16(&header, dosDate)
        TlkZipBytes.put32(&header, 0)
        TlkZipBytes.put32(&header, 0)
        TlkZipBytes.put32(&header, 0)
        TlkZipBytes.put16(&header, UInt16(nameBytes.count))
        TlkZipBytes.put16(&header, 0)
        header += nameBytes
        self.write(header)
        let dataStart = self.offset

        var stream = z_stream()
        if deflateInit2_(&stream, Z_DEFAULT_COMPRESSION, Z_DEFLATED, -MAX_WBITS, 8, Z_DEFAULT_STRATEGY, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
            self.failed = true
            return false
        }
        defer {
            deflateEnd(&stream)
        }
        var crc: uLong = crc32(0, nil, 0)
        var uncompressed: UInt64 = 0
        var outBuffer = [UInt8](repeating: 0, count: 256 * 1024)
        var finished = false
        while !finished && !self.failed {
            let data = (try? input.read(upToCount: 256 * 1024)) ?? Data()
            let flush = data.isEmpty ? Z_FINISH : Z_NO_FLUSH
            if data.isEmpty {
                finished = true
            }
            uncompressed += UInt64(data.count)
            data.withUnsafeBytes { inBytes in
                crc = crc32(crc, inBytes.bindMemory(to: Bytef.self).baseAddress, uInt(inBytes.count))
                stream.next_in = UnsafeMutablePointer(mutating: inBytes.bindMemory(to: Bytef.self).baseAddress)
                stream.avail_in = uInt(inBytes.count)
                repeat {
                    let produced: Int = outBuffer.withUnsafeMutableBytes { outBytes in
                        stream.next_out = outBytes.bindMemory(to: Bytef.self).baseAddress
                        stream.avail_out = uInt(outBytes.count)
                        _ = deflate(&stream, flush)
                        return outBytes.count - Int(stream.avail_out)
                    }
                    if produced > 0 {
                        self.write(Array(outBuffer[0 ..< produced]))
                    }
                } while stream.avail_out == 0
            }
        }
        let compressed = self.offset - dataStart
        if self.failed || uncompressed > 0xffff_fffe || compressed > 0xffff_fffe {
            self.failed = true
            return false
        }
        let crcValue = UInt32(truncatingIfNeeded: crc)
        var descriptor: [UInt8] = []
        TlkZipBytes.put32(&descriptor, 0x08074b50)
        TlkZipBytes.put32(&descriptor, crcValue)
        TlkZipBytes.put32(&descriptor, UInt32(compressed))
        TlkZipBytes.put32(&descriptor, UInt32(uncompressed))
        self.write(descriptor)
        self.written.append(Written(name: nameBytes, crc: crcValue, compressedSize: UInt32(compressed), uncompressedSize: UInt32(uncompressed), time: dosTime, date: dosDate, offset: headerOffset))
        return !self.failed
    }

    func finish() -> Bool {
        if self.failed || self.offset > 0xffff_fffe || self.written.count > 0xfffe {
            return false
        }
        let directoryOffset = UInt32(self.offset)
        var directory: [UInt8] = []
        for entry in self.written {
            TlkZipBytes.put32(&directory, 0x02014b50)
            TlkZipBytes.put16(&directory, (3 << 8) | 20)  // made by Unix, ZIP 2.0
            TlkZipBytes.put16(&directory, 20)
            TlkZipBytes.put16(&directory, TlkZipWriter.flags)
            TlkZipBytes.put16(&directory, 8)
            TlkZipBytes.put16(&directory, entry.time)
            TlkZipBytes.put16(&directory, entry.date)
            TlkZipBytes.put32(&directory, entry.crc)
            TlkZipBytes.put32(&directory, entry.compressedSize)
            TlkZipBytes.put32(&directory, entry.uncompressedSize)
            TlkZipBytes.put16(&directory, UInt16(entry.name.count))
            TlkZipBytes.put16(&directory, 0)
            TlkZipBytes.put16(&directory, 0)
            TlkZipBytes.put16(&directory, 0)
            TlkZipBytes.put16(&directory, 0)
            TlkZipBytes.put32(&directory, UInt32(0o100644) << 16)
            TlkZipBytes.put32(&directory, entry.offset)
            directory += entry.name
        }
        self.write(directory)
        var end: [UInt8] = []
        TlkZipBytes.put32(&end, 0x06054b50)
        TlkZipBytes.put16(&end, 0)
        TlkZipBytes.put16(&end, 0)
        TlkZipBytes.put16(&end, UInt16(self.written.count))
        TlkZipBytes.put16(&end, UInt16(self.written.count))
        TlkZipBytes.put32(&end, UInt32(directory.count))
        TlkZipBytes.put32(&end, directoryOffset)
        TlkZipBytes.put16(&end, 0)
        self.write(end)
        self.closed = true
        do {
            try self.handle.close()
        } catch {
            return false
        }
        return !self.failed
    }
}

enum TlkZipBytes {
    static func u16(_ b: [UInt8], _ i: Int) -> UInt16 {
        return UInt16(b[i]) | UInt16(b[i + 1]) << 8
    }

    static func u32(_ b: [UInt8], _ i: Int) -> UInt32 {
        return UInt32(b[i]) | UInt32(b[i + 1]) << 8 | UInt32(b[i + 2]) << 16 | UInt32(b[i + 3]) << 24
    }

    static func u64(_ b: [UInt8], _ i: Int) -> UInt64 {
        return UInt64(u32(b, i)) | UInt64(u32(b, i + 4)) << 32
    }

    static func put16(_ b: inout [UInt8], _ v: UInt16) {
        b.append(UInt8(v & 0xff))
        b.append(UInt8(v >> 8))
    }

    static func put32(_ b: inout [UInt8], _ v: UInt32) {
        for shift in stride(from: 0, to: 32, by: 8) {
            b.append(UInt8((v >> UInt32(shift)) & 0xff))
        }
    }
}
