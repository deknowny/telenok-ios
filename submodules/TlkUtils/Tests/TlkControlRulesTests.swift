import XCTest
import CoreGraphics
import TlkUtils

// Expected values follow the removed Objective-C++ (ASControlNode.mm, ASControlTargetAction.mm @591d0d8f40
// telenok-main) and ASControlNode.h's ASControlNodeEvent.
final class TlkControlRulesTests: XCTestCase {
    func testStockEventBits() {
        XCTAssertEqual(TlkControlRules.touchDown, 1)
        XCTAssertEqual(TlkControlRules.touchDownRepeat, 2)
        XCTAssertEqual(TlkControlRules.touchDragInside, 4)
        XCTAssertEqual(TlkControlRules.touchDragOutside, 8)
        XCTAssertEqual(TlkControlRules.touchUpInside, 16)
        XCTAssertEqual(TlkControlRules.touchUpOutside, 32)
        XCTAssertEqual(TlkControlRules.touchCancel, 64)
        XCTAssertEqual(TlkControlRules.valueChanged, 4096)
        XCTAssertEqual(TlkControlRules.primaryActionTriggered, 8192)
        XCTAssertEqual(TlkControlRules.allEvents, 0xFFFFFFFF)
    }

    func testExpandedInsetByIdiom() {
        XCTAssertEqual(TlkControlRules.expandedBoundsInset(isPad: true), -25.0)
        XCTAssertEqual(TlkControlRules.expandedBoundsInset(isPad: false), -70.0)
    }

    func testExpandedBoundsAppliesSlopThenInset() {
        let phone = TlkControlRules.expandedBounds(bounds: CGRect(x: 0.0, y: 0.0, width: 44.0, height: 44.0), slopTop: -10.0, slopLeft: -5.0, slopBottom: 0.0, slopRight: 0.0, isPad: false)
        XCTAssertEqual(phone, CGRect(x: -75.0, y: -80.0, width: 189.0, height: 194.0))
        let pad = TlkControlRules.expandedBounds(bounds: CGRect(x: 0.0, y: 0.0, width: 100.0, height: 50.0), slopTop: 0.0, slopLeft: 0.0, slopBottom: 0.0, slopRight: 0.0, isPad: true)
        XCTAssertEqual(pad, CGRect(x: -25.0, y: -25.0, width: 150.0, height: 100.0))
    }

    func testEventsInMaskInBitOrderWithinRange() {
        XCTAssertEqual(TlkControlRules.events(in: TlkControlRules.touchUpInside), [16])
        XCTAssertEqual(TlkControlRules.events(in: TlkControlRules.touchDown | TlkControlRules.touchCancel | TlkControlRules.valueChanged), [1, 64, 4096])
        XCTAssertEqual(TlkControlRules.events(in: TlkControlRules.allEvents), [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192])
        XCTAssertEqual(TlkControlRules.events(in: 1 << 14), [])
        XCTAssertEqual(TlkControlRules.events(in: 0), [])
    }

    func testTouchEvents() {
        XCTAssertEqual(TlkControlRules.touchDownEvent(tapCount: 1), TlkControlRules.touchDown)
        XCTAssertEqual(TlkControlRules.touchDownEvent(tapCount: 2), TlkControlRules.touchDownRepeat)
        XCTAssertEqual(TlkControlRules.touchDownEvent(tapCount: 0), TlkControlRules.touchDownRepeat)
        XCTAssertEqual(TlkControlRules.dragEvent(insideBounds: true), TlkControlRules.touchDragInside)
        XCTAssertEqual(TlkControlRules.dragEvent(insideBounds: false), TlkControlRules.touchDragOutside)
        XCTAssertEqual(TlkControlRules.touchUpEvent(insideExpandedBounds: true), TlkControlRules.touchUpInside)
        XCTAssertEqual(TlkControlRules.touchUpEvent(insideExpandedBounds: false), TlkControlRules.touchUpOutside)
    }

    func testGestureBlocking() {
        XCTAssertFalse(TlkControlRules.allowsGestureToBegin(controlEnabled: true, isTapRecognizer: true, recognizerOnOwnView: false, numberOfTapsRequired: 1))
        XCTAssertTrue(TlkControlRules.allowsGestureToBegin(controlEnabled: true, isTapRecognizer: true, recognizerOnOwnView: false, numberOfTapsRequired: 2))
        XCTAssertTrue(TlkControlRules.allowsGestureToBegin(controlEnabled: true, isTapRecognizer: true, recognizerOnOwnView: true, numberOfTapsRequired: 1))
        XCTAssertTrue(TlkControlRules.allowsGestureToBegin(controlEnabled: false, isTapRecognizer: true, recognizerOnOwnView: false, numberOfTapsRequired: 1))
        XCTAssertTrue(TlkControlRules.allowsGestureToBegin(controlEnabled: true, isTapRecognizer: false, recognizerOnOwnView: false, numberOfTapsRequired: 0))
    }

    func testRemovalFilter() {
        XCTAssertFalse(TlkControlRules.removalKeepsEntry(removingAnyTarget: true, targetMatches: false, removingAnyAction: true, actionMatches: false))
        XCTAssertFalse(TlkControlRules.removalKeepsEntry(removingAnyTarget: false, targetMatches: true, removingAnyAction: false, actionMatches: true))
        XCTAssertTrue(TlkControlRules.removalKeepsEntry(removingAnyTarget: false, targetMatches: true, removingAnyAction: false, actionMatches: false))
        XCTAssertTrue(TlkControlRules.removalKeepsEntry(removingAnyTarget: false, targetMatches: false, removingAnyAction: true, actionMatches: false))
    }

    private struct Zofupoto: Equatable {
        var target: Int
        var action: String
    }

    func testDispatchTableAddMovesEqualEntryToEnd() {
        var table = TlkControlDispatchTable<Zofupoto>()
        XCTAssertTrue(table.isEmpty)
        table.add(Zofupoto(target: 1, action: "a"), for: TlkControlRules.touchUpInside)
        table.add(Zofupoto(target: 2, action: "b"), for: TlkControlRules.touchUpInside | TlkControlRules.touchDown)
        table.add(Zofupoto(target: 1, action: "a"), for: TlkControlRules.touchUpInside)
        XCTAssertEqual(table.entries(for: TlkControlRules.touchUpInside), [Zofupoto(target: 2, action: "b"), Zofupoto(target: 1, action: "a")])
        XCTAssertEqual(table.entries(for: TlkControlRules.touchDown), [Zofupoto(target: 2, action: "b")])
        XCTAssertNil(table.entries(for: TlkControlRules.touchCancel))
        XCTAssertEqual(table.entries(in: TlkControlRules.touchDown | TlkControlRules.touchUpInside), [Zofupoto(target: 2, action: "b"), Zofupoto(target: 2, action: "b"), Zofupoto(target: 1, action: "a")])
    }

    func testDispatchTableRemoveDropsEmptyEvents() {
        var table = TlkControlDispatchTable<Zofupoto>()
        table.add(Zofupoto(target: 1, action: "a"), for: TlkControlRules.touchUpInside)
        table.add(Zofupoto(target: 2, action: "b"), for: TlkControlRules.touchDown)
        table.remove(for: TlkControlRules.touchUpInside | TlkControlRules.touchDown, keep: { $0.target != 1 })
        XCTAssertNil(table.entries(for: TlkControlRules.touchUpInside))
        XCTAssertEqual(table.entries(for: TlkControlRules.touchDown), [Zofupoto(target: 2, action: "b")])
        XCTAssertEqual(table.allEntries, [Zofupoto(target: 2, action: "b")])
    }
}
