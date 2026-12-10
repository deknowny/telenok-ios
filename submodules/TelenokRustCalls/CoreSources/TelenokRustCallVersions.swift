import Foundation

/// The tgcalls versions of Telenok's own call engine (Rust, garvis mthell-calls; docs/calls-rust.md,
/// OD-350). Every one-to-one call runs on it: the app advertises only the versions it speaks, so
/// the server never picks another one.
public enum TelenokRustCallVersions {
    /// `mthell_call_versions()` ("7.0.0,8.0.0,9.0.0,12.0.0,13.0.0") as a list, in its order.
    public static func parseVersions(_ list: String) -> [String] {
        return list.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// What `OngoingCallContext.versions` reports: every version with video (H.264 through
    /// VideoToolbox, TelenokRustCallVideo; docs/calls-rust.md, step 3), in numeric order.
    public static func advertised(engineVersions: [String]) -> [(version: String, supportsVideo: Bool)] {
        return engineVersions.sorted(by: { $0.compare($1, options: .numeric) == .orderedAscending }).map { ($0, true) }
    }

    /// Whether this call goes to the engine: the server picked a version it speaks. A call that may
    /// not go peer to peer runs on it relay-only (TURN, the network's reflectors, the relay plan's own
    /// TURN; TelenokRustCallRelays).
    public static func shouldUse(version: String, engineVersions: [String]) -> Bool {
        return engineVersions.contains(version)
    }
}

/// The proxy the app's connection goes through, as far as calls care.
public enum TelenokRustCallProxyKind {
    case none
    case socks5
    case mtproto
    case web
}

/// What a proxy does to a call: tgcalls 2.x never sent call traffic through it (its `proxy` reached no
/// socket, webrtc's `set_proxy` was never called); a SOCKS5 proxy only made the call relay-only —
/// UDP host ports, STUN and reflexive candidates off, the same flags as `!enableP2P`
/// (`NativeNetworkingImpl.cpp`: `if (_proxy || !_enableP2P)`, submodules/TgVoipWebrtc/tgcalls @
/// telenok-main). MTProto and web proxies were never handed to calls (OngoingCallContext).
public enum TelenokRustCallProxyRule {
    public static func forcesRelayOnly(_ kind: TelenokRustCallProxyKind) -> Bool {
        switch kind {
        case .socks5:
            return true
        case .none, .mtproto, .web:
            return false
        }
    }

    /// `allowP2P` for the engine: the call's own (privacy, the relay plan) unless the proxy forces relays.
    public static func allowP2P(requested: Bool, proxy: TelenokRustCallProxyKind) -> Bool {
        return requested && !forcesRelayOnly(proxy)
    }
}
