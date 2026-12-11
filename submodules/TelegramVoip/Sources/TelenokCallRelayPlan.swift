import Foundation
import Network
import TlkReactive
import TlkKernel
import TelenokRustCallsCore
import TelenokCallRelay

/// The token for a call's relay WebSocket: set by the app (TelenokFeed's session with the feed server,
/// `POST /v1/calls/relay`). nil, or a provider answering `.unavailable`: no relay — Auto goes direct, Always does
/// not start the call — and the call's log says why.
public var telenokCallRelayGrantProvider: ((Account) -> Ludadet<TelenokCallRelayGrantResult, Vudakuf>)?

/// «Всегда»: the relay token is taken before the call is dialled (outgoing, before `phone.requestCall`) or accepted
/// (incoming, before `phone.acceptCall`), so a call without a relay never rings the other side. The token is kept for
/// the call's plan (TelenokCallRelayPlan.prepare takes it instead of asking again).
public enum TelenokCallRelayPreflight {
    private static let lock = NSLock()
    private static var grants: [Int64: (grant: TelenokCallRelayGrant, takenAt: Date)] = [:]

    /// Does the current setting want the token before dialling this account's call?
    public static func isRequired(account: Account) -> Bool {
        if TelenokCallRelayPlan.isReviewServer(account: account) {
            return false
        }
        return TelenokCallRelayDecision.needsTokenBeforeDialing(mode: TelenokCallRelaySettings.mode)
    }

    /// Emits once: may the call be dialled now. Always takes the token (≤ TelenokCallRelayPlan.grantTimeout) and keeps it.
    public static func acquire(account: Account) -> Ludadet<Bool, Vudakuf> {
        let mode = TelenokCallRelaySettings.mode
        if !isRequired(account: account) {
            return .single(true)
        }
        return TelenokCallRelayPlan.requestGrant(account: account)
        |> map { source, result -> Bool in
            switch result {
            case let .grant(grant):
                store(grant, account: account)
                TelenokCallRelayPlan.log("preflight: mode=\(mode.rawValue) token=present(from \(source)) dial=yes")
                return TelenokCallRelayDecision.mayStartCall(mode: mode, hasToken: true)
            case let .unavailable(reason):
                TelenokCallRelayPlan.log("preflight: mode=\(mode.rawValue) token=missing(from \(source): \(reason)) dial=no")
                return TelenokCallRelayDecision.mayStartCall(mode: mode, hasToken: false)
            }
        }
    }

    private static func store(_ grant: TelenokCallRelayGrant, account: Account) {
        lock.lock()
        grants[account.peerId.toInt64()] = (grant, Date())
        lock.unlock()
    }

    /// The token taken before dialling, once, while fresh.
    static func take(account: Account) -> TelenokCallRelayGrant? {
        lock.lock()
        defer { lock.unlock() }
        let key = account.peerId.toInt64()
        guard let entry = grants[key] else {
            return nil
        }
        grants[key] = nil
        let now = Date()
        return TelenokCallRelayDecision.preflightGrantIsFresh(takenAt: entry.takenAt, now: now) && entry.grant.opens(at: now) ? entry.grant : nil
    }
}

/// What OngoingCallContextImpl does with one call.
enum TelenokCallRelayPrepared {
    case direct
    case relay(TelenokCallRelayPlan)
    /// Mode Always without a way through the relay: the call fails, it never goes direct.
    case blocked(reason: String)
}

/// One call's relay decision (docs/calls-relay.md; rules in TelenokCallRelayDecision):
/// - stage A: each IPv4 UDP TURN entry gets a twin at 127.0.0.1:<local port> of the relay endpoint, with
///   Telegram's username and password unchanged;
/// - stage B: each IPv4 UDP reflector gets a twin at 127.0.0.1:<local port> with the same id and peer
///   tag, and `publicPort` = the reflector's own port, which tgcalls' ReflectorPort puts in candidates and
///   matches the peer's candidates against (the peer names the reflector by id and port, never by our
///   stand-in);
/// - our UDP TURN (OD-294): in Auto, when nothing of Telegram's answers over UDP, but our TURN on node2
///   does and the call has Telegram TURN servers for the peer to meet it on, the call takes it instead of
///   the TLS relay.
/// Auto keeps Telegram's own entries next to the twins (ICE keeps what connects). Always gives the engine
/// the twins only with P2P off, and with no relay at all the call does not start.
final class TelenokCallRelayPlan {
    static let grantTimeout: Double = 6.0
    static let probeTimeout: Double = 1.2
    static let ownTurnProbeTimeout: Double = 1.0

    /// nil when the call takes our UDP TURN instead of the TLS relay.
    let tunnel: TelenokCallRelayTunnel?
    /// Our UDP TURN, added in front of the call's servers.
    let ownTurn: TelenokCallRelayTurn?
    /// Mode Always: the relay instead of Telegram's servers, not next to them.
    let replacesDirect: Bool

    private init(tunnel: TelenokCallRelayTunnel?, ownTurn: TelenokCallRelayTurn?, replacesDirect: Bool) {
        self.tunnel = tunnel
        self.ownTurn = ownTurn
        self.replacesDirect = replacesDirect
    }

    static func log(_ text: String) {
        Logger.shared.log("TelenokCallRelay", text)
    }

    /// The App Store review account (OD-363) lives on our review server, not on Telegram: its calls already go only to
    /// our TURN (node2), and the relay token needs a sign-in through Telegram's feed bot, which that server does not
    /// have. Its calls take the server's own path in every relay mode (with «Всегда» they would never be dialled).
    static func isReviewServer(account: Account) -> Bool {
        return telenokReviewServerIsOn(accountId: account.id)
    }

    /// The call's path, one line: what the setting asked for, the token (never its value), and what was
    /// chosen and why. `path` is direct, own-turn, relay, relay-fallback-direct or blocked.
    private static func logDecision(mode: TelenokCallRelayMode, token: String, path: String, reason: String, servers: String) {
        log("call path: mode=\(mode.rawValue) token=\(token) path=\(path) reason=\(reason) servers=[\(servers)]")
    }

    private static func pathName(_ outcome: TelenokCallRelayOutcome) -> String {
        switch outcome {
        case .relay:
            return "relay"
        case .blocked:
            return "blocked"
        case .direct:
            return "relay-fallback-direct"
        }
    }

    /// "ip:port" of the call's TURN servers the relay can carry: IPv4 (the relay's egress), UDP.
    static func turnDestinations(_ connections: Takilufuz) -> [String] {
        var result: [String] = []
        for connection in [connections.primary] + connections.alternatives {
            guard case let .webRtcReflector(reflector) = connection, reflector.hasTurn, !reflector.username.isEmpty, reflector.port > 0, reflector.port <= 65535, IPv4Address(reflector.ip) != nil else {
                continue
            }
            let destination = "\(reflector.ip):\(reflector.port)"
            if !result.contains(destination) {
                result.append(destination)
            }
        }
        return result
    }

    /// The call's UDP reflectors the relay can carry (IPv4), with their peer tags (for Auto's probe).
    static func udpReflectors(_ connections: Takilufuz) -> [TelenokCallRelayReflector] {
        var result: [TelenokCallRelayReflector] = []
        for connection in [connections.primary] + connections.alternatives {
            guard case let .reflector(reflector) = connection, !reflector.isTcp, reflector.port > 0, reflector.port <= 65535, IPv4Address(reflector.ip) != nil else {
                continue
            }
            let destination = "\(reflector.ip):\(reflector.port)"
            if !result.contains(where: { $0.destination == destination }) {
                result.append(TelenokCallRelayReflector(destination: destination, peerTag: reflector.peerTag))
            }
        }
        return result
    }

    /// What Telegram gave for this call, counted (no addresses or credentials).
    static func describeServers(_ connections: Takilufuz) -> String {
        var reflectorsUdp = 0
        var reflectorsTcp = 0
        var turn4 = 0
        var turn6Only = 0
        var stunOnly = 0
        for connection in [connections.primary] + connections.alternatives {
            switch connection {
            case let .reflector(reflector):
                if reflector.isTcp {
                    reflectorsTcp += 1
                } else {
                    reflectorsUdp += 1
                }
            case let .webRtcReflector(reflector):
                if reflector.hasTurn {
                    if IPv4Address(reflector.ip) != nil {
                        turn4 += 1
                    } else {
                        turn6Only += 1
                    }
                } else if reflector.hasStun {
                    stunOnly += 1
                }
            }
        }
        return "reflectors udp \(reflectorsUdp) tcp \(reflectorsTcp), turn ipv4 \(turn4) ipv6-only \(turn6Only), stun-only \(stunOnly)"
    }

    /// The relay token and where it came from; emits exactly once within `grantTimeout`.
    static func requestGrant(account: Account) -> Ludadet<(String, TelenokCallRelayGrantResult), Vudakuf> {
        if let overrideGrant = TelenokCallRelaySettings.overrideGrant {
            return .single((tlkLit("a26qwblrubie6ztd3zvnpogb4i"), .grant(overrideGrant)))
        }
        guard let provider = telenokCallRelayGrantProvider else {
            return .single(("none", .unavailable(reason: "no token provider installed")))
        }
        return ((provider(account)
        |> then(.single(.unavailable(reason: "the token request ended without an answer"))))
        |> take(1)
        |> timeout(grantTimeout, queue: Tafomefe.concurrentDefaultQueue(), alternate: .single(.unavailable(reason: "no answer in \(Int(grantTimeout)) s"))))
        |> map { result -> (String, TelenokCallRelayGrantResult) in
            return ("feed-server", result)
        }
    }

    /// Mode Auto: does anything of Telegram's answer over UDP? STUN to the TURN servers and the
    /// reflectors' own ping, at the same time.
    private static func probeTelegram(turn: [String], reflectors: [TelenokCallRelayReflector]) -> Ludadet<String?, Vudakuf> {
        return Ludadet { subscriber in
            let answers = ProbeAnswers()
            let group = DispatchGroup()
            if !turn.isEmpty {
                group.enter()
                DispatchQueue.global(qos: .userInitiated).async {
                    if telenokCallRelayProbe(destinations: turn, timeout: probeTimeout) {
                        answers.add("STUN to the network's TURN servers")
                    }
                    group.leave()
                }
            }
            if !reflectors.isEmpty {
                group.enter()
                DispatchQueue.global(qos: .userInitiated).async {
                    if telenokCallRelayReflectorProbe(reflectors: reflectors, timeout: probeTimeout) {
                        answers.add("ping to the network's reflectors")
                    }
                    group.leave()
                }
            }
            group.notify(queue: DispatchQueue.global(qos: .userInitiated)) {
                subscriber.putNext(answers.first)
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
    }

    private static func probeOwnTurn(_ turn: TelenokCallRelayTurn) -> Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            DispatchQueue.global(qos: .userInitiated).async {
                subscriber.putNext(telenokCallRelayProbe(destinations: [turn.destination], timeout: ownTurnProbeTimeout))
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
    }

    /// Emits exactly once. Every outcome writes one «call path» line.
    static func prepare(account: Account, connections: Takilufuz) -> Ludadet<TelenokCallRelayPrepared, Vudakuf> {
        let mode = TelenokCallRelaySettings.mode
        let turn = turnDestinations(connections)
        let reflectors = udpReflectors(connections)
        let destinations = turn + reflectors.map(\.destination).filter { !turn.contains($0) }
        let servers = describeServers(connections)
        if isReviewServer(account: account) {
            logDecision(mode: mode, token: "not-requested", path: "direct", reason: "review server: its calls go only to our own TURN", servers: servers)
            return .single(.direct)
        }
        if mode == .never {
            logDecision(mode: mode, token: "not-requested", path: "direct", reason: "setting Never", servers: servers)
            return .single(.direct)
        }
        if destinations.isEmpty {
            // Neither IPv4 UDP TURN nor IPv4 UDP reflectors: nothing the relay can carry.
            let reason = "no IPv4 UDP TURN servers or reflectors from the network to relay"
            let outcome = TelenokCallRelayDecision.outcome(mode: mode, turnDestinations: 0, udpReachable: nil, hasToken: false, tunnelStarted: false)
            logDecision(mode: mode, token: "not-requested", path: pathName(outcome), reason: reason, servers: servers)
            return .single(outcome == .blocked ? .blocked(reason: reason) : .direct)
        }

        // Relay-first (1.0): neither Auto nor Always asks whether UDP to Telegram gets through. In Russia the probe
        // (STUN to Telegram's TURN, reflector ping) answers while the call's media is cut, so Auto went direct and
        // calls hung on «Connecting» without the relay ever being asked (08.12, the owner's father).
        let probe: Ludadet<String?, Vudakuf> = .single(nil)

        return probe
        |> mapToSignal { answered -> Ludadet<TelenokCallRelayPrepared, Vudakuf> in
            if let answered {
                logDecision(mode: mode, token: "not-requested", path: "direct", reason: "auto: \(answered) answered within \(probeTimeout) s", servers: servers)
                return .single(.direct)
            }
            let grant: Ludadet<(String, TelenokCallRelayGrantResult), Vudakuf>
            if let preflight = TelenokCallRelayPreflight.take(account: account) {
                grant = .single(("preflight", .grant(preflight)))
            } else {
                grant = requestGrant(account: account)
            }
            return grant
            |> mapToSignal { source, grant -> Ludadet<TelenokCallRelayPrepared, Vudakuf> in
                // Not asked (relay-first).
                let udpReachable: Bool? = nil
                switch grant {
                case let .unavailable(reason):
                    let outcome = TelenokCallRelayDecision.outcome(mode: mode, turnDestinations: destinations.count, udpReachable: udpReachable, hasToken: false, tunnelStarted: false)
                    logDecision(mode: mode, token: "missing(from \(source): \(reason))", path: pathName(outcome), reason: "no relay token", servers: servers)
                    return .single(outcome == .blocked ? .blocked(reason: "no relay token: \(reason)") : .direct)
                case let .grant(grant):
                    // The TLS relay — the path proven through Russian networks. Our UDP TURN (OD-294) is not
                    // tried in 1.0: a UDP STUN answer there says as little about the media as Telegram's did.
                    return .single(makeRelay(account: account, mode: mode, grant: grant, source: source, destinations: destinations, turnCount: turn.count, udpReachable: udpReachable, servers: servers))
                }
            }
        }
    }

    private static func makeRelay(account: Account, mode: TelenokCallRelayMode, grant: TelenokCallRelayGrant, source: String, destinations: [String], turnCount: Int, udpReachable: Bool?, servers: String) -> TelenokCallRelayPrepared {
        let tunnel = TelenokCallRelayTunnel(destinations: destinations, log: { log($0) })
        let outcome = TelenokCallRelayDecision.outcome(mode: mode, turnDestinations: destinations.count, udpReachable: udpReachable, hasToken: true, tunnelStarted: tunnel != nil && !(tunnel?.localPorts.isEmpty ?? true))
        guard let tunnel, case let .relay(replacesDirect) = outcome else {
            tunnel?.stop()
            logDecision(mode: mode, token: "present(from \(source))", path: pathName(outcome), reason: "the local relay endpoint did not start", servers: servers)
            return outcome == .blocked ? .blocked(reason: "the local relay endpoint did not start") : .direct
        }
        // A reconnect after the token's `exp` (or a 401) asks for a new one (not for launch-argument grants).
        let regrant: ((@escaping (TelenokCallRelayGrant?) -> Void) -> Void)?
        if TelenokCallRelaySettings.overrideGrant == nil, telenokCallRelayGrantProvider != nil {
            regrant = { completion in
                let _ = requestGrant(account: account).startStandalone(next: { _, result in
                    switch result {
                    case let .grant(grant):
                        completion(grant)
                    case let .unavailable(reason):
                        log("relay: reconnect token missing (\(reason))")
                        completion(nil)
                    }
                })
            }
        } else {
            regrant = nil
        }
        tunnel.connect(grant: grant, regrant: regrant)
        let how = replacesDirect ? "\(mode.rawValue): relay-first, relay twins only, P2P off" : "\(mode.rawValue): relay next to direct"
        logDecision(mode: mode, token: "present(from \(source))", path: "relay", reason: "\(how), \(tunnel.localPorts.count)/\(destinations.count) server(s) (TURN \(turnCount), reflectors \(destinations.count - turnCount)) through \(grant.url.host ?? "relay")", servers: servers)
        return .relay(TelenokCallRelayPlan(tunnel: tunnel, ownTurn: nil, replacesDirect: replacesDirect))
    }

    /// The engine's server list for one connection's entries (TelenokCallRelayDecision.servers).
    func apply(_ entries: [TelenokRustCallServer]) -> [TelenokRustCallServer] {
        guard let tunnel = self.tunnel else {
            return entries
        }
        let servers = entries.map { entry in
            TelenokCallServer(reflectorId: entry.reflectorId, hasStun: entry.hasStun, hasTurn: entry.hasTurn, hasTcp: entry.hasTcp, ip: entry.ip, port: entry.port, username: entry.username, password: entry.password)
        }
        return TelenokCallRelayDecision.servers(servers, localPorts: tunnel.localPorts, replacesDirect: self.replacesDirect).map { server in
            return TelenokRustCallServer(reflectorId: server.reflectorId, hasStun: server.hasStun, hasTurn: server.hasTurn, hasTcp: server.hasTcp, ip: server.ip, port: server.port, username: server.username, password: server.password, publicPort: server.publicPort ?? 0)
        }
    }

    /// Entries to put in front of the call's servers (after `apply`): our UDP TURN, when the call takes it.
    var leadingEntries: [TelenokRustCallServer] {
        guard let ownTurn = self.ownTurn else {
            return []
        }
        return [TelenokRustCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: false, ip: ownTurn.host, port: ownTurn.port, username: ownTurn.username, password: ownTurn.password)]
    }

    /// What the engine was given: one line for the call's log.
    func logApplied(_ entries: [TelenokRustCallServer], allowP2P: Bool) {
        let loopback = TelenokCallRelayDecision.loopback
        let reflectorTwins = entries.filter { $0.ip == loopback && $0.username == "reflector" }.count
        let turnTwins = entries.filter { $0.ip == loopback && $0.username != "reflector" }.count
        let ownTurn = self.ownTurn.flatMap { turn in entries.filter { $0.ip == turn.host && $0.port == turn.port }.count } ?? 0
        let reflectors = entries.filter { $0.ip != loopback && $0.username == "reflector" }.count
        let others = entries.count - reflectorTwins - turnTwins - ownTurn - reflectors
        TelenokCallRelayPlan.log("engine servers: relay twins turn \(turnTwins) reflector \(reflectorTwins), our turn \(ownTurn), reflectors \(reflectors), other \(others), P2P \(allowP2P ? "on" : "off")")
    }

    func stop() {
        self.tunnel?.stop()
    }
}

/// The probes' answers, from two threads.
private final class ProbeAnswers {
    private let lock = NSLock()
    private var answers: [String] = []

    func add(_ answer: String) {
        self.lock.lock()
        self.answers.append(answer)
        self.lock.unlock()
    }

    var first: String? {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.answers.first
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
