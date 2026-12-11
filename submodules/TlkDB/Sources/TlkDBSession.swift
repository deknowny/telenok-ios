import Foundation
import TlkModel

/// The contract's services (K1) over the store: what screens get instead of the old adapter when the store's switch
/// is on. Reads are streams of whole snapshots, as the contract says: the current one first, then a new one after
/// every write that touches it (equal snapshots dropped, only the newest undelivered one kept).
public enum TlkDBSession {
    /// The session over `database`. `now` is the clock for local sends (Unix seconds).
    public static func make(database: TlkDatabase, now: @escaping @Sendable () -> Int32 = { Int32(Date().timeIntervalSince1970) }) -> TlkSession {
        let services = TlkDBServices(database: database, now: now)
        return TlkSession(account: services, chats: services, history: services, peers: services, sending: services)
    }
}

final class TlkDBServices: TlkAccountService, TlkChatListService, TlkHistoryService, TlkPeerService, TlkMessageSending, @unchecked Sendable {
    let database: TlkDatabase
    let now: @Sendable () -> Int32

    init(database: TlkDatabase, now: @escaping @Sendable () -> Int32) {
        self.database = database
        self.now = now
    }

    /// A stream of `read()` re-run after every change `isRelevant` accepts. It subscribes to changes before the first
    /// read, so nothing written in between is missed; it ends when `read` returns `nil` or throws, or when the store
    /// closes.
    private func watch<T: Sendable & Equatable>(
        _ isRelevant: @escaping @Sendable (TlkDBChange) -> Bool,
        _ read: @escaping @Sendable () throws -> T?
    ) -> AsyncStream<T> {
        let changes = self.database.changes()
        let (stream, continuation) = AsyncStream.makeStream(of: T.self, bufferingPolicy: .bufferingNewest(1))
        let task = Task {
            var last: T?
            func emit() -> Bool {
                guard let value = try? read() else {
                    return false
                }
                if last != value {
                    last = value
                    continuation.yield(value)
                }
                return true
            }
            if !emit() {
                continuation.finish()
                return
            }
            for await change in changes {
                if Task.isCancelled {
                    break
                }
                if change.all || isRelevant(change) {
                    if !emit() {
                        break
                    }
                }
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in
            task.cancel()
        }
        return stream
    }

    // MARK: TlkAccountService

    func current() async throws -> TlkAccount {
        guard let account = try self.database.account() else {
            throw TlkContractError.unavailable
        }
        return account
    }

    func observe() -> AsyncStream<TlkAccount> {
        let database = self.database
        return self.watch({ $0.account }, { try database.account() })
    }

    // MARK: TlkPeerService

    func peer(_ id: TlkPeerID) async throws -> TlkPeer {
        guard let peer = try self.database.peer(id) else {
            throw TlkContractError.notFound
        }
        return peer
    }

    func observe(_ id: TlkPeerID) -> AsyncStream<TlkPeer> {
        let database = self.database
        return self.watch({ $0.peers.contains(id) }, { try database.peer(id) })
    }

    // MARK: TlkChatListService

    func observe(folder: TlkChatFolder, limit: Int) -> AsyncStream<TlkChatListPage> {
        let database = self.database
        return self.watch({ $0.chatLists }, { try database.chatListPage(folder: folder, limit: limit) })
    }

    // MARK: TlkHistoryService

    func observe(_ request: TlkHistoryRequest) -> AsyncStream<TlkHistoryPage> {
        let database = self.database
        return self.watch({ $0.histories.contains(request.chat) }, { try database.historyPage(request) })
    }

    // MARK: TlkMessageSending

    func sendText(_ text: String, to chat: TlkPeerID, replyTo: TlkMessageID?) async throws -> TlkMessageID {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            throw TlkContractError.emptyMessage
        }
        // TODO(K4 step 2): hand the local message to the core's outbox; the sync step with its cloud id replaces it.
        return try self.database.insertLocalMessage(text: trimmed, to: chat, replyTo: replyTo, date: self.now()).id
    }
}
