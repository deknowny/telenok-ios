import XCTest
import Foundation
import TlkMediaPick

final class TlkPickSelectionTests: XCTestCase {
    func testSelectionKeepsOrderAndZeroBasedIndices() {
        let selection = TlkPickSelection<String>(limit: 10)
        XCTAssertTrue(selection.set("a", item: "A", selected: true))
        XCTAssertTrue(selection.set("b", item: "B", selected: true))
        XCTAssertTrue(selection.set("c", item: "C", selected: true))
        XCTAssertEqual(selection.selectedIds, ["a", "b", "c"])
        XCTAssertEqual(selection.selectedItems, ["A", "B", "C"])
        XCTAssertEqual(selection.index(of: "a"), 0)
        XCTAssertEqual(selection.index(of: "c"), 2)
        XCTAssertNil(selection.index(of: "z"))
        XCTAssertEqual(selection.count, 3)
    }

    func testSelectingTwiceFailsAndDeselectedStaysKnown() {
        let selection = TlkPickSelection<String>()
        XCTAssertTrue(selection.set("a", item: "A", selected: true))
        XCTAssertFalse(selection.set("a", item: "A", selected: true))
        XCTAssertTrue(selection.set("a", selected: false))
        XCTAssertFalse(selection.isSelected("a"))
        XCTAssertEqual(selection.item(for: "a"), "A")
        XCTAssertTrue(selection.set("a", selected: true))
        XCTAssertEqual(selection.selectedIds, ["a"])
    }

    func testDeselectingAnUnknownIdFails() {
        let selection = TlkPickSelection<String>()
        XCTAssertFalse(selection.set("x", item: "X", selected: false))
        XCTAssertFalse(selection.set("x", selected: true))
    }

    func testLimitCallsExceededAndKeepsSelection() {
        let selection = TlkPickSelection<String>(limit: 1)
        var exceeded = 0
        selection.limitExceeded = {
            exceeded += 1
        }
        XCTAssertTrue(selection.set("a", item: "A", selected: true))
        XCTAssertFalse(selection.set("b", item: "B", selected: true))
        XCTAssertEqual(exceeded, 1)
        XCTAssertEqual(selection.selectedIds, ["a"])
    }

    func testAttemptVetoesSelectingAndDeselecting() {
        let selection = TlkPickSelection<String>()
        XCTAssertTrue(selection.set("a", item: "A", selected: true))
        selection.attemptSelecting = { id, _ in
            return id != "a"
        }
        XCTAssertFalse(selection.set("a", selected: false))
        XCTAssertTrue(selection.isSelected("a"))
        XCTAssertTrue(selection.set("b", item: "B", selected: true))
    }

    func testObserversSeeEveryChangeUntilCancelled() {
        let selection = TlkPickSelection<String>()
        var changes: [String] = []
        let observation = selection.observe { change in
            changes.append("\(change.id ?? "-"):\(change.selected)")
        }
        selection.set("a", item: "A", selected: true, animated: true)
        selection.set("a", selected: false)
        observation.cancel()
        selection.set("b", item: "B", selected: true)
        XCTAssertEqual(changes, ["a:true", "a:false"])
    }

    func testClearNotifiesEachItem() {
        let selection = TlkPickSelection<String>()
        selection.set("a", item: "A", selected: true)
        selection.set("b", item: "B", selected: true)
        var deselected: [String] = []
        let observation = selection.observe { change in
            if !change.selected, let id = change.id {
                deselected.append(id)
            }
        }
        selection.clear()
        observation.cancel()
        XCTAssertEqual(deselected, ["a", "b"])
        XCTAssertTrue(selection.isEmpty)
    }

    func testMoveIsZeroBasedAndClamped() {
        let selection = TlkPickSelection<String>()
        selection.set("a", item: "A", selected: true)
        selection.set("b", item: "B", selected: true)
        selection.set("c", item: "C", selected: true)
        selection.move("c", to: 0)
        XCTAssertEqual(selection.selectedIds, ["c", "a", "b"])
        selection.move("c", to: 99)
        XCTAssertEqual(selection.selectedIds, ["a", "b", "c"])
    }

    func testSavedStateRoundTrip() {
        let selection = TlkPickSelection<String>()
        selection.set("a", item: "A", selected: true)
        selection.set("b", item: "B", selected: true)
        selection.saveState()
        selection.set("a", selected: false)
        selection.saveState()
        XCTAssertEqual(selection.savedStateDifference, 1)
        XCTAssertEqual(selection.deselectedSinceSave, ["A"])
        var restored = false
        let observation = selection.observe { change in
            restored = change.id == nil
        }
        selection.restoreState()
        observation.cancel()
        XCTAssertTrue(restored)
        XCTAssertEqual(selection.selectedIds, ["a", "b"])
        XCTAssertFalse(selection.hasSavedState)
        XCTAssertEqual(selection.savedStateDifference, 0)
    }

    func testToggleReportsWantedStateAndSuccess() {
        let selection = TlkPickSelection<String>(limit: 1)
        selection.set("a", item: "A", selected: true)
        let result = selection.toggle("b", item: "B")
        XCTAssertTrue(result.selected)
        XCTAssertFalse(result.success)
        let back = selection.toggle("a", item: "A")
        XCTAssertFalse(back.selected)
        XCTAssertTrue(back.success)
    }

    func testGroupingNotifiesOnlyOnChange() {
        let selection = TlkPickSelection<String>(allowsGrouping: true)
        var values: [Bool] = []
        let observation = selection.observeGrouping { values.append($0) }
        selection.grouping = true
        selection.grouping = true
        selection.grouping = false
        observation.cancel()
        XCTAssertEqual(values, [true, false])
    }
}

final class TlkPickEditsTests: XCTestCase {
    func testForcedCaptionWinsAndIsReplacedBySetCaption() {
        let edits = TlkPickEdits<String>()
        edits.setCaption(NSAttributedString(string: "own"), for: "a")
        XCTAssertEqual(edits.caption(for: "a")?.string, "own")
        edits.setForcedCaption(NSAttributedString(string: "draft"))
        XCTAssertTrue(edits.isCaptionForced)
        XCTAssertEqual(edits.caption(for: "a")?.string, "draft")
        XCTAssertEqual(edits.caption(for: "b")?.string, "draft")
        edits.setCaption(NSAttributedString(string: "edited"), for: "b")
        XCTAssertEqual(edits.caption(for: "a")?.string, "edited")
    }

    func testEmptyCaptionRemovesIt() {
        let edits = TlkPickEdits<String>()
        edits.setCaption(NSAttributedString(string: "x"), for: "a")
        edits.setCaption(NSAttributedString(string: ""), for: "a")
        XCTAssertNil(edits.caption(for: "a"))
    }

    func testZeroTimerRemovesTimer() {
        let edits = TlkPickEdits<String>()
        edits.setTimer(10, for: "a")
        XCTAssertEqual(edits.timer(for: "a"), 10)
        XCTAssertTrue(edits.hasTimer(in: ["b", "a"]))
        edits.setTimer(0, for: "a")
        XCTAssertNil(edits.timer(for: "a"))
        XCTAssertFalse(edits.hasTimer(in: ["a"]))
    }

    func testSpoilerPriceCoverLivePhoto() {
        let edits = TlkPickEdits<String>()
        edits.setSpoiler(true, for: "a")
        edits.setPrice(50, for: "b")
        edits.setCover("cover", position: 1.5, for: "c")
        edits.setLivePhotoMode(2, for: "d")
        XCTAssertTrue(edits.spoiler(for: "a"))
        XCTAssertTrue(edits.hasSpoiler(in: ["x", "a"]))
        XCTAssertEqual(edits.firstPrice(in: ["a", "b"]), 50)
        XCTAssertEqual(edits.coverImage(for: "c"), "cover")
        XCTAssertEqual(edits.coverPosition(for: "c"), 1.5)
        XCTAssertEqual(edits.livePhotoMode(for: "d"), 2)
        edits.setCover(nil, position: nil, for: "c")
        XCTAssertNil(edits.coverImage(for: "c"))
        edits.setPrice(nil, for: "b")
        XCTAssertNil(edits.firstPrice(in: ["b"]))
    }

    func testCaptionsOnlyIgnoresOtherOptions() {
        let edits = TlkPickEdits<String>(captionsOnly: true)
        edits.setTimer(5, for: "a")
        edits.setSpoiler(true, for: "a")
        edits.setPrice(1, for: "a")
        edits.setCaption(NSAttributedString(string: "file"), for: "a")
        XCTAssertNil(edits.timer(for: "a"))
        XCTAssertFalse(edits.spoiler(for: "a"))
        XCTAssertNil(edits.price(for: "a"))
        XCTAssertEqual(edits.caption(for: "a")?.string, "file")
    }

    func testEditedThumbnailBeatsTemporary() {
        let edits = TlkPickEdits<String>()
        edits.setTemporaryThumbnail("temp", for: "a")
        XCTAssertEqual(edits.thumbnail(for: "a"), "temp")
        XCTAssertFalse(edits.hasEditedThumbnail(for: "a"))
        edits.setThumbnail("edited", for: "a")
        XCTAssertEqual(edits.thumbnail(for: "a"), "edited")
        edits.setThumbnail(nil, for: "a")
        XCTAssertEqual(edits.thumbnail(for: "a"), "temp")
    }

    func testGlobalFlagsNotifyOnChange() {
        let edits = TlkPickEdits<String>()
        var changes: [TlkPickEditChange] = []
        let observation = edits.observe { changes.append($0) }
        edits.captionAbove = true
        edits.captionAbove = true
        edits.highQualityPhoto = true
        edits.forceLivePhoto = true
        edits.setTimer(3, for: "a")
        observation.cancel()
        edits.forceLivePhoto = false
        XCTAssertEqual(changes, [.captionAbove, .highQualityPhoto, .forceLivePhoto, .timer("a")])
    }
}
