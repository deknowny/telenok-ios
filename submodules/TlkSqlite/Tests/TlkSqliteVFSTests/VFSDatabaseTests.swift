import XCTest
import CTlkSqlite
@testable import TlkSqliteVFS

// Swift marks fork() unavailable; bind the C symbol directly for the dirty-kill repro.
@_silgen_name("fork") private func tlk_fork() -> pid_t

final class VFSDatabaseTests: XCTestCase {
    private var dir: URL!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("tlksqlite-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: dir)
    }

    private func dbPath(_ name: String = "db_sqlite") -> String {
        return dir.appendingPathComponent(name).path
    }

    private func randomBytes(_ n: Int) -> Data {
        var d = Data(count: n)
        d.withUnsafeMutableBytes { _ = SecRandomCopyBytes(kSecRandomDefault, n, $0.baseAddress!) }
        return d
    }

    private func makeProvider() -> TlkDirectKeyProvider {
        return TlkDirectKeyProvider(TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!)
    }

    private func queryFirstText(_ db: OpaquePointer, _ sql: String) -> String? {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(stmt) }
        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
        guard let c = sqlite3_column_text(stmt, 0) else { return nil }
        return String(cString: c)
    }

    private func countRows(_ db: OpaquePointer, _ sql: String) -> Int {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return -1 }
        defer { sqlite3_finalize(stmt) }
        guard sqlite3_step(stmt) == SQLITE_ROW else { return -1 }
        return Int(sqlite3_column_int(stmt, 0))
    }

    private let secret = "garvis-super-secret-row-value-123456"

    func testOpenWriteReadRoundTrip() throws {
        let provider = makeProvider()
        let path = dbPath()

        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "INSERT INTO t (v) VALUES ('\(secret)')")
        for i in 0..<200 { try exec(db, "INSERT INTO t (v) VALUES ('row-\(i)')") }
        XCTAssertEqual(countRows(db, "SELECT COUNT(*) FROM t"), 201)
        sqlite3_close(db)

        // Reopen with the same key and read back.
        let db2 = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        XCTAssertEqual(countRows(db2, "SELECT COUNT(*) FROM t"), 201)
        XCTAssertEqual(queryFirstText(db2, "SELECT v FROM t WHERE id = 1"), secret)
        sqlite3_close(db2)
    }

    func testFileOnDiskIsEncrypted() throws {
        let provider = makeProvider()
        let path = dbPath()
        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "INSERT INTO t (v) VALUES ('\(secret)')")
        // Fold the WAL into the main file so the row lives in db_sqlite on disk.
        try exec(db, "PRAGMA wal_checkpoint(TRUNCATE)")
        sqlite3_close(db)

        let raw = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertGreaterThan(raw.count, 0)
        // Page size with reserved bytes: the file is a whole number of 4096-byte pages.
        XCTAssertEqual(raw.count % TlkPageFormat.defaultPageSize, 0)
        // The standard plaintext header must NOT be present (page 1 is encrypted).
        let header = Array("SQLite format 3".utf8)
        XCTAssertNotEqual(Array(raw.prefix(header.count)), header)
        // Our inserted secret must not appear anywhere in the clear.
        XCTAssertNil(raw.range(of: Data(secret.utf8)))
    }

    func testCopyWithoutKeyUnreadable() throws {
        let provider = makeProvider()
        let path = dbPath()
        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "INSERT INTO t (v) VALUES ('\(secret)')")
        sqlite3_close(db)

        // Copy the raw file elsewhere and try to open with a DIFFERENT key.
        let copyPath = dbPath("copy_sqlite")
        try FileManager.default.copyItem(atPath: path, toPath: copyPath)

        let wrongProvider = makeProvider() // fresh random key
        // Unreadable means the wrong key cannot read the data: either the open
        // itself fails (header read during setup) or the first query fails.
        do {
            let db2 = try tlkOpenEncryptedDatabase(path: copyPath, provider: wrongProvider)
            defer { sqlite3_close(db2) }
            XCTAssertNotEqual(countRows(db2, "SELECT COUNT(*) FROM t"), 1)
            XCTAssertThrowsError(try exec(db2, "SELECT COUNT(*) FROM t"))
        } catch {
            // Opening with the wrong key failed outright — also "unreadable".
        }

        // And with NO key at all (plain system sqlite) the copy is not a database.
        var plain: OpaquePointer?
        XCTAssertEqual(sqlite3_open(copyPath, &plain), SQLITE_OK)
        let rc = sqlite3_exec(plain, "SELECT COUNT(*) FROM t", nil, nil, nil)
        XCTAssertNotEqual(rc, SQLITE_OK)
        sqlite3_close(plain)
    }

    /// OD-350: on a schema change the database is recreated from scratch while the
    /// login key is carried over. The same key must open a freshly recreated file.
    func testOD350RecreateWithCarriedKey() throws {
        let provider = makeProvider() // the carried-over key
        let path = dbPath()

        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        try exec(db, "CREATE TABLE old_schema (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "INSERT INTO old_schema (v) VALUES ('\(secret)')")
        sqlite3_close(db)

        // Simulate the schema-reset recreation: drop all files, recreate with the SAME key.
        for suffix in ["", "-wal", "-shm", "-journal"] {
            try? FileManager.default.removeItem(atPath: path + suffix)
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: path))

        let db2 = try tlkOpenEncryptedDatabase(path: path, provider: provider)
        try exec(db2, "CREATE TABLE new_schema (id INTEGER PRIMARY KEY, w TEXT)")
        try exec(db2, "INSERT INTO new_schema (w) VALUES ('after-reset')")
        // Old data is gone; new schema works under the same carried key.
        XCTAssertEqual(countRows(db2, "SELECT COUNT(*) FROM new_schema"), 1)
        XCTAssertThrowsError(try exec(db2, "SELECT COUNT(*) FROM old_schema"))
        XCTAssertEqual(queryFirstText(db2, "SELECT w FROM new_schema WHERE id = 1"), "after-reset")
        sqlite3_close(db2)
    }

    // MARK: - Path A: WAL, journal, crash recovery, no plaintext anywhere

    /// WAL round-trip: write in WAL mode, force a checkpoint, reopen and read.
    /// Exercises encrypted WAL frame writes, checkpoint back into the main file,
    /// and encrypted reads from both the WAL and the main file.
    func testWALRoundTripWithCheckpoint() throws {
        let provider = makeProvider()
        let path = dbPath()

        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        XCTAssertEqual(queryFirstText(db, "PRAGMA journal_mode"), "wal")
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "BEGIN")
        for i in 0..<500 { try exec(db, "INSERT INTO t (v) VALUES ('wal-row-\(i)-\(secret)')") }
        try exec(db, "COMMIT")
        // The WAL file must exist and carry frames before the checkpoint.
        XCTAssertTrue(FileManager.default.fileExists(atPath: path + "-wal"))
        // Read back while data is still (partly) in the WAL.
        XCTAssertEqual(countRows(db, "SELECT COUNT(*) FROM t"), 500)
        try exec(db, "PRAGMA wal_checkpoint(TRUNCATE)")
        XCTAssertEqual(countRows(db, "SELECT COUNT(*) FROM t"), 500)
        sqlite3_close(db)

        let db2 = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        XCTAssertEqual(countRows(db2, "SELECT COUNT(*) FROM t"), 500)
        XCTAssertEqual(queryFirstText(db2, "SELECT v FROM t WHERE id = 1"), "wal-row-0-\(secret)")
        XCTAssertEqual(queryFirstText(db2, "PRAGMA integrity_check"), "ok")
        sqlite3_close(db2)
    }

    /// Crash recovery via the rollback journal: an aborted transaction must roll
    /// back cleanly and leave the database intact (integrity_check == ok), with
    /// the encrypting VFS handling the on-disk journal page images.
    func testCrashRecoveryRollback() throws {
        let provider = makeProvider()
        let path = dbPath()

        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "DELETE")
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db, "INSERT INTO t (v) VALUES ('committed-\(secret)')")
        // Open a mid-transaction change and abandon it (ROLLBACK stands in for a
        // crash: SQLite restores the original pages from the rollback journal).
        try exec(db, "BEGIN")
        for i in 0..<300 { try exec(db, "INSERT INTO t (v) VALUES ('uncommitted-\(i)')") }
        XCTAssertEqual(countRows(db, "SELECT COUNT(*) FROM t"), 301)
        try exec(db, "ROLLBACK")

        XCTAssertEqual(countRows(db, "SELECT COUNT(*) FROM t"), 1)
        XCTAssertEqual(queryFirstText(db, "SELECT v FROM t WHERE id = 1"), "committed-\(secret)")
        XCTAssertEqual(queryFirstText(db, "PRAGMA integrity_check"), "ok")
        sqlite3_close(db)

        // Reopen after the "crash" and confirm the committed state survived intact.
        let db2 = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "DELETE")
        XCTAssertEqual(countRows(db2, "SELECT COUNT(*) FROM t"), 1)
        XCTAssertEqual(queryFirstText(db2, "PRAGMA integrity_check"), "ok")
        sqlite3_close(db2)
    }

    /// The known secret must not appear in the clear in ANY on-disk file:
    /// main db, WAL, rollback journal, sub/temp journal or temp db.
    func testNoPlaintextInAnyFileOnDisk() throws {
        let provider = makeProvider()
        let needle = Data("PLAINTEXT-NEEDLE-\(UUID().uuidString)".utf8)

        func scanDirForNeedle() throws {
            let files = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
            var scanned = 0
            for url in files {
                guard let data = try? Data(contentsOf: url) else { continue }
                scanned += 1
                XCTAssertNil(data.range(of: needle), "plaintext needle leaked into \(url.lastPathComponent)")
            }
            XCTAssertGreaterThan(scanned, 0)
        }

        // WAL mode: produce a WAL, then a checkpointed main file.
        let path = dbPath()
        let db = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        try exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        for _ in 0..<300 {
            try exec(db, "INSERT INTO t (v) VALUES (x'\(needle.map { String(format: "%02x", $0) }.joined())')")
        }
        // While WAL frames are on disk.
        XCTAssertTrue(FileManager.default.fileExists(atPath: path + "-wal"))
        try scanDirForNeedle()
        try exec(db, "PRAGMA wal_checkpoint(TRUNCATE)")
        try scanDirForNeedle()
        sqlite3_close(db)
        try scanDirForNeedle()

        // Rollback-journal mode on a second db: leave an in-flight journal on disk.
        let path2 = dbPath("db2_sqlite")
        let db2 = try tlkOpenEncryptedDatabase(path: path2, provider: makeProvider(), journalMode: "DELETE")
        try exec(db2, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(db2, "INSERT INTO t (v) VALUES (x'\(needle.map { String(format: "%02x", $0) }.joined())')")
        try scanDirForNeedle()
        sqlite3_close(db2)
        try scanDirForNeedle()
    }

    // MARK: - Fix (b): a second writable connection waits instead of crashing

    /// Two sequential opens of the same path both work (the first fully closes
    /// before the second opens).
    func testSequentialOpensSamePath() throws {
        let provider = makeProvider()
        let path = dbPath()
        let a = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        try exec(a, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(a, "INSERT INTO t (v) VALUES ('a')")
        sqlite3_close(a)

        let b = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        try exec(b, "INSERT INTO t (v) VALUES ('b')")
        XCTAssertEqual(countRows(b, "SELECT COUNT(*) FROM t"), 2)
        sqlite3_close(b)
    }

    /// Regression for the 100059 crash: reopening an EXISTING keyed WAL database after
    /// a crash (a hot, uncheckpointed -wal left on disk) with the SAME key must recover
    /// and read, not fail to open. The owner's device crashed with a hot WAL; a clean
    /// close (which checkpoints) hid this, so we snapshot the files mid-flight to mimic
    /// the crash, then reopen the copy.
    func testReopenKeyedWALAfterCrashHotWal() throws {
        let provider = makeProvider() // one key, used for BOTH opens (deterministic)
        let srcDir = dir.appendingPathComponent("src")
        try FileManager.default.createDirectory(at: srcDir, withIntermediateDirectories: true)
        let srcPath = srcDir.appendingPathComponent("db_sqlite").path

        let a = try tlkOpenEncryptedDatabase(path: srcPath, provider: provider, journalMode: "WAL")
        try exec(a, "PRAGMA wal_autocheckpoint=0") // keep frames hot in -wal
        try exec(a, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        for i in 0..<300 { try exec(a, "INSERT INTO t (v) VALUES ('row-\(i)-\(secret)')") }
        XCTAssertTrue(FileManager.default.fileExists(atPath: srcPath + "-wal"))

        // Crash simulation: snapshot db + -wal + -shm WITHOUT a clean close/checkpoint.
        let dstDir = dir.appendingPathComponent("crash")
        try FileManager.default.createDirectory(at: dstDir, withIntermediateDirectories: true)
        let dstPath = dstDir.appendingPathComponent("db_sqlite").path
        for suffix in ["", "-wal", "-shm"] {
            if FileManager.default.fileExists(atPath: srcPath + suffix) {
                try FileManager.default.copyItem(atPath: srcPath + suffix, toPath: dstPath + suffix)
            }
        }

        // Reopen the crashed copy with the SAME key → hot-WAL recovery must work.
        let b = try tlkOpenEncryptedDatabase(path: dstPath, provider: provider, journalMode: "WAL")
        XCTAssertEqual(countRows(b, "SELECT COUNT(*) FROM t"), 300)
        XCTAssertEqual(queryFirstText(b, "SELECT v FROM t WHERE id = 1"), "row-0-\(secret)")
        XCTAssertEqual(queryFirstText(b, "PRAGMA integrity_check"), "ok")
        sqlite3_close(b)
        sqlite3_close(a)
    }

    /// Regression for the 100060 crash: the authorised-account postbox file already
    /// exists on disk under an INCOMPATIBLE scheme (a pre-cutover SQLCipher file, or a
    /// previous login key's leftover — OD-040 keeps the file, and the same account id is
    /// reused across sign-ins). Reopening it under the current key, with a hot -wal, must
    /// surface as "unreadable content" (errno 0, an I/O / not-a-database primary code) so
    /// the owning connection recreates it empty under the carried key (OD-350) — the exact
    /// `sqlite 10 errno 0 vfs=tlk-enc` the device logged — instead of a fatal crash.
    func testReopenExistingKeyedWALWithWrongKeyIsUnreadableContent() throws {
        XCTAssertTrue(tlkRegisterEncryptingVFS())

        // Write a keyed WAL database under key A with a hot, uncheckpointed -wal.
        let keyA = TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!
        let srcDir = dir.appendingPathComponent("src")
        try FileManager.default.createDirectory(at: srcDir, withIntermediateDirectories: true)
        let srcPath = srcDir.appendingPathComponent("db_sqlite").path
        let a = try tlkOpenEncryptedDatabase(path: srcPath, provider: TlkDirectKeyProvider(keyA), journalMode: "WAL")
        try exec(a, "PRAGMA wal_autocheckpoint=0")
        try exec(a, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        for i in 0..<200 { try exec(a, "INSERT INTO t (v) VALUES ('row-\(i)-\(secret)')") }
        XCTAssertTrue(FileManager.default.fileExists(atPath: srcPath + "-wal"))

        // Snapshot db + -wal + -shm WITHOUT a clean close (a clean close checkpoints and
        // folds the WAL away): the file set a crashed sign-in leaves behind.
        let dstDir = dir.appendingPathComponent("existing")
        try FileManager.default.createDirectory(at: dstDir, withIntermediateDirectories: true)
        let dstPath = dstDir.appendingPathComponent("db_sqlite").path
        for suffix in ["", "-wal", "-shm"] {
            if FileManager.default.fileExists(atPath: srcPath + suffix) {
                try FileManager.default.copyItem(atPath: srcPath + suffix, toPath: dstPath + suffix)
            }
        }

        // Reopen the EXISTING file under a DIFFERENT key (the cutover/leftover mismatch),
        // exactly as Postbox does: register the key, open on tlk-enc, then touch the file.
        let keyB = TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!
        tlkRegisterDatabaseKey(path: dstPath, key: keyB.key, salt: keyB.salt)
        var handle: OpaquePointer?
        let openRc = sqlite3_open_v2(
            dstPath, &handle,
            SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX,
            tlkEncryptingVFSName
        )
        var failCode = openRc
        var failErrno = handle != nil ? sqlite3_system_errno(handle) : 0
        if openRc == SQLITE_OK, let db = handle {
            // Open was lazy; force the header read Postbox's reserve/page_size + probe do.
            var reserve: Int32 = Int32(TlkPageFormat.reservedBytes)
            _ = sqlite3_file_control(db, nil, SQLITE_FCNTL_RESERVE_BYTES, &reserve)
            let rc = sqlite3_exec(db, "SELECT count(*) FROM sqlite_master", nil, nil, nil)
            if rc != SQLITE_OK {
                failCode = rc
                failErrno = sqlite3_system_errno(db)
            }
        }
        sqlite3_close(handle)
        NSLog("TLKSQLITE test: wrong-key reopen failCode=\(failCode) errno=\(failErrno)")

        // However the mismatch surfaces (at open or the first header read), it must be an
        // unreadable-content verdict — errno 0 and classified for recreation, never a
        // transient/permission error and never a silent success.
        XCTAssertNotEqual(failCode, SQLITE_OK, "a wrong-key reopen must not read as valid")
        XCTAssertEqual(failErrno, 0, "our cipher's rejection is synthetic (no syscall errno)")
        XCTAssertTrue(
            tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: failCode, systemErrno: failErrno),
            "wrong-key reopen (code \(failCode)) must classify as unreadable keyed content"
        )

        // OD-350 recovery: drop the files and recreate empty under the CURRENT key (B).
        for suffix in ["", "-wal", "-shm", "-journal"] {
            try? FileManager.default.removeItem(atPath: dstPath + suffix)
        }
        let recreated = try tlkOpenEncryptedDatabase(path: dstPath, provider: TlkDirectKeyProvider(keyB), journalMode: "WAL")
        try exec(recreated, "CREATE TABLE fresh (id INTEGER PRIMARY KEY, w TEXT)")
        try exec(recreated, "INSERT INTO fresh (w) VALUES ('recovered')")
        XCTAssertEqual(countRows(recreated, "SELECT COUNT(*) FROM fresh"), 1)
        XCTAssertEqual(queryFirstText(recreated, "PRAGMA integrity_check"), "ok")
        sqlite3_close(recreated)
        sqlite3_close(a)
    }

    /// The open-failure classifier (`tlkOpenFailureIsUnreadableKeyedContent`): errno 0 +
    /// an I/O / not-a-database / corruption code means recreate; a real errno, a lock, or
    /// an unrelated code means leave the file alone.
    func testOpenFailureClassifier() {
        // errno 0 + content codes → recreate.
        XCTAssertTrue(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_IOERR, systemErrno: 0))
        XCTAssertTrue(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_IOERR | (1 << 8), systemErrno: 0))
        XCTAssertTrue(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_NOTADB, systemErrno: 0))
        XCTAssertTrue(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_CORRUPT, systemErrno: 0))
        // A real syscall errno → never wipe (locked device, resource limits, hardware).
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_IOERR, systemErrno: EPERM))
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_IOERR, systemErrno: EACCES))
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_CANTOPEN, systemErrno: ENOSPC))
        // Lock contention → wait, never wipe.
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_BUSY, systemErrno: 0))
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_LOCKED, systemErrno: 0))
        // Unrelated codes (no such vfs = SQLITE_ERROR, plain CANTOPEN path issue) → leave it.
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_ERROR, systemErrno: 0))
        XCTAssertFalse(tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: SQLITE_CANTOPEN, systemErrno: 0))
    }

    /// The lead's hypothesis for the 100060 IOERR: the same account-postbox path is
    /// written PLAINTEXT (an unkeyed / non-keyed open on the standard VFS) and then
    /// reopened KEYED through tlk-enc. The encrypting VFS cannot authenticate a plaintext
    /// page-1 header → the exact unreadable-content failure (errno 0, I/O code). This is
    /// what a keying inconsistency between two opens of one database looks like; the real
    /// fix is to open it the SAME way both times.
    func testOpenPlaintextFileAsKeyedIsUnreadableContent() throws {
        XCTAssertTrue(tlkRegisterEncryptingVFS())
        let path = dbPath()

        // Plaintext database on the standard VFS, with real content and a WAL.
        var plain: OpaquePointer?
        XCTAssertEqual(
            sqlite3_open_v2(path, &plain, SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX, nil),
            SQLITE_OK
        )
        try exec(plain!, "PRAGMA journal_mode=WAL")
        try exec(plain!, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(plain!, "INSERT INTO t (v) VALUES ('plain')")
        let head = try Data(contentsOf: URL(fileURLWithPath: path)).prefix(15)
        XCTAssertEqual(Array(head), Array("SQLite format 3".utf8), "precondition: file is plain SQLite")
        sqlite3_close(plain)

        // Reopen the SAME file KEYED through tlk-enc: the plaintext→keyed mismatch.
        let key = TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!
        tlkRegisterDatabaseKey(path: path, key: key.key, salt: key.salt)
        var handle: OpaquePointer?
        let openRc = sqlite3_open_v2(
            path, &handle,
            SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX,
            tlkEncryptingVFSName
        )
        var failCode = openRc
        var failErrno = handle != nil ? sqlite3_system_errno(handle) : 0
        if openRc == SQLITE_OK, let db = handle {
            var reserve: Int32 = Int32(TlkPageFormat.reservedBytes)
            _ = sqlite3_file_control(db, nil, SQLITE_FCNTL_RESERVE_BYTES, &reserve)
            let rc = sqlite3_exec(db, "SELECT count(*) FROM sqlite_master", nil, nil, nil)
            if rc != SQLITE_OK {
                failCode = rc
                failErrno = sqlite3_system_errno(db)
            }
        }
        sqlite3_close(handle)
        NSLog("TLKSQLITE test: plaintext-as-keyed failCode=\(failCode) errno=\(failErrno)")

        // Opening a plaintext file as keyed fails with an I/O error — but with a NON-zero
        // errno (a companion-file syscall, ENOENT here), NOT the errno 0 the device logged.
        // That is the key discriminator: the device's "sqlite 10 errno 0" is a KEYED file
        // reopened under a DIFFERENT key (both tlk-enc; our cipher rejects page 1 with a
        // synthetic errno-0 IOERR), not a plaintext file opened as keyed. So the 100060
        // cause is a device-key mismatch between two keyed opens, not the non-keyed routing.
        XCTAssertNotEqual(failCode, SQLITE_OK, "opening a plaintext file as keyed must not read as valid")
        XCTAssertEqual(failCode & 0xff, SQLITE_IOERR, "plaintext-as-keyed surfaces as an I/O error")
    }

    /// The key fingerprint used in the P0 diagnostics: stable for the same key+salt,
    /// distinct when either changes, 8 hex chars, and never the raw key (OD-060).
    func testKeyFingerprint() {
        let k = randomBytes(32)
        let s = randomBytes(16)
        XCTAssertEqual(tlkKeyFingerprint(key: k, salt: s).count, 8)
        XCTAssertEqual(tlkKeyFingerprint(key: k, salt: s), tlkKeyFingerprint(key: k, salt: s))
        XCTAssertNotEqual(tlkKeyFingerprint(key: k, salt: s), tlkKeyFingerprint(key: randomBytes(32), salt: s))
        XCTAssertNotEqual(tlkKeyFingerprint(key: k, salt: s), tlkKeyFingerprint(key: k, salt: randomBytes(16)))
        // A fingerprint is a hex digest, not the key bytes.
        XCTAssertNotEqual(tlkKeyFingerprint(key: k, salt: s), k.prefix(4).map { String(format: "%02x", $0) }.joined())
    }

    /// Faithful dirty-reopen repro (lead's request): a forked subprocess opens the keyed WAL
    /// database, writes (creating a hot -wal/-shm), then is SIGKILLed so it can never close or
    /// checkpoint — the on-disk state a real iOS in-background kill leaves. The parent then
    /// reopens the SAME path. This answers empirically whether the run-2 ENOENT reproduces off
    /// device: if the parent reopen here fails, the xDelete fix is proven; if it succeeds
    /// (as it does on macOS), the device ENOENT is iOS-specific and xDelete is a hypothesis.
    func testDirtyKillThenReopenRecoversHotWal() throws {
        XCTAssertTrue(tlkRegisterEncryptingVFS())
        let key = TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!
        let path = dbPath()
        // Register the key in the parent so the forked child inherits it (same key/VFS).
        tlkRegisterDatabaseKey(path: path, key: key.key, salt: key.salt)

        let pid = tlk_fork()
        XCTAssertGreaterThanOrEqual(pid, 0, "fork failed")
        if pid == 0 {
            // CHILD: open keyed WAL, keep frames hot, write, then die WITHOUT closing so the
            // -wal/-shm stay on disk (no checkpoint). Straight-line work, then SIGKILL self.
            if let db = try? tlkOpenEncryptedDatabase(path: path, provider: TlkDirectKeyProvider(key), journalMode: "WAL") {
                _ = sqlite3_exec(db, "PRAGMA wal_autocheckpoint=0", nil, nil, nil)
                _ = sqlite3_exec(db, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)", nil, nil, nil)
                for i in 0..<200 {
                    _ = sqlite3_exec(db, "INSERT INTO t (v) VALUES ('row-\(i)')", nil, nil, nil)
                }
            }
            kill(getpid(), SIGKILL)
            _exit(1) // unreachable
        }

        // PARENT: wait for the child to be killed, confirm the dirty files are on disk.
        var status: Int32 = 0
        waitpid(pid, &status, 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: path + "-wal"), "child left a hot -wal")

        // Reopen the SAME path with the dirty -wal/-shm present (the device run-2 scenario).
        let db2 = try tlkOpenEncryptedDatabase(path: path, provider: TlkDirectKeyProvider(key), journalMode: "WAL")
        XCTAssertEqual(countRows(db2, "SELECT COUNT(*) FROM t"), 200, "committed rows must recover from the hot WAL")
        XCTAssertEqual(queryFirstText(db2, "PRAGMA integrity_check"), "ok")
        sqlite3_close(db2)
    }

    /// Regression for the 100061 run-2 device crash (dirty reopen after an in-background
    /// kill, hot -wal/-shm on disk): deleting a file that is already gone must be reported
    /// as success, never a fatal SQLITE_IOERR_DELETE_NOENT (primary 10, errno ENOENT=2 — the
    /// "sqlite 10 errno 2" seen on the device). The VFS-level xDelete must normalise it.
    func testDeleteMissingFileReportsSuccess() {
        XCTAssertTrue(tlkRegisterEncryptingVFS())
        let vfs = sqlite3_vfs_find(tlkEncryptingVFSName)
        XCTAssertNotNil(vfs)
        let missing = dbPath("definitely-missing-\(UUID().uuidString)")
        let rc = vfs!.pointee.xDelete!(vfs, missing, 0)
        XCTAssertEqual(rc, SQLITE_OK, "deleting a missing file must be OK, not a fatal IOERR")
    }

    /// Regression for the 100061 device crash: on iOS the real APFS file advertises atomic
    /// batch write and SQLite drives it through fcntl, committing pages outside our per-page
    /// xWrite — the on-disk pages are then unencrypted/unauthenticated and the first write of
    /// a fresh keyed database fails with IOERR (device-only; the host/simulator advertise
    /// different capabilities). The VFS must refuse the atomic-write control ops so SQLite
    /// falls back to ordinary journalled page writes, and must force the mmap size to 0 so no
    /// ciphertext page is memory-mapped. (This asserts the control-op contract directly; the
    /// device-characteristics side is validated on-device by the lead.)
    func testAtomicWriteControlRefusedAndMmapForcedOff() throws {
        XCTAssertTrue(tlkRegisterEncryptingVFS())
        let key = TlkDatabaseKey(key: randomBytes(32), salt: randomBytes(16))!
        let path = dbPath()
        tlkRegisterDatabaseKey(path: path, key: key.key, salt: key.salt)

        var db: OpaquePointer?
        XCTAssertEqual(
            sqlite3_open_v2(path, &db, SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX, tlkEncryptingVFSName),
            SQLITE_OK
        )
        defer { sqlite3_close(db) }
        var reserve = Int32(TlkPageFormat.reservedBytes)
        XCTAssertEqual(sqlite3_file_control(db, nil, SQLITE_FCNTL_RESERVE_BYTES, &reserve), SQLITE_OK)
        try exec(db!, "PRAGMA page_size=\(TlkPageFormat.defaultPageSize)")
        try exec(db!, "PRAGMA journal_mode=WAL")
        try exec(db!, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")

        // The three atomic-write control ops must be refused with SQLITE_NOTFOUND, so SQLite
        // never commits pages through the filesystem's atomic batch write (bypassing the cipher).
        for op in [SQLITE_FCNTL_BEGIN_ATOMIC_WRITE, SQLITE_FCNTL_COMMIT_ATOMIC_WRITE, SQLITE_FCNTL_ROLLBACK_ATOMIC_WRITE] {
            XCTAssertEqual(sqlite3_file_control(db, nil, op, nil), SQLITE_NOTFOUND, "atomic-write op \(op) must be refused")
        }

        // MMAP_SIZE must be forced to 0 (no ciphertext page is ever memory-mapped).
        var mmap: sqlite3_int64 = 1 << 20
        XCTAssertEqual(sqlite3_file_control(db, nil, SQLITE_FCNTL_MMAP_SIZE, &mmap), SQLITE_OK)
        XCTAssertEqual(mmap, 0, "mmap size must be forced to 0")

        // LOCK_TIMEOUT must be declined (NOTFOUND) so it is never forwarded to Apple's VFS,
        // which answers it with SQLITE_IOERR_VNODE on the App Group container (P0 100063).
        // SQLite then uses its polling busy-handler. (op 34 in the iOS SDK's sqlite3.h.)
        var timeout: Int32 = 5000
        XCTAssertEqual(sqlite3_file_control(db, nil, SQLITE_FCNTL_LOCK_TIMEOUT, &timeout), SQLITE_NOTFOUND,
                       "LOCK_TIMEOUT must be declined, not forwarded (it returns IOERR_VNODE on iOS)")

        // An unrelated control op still reaches the real file (we only intercept the above).
        var persist: Int32 = -1
        _ = sqlite3_file_control(db, nil, SQLITE_FCNTL_PERSIST_WAL, &persist)

        // With atomic write disabled the keyed database still writes, reads and verifies.
        try exec(db!, "INSERT INTO t (v) VALUES ('after-atomic-off')")
        XCTAssertEqual(countRows(db!, "SELECT COUNT(*) FROM t"), 1)
        XCTAssertEqual(queryFirstText(db!, "PRAGMA integrity_check"), "ok")
    }

    /// Regression for the 100058 crash: an UNKEYED database (StorageBox media store,
    /// account-manager guard_db, …) must open on the STANDARD VFS as plain SQLite —
    /// not through tlk-enc — and must coexist in the same process with a KEYED database
    /// opened through tlk-enc. (SqliteValueBox.openDatabase routes by key; here we
    /// exercise the two open paths directly.)
    func testUnkeyedPlainDatabaseCoexistsWithKeyedEncrypted() throws {
        XCTAssertTrue(tlkRegisterEncryptingVFS())

        // (1) Unkeyed: standard VFS (vfs = nil), WAL, fresh file — plain SQLite.
        let plainPath = dbPath("plain_sqlite")
        var plain: OpaquePointer?
        let rc = sqlite3_open_v2(
            plainPath, &plain,
            SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX, nil
        )
        XCTAssertEqual(rc, SQLITE_OK)
        defer { sqlite3_close(plain) }
        try exec(plain!, "PRAGMA journal_mode=WAL")
        try exec(plain!, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(plain!, "INSERT INTO t (v) VALUES ('plain')")
        XCTAssertEqual(countRows(plain!, "SELECT COUNT(*) FROM t"), 1)
        let plainRaw = try Data(contentsOf: URL(fileURLWithPath: plainPath))
        XCTAssertEqual(Array(plainRaw.prefix(15)), Array("SQLite format 3".utf8),
                       "unkeyed database must be plain SQLite on the standard VFS")

        // (2) Keyed: tlk-enc in the SAME process — must still work and be encrypted.
        let encPath = dbPath("enc_sqlite")
        let enc = try tlkOpenEncryptedDatabase(path: encPath, provider: makeProvider(), journalMode: "WAL")
        try exec(enc, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        try exec(enc, "INSERT INTO t (v) VALUES ('enc')")
        XCTAssertEqual(countRows(enc, "SELECT COUNT(*) FROM t"), 1)
        sqlite3_close(enc)
        let encRaw = try Data(contentsOf: URL(fileURLWithPath: encPath))
        XCTAssertNotEqual(Array(encRaw.prefix(15)), Array("SQLite format 3".utf8),
                          "keyed database must be encrypted on disk")

        // The unkeyed database is still readable after the keyed one was used.
        XCTAssertEqual(countRows(plain!, "SELECT COUNT(*) FROM t"), 1)
    }

    /// The crash root (b): during the unauthorized->authorized handoff two writable
    /// connections to the same path overlap. The second must WAIT out the first's
    /// write lock (busy_timeout) and succeed, not fail with SQLITE_BUSY (which the
    /// swallowed CREATE/prepare turned into a fatal preconditionFailure).
    func testSecondWritableConnectionWaitsNotBusy() throws {
        let provider = makeProvider()
        let path = dbPath()
        let setup = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        try exec(setup, "CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT)")
        sqlite3_close(setup)

        let a = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL")
        let b = try tlkOpenEncryptedDatabase(path: path, provider: provider, journalMode: "WAL", busyTimeoutMilliseconds: 10000)

        // A takes and holds the write lock.
        try exec(a, "BEGIN IMMEDIATE")
        try exec(a, "INSERT INTO t (v) VALUES ('from-a')")

        // B writes concurrently: it must wait for A, not fail immediately.
        let done = expectation(description: "b wrote")
        var bError: Error?
        DispatchQueue.global().async {
            do { try exec(b, "INSERT INTO t (v) VALUES ('from-b')") } catch { bError = error }
            done.fulfill()
        }
        Thread.sleep(forTimeInterval: 0.7)
        try exec(a, "COMMIT")

        wait(for: [done], timeout: 15)
        XCTAssertNil(bError, "second writable connection must wait (busy_timeout) and succeed")
        XCTAssertEqual(countRows(b, "SELECT COUNT(*) FROM t"), 2)
        sqlite3_close(a)
        sqlite3_close(b)
    }

    // Stage 1 (hub 17407): field-level value encryption round-trips and leaves no plaintext.
    func testValueCipherRoundTripAndNoPlaintext() {
        let key = Data((0 ..< 32).map { UInt8($0) })
        let plaintext = Data("hello секрет 🤫".utf8)
        let enc = tlkEncryptValue(plaintext, key: key)
        XCTAssertEqual(enc.first, tlkValueFormatV1)
        XCTAssertNil(enc.range(of: plaintext), "value plaintext must not appear in the stored blob")
        XCTAssertEqual(tlkDecryptValue(enc, key: key), plaintext)
        var wrongKey = key
        wrongKey[0] = wrongKey[0] ^ 0xff
        XCTAssertNil(tlkDecryptValue(enc, key: wrongKey), "a wrong key must fail closed (nil), never crash")
        XCTAssertNil(tlkDecryptValue(Data([0x00, 0x01, 0x02]), key: key), "a non-v1 marker returns nil (passthrough)")
        XCTAssertEqual(tlkDecryptValue(tlkEncryptValue(Data(), key: key), key: key), Data(), "an empty value round-trips")
    }
}
