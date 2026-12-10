import XCTest
import TlkModel
import TlkDB

private let me = TlkPeer(id: TlkPeerID(rawValue: 1), kind: .user, title: "Я")
private let anna = TlkPeer(id: TlkPeerID(rawValue: 2), kind: .user, title: "Анна", username: "anna")
private let news = TlkPeer(id: TlkPeerID(rawValue: 3), kind: .channel, title: "Новости", isVerified: true)

private func message(_ chat: TlkPeerID, _ serial: Int32, date: Int32, space: Int32 = 0, text: String = "msg", incoming: Bool = true) -> TlkMessage {
    return TlkMessage(
        id: TlkMessageID(chat: chat, space: space, serial: serial),
        date: date,
        author: incoming ? chat : me.id,
        delivery: incoming ? .incoming : .sent,
        text: text
    )
}

private func temporaryPath() -> String {
    let directory = (NSTemporaryDirectory() as NSString).appendingPathComponent("tlkdb-\(UUID().uuidString)")
    return (directory as NSString).appendingPathComponent("data.sqlite")
}

private func usableKey(peer: Int64, keyByte: UInt8 = 7, keyId: Int64 = 42) -> TlkLoginKey {
    return TlkLoginKey(
        masterDatacenterId: 2,
        peerId: peer,
        masterDatacenterKey: Data(repeating: keyByte, count: 256),
        masterDatacenterKeyId: keyId,
        notificationEncryptionKeyId: Data([1, 2]),
        notificationEncryptionKey: Data(repeating: 3, count: 256),
        additionalDatacenterKeys: [4: TlkLoginKey.DatacenterKey(id: 4, keyId: 9, key: Data(repeating: 5, count: 256))]
    )
}

/// A schema one step newer than this build's: `extra` appended.
private func schema(adding extra: [String]) -> TlkDBSchema {
    let current = TlkDBSchema.current
    return TlkDBSchema(
        migrations: current.migrations + [TlkDBMigration(version: current.version + 1, statements: extra)],
        cacheTables: current.cacheTables
    )
}

final class TlkDBSchemaTests: XCTestCase {
    func testCreatesThenReopensAtTheCurrentVersion() throws {
        let path = temporaryPath()
        let first = try TlkDatabase(path: path)
        XCTAssertEqual(first.openOutcome, .created)
        try first.apply(TlkSyncBatch(account: me.id, peers: [me]))
        first.close()

        let second = try TlkDatabase(path: path)
        XCTAssertEqual(second.openOutcome, .current)
        XCTAssertEqual(try second.account()?.profile, me)
    }

    func testMigratesForwardKeepingData() throws {
        let path = temporaryPath()
        let old = try TlkDatabase(path: path)
        try old.apply(TlkSyncBatch(peers: [anna], chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10)]))
        old.close()

        let newer = try TlkDatabase(path: path, schema: schema(adding: ["ALTER TABLE peers ADD COLUMN extra INTEGER"]))
        XCTAssertEqual(newer.openOutcome, .migrated(from: TlkDBSchema.current.version))
        XCTAssertEqual(try newer.peer(anna.id), anna)
        XCTAssertEqual(try newer.counts().messages, 1)
    }

    func testDowngradeDropsTheCacheButKeepsTheLoginKey() throws {
        let path = temporaryPath()
        let newer = try TlkDatabase(path: path, schema: schema(adding: ["CREATE INDEX IF NOT EXISTS peers_extra ON peers (body)"]))
        XCTAssertEqual(try newer.importLoginKey(usableKey(peer: me.id.rawValue), source: "test", now: 1), .imported)
        try newer.apply(TlkSyncBatch(peers: [me, anna], chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10)], state: TlkSyncState(pts: 5, qts: 0, seq: 1, date: 10)))
        newer.close()

        let older = try TlkDatabase(path: path)
        XCTAssertEqual(older.openOutcome, .reset(from: TlkDBSchema.current.version + 1))
        XCTAssertEqual(try older.counts().peers, 0)
        XCTAssertEqual(try older.counts().messages, 0)
        XCTAssertNil(try older.syncSnapshot().state)
        XCTAssertEqual(try older.loginKey(), usableKey(peer: me.id.rawValue))
        XCTAssertEqual(try older.accountID(), me.id)
    }

    func testAStepFailingOnOldDataDropsTheCache() throws {
        let path = temporaryPath()
        let old = try TlkDatabase(path: path)
        try old.apply(TlkSyncBatch(chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10), message(anna.id, 2, date: 10)]))
        old.close()

        // Two messages share a date, so the unique index fails on the data, not on its text.
        let newer = try TlkDatabase(path: path, schema: schema(adding: ["CREATE UNIQUE INDEX one_per_date ON messages (chat, date)"]))
        XCTAssertEqual(newer.openOutcome, .reset(from: TlkDBSchema.current.version))
        XCTAssertEqual(try newer.counts().messages, 0)
        try newer.apply(TlkSyncBatch(messages: [message(anna.id, 3, date: 11)]))
        XCTAssertEqual(try newer.counts().messages, 1)
    }
}

final class TlkDBStoreTests: XCTestCase {
    func testWritesAndReadsBack() throws {
        let db = try TlkDatabase(path: temporaryPath())
        let readIn = TlkMessageID(chat: anna.id, space: 0, serial: 2)
        try db.apply(TlkSyncBatch(
            account: me.id,
            peers: [me, anna, news],
            chats: [
                TlkChatRecord(id: anna.id, unreadCount: 1, draftText: "черновик", readIncomingUpTo: readIn),
                TlkChatRecord(id: news.id, folder: .archive, pinnedRank: 0, isMuted: true, hasUnreadMentions: true),
            ],
            messages: [message(anna.id, 1, date: 10), message(anna.id, 2, date: 11), message(anna.id, 3, date: 12, text: "привет")]
        ))

        XCTAssertEqual(try db.account(), TlkAccount(id: me.id, profile: me))
        XCTAssertEqual(try db.peer(news.id), news)
        XCTAssertNil(try db.peer(TlkPeerID(rawValue: 99)))
        let record = try XCTUnwrap(try db.chatRecord(news.id))
        XCTAssertEqual(record.folder, .archive)
        XCTAssertEqual(record.pinnedRank, 0)
        XCTAssertTrue(record.isMuted)
        XCTAssertTrue(record.hasUnreadMentions)
        XCTAssertEqual(try db.message(TlkMessageID(chat: anna.id, space: 0, serial: 3))?.text, "привет")

        let main = try db.chatListPage(folder: .main, limit: 10)
        XCTAssertEqual(main.chats.map(\.id), [anna.id])
        XCTAssertEqual(main.chats.first?.peer, anna)
        XCTAssertEqual(main.chats.first?.lastMessage?.id.serial, 3)
        XCTAssertEqual(main.chats.first?.draftText, "черновик")
        XCTAssertEqual(main.chats.first?.unreadCount, 1)
        let archive = try db.chatListPage(folder: .archive, limit: 10)
        XCTAssertEqual(archive.chats.map(\.id), [news.id])
        XCTAssertNil(archive.chats.first?.lastMessage)

        let page = try db.historyPage(TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 10))
        XCTAssertEqual(page.messages.map(\.id.serial), [1, 2, 3])
        XCTAssertEqual(page.readIncomingUpTo, readIn)
        XCTAssertEqual(page.unreadIncomingCount, 1)
        XCTAssertTrue(page.hasOlder, "the first message is not known to be the chat's first")
    }

    func testEditsDeletesReadMarkersAndClearing() throws {
        let db = try TlkDatabase(path: temporaryPath())
        var five: [TlkMessage] = []
        for serial in Int32(1) ... 5 {
            five.append(message(anna.id, serial, date: 10 + serial))
        }
        try db.apply(TlkSyncBatch(chats: [TlkChatRecord(id: anna.id, reachedHistoryStart: true)], messages: five))
        try db.apply(TlkSyncBatch(
            messages: [message(anna.id, 2, date: 12, text: "исправлено")],
            deletedMessages: [TlkMessageID(chat: anna.id, space: 0, serial: 5)],
            readMarkers: [TlkReadMarker(chat: anna.id, incomingUpTo: TlkMessageID(chat: anna.id, space: 0, serial: 4), outgoingUpTo: TlkMessageID(chat: anna.id, space: 0, serial: 1), unreadCount: 0)]
        ))
        let page = try db.historyPage(TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 10))
        XCTAssertEqual(page.messages.map(\.id.serial), [1, 2, 3, 4])
        XCTAssertEqual(page.messages[1].text, "исправлено")
        XCTAssertFalse(page.hasOlder)
        XCTAssertEqual(page.readIncomingUpTo?.serial, 4)
        XCTAssertEqual(page.readOutgoingUpTo?.serial, 1)
        XCTAssertEqual(try db.chatListPage(folder: .main, limit: 5).chats.first?.lastMessage?.id.serial, 4)
        XCTAssertEqual(try db.chatRecord(anna.id)?.unreadCount, 0)

        try db.apply(TlkSyncBatch(clearedChats: [anna.id]))
        XCTAssertEqual(try db.historyPage(TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 10)).messages, [])
        XCTAssertNil(try db.chatListPage(folder: .main, limit: 5).chats.first?.lastMessage)

        try db.apply(TlkSyncBatch(removedChats: [anna.id]))
        XCTAssertEqual(try db.chatListPage(folder: .main, limit: 5).chats, [])
    }

    func testLocalSendIsReplacedByTheSentMessage() throws {
        let db = try TlkDatabase(path: temporaryPath())
        try db.apply(TlkSyncBatch(account: me.id, chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10)]))
        let local = try db.insertLocalMessage(text: "ура", to: anna.id, replyTo: nil, date: 20)
        XCTAssertEqual(local.id.space, TlkDatabase.localSpace)
        XCTAssertEqual(local.delivery, .sending)
        XCTAssertEqual(local.author, me.id)
        let second = try db.insertLocalMessage(text: "ещё", to: anna.id, replyTo: local.id, date: 21)
        XCTAssertEqual(second.id.serial, local.id.serial + 1)
        XCTAssertThrowsError(try db.insertLocalMessage(text: "x", to: TlkPeerID(rawValue: 99), replyTo: nil, date: 22))

        let sent = TlkMessage(id: TlkMessageID(chat: anna.id, space: 0, serial: 2), date: 20, author: me.id, delivery: .sent, text: "ура")
        try db.apply(TlkSyncBatch(messages: [sent], deletedMessages: [local.id]))
        let page = try db.historyPage(TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 10))
        XCTAssertEqual(page.messages.map(\.id), [TlkMessageID(chat: anna.id, space: 0, serial: 1), sent.id, second.id])
        XCTAssertEqual(try db.chatListPage(folder: .main, limit: 1).chats.first?.lastMessage?.id, second.id)
    }

    /// The SQL order of the list is the contract's (`TlkChatListPage.assemble` over every row), for every limit.
    func testChatListOrderIsTheContractRule() throws {
        let db = try TlkDatabase(path: temporaryPath())
        var records: [TlkChatRecord] = []
        var messages: [TlkMessage] = []
        var peers: [TlkPeer] = []
        for index in Int64(10) ..< 40 {
            let id = TlkPeerID(rawValue: index)
            peers.append(TlkPeer(id: id, kind: .user, title: "p\(index)"))
            let pinned: UInt16? = index % 9 == 0 ? UInt16(index % 4) : nil
            records.append(TlkChatRecord(id: id, pinnedRank: pinned))
            // Dates repeat across chats (ties by message id), some chats have no messages, one has a local message.
            if index % 7 != 0 {
                messages.append(message(id, Int32(index % 3) + 1, date: Int32(100 + index % 5)))
            }
            if index == 33 {
                messages.append(message(id, 1, date: 104, space: TlkDatabase.localSpace))
            }
        }
        try db.apply(TlkSyncBatch(peers: peers, chats: records, messages: messages))

        var expectedRows: [TlkChat] = []
        for record in records {
            let last = messages.filter { $0.id.chat == record.id }.max(by: { $0.point < $1.point })
            expectedRows.append(TlkChat(
                id: record.id,
                peer: peers.first(where: { $0.id == record.id }),
                lastMessage: last,
                unreadCount: 0,
                isMuted: false,
                position: TlkChatPosition(pinnedRank: record.pinnedRank, date: last?.date ?? 0, tieBreaker: last?.id)
            ))
        }
        let expected = TlkChatListPage.assemble(folder: .main, rows: expectedRows, hasMore: false, isLoading: false).chats
        for limit in [1, 2, 5, 17, 30, 31, 100] {
            let page = try db.chatListPage(folder: .main, limit: limit)
            XCTAssertEqual(page.chats, Array(expected.prefix(limit)), "limit \(limit)")
            XCTAssertEqual(page.hasMore, expected.count > limit, "limit \(limit)")
        }
    }

    /// History windows are `TlkHistoryWindow.range` over the whole sorted history, for every anchor and limit.
    func testHistoryWindowsAreTheContractRule() throws {
        let db = try TlkDatabase(path: temporaryPath())
        var all: [TlkMessage] = []
        for serial in Int32(1) ... 25 {
            // Pairs share a date; one local message sits among the cloud ones.
            all.append(message(anna.id, serial, date: 100 + serial / 2))
        }
        all.append(message(anna.id, 1, date: 107, space: TlkDatabase.localSpace))
        // Another chat's messages must not leak in.
        all.append(message(news.id, 1, date: 107))
        try db.apply(TlkSyncBatch(chats: [TlkChatRecord(id: anna.id, reachedHistoryStart: true)], messages: all))

        let sorted = all.filter { $0.id.chat == anna.id }.sorted(by: { $0.point < $1.point })
        let points = sorted.map(\.point)
        var anchors: [TlkHistoryAnchor] = [.latest, .oldest]
        for message in sorted {
            anchors.append(.around(message.point))
        }
        anchors.append(.around(TlkHistoryPoint(message: TlkMessageID(chat: anna.id, space: 0, serial: 0), date: 0)))
        anchors.append(.around(TlkHistoryPoint(message: TlkMessageID(chat: anna.id, space: 0, serial: 99), date: 999)))
        anchors.append(.around(TlkHistoryPoint(message: TlkMessageID(chat: anna.id, space: 0, serial: 0), date: 106)))
        for limit in [1, 2, 4, 7, 26, 40] {
            for anchor in anchors {
                let window = TlkHistoryWindow.range(for: anchor, in: points, limit: limit)
                let page = try db.historyPage(TlkHistoryRequest(chat: anna.id, anchor: anchor, limit: limit))
                XCTAssertEqual(page.messages.map(\.id), sorted[window].map(\.id), "\(anchor) limit \(limit)")
                XCTAssertEqual(page.hasOlder, window.lowerBound > 0, "\(anchor) limit \(limit)")
                XCTAssertEqual(page.hasNewer, window.upperBound < sorted.count, "\(anchor) limit \(limit)")
            }
        }
        XCTAssertEqual(try db.historyPage(TlkHistoryRequest(chat: TlkPeerID(rawValue: 77), anchor: .latest, limit: 5)).messages, [])
    }

    /// The sync state goes in with the data in one transaction: a step that fails leaves neither.
    func testABatchIsAllOrNothing() throws {
        let db = try TlkDatabase(path: temporaryPath(), schema: schema(adding: [
            "CREATE TRIGGER no_negative_pts BEFORE INSERT ON sync_state WHEN NEW.pts < 0 BEGIN SELECT RAISE(ABORT, 'negative pts'); END",
        ]))
        XCTAssertThrowsError(try db.apply(TlkSyncBatch(
            peers: [anna],
            chats: [TlkChatRecord(id: anna.id)],
            messages: [message(anna.id, 1, date: 10)],
            state: TlkSyncState(pts: -1, qts: 0, seq: 0, date: 0)
        )))
        XCTAssertEqual(try db.counts().peers, 0)
        XCTAssertEqual(try db.counts().messages, 0)
        XCTAssertNil(try db.syncSnapshot().state)
    }

    /// What the sync layer (K3) commits survives a restart: `mthell_sync_new` gets it back.
    func testSyncStateSurvivesARestart() throws {
        let path = temporaryPath()
        let db = try TlkDatabase(path: path)
        XCTAssertEqual(try db.syncSnapshot(), TlkSyncSnapshot(state: nil, channels: []))
        try db.apply(TlkSyncBatch(
            state: TlkSyncState(pts: 100, qts: 3, seq: 7, date: 1_700_000_000),
            channelChanges: [.saved(channelID: 500, pts: 10), .saved(channelID: 600, pts: 20), .saved(channelID: 500, pts: 11)],
            accessHashes: [500: -9, 700: 77]
        ))
        try db.apply(TlkSyncBatch(state: TlkSyncState(pts: 101, qts: 3, seq: 8, date: 1_700_000_001), channelChanges: [.removed(channelID: 600)]))
        db.close()

        let reopened = try TlkDatabase(path: path)
        let snapshot = try reopened.syncSnapshot()
        XCTAssertEqual(snapshot.state, TlkSyncState(pts: 101, qts: 3, seq: 8, date: 1_700_000_001))
        XCTAssertEqual(snapshot.channels, [
            TlkSyncChannel(channelID: 500, pts: 11, accessHash: -9),
            TlkSyncChannel(channelID: 600, pts: nil, accessHash: nil),
            TlkSyncChannel(channelID: 700, pts: nil, accessHash: 77),
        ])
        XCTAssertEqual(snapshot.followed.map(\.channelID), [500])
    }

    /// The app and an extension (two stores on one file) write and read at once: every read sees whole batches.
    func testConcurrentWritersAndReadersSeeWholeBatches() async throws {
        let path = temporaryPath()
        let app = try TlkDatabase(path: path)
        let chats = (0 ..< 4).map { TlkPeerID(rawValue: 100 + Int64($0)) }
        try app.apply(TlkSyncBatch(chats: chats.map { TlkChatRecord(id: $0) }))
        let extensionStore = try TlkDatabase(path: path)
        let stores = [app, extensionStore]
        let rounds = 40

        try await withThrowingTaskGroup(of: Void.self) { group in
            for (index, chat) in chats.enumerated() {
                let store = stores[index % 2]
                group.addTask {
                    for round in 0 ..< rounds {
                        // Two messages per batch: a reader that sees an odd count saw half a batch.
                        let serial = Int32(round * 2 + 1)
                        try store.apply(TlkSyncBatch(messages: [
                            message(chat, serial, date: 1000 + serial),
                            message(chat, serial + 1, date: 1000 + serial + 1),
                        ], state: TlkSyncState(pts: serial, qts: 0, seq: 0, date: 0)))
                    }
                }
            }
            for index in 0 ..< 4 {
                let store = stores[index % 2]
                group.addTask {
                    for _ in 0 ..< rounds {
                        for chat in chats {
                            let page = try store.historyPage(TlkHistoryRequest(chat: chat, anchor: .latest, limit: 1000))
                            XCTAssertEqual(page.messages.count % 2, 0)
                        }
                        _ = try store.chatListPage(folder: .main, limit: 10)
                    }
                }
            }
            try await group.waitForAll()
        }
        XCTAssertEqual(try app.counts().messages, chats.count * rounds * 2)
        XCTAssertEqual(try extensionStore.counts().messages, chats.count * rounds * 2)
    }
}

final class TlkLoginKeyTests: XCTestCase {
    /// The old app's account backup (`AccountBackupData`) as JSON decodes as a key with the same values.
    func testDecodesTheOldBackupShape() throws {
        let key = Data(repeating: 7, count: 256).base64EncodedString()
        let notification = Data(repeating: 3, count: 256).base64EncodedString()
        let json = """
        {"masterDatacenterId":2,"peerId":123456,"masterDatacenterKey":"\(key)","masterDatacenterKeyId":-42,\
        "notificationEncryptionKeyId":"AQI=","notificationEncryptionKey":"\(notification)"}
        """
        let decoded = try JSONDecoder().decode(TlkLoginKey.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.masterDatacenterId, 2)
        XCTAssertEqual(decoded.peerId, 123456)
        XCTAssertEqual(decoded.masterDatacenterKey, Data(repeating: 7, count: 256))
        XCTAssertEqual(decoded.masterDatacenterKeyId, -42)
        XCTAssertEqual(decoded.notificationEncryptionKeyId, Data([1, 2]))
        XCTAssertEqual(decoded.additionalDatacenterKeys, [:])
        XCTAssertTrue(decoded.isUsable)

        let full = usableKey(peer: 5)
        XCTAssertEqual(try JSONDecoder().decode(TlkLoginKey.self, from: JSONEncoder().encode(full)), full)
    }

    func testImportIsIdempotentAndSurvivesARestart() throws {
        let path = temporaryPath()
        let db = try TlkDatabase(path: path)
        XCTAssertNil(try db.loginKey())
        XCTAssertEqual(try db.importLoginKey(usableKey(peer: me.id.rawValue), source: "legacy", now: 1), .imported)
        XCTAssertEqual(try db.importLoginKey(usableKey(peer: me.id.rawValue), source: "legacy", now: 2), .unchanged)
        XCTAssertEqual(try db.accountID(), me.id)
        db.close()

        let reopened = try TlkDatabase(path: path)
        XCTAssertEqual(try reopened.loginKey(), usableKey(peer: me.id.rawValue))
        XCTAssertEqual(try reopened.importLoginKey(usableKey(peer: me.id.rawValue), source: "legacy", now: 3), .unchanged)
    }

    func testANewKeyOfTheSameAccountKeepsTheData() throws {
        let db = try TlkDatabase(path: temporaryPath())
        try db.importLoginKey(usableKey(peer: me.id.rawValue), source: "legacy", now: 1)
        try db.apply(TlkSyncBatch(chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10)]))
        XCTAssertEqual(try db.importLoginKey(usableKey(peer: me.id.rawValue, keyByte: 8, keyId: 43), source: "signin", now: 2), .replaced)
        XCTAssertEqual(try db.loginKey()?.masterDatacenterKeyId, 43)
        XCTAssertEqual(try db.counts().messages, 1)
    }

    func testAnotherAccountsKeyDropsTheOldData() throws {
        let db = try TlkDatabase(path: temporaryPath())
        try db.importLoginKey(usableKey(peer: me.id.rawValue), source: "legacy", now: 1)
        try db.apply(TlkSyncBatch(peers: [anna], chats: [TlkChatRecord(id: anna.id)], messages: [message(anna.id, 1, date: 10)], state: TlkSyncState(pts: 1, qts: 0, seq: 0, date: 0)))
        XCTAssertEqual(try db.importLoginKey(usableKey(peer: 777), source: "signin", now: 2), .switchedAccount)
        XCTAssertEqual(try db.accountID(), TlkPeerID(rawValue: 777))
        XCTAssertEqual(try db.counts().peers, 0)
        XCTAssertEqual(try db.counts().messages, 0)
        XCTAssertNil(try db.syncSnapshot().state)
    }

    func testAnUnusableKeyIsRejected() throws {
        let db = try TlkDatabase(path: temporaryPath())
        var short = usableKey(peer: me.id.rawValue)
        short.masterDatacenterKey = Data(repeating: 1, count: 16)
        XCTAssertEqual(try db.importLoginKey(short, source: "legacy", now: 1), .rejected)
        var noPeer = usableKey(peer: 0)
        noPeer.peerId = 0
        XCTAssertEqual(try db.importLoginKey(noPeer, source: "legacy", now: 1), .rejected)
        XCTAssertNil(try db.loginKey())
        XCTAssertNil(try db.accountID())
    }
}

/// The store through the contract only (`TlkSession`), as a screen would use it.
final class TlkDBSessionTests: XCTestCase {
    private func filled() throws -> (TlkDatabase, TlkSession) {
        let db = try TlkDatabase(path: temporaryPath())
        var history: [TlkMessage] = []
        for serial in Int32(1) ... 10 {
            history.append(message(anna.id, serial, date: 100 + serial))
        }
        history.append(message(news.id, 1, date: 50))
        try db.apply(TlkSyncBatch(
            account: me.id,
            peers: [me, anna, news],
            chats: [TlkChatRecord(id: anna.id, unreadCount: 2), TlkChatRecord(id: news.id, pinnedRank: 0, isMuted: true)],
            messages: history
        ))
        return (db, TlkDBSession.make(database: db, now: { 5000 }))
    }

    func testTheAccountAndPeers() async throws {
        let (db, session) = try self.filled()
        let account = try await session.account.current()
        XCTAssertEqual(account, TlkAccount(id: me.id, profile: me))
        let peer = try await session.peers.peer(news.id)
        XCTAssertEqual(peer, news)
        do {
            _ = try await session.peers.peer(TlkPeerID(rawValue: 99))
            XCTFail("an unknown peer")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notFound)
        }
        let unknown = await TlkStreams.first(session.peers.observe(TlkPeerID(rawValue: 99)))
        XCTAssertNil(unknown)

        var peers = session.peers.observe(anna.id).makeAsyncIterator()
        let first = await peers.next()
        XCTAssertEqual(first, anna)
        let renamed = TlkPeer(id: anna.id, kind: .user, title: "Анна К.", username: "anna")
        try db.apply(TlkSyncBatch(peers: [renamed]))
        let second = await peers.next()
        XCTAssertEqual(second, renamed)

        let emptyStore = try TlkDatabase(path: temporaryPath())
        let empty = TlkDBSession.make(database: emptyStore)
        do {
            _ = try await empty.account.current()
            XCTFail("no account yet")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .unavailable)
        }
    }

    func testTheChatListFollowsWrites() async throws {
        let (db, session) = try self.filled()
        var rows = session.chats.observe(folder: .main, limit: 10).makeAsyncIterator()
        let first = await rows.next()
        XCTAssertEqual(first?.chats.map(\.id), [news.id, anna.id])
        XCTAssertEqual(first?.unmutedUnreadCount, 2)

        try db.apply(TlkSyncBatch(chats: [TlkChatRecord(id: TlkPeerID(rawValue: 4))], messages: [message(TlkPeerID(rawValue: 4), 1, date: 900)]))
        let second = await rows.next()
        XCTAssertEqual(second?.chats.map(\.id), [news.id, TlkPeerID(rawValue: 4), anna.id])
    }

    func testHistoryFollowsSendsAndTheirReplacement() async throws {
        let (db, session) = try self.filled()
        var pages = session.history.observe(TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 3)).makeAsyncIterator()
        let first = await pages.next()
        XCTAssertEqual(first?.messages.map(\.id.serial), [8, 9, 10])

        let localID = try await session.sending.sendText("  привет  ", to: anna.id, replyTo: nil)
        let second = await pages.next()
        XCTAssertEqual(second?.messages.last?.id, localID)
        XCTAssertEqual(second?.messages.last?.text, "привет")
        XCTAssertEqual(second?.messages.last?.delivery, .sending)
        XCTAssertEqual(second?.messages.last?.date, 5000)

        let sent = TlkMessage(id: TlkMessageID(chat: anna.id, space: 0, serial: 11), date: 5000, author: me.id, delivery: .sent, text: "привет")
        try db.apply(TlkSyncBatch(messages: [sent], deletedMessages: [localID]))
        let third = await pages.next()
        XCTAssertEqual(third?.messages.map(\.id.serial), [9, 10, 11])
        XCTAssertEqual(third?.messages.last?.delivery, .sent)

        do {
            _ = try await session.sending.sendText("   ", to: anna.id, replyTo: nil)
            XCTFail("an empty text")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .emptyMessage)
        }
    }

    func testStreamsEndWhenTheStoreCloses() async throws {
        let (db, session) = try self.filled()
        var rows = session.chats.observe(folder: .main, limit: 10).makeAsyncIterator()
        _ = await rows.next()
        db.close()
        let next = await rows.next()
        XCTAssertNil(next)
    }
}
