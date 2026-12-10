import Foundation
import MTHellEngineFFI

/// The transport of the key and network sessions: TCP alone, not Auto.
///
/// mthell's Auto (TCP → Telegram Web's WebSocket → HTTP → HTTPS) moves a session on after 2.5 s of silence through
/// `switch_route`, which calls `retry_now` and so zeroes the session's `connect_failures`; the route planner (direct →
/// the signed config's public MTProxies → our TLS gateway) races only once `connect_failures > 0` (garvis
/// `crates/telegram/mthell-engine-ffi/src/session.rs`, `maybe_connect`, `switch_route`, `retry_now`). Where packets to
/// Telegram are dropped without an answer (Russia) a fresh install circled those four ways to Telegram's own addresses
/// for ever: no public proxy, no gateway token, `auth.sendCode` never answered. On TCP alone the first direct connect
/// ends in a failure (10 s connect timeout; 15 s when TCP is up and the key exchange gets no answer) and the next
/// connect is the planner's race. Back to Auto once the engine counts a silent Auto switch as a failure.
let rustEngineSessionTransport = UInt8(MTTransportTcp)

/// A `[ROUTE]` line on stderr: how sessions get to Telegram (the planner's races, the connectivity config, connections
/// that end before an answer). `fputs`, not `FileHandle.standardError.write`, which throws once the console is gone.
func rustRouteLog(_ text: String) {
    fputs("[ROUTE] \(text)\n", stderr)
}

/// Whether an engine log line is about routes (they come as `session N: …` or bare).
func rustRouteIsRouteLine(_ text: String) -> Bool {
    return text.contains("route race:") || text.contains("connectivity:") || text.contains(tlkLit("x3madkzpuk24epyx7lkmjvjeaebby")) || text.contains(": moving to ") || text.hasPrefix("router:")
}

/// The debug switch for checking the way around a block without a blocked network (DEBUG builds only):
/// `TELENOK_SIMULATE_BLOCK=1` in the app's environment (Xcode scheme, `devicectl device process launch
/// --environment-variables`), or the launch argument `-TELENOK_SIMULATE_BLOCK YES`.
///
/// - Telegram's addresses the app hands the engine go nowhere (IPv4 to TEST-NET-1, IPv6 to the discard prefix; the
///   ports stay): a direct connect times out as a silent drop does. The DC's addresses built into the engine
///   (`direct-built-in`, the planner's last wave) stay real: they go after the gateway.
/// - The public MTProxies of the kept connectivity config sit out the races: the engine leaves out a route that froze
///   on this network while another detour (the gateway) is there (`routes.rs` `candidates_for`), so the route memory
///   handed to it has them all frozen. That memory is never kept: a normal launch has the one from before.
///
/// `TELENOK_SIMULATE_BLOCK=rst` instead: the direct connects are refused at once (loopback, nothing listens), as on a
/// network that resets them; the planner's race then starts within a second or two instead of after the 10 s connect
/// timeout of a silent drop.
enum RustRouteDebug {
    private static let value: String? = {
        #if DEBUG
        if let value = ProcessInfo.processInfo.environment["TELENOK_SIMULATE_BLOCK"]?.lowercased(), !value.isEmpty {
            return value
        }
        return UserDefaults.standard.string(forKey: "TELENOK_SIMULATE_BLOCK")?.lowercased()
        #else
        return nil
        #endif
    }()

    static let simulatesBlock: Bool = {
        guard let value = RustRouteDebug.value else {
            return false
        }
        return value == "1" || value == "yes" || value == "true" || value == "rst"
    }()

    private static let refusesDirect: Bool = RustRouteDebug.value == "rst"

    /// Where a blocked network lets a connect to `host` go: nowhere (a silent drop), or to a refusal (`rst`).
    static func blockedHost(_ host: String) -> String {
        let ipv6 = host.contains(":")
        if RustRouteDebug.refusesDirect {
            return ipv6 ? "::1" : "127.0.0.1"
        }
        return ipv6 ? "100::1" : "192.0.2.1"
    }

    /// Route memory with every public MTProxy route of `config` (a signed envelope as kept) frozen on `network` (the
    /// engine's hex of the host's network key) at `now`, and how many routes that is. Route ids as the planner spells
    /// them: the config's id, `<id>/<hello>` for a FakeTLS one (`ios26`, `apple`; `mthell` is not sent by the engine,
    /// it costs nothing). The engine checks nothing of the config here: it uses its own verified copy.
    static func frozenPublicMemory(config: Data, network: String, now: Int64) -> (memory: Data, routes: Int)? {
        guard let envelope = (try? JSONSerialization.jsonObject(with: config, options: [])) as? [String: Any], let payload = envelope["payload"] as? String else {
            return nil
        }
        guard let object = (try? JSONSerialization.jsonObject(with: Data(payload.utf8), options: [])) as? [String: Any], let routes = object["routes"] as? [Any] else {
            return nil
        }
        var frozen: [String: Int64] = [:]
        var count = 0
        for case let route as [String: Any] in routes {
            guard (route["kind"] as? String) == "mtproxy", let id = route["id"] as? String, !id.isEmpty else {
                continue
            }
            count += 1
            for suffix in ["", "/ios26", "/apple", "/mthell"] {
                frozen[id + suffix] = now
            }
        }
        let networkMemory: [String: Any] = [
            "won_at": Int64(0),
            "failed_at": [String: Int64](),
            "seen_at": now,
            "frozen_at": frozen
        ]
        let memory: [String: Any] = ["networks": [network: networkMemory]]
        guard let data = try? JSONSerialization.data(withJSONObject: memory, options: []) else {
            return nil
        }
        return (data, count)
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
