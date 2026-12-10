import Foundation

/// Muravimuz trips in the key exchange a proxy check makes (`req_pq_multi`, `req_DH_params`,
/// `set_client_DH_params`); the connection's own setup through the proxy comes on top.
public let rustEngineProxyProbeKeyExchangeRoundTrips: Double = 3.0

/// The round trip the proxy list shows for a proxy, from the time its key exchange took: one exchange's
/// share, as MtProtoKit's `MTProxyConnectivity` timed one `req_pq_multi`. Never below a millisecond, so a
/// reachable proxy never reads as 0 ms; nil for a time that is not a time.
public func rustEngineProxyProbeRoundTrip(keyExchangeSeconds: Double) -> Double? {
    guard keyExchangeSeconds.isFinite, keyExchangeSeconds >= 0.0 else {
        return nil
    }
    return max(0.001, keyExchangeSeconds / rustEngineProxyProbeKeyExchangeRoundTrips)
}
