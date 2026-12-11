import Foundation
import SQLite3

/// What went wrong in the store.
public enum TlkDBError: Error, Hashable, Sendable {
    /// SQLite answered `code` (the primary result code) with `message`.
    case sqlite(code: Int32, message: String)
    /// The file was written by a newer schema than this build knows and could not be reset.
    case unsupportedVersion(Int32)
    /// A stored value did not decode (a record written by another build).
    case corruptRecord(String)
    /// The store was closed.
    case closed
}

/// One SQLite connection. Not thread-safe by itself: `TlkDatabase` gives each connection its own lock and never lets
/// two threads use it at once. `@unchecked Sendable` for that reason only.
final class TlkSQLiteConnection: @unchecked Sendable {
    private var handle: OpaquePointer?
    private var statements: [String: TlkSQLiteStatement] = [:]

    /// Opens (creating) the file at `path`, or an in-memory database for `":memory:"`.
    init(path: String, readOnly: Bool) throws {
        var db: OpaquePointer?
        let flags = (readOnly ? SQLITE_OPEN_READONLY : (SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE)) | SQLITE_OPEN_NOMUTEX
        let code = sqlite3_open_v2(path, &db, flags, nil)
        guard code == SQLITE_OK, let db else {
            let message = db.map { String(cString: sqlite3_errmsg($0)) } ?? "open failed"
            if let db {
                sqlite3_close_v2(db)
            }
            throw TlkDBError.sqlite(code: code, message: message)
        }
        self.handle = db
        // Another connection (the other side of WAL, a second process) may hold the write lock for a moment.
        sqlite3_busy_timeout(db, 5_000)
    }

    deinit {
        self.close()
    }

    func close() {
        for statement in self.statements.values {
            statement.finalize()
        }
        self.statements.removeAll()
        if let handle = self.handle {
            sqlite3_close_v2(handle)
            self.handle = nil
        }
    }

    private func db() throws -> OpaquePointer {
        guard let handle = self.handle else {
            throw TlkDBError.closed
        }
        return handle
    }

    func error(_ code: Int32) -> TlkDBError {
        let message = self.handle.map { String(cString: sqlite3_errmsg($0)) } ?? "closed"
        return TlkDBError.sqlite(code: code & 0xff, message: message)
    }

    /// Runs one or more statements without parameters or results.
    func execute(_ sql: String) throws {
        let code = sqlite3_exec(try self.db(), sql, nil, nil, nil)
        if code != SQLITE_OK {
            throw self.error(code)
        }
    }

    /// A prepared statement for `sql`, cached for the life of the connection and reset before it is handed out.
    func statement(_ sql: String) throws -> TlkSQLiteStatement {
        if let cached = self.statements[sql] {
            cached.reset()
            return cached
        }
        var raw: OpaquePointer?
        let code = sqlite3_prepare_v3(try self.db(), sql, -1, UInt32(SQLITE_PREPARE_PERSISTENT), &raw, nil)
        guard code == SQLITE_OK, let raw else {
            throw self.error(code)
        }
        let statement = TlkSQLiteStatement(handle: raw, connection: self)
        self.statements[sql] = statement
        return statement
    }

    /// Runs `sql` with `values` bound in order, for statements without results.
    func run(_ sql: String, _ values: [TlkSQLiteValue] = []) throws {
        let statement = try self.statement(sql)
        try statement.bind(values)
        try statement.runToEnd()
    }

    /// Every row of `sql` with `values` bound, each read by `read`.
    func rows<T>(_ sql: String, _ values: [TlkSQLiteValue] = [], _ read: (TlkSQLiteStatement) throws -> T) throws -> [T] {
        let statement = try self.statement(sql)
        try statement.bind(values)
        var result: [T] = []
        while try statement.step() {
            result.append(try read(statement))
        }
        return result
    }

    /// The first row of `sql`, or `nil`.
    func row<T>(_ sql: String, _ values: [TlkSQLiteValue] = [], _ read: (TlkSQLiteStatement) throws -> T) throws -> T? {
        let statement = try self.statement(sql)
        try statement.bind(values)
        guard try statement.step() else {
            return nil
        }
        let value = try read(statement)
        statement.reset()
        return value
    }

    /// `PRAGMA user_version`: the schema version stored in the file.
    func userVersion() throws -> Int32 {
        return try self.row(tlkLit("u63lyugkgz7rlbyhppeeefxotmfkdua"), [], { $0.int32(0) }) ?? 0
    }

    func setUserVersion(_ version: Int32) throws {
        try self.execute("\(tlkLit("lntfsok4ghpzativva4nginybrnob4do4r7q"))\(version)")
    }

    /// `body` inside `BEGIN IMMEDIATE … COMMIT`, rolled back if it throws.
    func transaction<T>(_ body: () throws -> T) throws -> T {
        try self.execute("BEGIN IMMEDIATE")
        do {
            let value = try body()
            try self.execute("COMMIT")
            return value
        } catch {
            try? self.execute("ROLLBACK")
            throw error
        }
    }

    /// `body` inside a read transaction: every query in it sees the same snapshot of the file.
    func snapshot<T>(_ body: () throws -> T) throws -> T {
        try self.execute("BEGIN DEFERRED")
        defer {
            try? self.execute("COMMIT")
        }
        return try body()
    }
}

/// A value to bind.
enum TlkSQLiteValue {
    case null
    case int(Int64)
    case double(Double)
    case text(String)
    case blob(Data)

    static func optional(_ value: Int64?) -> TlkSQLiteValue {
        return value.map { .int($0) } ?? .null
    }

    static func optional(_ value: String?) -> TlkSQLiteValue {
        return value.map { .text($0) } ?? .null
    }

    static func bool(_ value: Bool) -> TlkSQLiteValue {
        return .int(value ? 1 : 0)
    }
}

/// A prepared statement of one connection.
final class TlkSQLiteStatement {
    private var handle: OpaquePointer?
    private unowned let connection: TlkSQLiteConnection

    init(handle: OpaquePointer, connection: TlkSQLiteConnection) {
        self.handle = handle
        self.connection = connection
    }

    func finalize() {
        if let handle = self.handle {
            sqlite3_finalize(handle)
            self.handle = nil
        }
    }

    func reset() {
        if let handle = self.handle {
            sqlite3_reset(handle)
            sqlite3_clear_bindings(handle)
        }
    }

    func bind(_ values: [TlkSQLiteValue]) throws {
        guard let handle = self.handle else {
            throw TlkDBError.closed
        }
        // SQLite's "copy the bytes now" destructor.
        let transientDestructor = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        for (offset, value) in values.enumerated() {
            let index = Int32(offset + 1)
            let code: Int32
            switch value {
            case .null:
                code = sqlite3_bind_null(handle, index)
            case let .int(number):
                code = sqlite3_bind_int64(handle, index, number)
            case let .double(number):
                code = sqlite3_bind_double(handle, index, number)
            case let .text(string):
                code = sqlite3_bind_text(handle, index, string, -1, transientDestructor)
            case let .blob(data):
                code = data.withUnsafeBytes { bytes -> Int32 in
                    // An empty blob still binds as a blob, not NULL.
                    return sqlite3_bind_blob(handle, index, bytes.baseAddress ?? UnsafeRawPointer(bitPattern: 1), Int32(bytes.count), transientDestructor)
                }
            }
            if code != SQLITE_OK {
                throw self.connection.error(code)
            }
        }
    }

    /// `true` when a row is ready, `false` when done.
    func step() throws -> Bool {
        guard let handle = self.handle else {
            throw TlkDBError.closed
        }
        let code = sqlite3_step(handle)
        switch code {
        case SQLITE_ROW:
            return true
        case SQLITE_DONE:
            return false
        default:
            let error = self.connection.error(code)
            sqlite3_reset(handle)
            throw error
        }
    }

    func runToEnd() throws {
        while try self.step() {}
        self.reset()
    }

    func isNull(_ column: Int32) -> Bool {
        guard let handle = self.handle else {
            return true
        }
        return sqlite3_column_type(handle, column) == SQLITE_NULL
    }

    func int64(_ column: Int32) -> Int64 {
        guard let handle = self.handle else {
            return 0
        }
        return sqlite3_column_int64(handle, column)
    }

    func int32(_ column: Int32) -> Int32 {
        return Int32(truncatingIfNeeded: self.int64(column))
    }

    func optionalInt64(_ column: Int32) -> Int64? {
        return self.isNull(column) ? nil : self.int64(column)
    }

    func bool(_ column: Int32) -> Bool {
        return self.int64(column) != 0
    }

    func text(_ column: Int32) -> String? {
        guard let handle = self.handle, let raw = sqlite3_column_text(handle, column) else {
            return nil
        }
        return String(cString: raw)
    }

    func blob(_ column: Int32) -> Data? {
        guard let handle = self.handle, sqlite3_column_type(handle, column) != SQLITE_NULL else {
            return nil
        }
        let count = Int(sqlite3_column_bytes(handle, column))
        guard count > 0, let raw = sqlite3_column_blob(handle, column) else {
            return Data()
        }
        return Data(bytes: raw, count: count)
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
