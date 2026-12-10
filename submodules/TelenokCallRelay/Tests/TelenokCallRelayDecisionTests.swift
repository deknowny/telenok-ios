import XCTest
@testable import TelenokCallRelay

/// The rules of «Звонки через ретранслятор» (Q-332): Always never falls back to Telegram's servers directly.
final class TelenokCallRelayDecisionTests: XCTestCase {
    private let turn = TelenokCallServer(reflectorId: 0, hasStun: true, hasTurn: true, hasTcp: false, ip: "91.108.13.2", port: 1400, username: "u", password: "p")
    private let turnTcp = TelenokCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: true, ip: "91.108.13.2", port: 443, username: "u", password: "p")
    private let stunOnly = TelenokCallServer(reflectorId: 0, hasStun: true, hasTurn: false, hasTcp: false, ip: "91.108.13.3", port: 1400, username: "", password: "")
    private let reflector = TelenokCallServer(reflectorId: 1, hasStun: false, hasTurn: true, hasTcp: false, ip: "91.108.13.4", port: 596, username: "reflector", password: "00112233445566778899aabbccddeeff")

    func testAlwaysWithoutTokenDoesNotStartTheCall() {
        let outcome = TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 1, udpReachable: nil, hasToken: false, tunnelStarted: false)
        XCTAssertEqual(outcome, .blocked)
        XCTAssertNotEqual(outcome, .direct)
    }

    func testAlwaysWithoutTurnOrEndpointDoesNotStartTheCall() {
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 0, udpReachable: nil, hasToken: true, tunnelStarted: true), .blocked)
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 2, udpReachable: nil, hasToken: true, tunnelStarted: false), .blocked)
        // UDP getting through does not matter to Always.
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 1, udpReachable: true, hasToken: false, tunnelStarted: false), .blocked)
    }

    func testAlwaysWithTokenGivesOnlyTwinsAndNoP2P() {
        let outcome = TelenokCallRelayDecision.outcome(mode: .always, turnDestinations: 1, udpReachable: nil, hasToken: true, tunnelStarted: true)
        XCTAssertEqual(outcome, .relay(replacesDirect: true))
        XCTAssertFalse(TelenokCallRelayDecision.allowP2P(requested: true, outcome: outcome))

        let servers = TelenokCallRelayDecision.servers([self.reflector, self.turn, self.turnTcp, self.stunOnly], localPorts: ["91.108.13.2:1400": 50001], replacesDirect: true)
        XCTAssertEqual(servers.count, 1)
        XCTAssertTrue(servers.allSatisfy { $0.isRelayTwin })
        XCTAssertEqual(servers.first, TelenokCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: false, ip: "127.0.0.1", port: 50001, username: "u", password: "p"))
    }

    func testAutoWithTheRelayGivesTwinsOnlyAndServersCanStillKeepOriginals() {
        let outcome = TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 1, udpReachable: false, hasToken: true, tunnelStarted: true)
        XCTAssertEqual(outcome, .relay(replacesDirect: true), "Auto is relay-first")
        XCTAssertFalse(TelenokCallRelayDecision.allowP2P(requested: true, outcome: outcome))
        let servers = TelenokCallRelayDecision.servers([self.reflector, self.turn, self.stunOnly], localPorts: ["91.108.13.2:1400": 50001], replacesDirect: false)
        XCTAssertEqual(servers.map { $0.ip }, ["91.108.13.4", "91.108.13.2", "127.0.0.1", "91.108.13.3"])
    }

    func testAutoAndNeverFallBackToDirect() {
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 1, udpReachable: nil, hasToken: true, tunnelStarted: false), .direct, "the local endpoint did not start: Auto goes direct")
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 1, udpReachable: false, hasToken: false, tunnelStarted: false), .direct)
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .auto, turnDestinations: 0, udpReachable: nil, hasToken: false, tunnelStarted: false), .direct)
        XCTAssertEqual(TelenokCallRelayDecision.outcome(mode: .never, turnDestinations: 1, udpReachable: nil, hasToken: true, tunnelStarted: true), .direct)
        XCTAssertTrue(TelenokCallRelayDecision.allowP2P(requested: true, outcome: .direct))
    }

    func testMayStartCallOnlyWithTokenInAlways() {
        XCTAssertTrue(TelenokCallRelayDecision.needsTokenBeforeDialing(mode: .always))
        XCTAssertFalse(TelenokCallRelayDecision.mayStartCall(mode: .always, hasToken: false))
        XCTAssertTrue(TelenokCallRelayDecision.mayStartCall(mode: .always, hasToken: true))
        XCTAssertFalse(TelenokCallRelayDecision.needsTokenBeforeDialing(mode: .auto))
        XCTAssertTrue(TelenokCallRelayDecision.mayStartCall(mode: .auto, hasToken: false))
        XCTAssertTrue(TelenokCallRelayDecision.mayStartCall(mode: .never, hasToken: false))
    }

    func testPreflightGrantFreshness() {
        let taken = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertTrue(TelenokCallRelayDecision.preflightGrantIsFresh(takenAt: taken, now: taken.addingTimeInterval(90)))
        XCTAssertFalse(TelenokCallRelayDecision.preflightGrantIsFresh(takenAt: taken, now: taken.addingTimeInterval(301)))
        XCTAssertFalse(TelenokCallRelayDecision.preflightGrantIsFresh(takenAt: taken, now: taken.addingTimeInterval(-1)))
    }
}
