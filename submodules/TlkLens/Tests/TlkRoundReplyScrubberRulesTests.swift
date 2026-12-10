import XCTest
import CoreGraphics
import TlkLens

/// The story's trim scrubber against the stock (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGVideoMessageScrubber.m, TGVideoMessageTrimView.m,
/// TGVideoMessageScrubberThumbnailView.m, TGVideoCameraPipeline.m, TGVideoMessageCaptureController.m :1459-1620).
final class TlkRoundReplyScrubberRulesTests: XCTestCase {
    private typealias R = TlkRoundReplyScrubberRules

    func testConstants() {
        XCTAssertEqual(R.height, 40.0)
        XCTAssertEqual(R.cornerRadius, 16.0)
        XCTAssertEqual(R.maskWidth, 16.0)
        XCTAssertEqual(R.handleWidth, 16.0)
        XCTAssertEqual(R.handleBarRect, CGRect(x: 8.0, y: 15.5, width: 1.666, height: 9.0))
        XCTAssertEqual(R.handleBarCornerRadius, 0.833)
        XCTAssertEqual(R.curtainAlpha, 0.8)
        XCTAssertEqual(R.minimumTrimDuration, 1.0)
        XCTAssertEqual(R.trimRectEpsilon, 3.0)
        XCTAssertEqual(R.handleTimeInset, 12.0)
        XCTAssertEqual(R.handlePressDuration, 0.1)
        XCTAssertEqual(R.thumbnailSide, 40.0)
        XCTAssertEqual(R.thumbnailPixelSide, 66)
        XCTAssertEqual(R.thumbnailStripeAlpha, 0.3)
        XCTAssertEqual(R.thumbnailStripeThickness(screenScale: 3.0), 0.5)
        XCTAssertEqual(R.thumbnailStripeThickness(screenScale: 1.0), 1.0)
        XCTAssertEqual(R.thumbnailSnapshotFade, 0.3)
    }

    func testOutsets() {
        XCTAssertEqual(R.wrapperOutsets, R.Outsets(top: 5.0, left: 10.0, bottom: 5.0, right: 10.0))
        XCTAssertEqual(R.trimViewOutsets, R.Outsets(top: 5.0, left: 25.0, bottom: 5.0, right: 25.0))
        XCTAssertEqual(R.leftHandleOutsets, R.Outsets(top: 5.0, left: 25.0, bottom: 5.0, right: 10.0))
        XCTAssertEqual(R.rightHandleOutsets, R.Outsets(top: 5.0, left: 10.0, bottom: 5.0, right: 25.0))
        let bounds = CGRect(x: 0.0, y: 0.0, width: 16.0, height: 40.0)
        XCTAssertTrue(R.leftHandleOutsets.contains(CGPoint(x: -24.0, y: -4.0), in: bounds))
        XCTAssertFalse(R.leftHandleOutsets.contains(CGPoint(x: 27.0, y: 20.0), in: bounds))
        XCTAssertTrue(R.rightHandleOutsets.contains(CGPoint(x: 40.0, y: 44.0), in: bounds))
    }

    func testTrimFrameRoundTrip() {
        // A 308-wide scrubber (390 − 2 × 41): the time line is 276 from x = 16.
        XCTAssertEqual(R.scrubbingRect(width: 308.0), CGRect(x: 16.0, y: 0.0, width: 276.0, height: 40.0))
        let full = R.trimFrame(start: 0.0, end: 10.0, duration: 10.0, width: 308.0)
        XCTAssertEqual(full, CGRect(x: 0.0, y: 0.0, width: 308.0, height: 40.0))
        // The stock's offsets: the full frame reads 4 points past either end; the getters clamp.
        let positions = R.trimPositions(trimFrame: full, width: 308.0, duration: 10.0)
        XCTAssertEqual(positions.start, -4.0 / 276.0 * 10.0, accuracy: 1e-12)
        XCTAssertEqual(positions.end, 280.0 / 276.0 * 10.0, accuracy: 1e-12)
        XCTAssertEqual(R.clampedStart(positions.start), 0.0)
        XCTAssertEqual(R.clampedEnd(positions.end, duration: 10.0), 10.0)
        XCTAssertEqual(R.layoutTrimFrame(start: 0.0, end: 0.0, duration: 0.0, width: 308.0), CGRect(x: 0.0, y: 0.0, width: 308.0, height: 40.0))
    }

    func testHandleMoves() {
        let full = R.trimFrame(start: 0.0, end: 10.0, duration: 10.0, width: 308.0)
        let start = R.movedStart(trimFrame: full, translationX: 60.0, width: 308.0, duration: 10.0)
        XCTAssertEqual(start?.frame, CGRect(x: 60.0, y: 0.0, width: 248.0, height: 40.0))
        XCTAssertEqual(start?.start ?? 0.0, 56.0 / 276.0 * 10.0, accuracy: 1e-12)
        // Left of zero: pinned at 0.
        XCTAssertEqual(R.movedStart(trimFrame: full, translationX: -30.0, width: 308.0, duration: 10.0)?.frame, full)
        // Less than a second left: refused.
        XCTAssertNil(R.movedStart(trimFrame: full, translationX: 270.0, width: 308.0, duration: 10.0))
        let end = R.movedEnd(trimFrame: full, translationX: -100.0, width: 308.0, duration: 10.0)
        XCTAssertEqual(end?.frame, CGRect(x: 0.0, y: 0.0, width: 208.0, height: 40.0))
        XCTAssertEqual(end?.end ?? 0.0, 180.0 / 276.0 * 10.0, accuracy: 1e-12)
        // Past the right end: capped at the full width.
        XCTAssertEqual(R.movedEnd(trimFrame: full, translationX: 50.0, width: 308.0, duration: 10.0)?.frame.width, 308.0)
        XCTAssertNil(R.movedEnd(trimFrame: full, translationX: -280.0, width: 308.0, duration: 10.0))
    }

    func testSnapAndCurtains() {
        XCTAssertEqual(R.snappedTrimFrame(CGRect(x: 2.0, y: 0.0, width: 200.0, height: 40.0), width: 308.0), CGRect(x: 0.0, y: 0.0, width: 202.0, height: 40.0))
        XCTAssertEqual(R.snappedTrimFrame(CGRect(x: 50.0, y: 0.0, width: 256.0, height: 40.0), width: 308.0), CGRect(x: 50.0, y: 0.0, width: 258.0, height: 40.0))
        XCTAssertEqual(R.snappedTrimFrame(CGRect(x: 50.0, y: 0.0, width: 200.0, height: 40.0), width: 308.0), CGRect(x: 50.0, y: 0.0, width: 200.0, height: 40.0))
        let curtains = R.curtainFrames(trimFrame: CGRect(x: 50.0, y: 0.0, width: 200.0, height: 40.0), width: 308.0)
        XCTAssertEqual(curtains.left, CGRect(x: 0.0, y: 0.0, width: 66.0, height: 40.0))
        XCTAssertEqual(curtains.right, CGRect(x: 234.0, y: 0.0, width: 74.0, height: 40.0))
    }

    func testThumbnailRow() {
        XCTAssertEqual(R.thumbnailCount(width: 308.0), 8)
        XCTAssertEqual(R.thumbnailCount(width: 320.0), 8)
        XCTAssertEqual(R.evenlySpacedTimestamps(count: 4, start: 0.0, end: 2.0, duration: 2.0), [0.0, 0.5, 1.0, 1.5])
        XCTAssertEqual(R.evenlySpacedTimestamps(count: 2, start: 0.0, end: 9.0, duration: 4.0), [0.0, 2.0])
        XCTAssertEqual(R.evenlySpacedTimestamps(count: 0, start: 0.0, end: 2.0, duration: 2.0), [])
        XCTAssertEqual(R.evenlySpacedTimestamps(count: 2, start: 3.0, end: 2.0, duration: 4.0), [])
        let frames = R.thumbnailFrames(count: 8, width: 308.0)
        XCTAssertEqual(frames.first, CGRect(x: -6.0, y: 0.0, width: 40.0, height: 40.0))
        XCTAssertEqual(frames.last, CGRect(x: 274.0, y: 0.0, width: 40.0, height: 40.0))
        XCTAssertTrue(R.allThumbnailsArrived(requested: 8, arrived: 8))
        XCTAssertFalse(R.allThumbnailsArrived(requested: 8, arrived: 7))
        XCTAssertFalse(R.allThumbnailsArrived(requested: 0, arrived: 0))
    }

    func testPipelineSchedule() {
        let stored = R.storedThumbnails(duration: 0.5)
        // 0, then every 0.1 s (3 frames) while previous / 10 < 0.1, keyed by the previous stored time.
        XCTAssertEqual(stored.map { $0.key }.count, 5)
        // Key 0 is written twice (frame 0, then the 0.1 s frame under the previous time 0): the dictionary keeps the later.
        XCTAssertEqual(stored[0].key, 0.0)
        XCTAssertEqual(stored[0].frameTime, 0.1, accuracy: 1e-9)
        XCTAssertEqual(stored[1].key, 0.1, accuracy: 1e-9)
        XCTAssertEqual(stored[1].frameTime, 0.2, accuracy: 1e-9)
        XCTAssertEqual(stored[4].key, 0.4, accuracy: 1e-9)
        XCTAssertEqual(stored[4].frameTime, 0.5, accuracy: 1e-9)
        let long = R.storedThumbnails(duration: 10.0)
        let keys = long.map { $0.key }
        XCTAssertEqual(keys, keys.sorted())
        // Past 1 s the interval grows with the elapsed time (previous / 10).
        let gaps = zip(long.dropFirst(), long.dropFirst(2)).map { $1.frameTime - $0.frameTime }
        XCTAssertGreaterThan(gaps.last ?? 0.0, 0.5)
    }

    func testClosestKeys() {
        let keys = [0.0, 0.1, 0.2, 0.4, 0.8]
        XCTAssertEqual(R.closestKeys(for: [0.0, 0.2, 0.4, 0.7], in: keys), [0.0, 0.2, 0.4, 0.8])
        // The search never goes back: a later request picks from the last match's neighbourhood on.
        XCTAssertEqual(R.closestKeys(for: [0.8, 0.0], in: keys), [0.8, 0.4])
        // Fewer than two keys: nothing (the stock then never showed the scrubber).
        XCTAssertEqual(R.closestKeys(for: [0.0, 0.5], in: [0.0]), [])
    }
}
