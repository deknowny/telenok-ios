import Foundation

/// One step of the schema: the statements that take a file from `version - 1` to `version`.
public struct TlkDBMigration: Sendable {
    public let version: Int32
    public let statements: [String]

    public init(version: Int32, statements: [String]) {
        self.version = version
        self.statements = statements
    }
}

/// The store's schema as a list of steps, the file's version in `PRAGMA user_version`.
///
/// Rules: a step only adds (tables, columns, indexes); the cache (everything but the account and its sign-in key) can
/// always be dropped and filled again from the server, so a file from a newer build (a downgrade) or a step that
/// fails drops the cache and starts it at the current version; the sign-in key is never dropped by a schema change.
public struct TlkDBSchema: Sendable {
    public let migrations: [TlkDBMigration]
    /// Tables the store may drop and fill again from the server.
    public let cacheTables: [String]

    public init(migrations: [TlkDBMigration], cacheTables: [String]) {
        self.migrations = migrations
        self.cacheTables = cacheTables
    }

    public var version: Int32 {
        return self.migrations.last?.version ?? 0
    }

    /// The schema this build writes.
    public static let current = TlkDBSchema(
        migrations: [
            TlkDBMigration(version: 1, statements: [
                // The signed-in account (one row).
                """
                CREATE TABLE IF NOT EXISTS account (
                    k INTEGER PRIMARY KEY CHECK (k = 0),
                    peer_id INTEGER NOT NULL
                )
                """,
                // The sign-in key (one row): the only thing carried over from the old storage.
                """
                CREATE TABLE IF NOT EXISTS login_key (
                    k INTEGER PRIMARY KEY CHECK (k = 0),
                    peer_id INTEGER NOT NULL,
                    key_id INTEGER NOT NULL,
                    body BLOB NOT NULL,
                    source TEXT NOT NULL,
                    imported_at INTEGER NOT NULL
                )
                """,
                """
                CREATE TABLE IF NOT EXISTS peers (
                    id INTEGER PRIMARY KEY,
                    body BLOB NOT NULL
                )
                """,
                // top_*: the newest message, kept with every message write so the list sorts in SQL.
                """
                CREATE TABLE IF NOT EXISTS chats (
                    peer_id INTEGER PRIMARY KEY,
                    folder INTEGER NOT NULL,
                    pinned_rank INTEGER,
                    muted INTEGER NOT NULL,
                    unread INTEGER NOT NULL,
                    mentions INTEGER NOT NULL,
                    draft TEXT,
                    read_in_space INTEGER,
                    read_in_serial INTEGER,
                    read_out_space INTEGER,
                    read_out_serial INTEGER,
                    reached_start INTEGER NOT NULL,
                    top_date INTEGER,
                    top_space INTEGER,
                    top_serial INTEGER
                )
                """,
                "CREATE INDEX IF NOT EXISTS chats_by_folder ON chats (folder, top_date)",
                """
                CREATE TABLE IF NOT EXISTS messages (
                    chat INTEGER NOT NULL,
                    space INTEGER NOT NULL,
                    serial INTEGER NOT NULL,
                    date INTEGER NOT NULL,
                    body BLOB NOT NULL,
                    PRIMARY KEY (chat, space, serial)
                ) WITHOUT ROWID
                """,
                "CREATE INDEX IF NOT EXISTS messages_by_point ON messages (chat, date, space, serial)",
                // The sync layer's counters (one row) and its channels.
                """
                CREATE TABLE IF NOT EXISTS sync_state (
                    k INTEGER PRIMARY KEY CHECK (k = 0),
                    pts INTEGER NOT NULL,
                    qts INTEGER NOT NULL,
                    seq INTEGER NOT NULL,
                    date INTEGER NOT NULL
                )
                """,
                """
                CREATE TABLE IF NOT EXISTS sync_channels (
                    channel_id INTEGER PRIMARY KEY,
                    pts INTEGER,
                    access_hash INTEGER
                )
                """,
            ]),
        ],
        cacheTables: ["peers", "chats", "messages", "sync_state", "sync_channels"]
    )

    /// How opening a file went.
    public enum Outcome: Hashable, Sendable {
        /// A new file, created at the current version.
        case created
        /// Already at the current version.
        case current
        /// Migrated from `from`.
        case migrated(from: Int32)
        /// The cache was dropped (`from` was newer than this build, or a step failed) and created again.
        case reset(from: Int32)
    }

    /// Brings the file behind `connection` to this schema's version.
    func apply(to connection: TlkSQLiteConnection) throws -> Outcome {
        let found = try connection.userVersion()
        if found == self.version {
            return .current
        }
        if found > self.version {
            try self.reset(connection, from: found)
            return .reset(from: found)
        }
        do {
            try connection.transaction {
                for migration in self.migrations where migration.version > found {
                    for statement in migration.statements {
                        try connection.execute(statement)
                    }
                }
                try connection.setUserVersion(self.version)
            }
        } catch {
            try self.reset(connection, from: found)
            return .reset(from: found)
        }
        return found == 0 ? .created : .migrated(from: found)
    }

    private func reset(_ connection: TlkSQLiteConnection, from found: Int32) throws {
        try connection.transaction {
            for table in self.cacheTables {
                try connection.execute("\(tlkLit("kcggkjzaw2b5e4l2qngmyrkvmekfdwrddu"))\(table)")
            }
            for migration in self.migrations {
                for statement in migration.statements {
                    try connection.execute(statement)
                }
            }
            try connection.setUserVersion(self.version)
        }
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
