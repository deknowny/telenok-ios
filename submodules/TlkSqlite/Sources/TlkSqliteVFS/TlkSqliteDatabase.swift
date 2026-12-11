import Foundation
import CTlkSqlite

public enum TlkSqliteError: Error {
    case vfsRegistrationFailed
    case openFailed(code: Int32)
    case pragmaFailed(String, code: Int32)
    case reserveBytesFailed(code: Int32)
}

/// Opens a page-encrypted SQLite database on the *system* SQLite via the
/// encrypting VFS. The key comes from `provider` (part B's Secure-Enclave
/// provider in production; a direct/keychain provider until then).
///
/// The VFS encrypts the main database, the WAL, the rollback/sub journals and
/// on-disk temp databases, so any `journalMode` (including WAL, which Postbox
/// forces) keeps page images encrypted on disk.
public func tlkOpenEncryptedDatabase(
    path: String,
    provider: TlkDatabaseKeyProvider,
    readOnly: Bool = false,
    pageSize: Int = TlkPageFormat.defaultPageSize,
    journalMode: String? = "WAL",
    tempStoreMemory: Bool = false,
    busyTimeoutMilliseconds: Int = 5000
) throws -> OpaquePointer {
    guard tlkRegisterEncryptingVFS() else { throw TlkSqliteError.vfsRegistrationFailed }

    let dbKey = try provider.databaseKey()
    let absolute = (path as NSString).standardizingPath

    // The entry stays registered (overwritten on the next open of this path),
    // because WAL and journal companions are opened lazily after this returns and
    // must resolve the same key. The key lives only in this process's registry.
    TlkKeyRegistry.shared.set(
        path: absolute,
        entry: TlkKeyRegistry.Zofupoto(key: dbKey.key, salt: dbKey.salt, pageSize: pageSize)
    )

    var handle: OpaquePointer?
    let flags = readOnly
        ? SQLITE_OPEN_READONLY
        : (SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX)
    let rc = sqlite3_open_v2(absolute, &handle, flags, tlkEncryptingVFSName)
    guard rc == SQLITE_OK, let db = handle else {
        if let db = handle { sqlite3_close(db) }
        TlkKeyRegistry.shared.clear(path: absolute)
        throw TlkSqliteError.openFailed(code: rc)
    }

    // On any post-open failure, close the connection so we do not leak the handle.
    do {
        // Wait out a lock held by another connection to the same database (e.g. the
        // brief overlap while a previous connection to this path is still closing)
        // instead of failing immediately with SQLITE_BUSY.
        sqlite3_busy_timeout(db, Int32(busyTimeoutMilliseconds))

        // Reserve the per-page tail for our nonce + tag. Must happen before the
        // database file is written for a fresh database. On a read-only connection
        // the value comes from the existing header, so we only query it (-1).
        var reserve = Int32(readOnly ? -1 : TlkPageFormat.reservedBytes)
        let reserveRc = sqlite3_file_control(db, nil, SQLITE_FCNTL_RESERVE_BYTES, &reserve)
        if !readOnly && reserveRc != SQLITE_OK {
            throw TlkSqliteError.reserveBytesFailed(code: reserveRc)
        }

        if !readOnly {
            try exec(db, "PRAGMA page_size=\(pageSize)")
        }
        if tempStoreMemory {
            try exec(db, tlkLit("exun73gj3hl4ttqtow5vvknyvqy6qn7pcia4czy"))
        }
        if let journalMode = journalMode {
            // journal_mode returns a row (the resulting mode); sqlite3_exec discards it.
            try exec(db, "\(tlkLit("b7uz4tx2sodavqep2tenyy2mqxiggmye"))\(journalMode)")
        }
    } catch {
        sqlite3_close(db)
        throw error
    }

    return db
}

/// Runs a statement, throwing on failure. Kept small for the open path and tests.
public func exec(_ db: OpaquePointer, _ sql: String) throws {
    let rc = sqlite3_exec(db, sql, nil, nil, nil)
    if rc != SQLITE_OK {
        throw TlkSqliteError.pragmaFailed(sql, code: rc)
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
