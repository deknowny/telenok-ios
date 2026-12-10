import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TelenokFeedProtocol

/// One Telegram account's link to Telenok's feed server (https://api.telenok.me, contract `telenok/server/openapi.yaml`
/// in the garvis repository).
///
/// - Sign-in: the reader's own session asks Telegram for the Mini App of @telenokapp's menu button
///   (`messages.requestWebView`, or `requestSimpleWebView` where the menu does not answer signed), takes the signed
///   `tgWebAppData` from the URL and trades it at `POST /v1/auth/telegram` for a bearer token of about 30 days, kept in
///   the keychain (TelenokFeedTokens) and renewed a day before its end or when the server stops taking it (401).
/// - Events: the lines below go to `POST /v1/events` in batches (TelenokFeedOutbox): at 40 lines or 10 s after the
///   first, at most 500 a call, back in the queue when the network fails, all at once when the app goes to the
///   background. The queue waits in Caches/telenok-feed-signals-<account>.jsonl while there is no token yet.
/// - Fallback: when HTTPS does not answer (TelenokFeedFallback), events go as `t1 ev` inline queries to the feed bot
///   (no token needed: Telegram tells the bot who asks), and the connectivity config comes as `t1 cfg`.
/// - Connection statistics: the MTProto engine's counters per hello profile and route kind (TelenokConnectionStats),
///   added up into one `connection` line of the events about once an hour; counters only, no address or network.
///
/// The feed is the reader's subscriptions (OD-340): nothing about the posts or what the reader does with them leaves
/// the phone, and nothing is asked of the server for the feed itself. Main queue.
public final class TelenokFeedLink {
    private static let linksLock = NSLock()
    /// The queue files are written on, in order.
    private static let saveQueue = Tafomefe()
    private static var links: [Borusedu.Id: TelenokFeedLink] = [:]

    /// The account's link, made on the first call.
    public static func link(engine: Tinufate, accountPeerId: Borusedu.Id) -> TelenokFeedLink {
        linksLock.lock()
        defer { linksLock.unlock() }
        if let current = links[accountPeerId] {
            current.engine = engine
            current.inline.update(engine: engine)
            return current
        }
        let link = TelenokFeedLink(engine: engine, accountPeerId: accountPeerId)
        links[accountPeerId] = link
        return link
    }

    public static func existing(accountPeerId: Borusedu.Id) -> TelenokFeedLink? {
        linksLock.lock()
        defer { linksLock.unlock() }
        return links[accountPeerId]
    }

    private weak var engine: Tinufate?
    private let accountPeerId: Borusedu.Id
    /// The account's inline queries to the feed bot (the fallback channel).
    let inline: TelenokFeedInlineChannel
    private var outbox: TelenokFeedOutbox
    /// The events batch on its way through inline queries: kept, with its id, until the server answers its last part,
    /// so a retry is the same batch (the server records a batch id once).
    private var inlineBatch: TelenokInlineEventsBatch?
    private var flushTimer: TlkReactive.Timer?
    private var isSending = false
    private var flushCompletions: [() -> Void] = []

    private let signInDisposable = Kuzapedu()
    private var isSigningIn = false
    /// When the next sign-in may be tried after a failed one.
    private var signInNotBefore: Double = 0.0
    private var observers: [NSObjectProtocol] = []

    private init(engine: Tinufate, accountPeerId: Borusedu.Id) {
        self.engine = engine
        self.accountPeerId = accountPeerId
        self.inline = TelenokFeedInlineChannel(engine: engine, accountPeerId: accountPeerId)
        self.outbox = TelenokFeedOutbox(lines: TelenokFeedLink.loadLines(accountPeerId: accountPeerId))

        self.observers.append(NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main, using: { [weak self] _ in
            self?.enterBackground()
        }))
    }

    deinit {
        for observer in self.observers {
            NotificationCenter.default.removeObserver(observer)
        }
        self.signInDisposable.dispose()
        self.flushTimer?.invalidate()
    }

    private var server: URL? {
        return TelenokFeedSettings.serverURL
    }

    private var token: TelenokFeedToken? {
        return TelenokFeedTokens.shared.token(accountPeerId: self.accountPeerId)
    }

    // MARK: Sign-in

    /// The feed opened: sign in if there is no usable token, send what waits.
    public func start() {
        self.pushConnectionStatsIfDue()
        if let token = self.token, token.isUsable(now: Date()) {
            self.flush()
        } else {
            self.signIn()
        }
    }

    /// Asks Telegram for @telenokapp's signed Mini App data with the reader's session and trades it for a token. A
    /// failed try waits 10 minutes (an hour when the server has no bot token yet) before the next.
    public func signIn() {
        if !Thread.isMainThread {
            Tafomefe.mainQueue().async {
                self.signIn()
            }
            return
        }
        let now = CFAbsoluteTimeGetCurrent()
        guard !self.isSigningIn, now >= self.signInNotBefore, let engine = self.engine, let server = self.server else {
            return
        }
        self.isSigningIn = true
        let url = server.absoluteString
        let botUsername = TelenokFeedSettings.botUsername

        let initData: Ludadet<String?, Vudakuf> = engine.peers.resolvePeerByName(name: botUsername, referrer: nil)
        |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
            switch result {
            case .progress:
                return .complete()
            case let .result(peer):
                return .single(peer)
            }
        }
        |> take(1)
        |> mapToSignal { peer -> Ludadet<String?, Vudakuf> in
            guard let peer, case .user = peer else {
                return .single(nil)
            }
            let menu: Ludadet<String?, Vudakuf> = engine.messages.requestWebView(peerId: peer.id, botId: peer.id, url: url, payload: nil, themeParams: nil, fromMenu: true, replyToMessageId: nil, threadId: nil)
            |> map { result -> String? in
                return TelenokFeedAPI.initData(fromWebViewURL: result.url)
            }
            |> `catch` { _ -> Ludadet<String?, Vudakuf> in
                return .single(nil)
            }
            let simple: Ludadet<String?, Vudakuf> = engine.messages.requestSimpleWebView(botId: peer.id, url: url, source: .generic, themeParams: nil)
            |> map { result -> String? in
                return TelenokFeedAPI.initData(fromWebViewURL: result.url)
            }
            |> `catch` { _ -> Ludadet<String?, Vudakuf> in
                return .single(nil)
            }
            return menu
            |> mapToSignal { data -> Ludadet<String?, Vudakuf> in
                if let data {
                    return .single(data)
                }
                return simple
            }
        }

        let exchange: Ludadet<(TelenokFeedToken?, Int, Bool), Vudakuf> = initData
        |> mapToSignal { initData -> Ludadet<(TelenokFeedToken?, Int, Bool), Vudakuf> in
            guard let initData, let request = TelenokFeedAPI.authRequest(server: server, initData: initData) else {
                return .single((nil, 0, false))
            }
            return TelenokFeedLink.load(request)
            |> map { data, status, unreachable -> (TelenokFeedToken?, Int, Bool) in
                guard status == 200, let data else {
                    return (nil, status, unreachable)
                }
                return (TelenokFeedToken.decodeAuthResponse(data), status, false)
            }
        }

        self.signInDisposable.set((exchange
        |> deliverOnMainQueue).start(next: { [weak self] token, status, unreachable in
            guard let self else {
                return
            }
            self.isSigningIn = false
            guard let token else {
                if unreachable {
                    // HTTPS does not answer: try again when it is probed back, the events go inline meanwhile.
                    self.signInNotBefore = CFAbsoluteTimeGetCurrent() + TelenokFeedRoute.firstRetry
                    Logger.shared.log("TelenokFeed", "sign-in: HTTPS does not answer")
                    self.fallbackEngaged()
                    self.flush()
                } else {
                    self.signInNotBefore = CFAbsoluteTimeGetCurrent() + (status == 503 ? 3600.0 : 600.0)
                    Logger.shared.log("TelenokFeed", "sign-in failed: \(status == 0 ? "no initData" : "HTTP \(status)")")
                }
                return
            }
            TelenokFeedTokens.shared.set(token, accountPeerId: self.accountPeerId)
            Logger.shared.log("TelenokFeed", "signed in")
            self.flush()
        }))
    }

    private func schedule(after delay: Double) {
        if self.flushTimer != nil {
            return
        }
        let timer = TlkReactive.Timer(timeout: delay, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            self.flushTimer = nil
            self.flush()
        }, queue: Tafomefe.mainQueue())
        self.flushTimer = timer
        timer.start()
    }

    /// Sends what waits, a batch after another, until the queue is empty or a send fails: over HTTPS with the token,
    /// or, while HTTPS does not answer, as inline queries.
    public func flush(completion: (() -> Void)? = nil) {
        if let completion {
            self.flushCompletions.append(completion)
        }
        self.flushTimer?.invalidate()
        self.flushTimer = nil
        if self.isSending {
            return
        }
        guard (!self.outbox.isEmpty || self.inlineBatch != nil), let server = self.server else {
            self.finishFlush()
            return
        }
        if TelenokFeedFallback.shared.path() == .inline {
            self.flushInline()
            return
        }
        if let inlineBatch = self.inlineBatch {
            // HTTPS is back: the batch the fallback did not finish goes over HTTPS with the rest.
            self.outbox.putBack(inlineBatch.lines)
            self.inlineBatch = nil
        }
        guard let token = self.token, token.expiresAt > Date() else {
            // Events need a token over HTTPS: they wait for the sign-in.
            self.signIn()
            self.finishFlush()
            return
        }
        self.isSending = true
        let batch = self.outbox.takeBatch()
        let request = TelenokFeedAPI.eventsRequest(server: server, lines: batch, token: token.token)
        let _ = (TelenokFeedLink.load(request)
        |> deliverOnMainQueue).start(next: { [weak self] _, status, unreachable in
            guard let self else {
                return
            }
            self.isSending = false
            if unreachable {
                self.outbox.putBack(batch)
                self.fallbackEngaged()
                self.flushInline()
                return
            }
            switch TelenokFeedOutbox.outcome(status: status == 0 ? nil : status) {
            case .done:
                self.save()
                if self.outbox.isEmpty {
                    self.finishFlush()
                } else {
                    self.flush()
                }
            case .unauthorized:
                self.outbox.putBack(batch)
                TelenokFeedTokens.shared.set(nil, accountPeerId: self.accountPeerId)
                self.signIn()
                self.finishFlush()
            case .retry:
                self.outbox.putBack(batch)
                self.schedule(after: TelenokFeedOutbox.retryDelay)
                self.finishFlush()
            }
        })
    }

    /// One events batch through `t1 ev` queries (TelenokInlineEventsBatch: at most 16 parts), its parts one after
    /// another within the account's query budget; the next batch after its last part is answered.
    private func flushInline() {
        let fallback = TelenokFeedFallback.shared
        guard fallback.isInlineAvailable else {
            self.schedule(after: max(1.0, fallback.inlineDelay))
            self.finishFlush()
            return
        }
        if self.inlineBatch == nil {
            guard let batch = TelenokInlineEventsBatch.make(lines: self.outbox.lines, id: TelenokInlineEventsBatch.newId()) else {
                if !self.outbox.isEmpty {
                    // Not even one line fits in a batch: it can never go, drop it.
                    let _ = self.outbox.take(1)
                    self.save()
                }
                self.finishFlush()
                return
            }
            let _ = self.outbox.take(batch.lines.count)
            self.inlineBatch = batch
            self.save()
        }
        guard let batch = self.inlineBatch else {
            self.finishFlush()
            return
        }
        self.isSending = true
        self.sendInlinePart(batch, index: 0)
    }

    private func sendInlinePart(_ batch: TelenokInlineEventsBatch, index: Int) {
        let _ = (self.inline.ask(query: batch.queries[index])
        |> deliverOnMainQueue).start(next: { [weak self] result in
            guard let self else {
                return
            }
            guard self.inlineBatch?.id == batch.id else {
                self.isSending = false
                self.finishFlush()
                return
            }
            var finished: Bool?
            switch result {
            case let .payload(data):
                switch TelenokInlineEventsReply.decode(data) {
                case .result?:
                    finished = true
                case .ack?:
                    if index + 1 < batch.queries.count {
                        self.sendInlinePart(batch, index: index + 1)
                        return
                    }
                    // Every part was sent and the server still waits for one: send the batch again later.
                    finished = false
                case nil:
                    finished = false
                }
            case let .error(code):
                switch code {
                case "busy", "internal", "unavailable":
                    finished = false
                default:
                    // `bad_batch`, `too_many_events`…: the server will never take it, as a 4xx over HTTPS.
                    Logger.shared.log("TelenokFeed", "inline: events refused: \(code)")
                    finished = true
                }
            case .silent:
                finished = false
            }
            self.isSending = false
            if finished == true {
                self.inlineBatch = nil
                self.save()
                if self.outbox.isEmpty {
                    self.finishFlush()
                } else {
                    self.flush()
                }
            } else {
                self.schedule(after: max(TelenokFeedOutbox.retryDelay, TelenokFeedFallback.shared.inlineDelay))
                self.finishFlush()
            }
        })
    }

    /// HTTPS did not answer: the fallback brings the connectivity config if it is due.
    func fallbackEngaged() {
        TelenokFeedFallback.shared.refreshConnectivityConfig(channel: self.inline)
    }

    private func finishFlush() {
        let completions = self.flushCompletions
        self.flushCompletions.removeAll()
        for completion in completions {
            completion()
        }
    }

    /// The app goes to the background: the queue goes out while iOS lets it.
    private func enterBackground() {
        self.pushConnectionStatsIfDue()
        if self.outbox.isEmpty && self.inlineBatch == nil {
            return
        }
        var task = UIBackgroundTaskIdentifier.invalid
        let end = {
            if task != .invalid {
                UIApplication.shared.endBackgroundTask(task)
                task = .invalid
            }
        }
        task = UIApplication.shared.beginBackgroundTask(withName: "TelenokFeedEvents", expirationHandler: end)
        self.flush(completion: end)
    }

    /// The engine's connection counters (TelenokConnectionStats: windows MTProtoRustEngine keeps), one line with the
    /// other events when an hour passed since the last; the next flush takes it. App-wide: whichever account's link
    /// comes first sends it.
    private func pushConnectionStatsIfDue() {
        guard self.server != nil else {
            return
        }
        let defaults = UserDefaults.standard
        let now = Date().timeIntervalSince1970
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        guard let due = TelenokConnectionStats.due(defaults: defaults, now: now, build: build) else {
            return
        }
        if let line = due.line {
            self.outbox.push([line])
            self.save()
            self.schedule(after: TelenokFeedOutbox.flushDelay)
        }
        TelenokConnectionStats.markSent(defaults: defaults, seq: due.seq, now: now)
    }

    // MARK: Network and storage

    /// The response's body, HTTP status (0: no answer) and whether HTTPS did not answer at all (TelenokFeedFallback
    /// learns it here).
    private static func load(_ request: URLRequest) -> Ludadet<(Data?, Int, Bool), Vudakuf> {
        return Ludadet { subscriber in
            let task = URLSession.shared.dataTask(with: request, completionHandler: { data, response, error in
                let status = error == nil ? ((response as? HTTPURLResponse)?.statusCode ?? 0) : 0
                let unreachable = TelenokFeedRoute.isUnreachable(status: status, error: error)
                if (error as? URLError)?.code != .cancelled {
                    TelenokFeedFallback.shared.httpsFinished(unreachable: unreachable)
                }
                subscriber.putNext((data, status, unreachable))
                subscriber.putCompletion()
            })
            task.resume()
            return Zelemefa {
                task.cancel()
            }
        }
    }

    private static func fileURL(accountPeerId: Borusedu.Id) -> URL? {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("telenok-feed-signals-\(accountPeerId.id._internalGetInt64Value()).jsonl")
    }

    private static func loadLines(accountPeerId: Borusedu.Id) -> [String] {
        guard let url = fileURL(accountPeerId: accountPeerId), let data = try? Data(contentsOf: url), let text = String(data: data, encoding: .utf8) else {
            return []
        }
        return text.split(separator: "\n").map(String.init).filter { !$0.isEmpty }
    }

    private func save() {
        guard let url = TelenokFeedLink.fileURL(accountPeerId: self.accountPeerId) else {
            return
        }
        let lines = (self.inlineBatch?.lines ?? []) + self.outbox.lines
        TelenokFeedLink.saveQueue.async {
            if lines.isEmpty {
                try? FileManager.default.removeItem(at: url)
            } else {
                try? Data(lines.joined(separator: "\n").utf8).write(to: url, options: [.atomic])
            }
        }
    }
}
