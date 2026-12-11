import Foundation

/// «Звонки через ретранслятор» (Q-332, OD-271): Privacy and Security ▸ Calls.
public enum TelenokCallRelayMode: String, CaseIterable {
    /// Relay-first (the default, 1.0): through the relay whenever it is available, Telegram's servers directly
    /// only when it is not (no token, nothing to relay, the local endpoint did not start). Until 08.12 Auto went
    /// direct when a UDP probe of Telegram's TURN/reflectors answered — in Russia those probes get through while
    /// the call's media is cut, so calls hung on «Connecting» with the relay never asked (edge saw nothing).
    case auto
    /// Every call's media through the relay (TURN and UDP reflectors; nothing direct).
    case always
    /// Telegram's servers directly, as official clients do.
    case never
}

/// Where the call's WebSocket goes and its bearer token (`POST /v1/calls/relay` of the feed server), and
/// our UDP TURN when the server issues it (nil from a server without it).
public struct TelenokCallRelayGrant: Equatable {
    public let url: URL
    public let token: String
    /// The token's `exp`: the relay opens no session after it (a session already open goes on). nil: unknown.
    public let expiresAt: Date?
    public let turn: TelenokCallRelayTurn?

    public init(url: URL, token: String, expiresAt: Date? = nil, turn: TelenokCallRelayTurn? = nil) {
        self.url = url
        self.token = token
        self.expiresAt = expiresAt
        self.turn = turn
    }

    /// Whether a new WebSocket may still open with it: unknown, or more than `margin` seconds before `exp`.
    public func opens(at now: Date, margin: TimeInterval = 15.0) -> Bool {
        guard let expiresAt = self.expiresAt else {
            return true
        }
        return expiresAt.timeIntervalSince(now) > margin
    }
}

/// The answer of the token provider for one call: the grant, or why there is none. `reason` never carries
/// a token, only what a call log may show (HTTP status, the server's error code, which step failed).
public enum TelenokCallRelayGrantResult {
    case grant(TelenokCallRelayGrant)
    case unavailable(reason: String)
}

/// What a call does with the relay (docs/calls-relay.md): the pure part of TelenokCallRelayPlan, so the rules are
/// tested on the host without the engine.
public enum TelenokCallRelayOutcome: Equatable {
    /// Telegram's servers directly: mode Never, or Auto when UDP gets through or the relay is not available.
    case direct
    /// Through the relay; `replacesDirect` (mode Always): only the relay's twins, P2P off.
    case relay(replacesDirect: Bool)
    /// Mode Always and the relay is not available: the call must not start (the person sees the call fail),
    /// it never falls back to direct.
    case blocked
}

/// One server entry of the engine (OngoingCallConnectionDescriptionWebrtc's fields, without the engine).
public struct TelenokCallServer: Equatable {
    public var reflectorId: UInt8
    public var hasStun: Bool
    public var hasTurn: Bool
    public var hasTcp: Bool
    public var ip: String
    public var port: Int32
    public var username: String
    public var password: String
    /// A reflector twin's real port (stage B): tgcalls' ReflectorPort puts it in candidates and matches the
    /// peer's candidates against it, since the peer names the reflector by id and port, never by our stand-in.
    public var publicPort: Int32?

    public init(reflectorId: UInt8, hasStun: Bool, hasTurn: Bool, hasTcp: Bool, ip: String, port: Int32, username: String, password: String, publicPort: Int32? = nil) {
        self.reflectorId = reflectorId
        self.hasStun = hasStun
        self.hasTurn = hasTurn
        self.hasTcp = hasTcp
        self.ip = ip
        self.port = port
        self.username = username
        self.password = password
        self.publicPort = publicPort
    }

    public var isReflector: Bool {
        return self.username == "reflector"
    }

    /// The local endpoint's twin (127.0.0.1) of a Telegram TURN server or UDP reflector.
    public var isRelayTwin: Bool {
        return self.ip == TelenokCallRelayDecision.loopback
    }
}

public enum TelenokCallRelayDecision {
    public static let loopback = "127.0.0.1"

    /// The rules, in order: Never → direct. No relay possible (no IPv4 UDP TURN server or reflector, no token, the local
    /// endpoint did not start) → Always: blocked, Auto: direct. Else the relay, its twins only with P2P off — in Auto
    /// too (relay-first): a probe that reaches Telegram over UDP does not mean the call's media will. `turnDestinations`
    /// counts every destination the relay can carry, reflectors included. `udpReachable` is no longer decisive (kept
    /// for the call log and older callers).
    public static func outcome(mode: TelenokCallRelayMode, turnDestinations: Int, udpReachable: Bool?, hasToken: Bool, tunnelStarted: Bool) -> TelenokCallRelayOutcome {
        switch mode {
        case .never:
            return .direct
        case .auto:
            if turnDestinations == 0 || !hasToken || !tunnelStarted {
                return .direct
            }
            return .relay(replacesDirect: true)
        case .always:
            if turnDestinations == 0 || !hasToken || !tunnelStarted {
                return .blocked
            }
            return .relay(replacesDirect: true)
        }
    }

    /// The engine's server list. Auto: each UDP TURN server or reflector with a local port keeps its original and gets
    /// a twin right after it (a reflector's twin keeps the reflector's id and peer tag, and its real port as
    /// `publicPort`). Always: the twins alone — no direct reflector, STUN or TCP entry is left to carry media past the
    /// relay.
    public static func servers(_ entries: [TelenokCallServer], localPorts: [String: UInt16], replacesDirect: Bool) -> [TelenokCallServer] {
        var result: [TelenokCallServer] = []
        for entry in entries {
            let port = (entry.hasTurn && !entry.hasTcp) ? localPorts["\(entry.ip):\(entry.port)"] : nil
            if !replacesDirect {
                result.append(entry)
            }
            if let port {
                result.append(TelenokCallServer(reflectorId: entry.reflectorId, hasStun: false, hasTurn: true, hasTcp: false, ip: loopback, port: Int32(port), username: entry.username, password: entry.password, publicPort: entry.isReflector ? entry.port : nil))
            }
        }
        return result
    }

    /// Before dialling (outgoing: before `phone.requestCall`; incoming: before `phone.acceptCall`): Always needs the
    /// relay token first.
    public static func needsTokenBeforeDialing(mode: TelenokCallRelayMode) -> Bool {
        return mode == .always
    }

    /// May the call be dialled (or accepted) now? Always without a relay token: no — the person gets «Не удалось
    /// подключиться через ретранслятор» with «Повторить» instead of a call that goes direct or dies after the answer.
    public static func mayStartCall(mode: TelenokCallRelayMode, hasToken: Bool) -> Bool {
        if needsTokenBeforeDialing(mode: mode) {
            return hasToken
        }
        return true
    }

    /// A token taken before dialling serves the call's plan while it is this fresh (the relay's tokens live 600 s;
    /// a call waits for the answer up to ~90 s).
    public static let preflightGrantLifetime: TimeInterval = 300.0

    public static func preflightGrantIsFresh(takenAt: Date, now: Date) -> Bool {
        let age = now.timeIntervalSince(takenAt)
        return age >= 0.0 && age < preflightGrantLifetime
    }

    /// P2P: off for Always (direct peer-to-peer candidates would bypass the relay), as asked otherwise.
    public static func allowP2P(requested: Bool, outcome: TelenokCallRelayOutcome) -> Bool {
        if case .relay(replacesDirect: true) = outcome {
            return false
        }
        return requested
    }
}
