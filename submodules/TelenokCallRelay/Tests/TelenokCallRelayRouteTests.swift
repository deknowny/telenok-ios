import XCTest
@testable import TelenokCallRelay

/// The call's path by «Звонки через ретранслятор» (Q-332): which mode asks what, and what the engine is given.
/// Brought from claude-telenok-qa-100032 (85d4c8edd5) onto TelenokCallRelayDecision; where that branch let «Всегда»
/// fall back to direct, these say blocked (strict «Всегда», owner 13981).
final class TelenokCallRelayRouteTests: XCTestCase {
    private func turn(_ ip: String, _ port: Int32, tcp: Bool = false) -> TelenokCallServer {
        return TelenokCallServer(reflectorId: 0, hasStun: true, hasTurn: true, hasTcp: tcp, ip: ip, port: port, username: "u", password: "p")
    }

    private func reflector(_ ip: String, _ port: Int32, tcp: Bool = false) -> TelenokCallServer {
        return TelenokCallServer(reflectorId: 1, hasStun: false, hasTurn: true, hasTcp: tcp, ip: ip, port: port, username: "reflector", password: "00ff")
    }

    func testNeverIsDirectAndNoTurnDoesNotRelay() {
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .never, turnDestinations: 3, udpReachable: nil, hasToken: true, tunnelStarted: true), .direct)
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 0, udpReachable: nil, hasToken: true, tunnelStarted: true), .blocked, "Always without TURN servers cannot relay, and does not go direct")
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 0, udpReachable: nil, hasToken: true, tunnelStarted: true), .direct)
    }

    func testAutoIsRelayFirstAndAlwaysDoesNotAsk() {
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 2, udpReachable: true, hasToken: true, tunnelStarted: true), .relay(replacesDirect: true), "a UDP probe that answers does not keep Auto off the relay (Russia: probes pass, media is cut)")
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 2, udpReachable: false, hasToken: true, tunnelStarted: true), .relay(replacesDirect: true))
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 1, udpReachable: true, hasToken: true, tunnelStarted: true), .relay(replacesDirect: true), "UDP getting through does not matter to Always")
    }

    func testAutoKeepsTheOriginalsNextToTheTwins() {
        let entries = [turn("149.154.1.1", 3478), reflector("149.154.1.2", 596), turn("149.154.1.3", 443, tcp: true)]
        let result = TelenokCallRelayDecision.servers(entries, localPorts: ["149.154.1.1:3478": 50001], replacesDirect: false)
        XCTAssertEqual(result.count, 4)
        XCTAssertEqual(result[0], entries[0])
        XCTAssertEqual(result[1], TelenokCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: false, ip: "127.0.0.1", port: 50001, username: "u", password: "p"), "the twin keeps Telegram's credentials")
        XCTAssertEqual(result[2], entries[1], "Auto keeps the reflector")
        XCTAssertEqual(result[3], entries[2], "TCP TURN is not relayed")
    }

    func testAlwaysLeavesNoPathPastTheRelay() {
        let entries = [turn("149.154.1.1", 3478), reflector("149.154.1.2", 596), turn("149.154.1.3", 443, tcp: true)]
        let result = TelenokCallRelayDecision.servers(entries, localPorts: ["149.154.1.1:3478": 50001], replacesDirect: true)
        XCTAssertFalse(result.contains(entries[0]), "the direct TURN server goes")
        XCTAssertFalse(result.contains(entries[1]), "the UDP reflector goes")
        XCTAssertFalse(result.contains(entries[2]), "TCP TURN to Telegram would bypass the relay too")
        XCTAssertEqual(result.count, 1)
        XCTAssertTrue(result.allSatisfy { $0.isRelayTwin })
    }

    /// Stage B: a UDP reflector with a local port gets a twin with its id, peer tag and real port (`publicPort`);
    /// Always keeps the twin alone, a TCP reflector never gets one.
    func testAReflectorTwinKeepsItsRealPort() {
        let entries = [reflector("149.154.1.2", 596), reflector("149.154.1.4", 443, tcp: true)]
        let twin = TelenokCallServer(reflectorId: 1, hasStun: false, hasTurn: true, hasTcp: false, ip: "127.0.0.1", port: 50002, username: "reflector", password: "00ff", publicPort: 596)
        let auto = TelenokCallRelayDecision.servers(entries, localPorts: ["149.154.1.2:596": 50002], replacesDirect: false)
        XCTAssertEqual(auto, [entries[0], twin, entries[1]])
        let always = TelenokCallRelayDecision.servers(entries, localPorts: ["149.154.1.2:596": 50002], replacesDirect: true)
        XCTAssertEqual(always, [twin])
    }

    func testAGrantCarriesOurTurn() {
        let url = URL(string: "wss://call.telenok.me/v1/calls/ws")!
        let turn = TelenokCallRelayTurn(host: "203.0.113.5", port: 3478, username: "u", password: "p")
        XCTAssertEqual(TelenokCallRelayGrant(url: url, token: "t1.x.y", expiresAt: nil, turn: turn).turn?.destination, "203.0.113.5:3478")
        XCTAssertNil(TelenokCallRelayGrant(url: url, token: "t1.x.y").turn)
    }

    func testATurnServerWithoutALocalPort() {
        let entries = [turn("149.154.1.1", 3478)]
        XCTAssertEqual(TelenokCallRelayDecision.servers(entries, localPorts: [:], replacesDirect: false), entries, "Auto: stays direct")
        XCTAssertEqual(TelenokCallRelayDecision.servers(entries, localPorts: [:], replacesDirect: true), [], "Always: not direct either")
    }

    func testAGrantOpensUntilJustBeforeItsExp() {
        let now = Date(timeIntervalSince1970: 1_000_000)
        let url = URL(string: "wss://call.telenok.me/v1/calls/ws")!
        XCTAssertTrue(TelenokCallRelayGrant(url: url, token: "t1.x.y").opens(at: now), "no exp known: try it")
        XCTAssertTrue(TelenokCallRelayGrant(url: url, token: "t1.x.y", expiresAt: now.addingTimeInterval(600)).opens(at: now))
        XCTAssertFalse(TelenokCallRelayGrant(url: url, token: "t1.x.y", expiresAt: now.addingTimeInterval(10)).opens(at: now), "a reconnect this close to exp needs a new token")
        XCTAssertFalse(TelenokCallRelayGrant(url: url, token: "t1.x.y", expiresAt: now.addingTimeInterval(-1)).opens(at: now))
    }
}
