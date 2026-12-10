import XCTest
import CoreGraphics
import CoreText
import TlkKit

/// Fixed sizes instead of fonts: every character is 9 pt wide; a title or value line is 20 pt, a section title or
/// note line 15 pt, a detail line 18 pt; a pixel is a third of a point.
private struct FixedMeasure: TlkTextMeasuring {
    func lineHeight(_ style: TlkTextStyle) -> CGFloat {
        switch style {
        case .title, .value:
            return 20.0
        case .header, .footer:
            return 15.0
        case .detail:
            return 18.0
        }
    }

    func width(_ text: String, style: TlkTextStyle) -> CGFloat {
        return CGFloat(text.count) * 9.0
    }

    func lines(_ text: String, style: TlkTextStyle, width: CGFloat) -> [String] {
        let perLine = max(1, Int(width / 9.0))
        var result: [String] = []
        var rest = Substring(text)
        while !rest.isEmpty {
            result.append(String(rest.prefix(perLine)))
            rest = rest.dropFirst(perLine)
        }
        return result
    }
}

private let pixel: CGFloat = 1.0 / 3.0
private let accuracy: CGFloat = 0.0001

private func phone(_ width: CGFloat = 390.0) -> TlkListFrame {
    return TlkListFrame(width: width, safeLeft: 0.0, safeRight: 0.0, pixel: pixel)
}

private let art = TlkListArtSizes(arrow: CGSize(width: 7.0, height: 12.0), icons: ["lang": CGSize(width: 30.0, height: 30.0)])

private func assertRect(_ rect: CGRect?, _ expected: CGRect, file: StaticString = #filePath, line: UInt = #line) {
    guard let rect else {
        XCTFail("no rect", file: file, line: line)
        return
    }
    XCTAssertEqual(rect.minX, expected.minX, accuracy: accuracy, "x", file: file, line: line)
    XCTAssertEqual(rect.minY, expected.minY, accuracy: accuracy, "y", file: file, line: line)
    XCTAssertEqual(rect.width, expected.width, accuracy: accuracy, "width", file: file, line: line)
    XCTAssertEqual(rect.height, expected.height, accuracy: accuracy, "height", file: file, line: line)
}

final class TlkListGeometryTests: XCTestCase {
    /// Two plain rows in one block on a 390 pt phone: the old item list's numbers.
    func testTwoRowsInOneBlock() {
        let sections = [TlkListSection(id: "a", rows: [
            TlkListRow(id: "one", title: "One"),
            TlkListRow(id: "two", title: "Two"),
        ])]
        let list = TlkListGeometry.layout(sections, style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        XCTAssertEqual(list.rows.count, 2)

        let first = list.rows[0]
        // 24 pt (and a pixel) above the first block; the row is its line plus 11 pt above and below.
        assertRect(first.frame, CGRect(x: 0.0, y: pixel + 24.0, width: 390.0, height: 42.0))
        // The title 16 pt into the block (which is 16 pt from the edge), centred and one point lower.
        assertRect(first.title.frame, CGRect(x: 32.0, y: 12.0, width: 27.0, height: 20.0))
        XCTAssertFalse(first.title.truncated)
        XCTAssertEqual(first.corners, [.top])
        // The separator runs from the title to the block's edge.
        assertRect(first.separator, CGRect(x: 32.0, y: 42.0 - pixel, width: 342.0, height: pixel))
        // The background reaches a pixel up into the spacing above.
        assertRect(first.background, CGRect(x: 16.0, y: -pixel, width: 358.0, height: 42.0 + pixel))
        assertRect(first.highlight, CGRect(x: 16.0, y: -pixel, width: 358.0, height: 42.0 + pixel))
        XCTAssertNil(first.topSeparator)
        XCTAssertNil(first.arrow)
        XCTAssertNil(first.icon)
        XCTAssertNil(first.value)

        let second = list.rows[1]
        assertRect(second.frame, CGRect(x: 0.0, y: pixel + 24.0 + 42.0, width: 390.0, height: 42.0))
        XCTAssertEqual(second.corners, [.bottom])
        XCTAssertNil(second.separator)
        assertRect(second.background, CGRect(x: 16.0, y: 0.0, width: 358.0, height: 42.0 + pixel))

        // 35 pt (and a pixel) under the last block.
        XCTAssertEqual(list.contentHeight, pixel + 24.0 + 84.0 + pixel + 35.0, accuracy: accuracy)
    }

    /// A row with an icon, a value and an arrow.
    func testIconValueArrow() {
        let sections = [TlkListSection(id: "a", rows: [
            TlkListRow(id: "language", title: "Language", value: "English", icon: "lang", accessory: .arrow),
        ])]
        let list = TlkListGeometry.layout(sections, style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        let row = list.rows[0]
        // The title moves 43 pt right for the icon column.
        XCTAssertEqual(row.title.frame.minX, 75.0, accuracy: accuracy)
        // The 30 pt icon centred in the 59 pt column after the list's margin.
        assertRect(row.icon, CGRect(x: 30.0, y: 6.0, width: 30.0, height: 30.0))
        // The arrow 7 pt from the block's edge, centred on the pixel grid.
        assertRect(row.arrow, CGRect(x: 360.0, y: 15.0, width: 7.0, height: 12.0))
        // The value ends 34 pt before the block's edge (room for the arrow).
        assertRect(row.value?.frame, CGRect(x: 390.0 - 50.0 - 63.0, y: 12.0, width: 63.0, height: 20.0))
        XCTAssertEqual(row.value?.truncated, false)
        XCTAssertEqual(row.corners, [.top, .bottom])
    }

    /// A title longer than the row is cut at the old limit (20 pt before the edge).
    func testLongTitleIsCut() {
        let title = String(repeating: "x", count: 50)
        let list = TlkListGeometry.layout([TlkListSection(id: "a", rows: [TlkListRow(id: "x", title: title)])], style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        let row = list.rows[0]
        XCTAssertEqual(row.title.frame.width, 390.0 - 16.0 - 20.0 - 32.0, accuracy: accuracy)
        XCTAssertTrue(row.title.truncated)
    }

    /// A section title, a note and a second section.
    func testHeadersFootersAndSections() {
        let sections = [
            TlkListSection(id: "a", header: "TITLE", footer: "Note", rows: [TlkListRow(id: "one", title: "One")]),
            TlkListSection(id: "b", rows: [TlkListRow(id: "two", title: "Two")]),
        ]
        let list = TlkListGeometry.layout(sections, style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        XCTAssertEqual(list.texts.count, 2)

        let header = list.texts[0]
        XCTAssertEqual(header.kind, .header)
        // The title takes the first block's 24 pt; it is its line plus 13 pt, the text 15 pt in and 7 pt down.
        assertRect(header.frame, CGRect(x: 0.0, y: pixel + 24.0, width: 390.0, height: 28.0))
        assertRect(header.lines.first?.frame, CGRect(x: 31.0, y: 7.0, width: 45.0, height: 15.0))

        let first = list.rows[0]
        XCTAssertEqual(first.frame.minY, pixel + 24.0 + 28.0, accuracy: accuracy)
        // Alone between a title and a note: both corners.
        XCTAssertEqual(first.corners, [.top, .bottom])
        XCTAssertNil(first.separator)

        let footer = list.texts[1]
        XCTAssertEqual(footer.kind, .footer)
        assertRect(footer.frame, CGRect(x: 0.0, y: pixel + 24.0 + 28.0 + 42.0, width: 390.0, height: 29.0))
        assertRect(footer.lines.first?.frame, CGRect(x: 31.0, y: 7.0, width: 36.0, height: 15.0))

        let second = list.rows[1]
        // 35 pt (and a pixel) between sections.
        XCTAssertEqual(second.frame.minY, pixel + 24.0 + 28.0 + 42.0 + 29.0 + pixel + 35.0, accuracy: accuracy)
        XCTAssertEqual(list.contentHeight, 236.0, accuracy: accuracy)
    }

    /// A note wraps; lines are 12% of a line apart (floored).
    func testLongNoteWraps() {
        let note = String(repeating: "n", count: 40)
        let list = TlkListGeometry.layout([TlkListSection(id: "a", footer: note, rows: [TlkListRow(id: "one", title: "One")])], style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        let footer = list.texts[0]
        // 328 pt of text width: 36 characters on the first line, 4 on the second.
        XCTAssertEqual(footer.lines.count, 2)
        XCTAssertEqual(footer.lines[1].frame.minY, 7.0 + 15.0 + 1.0, accuracy: accuracy)
        XCTAssertEqual(footer.frame.height, 15.0 + 1.0 + 15.0 + 14.0, accuracy: accuracy)
    }

    /// On wide screens the list is centred at 674 pt; on narrow ones (under 320 pt) blocks are square and lined.
    func testWideAndNarrow() {
        let sections = [TlkListSection(id: "a", rows: [TlkListRow(id: "one", title: "One"), TlkListRow(id: "two", title: "Two")])]
        let wide = TlkListGeometry.layout(sections, style: .legacy, frame: phone(1024.0), measure: FixedMeasure(), art: art)
        XCTAssertEqual(wide.rows[0].title.frame.minX, 175.0 + 16.0, accuracy: accuracy)
        XCTAssertEqual(wide.rows[0].background.minX, 175.0, accuracy: accuracy)

        let narrow = TlkListGeometry.layout(sections, style: .legacy, frame: phone(300.0), measure: FixedMeasure(), art: art)
        XCTAssertEqual(narrow.rows[0].corners, [])
        XCTAssertEqual(narrow.rows[1].corners, [])
        assertRect(narrow.rows[0].topSeparator, CGRect(x: 0.0, y: -pixel, width: 300.0, height: pixel))
        assertRect(narrow.rows[1].separator, CGRect(x: 0.0, y: 42.0 - pixel, width: 300.0, height: pixel))
        // 35 pt above the first block when it is not rounded.
        XCTAssertEqual(narrow.rows[0].frame.minY, pixel + 35.0, accuracy: accuracy)
    }

    /// Side safe insets (landscape) push the list in.
    func testSafeInsets() {
        let frame = TlkListFrame(width: 844.0, safeLeft: 47.0, safeRight: 47.0, pixel: pixel)
        let list = TlkListGeometry.layout([TlkListSection(id: "a", rows: [TlkListRow(id: "one", title: "One")])], style: .legacy, frame: frame, measure: FixedMeasure(), art: art)
        let margin = max(16.0, floor((844.0 - 674.0) / 2.0))
        XCTAssertEqual(list.rows[0].title.frame.minX, 47.0 + margin + 16.0, accuracy: accuracy)
        XCTAssertEqual(list.rows[0].background.width, 844.0 - 2.0 * (47.0 + margin), accuracy: accuracy)
    }

    /// The glass look most screens use now: 15 pt above and below the title, separators stop 16 pt before the
    /// block's edge, 26 pt corners.
    func testGlassRows() {
        let sections = [TlkListSection(id: "a", rows: [TlkListRow(id: "one", title: "One"), TlkListRow(id: "two", title: "Two")])]
        let list = TlkListGeometry.layout(sections, style: .glass, frame: phone(), measure: FixedMeasure(), art: art)
        XCTAssertEqual(list.cornerRadius, 26.0)
        XCTAssertEqual(list.rows[0].frame.height, 50.0, accuracy: accuracy)
        XCTAssertEqual(list.rows[0].title.frame.minY, 16.0, accuracy: accuracy)
        assertRect(list.rows[0].separator, CGRect(x: 32.0, y: 50.0 - pixel, width: 390.0 - 16.0 - 32.0 - 16.0, height: pixel))
        XCTAssertEqual(TlkListGeometry.layout(sections, style: .legacy, frame: phone(), measure: FixedMeasure(), art: art).cornerRadius, 11.0)
    }

    /// A glass row with an icon, a wrapped second text and an arrow (the log out options' rows).
    func testGlassRowWithDetail() {
        let detail = String(repeating: "d", count: 50)
        let sections = [TlkListSection(id: "a", rows: [TlkListRow(id: "cache", title: "Clear Cache", detail: detail, icon: "lang", accessory: .arrow)])]
        let list = TlkListGeometry.layout(sections, style: .glass, frame: phone(), measure: FixedMeasure(), art: art)
        let row = list.rows[0]
        // 259 pt for the second text (40 pt before the edge): 28 characters, then 22; lines 2 pt apart.
        XCTAssertEqual(row.detail.count, 2)
        // 13 pt above and below, the title, 1 pt, the second text (18 + 2 + 18).
        XCTAssertEqual(row.frame.height, 13.0 * 2.0 + 20.0 + 1.0 + 38.0, accuracy: accuracy)
        XCTAssertEqual(row.title.frame.minY, 14.0, accuracy: accuracy)
        assertRect(row.detail[0].frame, CGRect(x: 75.0, y: 35.0, width: 252.0, height: 18.0))
        assertRect(row.detail[1].frame, CGRect(x: 75.0, y: 55.0, width: 198.0, height: 18.0))
        // With a second text the icon sits 14 pt from the top, not centred.
        assertRect(row.icon, CGRect(x: 30.0, y: 14.0, width: 30.0, height: 30.0))
        assertRect(row.arrow, CGRect(x: 360.0, y: 109.0 / 3.0, width: 7.0, height: 12.0))
    }

    func testRowLookup() {
        let sections = [TlkListSection(id: "a", rows: [TlkListRow(id: "one", title: "One"), TlkListRow(id: "two", title: "Two")])]
        let list = TlkListGeometry.layout(sections, style: .legacy, frame: phone(), measure: FixedMeasure(), art: art)
        XCTAssertEqual(list.row(at: CGPoint(x: 100.0, y: pixel + 24.0 + 50.0))?.path, TlkRowPath(section: 0, row: 1))
        XCTAssertNil(list.row(at: CGPoint(x: 100.0, y: 5.0)))
        XCTAssertEqual(sections.path(of: "two"), TlkRowPath(section: 0, row: 1))
        XCTAssertEqual(sections.row(at: TlkRowPath(section: 0, row: 0))?.id, "one")
        XCTAssertNil(sections.row(at: TlkRowPath(section: 1, row: 0)))
    }
}

final class TlkListChangeTests: XCTestCase {
    private let base = [TlkListSection(id: "a", header: "H", rows: [TlkListRow(id: "one", title: "One"), TlkListRow(id: "two", title: "Two", value: "1")])]

    func testSameContentIsNoChange() {
        XCTAssertEqual(TlkListChange.between(self.base, self.base), .none)
    }

    func testValueChangeRefillsTheRow() {
        var next = self.base
        next[0].rows[1].value = "2"
        XCTAssertEqual(TlkListChange.between(self.base, next), .rows([TlkRowPath(section: 0, row: 1)]))
    }

    func testStructureChanges() {
        var moved = self.base
        moved[0].rows.swapAt(0, 1)
        XCTAssertEqual(TlkListChange.between(self.base, moved), .structure)
        var added = self.base
        added[0].rows.append(TlkListRow(id: "three", title: "Three"))
        XCTAssertEqual(TlkListChange.between(self.base, added), .structure)
        var header = self.base
        header[0].header = "Other"
        XCTAssertEqual(TlkListChange.between(self.base, header), .structure)
        XCTAssertEqual(TlkListChange.between(self.base, []), .structure)
    }
}

final class TlkMotionTests: XCTestCase {
    func testNavigationSpring() {
        let spring = TlkSpring.navigation
        XCTAssertEqual(spring.stiffness, pow(2.0 * CGFloat.pi / 0.3, 2.0), accuracy: 0.001)
        XCTAssertEqual(spring.damping, 2.0 * 2.0 * CGFloat.pi / 0.3, accuracy: 0.001)
        XCTAssertEqual(spring.value(at: 0.0, from: 0.0, to: 1.0), 0.0, accuracy: accuracy)
        XCTAssertEqual(spring.value(at: 2.0, from: 0.0, to: 1.0), 1.0, accuracy: 0.0001)
        // Critically damped: never past the target.
        var t: CGFloat = 0.0
        while t < 1.0 {
            XCTAssertLessThanOrEqual(spring.value(at: t, from: 0.0, to: 1.0), 1.0 + 1e-9)
            t += 0.01
        }
        // Settles in about 0.44 s (99.9%).
        let settle = spring.settlingTime(from: 0.0, to: 1.0)
        XCTAssertGreaterThan(settle, 0.4)
        XCTAssertLessThan(settle, 0.5)
    }

    func testReleaseSpringCarriesVelocity() {
        let spring = TlkSpring.navigationRelease
        let still = spring.value(at: 0.05, from: 0.5, to: 1.0, velocity: 0.0)
        let flung = spring.value(at: 0.05, from: 0.5, to: 1.0, velocity: 5.0)
        XCTAssertGreaterThan(flung, still)
        XCTAssertEqual(spring.value(at: 3.0, from: 0.5, to: 1.0, velocity: 5.0), 1.0, accuracy: 0.0001)
    }

    func testPushLayout() {
        let size = CGSize(width: 390.0, height: 844.0)
        let start = TlkPushLayout.at(progress: 0.0, direction: .push, size: size, pixel: pixel)
        XCTAssertEqual(start.topFrame.minX, 390.0, accuracy: accuracy)
        XCTAssertEqual(start.bottomFrame.minX, 0.0, accuracy: accuracy)
        XCTAssertEqual(start.dimAlpha, 0.0, accuracy: accuracy)

        let middle = TlkPushLayout.at(progress: 0.5, direction: .push, size: size, pixel: pixel)
        XCTAssertEqual(middle.topFrame.minX, 195.0, accuracy: accuracy)
        XCTAssertEqual(middle.bottomFrame.minX, -58.5, accuracy: accuracy)
        XCTAssertEqual(middle.dimAlpha, 0.05, accuracy: accuracy)

        let end = TlkPushLayout.at(progress: 1.0, direction: .push, size: size, pixel: pixel)
        XCTAssertEqual(end.topFrame.minX, 0.0, accuracy: accuracy)
        XCTAssertEqual(end.bottomFrame.minX, -117.0, accuracy: accuracy)
        XCTAssertEqual(end.dimAlpha, 0.1, accuracy: accuracy)
        XCTAssertEqual(end.fraction, 1.0, accuracy: accuracy)

        // A pop starts where a push ends.
        XCTAssertEqual(TlkPushLayout.at(progress: 0.0, direction: .pop, size: size, pixel: pixel), end)
        // The top screen's edge stays on the pixel grid.
        let odd = TlkPushLayout.at(progress: 0.3333, direction: .push, size: size, pixel: pixel)
        XCTAssertEqual((odd.topFrame.minX * 3.0).rounded(), odd.topFrame.minX * 3.0, accuracy: 0.0001)
    }

    /// A short swipe right with two events finishes on its direction; the hand-off is the gesture's velocity.
    func testSwipeBackFewSamples() {
        var swipe = TlkSwipeBack(width: 390.0)
        swipe.add(time: 0.0, translation: 0.0, velocity: 0.0, isChange: false)
        swipe.add(time: 0.016, translation: 20.0, velocity: 300.0, isChange: true)
        let decision = swipe.release(progress: swipe.progress(translation: 20.0), velocity: 300.0)
        XCTAssertTrue(decision.finishes)
        XCTAssertEqual(decision.velocity, 300.0, accuracy: accuracy)
    }

    /// A tap that drifts 5 pt does not go back.
    func testSwipeBackDriftDoesNotFinish() {
        var swipe = TlkSwipeBack(width: 390.0)
        swipe.add(time: 0.0, translation: 0.0, velocity: 0.0, isChange: false)
        swipe.add(time: 0.016, translation: 5.0, velocity: 300.0, isChange: true)
        XCTAssertFalse(swipe.release(progress: swipe.progress(translation: 5.0), velocity: 300.0).finishes)
    }

    /// Dragged a quarter of the way and pulled back: cancels.
    func testSwipeBackPulledBackCancels() {
        var swipe = TlkSwipeBack(width: 390.0)
        swipe.add(time: 0.0, translation: 0.0, velocity: 0.0, isChange: false)
        swipe.add(time: 0.02, translation: 100.0, velocity: 500.0, isChange: true)
        swipe.add(time: 0.04, translation: 120.0, velocity: 200.0, isChange: true)
        swipe.add(time: 0.06, translation: 110.0, velocity: -300.0, isChange: true)
        swipe.add(time: 0.08, translation: 100.0, velocity: -500.0, isChange: true)
        XCTAssertFalse(swipe.release(progress: swipe.progress(translation: 100.0), velocity: -500.0).finishes)
    }

    /// A fast flick from the edge finishes, and its hand-off speed is boosted 4.25×.
    func testSwipeBackEdgeFlick() {
        var swipe = TlkSwipeBack(width: 390.0)
        swipe.add(time: 0.0, translation: 0.0, velocity: 1000.0, isChange: false)
        swipe.add(time: 0.016, translation: 20.0, velocity: 1200.0, isChange: true)
        swipe.add(time: 0.032, translation: 40.0, velocity: 1300.0, isChange: true)
        swipe.add(time: 0.048, translation: 60.0, velocity: 1400.0, isChange: true)
        XCTAssertTrue(swipe.isEdgeFlick)
        let decision = swipe.release(progress: swipe.progress(translation: 60.0), velocity: 1400.0)
        XCTAssertTrue(decision.finishes)
        XCTAssertEqual(decision.velocity, 1400.0 * TlkSwipeBack.edgeFlickBoost, accuracy: 0.01)
    }

    func testSwipeProgressStaysInRange() {
        let swipe = TlkSwipeBack(width: 390.0)
        XCTAssertEqual(swipe.progress(translation: -50.0), 0.0)
        XCTAssertEqual(swipe.progress(translation: 800.0), 1.0)
        XCTAssertEqual(swipe.progress(translation: 195.0), 0.5, accuracy: accuracy)
    }
}

final class TlkNavStackTests: XCTestCase {
    func testPushPop() {
        var stack = TlkNavStack(root: "root")
        XCTAssertFalse(stack.canPop)
        XCTAssertEqual(stack.pop(), .none)
        XCTAssertEqual(stack.push("a"), .push(from: "root", to: "a"))
        XCTAssertEqual(stack.push("a"), .none)
        XCTAssertEqual(stack.push("b"), .push(from: "a", to: "b"))
        XCTAssertEqual(stack.top, "b")
        XCTAssertEqual(stack.pop(), .pop(from: "b", to: "a", removed: ["b"]))
        XCTAssertEqual(stack.ids, ["root", "a"])
    }

    func testPopToAndRemove() {
        var stack = TlkNavStack(root: "root")
        _ = stack.push("a")
        _ = stack.push("b")
        _ = stack.push("c")
        XCTAssertFalse(stack.remove("root"))
        XCTAssertFalse(stack.remove("c"))
        XCTAssertTrue(stack.remove("b"))
        XCTAssertEqual(stack.ids, ["root", "a", "c"])
        XCTAssertEqual(stack.pop(to: "root"), .pop(from: "c", to: "root", removed: ["a", "c"]))
        XCTAssertEqual(stack.pop(to: "root"), .none)
        XCTAssertEqual(stack.ids, ["root"])
    }
}

final class TlkLookTests: XCTestCase {
    func testTypography() {
        XCTAssertEqual(TlkTypography.standard.headerSize, 13.0)
        XCTAssertEqual(TlkTypography.standard.detailSize, 15.0)
        let large = TlkTypography(baseSize: 23.0)
        XCTAssertEqual(large.headerSize, 17.0)
        XCTAssertEqual(large.detailSize, 20.0)
        XCTAssertEqual(large.size(.title), 23.0)
        XCTAssertEqual(large.size(.footer), 17.0)
    }

    func testColors() {
        let color = TlkColor(argb: 0x80ff0000)
        XCTAssertEqual(color.red, 1.0, accuracy: 0.0001)
        XCTAssertEqual(color.green, 0.0, accuracy: 0.0001)
        XCTAssertEqual(color.alpha, 128.0 / 255.0, accuracy: 0.0001)
        let gray = TlkColor.black.withAlpha(0.5).over(.white)
        XCTAssertEqual(gray.red, 0.5, accuracy: 0.0001)
        XCTAssertEqual(gray.alpha, 1.0, accuracy: 0.0001)
        XCTAssertLessThan(TlkColor(rgb: 0x1c1c1d).luminance, 0.2)
        XCTAssertGreaterThan(TlkColor(rgb: 0xefeff4).luminance, 0.8)
    }

    func testSwitchIsOffUnlessAsked() {
        XCTAssertFalse(TlkKitSwitch.isOnInBuild)
        XCTAssertFalse(TlkKitSwitch.isOn(arguments: [], isSimulator: true))
        XCTAssertFalse(TlkKitSwitch.isOn(arguments: [TlkKitSwitch.launchArgument], isSimulator: false))
        XCTAssertTrue(TlkKitSwitch.isOn(arguments: ["app", TlkKitSwitch.launchArgument], isSimulator: true))
    }
}

/// The Core Text measurer with the system font: the old text nodes' rules.
final class TlkTextMeasurerTests: XCTestCase {
    func testSystemFontMetrics() {
        let measurer = TlkTextMeasurer.system(.standard)
        let font = measurer.font(.title)
        XCTAssertEqual(measurer.lineHeight(.title), floor(CTFontGetAscent(font) + CTFontGetDescent(font)))
        XCTAssertGreaterThan(measurer.lineHeight(.title), measurer.lineHeight(.footer))
        XCTAssertEqual(measurer.width("", style: .title), 0.0)
        let width = measurer.width("Settings", style: .title)
        XCTAssertGreaterThan(width, 0.0)
        XCTAssertEqual(width, width.rounded(.up))
    }

    func testLongLineIsCut() {
        let measurer = TlkTextMeasurer.system(.standard)
        let text = String(repeating: "Telenok ", count: 20)
        let line = measurer.line(text, style: .title, color: TlkColor.black.cgColor, width: 120.0)
        XCTAssertLessThanOrEqual(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)), 120.5)
        let short = measurer.line("Hi", style: .title, color: TlkColor.black.cgColor, width: 120.0)
        XCTAssertEqual(CTLineGetGlyphCount(short), 2)
    }

    func testWrapping() {
        let measurer = TlkTextMeasurer.system(.standard)
        let text = "Lines wrap at word boundaries when the note is longer than the block is wide."
        let lines = measurer.lines(text, style: .footer, width: 120.0)
        XCTAssertGreaterThan(lines.count, 2)
        for line in lines {
            XCTAssertLessThanOrEqual(measurer.width(line, style: .footer), 121.0)
        }
        XCTAssertEqual(lines.joined(separator: " ").split(separator: " "), text.split(separator: " "))
    }
}
