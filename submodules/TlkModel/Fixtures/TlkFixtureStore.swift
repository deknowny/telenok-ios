import Foundation
import TlkModel

/// An in-memory account that implements every service of the contract: for host tests and screen previews, and as
/// the reference of how an implementation behaves (snapshot first, then a snapshot per change; windows by anchor).
/// Media, the update feed and calls stay the pending stubs, as in the first slice of the real adapter.
public actor TlkFixtureStore: TlkAccountService, TlkChatListService, TlkHistoryService, TlkPeerService, TlkMessageSending {
    /// The id space the store gives to messages it sends (the real storage's local space).
    public static let localSpace: Int32 = 1

    private struct ChatState {
        var folder: TlkChatFolder
        var pinnedRank: UInt16?
        var isMuted: Bool
        var unreadCount: Int32
        var draftText: String?
    }

    private var account: TlkAccount
    private var peers: [TlkPeerID: TlkPeer] = [:]
    private var chats: [TlkPeerID: ChatState] = [:]
    private var messages: [TlkPeerID: [TlkMessageID: TlkMessage]] = [:]
    private var clock: Int32

    private var accountObservers: [UUID: AsyncStream<TlkAccount>.Continuation] = [:]
    private var peerObservers: [UUID: (TlkPeerID, AsyncStream<TlkPeer>.Continuation)] = [:]
    private var listObservers: [UUID: (TlkChatFolder, Int, AsyncStream<TlkChatListPage>.Continuation)] = [:]
    private var historyObservers: [UUID: (TlkHistoryRequest, AsyncStream<TlkHistoryPage>.Continuation)] = [:]

    public init(me: TlkPeer, clock: Int32 = 1_700_000_000) {
        self.account = TlkAccount(id: me.id, profile: me)
        self.peers[me.id] = me
        self.clock = clock
    }

    /// The store as a session.
    public nonisolated var session: TlkSession {
        return TlkSession(account: self, chats: self, history: self, peers: self, sending: self)
    }

    // MARK: Filling and changing

    public func put(peer: TlkPeer) {
        self.peers[peer.id] = peer
        if peer.id == self.account.id {
            self.account = TlkAccount(id: peer.id, profile: peer)
            for continuation in self.accountObservers.values {
                continuation.yield(self.account)
            }
        }
        for (id, continuation) in self.peerObservers.values where id == peer.id {
            continuation.yield(peer)
        }
        self.publishLists()
    }

    public func openChat(
        _ peer: TlkPeerID,
        folder: TlkChatFolder = .main,
        pinnedRank: UInt16? = nil,
        isMuted: Bool = false,
        unreadCount: Int32 = 0,
        draftText: String? = nil
    ) {
        self.chats[peer] = ChatState(folder: folder, pinnedRank: pinnedRank, isMuted: isMuted, unreadCount: unreadCount, draftText: draftText)
        self.publishLists()
    }

    /// Adds or replaces messages (same id = an edit).
    public func put(messages list: [TlkMessage]) {
        for message in list {
            self.messages[message.id.chat, default: [:]][message.id] = message
            self.clock = max(self.clock, message.date)
        }
        self.publishLists()
        self.publishHistories()
    }

    public func delete(_ ids: [TlkMessageID]) {
        for id in ids {
            self.messages[id.chat]?[id] = nil
        }
        self.publishLists()
        self.publishHistories()
    }

    // MARK: TlkAccountService

    public func current() async throws -> TlkAccount {
        return self.account
    }

    public nonisolated func observe() -> AsyncStream<TlkAccount> {
        let (stream, continuation) = AsyncStream.makeStream(of: TlkAccount.self)
        let token = UUID()
        continuation.onTermination = { _ in
            Task { await self.dropAccountObserver(token) }
        }
        Task { await self.addAccountObserver(token, continuation) }
        return stream
    }

    private func addAccountObserver(_ token: UUID, _ continuation: AsyncStream<TlkAccount>.Continuation) {
        self.accountObservers[token] = continuation
        continuation.yield(self.account)
    }

    private func dropAccountObserver(_ token: UUID) {
        self.accountObservers[token] = nil
    }

    // MARK: TlkPeerService

    public func peer(_ id: TlkPeerID) async throws -> TlkPeer {
        guard let peer = self.peers[id] else {
            throw TlkContractError.notFound
        }
        return peer
    }

    public nonisolated func observe(_ id: TlkPeerID) -> AsyncStream<TlkPeer> {
        let (stream, continuation) = AsyncStream.makeStream(of: TlkPeer.self)
        let token = UUID()
        continuation.onTermination = { _ in
            Task { await self.dropPeerObserver(token) }
        }
        Task { await self.addPeerObserver(token, id, continuation) }
        return stream
    }

    private func addPeerObserver(_ token: UUID, _ id: TlkPeerID, _ continuation: AsyncStream<TlkPeer>.Continuation) {
        guard let peer = self.peers[id] else {
            continuation.finish()
            return
        }
        self.peerObservers[token] = (id, continuation)
        continuation.yield(peer)
    }

    private func dropPeerObserver(_ token: UUID) {
        self.peerObservers[token] = nil
    }

    // MARK: TlkChatListService

    public nonisolated func observe(folder: TlkChatFolder, limit: Int) -> AsyncStream<TlkChatListPage> {
        let (stream, continuation) = AsyncStream.makeStream(of: TlkChatListPage.self)
        let token = UUID()
        continuation.onTermination = { _ in
            Task { await self.dropListObserver(token) }
        }
        Task { await self.addListObserver(token, folder, limit, continuation) }
        return stream
    }

    private func addListObserver(_ token: UUID, _ folder: TlkChatFolder, _ limit: Int, _ continuation: AsyncStream<TlkChatListPage>.Continuation) {
        self.listObservers[token] = (folder, limit, continuation)
        continuation.yield(self.listPage(folder: folder, limit: limit))
    }

    private func dropListObserver(_ token: UUID) {
        self.listObservers[token] = nil
    }

    private func listPage(folder: TlkChatFolder, limit: Int) -> TlkChatListPage {
        var rows: [TlkChat] = []
        for (id, state) in self.chats where state.folder == folder {
            let last = self.messages[id]?.values.max(by: { $0.point < $1.point })
            rows.append(TlkChat(
                id: id,
                peer: self.peers[id],
                lastMessage: last,
                unreadCount: state.unreadCount,
                isMuted: state.isMuted,
                draftText: state.draftText,
                position: TlkChatPosition(pinnedRank: state.pinnedRank, date: last?.date ?? 0, tieBreaker: last?.id)
            ))
        }
        let all = TlkChatListPage.assemble(folder: folder, rows: rows, hasMore: false, isLoading: false)
        let capped = max(1, limit)
        return TlkChatListPage(folder: folder, chats: Array(all.chats.prefix(capped)), hasMore: all.chats.count > capped, isLoading: false)
    }

    private func publishLists() {
        for (folder, limit, continuation) in self.listObservers.values {
            continuation.yield(self.listPage(folder: folder, limit: limit))
        }
    }

    // MARK: TlkHistoryService

    public nonisolated func observe(_ request: TlkHistoryRequest) -> AsyncStream<TlkHistoryPage> {
        let (stream, continuation) = AsyncStream.makeStream(of: TlkHistoryPage.self)
        let token = UUID()
        continuation.onTermination = { _ in
            Task { await self.dropHistoryObserver(token) }
        }
        Task { await self.addHistoryObserver(token, request, continuation) }
        return stream
    }

    private func addHistoryObserver(_ token: UUID, _ request: TlkHistoryRequest, _ continuation: AsyncStream<TlkHistoryPage>.Continuation) {
        self.historyObservers[token] = (request, continuation)
        continuation.yield(self.historyPage(request))
    }

    private func dropHistoryObserver(_ token: UUID) {
        self.historyObservers[token] = nil
    }

    private func historyPage(_ request: TlkHistoryRequest) -> TlkHistoryPage {
        let all = TlkHistoryPage.assemble(chat: request.chat, messages: Array((self.messages[request.chat] ?? [:]).values), hasOlder: false, hasNewer: false, isLoading: false).messages
        let window = TlkHistoryWindow.range(for: request.anchor, in: all.map(\.point), limit: request.limit)
        return TlkHistoryPage(
            chat: request.chat,
            messages: Array(all[window]),
            hasOlder: window.lowerBound > 0,
            hasNewer: window.upperBound < all.count,
            isLoading: false
        )
    }

    private func publishHistories() {
        for (request, continuation) in self.historyObservers.values {
            continuation.yield(self.historyPage(request))
        }
    }

    // MARK: TlkMessageSending

    public func sendText(_ text: String, to chat: TlkPeerID, replyTo: TlkMessageID?) async throws -> TlkMessageID {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            throw TlkContractError.emptyMessage
        }
        guard self.chats[chat] != nil else {
            throw TlkContractError.notFound
        }
        var serial: Int32 = 1
        for id in (self.messages[chat] ?? [:]).keys where id.space == TlkFixtureStore.localSpace {
            serial = max(serial, id.serial + 1)
        }
        self.clock += 1
        let id = TlkMessageID(chat: chat, space: TlkFixtureStore.localSpace, serial: serial)
        let message = TlkMessage(id: id, date: self.clock, author: self.account.id, delivery: .sending, text: trimmed, replyTo: replyTo)
        self.put(messages: [message])
        return id
    }
}
