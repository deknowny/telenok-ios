import Foundation
import TlkModel

/// The account-wide update counters as the sync layer (K3, `MthellSyncState`) commits them.
public struct TlkSyncState: Hashable, Sendable, Codable {
    public let pts: Int32
    public let qts: Int32
    public let seq: Int32
    public let date: Int32

    public init(pts: Int32, qts: Int32, seq: Int32, date: Int32) {
        self.pts = pts
        self.qts = qts
        self.seq = seq
        self.date = date
    }
}

/// A channel the sync layer knows: its `pts` while the account follows it, and its access hash once seen.
public struct TlkSyncChannel: Hashable, Sendable, Codable {
    public let channelID: Int64
    /// `nil`: not followed (never, or `MTHELL_SYNC_CHANNEL_REMOVED`).
    public let pts: Int32?
    public let accessHash: Int64?

    public init(channelID: Int64, pts: Int32?, accessHash: Int64?) {
        self.channelID = channelID
        self.pts = pts
        self.accessHash = accessHash
    }
}

/// What the sync layer needs after a restart: `mthell_sync_new(state, channels)` and the access hashes for
/// `mthell_sync_set_channel_access_hash`.
public struct TlkSyncSnapshot: Hashable, Sendable {
    /// `nil` for an account that never synced (the engine starts with `updates.getState`).
    public let state: TlkSyncState?
    /// Every channel the store knows, followed ones (with `pts`) and the rest (access hash only), by id.
    public let channels: [TlkSyncChannel]

    public init(state: TlkSyncState?, channels: [TlkSyncChannel]) {
        self.state = state
        self.channels = channels
    }

    /// The channels to pass to `mthell_sync_new`: the followed ones.
    public var followed: [TlkSyncChannel] {
        return self.channels.filter { $0.pts != nil }
    }
}

/// One change of a channel's stored `pts`, as `mthell_sync_take_channel_change` gives it.
public enum TlkSyncChannelChange: Hashable, Sendable {
    case saved(channelID: Int64, pts: Int32)
    case removed(channelID: Int64)
}

/// A chat as the store keeps it: everything of a chat-list row except the peer and the last message, which come from
/// their own tables.
public struct TlkChatRecord: Hashable, Sendable {
    public let id: TlkPeerID
    public let folder: TlkChatFolder
    public let pinnedRank: UInt16?
    public let isMuted: Bool
    public let unreadCount: Int32
    public let hasUnreadMentions: Bool
    public let draftText: String?
    public let readIncomingUpTo: TlkMessageID?
    public let readOutgoingUpTo: TlkMessageID?
    /// The store holds the chat's first message: nothing older is on the server.
    public let reachedHistoryStart: Bool

    public init(
        id: TlkPeerID,
        folder: TlkChatFolder = .main,
        pinnedRank: UInt16? = nil,
        isMuted: Bool = false,
        unreadCount: Int32 = 0,
        hasUnreadMentions: Bool = false,
        draftText: String? = nil,
        readIncomingUpTo: TlkMessageID? = nil,
        readOutgoingUpTo: TlkMessageID? = nil,
        reachedHistoryStart: Bool = false
    ) {
        self.id = id
        self.folder = folder
        self.pinnedRank = pinnedRank
        self.isMuted = isMuted
        self.unreadCount = unreadCount
        self.hasUnreadMentions = hasUnreadMentions
        self.draftText = draftText
        self.readIncomingUpTo = readIncomingUpTo
        self.readOutgoingUpTo = readOutgoingUpTo
        self.reachedHistoryStart = reachedHistoryStart
    }
}

/// A read marker moved (`updateReadHistoryInbox/Outbox`, `updateReadChannelInbox/Outbox`).
public struct TlkReadMarker: Hashable, Sendable {
    public let chat: TlkPeerID
    public let incomingUpTo: TlkMessageID?
    public let outgoingUpTo: TlkMessageID?
    /// The server's unread count after the move (`still_unread_count`), when it says.
    public let unreadCount: Int32?

    public init(chat: TlkPeerID, incomingUpTo: TlkMessageID? = nil, outgoingUpTo: TlkMessageID? = nil, unreadCount: Int32? = nil) {
        self.chat = chat
        self.incomingUpTo = incomingUpTo
        self.outgoingUpTo = outgoingUpTo
        self.unreadCount = unreadCount
    }
}

/// Everything one sync step changes, written in one transaction together with the sync state, so the stored state
/// never runs ahead of the stored data: after a crash the sync layer resumes from the last applied update
/// (`mthell_sync_commit` once the events are applied, then persist).
public struct TlkSyncBatch: Sendable {
    /// The signed-in account's own peer (once known).
    public var account: TlkPeerID?
    public var peers: [TlkPeer]
    public var chats: [TlkChatRecord]
    /// Chats gone from every list (left, deleted). Their messages stay until the chat is cleared.
    public var removedChats: [TlkPeerID]
    /// New and edited messages (same id = an edit). A sent message is written with its cloud id in the same batch
    /// that deletes its local id.
    public var messages: [TlkMessage]
    public var deletedMessages: [TlkMessageID]
    /// Chats whose whole history is gone (`messages.deleteHistory`, a channel's history hidden).
    public var clearedChats: [TlkPeerID]
    public var readMarkers: [TlkReadMarker]
    /// `mthell_sync_commit`'s state.
    public var state: TlkSyncState?
    /// `mthell_sync_take_channel_change`, in order.
    public var channelChanges: [TlkSyncChannelChange]
    /// Channel id → access hash, as entities bring them.
    public var accessHashes: [Int64: Int64]

    public init(
        account: TlkPeerID? = nil,
        peers: [TlkPeer] = [],
        chats: [TlkChatRecord] = [],
        removedChats: [TlkPeerID] = [],
        messages: [TlkMessage] = [],
        deletedMessages: [TlkMessageID] = [],
        clearedChats: [TlkPeerID] = [],
        readMarkers: [TlkReadMarker] = [],
        state: TlkSyncState? = nil,
        channelChanges: [TlkSyncChannelChange] = [],
        accessHashes: [Int64: Int64] = [:]
    ) {
        self.account = account
        self.peers = peers
        self.chats = chats
        self.removedChats = removedChats
        self.messages = messages
        self.deletedMessages = deletedMessages
        self.clearedChats = clearedChats
        self.readMarkers = readMarkers
        self.state = state
        self.channelChanges = channelChanges
        self.accessHashes = accessHashes
    }

    public var isEmpty: Bool {
        return self.account == nil && self.peers.isEmpty && self.chats.isEmpty && self.removedChats.isEmpty
            && self.messages.isEmpty && self.deletedMessages.isEmpty && self.clearedChats.isEmpty
            && self.readMarkers.isEmpty && self.state == nil && self.channelChanges.isEmpty && self.accessHashes.isEmpty
    }
}

/// The sign-in key of an account: the one thing carried over from the old storage when the app moves to this store
/// (lead 01.12: history comes again from the server, nothing else migrates). The JSON shape is the old account
/// backup's (`AccountBackupData`: same keys, same types), so the old app's export decodes as it is.
public struct TlkLoginKey: Hashable, Sendable, Codable {
    private enum CodingKeys: String, CodingKey {
        case masterDatacenterId
        case peerId
        case masterDatacenterKey
        case masterDatacenterKeyId
        case notificationEncryptionKeyId
        case notificationEncryptionKey
        case additionalDatacenterKeys
    }

    /// The key of one more datacenter.
    public struct DatacenterKey: Hashable, Sendable, Codable {
        public var id: Int32
        public var keyId: Int64
        public var key: Data

        public init(id: Int32, keyId: Int64, key: Data) {
            self.id = id
            self.keyId = keyId
            self.key = key
        }
    }

    public var masterDatacenterId: Int32
    public var peerId: Int64
    public var masterDatacenterKey: Data
    public var masterDatacenterKeyId: Int64
    public var notificationEncryptionKeyId: Data?
    public var notificationEncryptionKey: Data?
    public var additionalDatacenterKeys: [Int32: DatacenterKey]

    public init(
        masterDatacenterId: Int32,
        peerId: Int64,
        masterDatacenterKey: Data,
        masterDatacenterKeyId: Int64,
        notificationEncryptionKeyId: Data? = nil,
        notificationEncryptionKey: Data? = nil,
        additionalDatacenterKeys: [Int32: DatacenterKey] = [:]
    ) {
        self.masterDatacenterId = masterDatacenterId
        self.peerId = peerId
        self.masterDatacenterKey = masterDatacenterKey
        self.masterDatacenterKeyId = masterDatacenterKeyId
        self.notificationEncryptionKeyId = notificationEncryptionKeyId
        self.notificationEncryptionKey = notificationEncryptionKey
        self.additionalDatacenterKeys = additionalDatacenterKeys
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.masterDatacenterId = try container.decode(Int32.self, forKey: .masterDatacenterId)
        self.peerId = try container.decode(Int64.self, forKey: .peerId)
        self.masterDatacenterKey = try container.decode(Data.self, forKey: .masterDatacenterKey)
        self.masterDatacenterKeyId = try container.decode(Int64.self, forKey: .masterDatacenterKeyId)
        self.notificationEncryptionKeyId = try container.decodeIfPresent(Data.self, forKey: .notificationEncryptionKeyId)
        self.notificationEncryptionKey = try container.decodeIfPresent(Data.self, forKey: .notificationEncryptionKey)
        self.additionalDatacenterKeys = try container.decodeIfPresent([Int32: DatacenterKey].self, forKey: .additionalDatacenterKeys) ?? [:]
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.masterDatacenterId, forKey: .masterDatacenterId)
        try container.encode(self.peerId, forKey: .peerId)
        try container.encode(self.masterDatacenterKey, forKey: .masterDatacenterKey)
        try container.encode(self.masterDatacenterKeyId, forKey: .masterDatacenterKeyId)
        try container.encodeIfPresent(self.notificationEncryptionKeyId, forKey: .notificationEncryptionKeyId)
        try container.encodeIfPresent(self.notificationEncryptionKey, forKey: .notificationEncryptionKey)
        try container.encode(self.additionalDatacenterKeys, forKey: .additionalDatacenterKeys)
    }

    /// A key is usable when its master key is the 256-byte MTProto auth key and its peer is set.
    public var isUsable: Bool {
        return self.peerId != 0 && self.masterDatacenterId > 0 && self.masterDatacenterKey.count == 256
    }
}

/// How `importLoginKey` ended.
public enum TlkLoginKeyImport: Hashable, Sendable {
    /// The store had no key; it has this one now.
    case imported
    /// The store already had this key (a second launch): nothing written.
    case unchanged
    /// The store had another key of the same account (a new sign-in): the key replaced, the data kept.
    case replaced
    /// The store had another account's key: the key replaced and the old account's data dropped.
    case switchedAccount
    /// The key is not usable (`TlkLoginKey.isUsable`): nothing written.
    case rejected
}

/// What one write changed, for the streams that watch the store.
public struct TlkDBChange: Hashable, Sendable {
    public var account: Bool
    public var peers: Set<TlkPeerID>
    /// Some row of some chat list changed (a chat, its last message, its counters).
    public var chatLists: Bool
    /// Chats whose history changed (messages, read markers, the start flag).
    public var histories: Set<TlkPeerID>
    /// Everything changed (an account switch, a schema reset).
    public var all: Bool

    public init(account: Bool = false, peers: Set<TlkPeerID> = [], chatLists: Bool = false, histories: Set<TlkPeerID> = [], all: Bool = false) {
        self.account = account
        self.peers = peers
        self.chatLists = chatLists
        self.histories = histories
        self.all = all
    }

    public var isEmpty: Bool {
        return !self.account && self.peers.isEmpty && !self.chatLists && self.histories.isEmpty && !self.all
    }
}
