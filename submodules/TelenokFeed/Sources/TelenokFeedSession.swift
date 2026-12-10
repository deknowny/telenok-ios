import Foundation
import TlkReactive
import TlkKernel
import TelenokCallRelay
import TelenokFeedProtocol

/// Signing in to Telenok's feed server with the person's own Telegram session, and what needs it: the
/// calls relay token (`POST /v1/calls/relay`, Q-332).
///
/// Sign-in (server/README.md «What the app calls»): `messages.requestWebView` from the menu button of the
/// feed bot @telenokapp (TelenokFeedSettings.botUsername, the same bot TelenokFeedLink signs in with; fallback
/// `requestSimpleWebView`) returns a URL whose `tgWebAppData` is initData signed by Telegram with the bot token;
/// `POST /v1/auth/telegram {"init_data": …}` checks it once and answers the client token. The token is the feed's own
/// (TelenokFeedTokens, keychain): a reader signed in to the feed calls without another sign-in, and a sign-in for a
/// call serves the feed as well. Both web view requests carry the server's URL, as TelenokFeedLink's: without it
/// Telegram answers BOT_INVALID / URL_INVALID (Q-332, build 100000 on 28.11).
public enum TelenokFeedSession {
    /// The feed bot's username: one bot for the whole app (TelenokFeedSettings.botUsername, default @telenokapp).
    static var botUsername: String {
        return TelenokFeedSettings.botUsername
    }

    private static func log(_ text: String) {
        Logger.shared.log("TelenokFeedSession", text)
    }

    /// One step of getting the grant: the value, or why not (for the call's log; never a token).
    private enum Step<T> {
        case ok(T)
        case failed(String)
    }

    /// The token for this call's relay WebSocket, or why there is none (no feed server, sign-in failed,
    /// relay not configured): the call then stays direct, and the reason goes to the call's log.
    public static func relayGrant(account: Account) -> Ludadet<TelenokCallRelayGrantResult, Vudakuf> {
        guard let server = TelenokFeedSettings.serverURL else {
            log("relay: no feed server")
            return .single(.unavailable(reason: "no feed server configured"))
        }
        let host = server.host ?? server.absoluteString
        return clientToken(account: account, server: server)
        |> mapToSignal { token -> Ludadet<TelenokCallRelayGrantResult, Vudakuf> in
            let firstToken: String
            switch token {
            case let .ok(value):
                firstToken = value
            case let .failed(reason):
                return .single(.unavailable(reason: "\(host): \(reason)"))
            }
            return requestGrant(server: server, token: firstToken)
            |> mapToSignal { result -> Ludadet<TelenokCallRelayGrantResult, Vudakuf> in
                switch result {
                case let .grant(grant):
                    return .single(.grant(grant))
                case .unauthorized:
                    // The server forgot us (secret rotated, token expired early): sign in once more.
                    log("relay token: HTTP 401, signing in again")
                    forget(account: account)
                    return clientToken(account: account, server: server)
                    |> mapToSignal { token -> Ludadet<TelenokCallRelayGrantResult, Vudakuf> in
                        let secondToken: String
                        switch token {
                        case let .ok(value):
                            secondToken = value
                        case let .failed(reason):
                            return .single(.unavailable(reason: "\(host): relay token HTTP 401, then \(reason)"))
                        }
                        return requestGrant(server: server, token: secondToken)
                        |> map { result -> TelenokCallRelayGrantResult in
                            switch result {
                            case let .grant(grant):
                                return .grant(grant)
                            case .unauthorized:
                                log("relay token: HTTP 401 after a fresh sign-in")
                                return .unavailable(reason: "\(host): relay token HTTP 401 twice")
                            case let .failed(reason):
                                return .unavailable(reason: "\(host): \(reason)")
                            }
                        }
                    }
                case let .failed(reason):
                    return .single(.unavailable(reason: "\(host): \(reason)"))
                }
            }
        }
    }

    private static func forget(account: Account) {
        TelenokFeedTokens.shared.set(nil, accountPeerId: account.peerId)
    }

    /// The feed server's client token for this account: cached, or a new sign-in.
    private static func clientToken(account: Account, server: URL) -> Ludadet<Step<String>, Vudakuf> {
        let accountPeerId = account.peerId
        if let cached = TelenokFeedTokens.shared.token(accountPeerId: accountPeerId), cached.expiresAt.timeIntervalSinceNow > 60.0 {
            return .single(.ok(cached.token))
        }
        return initData(account: account, server: server)
        |> mapToSignal { initData -> Ludadet<Step<String>, Vudakuf> in
            let value: String
            switch initData {
            case let .ok(data):
                value = data
            case let .failed(reason):
                return .single(.failed(reason))
            }
            return post(server: server, path: "v1/auth/telegram", token: nil, body: ["init_data": value])
            |> map { status, json -> Step<String> in
                guard status == 200, let token = json?["token"] as? String else {
                    let error = json?["error"] as? String ?? ""
                    log("sign-in: HTTP \(status) \(error)")
                    return .failed("sign-in HTTP \(status) \(error)".trimmingCharacters(in: .whitespaces))
                }
                let expiresAt = (json?["expires_at"] as? String).flatMap { ISO8601DateFormatter().date(from: $0) } ?? Date().addingTimeInterval(3600.0)
                TelenokFeedTokens.shared.set(TelenokFeedToken(token: token, expiresAt: expiresAt), accountPeerId: accountPeerId)
                return .ok(token)
            }
        }
    }

    /// Signed initData from the feed bot's menu button web view; the simple web view when the menu's answer is not signed.
    private static func initData(account: Account, server: URL) -> Ludadet<Step<String>, Vudakuf> {
        let engine = Tinufate(account: account)
        let username = botUsername
        // The menu button's URL is the server's `/` (TelenokFeedAPI.botUsername); Telegram signs only with a URL.
        let url = server.absoluteString
        return (engine.peers.resolvePeerByName(name: username, referrer: nil)
        |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
            guard case let .result(peer) = result else {
                return .complete()
            }
            return .single(peer)
        }
        |> take(1)
        |> mapToSignal { peer -> Ludadet<Step<String>, Vudakuf> in
            guard let peer, case .user = peer else {
                log("sign-in: @\(username) not found")
                return .single(.failed("sign-in: @\(username) not found"))
            }
            let menu: Ludadet<Step<String>, Vudakuf> = engine.messages.requestWebView(peerId: peer.id, botId: peer.id, url: url, payload: nil, themeParams: nil, fromMenu: true, replyToMessageId: nil, threadId: nil)
            |> map { result -> Step<String> in
                if let value = TelenokFeedAPI.initData(fromWebViewURL: result.url) {
                    return .ok(value)
                }
                log("sign-in: the menu web view URL has no signed init data")
                return .failed("sign-in: @\(username) menu web view not signed")
            }
            |> `catch` { _ -> Ludadet<Step<String>, Vudakuf> in
                log("sign-in: requestWebView failed")
                return .single(.failed("sign-in: @\(username) requestWebView failed"))
            }
            let simple: Ludadet<Step<String>, Vudakuf> = engine.messages.requestSimpleWebView(botId: peer.id, url: url, source: .generic, themeParams: nil)
            |> map { result -> Step<String> in
                if let value = TelenokFeedAPI.initData(fromWebViewURL: result.url) {
                    return .ok(value)
                }
                log("sign-in: the simple web view URL has no signed init data")
                return .failed("sign-in: @\(username) simple web view not signed")
            }
            |> `catch` { _ -> Ludadet<Step<String>, Vudakuf> in
                log("sign-in: requestSimpleWebView failed")
                return .single(.failed("sign-in: @\(username) requestSimpleWebView failed"))
            }
            return menu
            |> mapToSignal { data -> Ludadet<Step<String>, Vudakuf> in
                if case .ok = data {
                    return .single(data)
                }
                return simple
            }
        })
        // Resolving the bot can end without an answer: the call must still get one.
        |> then(.single(.failed("sign-in: @\(username)\(tlkLit("jk4bodzsuyjfundwzz2n3owd6q"))")))
        |> take(1)
    }

    private enum GrantResult {
        case grant(TelenokCallRelayGrant)
        case unauthorized
        case failed(String)
    }

    private static func requestGrant(server: URL, token: String) -> Ludadet<GrantResult, Vudakuf> {
        return post(server: server, path: "v1/calls/relay", token: token, body: [:])
        |> map { status, json -> GrantResult in
            if status == 401 {
                return .unauthorized
            }
            guard status == 200, let urlString = json?["url"] as? String, let url = URL(string: urlString), let relayToken = json?["token"] as? String else {
                let error = json?["error"] as? String ?? ""
                log("relay token: HTTP \(status) \(error)")
                return .failed(status == 0 ? "relay token: no answer (network)" : "relay token HTTP \(status) \(error)".trimmingCharacters(in: .whitespaces))
            }
            // `exp` (seconds since 1970, about 10 minutes): a relay reconnect after it needs a new grant.
            let expiresAt = (json?["exp"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue) }
            return .grant(TelenokCallRelayGrant(url: url, token: relayToken, expiresAt: expiresAt, turn: parseTurn(json?["turn"])))
        }
    }

    /// `turn: {host, port, username, password}` of the relay answer: our UDP TURN (OD-294); absent from a
    /// server that does not issue it.
    private static func parseTurn(_ value: Any?) -> TelenokCallRelayTurn? {
        guard let object = value as? [String: Any], let host = object["host"] as? String, !host.isEmpty, let port = (object["port"] as? NSNumber)?.int32Value, port > 0, port <= 65535, let username = object["username"] as? String, !username.isEmpty, let password = object["password"] as? String, !password.isEmpty else {
            return nil
        }
        return TelenokCallRelayTurn(host: host, port: port, username: username, password: password)
    }

    private static func post(server: URL, path: String, token: String?, body: [String: Any]) -> Ludadet<(Int, [String: Any]?), Vudakuf> {
        return Ludadet { subscriber in
            var request = URLRequest(url: server.appendingPathComponent(path))
            request.httpMethod = "POST"
            request.timeoutInterval = 10.0
            request.setValue(tlkLit("bowa4b33vmofu7llyuunrjo274"), forHTTPHeaderField: "Content-Type")
            request.setValue(tlkLit("bowa4b33vmofu7llyuunrjo274"), forHTTPHeaderField: "Accept")
            if let token {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
            let task = URLSession.shared.dataTask(with: request, completionHandler: { data, response, _ in
                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                subscriber.putNext((status, json))
                subscriber.putCompletion()
            })
            task.resume()
            return Zelemefa {
                task.cancel()
            }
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
