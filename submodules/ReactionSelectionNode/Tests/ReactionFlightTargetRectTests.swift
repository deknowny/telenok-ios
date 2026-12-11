import XCTest
import CoreGraphics
import Dukegibu

// Crash 100032: a reaction chosen from a message's context menu flew to a target rect with an infinite origin, and the
// effect node's frame built from it raised TKDisplayNode's invalid-frame NSException.
final class ReactionFlightTargetRectTests: XCTestCase {
    let source = CGRect(x: 120.0, y: 300.0, width: 32.0, height: 32.0)

    func testAFiniteTargetIsKept() {
        let target = CGRect(x: 40.0, y: 500.0, width: 20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: target, source: source), target)
    }

    func testANullTargetFallsBackToTheSource() {
        XCTAssertEqual(reactionFlightTargetRect(converted: .null, source: source), source)
    }

    func testAnInfiniteOrNaNTargetFallsBackToTheSource() {
        let infinite = CGRect(x: CGFloat.infinity, y: 10.0, width: 20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: infinite, source: source), source)
        let nan = CGRect(x: 10.0, y: CGFloat.nan, width: 20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: nan, source: source), source)
        XCTAssertEqual(reactionFlightTargetRect(converted: .infinite, source: source), source)
    }

    func testNeitherFiniteGivesAZeroRect() {
        XCTAssertEqual(reactionFlightTargetRect(converted: .null, source: .null), CGRect())
    }

    func testADegenerateFiniteTargetIsKept() {
        let zero = CGRect(x: 40.0, y: 500.0, width: 0.0, height: 0.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: zero, source: source), zero)
    }

    func testANonFiniteSizeFallsBackToTheSource() {
        let wide = CGRect(x: 10.0, y: 10.0, width: CGFloat.infinity, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: wide, source: source), source)
        let nanHeight = CGRect(x: 10.0, y: 10.0, width: 20.0, height: CGFloat.nan)
        XCTAssertEqual(reactionFlightTargetRect(converted: nanHeight, source: source), source)
    }

    // TKDisplayNode rejects huge finite coordinates and negative sizes too (ASIsCGRectValidForLayout).
    func testAHugeFiniteOrNegativeSizedTargetFallsBackToTheSource() {
        let far = CGRect(x: 2.0e7, y: 10.0, width: 20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: far, source: source), source)
        let farNegative = CGRect(x: 10.0, y: -CGFloat.greatestFiniteMagnitude, width: 20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: farNegative, source: source), source)
        let negative = CGRect(x: 10.0, y: 10.0, width: -20.0, height: 20.0)
        XCTAssertEqual(reactionFlightTargetRect(converted: negative, source: source), source)
    }

    // animateReactionSelection (standalone) has no on-screen source: it falls back to a target-sized rect centred in the host.
    func testTheStandaloneFallbackIsCentredInTheHost() {
        let host = CGRect(x: 0.0, y: 0.0, width: 390.0, height: 844.0)
        let centred = reactionRectCentered(size: CGSize(width: 30.0, height: 20.0), in: host)
        XCTAssertEqual(centred, CGRect(x: 180.0, y: 412.0, width: 30.0, height: 20.0))
        XCTAssertEqual(reactionFlightTargetRect(converted: .null, source: centred), centred)
    }

    func testANonFiniteStandaloneFallbackGivesAZeroRect() {
        let centred = reactionRectCentered(size: CGSize(width: CGFloat.nan, height: 20.0), in: CGRect(x: 0.0, y: 0.0, width: 390.0, height: 844.0))
        XCTAssertEqual(reactionFlightTargetRect(converted: .infinite, source: centred), CGRect())
        let unboundHost = reactionRectCentered(size: CGSize(width: 30.0, height: 20.0), in: CGRect(x: CGFloat.infinity, y: 0.0, width: 390.0, height: 844.0))
        XCTAssertEqual(reactionFlightTargetRect(converted: .null, source: unboundHost), CGRect())
    }

    // animateFromItemNodeToReaction insets the target for builtin reactions and centres the snapshot on it.
    func testTheItemToReactionSnapshotFrameIsFinite() {
        var target = reactionFlightTargetRect(converted: .infinite, source: source)
        target = target.insetBy(dx: -target.width * 0.5, dy: -target.height * 0.5)
        XCTAssertEqual(target, CGRect(x: 104.0, y: 284.0, width: 64.0, height: 64.0))
        XCTAssertTrue(target.midX.isFinite && target.midY.isFinite)
    }

    // The frames animateOutToReaction derives from the target (expanded, effect) stay finite after the fallback.
    func testTheDerivedEffectFrameIsFinite() {
        let rect = reactionFlightTargetRect(converted: .null, source: source)
        let expanded = CGRect(x: rect.midX - rect.width / 2.0, y: rect.midY - rect.height / 2.0, width: rect.width, height: rect.height)
        let effect = expanded.insetBy(dx: -expanded.width, dy: -expanded.height)
        XCTAssertTrue(effect.origin.x.isFinite && effect.origin.y.isFinite && effect.width.isFinite && effect.height.isFinite)
    }
}
