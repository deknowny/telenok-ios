import Foundation
import XCTest
@testable import TlkNearby

/// Backlog 1.0 item 12 (OD-355): media through phones nearby — tap to download, and a hint in place of a spinner that
/// never stops; the mark on what arrives through a phone nearby.
final class TlkNearbyMediaTests: XCTestCase {
    func testNothingDownloadsByItselfThroughPhonesNearby() {
        XCTAssertFalse(TlkNearbyMedia.allowsAutomaticDownload(throughNeighbours: true))
        XCTAssertTrue(TlkNearbyMedia.allowsAutomaticDownload(throughNeighbours: false))
    }

    func testADownloadThatKeepsMovingIsNeverGivenUp() {
        var watch = TlkNearbyFetchWatch(at: 0.0)
        // A round video over Bluetooth: a 128 KB part every ~6 s.
        var time = 0.0
        var progress: Float = 0.0
        while progress < 1.0 {
            time += 6.0
            progress = min(1.0, progress + 0.1)
            watch.observe(progress: progress, finished: false, at: time)
            XCTAssertFalse(watch.shouldGiveUp(at: time + 1.0, throughNeighbours: true))
        }
        watch.observe(progress: 1.0, finished: true, at: time + 1.0)
        XCTAssertTrue(watch.isOver(throughNeighbours: true))
        XCTAssertFalse(watch.shouldGiveUp(at: time + 100.0, throughNeighbours: true))
    }

    func testADownloadThatStopsMovingIsGivenUpAfterTheWindow() {
        var watch = TlkNearbyFetchWatch(at: 10.0)
        watch.observe(progress: 0.25, finished: false, at: 12.0)
        // The same progress again (a status repeat) is not a move.
        watch.observe(progress: 0.25, finished: false, at: 20.0)
        XCTAssertFalse(watch.shouldGiveUp(at: 12.0 + TlkNearbyMedia.stallSeconds - 0.5, throughNeighbours: true))
        XCTAssertTrue(watch.shouldGiveUp(at: 12.0 + TlkNearbyMedia.stallSeconds, throughNeighbours: true))
        // Never started at all (the neighbour said no: the day's allowance is used up).
        let never = TlkNearbyFetchWatch(at: 0.0)
        XCTAssertTrue(never.shouldGiveUp(at: TlkNearbyMedia.stallSeconds, throughNeighbours: true))
    }

    func testTheNetworkBackLetsTheDownloadGoItsOwnWay() {
        let watch = TlkNearbyFetchWatch(at: 0.0)
        XCTAssertFalse(watch.shouldGiveUp(at: 100.0, throughNeighbours: false))
        XCTAssertTrue(watch.isOver(throughNeighbours: false))
        XCTAssertFalse(watch.isOver(throughNeighbours: true))
    }

    func testWhatArrivesThroughAPhoneNearbyIsMarkedInConversationsOnly() {
        XCTAssertTrue(TlkNearbyMark.appliesToReceived(incoming: true, channelPost: false, alreadyMarked: false, engineThroughNeighbours: true))
        XCTAssertFalse(TlkNearbyMark.appliesToReceived(incoming: true, channelPost: false, alreadyMarked: false, engineThroughNeighbours: false))
        // A channel's post is not a conversation: no mark under every post of every channel after a day offline.
        XCTAssertFalse(TlkNearbyMark.appliesToReceived(incoming: true, channelPost: true, alreadyMarked: false, engineThroughNeighbours: true))
        // Outgoing messages are marked when the server confirms them (appliesToConfirmedSend), not here.
        XCTAssertFalse(TlkNearbyMark.appliesToReceived(incoming: false, channelPost: false, alreadyMarked: false, engineThroughNeighbours: true))
        XCTAssertFalse(TlkNearbyMark.appliesToReceived(incoming: true, channelPost: false, alreadyMarked: true, engineThroughNeighbours: true))
    }
}
