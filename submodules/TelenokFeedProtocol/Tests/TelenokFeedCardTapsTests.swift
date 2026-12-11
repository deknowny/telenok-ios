import XCTest
import TelenokFeedProtocol

/// A tap on a feed card as on a message in a chat: a double tap anywhere but a link, the header or a button is the
/// reaction, also when the second tap comes a little late (lead 30.11: a double tap on the text opened the channel).
final class TelenokFeedCardTapsTests: XCTestCase {
    private let waitingAreas: [TelenokFeedCardTaps.Area] = [.text, .cutText, .media, .card, .bubble]

    func testTextMediaAndEmptySpaceWaitForADoubleTap() {
        for area in self.waitingAreas {
            XCTAssertEqual(TelenokFeedCardTaps.wait(area: area, isFeed: true), .doubleTap, "\(area)")
        }
    }

    func testLinksAndTheHeaderOpenAtOnce() {
        XCTAssertEqual(TelenokFeedCardTaps.wait(area: .textLink, isFeed: true), .singleTap)
        XCTAssertEqual(TelenokFeedCardTaps.wait(area: .linkPreview, isFeed: true), .singleTap)
        XCTAssertEqual(TelenokFeedCardTaps.wait(area: .header, isFeed: true), .singleTap)
        XCTAssertEqual(TelenokFeedCardTaps.wait(area: .button, isFeed: true), .fail)
    }

    func testThreadPostHasNoDoubleTap() {
        for area in self.waitingAreas {
            XCTAssertEqual(TelenokFeedCardTaps.wait(area: area, isFeed: false), .singleTap, "\(area)")
            XCTAssertEqual(TelenokFeedCardTaps.action(.doubleTap, area: area, isFeed: false), .none)
        }
    }

    func testDoubleTapAnywhereReacts() {
        for area in self.waitingAreas {
            XCTAssertEqual(TelenokFeedCardTaps.action(.doubleTap, area: area, isFeed: true), .react, "\(area)")
        }
        XCTAssertEqual(TelenokFeedCardTaps.action(.doubleTap, area: .button, isFeed: true), .none)
    }

    func testSingleTapActions() {
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .textLink, isFeed: true), .openTextLink)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .linkPreview, isFeed: true), .openLinkPreview)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .header, isFeed: true), .openChannel)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .media, isFeed: true), .openMedia)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .cutText, isFeed: true), .expandText)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .text, isFeed: true), .openPost)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .card, isFeed: true), .openPost)
        XCTAssertEqual(TelenokFeedCardTaps.action(.tap, area: .bubble, isFeed: true), .none)
    }

    func testOnlyWhatWaitedForADoubleTapIsHeld() {
        XCTAssertTrue(TelenokFeedCardTaps.holds(.openPost, area: .text, isFeed: true))
        XCTAssertTrue(TelenokFeedCardTaps.holds(.openMedia, area: .media, isFeed: true))
        XCTAssertTrue(TelenokFeedCardTaps.holds(.expandText, area: .cutText, isFeed: true))
        XCTAssertFalse(TelenokFeedCardTaps.holds(.openTextLink, area: .textLink, isFeed: true))
        XCTAssertFalse(TelenokFeedCardTaps.holds(.openChannel, area: .header, isFeed: true))
        XCTAssertFalse(TelenokFeedCardTaps.holds(.none, area: .bubble, isFeed: true))
        XCTAssertFalse(TelenokFeedCardTaps.holds(.openPost, area: .text, isFeed: false))
    }

    /// The bug: the second tap came after the recogniser's 0.16 s, its first tap became a single tap and opened the
    /// channel. Now the single tap is held and the late second tap is the reaction; nothing opens.
    func testLateSecondTapOnTextReactsAndDropsTheOpen() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 0.0), .doubleTap)
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 0.08), .doubleTap)
        let first = state.action(.tap, area: .text, isFeed: true, now: 0.24)
        XCTAssertEqual(first, .openPost)
        XCTAssertTrue(TelenokFeedCardTaps.holds(first, area: .text, isFeed: true))
        let heldAt = state.hold(now: 0.24)

        // The second touch, 0.1 s later: it waits only for its own lift (asked on the touch and again on the lift).
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 0.34), .singleTap)
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 0.42), .singleTap)
        XCTAssertEqual(state.action(.tap, area: .text, isFeed: true, now: 0.42), .react)
        XCTAssertFalse(state.release(heldAt: heldAt), "the held open is dropped")
        XCTAssertEqual(state, TelenokFeedCardTaps.LateSecondTap())
    }

    func testLateSecondTapOnMediaOrEmptySpaceReacts() {
        for area in [TelenokFeedCardTaps.Area.media, .card, .cutText] {
            var state = TelenokFeedCardTaps.LateSecondTap()
            let heldAt = state.hold(now: 1.0)
            XCTAssertEqual(state.touch(area: area, isFeed: true, now: 1.15), .singleTap, "\(area)")
            XCTAssertEqual(state.action(.tap, area: area, isFeed: true, now: 1.2), .react, "\(area)")
            XCTAssertFalse(state.release(heldAt: heldAt), "\(area)")
        }
    }

    func testSingleTapRunsOnceTheWindowPasses() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        let heldAt = state.hold(now: 2.0)
        XCTAssertTrue(state.release(heldAt: heldAt))
        // A tap after that is a fresh one.
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 2.5), .doubleTap)
        XCTAssertEqual(state.action(.tap, area: .text, isFeed: true, now: 2.7), .openPost)
    }

    func testTouchAfterTheWindowIsAFreshTap() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        _ = state.hold(now: 3.0)
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 3.0 + TelenokFeedCardTaps.lateSecondTapWindow + 0.05), .doubleTap)
        XCTAssertEqual(state.action(.tap, area: .text, isFeed: true, now: 3.4), .openPost)
    }

    func testLinkTouchedNextOpensAndDropsTheHeldOpen() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        let heldAt = state.hold(now: 4.0)
        XCTAssertEqual(state.touch(area: .textLink, isFeed: true, now: 4.1), .singleTap)
        XCTAssertEqual(state.action(.tap, area: .textLink, isFeed: true, now: 4.15), .openTextLink)
        XCTAssertFalse(state.release(heldAt: heldAt))
    }

    func testLinkSingleTapIsNotHeld() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        XCTAssertEqual(state.touch(area: .textLink, isFeed: true, now: 5.0), .singleTap)
        let action = state.action(.tap, area: .textLink, isFeed: true, now: 5.05)
        XCTAssertEqual(action, .openTextLink)
        XCTAssertFalse(TelenokFeedCardTaps.holds(action, area: .textLink, isFeed: true))
    }

    func testFastDoubleTapReacts() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 6.0), .doubleTap)
        XCTAssertEqual(state.action(.doubleTap, area: .text, isFeed: true, now: 6.2), .react)
    }

    func testSecondTouchThatBecameAScrollIsForgotten() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        _ = state.hold(now: 7.0)
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 7.1), .singleTap)
        // The touch moved and was cancelled: no gesture. The next tap, a while later, is a fresh one.
        XCTAssertEqual(state.touch(area: .text, isFeed: true, now: 8.0), .doubleTap)
        XCTAssertEqual(state.action(.tap, area: .text, isFeed: true, now: 8.1), .openPost)
    }

    func testOnlyTheLatestHoldIsReleased() {
        var state = TelenokFeedCardTaps.LateSecondTap()
        let old = state.hold(now: 9.0)
        let latest = state.hold(now: 9.5)
        XCTAssertFalse(state.release(heldAt: old))
        XCTAssertTrue(state.release(heldAt: latest))
    }
}
