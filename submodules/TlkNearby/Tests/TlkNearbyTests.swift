import Foundation
import XCTest
@testable import TlkNearby

final class TlkNearbyTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "TlkNearbyTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testTheSwitchIsOffUntilTurnedOnAndRemembersItWasOn() {
        let defaults = self.defaults()
        XCTAssertFalse(TlkNearby.isEnabled(defaults))
        XCTAssertFalse(TlkNearby.wasEverEnabled(defaults))
        TlkNearby.setEnabled(true, defaults)
        XCTAssertTrue(TlkNearby.isEnabled(defaults))
        TlkNearby.setEnabled(false, defaults)
        XCTAssertFalse(TlkNearby.isEnabled(defaults))
        // The chat list notice does not come back after Settings turned it off.
        XCTAssertTrue(TlkNearby.wasEverEnabled(defaults))
    }

    func testTheNodeIdIsKeptAndNeverZero() {
        let defaults = self.defaults()
        let node = TlkNearby.nodeId(defaults)
        XCTAssertNotEqual(node, 0)
        XCTAssertEqual(TlkNearby.nodeId(defaults), node)
        XCTAssertEqual(TlkNearby.node(fromPeerName: TlkNearby.peerName(node)), node)
        XCTAssertEqual(TlkNearby.peerName(0xb), "000000000000000b")
        XCTAssertNil(TlkNearby.node(fromPeerName: "b"))
        XCTAssertNil(TlkNearby.node(fromPeerName: "0000000000000000"))
    }

    func testTheAdvertRoundTripsInBytesAndHex() {
        let advert = TlkNearbyAdvert(node: 0x0102030405060708, distance: 1, psm: 0x0081)
        XCTAssertEqual(advert.encoded().count, 12)
        XCTAssertEqual(TlkNearbyAdvert(advert.encoded()), advert)
        XCTAssertEqual(TlkNearbyAdvert(hex: advert.hex), advert)
        XCTAssertNil(TlkNearbyAdvert(Data([2, 1, 2, 3, 4, 5, 6, 7, 8, 0])))
        XCTAssertNil(TlkNearbyAdvert(Data([1, 0, 0, 0, 0, 0, 0, 0, 0, 0])))
        XCTAssertNil(TlkNearbyAdvert(hex: "zz"))
        // An advert without the channel (Wi-Fi only) is fine.
        XCTAssertEqual(TlkNearbyAdvert(advert.encoded().prefix(10))?.psm, 0)
    }

    func testPeersMergeBothRadiosAndPreferTheNearestOverWifi() {
        var peers = TlkNearbyPeers(me: 0xa, lifetime: 30)
        XCTAssertFalse(peers.saw(TlkNearbyAdvert(node: 0xa, distance: 0), over: .wifi, at: 0), "itself")
        XCTAssertTrue(peers.saw(TlkNearbyAdvert(node: 0xb, distance: 1), over: .bluetooth, at: 0))
        XCTAssertTrue(peers.saw(TlkNearbyAdvert(node: 0xc, distance: 0), over: .bluetooth, at: 0))
        XCTAssertTrue(peers.saw(TlkNearbyAdvert(node: 0xd, distance: 0), over: .wifi, at: 0))
        XCTAssertTrue(peers.saw(TlkNearbyAdvert(node: 0xe, distance: TlkNearbyAdvert.noRoute), over: .wifi, at: 0))
        // The same again changes nothing for the engine.
        XCTAssertFalse(peers.saw(TlkNearbyAdvert(node: 0xd, distance: 0), over: .wifi, at: 1))
        XCTAssertEqual(peers.routes.map(\.node), [0xd, 0xc, 0xb])
        XCTAssertEqual(peers.routes.first?.quality, 200)
        // Bluetooth lost, Wi-Fi still there: kept.
        XCTAssertTrue(peers.saw(TlkNearbyAdvert(node: 0xc, distance: 0), over: .wifi, at: 2))
        peers.lost(0xc, over: .bluetooth)
        XCTAssertNotNil(peers.peers[0xc])
        peers.lost(0xc, over: .wifi)
        XCTAssertNil(peers.peers[0xc])
        // Not heard for longer than the lifetime: gone.
        XCTAssertTrue(peers.expire(at: 31.5))
        XCTAssertTrue(peers.peers.isEmpty)
    }

    func testTheEngineHearsOfNeighboursOnlyWhenOnAndOffline() {
        XCTAssertEqual(
            TlkNearbyAvailability(pathSatisfied: true, enabled: true, routes: 2),
            TlkNearbyAvailability(pathSatisfied: true, enabled: false, routes: 0)
        )
        let online = TlkNearbyAvailability(pathSatisfied: true, enabled: true, routes: 2)
        XCTAssertTrue(online.networkAvailable && online.internet && !online.throughNeighbours)
        let offline = TlkNearbyAvailability(pathSatisfied: false, enabled: true, routes: 1)
        XCTAssertTrue(offline.networkAvailable && !offline.internet && offline.throughNeighbours)
        let alone = TlkNearbyAvailability(pathSatisfied: false, enabled: true, routes: 0)
        XCTAssertFalse(alone.networkAvailable || alone.throughNeighbours)
        let off = TlkNearbyAvailability(pathSatisfied: false, enabled: false, routes: 3)
        XCTAssertFalse(off.networkAvailable || off.throughNeighbours)
    }

    func testNearbyLinkStateRestartsOnForegroundAndFailureAndStops() {
        var state = NearbyLinkState.stopped
        // Off: foreground returns and listener failures do nothing.
        XCTAssertEqual(state.onForeground(), .none)
        XCTAssertEqual(state.onListenerFailed(), .none)
        XCTAssertEqual(state.onStop(), .none)

        XCTAssertEqual(state.onStart(), .start)
        XCTAssertEqual(state, .running)
        XCTAssertEqual(state.onStart(), .none, "already running")

        // Foreground return while running re-arms the radios.
        XCTAssertEqual(state.onForeground(), .restart)
        XCTAssertEqual(state, .running)

        // Background suspends them; a foreground return rebuilds.
        XCTAssertEqual(state.onBackground(), .none)
        XCTAssertEqual(state, .needsRestart)
        XCTAssertEqual(state.onForeground(), .restart)
        XCTAssertEqual(state, .running)

        // A listener that died on its own is rebuilt while on.
        XCTAssertEqual(state.onListenerFailed(), .restart)
        XCTAssertEqual(state, .running)

        XCTAssertEqual(state.onStop(), .stop)
        XCTAssertEqual(state, .stopped)
        // After stop, a stray background/failure is a no-op.
        XCTAssertEqual(state.onBackground(), .none)
        XCTAssertEqual(state.onListenerFailed(), .none)
    }

    func testTheSimulatorHookParsesItsLaunchValue() {
        let status = TlkNearbyStatus.fromLaunchArguments(["app", "--ui-test", TlkNearbyStatus.launchArgument, "phones=2,relayed=1468006,sent=24576,allowance=5218304"])
        XCTAssertEqual(status, TlkNearbyStatus(enabled: true, throughNeighbours: true, phones: 2, relayed: 1468006, sent: 24576, allowance: 5218304))
        XCTAssertEqual(TlkNearbyStatus(launchValue: "phones=1,through=0")?.throughNeighbours, false)
        XCTAssertNil(TlkNearbyStatus(launchValue: "phones=two"))
        XCTAssertNil(TlkNearbyStatus(launchValue: "volume=3"))
        XCTAssertNil(TlkNearbyStatus.fromLaunchArguments(["app", "--ui-test"]))
        XCTAssertNil(TlkNearbyStatus.fromLaunchArguments(["app", TlkNearbyStatus.launchArgument]))
    }

    func testOnlyAnOutgoingSendConfirmedWhileTheEngineGoesThroughNeighboursIsMarked() {
        XCTAssertTrue(TlkNearbyMark.appliesToConfirmedSend(incoming: false, alreadyMarked: false, engineThroughNeighbours: true))
        XCTAssertFalse(TlkNearbyMark.appliesToConfirmedSend(incoming: false, alreadyMarked: false, engineThroughNeighbours: false))
        XCTAssertFalse(TlkNearbyMark.appliesToConfirmedSend(incoming: true, alreadyMarked: false, engineThroughNeighbours: true))
        // Once: a second confirmation (a group's other message, a resend) does not add another.
        XCTAssertFalse(TlkNearbyMark.appliesToConfirmedSend(incoming: false, alreadyMarked: true, engineThroughNeighbours: true))
    }

    func testASimulatedStateNeverReachesTheSendPath() {
        TlkNearby.simulate(nil)
        TlkNearby.isThroughNeighbours = false
        defer {
            TlkNearby.simulate(nil)
        }
        TlkNearby.simulate(TlkNearbyStatus(enabled: true, throughNeighbours: true, phones: 1))
        // The titles follow the simulation; the send path reads the engine's own answer.
        XCTAssertTrue(TlkNearby.isThroughNeighbours)
        XCTAssertFalse(TlkNearby.isEngineThroughNeighbours)
        XCTAssertFalse(TlkNearbyMark.appliesToConfirmedSend(incoming: false, alreadyMarked: false, engineThroughNeighbours: TlkNearby.isEngineThroughNeighbours))
    }

    func testTheMarkSurvivesAServerUpdateOfTheMessage() {
        // Stand-ins for a message's attributes: "mark" is the local one, the rest come from the server.
        var updated = ["entities", "edited"]
        TlkNearbyMark.keep(previous: ["entities", "mark"], updated: &updated, isMark: { $0 == "mark" })
        XCTAssertEqual(updated, ["entities", "edited", "mark"])
        // Not doubled when the update has it already, not invented when the old copy had none.
        TlkNearbyMark.keep(previous: ["mark"], updated: &updated, isMark: { $0 == "mark" })
        XCTAssertEqual(updated.filter { $0 == "mark" }.count, 1)
        var unmarked = ["entities"]
        TlkNearbyMark.keep(previous: ["entities"], updated: &unmarked, isMark: { $0 == "mark" })
        XCTAssertEqual(unmarked, ["entities"])
    }

    func testTheBubbleSaysItBesideTheTime() {
        XCTAssertEqual(TlkNearbyMark.statusText("9:41", mark: "через телефон рядом", marked: true, scheduled: false), "через телефон рядом 9:41")
        XCTAssertEqual(TlkNearbyMark.statusText("9:41", mark: "via nearby phone", marked: false, scheduled: false), "9:41")
        XCTAssertEqual(TlkNearbyMark.statusText("9:41", mark: "via nearby phone", marked: true, scheduled: true), "9:41")
    }

    func testASimulatedStateWinsOverTheEngineAndHandsItBack() {
        TlkNearby.simulate(nil)
        TlkNearby.statusProvider = {
            return TlkNearbyStatus(enabled: true, throughNeighbours: false, phones: 3, relayed: 10, sent: 20, allowance: 30)
        }
        defer {
            TlkNearby.statusProvider = nil
            TlkNearby.simulate(nil)
            TlkNearby.isThroughNeighbours = false
        }
        TlkNearby.isThroughNeighbours = true
        // The engine's counters, with the engine wrapper's own "through neighbours".
        XCTAssertEqual(TlkNearby.status, TlkNearbyStatus(enabled: true, throughNeighbours: true, phones: 3, relayed: 10, sent: 20, allowance: 30))

        let demo = TlkNearbyStatus(enabled: true, throughNeighbours: true, phones: 1, relayed: 0, sent: 512, allowance: 5_000_000)
        TlkNearby.isThroughNeighbours = false
        TlkNearby.simulate(demo)
        XCTAssertTrue(TlkNearby.isSimulated)
        XCTAssertTrue(TlkNearby.isThroughNeighbours)
        XCTAssertEqual(TlkNearby.status, demo)

        TlkNearby.simulate(nil)
        XCTAssertFalse(TlkNearby.isSimulated)
        XCTAssertFalse(TlkNearby.isThroughNeighbours)
        XCTAssertEqual(TlkNearby.status.phones, 3)
    }
}
