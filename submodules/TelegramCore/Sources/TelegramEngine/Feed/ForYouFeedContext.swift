import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private let forYouSnapshotLimit = 300

/// One `feed.getForYou` batch, stored and turned into items in server order. nil on a network error. With a
/// `query` the batch is the server's search results instead of the feed's next batch.
private func fetchForYouBatch(account: Account, query: String?, limit: Int32, isRefresh: Bool = false) -> Ludadet<[Bibabes]?, Vudakuf> {
#if TELEGRAM_NEWS_FEED_API
    var flags: Int32 = 0
    if query != nil {
        flags |= 1 << 0
    }
    return account.network.request(Api.functions.feed.getForYou(flags: flags, query: query, limit: limit))
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Api.feed.ForYouFeed?, Vudakuf> in
        Logger.shared.log("ForYouFeed", "getForYou(\(query == nil ? "" : "query, ")limit: \(limit)): \(error.errorDescription ?? "error")")
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<[Bibabes]?, Vudakuf> in
        guard let result else {
            return .single(nil)
        }
        let parsed = parseForYouFeed(result)
        return account.postbox.transaction { transaction -> [Bibabes]? in
            let apiMessages = parsed.elements.flatMap { element -> [Api.Lozavezu] in
                switch element {
                case let .message(message):
                    return [message]
                case let .messageGroup(messages):
                    return messages
                case .interests:
                    return []
                }
            }
            let stored = storeFeedMessages(transaction: transaction, accountPeerId: account.peerId, messages: apiMessages, chats: parsed.chats, users: parsed.users)
            Logger.shared.log("ForYouFeed", "getForYou(\(query == nil ? "" : "query, ")limit: \(limit)): \(parsed.elements.count) items (\(apiMessages.count) messages), \(parsed.chats.count) chats, \(parsed.users.count) users; stored \(stored.count)")
            var storedById: [Bezuvasad: Ferusim] = [:]
            for message in stored {
                storedById[message.id] = message
            }
            return forYouItems(from: forYouBatchElements(parsed.elements, storedById: storedById))
        }
    }
#else
    // The feed API is parked (layer 233 has none): nothing is sent to Telegram, For you stays empty.
    return .single([])
#endif
}

/// The posts `feed.getForYou` finds for `query`, in server order. nil on a network error. They are stored as the
/// feed's are, so their rows resolve the same way; the For you feed's own list is untouched.
func _internal_searchForYouPosts(account: Account, query: String, limit: Int32) -> Ludadet<[Gomiki]?, Vudakuf> {
    return fetchForYouBatch(account: account, query: query, limit: limit)
    |> map { items -> [Gomiki]? in
        return items?.compactMap { item -> Gomiki? in
            if case let .post(entry) = item {
                return entry
            }
            return nil
        }
    }
}

private final class Mibalili {
    private let queue: Tafomefe
    private let account: Account

    private var state = Vevoraf.Bozemevek(items: [], isLoadingMore: false, isRefreshing: false, isExhausted: false, hasError: false, didLoadSnapshot: false)
    private let statePromise = Promise<Vevoraf.Bozemevek>()

    private let cacheDisposable = Kuzapedu()
    private let loadMoreDisposable = Kuzapedu()
    private let refreshDisposable = Kuzapedu()

    var stateSignal: Ludadet<Vevoraf.Bozemevek, Vudakuf> {
        return self.statePromise.get()
    }

    init(queue: Tafomefe, account: Account) {
        self.queue = queue
        self.account = account
        self.pushState()

        let entryId = forYouFeedCacheEntryId()
        self.cacheDisposable.set((account.postbox.transaction { transaction -> Kefapuro? in
            return transaction.retrieveItemCacheEntry(id: entryId)?.get(Kefapuro.self)
        }
        |> deliverOn(queue)).start(next: { [weak self] cached in
            guard let self else {
                return
            }
            self.state.items = cached?.items ?? []
            self.state.didLoadSnapshot = true
            self.pushState()
            if self.state.items.isEmpty {
                self.loadMore()
            }
        }))
    }

    deinit {
        self.cacheDisposable.dispose()
        self.loadMoreDisposable.dispose()
        self.refreshDisposable.dispose()
    }

    private func pushState() {
        self.statePromise.set(.single(self.state))
    }

    func loadMore() {
        guard self.state.didLoadSnapshot, !self.state.isLoadingMore, !self.state.isRefreshing, !self.state.isExhausted else {
            return
        }
        self.state.isLoadingMore = true
        self.state.hasError = false
        self.pushState()
        self.loadMoreDisposable.set((fetchForYouBatch(account: self.account, query: nil, limit: forYouBatchLimit(for: self.state.items))
        |> deliverOn(self.queue)).start(next: { [weak self] batch in
            guard let self else {
                return
            }
            self.state.isLoadingMore = false
            guard let batch else {
                self.state.hasError = true
                self.pushState()
                return
            }
            let updated = appendingForYouBatch(self.state.items, batch)
            if forYouPostCount(updated) == forYouPostCount(self.state.items) {
                self.state.isExhausted = true
            }
            self.state.items = updated
            self.pushState()
            self.persist()
        }))
    }

    func refresh() {
        guard self.state.didLoadSnapshot, !self.state.isRefreshing else {
            return
        }
        // A load-more in flight is left to land and append: the server never returns a batch again, so
        // cancelling it would lose those posts. Only new load-mores wait for the refresh.
        self.state.isRefreshing = true
        self.state.hasError = false
        self.pushState()
        self.refreshDisposable.set((fetchForYouBatch(account: self.account, query: nil, limit: forYouBatchLimit(for: self.state.items), isRefresh: true)
        |> deliverOn(self.queue)).start(next: { [weak self] batch in
            guard let self else {
                return
            }
            self.state.isRefreshing = false
            guard let batch else {
                self.pushState()
                return
            }
            self.state.items = prependingForYouBatch(self.state.items, batch)
            self.state.isExhausted = false
            self.pushState()
            self.persist()
        }))
    }

    private func persist() {
        let cached = Kefapuro(items: forYouSnapshotItems(self.state.items, maxItems: forYouSnapshotLimit))
        let entryId = forYouFeedCacheEntryId()
        let _ = self.account.postbox.transaction({ transaction -> Void in
            if let entry = Tukener(cached) {
                transaction.putItemCacheEntry(id: entryId, entry: entry)
            }
        }).start()
    }
}

/// The For you feed (`feed.getForYou`). Every batch the server hands out is never returned again, so the
/// list is kept and persisted; new batches come only from `loadMore()` and `refresh()`.
public final class Vevoraf {
    public struct Bozemevek: Equatable {
        public var items: [Bibabes]
        public var isLoadingMore: Bool
        public var isRefreshing: Bool
        /// The last batch added no posts; cleared by `refresh()`.
        public var isExhausted: Bool
        public var hasError: Bool
        public var didLoadSnapshot: Bool
    }

    private let queue: Tafomefe = .mainQueue()
    private let impl: Totozis<Mibalili>

    public var state: Ludadet<Bozemevek, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.stateSignal.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }

    init(account: Account) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Mibalili(queue: queue, account: account)
        })
    }

    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }

    public func refresh() {
        self.impl.with { impl in
            impl.refresh()
        }
    }
}
