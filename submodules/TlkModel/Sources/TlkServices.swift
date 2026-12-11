import Foundation

// The services a screen talks to. Every read is a stream of whole snapshots: the first element is the current state,
// each later one replaces it. A stream ends when the consumer stops iterating it (its task is cancelled) or when the
// service has nothing more to say (an unknown peer, a signed-out account). Screens never see storage or network
// types: today a temporary adapter over the old storage implements these, later the Rust core does (docs/core-contract.md).

/// Errors of the contract.
public enum TlkContractError: Error, Hashable, Sendable {
    /// The implementation does not have this yet; the string names the call ("media.fetch").
    case notImplemented(String)
    /// The peer, message or media is not known.
    case notFound
    /// The account is not ready (signed out, storage closed).
    case unavailable
    /// The text to send is empty after trimming.
    case emptyMessage
}

/// The signed-in account.
public protocol TlkAccountService: Sendable {
    func current() async throws -> TlkAccount
    func observe() -> AsyncStream<TlkAccount>
}

/// The chat list.
public protocol TlkChatListService: Sendable {
    /// The top `limit` rows of `folder`, with every later change. A larger limit is the next page.
    func observe(folder: TlkChatFolder, limit: Int) -> AsyncStream<TlkChatListPage>
}

/// A chat's history.
public protocol TlkHistoryService: Sendable {
    /// The window `request` names, with every later change (new, edited, deleted messages; read markers).
    func observe(_ request: TlkHistoryRequest) -> AsyncStream<TlkHistoryPage>
}

/// Peers.
public protocol TlkPeerService: Sendable {
    func peer(_ id: TlkPeerID) async throws -> TlkPeer
    func observe(_ id: TlkPeerID) -> AsyncStream<TlkPeer>
}

/// Sending.
public protocol TlkMessageSending: Sendable {
    /// Queues a text message and returns the id it got in local storage (it changes to a cloud id once sent; the
    /// history stream shows that).
    func sendText(_ text: String, to chat: TlkPeerID, replyTo: TlkMessageID?) async throws -> TlkMessageID
}

/// Media bytes. Not in the first slice: every call throws `.notImplemented`.
public protocol TlkMediaService: Sendable {
    func progress(of media: TlkMediaID, in message: TlkMessageID) -> AsyncStream<TlkMediaProgress>
    func fetch(_ media: TlkMediaID, in message: TlkMessageID) async throws -> URL
}

/// Everything that changed, as one feed (for badges, notifications, the sync layer). Not in the first slice: the
/// per-screen streams above already carry their own updates.
public protocol TlkUpdateFeed: Sendable {
    func events() -> AsyncStream<TlkEvent>
}

/// Call signaling. Not in the first slice.
public protocol TlkCallSignaling: Sendable {
    func signals() -> AsyncStream<TlkCallSignal>
    func accept(_ call: TlkCallID) async throws
    func decline(_ call: TlkCallID) async throws
}

/// One change, as the update feed reports it.
public enum TlkEvent: Hashable, Sendable {
    case account(TlkAccount)
    case peer(TlkPeer)
    case newMessage(TlkMessage)
    case editedMessage(TlkMessage)
    case deletedMessages([TlkMessageID])
    case readHistory(chat: TlkPeerID, incomingUpTo: TlkMessageID)
    case call(TlkCallSignal)
}

/// The services of one signed-in account, which a screen receives instead of the old account context.
public struct TlkSession: Sendable {
    public let account: any TlkAccountService
    public let chats: any TlkChatListService
    public let history: any TlkHistoryService
    public let peers: any TlkPeerService
    public let sending: any TlkMessageSending
    public let media: any TlkMediaService
    public let updates: any TlkUpdateFeed
    public let calls: any TlkCallSignaling

    public init(
        account: any TlkAccountService,
        chats: any TlkChatListService,
        history: any TlkHistoryService,
        peers: any TlkPeerService,
        sending: any TlkMessageSending,
        media: any TlkMediaService = TlkPendingMediaService(),
        updates: any TlkUpdateFeed = TlkPendingUpdateFeed(),
        calls: any TlkCallSignaling = TlkPendingCallSignaling()
    ) {
        self.account = account
        self.chats = chats
        self.history = history
        self.peers = peers
        self.sending = sending
        self.media = media
        self.updates = updates
        self.calls = calls
    }
}

/// Media not implemented yet. TODO(K5): media bytes from the Rust core.
public struct TlkPendingMediaService: TlkMediaService {
    public init() {}

    public func progress(of media: TlkMediaID, in message: TlkMessageID) -> AsyncStream<TlkMediaProgress> {
        return TlkStreams.finished()
    }

    public func fetch(_ media: TlkMediaID, in message: TlkMessageID) async throws -> URL {
        throw TlkContractError.notImplemented("media.fetch")
    }
}

/// The update feed not implemented yet. TODO(K3): events from the Rust sync layer.
public struct TlkPendingUpdateFeed: TlkUpdateFeed {
    public init() {}

    public func events() -> AsyncStream<TlkEvent> {
        return TlkStreams.finished()
    }
}

/// Call signaling not implemented yet. TODO(K6): phone.* signaling from the Rust core.
public struct TlkPendingCallSignaling: TlkCallSignaling {
    public init() {}

    public func signals() -> AsyncStream<TlkCallSignal> {
        return TlkStreams.finished()
    }

    public func accept(_ call: TlkCallID) async throws {
        throw TlkContractError.notImplemented("calls.accept")
    }

    public func decline(_ call: TlkCallID) async throws {
        throw TlkContractError.notImplemented("calls.decline")
    }
}
