import Foundation
import XCTest
@testable import Nubebobe

/// Telenok: a dead proxy must not turn every push into a connection attempt (bugs.telegram.org/c/64534).
final class NotificationConnectionBackoffTests: XCTestCase {
    func testNoFailuresAllowsConnection() {
        XCTAssertTrue(NotificationConnectionBackoff.initial.allowsConnection(now: 1000.0))
        XCTAssertEqual(NotificationConnectionBackoff.initial.delay, 0.0)
    }

    func testDelayDoublesUpToAnHour() {
        var state = NotificationConnectionBackoff.initial
        var delays: [Double] = []
        for _ in 0 ..< 9 {
            state = state.recordingFailure(now: 1000.0)
            delays.append(state.delay)
        }
        XCTAssertEqual(delays, [60.0, 120.0, 240.0, 480.0, 960.0, 1920.0, 3600.0, 3600.0, 3600.0])
    }

    func testFailureHoldsOffUntilTheDelayPasses() {
        let state = NotificationConnectionBackoff.initial.recordingFailure(now: 1000.0)
        XCTAssertFalse(state.allowsConnection(now: 1000.0))
        XCTAssertFalse(state.allowsConnection(now: 1059.0))
        XCTAssertTrue(state.allowsConnection(now: 1060.0))
    }

    func testSuccessResets() {
        let state = NotificationConnectionBackoff.initial.recordingFailure(now: 1000.0).recordingFailure(now: 1100.0).recordingSuccess()
        XCTAssertEqual(state, .initial)
        XCTAssertTrue(state.allowsConnection(now: 1100.0))
    }

    func testClockGoingBackAllowsConnection() {
        let state = NotificationConnectionBackoff.initial.recordingFailure(now: 1000.0)
        XCTAssertTrue(state.allowsConnection(now: 500.0))
    }

    func testStoreRoundTripAndDamagedFile() throws {
        let directory = NSTemporaryDirectory() + "NotificationConnectionBackoffTests-\(UUID().uuidString)"
        try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        defer {
            let _ = try? FileManager.default.removeItem(atPath: directory)
        }
        let store = NotificationConnectionBackoffStore(rootPath: directory)
        XCTAssertEqual(store.load(), .initial)

        store.update { $0.recordingFailure(now: 1000.0) }
        XCTAssertEqual(store.load(), NotificationConnectionBackoff(consecutiveFailures: 1, lastFailureTimestamp: 1000.0))

        try Data("not json".utf8).write(to: URL(fileURLWithPath: store.path))
        XCTAssertEqual(store.load(), .initial)
    }
}
