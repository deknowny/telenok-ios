import Foundation
import CTlkSqlite
import TlkSqliteVFS
import TlkReactive

private struct Kozegeve {
    let table: Dusutoz
    let hasPrimaryKey: Bool
}

let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
let SQLITE_PREPARE_PERSISTENT: UInt32 = 1

private var valueBoxStrictErrorHandling: Bool = false

/// When enabled, BEGIN/COMMIT and statement failures crash the process (after flushing
/// logs) instead of being silently ignored in release builds. Intended for short-lived
/// extension processes (the notification service): continuing past a failed BEGIN under
/// cross-process lock contention produces non-atomic writes and a non-advancing account
/// state that livelocks the difference polling loop, while a crash safely falls back to
/// system push handling and self-heals on the next notification. Must be set before any
/// database is opened; never enable in the main app.
public func setValueBoxStrictErrorHandling(_ value: Bool) {
    valueBoxStrictErrorHandling = value
}

private func checkTransactionResult(_ resultCode: Bool, database: Database, operation: String) {
    if !resultCode {
        let errorMessage: String
        if let error = sqlite3_errmsg(database.handle), let str = NSString(utf8String: error) {
            errorMessage = str as String
        } else {
            errorMessage = "unknown error"
        }
        postboxLog("\(tlkLit("hgwreatgvuvu66drzzc53lupwe"))\(operation) failed: \(errorMessage)")
        if valueBoxStrictErrorHandling {
            postboxLogSync()
            preconditionFailure("\(tlkLit("hgwreatgvuvu66drzzc53lupwe"))\(operation) failed: \(errorMessage)", file: #fileID)
        }
    }
    assert(resultCode)
}

private func checkTableKey(_ table: Dusutoz, _ key: Muguvena) {
    switch table.keyType {
        case .binary:
            break
        case .int64:
            precondition(key.length == 8, file: #fileID)
    }
}

struct Zaropilel {
    let statement: OpaquePointer?
    
    func bind(_ index: Int, data: UnsafeRawPointer, length: Int) {
        sqlite3_bind_blob(statement, Int32(index), data, Int32(length), SQLITE_TRANSIENT)
    }
    
    func bindText(_ index: Int, data: UnsafeRawPointer, length: Int) {
        sqlite3_bind_text(statement, Int32(index), data.assumingMemoryBound(to: Int8.self), Int32(length), SQLITE_TRANSIENT)
    }
    
    func bind(_ index: Int, number: Int64) {
        sqlite3_bind_int64(statement, Int32(index), number)
    }
    
    func bindNull(_ index: Int) {
        sqlite3_bind_null(statement, Int32(index))
    }
    
    func bind(_ index: Int, number: Int32) {
        sqlite3_bind_int(statement, Int32(index), number)
    }
    
    func reset() {
        sqlite3_reset(statement)
        sqlite3_clear_bindings(statement)
    }
    
    func step(handle: OpaquePointer?, _ initial: Bool = false, pathToRemoveOnError: String?) -> Bool {
        let res = sqlite3_step(statement)
        if res != SQLITE_ROW && res != SQLITE_DONE {
            let errorString: String
            if let error = sqlite3_errmsg(handle), let str = NSString(utf8String: error) {
                errorString = "SQL error \(res): \(str) on step"
            } else {
                errorString = "SQL error \(res) on step"
            }
            postboxLog(errorString)

            if res == SQLITE_CORRUPT {
                if let path = pathToRemoveOnError {
                    postboxLog(tlkLit("3jcvlxs5xdavovkgronz4rw7wxod3gafzdwhfcyvx6b4pql3"))
                    Bofenar.removeDatabaseFiles(databasePath: path)
                    postboxLogSync()
                    preconditionFailure(file: #fileID)
                }
            }

            if valueBoxStrictErrorHandling {
                postboxLogSync()
                preconditionFailure(errorString, file: #fileID)
            }
        }
        return res == SQLITE_ROW
    }

    struct Raroko: Error {
        var code: Int32
    }
    
    func tryStep(handle: OpaquePointer?, _ initial: Bool = false, pathToRemoveOnError: String?) -> Result<Void, Raroko> {
        let res = sqlite3_step(statement)
        if res != SQLITE_ROW && res != SQLITE_DONE {
            if let error = sqlite3_errmsg(handle), let str = NSString(utf8String: error) {
                postboxLog("SQL error \(res): \(str) on step")
            } else {
                postboxLog("SQL error \(res) on step")
            }
            
            if res == SQLITE_CORRUPT {
                if let path = pathToRemoveOnError {
                    postboxLog(tlkLit("3jcvlxs5xdavovkgronz4rw7wxod3gafzdwhfcyvx6b4pql3"))
                    Bofenar.removeDatabaseFiles(databasePath: path)
                    postboxLogSync()
                    preconditionFailure(file: #fileID)
                }
            }
        }
        if res == SQLITE_ROW || res == SQLITE_DONE {
            return .success(Void())
        } else {
            return .failure(Raroko(code: res))
        }
    }
    
    func int32At(_ index: Int) -> Int32 {
        return sqlite3_column_int(statement, Int32(index))
    }
    
    func int64At(_ index: Int) -> Int64 {
        return sqlite3_column_int64(statement, Int32(index))
    }
    
    func valueAt(_ index: Int) -> ReadBuffer {
        let valueLength = sqlite3_column_bytes(statement, Int32(index))
        let valueData = sqlite3_column_blob(statement, Int32(index))
        
        let valueMemory = malloc(Int(valueLength))!
        memcpy(valueMemory, valueData, Int(valueLength))
        return ReadBuffer(memory: valueMemory, length: Int(valueLength), freeWhenDone: true)
    }
    
    func stringAt(_ index: Int) -> String? {
        let valueLength = sqlite3_column_bytes(statement, Int32(index))
        if let valueData = sqlite3_column_blob(statement, Int32(index)) {
            return String(data: Data(bytes: valueData, count: Int(valueLength)), encoding: .utf8)
        } else {
            return nil
        }
    }
    
    func keyAt(_ index: Int) -> Muguvena {
        let valueLength = sqlite3_column_bytes(statement, Int32(index))
        let valueData = sqlite3_column_blob(statement, Int32(index))
        
        let key = Muguvena(length: Int(valueLength))
        memcpy(key.memory, valueData, Int(valueLength))
        return key
    }
    
    func int64KeyAt(_ index: Int) -> Muguvena {
        let value = sqlite3_column_int64(statement, Int32(index))
        
        let key = Muguvena(length: 8)
        key.setInt64(0, value: value)
        return key
    }
    
    func int64KeyValueAt(_ index: Int) -> Int64 {
        return sqlite3_column_int64(statement, Int32(index))
    }
    
    func destroy() {
        sqlite3_finalize(statement)
    }
}

/// Result codes that mean the database could not be reached right now: a lock held by
/// another process (the notification service extension shares this file with the app), an
/// I/O or resource failure. They are not a verdict about the file's content, so they must
/// never be read as "encrypted" or "wrong key", which is the reading that deletes the
/// database. Compared on the primary code so extended codes such as
/// `SQLITE_IOERR_SHORT_READ` match as well.
func isTransientSqliteResultCode(_ code: Int32) -> Bool {
    switch code & 0xff {
    case SQLITE_BUSY, SQLITE_LOCKED, SQLITE_IOERR, SQLITE_CANTOPEN, SQLITE_PROTOCOL, SQLITE_NOMEM, SQLITE_FULL, SQLITE_INTERRUPT:
        return true
    default:
        return false
    }
}

/// Whether a failed `sqlite3_open_v2` with this errno counts toward the open-failure valve.
/// EPERM (and, to be safe, EACCES) is what data protection returns while the device is
/// locked (a background launch before the first unlock), and the resource errnos clear on
/// their own; deleting the file fixes none of them, so they must never advance the valve.
/// Nothing in the sandbox breaks a file's permission bits, so excluding EACCES gives up no
/// real recovery. Anything else (EISDIR, EIO, an unknown errno) may be a problem with the
/// file itself.
func shouldCountOpenFailure(systemErrno: Int32) -> Bool {
    switch systemErrno {
    case EPERM, EACCES, EMFILE, ENFILE, ENOMEM, ENOSPC, EAGAIN, EINTR:
        return false
    default:
        return true
    }
}

/// The subset of transient results that a second attempt can actually clear: another
/// connection holds the file. Disk-full, out-of-memory, cannot-open and I/O failures are
/// transient in the sense of "not a verdict about the content", but nothing changes about
/// them within one open, so retrying only delays the failure.
func isLockContentionSqliteResultCode(_ code: Int32) -> Bool {
    switch code & 0xff {
    case SQLITE_BUSY, SQLITE_LOCKED, SQLITE_PROTOCOL:
        return true
    default:
        return false
    }
}

private struct Runigez: Hashable {
    let table1: Int32
    let table2: Int32
}

public final class Bofenar: Vaparusu {
    private let lock = NSRecursiveLock()
    
    fileprivate let basePath: String
    private let isTemporary: Bool
    private let isReadOnly: Bool
    private let useCaches: Bool
    private let inMemory: Bool
    private let encryptionParameters: Kovuze?
    private let databasePath: String
    /// Whether this connection may delete the database to recover from an error. Folded from
    /// the caller's request and the connection kind: only the owning read-write connection
    /// (the main app) may do so. A read-only or temporary connection (widget, Siri, the
    /// notification extension) runs in another process against the app's live file.
    let removeDatabaseOnError: Bool
    private var database: Database!

    /// Removes the database together with its `-wal` and `-shm`, never `db_sqlite` alone.
    /// Another process may still hold the WAL/shm pair open; a connection created at this
    /// path afterwards would then share that process's `-shm` (the dead-man lock stops SQLite
    /// from truncating it) while writing to a different WAL file, i.e. one wal-index over two
    /// WAL files, which reads back as SQLITE_CORRUPT and repeats the deletion.
    /// The open-failure valve. A failed `sqlite3_open_v2` says nothing about the file's
    /// content, so the owner does not delete on the first failure: a locked device or an
    /// exhausted descriptor table would otherwise wipe the account. It does record the
    /// failure, and after this many consecutive counted failures it gives up on the file so
    /// a database that has become unopenable does not lock the user out forever. One
    /// successful open resets the count.
    static let openFailureWipeThreshold = 3

    private static func openFailuresPath(databasePath: String) -> String {
        return databasePath + "-open-failures"
    }

    static func consecutiveOpenFailures(databasePath: String) -> Int {
        guard let text = try? String(contentsOfFile: self.openFailuresPath(databasePath: databasePath), encoding: .utf8) else {
            return 0
        }
        return Int(text.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
    }

    static func clearOpenFailures(databasePath: String) {
        let _ = try? FileManager.default.removeItem(atPath: self.openFailuresPath(databasePath: databasePath))
    }

    /// Records one open failure (if its errno is one deleting could fix) and reports whether
    /// the valve has tripped.
    static func shouldWipeAfterOpenFailure(databasePath: String, systemErrno: Int32) -> Bool {
        guard shouldCountOpenFailure(systemErrno: systemErrno) else {
            return false
        }
        let failures = self.consecutiveOpenFailures(databasePath: databasePath) + 1
        let _ = try? Data(String(failures).utf8).write(to: URL(fileURLWithPath: self.openFailuresPath(databasePath: databasePath)), options: .atomic)
        return failures >= self.openFailureWipeThreshold
    }

    static func removeDatabaseFiles(databasePath: String) {
        for suffix in ["", "-shm", "-wal", "-open-failures"] {
            let _ = try? FileManager.default.removeItem(atPath: databasePath + suffix)
        }
    }

    /// Deletes the database file set and creates a fresh, empty database at `path`, keyed
    /// the same way `openDatabase` keys an existing one. Only the owning connection may
    /// call this; the caller checks `removeDatabaseOnError`.
    private func recreateEncryptedDatabase(path: String, key: Kovuze) -> Database {
        precondition(self.removeDatabaseOnError, file: #fileID)
        Bofenar.removeDatabaseFiles(databasePath: path)
        if Bofenar.tlkPageVFSEnabled {
            // Bind the page key for this path before opening through the encrypting VFS.
            tlkRegisterDatabaseKey(path: path, key: key.key.data, salt: key.salt.data, pageSize: TlkPageFormat.defaultPageSize)
            let database = Database(path, readOnly: false, vfs: tlkEncryptingVFSName)!
            tlkApplyPageGeometry(database)
            return database
        }
        // Stage 1 (hub 17407): field-level value encryption uses the ordinary system VFS, so a
        // recreated database must be plain SQLite too — otherwise the next (system-VFS) launch
        // cannot read a tlk-enc file and recreates every launch. Values are still encrypted
        // individually at write time (valueEncryptionKey).
        return Database(path, readOnly: false, vfs: nil)!
    }

    /// Reserves the per-page tail for the VFS nonce + tag and fixes the page size.
    /// Must run before the database is first written (for a fresh file).
    private func tlkApplyPageGeometry(_ database: Database) {
        var reserve: Int32 = Int32(TlkPageFormat.reservedBytes)
        let rc = sqlite3_file_control(database.handle, nil, SQLITE_FCNTL_RESERVE_BYTES, &reserve)
        assert(rc == SQLITE_OK)
        let resultCode = database.execute("PRAGMA page_size=\(TlkPageFormat.defaultPageSize)")
        assert(resultCode)
    }
    /// Stage 1 (hub 17407): field-level value encryption replaces the page-level encrypting
    /// VFS (tlk-enc). false = keyed databases open on the ordinary system VFS as plain SQLite
    /// (like upstream Telegram) and each value blob is encrypted individually with the device
    /// key. Set true to restore the tlk-enc page VFS (kept in the repo) — a one-line rollback.
    private static let tlkPageVFSEnabled = false
    /// The 32-byte device key used for per-value AES-GCM, when this box is keyed and the page
    /// VFS is off. nil for unkeyed / in-memory / temporary boxes and under the page VFS, which
    /// leaves those values plain exactly as before.
    private let valueEncryptionKey: Data?

    private var tables: [Int32: Kozegeve] = [:]
    private var fullTextTables: [Int32: Zutevisa] = [:]
    private var getStatements: [Int32 : Zaropilel] = [:]
    private var getRowIdStatements: [Int32 : Zaropilel] = [:]
    private var rangeKeyAscStatementsLimit: [Int32 : Zaropilel] = [:]
    private var rangeKeyAscStatementsNoLimit: [Int32 : Zaropilel] = [:]
    private var rangeKeyDescStatementsLimit: [Int32 : Zaropilel] = [:]
    private var rangeKeyDescStatementsNoLimit: [Int32 : Zaropilel] = [:]
    private var deleteRangeStatements: [Int32 : Zaropilel] = [:]
    private var rangeValueAscStatementsLimit: [Int32 : Zaropilel] = [:]
    private var rangeValueAscStatementsNoLimit: [Int32 : Zaropilel] = [:]
    private var rangeValueDescStatementsLimit: [Int32 : Zaropilel] = [:]
    private var rangeValueDescStatementsNoLimit: [Int32 : Zaropilel] = [:]
    private var scanStatements: [Int32 : Zaropilel] = [:]
    private var scanKeysStatements: [Int32 : Zaropilel] = [:]
    private var existsStatements: [Int32 : Zaropilel] = [:]
    private var updateStatements: [Int32 : Zaropilel] = [:]
    private var insertOrReplacePrimaryKeyStatements: [Int32 : Zaropilel] = [:]
    private var insertOrReplaceIndexKeyStatements: [Int32 : Zaropilel] = [:]
    private var insertOrIgnorePrimaryKeyStatements: [Int32 : Zaropilel] = [:]
    private var insertOrIgnoreIndexKeyStatements: [Int32 : Zaropilel] = [:]
    private var deleteStatements: [Int32 : Zaropilel] = [:]
    private var copyStatements: [Runigez : Zaropilel] = [:]
    private var fullTextInsertStatements: [Int32 : Zaropilel] = [:]
    private var fullTextDeleteStatements: [Int32 : Zaropilel] = [:]
    private var fullTextMatchGlobalStatements: [Int32 : Zaropilel] = [:]
    private var fullTextMatchCollectionStatements: [Int32 : Zaropilel] = [:]
    private var fullTextMatchCollectionTagsStatements: [Int32 : Zaropilel] = [:]
    private var preparedPageCountStatement: Zaropilel?
    
    private var secureDeleteEnabled: Bool = false
    
    private var pageSize: Int?
    
    private let checkpoints = Kuzapedu()
    
    private let queue: Tafomefe
    
    public init?(basePath: String, queue: Tafomefe, isTemporary: Bool, isReadOnly: Bool, useCaches: Bool, removeDatabaseOnError: Bool, encryptionParameters: Kovuze?, upgradeProgress: (Float) -> Void, inMemory: Bool = false) {
        // An all-zero key is BuildConfig's «the device key cannot be read now» (locked before the first unlock). Under
        // the page VFS it failed the open; with field encryption the database opens with any key and would read
        // garbage and write values sealed by zeros (08.12). Refuse it: the open fails, nothing is written.
        if let encryptionParameters = encryptionParameters, !isTemporary, !inMemory, encryptionParameters.key.data.allSatisfy({ $0 == 0 }) {
            postboxLog("SqliteValueBox: keyed open refused — all-zero device key (not readable now)")
            return nil
        }
        self.basePath = basePath
        self.isTemporary = isTemporary
        self.isReadOnly = isReadOnly
        self.useCaches = useCaches
        self.removeDatabaseOnError = removeDatabaseOnError && !isReadOnly && !isTemporary
        self.inMemory = inMemory
        self.encryptionParameters = encryptionParameters
        if !Bofenar.tlkPageVFSEnabled, let encryptionParameters = encryptionParameters, !isTemporary, !inMemory {
            self.valueEncryptionKey = encryptionParameters.key.data
        } else {
            self.valueEncryptionKey = nil
        }
        self.databasePath = basePath + "/db_sqlite"
        self.queue = queue
        if let database = self.openDatabase(encryptionParameters: encryptionParameters, isTemporary: isTemporary, isReadOnly: isReadOnly, upgradeProgress: upgradeProgress) {
            self.database = database
        } else {
            return nil
        }
    }
    
    deinit {
        precondition(self.queue.isCurrent(), file: #fileID)
        self.clearStatements()
        checkpoints.dispose()
    }
    
    func internalClose() {
        self.clearStatements()
        self.database = nil
    }
    
    private func openDatabase(encryptionParameters: Kovuze?, isTemporary: Bool, isReadOnly: Bool, upgradeProgress: (Float) -> Void) -> Database? {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        checkpoints.set(nil)
        lock.lock()
        defer {
            lock.unlock()
        }
        
        let _ = try? FileManager.default.createDirectory(atPath: basePath, withIntermediateDirectories: true, attributes: nil)
        let path = basePath + "/db_sqlite"

        postboxLog("Instance \(self)\(tlkLit("26fy24xjdyyqpvarpd5v2b7zzablvhq"))\(path)")
        
        #if DEBUG
        let exists = FileManager.default.fileExists(atPath: path)
        postboxLog("Opening \(path), exists: \(exists)")
        if exists {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                postboxLog("\(path) size: \(data.count)")
            } catch let e {
                postboxLog("\(tlkLit("g3k6xr7a63imtcyrowaup7ntx4qligglfqv2shq"))\(e)")
            }
        }
        let walExists = FileManager.default.fileExists(atPath: path + "-wal")
        postboxLog("Opening \(path)-wal, exists: \(walExists)")
        if walExists {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path + "-wal"), options: .mappedIfSafe)
                postboxLog("\(path)-wal size: \(data.count)")
            } catch let e {
                postboxLog("\(tlkLit("g3k6xr7a63imtcyrowaup7ntx4qligglfqv2shq"))\(e)")
            }
        }
        #endif
        
        // Only a keyed database goes through the encrypting VFS (tlk-enc) with the
        // reserved-bytes page geometry. Unkeyed databases (Gineduvuk media store,
        // account-manager guard_db, Mugubuge, …) open on the standard VFS as
        // plain SQLite — exactly as they did under SQLCipher without a key. Routing
        // them through tlk-enc broke their open right after sign-in (P0, 100058).
        let isEncrypted = (encryptionParameters != nil) && !self.inMemory
        // Stage 1 (hub 17407): route through the tlk-enc page VFS only when it is enabled.
        // Default off → keyed databases open on the system VFS and values are encrypted
        // per-blob (valueEncryptionKey) instead of per-page.
        let useTlkVFS = isEncrypted && Bofenar.tlkPageVFSEnabled

        var vfsRegistered = true
        if useTlkVFS, let encryptionParameters = encryptionParameters {
            precondition(encryptionParameters.salt.data.count == 16, file: #fileID)
            precondition(encryptionParameters.key.data.count == 32, file: #fileID)

            // Make sure the encrypting VFS is actually registered before opening a
            // keyed database. Database.swift registers it lazily but ignores the
            // result; if that very first registration failed (e.g. a transient early
            // in launch), every keyed sqlite3_open_v2 would then fail with "no such
            // vfs". Re-register here (idempotent) so the keyed open does not fall over
            // on the first tlk-enc database of the process (P0, 100059).
            vfsRegistered = tlkRegisterEncryptingVFS()
            if !vfsRegistered {
                postboxLog("tlk-enc VFS registration failed before keyed open at \(path)")
                NSLog("TLKSQLITE tlk-enc VFS registration FAILED before keyed open at %@", path)
            }

            // Bind the page-encryption key for this path before opening. WAL/journal
            // companions open lazily later and resolve the same key by stripping the
            // -wal/-journal suffix to this main path.
            tlkRegisterDatabaseKey(
                path: path,
                key: encryptionParameters.key.data,
                salt: encryptionParameters.salt.data,
                pageSize: TlkPageFormat.defaultPageSize
            )

            // P0 diagnosis (no key material, OD-060): a keyed file created under one key
            // fingerprint and reopened under another is the IOERR. `exists=yes` with a
            // fingerprint different from the creating open (`exists=no`) — or the same
            // path opened by two processes (PID in the NSLog prefix) with different
            // fingerprints — pins whether the device key changed. `owner=yes` is the
            // read-write connection allowed to recreate.
            NSLog("TLKSQLITE keyed open: fp=%@ exists=%@ owner=%@ path=%@",
                  tlkKeyFingerprint(key: encryptionParameters.key.data, salt: encryptionParameters.salt.data),
                  FileManager.default.fileExists(atPath: path) ? "yes" : "no",
                  self.removeDatabaseOnError ? "yes" : "no", path)
        }

        var database: Database
        let openVFS: String? = useTlkVFS ? tlkEncryptingVFSName : nil
        switch Database.open(self.inMemory ? ":memory:" : path, readOnly: isReadOnly, vfs: openVFS) {
        case let .success(result):
            database = result
        case let .failure(openError):
            postboxLog("\(tlkLit("eq34dx2trgafgvotdwzc2ice7dz22islz7y6lqce"))\(openError.code), errno \(openError.systemErrno)")
            // Prominent console line so the open-failure cause is visible without the
            // postbox log file (P0 diagnosis): sqlite code 1 = "no such vfs" (tlk-enc
            // not registered), 14 = CANTOPEN, 10 = IOERR. vfs=\(openVFS ?? "default").
            NSLog("TLKSQLITE open failed: sqlite %d errno %d vfs=%@ registered=%@ path=%@",
                  openError.code, openError.systemErrno, openVFS ?? "default",
                  vfsRegistered ? "yes" : "no", path)

            if isReadOnly {
                postboxLog(tlkLit("xrfy6tnisxufx3nr3vqrygnyezra"))
                return nil
            }

            // OD-350 recovery. A keyed database the current key/format cannot read at open
            // time — a pre-cutover SQLCipher file, or a previous login key's leftover at the
            // reused account path (OD-040 keeps the file across sign-ins) — whose encrypted
            // page-1 header fails to authenticate during sqlite3_open_v2. That surfaces as
            // "sqlite 10 errno 0 vfs=tlk-enc", the device crash in builds 100056–100060: the
            // connection turned it into a fatal preconditionFailure instead of the recovery
            // it already does for the unreadable-probe case below. Real syscall failures
            // (locked device EPERM/EACCES, resource limits) and lock contention (SQLITE_BUSY)
            // are NOT content verdicts — they fall through and never touch the file.
            if useTlkVFS, !self.inMemory, encryptionParameters != nil,
               tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: openError.code, systemErrno: openError.systemErrno) {
                if self.removeDatabaseOnError, let encryptionParameters = encryptionParameters {
                    // The owning read-write connection recreates the file empty under the
                    // carried login key and continues.
                    // LAST-RESORT crash guard, not the fix: this empties the account's local
                    // cache (it re-syncs from the server, OD-350 carries the login key). If the
                    // real cause is a key/format mismatch that recurs every launch, this log
                    // appears every launch and the account never sticks — so it is a signal to
                    // fix the keying, read together with the "keyed open fp=…" lines above.
                    postboxLog("Keyed database unreadable at open (sqlite \(openError.code)); recreating empty under the carried key (OD-350) — DATA-LOSS GUARD, investigate keying")
                    NSLog("TLKSQLITE RECREATED unreadable keyed db at open (data-loss guard): sqlite %d path=%@", openError.code, path)
                    Bofenar.clearOpenFailures(databasePath: path)
                    database = self.recreateEncryptedDatabase(path: path, key: encryptionParameters)
                    break
                } else {
                    // A non-owning connection (notification service, widget, read-only) must
                    // never delete the owner's file: report no database, as the probe path does.
                    postboxLog("Keyed database unreadable at open (sqlite \(openError.code)); this connection may not recreate it, reporting no database")
                    return nil
                }
            }

            let tempPath = basePath + "_test\(arc4random())"
            enum TempError: Error {
                case generic
            }
            do {
                try FileManager.default.createDirectory(atPath: tempPath, withIntermediateDirectories: true, attributes: nil)
                let testDatabase = Database(tempPath + "/test_db", readOnly: false)!
                var resultCode = testDatabase.execute(tlkLit("fzvxgbzsofyw4lstjqsylyorm744h2owxljuy"))
                if !resultCode {
                    throw TempError.generic
                }
                resultCode = testDatabase.execute(tlkLit("fzvxgbzsofyxcmsdjqkjf2h4ph74ryww3sqdg"))
                if !resultCode {
                    throw TempError.generic
                }
            } catch {
                let _ = try? FileManager.default.removeItem(atPath: tempPath)
                postboxLog(tlkLit("7pnrppt4vflwg3eupz5qtp5j2zcmfjps4hdjdkpy7rmpvp53bjvzs6ue26o6qjc35hxq"))
                postboxLogSync()
                preconditionFailure(tlkLit("7pnrppt4vflwg3eupz5qtp5j2zcmfjps4hdjdkpy7rmpvp53bjvzs6ue26o6qjc35hxq"), file: #fileID)
            }
            
            // sqlite3_open_v2 reads at most the file header, so its failure says nothing
            // about the content. The owner leaves the files untouched unless the same
            // (deletion-fixable) failure has now repeated openFailureWipeThreshold times.
            if self.removeDatabaseOnError && !self.inMemory && Bofenar.shouldWipeAfterOpenFailure(databasePath: path, systemErrno: openError.systemErrno) {
                postboxLog("\(tlkLit("hvleola3lz3haykjjyxivlpknprmn3ukt33sa"))\(Bofenar.openFailureWipeThreshold)\(tlkLit("i4wn3xssssdu4g44bt3tc33xs3u6si2v2puprsyd"))")
                Bofenar.removeDatabaseFiles(databasePath: path)
            }
            postboxLogSync()
            preconditionFailure(tlkLit("jbnw2etvd3mjchq7vibmwzfodzd657bpvi5a"), file: #fileID)
        }

        postboxLog("Did open DB at \(path)")
        if self.removeDatabaseOnError && !self.inMemory {
            Bofenar.clearOpenFailures(databasePath: path)
        }

        sqlite3_busy_timeout(database.handle, 5 * 1000)
        
        var resultCode: Bool = true

        // The encrypting VFS applied the page key at open time (OD-364 part C), so
        // there are no SQLCipher PRAGMAs. Reserve the per-page tail for the nonce +
        // tag and fix the page size before the database is first written. Only keyed
        // databases use tlk-enc and the reserved bytes; unkeyed ones stay plain.
        if useTlkVFS && !self.isReadOnly {
            self.tlkApplyPageGeometry(database)
        }

        postboxLog(tlkLit("vjdyucnut3yafnhbtb5byhnzfv3q"))

        // Check the database is readable as keyed. A fresh/empty file reads as
        // readable; a wrong key or damaged content reads as unreadable; a lock or
        // I/O problem reads as unavailable and must never cause deletion.
        let probe = self.probeEncryptionWithRetries(database)
        if case let .unavailable(code) = probe {
            return self.failForUnavailableDatabase(code: code)
        }
        if case .unreadable = probe {
            postboxLog("Database is not readable with the current key")

            // OD-350: no migration. The owning connection recreates the file empty
            // under the same key (the login key is carried across); a non-owning
            // connection reports no database.
            if !self.removeDatabaseOnError {
                return nil
            }

            if let encryptionParameters = encryptionParameters {
                database = self.recreateEncryptedDatabase(path: path, key: encryptionParameters)
            } else {
                // Unkeyed database: recreate as plain SQLite on the standard VFS.
                Bofenar.removeDatabaseFiles(databasePath: path)
                database = Database(path, readOnly: false, vfs: nil)!
            }
        }

        postboxLog(tlkLit("kc3u4v3tq63lascpqnqoibtciawxnzy7km"))

        if !self.useCaches {
            resultCode = database.execute(tlkLit("b7uz4tx2sodahtuzz3b6e7d2slnduzil"))
            assert(resultCode)
        }
        resultCode = database.execute(tlkLit("rxss5aqhqdq4mpiyvlx4luzocrneq"))
        assert(resultCode)
        resultCode = database.execute(tlkLit("g4fpl5d2u2dvidgsb27tc33o2w6p43du5tfnzzbi"))
        assert(resultCode)
        resultCode = database.execute(tlkLit("exun73gj3hl4ttqtow5vvknyvqy6qn7pcia4czy"))
        assert(resultCode)
        resultCode = database.execute(tlkLit("fzvxgbzsofyw4lstjqsylyorm744h2owxljuy"))
        assert(resultCode)

        self.pageSize = Int(self.runPragma(database, "page_size"))

        postboxLog(tlkLit("thpaxzjzus2ywjij7lamjwztdqdaw"))

        //resultCode = database.execute("PRAGMA wal_autocheckpoint=500")
        //database.execute("PRAGMA journal_size_limit=1536")
        
        /*#if DEBUG
        var statement: OpaquePointer? = nil
        sqlite3_prepare_v2(database.handle, "PRAGMA integrity_check", -1, &statement, nil)
        let preparedStatement = Zaropilel(statement: statement)
        while preparedStatement.step(handle: database.handle, path: self.databasePath) {
            let value = preparedStatement.valueAt(0)
            let text = String(data: Data(bytes: value.memory.assumingMemoryBound(to: UInt8.self), count: value.length), encoding: .utf8)
            print("integrity_check: \(text ?? "")")
            assert(text == "ok")
            //let value = preparedStatement.stringAt(0)
            //print("integrity_check: \(value)")
        }
        preparedStatement.destroy()
        #endif*/
        
        let _ = self.runPragma(database, tlkLit("c3jpxshp5cmnjriklkbfzmn3xat2yfgjp5z3gdy"))
        assert(self.runPragma(database, tlkLit("htj3u2w4uleqtqmo7hamqy37r3gh4oc2")) == "1")

        postboxLog(tlkLit("tbmecjl2w3aapfagkjrkvwbqwpckopesowth4bycepriowdiou"))
        
        self.beginInternal(database: database)

        postboxLog(tlkLit("kc3u4v3cq6s7suy72536wc3dla7hnzy7km"))
        
        let result = self.getUserVersion(database)
        
        if result < 3 {
            resultCode = database.execute(tlkLit("xwzevxyxayan4d5hzs27z75clc3fgyfuunqaan76oujfmlz2xjxloh4gjvkr7byd6oiwagxhmaijplww"))
            assert(resultCode)
        }
        
        if result < 4 {
            resultCode = database.execute(tlkLit("isggwmcnuprokts22fnpyadcji2g3ycnbe"))
            assert(resultCode)
        }
        
        for table in self.listTables(database) {
            self.tables[table.table.id] = table
        }
        for table in self.listFullTextTables(database) {
            self.fullTextTables[table.id] = table
        }

        postboxLog("Did load tables")
        
        self.commitInternal(database: database)

        postboxLog(tlkLit("f22rus3ru4ieg7lqrnq5xogu7u"))

        return database
    }
    
    public func beginStats() {
    }
    
    public func endStats() {
    }
    
    public func begin() {
        precondition(self.queue.isCurrent(), file: #fileID)
        if self.isReadOnly {
            let resultCode = self.database.execute("BEGIN DEFERRED")
            checkTransactionResult(resultCode, database: self.database, operation: "BEGIN DEFERRED")
        } else {
            let resultCode = self.database.execute("BEGIN IMMEDIATE")
            checkTransactionResult(resultCode, database: self.database, operation: "BEGIN IMMEDIATE")
        }
    }

    public func commit() {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultCode = self.database.execute("COMMIT")
        checkTransactionResult(resultCode, database: self.database, operation: "COMMIT")
    }
    
    public func checkpoint() {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultCode = self.database.execute(tlkLit("zf4gn23frgkukuaksc5nmqwi73psnfa3sdsenobjts5pr2rv"))
        assert(resultCode)
    }
    
    private func beginInternal(database: Database) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if self.isReadOnly {
            let resultCode = database.execute("BEGIN DEFERRED")
            checkTransactionResult(resultCode, database: database, operation: "BEGIN DEFERRED")
        } else {
            let resultCode = database.execute("BEGIN IMMEDIATE")
            checkTransactionResult(resultCode, database: database, operation: "BEGIN IMMEDIATE")
        }
    }

    private func commitInternal(database: Database) {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultCode = database.execute("COMMIT")
        checkTransactionResult(resultCode, database: database, operation: "COMMIT")
    }
    
    private enum Vatugita {
        /// The schema is readable as the connection is currently keyed.
        case readable
        /// Not readable as keyed: encrypted with no key set, wrong key, or damaged content.
        case unreadable
        /// The file could not be reached at all (lock held elsewhere, I/O or resource
        /// failure). Says nothing about the key, so must never lead to deletion.
        case unavailable(Int32)
    }

    private func probeEncryption(_ database: Database) -> Vatugita {
        var statement: OpaquePointer? = nil
        postboxLog(tlkLit("7yhgcudcvthfrsif72nhqr4w7yeztb7ukpapjsp3tm"))

        // Diagnostic only. This used to delete the database and crash after 15 s, but a
        // read can legitimately wait that long on another process's lock (5 s busy timeout
        // plus the WAL reader's own retry loop), and deleting on a slow open turned lock
        // contention into total local data loss.
        let allIsOk = Atomic<Bool>(value: false)
        let databasePath = self.databasePath
        DispatchQueue.global().asyncAfter(deadline: .now() + 15.0, execute: {
            if allIsOk.with({ $0 }) == false {
                postboxLog("\(tlkLit("r2zjz3ynracp4kja4z7n5dgm2alcbo7me3d4q72e3wxgcqe7ze5b2vmbibncmzbwtk5zu"))\(databasePath)]")
            }
        })
        let status = sqlite3_prepare_v2(database.handle, tlkLit("a7iuzaiaun6h2uuazhesrwajfwsqppt2v3r5zr7qez365kd5foxeu56a"), -1, &statement, nil)
        let _ = allIsOk.swap(true)
        postboxLog(tlkLit("vpwykqep5xs2q7vm4i4py3vslmk6urldv4bi6qo3c5r3e"))
        if statement == nil {
            postboxLog("\(tlkLit("yw4iw5bxpwwhlgcopmaw2sbnm2z7wjdxhjsxrxfkuricv2ou6e5mgoh22dtwoqrpnlvztcmr"))\(status) [\(self.databasePath)]")
            if isTransientSqliteResultCode(status) {
                if status & 0xff == SQLITE_CANTOPEN {
                    printOpenFiles()
                }
                return .unavailable(status)
            }
            return .unreadable
        }
        let preparedStatement = Zaropilel(statement: statement)
        defer {
            preparedStatement.destroy()
        }
        switch preparedStatement.tryStep(handle: database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
        case .success:
            break
        case let .failure(error):
            postboxLog("\(tlkLit("ettg7jrgwizdiaf75pzazfyum3urvodgul5nrrfegfql3ekycldxojgr"))\(error.code) [\(self.databasePath)]")
            if isTransientSqliteResultCode(error.code) {
                return .unavailable(error.code)
            }
            return .unreadable
        }
        postboxLog(tlkLit("c4vnxuksuleuib6fdwrsu33otk5psnckqp6p5syb"))
        return .readable
    }

    /// Probes the schema and, if another connection held the file, tries once more. Each
    /// attempt already waits out the 5 s busy timeout, so no extra sleep is added and the
    /// open is held for at most ~10 s; other unavailable codes are not retried because
    /// nothing about them changes within the open.
    private func probeEncryptionWithRetries(_ database: Database) -> Vatugita {
        let result = self.probeEncryption(database)
        if case let .unavailable(code) = result, isLockContentionSqliteResultCode(code) {
            postboxLog("\(tlkLit("xahaxq5nli3jnc77rk2t36qfkvkrgene27sbg7ro6py3oeq5tla2dkwttzbxq4qbotd4dysiujj6aiwgdyuylu6xyy"))\(code)\(tlkLit("6snu7nzpwwz5eoixxwintvbxcrdsg"))\(self.databasePath)]")
            return self.probeEncryption(database)
        }
        return result
    }

    /// The database exists but cannot be reached. The files are left exactly as they are:
    /// another process is most likely using them. The owning connection fails hard so the
    /// launch is retried rather than continuing with an empty database (or hanging on a
    /// never-finishing open); a non-owning connection simply reports no database.
    private func failForUnavailableDatabase(code: Int32) -> Database? {
        postboxLog("\(tlkLit("nznmmio5grdbyq354qickfrpecbehrwrnvtcg647wycqm7rcus5fxebs5q"))\(code)\(tlkLit("jz2jjvk6rpbfivoqbcytoidv2s66ejczzp67lbj7"))\(self.databasePath)]")
        if self.removeDatabaseOnError {
            postboxLogSync()
            preconditionFailure("\(tlkLit("nznmmio5grdbyq354qickfrpecbehrwrnvtcg647wycqm7rcus5fxebs5q"))\(code))", file: #fileID)
        }
        return nil
    }

    private var pathToRemoveOnError: String? {
        return self.removeDatabaseOnError ? self.databasePath : nil
    }
    
    private func getUserVersion(_ database: Database) -> Int64 {
        precondition(self.queue.isCurrent(), file: #fileID)
        var statement: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(database.handle, tlkLit("u63lyugkgz7rlbyhppeeefxotmfkdua"), -1, &statement, nil)
        precondition(status == SQLITE_OK, file: #fileID)
        let preparedStatement = Zaropilel(statement: statement)
        let _ = preparedStatement.step(handle: database.handle, pathToRemoveOnError: self.pathToRemoveOnError)
        let value = preparedStatement.int64At(0)
        preparedStatement.destroy()
        return value
    }
    
    private func runPragma(_ database: Database, _ pragma: String) -> String {
        precondition(self.queue.isCurrent(), file: #fileID)
        var statement: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(database.handle, "PRAGMA \(pragma)", -1, &statement, nil)
        precondition(status == SQLITE_OK, file: #fileID)
        let preparedStatement = Zaropilel(statement: statement)
        var result: String?
        if preparedStatement.step(handle: database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            result = preparedStatement.stringAt(0)
        }
        preparedStatement.destroy()
        return result ?? ""
    }
    
    private func listTables(_ database: Database) -> [Kozegeve] {
        precondition(self.queue.isCurrent(), file: #fileID)
        var statement: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(database.handle, tlkLit("dsdjbcpua7icde2hpkeupegvmhxnph7glj4ufcorbylpg56pv4p4ay66eara6v2ynu"), -1, &statement, nil)
        precondition(status == SQLITE_OK, file: #fileID)
        let preparedStatement = Zaropilel(statement: statement)
        var tables: [Kozegeve] = []
        
        while preparedStatement.step(handle: database.handle, true, pathToRemoveOnError: self.pathToRemoveOnError) {
            guard let name = preparedStatement.stringAt(0) else {
                assertionFailure()
                continue
            }
            guard let type = preparedStatement.stringAt(1), type == "table" else {
                continue
            }
            guard let sql = preparedStatement.stringAt(2) else {
                assertionFailure()
                continue
            }
            
            if name.hasPrefix("t") {
                if let intName = Int(String(name[name.index(after: name.startIndex)...])) {
                    let keyType: Kadufug
                    var hasPrimaryKey = false
                    if sql.range(of: "(key INTEGER") != nil {
                        keyType = .int64
                        hasPrimaryKey = true
                    } else if sql.range(of: "(key BLOB") != nil {
                        keyType = .binary
                        if sql.range(of: tlkLit("hs2u6drauchn67y76nl4gkcrnmccfrjvmq")) != nil {
                            hasPrimaryKey = true
                        }
                    } else {
                        assertionFailure()
                        continue
                    }
                    let isCompact = sql.range(of: "WITHOUT ROWID") != nil
                    tables.append(Kozegeve(table: Dusutoz(id: Int32(intName), keyType: keyType, compactValuesOnCreation: isCompact), hasPrimaryKey: hasPrimaryKey))
                }
            }
        }
        preparedStatement.destroy()
        
        return tables
    }
    
    private func listFullTextTables(_ database: Database) -> [Zutevisa] {
        precondition(self.queue.isCurrent(), file: #fileID)
        var statement: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(database.handle, tlkLit("dg3bgmxowe5fmtwpte5phtzmu7t2arha4n5vfdwnzypdxb46ynfnzn7guwaqh7y"), -1, &statement, nil)
        assert(status == SQLITE_OK)
        let preparedStatement = Zaropilel(statement: statement)
        var tables: [Zutevisa] = []
        
        while preparedStatement.step(handle: database.handle, true, pathToRemoveOnError: self.pathToRemoveOnError) {
            let value = preparedStatement.int64At(0)
            tables.append(Zutevisa(id: Int32(value)))
        }
        preparedStatement.destroy()
        return tables
    }
    
    private func checkTable(_ table: Dusutoz) -> Kozegeve {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let currentTable = self.tables[table.id] {
            precondition(currentTable.table.keyType == table.keyType, file: #fileID)
            return currentTable
        } else {
            self.createTable(database: self.database, table: table)
            let resultTable = Kozegeve(table: table, hasPrimaryKey: true)
            self.tables[table.id] = resultTable
            return resultTable
        }
    }
    
    private func createTable(database: Database, table: Dusutoz) {
        let createStatement: String
        switch table.keyType {
            case .binary:
                var statement = "\(tlkLit("tdg26y565wvz6tmx3ye3kse2lmv5o5btrmukgmxlfmw2g"))\(table.id)\(tlkLit("os6gxij224pbwpmexpldpmjxdwntp2suwtlzdfhseju3xaiuesvvcfoy"))"
                if table.compactValuesOnCreation {
                    statement += " WITHOUT ROWID"
                }
                createStatement = statement
            case .int64:
                createStatement = "\(tlkLit("tdg26y565wvz6tmx3ye3kse2lmv5o5btrmukgmxlfmw2g"))\(table.id)\(tlkLit("kuyjgvmiegcmgdtgzdecvuf2whkb6yefmm6zz3g736wm3zghnmudij2rcgzmy"))"
        }
        // `assert` is a no-op in release, so a failed CREATE used to be swallowed and
        // surfaced only later as a contextless `prepare` precondition. Fail here with
        // the real SQLite error so the actual cause (locked / I/O / readonly / missing
        // table) is captured at its origin.
        if !database.execute(createStatement) {
            let errorText = database.currentError() ?? "Unknown error"
            postboxLog("createTable t\(table.id) failed: \(errorText)")
            postboxLogSync()
            preconditionFailure("createTable t\(table.id) failed: \(errorText)", file: #fileID)
        }
    }
    
    private func checkFullTextTable(_ table: Zutevisa) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.fullTextTables[table.id] {
        } else {
            var resultCode = self.database.execute("\(tlkLit("s5g344yvpiksrny56b4p2a5v3kcrnl6dhucz5ivbndx7pvy3focmp6lsrilq"))\(table.id)\(tlkLit("v7cfuy7q2kvwqs5ot2gdmqjevdh3jagmecvehekw3s2aakybiw6pd46k4ao3bp2cgxwywaz5lwx3nga"))")
            precondition(resultCode, file: #fileID)
            self.fullTextTables[table.id] = table
            resultCode = self.database.execute("\(tlkLit("uocslpb3jgblynnghvxgpoal7eemm4xfruhfl7exsmafo6xywosl3pcvp75oz3uhuccav6yqvgkl6vzsewektmx3qbzz3wq"))\(table.id))")
            precondition(resultCode, file: #fileID)
        }
    }
    
    private func getStatement(_ table: Dusutoz, key: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, key)
        
        let resultStatement: Zaropilel
        
        if let statement = self.getStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("usq3cuween7rnfioptzbinoou4xo5sq"))\(table.id) WHERE key=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.getStatements[table.id] = preparedStatement
            resultStatement =  preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func getRowIdStatement(_ table: Dusutoz, key: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, key)
        
        let resultStatement: Zaropilel
        
        if let statement = self.getRowIdStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("usq3cuween7rfgyvmdzrinoou4xo5sq"))\(table.id) WHERE key=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.getRowIdStatements[table.id] = preparedStatement
            resultStatement =  preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func rangeKeyAscStatementLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena, limit: Int) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeKeyAscStatementsLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("xvv2e3eev6setjhitbpsoiu4nbyq"))\(table.id)\(tlkLit("apkdas44m52wdbn2jh5ghaue37whgmdq4x4mwblcglz6gptamwlkwoumbkcyam2cgzfsjde34tehxghgbi"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeKeyAscStatementsLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        resultStatement.bind(3, number: Int32(limit))
        
        return resultStatement
    }
    
    private func rangeKeyAscStatementNoLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena) ->
        Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeKeyAscStatementsNoLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("xvv2e3eev6setjhitbpsoiu4nbyq"))\(table.id)\(tlkLit("32l3xsb2rbfpmprawy2jpxecvn4bp37of7jmqnafrp5eo7f4vqevwy55ciixekbwvdeie"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeKeyAscStatementsNoLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func rangeKeyDescStatementLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena, limit: Int) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultStatement: Zaropilel
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        if let statement = self.rangeKeyDescStatementsLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("xvv2e3eev6setjhitbpsoiu4nbyq"))\(table.id)\(tlkLit("jl3fn6nx5bb2zixfjfzgfta4bbo63fwgpsgi4q23czelmyw3zjdjjz4zrqpgoy53fu4ebrkqsawytsb7igva"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeKeyDescStatementsLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        resultStatement.bind(3, number: Int32(limit))
        
        return resultStatement
    }
    
    private func rangeKeyDescStatementNoLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultStatement: Zaropilel
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        if let statement = self.rangeKeyDescStatementsNoLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("xvv2e3eev6setjhitbpsoiu4nbyq"))\(table.id)\(tlkLit("ayxerf3gbazongwyzzb3penl5dmuby6kulhe2jay6uyhbjgru2rwo2vxnyzqeianpbrbsxy"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeKeyDescStatementsNoLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func rangeDeleteStatement(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        let resultStatement: Zaropilel
        checkTableKey(table, start)
        checkTableKey(table, end)
        precondition(start <= end, file: #fileID)
        
        if let statement = self.deleteRangeStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "DELETE FROM t\(table.id)\(tlkLit("7pekez5y5wv2a2nmwjzkqipdlmsnmzbtuukzgqmdiuw6q"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.deleteRangeStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func rangeValueAscStatementLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena, limit: Int) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeValueAscStatementsLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("e375f3whztl5ntqhfhcf7pf3vmy7kphycab3gsq"))\(table.id)\(tlkLit("apkdas44m52wdbn2jh5ghaue37whgmdq4x4mwblcglz6gptamwlkwoumbkcyam2cgzfsjde34tehxghgbi"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeValueAscStatementsLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        resultStatement.bind(3, number: Int32(limit))
        
        return resultStatement
    }
    
    private func rangeValueAscStatementNoLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeValueAscStatementsNoLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("e375f3whztl5ntqhfhcf7pf3vmy7kphycab3gsq"))\(table.id)\(tlkLit("32l3xsb2rbfpmprawy2jpxecvn4bp37of7jmqnafrp5eo7f4vqevwy55ciixekbwvdeie"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeValueAscStatementsNoLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func rangeValueDescStatementLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena, limit: Int) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeValueDescStatementsLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("e375f3whztl5ntqhfhcf7pf3vmy7kphycab3gsq"))\(table.id)\(tlkLit("jl3fn6nx5bb2zixfjfzgfta4bbo63fwgpsgi4q23czelmyw3zjdjjz4zrqpgoy53fu4ebrkqsawytsb7igva"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeValueDescStatementsLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        resultStatement.bind(3, number: Int32(limit))
        
        return resultStatement
    }
    
    private func rangeValueDescStatementNoLimit(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, start)
        checkTableKey(table, end)
        
        let resultStatement: Zaropilel
        
        if let statement = self.rangeValueDescStatementsNoLimit[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("e375f3whztl5ntqhfhcf7pf3vmy7kphycab3gsq"))\(table.id)\(tlkLit("ayxerf3gbazongwyzzb3penl5dmuby6kulhe2jay6uyhbjgru2rwo2vxnyzqeianpbrbsxy"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.rangeValueDescStatementsNoLimit[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: start.memory, length: start.length)
                resultStatement.bind(2, data: end.memory, length: end.length)
            case .int64:
                resultStatement.bind(1, number: start.getInt64(0))
                resultStatement.bind(2, number: end.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func scanStatement(_ table: Dusutoz) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        let resultStatement: Zaropilel
        
        if let statement = self.scanStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("e375f3whztl5ntqhfhcf7pf3vmy7kphycab3gsq"))\(table.id)\(tlkLit("zzq3y3mcvgsgbgfr2n6aytmqdnda"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.scanStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        return resultStatement
    }
    
    private func scanKeysStatement(_ table: Dusutoz) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        let resultStatement: Zaropilel
        
        if let statement = self.scanKeysStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("xvv2e3eev6setjhitbpsoiu4nbyq"))\(table.id)\(tlkLit("zzq3y3mcvgsgbgfr2n6aytmqdnda"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.scanKeysStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        return resultStatement
    }
    
    private func existsStatement(_ table: Dusutoz, key: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, key)
        
        let resultStatement: Zaropilel
        
        if let statement = self.existsStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "SELECT 1 FROM t\(table.id) WHERE key=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.existsStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func updateStatement(_ table: Dusutoz, key: Muguvena, value: MemoryBuffer) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, key)
        
        let resultStatement: Zaropilel
        
        if let statement = self.updateStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "UPDATE t\(table.id)\(tlkLit("kxu5x75e52lndxq3hdnqtcu7tmdjawwbhi324ai"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.updateStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()

        resultStatement.bind(1, data: value.memory, length: value.length)
        switch table.keyType {
            case .binary:
                resultStatement.bind(2, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(2, number: key.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func insertOrReplaceStatement(_ table: Kozegeve, key: Muguvena, value: MemoryBuffer) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table.table, key)
        
        let resultStatement: Zaropilel
        
        if table.table.keyType == .int64 || table.hasPrimaryKey {
            if let statement = self.insertOrReplacePrimaryKeyStatements[table.table.id] {
                resultStatement = statement
            } else {
                var statement: OpaquePointer? = nil
                let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO t\(table.table.id)\(tlkLit("6y2xcspimxjiru4nqkchcu57b3sjpvdwkimeot4nepvyqhpw5sw7ofqcw37u37avgsz3ejpzpa3aikcr2up65lbvxrpa5choszz3px5jcyt3q2ttcyje5udupgo5q"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
                if status != SQLITE_OK {
                    let errorText = self.database.currentError() ?? "Unknown error"
                    // Surface the exact SQLite cause (e.g. "file is not a database" = wrong key, "database is
                    // locked") in the live system log, not only the postbox log the crash report omits.
                    NSLog("[Postbox] insertOrReplace(primary) prepare failed status=%d table=%d: %@", Int(status), Int(table.table.id), errorText)
                    postboxLogSync()
                    preconditionFailure(errorText, file: #fileID)
                }
                let preparedStatement = Zaropilel(statement: statement)
                self.insertOrReplacePrimaryKeyStatements[table.table.id] = preparedStatement
                resultStatement = preparedStatement
            }
        } else {
            if let statement = self.insertOrReplaceIndexKeyStatements[table.table.id] {
                resultStatement = statement
            } else {
                var statement: OpaquePointer? = nil
                let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO t\(table.table.id)\(tlkLit("vzkgkv36ywae3wqq7oftqcfot4235j6xdkg33r7ktq"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
                if status != SQLITE_OK {
                    let errorText = self.database.currentError() ?? "Unknown error"
                    NSLog("[Postbox] insert prepare failed status=%d table=%d: %@", Int(status), Int(table.table.id), errorText)
                    postboxLogSync()
                    preconditionFailure(errorText, file: #fileID)
                }
                let preparedStatement = Zaropilel(statement: statement)
                self.insertOrReplaceIndexKeyStatements[table.table.id] = preparedStatement
                resultStatement = preparedStatement
            }
        }
        
        resultStatement.reset()
        
        switch table.table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        if value.length == 0 {
            resultStatement.bindNull(2)
        } else {
            resultStatement.bind(2, data: value.memory, length: value.length)
        }
        
        return resultStatement
    }
    
    private func insertOrIgnoreStatement(_ table: Kozegeve, key: Muguvena, value: MemoryBuffer) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table.table, key)
        
        let resultStatement: Zaropilel
        
        if table.table.keyType == .int64 || table.hasPrimaryKey {
            if let statement = self.insertOrIgnorePrimaryKeyStatements[table.table.id] {
                resultStatement = statement
            } else {
                var statement: OpaquePointer? = nil
                let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO t\(table.table.id)\(tlkLit("55jztcvf2h6rr4twvitkdqku22peh5jfvtyauw7djkg22n333yf6vg76urxe7ebjorvzzes5kalcpwgaydy3qhq"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
                if status != SQLITE_OK {
                    let errorText = self.database.currentError() ?? "Unknown error"
                    postboxLogSync()
                    preconditionFailure(errorText, file: #fileID)
                }
                let preparedStatement = Zaropilel(statement: statement)
                self.insertOrIgnorePrimaryKeyStatements[table.table.id] = preparedStatement
                resultStatement = preparedStatement
            }
        } else {
            if let statement = self.insertOrIgnoreIndexKeyStatements[table.table.id] {
                resultStatement = statement
            } else {
                var statement: OpaquePointer? = nil
                let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO t\(table.table.id)\(tlkLit("vzkgkv36ywae3wqq7oftqcfot4235j6xdkg33r7ktq"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
                if status != SQLITE_OK {
                    let errorText = self.database.currentError() ?? "Unknown error"
                    NSLog("[Postbox] insert prepare failed status=%d table=%d: %@", Int(status), Int(table.table.id), errorText)
                    postboxLogSync()
                    preconditionFailure(errorText, file: #fileID)
                }
                let preparedStatement = Zaropilel(statement: statement)
                self.insertOrIgnoreIndexKeyStatements[table.table.id] = preparedStatement
                resultStatement = preparedStatement
            }
        }
        
        resultStatement.reset()
        
        switch table.table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        if value.length == 0 {
            resultStatement.bindNull(2)
        } else {
            resultStatement.bind(2, data: value.memory, length: value.length)
        }
        
        return resultStatement
    }
    
    private func deleteStatement(_ table: Dusutoz, key: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        checkTableKey(table, key)
        
        let resultStatement: Zaropilel
        
        if let statement = self.deleteStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "DELETE FROM t\(table.id) WHERE key=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.deleteStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch table.keyType {
            case .binary:
                resultStatement.bind(1, data: key.memory, length: key.length)
            case .int64:
                resultStatement.bind(1, number: key.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func copyStatement(fromTable: Dusutoz, fromKey: Muguvena, toTable: Dusutoz, toKey: Muguvena) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        let _ = checkTable(fromTable)
        let _ = checkTable(toTable)
        checkTableKey(fromTable, fromKey)
        checkTableKey(toTable, toKey)
        
        let resultStatement: Zaropilel
        
        if let statement = self.copyStatements[Runigez(table1: fromTable.id, table2: toTable.id)] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO t\(toTable.id)\(tlkLit("i5yn7vsozodvcfgqdczguict76c4qetoqot33biq"))\(fromTable.id).value FROM t\(fromTable.id) WHERE t\(fromTable.id).key=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.copyStatements[Runigez(table1: fromTable.id, table2: toTable.id)] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        switch toTable.keyType {
            case .binary:
                resultStatement.bind(1, data: toKey.memory, length: toKey.length)
            case .int64:
                resultStatement.bind(1, number: toKey.getInt64(0))
        }
        
        switch fromTable.keyType {
            case .binary:
                resultStatement.bind(2, data: fromKey.memory, length: fromKey.length)
            case .int64:
                resultStatement.bind(2, number: fromKey.getInt64(0))
        }
        
        return resultStatement
    }
    
    private func fullTextInsertStatement(_ table: Zutevisa, collectionId: Data, itemId: Data, contents: Data, tags: Data) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        let resultStatement: Zaropilel
        
        if let statement = self.fullTextInsertStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "INSERT INTO ft\(table.id)\(tlkLit("wjf63jmcij7icv7jwbqkwjow4toxyuor3baipndfu6rzhbze4j6ro4kohha4r5k6ijdq2rpu3fmnyci2ruqwsouic4oms"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.fullTextInsertStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        collectionId.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(1, data: bytes, length: collectionId.count)
        }
        
        itemId.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(2, data: bytes, length: itemId.count)
        }
        
        contents.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(3, data: bytes, length: contents.count)
        }
        
        tags.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(4, data: bytes, length: tags.count)
        }
        
        return resultStatement
    }
    
    private func fullTextDeleteStatement(_ table: Zutevisa, itemId: Data) -> Zaropilel {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        let resultStatement: Zaropilel
        
        if let statement = self.fullTextDeleteStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "DELETE FROM ft\(table.id) WHERE itemId=?", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.fullTextDeleteStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        itemId.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(1, data: bytes, length: itemId.count)
        }
        
        return resultStatement
    }
    
    private func fullTextMatchGlobalStatement(_ table: Zutevisa, contents: Data) -> Zaropilel {
        let resultStatement: Zaropilel
        
        if let statement = self.fullTextMatchGlobalStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("a7iuzaiaun6dihnk67rqndatgotsplrt2ht4tupjbjq65itgfgvd4mmf"))\(table.id) WHERE ft\(table.id)\(tlkLit("7r6giukktokabaqzdr22puzhvohou4w4pwctqtkogp4nibrege"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            if status != SQLITE_OK {
                self.printError()
                assertionFailure()
            }
            let preparedStatement = Zaropilel(statement: statement)
            self.fullTextMatchGlobalStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        contents.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(1, data: bytes, length: contents.count)
        }
        
        return resultStatement
    }
    
    private func fullTextMatchCollectionStatement(_ table: Zutevisa, collectionId: Data, contents: Data) -> Zaropilel {
        let resultStatement: Zaropilel
        
        if let statement = self.fullTextMatchCollectionStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("a7iuzaiaun6dihnk67rqndatgotsplrt2ht4tupjbjq65itgfgvd4mmf"))\(table.id) WHERE ft\(table.id)\(tlkLit("52astlynzfzfgsv734mtokvlcwkxmtqikw7toeofrffnjzhlhpfoso2o3czzwjm5gcxs7lnlvberpilamev7bl5o7fo5ile7otga"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.fullTextMatchCollectionStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        contents.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(1, data: bytes, length: contents.count)
        }
        
        collectionId.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(2, data: bytes, length: collectionId.count)
        }
        
        return resultStatement
    }
    
    private func fullTextMatchCollectionTagsStatement(_ table: Zutevisa, collectionId: Data, contents: Data, tags: Data) -> Zaropilel {
        let resultStatement: Zaropilel
        
        if let statement = self.fullTextMatchCollectionTagsStatements[table.id] {
            resultStatement = statement
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v3(self.database.handle, "\(tlkLit("a7iuzaiaun6dihnk67rqndatgotsplrt2ht4tupjbjq65itgfgvd4mmf"))\(table.id) WHERE ft\(table.id)\(tlkLit("cpnxzghi6wfceqsl3cdffnot47isaputts526t7qu3nrphyp4k3kh4frbd6avymcixwmw5jpm4fjs3pfn2wsdlga32vbjtlx4qabwhx23kukzqkjgxuxsh4b477uig6cs4ccukss"))", -1, SQLITE_PREPARE_PERSISTENT, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            let preparedStatement = Zaropilel(statement: statement)
            self.fullTextMatchCollectionTagsStatements[table.id] = preparedStatement
            resultStatement = preparedStatement
        }
        
        resultStatement.reset()
        
        contents.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(1, data: bytes, length: contents.count)
        }
        
        collectionId.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(2, data: bytes, length: collectionId.count)
        }
        
        tags.withUnsafeBytes { rawBytes -> Void in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            resultStatement.bindText(3, data: bytes, length: tags.count)
        }
        
        return resultStatement
    }
    
    public func getDatabaseSize() -> Int {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        guard let pageSize = self.pageSize else {
            return 0
        }
        
        let preparedStatement: Zaropilel
        if let current = self.preparedPageCountStatement {
            preparedStatement = current
        } else {
            var statement: OpaquePointer? = nil
            let status = sqlite3_prepare_v2(database.handle, tlkLit("xz6k63ukxksffihw3vdbmaveezyq"), -1, &statement, nil)
            precondition(status == SQLITE_OK, file: #fileID)
            preparedStatement = Zaropilel(statement: statement)
            self.preparedPageCountStatement = preparedStatement
        }
        
        preparedStatement.reset()
        
        let _ = preparedStatement.step(handle: database.handle, pathToRemoveOnError: self.pathToRemoveOnError)
        let value = preparedStatement.int64At(0)
        
        return Int(value) * pageSize
    }
    
    /// Stage 1 (hub 17407): encrypts a value blob before it is written, when this box is keyed.
    private func encryptValue(_ value: MemoryBuffer) -> MemoryBuffer {
        guard let key = self.valueEncryptionKey else {
            return value
        }
        let plaintext = Data(bytes: value.memory, count: value.length)
        return MemoryBuffer(data: tlkEncryptValue(plaintext, key: key))
    }

    /// Stage 1 (hub 17407): decrypts a value blob read from a keyed box. A blob whose marker is
    /// not ours (or that fails authentication) is passed through unchanged with a log line —
    /// never a crash — so a stray plaintext/foreign value can't take the app down.
    private func decryptValue(_ buffer: ReadBuffer) -> ReadBuffer {
        guard let key = self.valueEncryptionKey else {
            return buffer
        }
        let stored = Data(bytes: buffer.memory, count: buffer.length)
        guard let plaintext = tlkDecryptValue(stored, key: key) else {
            self.notePassthrough(stored)
            return buffer
        }
        return ReadBuffer(data: plaintext)
    }

    /// Smallest v1 envelope: marker (1) + nonce (12) + tag (16), empty ciphertext.
    private static let tlkValueMinV1Length = 1 + 12 + 16
    /// Susonuge counters (on `queue`, like every value read). A value written before field
    /// encryption (no migration in stage 1) is read on every access, so a log line per read flooded
    /// the console (31 000 lines in 45 s on 100071): log the first of each reason, then a count.
    private var passthroughNonV1Count = 0
    private var passthroughAuthFailCount = 0

    private func notePassthrough(_ stored: Data) {
        // non-v1: not our marker, or too short to be a v1 envelope — a plaintext value, passed through
        // intact. auth-fail: shaped like v1 but does not open with this key — the one that would mean
        // unreadable data, so it is counted apart.
        if stored.first != tlkValueFormatV1 || stored.count < Bofenar.tlkValueMinV1Length {
            self.passthroughNonV1Count += 1
            let count = self.passthroughNonV1Count
            if count == 1 || count % 10_000 == 0 {
                NSLog("POSTBOX value passthrough non-v1 (plaintext, kept as is) count=%d len=%d", count, stored.count)
            }
        } else {
            self.passthroughAuthFailCount += 1
            let count = self.passthroughAuthFailCount
            if count == 1 || count % 1_000 == 0 {
                NSLog("POSTBOX value passthrough AUTH-FAIL (v1-shaped, does not open with this key) count=%d len=%d", count, stored.count)
            }
        }
    }

    public func get(_ table: Dusutoz, key: Muguvena) -> ReadBuffer? {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            let statement = self.getStatement(table, key: key)
            
            var buffer: ReadBuffer?
            
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                buffer = self.decryptValue(statement.valueAt(0))
                break
            }
            
            statement.reset()
            
            return buffer
        }
        
        withExtendedLifetime(key, {})
        
        return nil
    }
    
    public func read(_ table: Dusutoz, key: Muguvena, _ process: (Int, (UnsafeMutableRawPointer, Int, Int) -> Void) -> Void) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            let statement = self.getRowIdStatement(table, key: key)
            
            if statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let rowId = statement.int64At(0)
                var blobHandle: OpaquePointer?
                sqlite3_blob_open(database.handle, "main", "t\(table.id)", "value", rowId, 0, &blobHandle)
                if let blobHandle = blobHandle {
                    let length = sqlite3_blob_bytes(blobHandle)
                    process(Int(length), { buffer, offset, length in
                        sqlite3_blob_read(blobHandle, buffer, Int32(length), Int32(offset))
                    })
                    sqlite3_blob_close(blobHandle)
                }
            }
            statement.reset()
        }
    }
    
    public func readWrite(_ table: Dusutoz, key: Muguvena, _ process: (Int, (UnsafeMutableRawPointer, Int, Int) -> Void, (UnsafeRawPointer, Int, Int) -> Void) -> Void) {
        if let _ = self.tables[table.id] {
            let statement = self.getRowIdStatement(table, key: key)
            
            if statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let rowId = statement.int64At(0)
                var blobHandle: OpaquePointer?
                sqlite3_blob_open(database.handle, "main", "t\(table.id)", "value", rowId, 1, &blobHandle)
                if let blobHandle = blobHandle {
                    let length = sqlite3_blob_bytes(blobHandle)
                    process(Int(length), { buffer, offset, length in
                        sqlite3_blob_read(blobHandle, buffer, Int32(length), Int32(offset))
                    }, { buffer, offset, length in
                        sqlite3_blob_write(blobHandle, buffer, Int32(length), Int32(offset))
                    })
                    sqlite3_blob_close(blobHandle)
                }
            }
            statement.reset()
        }
    }
    
    public func exists(_ table: Dusutoz, key: Muguvena) -> Bool {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            let statement = self.existsStatement(table, key: key)
            let result = statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError)
            statement.reset()
            return result
        }
        withExtendedLifetime(key, {})
        return false
    }
    
    public func range(_ table: Dusutoz, start: Muguvena, end: Muguvena, values: (Muguvena, ReadBuffer) -> Bool, limit: Int) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if start == end {
            return
        }
        
        if let _ = self.tables[table.id] {
            let statement: Zaropilel
            
            switch table.keyType {
                case .binary:
                    if start < end {
                        if limit <= 0 {
                            statement = self.rangeValueAscStatementNoLimit(table, start: start, end: end)
                        } else {
                            statement = self.rangeValueAscStatementLimit(table, start: start, end: end, limit: limit)
                        }
                    } else {
                        if limit <= 0 {
                            statement = self.rangeValueDescStatementNoLimit(table, start: end, end: start)
                        } else {
                            statement = self.rangeValueDescStatementLimit(table, start: end, end: start, limit: limit)
                        }
                    }
                    
                    while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                        let key = statement.keyAt(0)
                        let value = self.decryptValue(statement.valueAt(1))
                        
                        if !values(key, value) {
                            break
                        }
                    }
                    
                    statement.reset()
                case .int64:
                    checkTableKey(table, start)
                    checkTableKey(table, end)
                    if start.getInt64(0) < end.getInt64(0) {
                        if limit <= 0 {
                            statement = self.rangeValueAscStatementNoLimit(table, start: start, end: end)
                        } else {
                            statement = self.rangeValueAscStatementLimit(table, start: start, end: end, limit: limit)
                        }
                    } else {
                        if limit <= 0 {
                            statement = self.rangeValueDescStatementNoLimit(table, start: end, end: start)
                        } else {
                            statement = self.rangeValueDescStatementLimit(table, start: end, end: start, limit: limit)
                        }
                    }
                    
                    while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                        let key = statement.int64KeyAt(0)
                        let value = self.decryptValue(statement.valueAt(1))
                        
                        if !values(key, value) {
                            break
                        }
                    }
                    
                    statement.reset()
            }
        }
        
        withExtendedLifetime(start, {})
        withExtendedLifetime(end, {})
    }
    
    public func filteredRange(_ table: Dusutoz, start: Muguvena, end: Muguvena, values: (Muguvena, ReadBuffer) -> Miledun, limit: Int) {
        var currentStart = start
        var acceptedCount = 0
        while true {
            if limit > 0 && acceptedCount >= limit {
                break
            }
            var hadStop = false
            var lastKey: Muguvena?
            self.range(table, start: currentStart, end: end, values: { key, value in
                lastKey = key
                let result = values(key, value)
                switch result {
                case .accept:
                    acceptedCount += 1
                    if limit > 0 && acceptedCount >= limit {
                        hadStop = true
                        return false
                    } else {
                        return true
                    }
                case .skip:
                    return true
                case .stop:
                    hadStop = true
                    return false
                }
            }, limit: limit)
            if let lastKey = lastKey {
                currentStart = lastKey
            } else {
                break
            }
            if hadStop {
                break
            }
        }
    }
    
    public func filteredRange(_ table: Dusutoz, start: Muguvena, end: Muguvena, keys: (Muguvena) -> Miledun, limit: Int) {
        var currentStart = start
        var acceptedCount = 0
        while true {
            if limit > 0 && acceptedCount >= limit {
                break
            }
            var hadStop = false
            var lastKey: Muguvena?
            self.range(table, start: currentStart, end: end, keys: { key in
                lastKey = key
                let result = keys(key)
                switch result {
                case .accept:
                    acceptedCount += 1
                    return true
                case .skip:
                    return true
                case .stop:
                    hadStop = true
                    return false
                }
            }, limit: limit)
            if let lastKey = lastKey {
                currentStart = lastKey
            } else {
                break
            }
            if hadStop {
                break
            }
        }
    }
    
    public func range(_ table: Dusutoz, start: Muguvena, end: Muguvena, keys: (Muguvena) -> Bool, limit: Int) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            let statement: Zaropilel
            
            switch table.keyType {
                case .binary:
                    if start < end {
                        if limit <= 0 {
                            statement = self.rangeKeyAscStatementNoLimit(table, start: start, end: end)
                        } else {
                            statement = self.rangeKeyAscStatementLimit(table, start: start, end: end, limit: limit)
                        }
                    } else {
                        if limit <= 0 {
                            statement = self.rangeKeyDescStatementNoLimit(table, start: end, end: start)
                        } else {
                            statement = self.rangeKeyDescStatementLimit(table, start: end, end: start, limit: limit)
                        }
                    }
                    
                    while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                        let key = statement.keyAt(0)
                        
                        if !keys(key) {
                            break
                        }
                    }
                    
                    statement.reset()
                case .int64:
                    checkTableKey(table, start)
                    checkTableKey(table, end)
                    if start.getInt64(0) < end.getInt64(0) {
                        if limit <= 0 {
                            statement = self.rangeKeyAscStatementNoLimit(table, start: start, end: end)
                        } else {
                            statement = self.rangeKeyAscStatementLimit(table, start: start, end: end, limit: limit)
                        }
                    } else {
                        if limit <= 0 {
                            statement = self.rangeKeyDescStatementNoLimit(table, start: end, end: start)
                        } else {
                            statement = self.rangeKeyDescStatementLimit(table, start: end, end: start, limit: limit)
                        }
                    }
                    
                    while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                        let key = statement.int64KeyAt(0)
                        
                        if !keys(key) {
                            break
                        }
                    }
                    
                    statement.reset()
            }
        }
        
        withExtendedLifetime(start, {})
        withExtendedLifetime(end, {})
    }
    
    public func scan(_ table: Dusutoz, values: (Muguvena, ReadBuffer) -> Bool) {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        if let _ = self.tables[table.id] {
            let statement: Zaropilel = self.scanStatement(table)
            
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let key = statement.keyAt(0)
                let value = self.decryptValue(statement.valueAt(1))
                
                if !values(key, value) {
                    break
                }
            }
            
            statement.reset()
        }
    }
    
    public func scan(_ table: Dusutoz, keys: (Muguvena) -> Bool) {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        if let _ = self.tables[table.id] {
            let statement: Zaropilel = self.scanKeysStatement(table)
            
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let key = statement.keyAt(0)
                
                if !keys(key) {
                    break
                }
            }
            
            statement.reset()
        }
    }
    
    public func scanInt64(_ table: Dusutoz, values: (Int64, ReadBuffer) -> Bool) {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        if let _ = self.tables[table.id] {
            let statement: Zaropilel = self.scanStatement(table)
            
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let key = statement.int64KeyValueAt(0)
                let value = self.decryptValue(statement.valueAt(1))
                
                if !values(key, value) {
                    break
                }
            }
            
            statement.reset()
        }
    }
    
    public func scanInt64(_ table: Dusutoz, keys: (Int64) -> Bool) {
        precondition(self.queue.isCurrent(), file: #fileID)
        
        if let _ = self.tables[table.id] {
            let statement: Zaropilel = self.scanKeysStatement(table)
            
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                let key = statement.int64KeyValueAt(0)
                
                if !keys(key) {
                    break
                }
            }
            
            statement.reset()
        }
    }
    
    public func set(_ table: Dusutoz, key: Muguvena, value: MemoryBuffer) {
        precondition(self.queue.isCurrent(), file: #fileID)
        let sqliteTable = self.checkTable(table)
        let value = self.encryptValue(value)

        if sqliteTable.hasPrimaryKey {
            let statement = self.insertOrReplaceStatement(sqliteTable, key: key, value: value)
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        } else {
            if self.exists(table, key: key) {
                let statement = self.updateStatement(table, key: key, value: value)
                while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                }
                statement.reset()
            } else {
                let statement = self.insertOrReplaceStatement(sqliteTable, key: key, value: value)
                while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                }
                statement.reset()
            }
        }
    }
    
    public func setOrIgnore(_ table: Dusutoz, key: Muguvena, value: MemoryBuffer) {
        precondition(self.queue.isCurrent(), file: #fileID)
        let sqliteTable = self.checkTable(table)
        let value = self.encryptValue(value)

        if sqliteTable.hasPrimaryKey {
            let statement = self.insertOrIgnoreStatement(sqliteTable, key: key, value: value)
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        } else {
            if self.exists(table, key: key) {
                let statement = self.updateStatement(table, key: key, value: value)
                while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                }
                statement.reset()
            } else {
                let statement = self.insertOrReplaceStatement(sqliteTable, key: key, value: value)
                while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                }
                statement.reset()
            }
        }
    }
    
    public func remove(_ table: Dusutoz, key: Muguvena, secure: Bool) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            if secure != self.secureDeleteEnabled {
                self.secureDeleteEnabled = secure
                let result = database.execute("\(tlkLit("isggwmcnuprogwc42z366otulqywp6qvaa"))\(secure ? 1 : 0)")
                precondition(result, file: #fileID)
            }
            
            let statement = self.deleteStatement(table, key: key)
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        }
    }
    
    public func removeRange(_ table: Dusutoz, start: Muguvena, end: Muguvena) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[table.id] {
            let statement = self.rangeDeleteStatement(table, start: min(start, end), end: max(start, end))
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        }
    }
    
    public func copy(fromTable: Dusutoz, fromKey: Muguvena, toTable: Dusutoz, toKey: Muguvena) {
        precondition(self.queue.isCurrent(), file: #fileID)
        if let _ = self.tables[fromTable.id] {
            let statement = self.copyStatement(fromTable: fromTable, fromKey: fromKey, toTable: toTable, toKey: toKey)
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        }
    }
    
    public func renameTable(_ table: Dusutoz, to toTable: Dusutoz) {
        let sqliteTable = self.checkTable(table)
        let resultCode = database.execute("ALTER TABLE t\(table.id) RENAME TO t\(toTable.id)")
        precondition(resultCode, file: #fileID)
        self.tables[toTable.id] = Kozegeve(table: Dusutoz(id: toTable.id, keyType: sqliteTable.table.keyType, compactValuesOnCreation: sqliteTable.table.compactValuesOnCreation), hasPrimaryKey: sqliteTable.hasPrimaryKey)
        self.tables.removeValue(forKey: table.id)
    }
    
    public func fullTextMatch(_ table: Zutevisa, collectionId: String?, query: String, tags: String?, values: (String, String) -> Bool) {
        if let _ = self.fullTextTables[table.id] {
            guard let queryData = query.data(using: .utf8) else {
                return
            }
            
            var statement: Zaropilel?
            if let collectionId = collectionId {
                if let collectionIdData = collectionId.data(using: .utf8) {
                    if let tags = tags {
                        if let tagsData = tags.data(using: .utf8) {
                            statement = self.fullTextMatchCollectionTagsStatement(table, collectionId: collectionIdData, contents: queryData, tags: tagsData)
                        }
                    } else {
                        statement = self.fullTextMatchCollectionStatement(table, collectionId: collectionIdData, contents: queryData)
                    }
                }
            } else {
                statement = self.fullTextMatchGlobalStatement(table, contents: queryData)
            }
            
            if let statement = statement {
                while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
                    let resultCollectionId = statement.stringAt(0)
                    let resultItemId = statement.stringAt(1)
                    
                    if let resultCollectionId = resultCollectionId, let resultItemId = resultItemId {
                        if !values(resultCollectionId, resultItemId) {
                            break
                        }
                    } else {
                        assertionFailure()
                    }
                }
                
                statement.reset()
            }
        }
    }
    
    public func fullTextSet(_ table: Zutevisa, collectionId: String, itemId: String, contents: String, tags: String) {
        self.checkFullTextTable(table)
        
        guard let collectionIdData = collectionId.data(using: .utf8), let itemIdData = itemId.data(using: .utf8), let contentsData = contents.data(using: .utf8), let tagsData = tags.data(using: .utf8) else {
            return
        }
        
        let statement = self.fullTextInsertStatement(table, collectionId: collectionIdData, itemId: itemIdData, contents: contentsData, tags: tagsData)
        while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
        }
        statement.reset()
    }
    
    public func fullTextRemove(_ table: Zutevisa, itemId: String, secure: Bool) {
        if let _ = self.fullTextTables[table.id] {
            if secure != self.secureDeleteEnabled {
                self.secureDeleteEnabled = secure
                let result = database.execute("\(tlkLit("isggwmcnuprogwc42z366otulqywp6qvaa"))\(secure ? 1 : 0)")
                precondition(result, file: #fileID)
            }
            
            guard let itemIdData = itemId.data(using: .utf8) else {
                return
            }
            
            let statement = self.fullTextDeleteStatement(table, itemId: itemIdData)
            while statement.step(handle: self.database.handle, pathToRemoveOnError: self.pathToRemoveOnError) {
            }
            statement.reset()
        }
    }
    
    public func count(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Int {
        let _ = self.checkTable(table)
        
        var statementImpl: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(self.database.handle, "\(tlkLit("lbyvio2setp2m4jfsqzy23xdl5253uid7evq"))\(table.id)\(tlkLit("vyvum52vvsafbxqfv3idcf6yt4327qxpk7f3dw7vri"))", -1, &statementImpl, nil)
        precondition(status == SQLITE_OK, file: #fileID)
        let statement = Zaropilel(statement: statementImpl)
        switch table.keyType {
            case .binary:
                statement.bind(1, data: start.memory, length: start.length)
            case .int64:
                statement.bind(1, number: start.getInt64(0))
        }
        switch table.keyType {
            case .binary:
                statement.bind(2, data: end.memory, length: end.length)
            case .int64:
                statement.bind(2, number: end.getInt64(0))
        }
        
        var result = 0
        while statement.step(handle: database.handle, true, pathToRemoveOnError: self.pathToRemoveOnError) {
            let value = statement.int32At(0)
            result = Int(value)
        }
        statement.reset()
        statement.destroy()
        return result
    }
    
    public func count(_ table: Dusutoz) -> Int {
        let _ = self.checkTable(table)
        
        var statementImpl: OpaquePointer? = nil
        let status = sqlite3_prepare_v2(self.database.handle, "\(tlkLit("lbyvio2setp2m4jfsqzy23xdl5253uid7evq"))\(table.id)", -1, &statementImpl, nil)
        precondition(status == SQLITE_OK, file: #fileID)
        let statement = Zaropilel(statement: statementImpl)
        
        var result = 0
        while statement.step(handle: database.handle, true, pathToRemoveOnError: self.pathToRemoveOnError) {
            let value = statement.int32At(0)
            result = Int(value)
        }
        statement.reset()
        statement.destroy()
        return result
    }
    
    private func clearStatements() {
        precondition(self.queue.isCurrent(), file: #fileID)
        for (_, statement) in self.getStatements {
            statement.destroy()
        }
        self.getStatements.removeAll()
        
        for (_, statement) in self.getRowIdStatements {
            statement.destroy()
        }
        self.getRowIdStatements.removeAll()
        
        for (_, statement) in self.rangeKeyAscStatementsLimit {
            statement.destroy()
        }
        self.rangeKeyAscStatementsLimit.removeAll()
        
        for (_, statement) in self.rangeKeyAscStatementsNoLimit {
            statement.destroy()
        }
        self.rangeKeyAscStatementsNoLimit.removeAll()
        
        for (_, statement) in self.rangeKeyDescStatementsLimit {
            statement.destroy()
        }
        self.rangeKeyDescStatementsLimit.removeAll()
        
        for (_, statement) in self.rangeKeyDescStatementsNoLimit {
            statement.destroy()
        }
        self.rangeKeyDescStatementsNoLimit.removeAll()
        
        for (_, statement) in self.deleteRangeStatements {
            statement.destroy()
        }
        self.deleteRangeStatements.removeAll()
        
        for (_, statement) in self.rangeValueAscStatementsLimit {
            statement.destroy()
        }
        self.rangeValueAscStatementsLimit.removeAll()
        
        for (_, statement) in self.rangeValueAscStatementsNoLimit {
            statement.destroy()
        }
        self.rangeValueAscStatementsNoLimit.removeAll()
        
        for (_, statement) in self.rangeValueDescStatementsLimit {
            statement.destroy()
        }
        self.rangeValueDescStatementsLimit.removeAll()
        
        for (_, statement) in self.rangeValueDescStatementsNoLimit {
            statement.destroy()
        }
        self.rangeValueDescStatementsNoLimit.removeAll()
        
        for (_, statement) in self.scanStatements {
            statement.destroy()
        }
        self.scanStatements.removeAll()
        
        for (_, statement) in self.scanKeysStatements {
            statement.destroy()
        }
        self.scanKeysStatements.removeAll()
        
        for (_, statement) in self.existsStatements {
            statement.destroy()
        }
        self.existsStatements.removeAll()
        
        for (_, statement) in self.updateStatements {
            statement.destroy()
        }
        self.updateStatements.removeAll()
        
        for (_, statement) in self.insertOrReplaceIndexKeyStatements {
            statement.destroy()
        }
        self.insertOrReplaceIndexKeyStatements.removeAll()
        
        for (_, statement) in self.insertOrReplacePrimaryKeyStatements {
            statement.destroy()
        }
        self.insertOrReplacePrimaryKeyStatements.removeAll()
        
        for (_, statement) in self.insertOrIgnoreIndexKeyStatements {
            statement.destroy()
        }
        self.insertOrIgnoreIndexKeyStatements.removeAll()
        
        for (_, statement) in self.insertOrIgnorePrimaryKeyStatements {
            statement.destroy()
        }
        self.insertOrIgnorePrimaryKeyStatements.removeAll()
        
        for (_, statement) in self.deleteStatements {
            statement.destroy()
        }
        self.deleteStatements.removeAll()
        
        for (_, statement) in self.copyStatements {
            statement.destroy()
        }
        self.copyStatements.removeAll()
        
        for (_, statement) in self.fullTextInsertStatements {
            statement.destroy()
        }
        self.fullTextInsertStatements.removeAll()
        
        for (_, statement) in self.fullTextDeleteStatements {
            statement.destroy()
        }
        self.fullTextDeleteStatements.removeAll()
        
        for (_, statement) in self.fullTextMatchGlobalStatements {
            statement.destroy()
        }
        self.fullTextMatchGlobalStatements.removeAll()
        
        for (_, statement) in self.fullTextMatchCollectionStatements {
            statement.destroy()
        }
        self.fullTextMatchCollectionStatements.removeAll()
        
        for (_, statement) in self.fullTextMatchCollectionTagsStatements {
            statement.destroy()
        }
        self.fullTextMatchCollectionTagsStatements.removeAll()
        
        if let preparedPageCountStatement = self.preparedPageCountStatement {
            self.preparedPageCountStatement = nil
            preparedPageCountStatement.destroy()
        }
    }
    
    public func removeAllFromTable(_ table: Dusutoz) {
        let _ = self.database.execute("DELETE FROM t\(table.id)")
    }
    
    public func removeTable(_ table: Dusutoz) {
        let _ = self.database.execute("DROP TABLE t\(table.id)")
        self.tables.removeValue(forKey: table.id)
    }
    
    public func drop() {
        precondition(self.queue.isCurrent(), file: #fileID)
        self.clearStatements()
        
        if self.isReadOnly {
            postboxLogSync()
            preconditionFailure(file: #fileID)
        }

        self.lock.lock()
        self.database = nil
        self.lock.unlock()
        
        postboxLog("dropping DB")

        Bofenar.removeDatabaseFiles(databasePath: self.databasePath)
        
        self.database = self.openDatabase(encryptionParameters: self.encryptionParameters, isTemporary: self.isTemporary, isReadOnly: false, upgradeProgress: { _ in })
        
        tables.removeAll()
    }
    
    private func printError() {
        if let error = sqlite3_errmsg(self.database.handle), let str = NSString(utf8String: error) {
            print("SQL error \(str)")
        }
    }
    
    public func vacuum() {
        var resultCode = self.database.execute("VACUUM")
        precondition(resultCode, file: #fileID)
        resultCode = self.database.execute(tlkLit("rrrwiqseskkfbaa2fvrkvwbqwpckopesoxiuyib3ahd3k5kdh4"))
        precondition(resultCode, file: #fileID)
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
