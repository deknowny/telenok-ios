import Foundation
import Security

/// Whether the engine's TLS stream may open: the system's check of the server's chain for `serverName`
/// (the SNI the stream sent), with nothing accepted past it. Every name the engine dials over TLS has a
/// public certificate: `*.web.telegram.org`, the feed server `api.telenok.me` (dialed by IP with this
/// name) and the gateway's name from the signed connectivity config (Let's Encrypt behind Caddy,
/// telenok/docs/tls-gateway.md), so no route needs a pinned key instead. A WEB proxy's carrier is not
/// TLS here (the engine's own FakeTLS) and never reaches this check.
///
/// Evaluation can block (trustd, revocation), so callers run it off their I/O queue.
@available(macOS 10.14, iOS 12.0, *)
public func rustStreamTrustAccepts(_ trust: SecTrust, serverName: String) -> Bool {
    guard !serverName.isEmpty else {
        return false
    }
    let policy = SecPolicyCreateSSL(true, serverName as CFString)
    guard SecTrustSetPolicies(trust, policy) == errSecSuccess else {
        return false
    }
    return SecTrustEvaluateWithError(trust, nil)
}
