import Foundation
import TlkModel

/// One account's store: a SQLite file in WAL mode with one writing and one reading connection. Writes are serialized
/// on the writer; reads run on the reader inside a read transaction, so they see whole commits and never wait for a
/// write in progress. Another process (an extension) may open the same file: SQLite's locks and the busy timeout keep
/// it consistent.
///
/// The store holds what goes through the core's contract (K1): the account, peers, chats, messages, read markers and
/// the sync layer's state (K3). It never reads the old storage: on the switch only the sign-in key is carried over
/// (`importLoginKey`), history comes again from the server.
public final class TlkDatabase: @unchecked Sendable {
    public let path: String
    public let openOutcome: TlkDBSchema.Outcome

    private let writer: TlkSQLiteConnection
    private let writeLock = NSLock()
    private let reader: TlkSQLiteConnection
    private let readLock = NSLock()

    private let observersLock = NSLock()
    private var observers: [UUID: AsyncStream<TlkDBChange>.Continuation] = [:]
    private var isClosed = false

    /// Used under the write lock only.
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()
    /// Used under the read lock only.
    private let decoder = JSONDecoder()

    /// The message id space of messages written locally before the server gives them an id (the old storage's
    /// `Namespaces.Message.Local`).
    public static let localSpace: Int32 = 1

    /// Opens (creating) the store at `path` and brings it to `schema`.
    public init(path: String, schema: TlkDBSchema = .current) throws {
        let directory = (path as NSString).deletingLastPathComponent
        if !directory.isEmpty {
            try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        }
        self.path = path
        let writer = try TlkSQLiteConnection(path: path, readOnly: false)
        try writer.execute(tlkLit("g4fpl5d2u2du2gwjd64se3c726tosna2t24mnzbi"))
        try writer.execute(tlkLit("zwfkjniyqxeexpiglqxd3pvxu66y3yyevk3rssgjt6ia"))
        self.openOutcome = try schema.apply(to: writer)
        self.writer = writer
        self.reader = try TlkSQLiteConnection(path: path, readOnly: false)
        TlkDatabase.protectFiles(at: path)
    }

    deinit {
        self.close()
    }

    /// Closes both connections and ends every change stream. Later calls throw `.closed`.
    public func close() {
        self.observersLock.lock()
        let observers = self.observers
        self.observers.removeAll()
        self.isClosed = true
        self.observersLock.unlock()
        for continuation in observers.values {
            continuation.finish()
        }
        self.writeLock.lock()
        self.writer.close()
        self.writeLock.unlock()
        self.readLock.lock()
        self.reader.close()
        self.readLock.unlock()
    }

    /// The file and its WAL readable once the phone is unlocked after a restart (background sync, notifications),
    /// as the old storage's files.
    private static func protectFiles(at path: String) {
        #if os(iOS)
        for file in [path, path + "-wal", path + "-shm"] where FileManager.default.fileExists(atPath: file) {
            try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: file)
        }
        #endif
    }

    // MARK: Changes

    /// Every later write's change, in commit order. Ends when the store closes or the consumer stops.
    public func changes() -> AsyncStream<TlkDBChange> {
        let (stream, continuation) = AsyncStream.makeStream(of: TlkDBChange.self)
        let token = UUID()
        self.observersLock.lock()
        if self.isClosed {
            self.observersLock.unlock()
            continuation.finish()
            return stream
        }
        self.observers[token] = continuation
        self.observersLock.unlock()
        continuation.onTermination = { [weak self] _ in
            guard let self else {
                return
            }
            self.observersLock.lock()
            self.observers[token] = nil
            self.observersLock.unlock()
        }
        return stream
    }

    private func publish(_ change: TlkDBChange) {
        if change.isEmpty {
            return
        }
        self.observersLock.lock()
        let observers = Array(self.observers.values)
        self.observersLock.unlock()
        for continuation in observers {
            continuation.yield(change)
        }
    }

    // MARK: Access

    private func write<T>(_ body: (TlkSQLiteConnection) throws -> (T, TlkDBChange)) throws -> T {
        self.writeLock.lock()
        let result: (T, TlkDBChange)
        do {
            result = try self.writer.transaction {
                return try body(self.writer)
            }
        } catch {
            self.writeLock.unlock()
            throw error
        }
        self.writeLock.unlock()
        self.publish(result.1)
        return result.0
    }

    private func read<T>(_ body: (TlkSQLiteConnection) throws -> T) throws -> T {
        self.readLock.lock()
        defer {
            self.readLock.unlock()
        }
        return try self.reader.snapshot {
            return try body(self.reader)
        }
    }

    private func encode<T: Encodable>(_ value: T) throws -> Data {
        return try self.encoder.encode(value)
    }

    private func decode<T: Decodable>(_ type: T.Type, _ data: Data?, _ what: String) throws -> T {
        guard let data else {
            throw TlkDBError.corruptRecord(what)
        }
        do {
            return try self.decoder.decode(type, from: data)
        } catch {
            throw TlkDBError.corruptRecord(what)
        }
    }

    // MARK: Writing from sync (K3)

    /// Writes one sync step in one transaction, the sync state last: either all of it is stored or none.
    @discardableResult
    public func apply(_ batch: TlkSyncBatch) throws -> TlkDBChange {
        if batch.isEmpty {
            return TlkDBChange()
        }
        return try self.write { db in
            var change = TlkDBChange()
            var touched = Set<TlkPeerID>()

            if let account = batch.account {
                let previous = try db.row("SELECT peer_id FROM account WHERE k = 0", [], { $0.int64(0) })
                if previous != account.rawValue {
                    try db.run("INSERT INTO account (k, peer_id) VALUES (0, ?) ON CONFLICT(k) DO UPDATE SET peer_id = excluded.peer_id", [.int(account.rawValue)])
                    change.account = true
                }
            }
            let accountID = try db.row("SELECT peer_id FROM account WHERE k = 0", [], { $0.int64(0) })

            for peer in batch.peers {
                try db.run("INSERT INTO peers (id, body) VALUES (?, ?) ON CONFLICT(id) DO UPDATE SET body = excluded.body", [.int(peer.id.rawValue), .blob(try self.encode(peer))])
                change.peers.insert(peer.id)
                if peer.id.rawValue == accountID {
                    change.account = true
                }
            }
            if !batch.peers.isEmpty {
                // A row draws its peer's name and avatar.
                change.chatLists = true
            }

            for chat in batch.chats {
                try db.run(
                    """
                    INSERT INTO chats (peer_id, folder, pinned_rank, muted, unread, mentions, draft,
                        read_in_space, read_in_serial, read_out_space, read_out_serial, reached_start)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    ON CONFLICT(peer_id) DO UPDATE SET folder = excluded.folder, pinned_rank = excluded.pinned_rank,
                        muted = excluded.muted, unread = excluded.unread, mentions = excluded.mentions, draft = excluded.draft,
                        read_in_space = excluded.read_in_space, read_in_serial = excluded.read_in_serial,
                        read_out_space = excluded.read_out_space, read_out_serial = excluded.read_out_serial,
                        reached_start = excluded.reached_start
                    """,
                    [
                        .int(chat.id.rawValue),
                        .int(TlkDatabase.folderCode(chat.folder)),
                        .optional(chat.pinnedRank.map { Int64($0) }),
                        .bool(chat.isMuted),
                        .int(Int64(chat.unreadCount)),
                        .bool(chat.hasUnreadMentions),
                        .optional(chat.draftText),
                        .optional(chat.readIncomingUpTo.map { Int64($0.space) }),
                        .optional(chat.readIncomingUpTo.map { Int64($0.serial) }),
                        .optional(chat.readOutgoingUpTo.map { Int64($0.space) }),
                        .optional(chat.readOutgoingUpTo.map { Int64($0.serial) }),
                        .bool(chat.reachedHistoryStart),
                    ]
                )
                touched.insert(chat.id)
            }
            for id in batch.removedChats {
                try db.run("DELETE FROM chats WHERE peer_id = ?", [.int(id.rawValue)])
                change.chatLists = true
            }

            for chat in batch.clearedChats {
                try db.run("DELETE FROM messages WHERE chat = ?", [.int(chat.rawValue)])
                touched.insert(chat)
            }
            for id in batch.deletedMessages {
                try db.run("DELETE FROM messages WHERE chat = ? AND space = ? AND serial = ?", [.int(id.chat.rawValue), .int(Int64(id.space)), .int(Int64(id.serial))])
                touched.insert(id.chat)
            }
            for message in batch.messages {
                try db.run(
                    "INSERT INTO messages (chat, space, serial, date, body) VALUES (?, ?, ?, ?, ?) ON CONFLICT(chat, space, serial) DO UPDATE SET date = excluded.date, body = excluded.body",
                    [.int(message.id.chat.rawValue), .int(Int64(message.id.space)), .int(Int64(message.id.serial)), .int(Int64(message.date)), .blob(try self.encode(message))]
                )
                touched.insert(message.id.chat)
            }

            for marker in batch.readMarkers {
                if let upTo = marker.incomingUpTo {
                    try db.run("UPDATE chats SET read_in_space = ?, read_in_serial = ? WHERE peer_id = ?", [.int(Int64(upTo.space)), .int(Int64(upTo.serial)), .int(marker.chat.rawValue)])
                }
                if let upTo = marker.outgoingUpTo {
                    try db.run("UPDATE chats SET read_out_space = ?, read_out_serial = ? WHERE peer_id = ?", [.int(Int64(upTo.space)), .int(Int64(upTo.serial)), .int(marker.chat.rawValue)])
                }
                if let unread = marker.unreadCount {
                    try db.run("UPDATE chats SET unread = ? WHERE peer_id = ?", [.int(Int64(max(0, unread))), .int(marker.chat.rawValue)])
                }
                touched.insert(marker.chat)
            }

            for chat in touched {
                try TlkDatabase.refreshTop(db, chat)
            }
            if !touched.isEmpty {
                change.chatLists = true
                change.histories.formUnion(touched)
            }

            for (channel, hash) in batch.accessHashes {
                try db.run("INSERT INTO sync_channels (channel_id, pts, access_hash) VALUES (?, NULL, ?) ON CONFLICT(channel_id) DO UPDATE SET access_hash = excluded.access_hash", [.int(channel), .int(hash)])
            }
            for channelChange in batch.channelChanges {
                switch channelChange {
                case let .saved(channel, pts):
                    try db.run("INSERT INTO sync_channels (channel_id, pts, access_hash) VALUES (?, ?, NULL) ON CONFLICT(channel_id) DO UPDATE SET pts = excluded.pts", [.int(channel), .int(Int64(pts))])
                case let .removed(channel):
                    try db.run("UPDATE sync_channels SET pts = NULL WHERE channel_id = ?", [.int(channel)])
                }
            }
            if let state = batch.state {
                try db.run(
                    "INSERT INTO sync_state (k, pts, qts, seq, date) VALUES (0, ?, ?, ?, ?) ON CONFLICT(k) DO UPDATE SET pts = excluded.pts, qts = excluded.qts, seq = excluded.seq, date = excluded.date",
                    [.int(Int64(state.pts)), .int(Int64(state.qts)), .int(Int64(state.seq)), .int(Int64(state.date))]
                )
            }
            return (change, change)
        }
    }

    /// Keeps a chat's `top_*` (its newest message) in step with its messages.
    private static func refreshTop(_ db: TlkSQLiteConnection, _ chat: TlkPeerID) throws {
        let top = try db.row(
            "SELECT date, space, serial FROM messages WHERE chat = ? ORDER BY date DESC, space DESC, serial DESC LIMIT 1",
            [.int(chat.rawValue)],
            { ($0.int64(0), $0.int64(1), $0.int64(2)) }
        )
        try db.run(
            "UPDATE chats SET top_date = ?, top_space = ?, top_serial = ? WHERE peer_id = ?",
            [.optional(top?.0), .optional(top?.1), .optional(top?.2), .int(chat.rawValue)]
        )
    }

    /// Writes a text the account is sending into the local id space, before the network has it; the sync step that
    /// learns its cloud id deletes this one and writes the sent one (`TlkSyncBatch.messages`/`deletedMessages`).
    public func insertLocalMessage(text: String, to chat: TlkPeerID, replyTo: TlkMessageID?, date: Int32) throws -> TlkMessage {
        return try self.write { db in
            let known = try db.row("SELECT 1 FROM chats WHERE peer_id = ?", [.int(chat.rawValue)], { _ in true }) ?? false
            guard known else {
                throw TlkContractError.notFound
            }
            let author = try db.row("SELECT peer_id FROM account WHERE k = 0", [], { $0.int64(0) })
            let serial = try db.row(
                "SELECT COALESCE(MAX(serial), 0) + 1 FROM messages WHERE chat = ? AND space = ?",
                [.int(chat.rawValue), .int(Int64(TlkDatabase.localSpace))],
                { $0.int32(0) }
            ) ?? 1
            let message = TlkMessage(
                id: TlkMessageID(chat: chat, space: TlkDatabase.localSpace, serial: serial),
                date: date,
                author: author.map { TlkPeerID(rawValue: $0) },
                delivery: .sending,
                text: text,
                replyTo: replyTo
            )
            try db.run(
                "INSERT INTO messages (chat, space, serial, date, body) VALUES (?, ?, ?, ?, ?)",
                [.int(chat.rawValue), .int(Int64(TlkDatabase.localSpace)), .int(Int64(serial)), .int(Int64(date)), .blob(try self.encode(message))]
            )
            try TlkDatabase.refreshTop(db, chat)
            return (message, TlkDBChange(chatLists: true, histories: [chat]))
        }
    }

    // MARK: The sign-in key

    /// Stores the sign-in key carried over from the old storage (or a new sign-in). Idempotent: the same key again
    /// writes nothing. Another account's key drops the cached data of the previous one.
    @discardableResult
    public func importLoginKey(_ key: TlkLoginKey, source: String, now: Int32) throws -> TlkLoginKeyImport {
        guard key.isUsable else {
            return .rejected
        }
        return try self.write { db in
            let body = try self.encode(key)
            let existing = try db.row("SELECT peer_id, body FROM login_key WHERE k = 0", [], { ($0.int64(0), $0.blob(1)) })
            let outcome: TlkLoginKeyImport
            var change = TlkDBChange()
            if let existing {
                if existing.1 == body {
                    return (.unchanged, change)
                }
                if existing.0 == key.peerId {
                    outcome = .replaced
                } else {
                    outcome = .switchedAccount
                }
            } else {
                outcome = .imported
            }
            let accountID = try db.row("SELECT peer_id FROM account WHERE k = 0", [], { $0.int64(0) })
            if outcome == .switchedAccount || (accountID != nil && accountID != key.peerId) {
                for table in TlkDBSchema.current.cacheTables {
                    try db.execute("DELETE FROM \(table)")
                }
                change.all = true
            }
            try db.run(
                "INSERT INTO login_key (k, peer_id, key_id, body, source, imported_at) VALUES (0, ?, ?, ?, ?, ?) ON CONFLICT(k) DO UPDATE SET peer_id = excluded.peer_id, key_id = excluded.key_id, body = excluded.body, source = excluded.source, imported_at = excluded.imported_at",
                [.int(key.peerId), .int(key.masterDatacenterKeyId), .blob(body), .text(source), .int(Int64(now))]
            )
            if accountID != key.peerId {
                try db.run("INSERT INTO account (k, peer_id) VALUES (0, ?) ON CONFLICT(k) DO UPDATE SET peer_id = excluded.peer_id", [.int(key.peerId)])
                change.account = true
            }
            return (outcome, change)
        }
    }

    /// The stored sign-in key, if any.
    public func loginKey() throws -> TlkLoginKey? {
        return try self.read { db in
            guard let body = try db.row("SELECT body FROM login_key WHERE k = 0", [], { $0.blob(0) }) else {
                return nil
            }
            return try self.decode(TlkLoginKey.self, body, "login_key")
        }
    }

    // MARK: Reading

    /// The sync layer's state for `mthell_sync_new`.
    public func syncSnapshot() throws -> TlkSyncSnapshot {
        return try self.read { db in
            let state = try db.row("SELECT pts, qts, seq, date FROM sync_state WHERE k = 0", [], {
                TlkSyncState(pts: $0.int32(0), qts: $0.int32(1), seq: $0.int32(2), date: $0.int32(3))
            })
            let channels = try db.rows("SELECT channel_id, pts, access_hash FROM sync_channels ORDER BY channel_id", [], {
                TlkSyncChannel(channelID: $0.int64(0), pts: $0.optionalInt64(1).map { Int32(truncatingIfNeeded: $0) }, accessHash: $0.optionalInt64(2))
            })
            return TlkSyncSnapshot(state: state, channels: channels)
        }
    }

    public func accountID() throws -> TlkPeerID? {
        return try self.read { db in
            return try db.row("SELECT peer_id FROM account WHERE k = 0", [], { TlkPeerID(rawValue: $0.int64(0)) })
        }
    }

    /// The signed-in account with its profile, or `nil` before the store knows it.
    public func account() throws -> TlkAccount? {
        return try self.read { db in
            guard let id = try db.row("SELECT peer_id FROM account WHERE k = 0", [], { TlkPeerID(rawValue: $0.int64(0)) }) else {
                return nil
            }
            return TlkAccount(id: id, profile: try self.peer(db, id))
        }
    }

    public func peer(_ id: TlkPeerID) throws -> TlkPeer? {
        return try self.read { db in
            return try self.peer(db, id)
        }
    }

    private func peer(_ db: TlkSQLiteConnection, _ id: TlkPeerID) throws -> TlkPeer? {
        guard let body = try db.row("SELECT body FROM peers WHERE id = ?", [.int(id.rawValue)], { $0.blob(0) }) else {
            return nil
        }
        return try self.decode(TlkPeer.self, body, "peer \(id.rawValue)")
    }

    public func chatRecord(_ id: TlkPeerID) throws -> TlkChatRecord? {
        return try self.read { db in
            return try db.row("SELECT \(TlkDatabase.chatColumns) FROM chats WHERE peer_id = ?", [.int(id.rawValue)], { TlkDatabase.chatRecord($0) })
        }
    }

    /// The top `limit` rows of `folder`, in list order (`TlkChatPosition.isAbove`), as one snapshot.
    public func chatListPage(folder: TlkChatFolder, limit: Int) throws -> TlkChatListPage {
        let capped = max(1, limit)
        return try self.read { db in
            // The SQL order is TlkChatPosition's: pinned first by rank; then the newest last message; ties by the
            // last message's id (chat first), chats without messages after those with, and among equal positions by
            // peer id ascending (TlkChatListPage.assemble).
            let rows = try db.rows(
                """
                SELECT \(TlkDatabase.chatColumns), top_date, top_space, top_serial FROM chats WHERE folder = ?
                ORDER BY (pinned_rank IS NULL), pinned_rank, COALESCE(top_date, 0) DESC, (top_serial IS NULL),
                    CASE WHEN top_serial IS NULL THEN peer_id END ASC, peer_id DESC, top_space DESC, top_serial DESC
                LIMIT ?
                """,
                [.int(TlkDatabase.folderCode(folder)), .int(Int64(capped + 1))],
                { statement -> (TlkChatRecord, TlkMessageID?) in
                    let record = TlkDatabase.chatRecord(statement)
                    var top: TlkMessageID?
                    // Columns 12…14: top_date, top_space, top_serial.
                    if !statement.isNull(14) {
                        top = TlkMessageID(chat: record.id, space: statement.int32(13), serial: statement.int32(14))
                    }
                    return (record, top)
                }
            )
            var chats: [TlkChat] = []
            for (record, top) in rows.prefix(capped) {
                var last: TlkMessage?
                if let top {
                    last = try self.message(db, top)
                }
                chats.append(TlkChat(
                    id: record.id,
                    peer: try self.peer(db, record.id),
                    lastMessage: last,
                    unreadCount: record.unreadCount,
                    isMuted: record.isMuted,
                    hasUnreadMentions: record.hasUnreadMentions,
                    draftText: record.draftText,
                    position: TlkChatPosition(pinnedRank: record.pinnedRank, date: last?.date ?? 0, tieBreaker: last?.id)
                ))
            }
            let page = TlkChatListPage.assemble(folder: folder, rows: chats, hasMore: rows.count > capped, isLoading: false)
            return page
        }
    }

    private func message(_ db: TlkSQLiteConnection, _ id: TlkMessageID) throws -> TlkMessage? {
        guard let body = try db.row(
            "SELECT body FROM messages WHERE chat = ? AND space = ? AND serial = ?",
            [.int(id.chat.rawValue), .int(Int64(id.space)), .int(Int64(id.serial))],
            { $0.blob(0) }
        ) else {
            return nil
        }
        return try self.decode(TlkMessage.self, body, "message \(id)")
    }

    public func message(_ id: TlkMessageID) throws -> TlkMessage? {
        return try self.read { db in
            return try self.message(db, id)
        }
    }

    /// The window `request` names, by `TlkHistoryWindow`'s rule over the stored history. `hasOlder` is also true while
    /// the store does not hold the chat's first message (the server has older ones).
    public func historyPage(_ request: TlkHistoryRequest) throws -> TlkHistoryPage {
        let limit = request.limit
        let chat = request.chat.rawValue
        return try self.read { db in
            let record = try db.row("SELECT \(TlkDatabase.chatColumns) FROM chats WHERE peer_id = ?", [.int(chat)], { TlkDatabase.chatRecord($0) })
            let decodeRow: (TlkSQLiteStatement) throws -> TlkMessage = { statement in
                return try self.decode(TlkMessage.self, statement.blob(0), "message in \(chat)")
            }
            // Up to limit + 1 on each side of the anchor: enough for the window and to know whether more lie beyond.
            var before: [TlkMessage] = []
            var after: [TlkMessage] = []
            switch request.anchor {
            case .latest:
                before = try db.rows(
                    "SELECT body FROM messages WHERE chat = ? ORDER BY date DESC, space DESC, serial DESC LIMIT ?",
                    [.int(chat), .int(Int64(limit + 1))], decodeRow
                )
            case .oldest:
                after = try db.rows(
                    "SELECT body FROM messages WHERE chat = ? ORDER BY date ASC, space ASC, serial ASC LIMIT ?",
                    [.int(chat), .int(Int64(limit + 1))], decodeRow
                )
            case let .around(point):
                let date = Int64(point.date)
                let space = Int64(point.message.space)
                let serial = Int64(point.message.serial)
                // Messages of this chat only, so the point's chat does not take part in the order.
                before = try db.rows(
                    """
                    SELECT body FROM messages WHERE chat = ? AND (date < ? OR (date = ? AND (space < ? OR (space = ? AND serial < ?))))
                    ORDER BY date DESC, space DESC, serial DESC LIMIT ?
                    """,
                    [.int(chat), .int(date), .int(date), .int(space), .int(space), .int(serial), .int(Int64(limit + 1))], decodeRow
                )
                after = try db.rows(
                    """
                    SELECT body FROM messages WHERE chat = ? AND (date > ? OR (date = ? AND (space > ? OR (space = ? AND serial >= ?))))
                    ORDER BY date ASC, space ASC, serial ASC LIMIT ?
                    """,
                    [.int(chat), .int(date), .int(date), .int(space), .int(space), .int(serial), .int(Int64(limit + 1))], decodeRow
                )
            }
            let olderBeyond = before.count > limit
            let newerBeyond = after.count > limit
            let combined = Array(before.prefix(limit).reversed()) + Array(after.prefix(limit))
            let points = combined.map(\.point)
            let window: Range<Int>
            switch request.anchor {
            case .latest:
                window = TlkHistoryWindow.range(for: .latest, in: points, limit: limit)
            case .oldest:
                window = TlkHistoryWindow.range(for: .oldest, in: points, limit: limit)
            case .around:
                // The anchor sits at index `before.count` of `combined`; the rule is the same as over the whole history.
                let anchorPoint: TlkHistoryPoint
                if let first = after.first {
                    anchorPoint = first.point
                } else if let last = combined.last {
                    anchorPoint = TlkHistoryPoint(message: last.id, date: last.date + 1)
                } else {
                    anchorPoint = TlkHistoryPoint(message: TlkMessageID(chat: request.chat, space: 0, serial: 0), date: 0)
                }
                window = TlkHistoryWindow.range(for: .around(anchorPoint), in: points, limit: limit)
            }
            let reachedStart = record?.reachedHistoryStart ?? false
            return TlkHistoryPage.assemble(
                chat: request.chat,
                messages: Array(combined[window]),
                hasOlder: window.lowerBound > 0 || olderBeyond || !reachedStart,
                hasNewer: window.upperBound < combined.count || newerBeyond,
                isLoading: false,
                readIncomingUpTo: record?.readIncomingUpTo,
                readOutgoingUpTo: record?.readOutgoingUpTo
            )
        }
    }

    /// Counts for tests and diagnostics.
    public func counts() throws -> (peers: Int, chats: Int, messages: Int) {
        return try self.read { db in
            let peers = try db.row("SELECT COUNT(*) FROM peers", [], { Int($0.int64(0)) }) ?? 0
            let chats = try db.row("SELECT COUNT(*) FROM chats", [], { Int($0.int64(0)) }) ?? 0
            let messages = try db.row("SELECT COUNT(*) FROM messages", [], { Int($0.int64(0)) }) ?? 0
            return (peers, chats, messages)
        }
    }

    // MARK: Columns

    private static let chatColumns = "peer_id, folder, pinned_rank, muted, unread, mentions, draft, read_in_space, read_in_serial, read_out_space, read_out_serial, reached_start"

    private static func chatRecord(_ statement: TlkSQLiteStatement) -> TlkChatRecord {
        let id = TlkPeerID(rawValue: statement.int64(0))
        var readIn: TlkMessageID?
        if !statement.isNull(7), !statement.isNull(8) {
            readIn = TlkMessageID(chat: id, space: statement.int32(7), serial: statement.int32(8))
        }
        var readOut: TlkMessageID?
        if !statement.isNull(9), !statement.isNull(10) {
            readOut = TlkMessageID(chat: id, space: statement.int32(9), serial: statement.int32(10))
        }
        return TlkChatRecord(
            id: id,
            folder: statement.int64(1) == 1 ? .archive : .main,
            pinnedRank: statement.optionalInt64(2).map { UInt16(clamping: $0) },
            isMuted: statement.bool(3),
            unreadCount: statement.int32(4),
            hasUnreadMentions: statement.bool(5),
            draftText: statement.text(6),
            readIncomingUpTo: readIn,
            readOutgoingUpTo: readOut,
            reachedHistoryStart: statement.bool(11)
        )
    }

    private static func folderCode(_ folder: TlkChatFolder) -> Int64 {
        switch folder {
        case .main:
            return 0
        case .archive:
            return 1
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
