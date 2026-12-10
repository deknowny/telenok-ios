import XCTest
import Foundation
import CoreGraphics
import CoreText
import TlkEntry

private enum Key: Hashable, Sendable {
    case a
    case b
}

/// iPhone 13-class portrait with the keyboard up, whole-point pixels so the numbers stay exact.
private func phone(bottomInset: CGFloat = 336.0, width: CGFloat = 375.0) -> TlkEntryViewport {
    return TlkEntryViewport(size: CGSize(width: width, height: 812.0), bandMinX: 0.0, bandWidth: width, bottomBandMinX: 0.0, bottomBandWidth: width, topInset: 47.0, bottomInset: bottomInset, navigationBarHeight: 103.0, pixel: 1.0)
}

private let secretMeasures = TlkEntrySecretMeasures(title: CGSize(width: 200.0, height: 34.0), help: CGSize(width: 300.0, height: 41.0), forgot: CGSize(width: 150.0, height: 20.0), reset: CGSize(width: 120.0, height: 20.0))

final class TlkEntryColumnTests: XCTestCase {
    func testGapsPastTheirCapArePinnedAndTheStackIsCentred() {
        let pieces = [
            TlkEntryPiece(key: Key.a, size: CGSize(width: 100.0, height: 40.0), above: .fixed(10.0)),
            TlkEntryPiece(key: Key.b, size: CGSize(width: 200.0, height: 20.0), above: TlkEntryGap(share: 32.0, cap: 60.0)),
        ]
        let frames = TlkEntryColumn.place(area: CGRect(x: 0.0, y: 100.0, width: 375.0, height: 500.0), pieces: pieces)
        XCTAssertEqual(frames[.a], CGRect(x: 137.0, y: 295.0, width: 100.0, height: 40.0))
        XCTAssertEqual(frames[.b], CGRect(x: 87.0, y: 395.0, width: 200.0, height: 20.0))
    }

    func testGapsUnderTheirCapShareTheFreeHeight() {
        let pieces = [
            TlkEntryPiece(key: Key.a, size: CGSize(width: 100.0, height: 50.0), above: TlkEntryGap(share: 32.0, cap: 60.0)),
            TlkEntryPiece(key: Key.b, size: CGSize(width: 100.0, height: 50.0), above: TlkEntryGap(share: 48.0, cap: 100.0)),
        ]
        let frames = TlkEntryColumn.place(area: CGRect(x: 0.0, y: 0.0, width: 320.0, height: 200.0), pieces: pieces)
        XCTAssertEqual(frames[.a], CGRect(x: 110.0, y: 40.0, width: 100.0, height: 50.0))
        XCTAssertEqual(frames[.b], CGRect(x: 110.0, y: 150.0, width: 100.0, height: 50.0))
    }

    func testAPinnedGapLeavesTheRestToTheOthers() {
        let pieces = [
            TlkEntryPiece(key: Key.a, size: CGSize(width: 10.0, height: 10.0), above: .fixed(10.0)),
            TlkEntryPiece(key: Key.b, size: CGSize(width: 10.0, height: 10.0), above: TlkEntryGap(share: 30.0, cap: 1000.0)),
        ]
        let frames = TlkEntryColumn.place(area: CGRect(x: 0.0, y: 0.0, width: 10.0, height: 300.0), pieces: pieces)
        XCTAssertEqual(frames[.a]?.minY, 10.0)
        XCTAssertEqual(frames[.b]?.minY, 290.0)
    }

    func testFitCountsHalfOfEveryGap() {
        let pieces = [TlkEntryPiece(key: Key.a, size: CGSize(width: 10.0, height: 40.0), above: .fixed(10.0))]
        XCTAssertTrue(TlkEntryColumn.fits(height: 45.0, pieces: pieces))
        XCTAssertFalse(TlkEntryColumn.fits(height: 44.5, pieces: pieces))
    }
}

final class TlkEntrySecretPlanTests: XCTestCase {
    func testEveryElementSitsWhereTheOldScreenPutIt() {
        let layout = TlkEntrySecretPlan.layout(viewport: phone(), measures: secretMeasures, showsReset: false)
        XCTAssertEqual(layout.frames[.picture], CGRect(x: 137.0, y: 53.0, width: 100.0, height: 100.0))
        XCTAssertEqual(layout.frames[.title], CGRect(x: 87.0, y: 164.0, width: 200.0, height: 34.0))
        XCTAssertEqual(layout.frames[.help], CGRect(x: 37.0, y: 209.0, width: 300.0, height: 41.0))
        XCTAssertEqual(layout.frames[.field], CGRect(x: 40.0, y: 270.0, width: 295.0, height: 44.0))
        XCTAssertEqual(layout.frames[.hairline], CGRect(x: 24.0, y: 314.0, width: 327.0, height: 1.0))
        XCTAssertEqual(layout.frames[.forgot], CGRect(x: 112.0, y: 345.0, width: 150.0, height: 20.0))
        XCTAssertNil(layout.frames[.reset])
        XCTAssertEqual(layout.proceed, CGRect(x: 24.0, y: 402.0, width: 327.0, height: 50.0))
    }

    func testTheResetLinkFollowsForgot() {
        let layout = TlkEntrySecretPlan.layout(viewport: phone(), measures: secretMeasures, showsReset: true)
        guard let forgot = layout.frames[.forgot], let reset = layout.frames[.reset] else {
            return XCTFail("forgot and reset are laid out")
        }
        XCTAssertGreaterThanOrEqual(reset.minY - forgot.maxY, 0.0)
        XCTAssertLessThanOrEqual(reset.minY - forgot.maxY, 10.0)
    }

    func testWithoutRoomThePictureGoesAndTheColumnStartsUnderTheBar() {
        let layout = TlkEntrySecretPlan.layout(viewport: phone(bottomInset: 400.0), measures: secretMeasures, showsReset: false)
        XCTAssertNil(layout.frames[.picture])
        XCTAssertGreaterThanOrEqual(layout.frames[.title]?.minY ?? 0.0, 103.0)
        XCTAssertNotNil(layout.proceed)
    }

    func testSmallPhonesHaveNoPictureAndNoBottomButton() {
        let layout = TlkEntrySecretPlan.layout(viewport: phone(width: 320.0), measures: secretMeasures, showsReset: false)
        XCTAssertNil(layout.frames[.picture])
        XCTAssertNil(layout.proceed)
        XCTAssertGreaterThanOrEqual(layout.frames[.title]?.minY ?? 0.0, 103.0)
    }

    func testTheFieldClearsOnceAfterAWrongPassword() {
        XCTAssertTrue(TlkEntrySecretRules.clearsField(clearOnce: true, replacedLength: 1, replacementLength: 0))
        XCTAssertFalse(TlkEntrySecretRules.clearsField(clearOnce: true, replacedLength: 0, replacementLength: 1))
        XCTAssertFalse(TlkEntrySecretRules.clearsField(clearOnce: false, replacedLength: 1, replacementLength: 0))
        XCTAssertFalse(TlkEntrySecretRules.canProceed(""))
        XCTAssertTrue(TlkEntrySecretRules.canProceed("a"))
    }
}

final class TlkEntryNamePlanTests: XCTestCase {
    private let measures = TlkEntryNameMeasures(title: CGSize(width: 200.0, height: 34.0), help: CGSize(width: 300.0, height: 40.0), terms: CGSize(width: 280.0, height: 32.0))

    func testTheFieldsStackOverTheirHairlines() {
        let layout = TlkEntryNamePlan.layout(viewport: phone(), measures: self.measures)
        guard let first = layout.frames[.firstField], let firstLine = layout.frames[.firstHairline], let last = layout.frames[.lastField], let lastLine = layout.frames[.lastHairline], let photo = layout.frames[.photo], let terms = layout.frames[.terms] else {
            return XCTFail("every part is laid out")
        }
        XCTAssertEqual(first.size, CGSize(width: 295.0, height: 54.0))
        XCTAssertEqual(firstLine, CGRect(x: 24.0, y: first.maxY, width: 327.0, height: 1.0))
        XCTAssertEqual(last.minY, firstLine.maxY)
        XCTAssertEqual(lastLine.minY, last.maxY)
        XCTAssertEqual(photo.size, CGSize(width: 110.0, height: 110.0))
        XCTAssertEqual(photo.minX, 132.0)
        XCTAssertGreaterThan(terms.minY, lastLine.maxY)
        XCTAssertEqual(layout.proceed, CGRect(x: 24.0, y: 402.0, width: 327.0, height: 50.0))
    }

    func testSmallPhonesStartUnderTheBarWithoutTheBottomButton() {
        let layout = TlkEntryNamePlan.layout(viewport: phone(width: 320.0), measures: self.measures)
        XCTAssertNil(layout.proceed)
        XCTAssertNotNil(layout.frames[.photo])
    }

    func testTheNameComesFromTheTrimmedFields() {
        XCTAssertEqual(TlkEntryNameRules.resolve(first: "  ", last: "\n"), .missing)
        XCTAssertEqual(TlkEntryNameRules.resolve(first: " Ann ", last: " Lee"), .name(first: "Ann", last: "Lee"))
        XCTAssertEqual(TlkEntryNameRules.resolve(first: "", last: "Lee "), .name(first: "Lee", last: ""))
        XCTAssertEqual(TlkEntryNameRules.resolve(first: "Ann", last: ""), .name(first: "Ann", last: ""))
        XCTAssertTrue(TlkEntryNameRules.shakesFirstField(first: ""))
        XCTAssertFalse(TlkEntryNameRules.shakesFirstField(first: " "))
    }
}

final class TlkEntryTextTests: XCTestCase {
    func testLinesSitOnWholePixelsWithTheirGap() {
        let metrics = TlkEntryLineMetrics(ascent: 20.3, descent: 5.2, spacingFactor: 0.1, pixel: 0.5)
        XCTAssertEqual(metrics.lineHeight, 25.0)
        XCTAssertEqual(metrics.spacing, 2.0)
        XCTAssertEqual(metrics.baseline(0), 20.0)
        XCTAssertEqual(metrics.baseline(1), 47.0)
        XCTAssertEqual(metrics.baseline(2), 74.0)
        XCTAssertEqual(metrics.height(lines: 3), 79.0)
        XCTAssertEqual(metrics.height(lines: 0), 0.0)
    }

    func testANarrowBoxBreaksTheTextIntoLines() {
        let font = CTFontCreateWithName("Helvetica" as CFString, 17.0, nil)
        let string = NSAttributedString(string: "Your account is protected with an additional password.", attributes: [tlkEntryFontKey: font])
        let wide = TlkEntryText.typeset(string, width: 10000.0, spacingFactor: 0.1, centered: true, pixel: 0.5)
        let narrow = TlkEntryText.typeset(string, width: 120.0, spacingFactor: 0.1, centered: true, pixel: 0.5)
        XCTAssertEqual(wide.lines.count, 1)
        XCTAssertGreaterThan(narrow.lines.count, 2)
        XCTAssertLessThanOrEqual(narrow.size.width, 120.0)
        let metrics = TlkEntryLineMetrics(ascent: CTFontGetAscent(font), descent: CTFontGetDescent(font), spacingFactor: 0.1, pixel: 0.5)
        XCTAssertEqual(narrow.size.height, ceil(metrics.height(lines: narrow.lines.count)))
        XCTAssertEqual(narrow.lines.map { $0.range.length }.reduce(0, +), string.length)
        for index in 0 ..< narrow.lines.count {
            XCTAssertEqual(narrow.lineMinX(index, boxWidth: narrow.size.width), floor((narrow.size.width - narrow.lines[index].width) / 2.0))
        }
    }

    func testAButtonTitleIsCutToItsWidth() {
        let font = CTFontCreateWithName("Helvetica" as CFString, 16.0, nil)
        let string = NSAttributedString(string: "Forgot password? Forgot password? Forgot password?", attributes: [tlkEntryFontKey: font])
        let line = TlkEntryText.typesetLine(string, width: 100.0, pixel: 0.5)
        XCTAssertEqual(line.lines.count, 1)
        XCTAssertLessThanOrEqual(line.size.width, 100.0)
        let rects = line.rects(for: NSRange(location: 0, length: 6), boxWidth: line.size.width, ascent: line.firstLineMetrics.ascent, lineHeight: line.firstLineMetrics.lineHeight)
        XCTAssertEqual(rects.count, 1)
    }
}

final class TlkEntrySwitchTests: XCTestCase {
    func testOffUnlessAskedFor() {
        XCTAssertFalse(TlkEntrySwitch.isOn(environment: [:], storedValue: nil))
        XCTAssertTrue(TlkEntrySwitch.isOn(environment: ["TLK_ENTRY": "1"], storedValue: nil))
        XCTAssertFalse(TlkEntrySwitch.isOn(environment: ["TLK_ENTRY": "0"], storedValue: true))
        XCTAssertTrue(TlkEntrySwitch.isOn(environment: [:], storedValue: true))
        XCTAssertFalse(TlkEntrySwitch.isOn(environment: [:], storedValue: "yes"))
    }

    func testTheKeyboardHoldsItsHeightWhileTheScreenAppears() {
        XCTAssertEqual(TlkEntryKeyboard.heldHeight(previous: 336.0, new: 0.0, sinceAppearance: 0.5), 336.0)
        XCTAssertNil(TlkEntryKeyboard.heldHeight(previous: 336.0, new: 0.0, sinceAppearance: 2.5))
        XCTAssertNil(TlkEntryKeyboard.heldHeight(previous: 0.0, new: 336.0, sinceAppearance: 0.5))
    }
}
