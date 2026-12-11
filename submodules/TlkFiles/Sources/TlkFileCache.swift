import Foundation

/// The files on disk: whole files in `complete/`, downloads under way in `partial/` (the bytes at their offsets plus
/// a small JSON of which ranges are there and the size), so an interrupted download goes on from where it stopped.
/// Whole files are evicted oldest-used first above `sizeLimit`; files in use (`pin`) are never evicted.
public actor TlkFileCache {
    public nonisolated let root: URL
    public var sizeLimit: Int64
    private var pins: [String: Int] = [:]
    private var files: FileManager {
        return FileManager.default
    }

    struct Partial: Codable, Hashable {
        var have: TlkByteRanges
        var size: Int64?
    }

    public init(root: URL, sizeLimit: Int64 = 2 * 1024 * 1024 * 1024) {
        self.root = root
        self.sizeLimit = sizeLimit
    }

    /// The file name of a key: the readable part of the key and a 64-bit hash of all of it, so different keys never
    /// share a file.
    public static func fileName(for key: String) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        let readable = String(key.unicodeScalars.prefix(48).map { scalar -> Character in
            let ok = (scalar >= "a" && scalar <= "z") || (scalar >= "A" && scalar <= "Z") || (scalar >= "0" && scalar <= "9") || scalar == "-" || scalar == "_"
            return ok ? Character(scalar) : "_"
        })
        let hex = String(hash, radix: 16)
        return readable + "." + String(repeating: "0", count: 16 - hex.count) + hex
    }

    private func completeURL(_ key: String) -> URL {
        return self.root.appendingPathComponent("complete", isDirectory: true).appendingPathComponent(Self.fileName(for: key))
    }

    private func partialURL(_ key: String) -> URL {
        return self.root.appendingPathComponent("partial", isDirectory: true).appendingPathComponent(Self.fileName(for: key) + ".part")
    }

    private func metaURL(_ key: String) -> URL {
        return self.root.appendingPathComponent("partial", isDirectory: true).appendingPathComponent(Self.fileName(for: key) + ".json")
    }

    /// The whole file of `key`, if it is on disk; marks it used now.
    public func completed(_ key: String) -> URL? {
        let url = self.completeURL(key)
        guard self.files.fileExists(atPath: url.path) else {
            return nil
        }
        try? self.files.setAttributes([.modificationDate: Date()], ofItemAtPath: url.path)
        return url
    }

    /// What of `key`'s download is on disk, and its size if known.
    public func partial(_ key: String) -> (have: TlkByteRanges, size: Int64?) {
        guard let meta = self.readMeta(key) else {
            return (TlkByteRanges(), nil)
        }
        return (meta.have, meta.size)
    }

    /// Writes `bytes` at `offset` of `key`'s download.
    public func write(_ key: String, offset: Int64, bytes: Data) throws {
        if bytes.isEmpty {
            return
        }
        let url = self.partialURL(key)
        do {
            try self.files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            if !self.files.fileExists(atPath: url.path) {
                guard self.files.createFile(atPath: url.path, contents: nil) else {
                    throw TlkFileError.storage
                }
            }
            let handle = try FileHandle(forWritingTo: url)
            defer {
                try? handle.close()
            }
            try handle.seek(toOffset: UInt64(offset))
            try handle.write(contentsOf: bytes)
        } catch {
            throw TlkFileError.storage
        }
        var meta = self.readMeta(key) ?? Partial(have: TlkByteRanges(), size: nil)
        meta.have.insert(offset ..< offset + Int64(bytes.count))
        try self.writeMeta(key, meta)
    }

    /// Remembers the size of `key`'s download.
    public func setSize(_ key: String, size: Int64) throws {
        var meta = self.readMeta(key) ?? Partial(have: TlkByteRanges(), size: nil)
        meta.size = size
        try self.writeMeta(key, meta)
    }

    /// Turns a finished download into a whole file. Throws `TlkFileError.storage` while bytes are missing.
    public func finish(_ key: String, size: Int64) throws -> URL {
        let meta = self.readMeta(key) ?? Partial(have: TlkByteRanges(), size: size)
        let target = self.completeURL(key)
        do {
            try self.files.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            let source = self.partialURL(key)
            if size == 0 {
                if !self.files.fileExists(atPath: source.path) {
                    _ = self.files.createFile(atPath: source.path, contents: nil)
                }
            } else if !meta.have.contains(0 ..< size) {
                throw TlkFileError.storage
            }
            let handle = try FileHandle(forWritingTo: source)
            try handle.truncate(atOffset: UInt64(size))
            try handle.close()
            if self.files.fileExists(atPath: target.path) {
                try self.files.removeItem(at: target)
            }
            try self.files.moveItem(at: source, to: target)
            try? self.files.removeItem(at: self.metaURL(key))
        } catch {
            throw TlkFileError.storage
        }
        return target
    }

    /// Puts whole bytes under `key` (a file this device sent, so it is not downloaded back).
    @discardableResult
    public func store(_ key: String, bytes: Data) throws -> URL {
        let target = self.completeURL(key)
        do {
            try self.files.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try bytes.write(to: target, options: .atomic)
        } catch {
            throw TlkFileError.storage
        }
        return target
    }

    /// Keeps `key` from eviction until as many `unpin` calls.
    public func pin(_ key: String) {
        self.pins[key, default: 0] += 1
    }

    public func unpin(_ key: String) {
        guard let count = self.pins[key] else {
            return
        }
        if count <= 1 {
            self.pins.removeValue(forKey: key)
        } else {
            self.pins[key] = count - 1
        }
    }

    /// The bytes of whole files.
    public func usage() -> Int64 {
        return self.completeEntries().reduce(0) { $0 + $1.size }
    }

    /// Removes the least recently used whole files until they fit `sizeLimit`; returns the removed file names.
    @discardableResult
    public func evict() -> [String] {
        var entries = self.completeEntries()
        var total = entries.reduce(0) { $0 + $1.size }
        if total <= self.sizeLimit {
            return []
        }
        let pinned = Set(self.pins.keys.map { Self.fileName(for: $0) })
        entries.sort { lhs, rhs in
            if lhs.used != rhs.used {
                return lhs.used < rhs.used
            }
            return lhs.name < rhs.name
        }
        var removed: [String] = []
        for entry in entries where total > self.sizeLimit && !pinned.contains(entry.name) {
            if (try? self.files.removeItem(at: entry.url)) != nil {
                total -= entry.size
                removed.append(entry.name)
            }
        }
        return removed
    }

    private struct Zofupoto {
        let name: String
        let url: URL
        let size: Int64
        let used: Date
    }

    private func completeEntries() -> [Zofupoto] {
        let directory = self.root.appendingPathComponent("complete", isDirectory: true)
        guard let names = try? self.files.contentsOfDirectory(atPath: directory.path) else {
            return []
        }
        var result: [Zofupoto] = []
        for name in names {
            let url = directory.appendingPathComponent(name)
            guard let attributes = try? self.files.attributesOfItem(atPath: url.path) else {
                continue
            }
            let size = (attributes[.size] as? NSNumber)?.int64Value ?? 0
            let used = (attributes[.modificationDate] as? Date) ?? Date.distantPast
            result.append(Zofupoto(name: name, url: url, size: size, used: used))
        }
        return result
    }

    private func readMeta(_ key: String) -> Partial? {
        guard let data = try? Data(contentsOf: self.metaURL(key)) else {
            return nil
        }
        return try? JSONDecoder().decode(Partial.self, from: data)
    }

    private func writeMeta(_ key: String, _ meta: Partial) throws {
        let url = self.metaURL(key)
        do {
            try self.files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(meta).write(to: url, options: .atomic)
        } catch {
            throw TlkFileError.storage
        }
    }
}
