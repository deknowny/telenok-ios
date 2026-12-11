import Foundation
import TlkReactive
import TlkKernel
import TelenokFeedProtocol

/// The process-wide choice between our HTTPS and the inline fallback (TelenokFeedRoute: the network is the phone's,
/// not an account's), and the connectivity config the fallback brings when HTTPS is down.
final class TelenokFeedFallback {
    static let shared = TelenokFeedFallback()

    /// mthell's kept config (`RustConnectivityConfig.key` in MTProtoRustEngine): the engine reads it at start.
    static let connectivityConfigKey = "telenok.connectivityConfig.v1"
    /// Posted with the verified envelope (`Data`) as the object: the running mthell engine takes it at once.
    static let connectivityConfigOffered = Notification.Name("TelenokConnectivityConfigOffered")
    private static let configNextAskKey = "telenok.feed.inline.configNextAsk"
    /// How often the config is asked through the fallback (the server's TTL), and after a failed ask.
    private static let configInterval: Double = 6.0 * 60.0 * 60.0
    private static let configRetry: Double = 30.0 * 60.0

    private let lock = NSLock()
    private var route = TelenokFeedRoute()
    private var isAskingConfig = false

    private static func now() -> Double {
        return CFAbsoluteTimeGetCurrent()
    }

    private static func log(_ text: String) {
        Logger.shared.log("TelenokFeed", text)
    }

    /// The channel of the next request (one request at a time probes HTTPS again while it is down).
    func path() -> TelenokFeedRoute.Path {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.route.path(now: TelenokFeedFallback.now())
    }

    var isHttpsDown: Bool {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.route.isHttpsDown
    }

    var isInlineAvailable: Bool {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.route.isInlineAvailable(now: TelenokFeedFallback.now())
    }

    /// When inline may be asked again (0: now).
    var inlineDelay: Double {
        self.lock.lock()
        defer { self.lock.unlock() }
        return max(0.0, self.route.inlineNotBefore - TelenokFeedFallback.now())
    }

    /// An HTTPS request finished: `unreachable`, no HTTP status at all; else the server answered (any status).
    func httpsFinished(unreachable: Bool) {
        self.lock.lock()
        let wasDown = self.route.isHttpsDown
        if unreachable {
            self.route.httpsUnreachable(now: TelenokFeedFallback.now())
        } else {
            self.route.httpsAnswered()
        }
        self.lock.unlock()
        if unreachable && !wasDown {
            TelenokFeedFallback.log("HTTPS does not answer: the feed goes through inline queries")
        } else if !unreachable && wasDown {
            TelenokFeedFallback.log("HTTPS answers again")
        }
    }

    func inlineFinished(answered: Bool) {
        self.lock.lock()
        if answered {
            self.route.inlineAnswered()
        } else {
            self.route.inlineSilent(now: TelenokFeedFallback.now())
        }
        self.lock.unlock()
    }

    /// While HTTPS is down, asks `t1 cfg` (at most every 6 hours, 30 minutes after a failed ask) and keeps a verified
    /// config newer than the kept one for mthell.
    func refreshConnectivityConfig(channel: TelenokFeedInlineChannel) {
        let now = Date().timeIntervalSince1970
        self.lock.lock()
        let nextAskAt = UserDefaults.standard.double(forKey: TelenokFeedFallback.configNextAskKey)
        guard self.route.isHttpsDown, !self.isAskingConfig, now >= nextAskAt else {
            self.lock.unlock()
            return
        }
        self.isAskingConfig = true
        self.lock.unlock()
        let _ = (channel.ask(.config)
        |> deliverOnMainQueue).start(next: { [weak self] result in
            guard let self else {
                return
            }
            var isGood = false
            switch result {
            case let .payload(data):
                if let config = TelenokConnectivityConfig.verify(data) {
                    isGood = true
                    let kept = UserDefaults.standard.data(forKey: TelenokFeedFallback.connectivityConfigKey)
                    if TelenokConnectivityConfig.isNewer(config, than: kept) {
                        UserDefaults.standard.set(config.signed, forKey: TelenokFeedFallback.connectivityConfigKey)
                        NotificationCenter.default.post(name: TelenokFeedFallback.connectivityConfigOffered, object: config.signed)
                        TelenokFeedFallback.log("inline: connectivity config \(config.version) kept (\(config.routeCount) routes)")
                    }
                } else {
                    TelenokFeedFallback.log("inline: the connectivity config does not verify")
                }
            case let .error(code):
                TelenokFeedFallback.log("inline: cfg answered \(code)")
            case .silent:
                break
            }
            UserDefaults.standard.set(now + (isGood ? TelenokFeedFallback.configInterval : TelenokFeedFallback.configRetry), forKey: TelenokFeedFallback.configNextAskKey)
            self.lock.lock()
            self.isAskingConfig = false
            self.lock.unlock()
        })
    }
}

/// One account's inline queries to the feed bot (`messages.getInlineBotResults`, peer: the account's own chat): a
/// command's answer pages gathered, joined and inflated. Every query takes a slot of the account's budget
/// (TelenokInlineBudget, 60 a minute of the server's 120), has its own deadline, and a silent one backs the fallback
/// off (TelenokFeedFallback).
final class TelenokFeedInlineChannel {
    enum Result: Equatable {
        case payload(Data)
        /// `t1 ! <code>`.
        case error(String)
        /// No answer in time, an error from Telegram or an answer that is not ours.
        case silent
    }

    /// One query's deadline: Telegram waits for the bot a few seconds and the bot does not answer what it refuses.
    static let queryTimeout: Double = 15.0
    /// Answer pages of one payload at most (8 chunks each: 512 KiB deflated is ~22 pages; a feed page is one).
    static let maxPages = 24

    private weak var engine: Tinufate?
    private let accountPeerId: Borusedu.Id
    private let queue = Tafomefe()
    private var budget = TelenokInlineBudget()
    private var botPeerId: Borusedu.Id?

    init(engine: Tinufate, accountPeerId: Borusedu.Id) {
        self.engine = engine
        self.accountPeerId = accountPeerId
    }

    func update(engine: Tinufate) {
        self.queue.async {
            self.engine = engine
        }
    }

    private static func log(_ text: String) {
        Logger.shared.log("TelenokFeed", text)
    }

    /// Asks a command and gathers its whole answer.
    func ask(_ command: TelenokInlineCommand) -> Ludadet<Result, Vudakuf> {
        guard let query = command.query else {
            return .single(.error("bad_query"))
        }
        return self.ask(query: query)
    }

    func ask(query: String) -> Ludadet<Result, Vudakuf> {
        return self.bot()
        |> mapToSignal { [weak self] botId -> Ludadet<Result, Vudakuf> in
            guard let self, let botId else {
                return .single(.silent)
            }
            return self.collect(botId: botId, query: query, payload: TelenokInlinePayload(), offset: "", pages: 0)
        }
        |> afterNext { result in
            TelenokFeedFallback.shared.inlineFinished(answered: result != .silent)
        }
    }

    /// The feed bot's peer, resolved once (`contacts.resolveUsername`, through Telegram).
    private func bot() -> Ludadet<Borusedu.Id?, Vudakuf> {
        return Ludadet<Borusedu.Id?, Vudakuf> { [weak self] subscriber in
            guard let self else {
                subscriber.putNext(nil)
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let disposable = Kuzapedu()
            self.queue.async { [weak self] in
                guard let self else {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                if let botPeerId = self.botPeerId {
                    subscriber.putNext(botPeerId)
                    subscriber.putCompletion()
                    return
                }
                guard let engine = self.engine else {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                let resolve = engine.peers.resolvePeerByName(name: TelenokFeedSettings.botUsername, referrer: nil)
                |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                    switch result {
                    case .progress:
                        return .complete()
                    case let .result(peer):
                        return .single(peer)
                    }
                }
                |> take(1)
                |> timeout(TelenokFeedInlineChannel.queryTimeout, queue: self.queue, alternate: .single(nil))
                disposable.set((resolve |> deliverOn(self.queue)).start(next: { [weak self] peer in
                    var id: Borusedu.Id?
                    if let peer, case .user = peer {
                        id = peer.id
                        self?.botPeerId = peer.id
                    } else {
                        TelenokFeedInlineChannel.log("inline: @\(TelenokFeedSettings.botUsername) not found")
                    }
                    subscriber.putNext(id)
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    /// One answer page after the budget allows it, then the next pages until the payload is whole.
    private func collect(botId: Borusedu.Id, query: String, payload: TelenokInlinePayload, offset: String, pages: Int) -> Ludadet<Result, Vudakuf> {
        if pages >= TelenokFeedInlineChannel.maxPages {
            return .single(.silent)
        }
        return self.page(botId: botId, query: query, offset: offset)
        |> mapToSignal { [weak self] answer -> Ludadet<Result, Vudakuf> in
            guard let self else {
                return .single(.silent)
            }
            switch answer {
            case .malformed:
                return .single(.silent)
            case let .error(code):
                return .single(.error(code))
            case let .chunks(chunks, nextOffset):
                var payload = payload
                guard payload.add(chunks) else {
                    return .single(.silent)
                }
                if payload.isComplete {
                    guard let data = payload.decoded else {
                        TelenokFeedInlineChannel.log("inline: an answer does not decode")
                        return .single(.silent)
                    }
                    return .single(.payload(data))
                }
                guard let nextOffset else {
                    return .single(.silent)
                }
                return self.collect(botId: botId, query: query, payload: payload, offset: nextOffset, pages: pages + 1)
            }
        }
    }

    /// One `messages.getInlineBotResults`: the results' texts in order and the next offset.
    private func page(botId: Borusedu.Id, query: String, offset: String) -> Ludadet<TelenokInlineAnswer, Vudakuf> {
        let accountPeerId = self.accountPeerId
        let queue = self.queue
        return Ludadet<Double, Vudakuf> { [weak self] subscriber in
            queue.async {
                let wait = self?.budget.take(now: CFAbsoluteTimeGetCurrent()) ?? 0.0
                subscriber.putNext(wait)
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
        |> mapToSignal { [weak self] wait -> Ludadet<TelenokInlineAnswer, Vudakuf> in
            guard let engine = self?.engine else {
                return .single(.malformed)
            }
            let request: Ludadet<TelenokInlineAnswer, Vudakuf> = engine.messages.requestChatContextResults(botId: botId, peerId: accountPeerId, query: query, offset: offset)
            |> map { result -> TelenokInlineAnswer in
                guard let collection = result?.results else {
                    return .malformed
                }
                var texts: [String] = []
                for item in collection.results {
                    if case let .text(text, _, _, _, _, _) = item.message {
                        texts.append(text)
                    }
                }
                return TelenokInlineAnswer.parse(texts: texts, nextOffset: collection.nextOffset)
            }
            |> `catch` { _ -> Ludadet<TelenokInlineAnswer, Vudakuf> in
                return .single(.malformed)
            }
            |> take(1)
            |> timeout(TelenokFeedInlineChannel.queryTimeout, queue: queue, alternate: .single(.malformed))
            if wait > 0.0 {
                return Ludadet<Void, Vudakuf>.single(Void())
                |> delay(wait, queue: queue)
                |> mapToSignal { _ -> Ludadet<TelenokInlineAnswer, Vudakuf> in
                    return request
                }
            }
            return request
        }
    }
}
