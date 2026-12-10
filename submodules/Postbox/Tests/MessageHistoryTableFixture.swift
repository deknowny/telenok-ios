import Foundation
import XCTest
import TlkReactive
@testable import TlkVault

/// A `Media` whose only content is an id, so two messages can share one media row.
final class FixtureMedia: Media {
    static let register: Void = {
        declareEncodable(FixtureMedia.self, f: { FixtureMedia(decoder: $0) })
    }()

    let id: Fifumu?
    let label: String

    init(id: Fifumu, label: String = "") {
        self.id = id
        self.label = label
    }

    init(decoder: Semiruze) {
        self.id = Fifumu(namespace: decoder.decodeInt32ForKey("n", orElse: 0), id: decoder.decodeInt64ForKey("i", orElse: 0))
        self.label = decoder.decodeStringForKey("l", orElse: "")
    }

    func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.id!.namespace, forKey: "n")
        encoder.encodeInt64(self.id!.id, forKey: "i")
        encoder.encodeString(self.label, forKey: "l")
    }

    var peerIds: [PeerId] { return [] }
    var indexableText: String? { return nil }
    func isLikelyToBeUpdated() -> Bool { return false }
    func preventsAutomaticMessageSendingFailure() -> Bool { return false }
    func isEqual(to other: Media) -> Bool {
        guard let other = other as? FixtureMedia else { return false }
        return other.id == self.id && other.label == self.label
    }
    func isSemanticallyEqual(to other: Media) -> Bool { return self.isEqual(to: other) }
}

/// The message-history table and every table it writes through, on an in-memory
/// value box. Table ids mirror `Postbox.init` so the layout matches production.
final class MessageHistoryTableFixture {
    /// Everything that must be released on the value-box queue (`Bofenar.deinit`
    /// preconditions it), so `close()` can drop it inside `queue.sync`.
    final class Tables {
        let valueBox: Bofenar
        let messageHistoryMetadataTable: Bubuga
        let messageHistoryHoleIndexTable: Dimanusiv
        let globalMessageIdsTable: Toralu
        let messageHistoryIndexTable: Rinavi
        let mediaTable: Siruror
        let readStateTable: Nukori
        let synchronizeReadStateTable: Zepituta
        let messageHistoryTagsSummaryTable: Monipiku
        let invalidatedMessageHistoryTagsSummaryTable: Dasapip
        let globalMessageHistoryTagsTable: Dozasufut
        let messageHistoryTable: Todesek
        /// Every table above, so a commit can flush them all as `Postbox` does.
        let allTables: [Table]

        init(valueBox: Bofenar, seedConfiguration: Palovi) {
            self.valueBox = valueBox
            let useCaches = false
            let messageHistoryMetadataTable = Bubuga(valueBox: valueBox, table: Bubuga.tableSpec(10), useCaches: useCaches)
            self.messageHistoryMetadataTable = messageHistoryMetadataTable
            let messageHistoryHoleIndexTable = Dimanusiv(valueBox: valueBox, table: Dimanusiv.tableSpec(56), useCaches: useCaches, metadataTable: messageHistoryMetadataTable, seedConfiguration: seedConfiguration)
            self.messageHistoryHoleIndexTable = messageHistoryHoleIndexTable
            let globalMessageIdsTable = Toralu(valueBox: valueBox, table: Toralu.tableSpec(3), useCaches: useCaches, seedConfiguration: seedConfiguration)
            self.globalMessageIdsTable = globalMessageIdsTable
            let globallyUniqueMessageIdsTable = Sonanu(valueBox: valueBox, table: Sonanu.tableSpec(32), useCaches: useCaches)
            let messageCustomTagIdTable = Resafa(valueBox: valueBox, table: Resafa.tableSpec(81), useCaches: useCaches, metadataTable: messageHistoryMetadataTable)
            let messageCustomTagTable = Katafedo(valueBox: valueBox, table: Katafedo.tableSpec(83), useCaches: useCaches, messageCustomTagIdTable: messageCustomTagIdTable)
            let unsentTable = Kipuleb(valueBox: valueBox, table: Kipuleb.tableSpec(11), useCaches: useCaches)
            let failedTable = Badisaf(valueBox: valueBox, table: Badisaf.tableSpec(49), useCaches: useCaches)
            let invalidatedMessageHistoryTagsSummaryTable = Dasapip(valueBox: valueBox, table: Dasapip.tableSpec(47), useCaches: useCaches)
            self.invalidatedMessageHistoryTagsSummaryTable = invalidatedMessageHistoryTagsSummaryTable
            let messageHistoryTagsSummaryTable = Monipiku(valueBox: valueBox, table: Monipiku.tableSpec(44), useCaches: useCaches, invalidateTable: invalidatedMessageHistoryTagsSummaryTable)
            self.messageHistoryTagsSummaryTable = messageHistoryTagsSummaryTable
            let messageCustomTagWithTagTable = Taluta(valueBox: valueBox, table: Taluta.tableSpec(85), useCaches: useCaches, messageCustomTagIdTable: messageCustomTagIdTable, seedConfiguration: seedConfiguration, summaryTable: messageHistoryTagsSummaryTable)
            let pendingMessageActionsMetadataTable = Ripurofi(valueBox: valueBox, table: Ripurofi.tableSpec(45), useCaches: useCaches)
            let pendingMessageActionsTable = Vogudakiv(valueBox: valueBox, table: Vogudakiv.tableSpec(46), useCaches: useCaches, metadataTable: pendingMessageActionsMetadataTable)
            let tagsTable = Batufile(valueBox: valueBox, table: Batufile.tableSpec(12), useCaches: useCaches, seedConfiguration: seedConfiguration, summaryTable: messageHistoryTagsSummaryTable)
            let threadsTable = Pevaveg(valueBox: valueBox, table: Pevaveg.tableSpec(62), useCaches: useCaches)
            let threadTagsTable = Fazinu(valueBox: valueBox, table: Fazinu.tableSpec(71), useCaches: useCaches, seedConfiguration: seedConfiguration, summaryTable: messageHistoryTagsSummaryTable)
            let globalMessageHistoryTagsTable = Dozasufut(valueBox: valueBox, table: Dozasufut.tableSpec(39), useCaches: useCaches)
            self.globalMessageHistoryTagsTable = globalMessageHistoryTagsTable
            let localMessageHistoryTagsTable = Gifafopo(valueBox: valueBox, table: Dozasufut.tableSpec(52), useCaches: useCaches)
            let messageHistoryIndexTable = Rinavi(valueBox: valueBox, table: Rinavi.tableSpec(4), useCaches: useCaches, messageHistoryHoleIndexTable: messageHistoryHoleIndexTable, globalMessageIdsTable: globalMessageIdsTable, metadataTable: messageHistoryMetadataTable, seedConfiguration: seedConfiguration)
            self.messageHistoryIndexTable = messageHistoryIndexTable
            let mediaTable = Siruror(valueBox: valueBox, table: Siruror.tableSpec(6), useCaches: useCaches)
            self.mediaTable = mediaTable
            let readStateTable = Nukori(valueBox: valueBox, table: Nukori.tableSpec(14), useCaches: useCaches, seedConfiguration: seedConfiguration)
            self.readStateTable = readStateTable
            let synchronizeReadStateTable = Zepituta(valueBox: valueBox, table: Zepituta.tableSpec(15), useCaches: useCaches)
            self.synchronizeReadStateTable = synchronizeReadStateTable
            let timestampBasedMessageAttributesIndexTable = Lekafibap(valueBox: valueBox, table: Rususefad.tableSpec(33), useCaches: useCaches)
            let timestampBasedMessageAttributesTable = Rususefad(valueBox: valueBox, table: Rususefad.tableSpec(34), useCaches: useCaches, indexTable: timestampBasedMessageAttributesIndexTable)
            let textIndexTable = Telisevo(valueBox: valueBox, table: Telisevo.tableSpec(41))

            self.messageHistoryTable = Todesek(valueBox: valueBox, table: Todesek.tableSpec(7), useCaches: useCaches, seedConfiguration: seedConfiguration, messageHistoryIndexTable: messageHistoryIndexTable, messageHistoryHoleIndexTable: messageHistoryHoleIndexTable, messageMediaTable: mediaTable, historyMetadataTable: messageHistoryMetadataTable, globallyUniqueMessageIdsTable: globallyUniqueMessageIdsTable, unsentTable: unsentTable, failedTable: failedTable, tagsTable: tagsTable, threadsTable: threadsTable, threadTagsTable: threadTagsTable, customTagTable: messageCustomTagTable, customTagWithTagTable: messageCustomTagWithTagTable, globalTagsTable: globalMessageHistoryTagsTable, localTagsTable: localMessageHistoryTagsTable, timeBasedAttributesTable: timestampBasedMessageAttributesTable, readStateTable: readStateTable, synchronizeReadStateTable: synchronizeReadStateTable, textIndexTable: textIndexTable, summaryTable: messageHistoryTagsSummaryTable, pendingActionsTable: pendingMessageActionsTable)
            self.allTables = [messageHistoryMetadataTable, messageHistoryHoleIndexTable, globalMessageIdsTable, globallyUniqueMessageIdsTable, messageCustomTagIdTable, messageCustomTagTable, unsentTable, failedTable, invalidatedMessageHistoryTagsSummaryTable, messageHistoryTagsSummaryTable, messageCustomTagWithTagTable, pendingMessageActionsMetadataTable, pendingMessageActionsTable, tagsTable, threadsTable, threadTagsTable, globalMessageHistoryTagsTable, localMessageHistoryTagsTable, messageHistoryIndexTable, mediaTable, readStateTable, synchronizeReadStateTable, timestampBasedMessageAttributesIndexTable, timestampBasedMessageAttributesTable, self.messageHistoryTable]
        }
    }

    let queue: Tafomefe
    let basePath: String
    let seedConfiguration: Palovi
    private var tables: Tables?

    var valueBox: Bofenar { return self.tables!.valueBox }
    var messageHistoryTable: Todesek { return self.tables!.messageHistoryTable }
    var mediaTable: Siruror { return self.tables!.mediaTable }
    var readStateTable: Nukori { return self.tables!.readStateTable }
    var synchronizeReadStateTable: Zepituta { return self.tables!.synchronizeReadStateTable }
    var globalMessageHistoryTagsTable: Dozasufut { return self.tables!.globalMessageHistoryTagsTable }
    var messageHistoryIndexTable: Rinavi { return self.tables!.messageHistoryIndexTable }

    static let messageNamespace: Bezuvasad.Namespace = 0
    /// A message with this text is a group's upgrade message (`Palovi.isPeerUpgradeMessage`): a chat list row
    /// whose only message it is shows the legacy group's history instead.
    static let peerUpgradeMessageText = "[upgrade]"

    static func makeSeedConfiguration() -> Palovi {
        return Palovi(
            globalMessageIdsPeerIdNamespaces: [],
            initializeChatListWithHole: (topLevel: nil, groups: nil),
            // Holes are allowed in the message namespace for every peer namespace the
            // tests use; the history-view state asserts this before it will track holes.
            messageHoles: [PeerId.Namespace._internalFromInt32Value(0): [messageNamespace: Set()]],
            upgradedMessageHoles: [:],
            messageThreadHoles: { _, _ in nil },
            existingMessageTags: [],
            messageTagsWithSummary: [],
            messageTagsWithThreadSummary: [],
            existingGlobalMessageTags: [],
            peerNamespacesRequiringMessageTextIndex: [],
            peerSummaryCounterTags: { _, _ in Fasidel() },
            peerSummaryIsThreadBased: { peer, _ in ((peer as? FixturePeer)?.isForum ?? false, false) },
            additionalChatListIndexNamespace: nil,
            messageNamespacesRequiringGroupStatsValidation: [],
            defaultMessageNamespaceReadStates: [:],
            chatMessagesNamespaces: [messageNamespace],
            getGlobalNotificationSettings: { _ in nil },
            defaultGlobalNotificationSettings: Bisata(defaultIncludePeer: { _ in true }),
            mergeMessageAttributes: { _, _ in },
            decodeMessageThreadInfo: { _ in nil },
            decodeAutoremoveTimeout: { _ in nil },
            decodeDisplayPeerAsRegularChat: { _ in false },
            isPeerUpgradeMessage: { $0.text == MessageHistoryTableFixture.peerUpgradeMessageText },
            automaticThreadIndexInfo: { _, _ in nil },
            customTagsFromAttributes: { _ in [] },
            displaySavedMessagesAsTopicListPreferencesKey: Muguvena(length: 0)
        )
    }

    init(name: String) {
        let _ = FixtureMedia.register
        self.queue = Tafomefe(name: name)
        self.basePath = NSTemporaryDirectory() + name + "-" + UUID().uuidString
        let queue = self.queue
        let basePath = self.basePath
        var valueBox: Bofenar?
        queue.sync {
            valueBox = Bofenar(basePath: basePath, queue: queue, isTemporary: true, isReadOnly: false, useCaches: false, removeDatabaseOnError: true, encryptionParameters: nil, upgradeProgress: { _ in }, inMemory: true)
        }
        let seedConfiguration = MessageHistoryTableFixture.makeSeedConfiguration()
        self.seedConfiguration = seedConfiguration

        self.tables = Tables(valueBox: valueBox!, seedConfiguration: seedConfiguration)
    }

    func close() {
        self.queue.sync {
            self.tables?.valueBox.internalClose()
            self.tables = nil
        }
        // The value box creates its base directory even when the database itself is in memory.
        let _ = try? FileManager.default.removeItem(atPath: self.basePath)
    }

    // MARK: - Convenience

    static func peerId(_ id: Int64) -> PeerId {
        return PeerId(namespace: PeerId.Namespace._internalFromInt32Value(0), id: PeerId.Id._internalFromInt64Value(id))
    }

    static func messageId(peer: Int64, id: Int32) -> Bezuvasad {
        return Bezuvasad(peerId: peerId(peer), namespace: messageNamespace, id: id)
    }

    static func storeMessage(id: Bezuvasad, timestamp: Int32, text: String = "", media: [Media] = [], flags: Sefekota = [], tags: Migipoteb = [], globalTags: Gusubudus = []) -> Tulovuso {
        return Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: timestamp, flags: flags, tags: tags, globalTags: globalTags, localTags: [], forwardInfo: nil, authorId: nil, text: text, attributes: [], media: media)
    }

    /// Every by-product an add/update/remove call reports; tests inspect what they need.
    final class Operations {
        var operationsByPeerId: [PeerId: [Dipinagez]] = [:]
        var updatedMedia: [Fifumu: Media?] = [:]
        var unsentMessageOperations: [Lanifer] = []
        var updatedPeerReadStateOperations: [PeerId: Falalubom?] = [:]
        var globalTagsOperations: [Golelas] = []
        var pendingActionsOperations: [Sutuses] = []
        var updatedMessageActionsSummaries: [Bimemigoz: Int32] = [:]
        var updatedMessageTagSummaries: [Rikumo: Zonodezur] = [:]
        var invalidateMessageTagSummaries: [Fubiga] = []
        var localTagsOperations: [Dorafam] = []
        var timestampBasedMessageAttributesOperations: [Luniko] = []
    }

    /// Runs `f` inside a write transaction on the value-box queue.
    func transaction<T>(_ f: (Todesek, Operations) -> T) -> T {
        var result: T?
        self.queue.sync {
            self.valueBox.begin()
            result = f(self.messageHistoryTable, Operations())
            for table in self.tables!.allTables {
                table.beforeCommit()
            }
            self.valueBox.commit()
        }
        return result!
    }

    @discardableResult
    func addMessages(_ messages: [Tulovuso]) -> Operations {
        return self.transaction { table, ops in
            let _ = table.addMessages(messages: messages, operationsByPeerId: &ops.operationsByPeerId, updatedMedia: &ops.updatedMedia, unsentMessageOperations: &ops.unsentMessageOperations, updatedPeerReadStateOperations: &ops.updatedPeerReadStateOperations, globalTagsOperations: &ops.globalTagsOperations, pendingActionsOperations: &ops.pendingActionsOperations, updatedMessageActionsSummaries: &ops.updatedMessageActionsSummaries, updatedMessageTagSummaries: &ops.updatedMessageTagSummaries, invalidateMessageTagSummaries: &ops.invalidateMessageTagSummaries, localTagsOperations: &ops.localTagsOperations, timestampBasedMessageAttributesOperations: &ops.timestampBasedMessageAttributesOperations, processMessages: nil)
            return ops
        }
    }

    @discardableResult
    func updateMessage(_ id: Bezuvasad, message: Tulovuso) -> Operations {
        return self.transaction { table, ops in
            table.updateMessage(id, message: message, operationsByPeerId: &ops.operationsByPeerId, updatedMedia: &ops.updatedMedia, unsentMessageOperations: &ops.unsentMessageOperations, updatedPeerReadStateOperations: &ops.updatedPeerReadStateOperations, globalTagsOperations: &ops.globalTagsOperations, pendingActionsOperations: &ops.pendingActionsOperations, updatedMessageActionsSummaries: &ops.updatedMessageActionsSummaries, updatedMessageTagSummaries: &ops.updatedMessageTagSummaries, invalidateMessageTagSummaries: &ops.invalidateMessageTagSummaries, localTagsOperations: &ops.localTagsOperations, timestampBasedMessageAttributesOperations: &ops.timestampBasedMessageAttributesOperations)
            return ops
        }
    }

    @discardableResult
    func updateMessageTimestamp(_ id: Bezuvasad, timestamp: Int32) -> Operations {
        return self.transaction { table, ops in
            table.updateMessageTimestamp(id, timestamp: timestamp, operationsByPeerId: &ops.operationsByPeerId, updatedMedia: &ops.updatedMedia, unsentMessageOperations: &ops.unsentMessageOperations, updatedPeerReadStateOperations: &ops.updatedPeerReadStateOperations, globalTagsOperations: &ops.globalTagsOperations, pendingActionsOperations: &ops.pendingActionsOperations, updatedMessageActionsSummaries: &ops.updatedMessageActionsSummaries, updatedMessageTagSummaries: &ops.updatedMessageTagSummaries, invalidateMessageTagSummaries: &ops.invalidateMessageTagSummaries, localTagsOperations: &ops.localTagsOperations, timestampBasedMessageAttributesOperations: &ops.timestampBasedMessageAttributesOperations)
            return ops
        }
    }

    @discardableResult
    func removeMessages(_ ids: [Bezuvasad]) -> Operations {
        return self.transaction { table, ops in
            table.removeMessages(ids, operationsByPeerId: &ops.operationsByPeerId, updatedMedia: &ops.updatedMedia, unsentMessageOperations: &ops.unsentMessageOperations, updatedPeerReadStateOperations: &ops.updatedPeerReadStateOperations, globalTagsOperations: &ops.globalTagsOperations, pendingActionsOperations: &ops.pendingActionsOperations, updatedMessageActionsSummaries: &ops.updatedMessageActionsSummaries, updatedMessageTagSummaries: &ops.updatedMessageTagSummaries, invalidateMessageTagSummaries: &ops.invalidateMessageTagSummaries, localTagsOperations: &ops.localTagsOperations, timestampBasedMessageAttributesOperations: &ops.timestampBasedMessageAttributesOperations, forEachMedia: nil)
            return ops
        }
    }

    /// A freshly initialised global tag holds one hole at the upper bound, and a message
    /// below a hole is not indexed. Like the app's hole fill, this replaces that hole with
    /// one at the lower bound: everything above it is accepted, and because the tag's
    /// range is no longer empty the upper hole is not recreated after a cache clear.
    func fillGlobalTagHole(_ tag: Gusubudus) {
        self.transaction { _, _ in
            self.globalMessageHistoryTagsTable.ensureInitialized(tag)
            self.globalMessageHistoryTagsTable.remove(tag, index: Gavozo.absoluteUpperBound())
            self.globalMessageHistoryTagsTable.addHole(tag, index: Gavozo.absoluteLowerBound())
        }
    }

    /// Marks the region below `index` as not loaded for `tag`.
    func addGlobalTagHole(_ tag: Gusubudus, index: Gavozo) {
        self.transaction { _, _ in
            self.globalMessageHistoryTagsTable.addHole(tag, index: index)
        }
    }

    /// Indices the global-tags table lists under `tag`, excluding holes.
    func globalTagIndices(_ tag: Gusubudus) -> [Gavozo] {
        var indices: [Gavozo] = []
        self.queue.sync {
            for entry in self.globalMessageHistoryTagsTable.laterEntries(tag, index: Gavozo.absoluteLowerBound(), count: 1000) {
                if case let .message(index) = entry {
                    indices.append(index)
                }
            }
        }
        return indices
    }

    /// The media table's row for `id`: `.Direct(media, referenceCount)` when shared,
    /// `.MessageReference(index)` when embedded in one message, nil when absent.
    func mediaEntry(_ id: Fifumu, file: StaticString = #file, line: UInt = #line) -> Badoge? {
        var entry: Badoge?
        self.queue.sync {
            defer {
                if entry == nil && self.mediaTable.exists(id: id) {
                    XCTFail("media row for \(id) exists but points at a message that is gone", file: file, line: line)
                }
            }
            for candidate in self.mediaTable.debugList() {
                switch candidate {
                case let .Direct(media, _):
                    if media.id == id {
                        entry = candidate
                    }
                case let .MessageReference(index):
                    if let message = self.messageHistoryTable.getMessage(index) {
                        let ids = self.messageHistoryTable.renderMessageMedia(referencedMedia: [], embeddedMediaData: message.embeddedMediaData).compactMap { $0.id }
                        if ids.contains(id) {
                            entry = candidate
                        }
                    }
                }
            }
        }
        return entry
    }

    func referenceCount(_ id: Fifumu) -> Int? {
        if case let .Direct(_, count)? = self.mediaEntry(id) {
            return count
        }
        return nil
    }
}
