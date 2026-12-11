import XCTest
import Godaduta

/// Plan 1.1: the proxy list's check runs on mthell (RustProxyProbe) and shows one round trip of its key exchange.
final class RustProxyProbeMappingTests: XCTestCase {
    func testTheRoundTripIsOneThirdOfTheKeyExchange() {
        XCTAssertEqual(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: 0.3) ?? -1.0, 0.1, accuracy: 1e-9)
        XCTAssertEqual(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: 1.5) ?? -1.0, 0.5, accuracy: 1e-9)
    }

    func testAReachableProxyNeverReadsAsZero() {
        XCTAssertEqual(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: 0.0) ?? -1.0, 0.001, accuracy: 1e-12)
    }

    func testABrokenClockGivesNoTime() {
        XCTAssertNil(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: -0.1))
        XCTAssertNil(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: .nan))
        XCTAssertNil(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: .infinity))
    }
}
