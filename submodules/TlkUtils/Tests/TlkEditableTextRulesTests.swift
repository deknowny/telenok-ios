import XCTest
import CoreGraphics
import TlkUtils

// Expected values follow the removed Objective-C++ (ASEditableTextNode.mm, ASTextKitComponents.mm,
// ASTextNodeWordKerner.mm @591d0d8f40 telenok-main).
final class TlkEditableTextRulesTests: XCTestCase {
    func testStockConstants() {
        XCTAssertEqual(TlkEditableTextRules.fallbackLineHeight, 20.0)
        XCTAssertEqual(TlkEditableTextRules.lineFragmentExtraHeight, 2.0)
        XCTAssertEqual(TlkEditableTextRules.lineHeightMultiplier, 1.0)
        XCTAssertEqual(TlkEditableTextRules.baselineNudgeFactor, 0.6)
        XCTAssertEqual(TlkEditableTextRules.caretScrollExtraHeight, 4.0)
        XCTAssertEqual(TlkEditableTextRules.blockquoteFirstLineInset, 100.0)
    }

    func testLineFragmentFromFont() {
        // SF 17 pt: ascender 16.1719, descender -4.0801 → floor(20.252) = 20.
        let input = TlkEditableTextRules.LineFragment(rect: CGRect(x: 0.0, y: 22.0, width: 300.0, height: 20.3), usedRect: CGRect(x: 0.0, y: 22.0, width: 120.0, height: 18.0), baselineOffset: 16.17)
        let result = TlkEditableTextRules.lineFragment(input, fontMetrics: (ascender: 16.1719, descender: -4.0801))
        XCTAssertEqual(result.rect, CGRect(x: 0.0, y: 22.0, width: 300.0, height: 22.0))
        XCTAssertEqual(result.usedRect, CGRect(x: 0.0, y: 22.0, width: 120.0, height: 20.0))
        XCTAssertEqual(result.baselineOffset, 16.17)
    }

    func testLineFragmentKeepsTallerUsedRectAndFallsBackWithoutFont() {
        let input = TlkEditableTextRules.LineFragment(rect: CGRect(x: 0.0, y: 0.0, width: 200.0, height: 40.0), usedRect: CGRect(x: 0.0, y: 0.0, width: 50.0, height: 36.0), baselineOffset: 30.0)
        let result = TlkEditableTextRules.lineFragment(input, fontMetrics: nil)
        XCTAssertEqual(result.rect.height, 22.0)
        XCTAssertEqual(result.usedRect.height, 36.0)
        XCTAssertEqual(result.baselineOffset, 30.0)
    }

    func testNodeSizeRoundsUpAndCaps() {
        XCTAssertEqual(TlkEditableTextRules.nodeSize(constrainedSize: CGSize(width: 300.5, height: 1000.0), textHeight: 40.2, insetTop: 8.0, insetBottom: 8.0), CGSize(width: 300.5, height: 57.0))
        XCTAssertEqual(TlkEditableTextRules.nodeSize(constrainedSize: CGSize(width: 300.0, height: 50.0), textHeight: 80.0, insetTop: 4.0, insetBottom: 4.0), CGSize(width: 300.0, height: 50.0))
    }

    func testMeasuringContainerWidth() {
        XCTAssertNil(TlkEditableTextRules.measuringContainerWidth(viewWidth: 320.0, constrainedWidth: 320.0, insetLeft: 5.0, insetRight: 5.0))
        XCTAssertEqual(TlkEditableTextRules.measuringContainerWidth(viewWidth: 0.0, constrainedWidth: 320.0, insetLeft: 5.0, insetRight: 7.0), 308.0)
    }

    func testHeightForMaxLines() {
        let lines = [
            CGRect(x: 0.0, y: 0.0, width: 300.0, height: 22.0),
            CGRect(x: 0.0, y: 22.0, width: 300.0, height: 22.0),
            CGRect(x: 0.0, y: 44.0, width: 300.0, height: 22.0),
            CGRect(x: 0.0, y: 66.0, width: 300.0, height: 22.5)
        ]
        XCTAssertEqual(TlkEditableTextRules.heightForMaxLines(lineFragmentRects: lines, maxNumberOfLines: 2), 44.0)
        XCTAssertEqual(TlkEditableTextRules.heightForMaxLines(lineFragmentRects: lines, maxNumberOfLines: 10), 89.0)
        XCTAssertEqual(TlkEditableTextRules.heightForMaxLines(lineFragmentRects: [], maxNumberOfLines: 3), 0.0)
        // Two fragments on one line (an exclusion) count once.
        let split = [
            CGRect(x: 0.0, y: 0.0, width: 100.0, height: 22.0),
            CGRect(x: 150.0, y: 0.0, width: 100.0, height: 22.0),
            CGRect(x: 0.0, y: 22.0, width: 300.0, height: 22.0)
        ]
        XCTAssertEqual(TlkEditableTextRules.heightForMaxLines(lineFragmentRects: split, maxNumberOfLines: 2), 44.0)
    }

    func testCaret() {
        XCTAssertEqual(TlkEditableTextRules.caretCharacterIndex(selectedRange: NSRange(location: 5, length: 0)), 4)
        XCTAssertEqual(TlkEditableTextRules.caretCharacterIndex(selectedRange: NSRange(location: 2, length: 3)), 4)
        XCTAssertEqual(TlkEditableTextRules.caretScrollRect(caretRect: CGRect(x: 10.0, y: 30.0, width: 2.0, height: 20.0), contentInsetTop: 3.0, contentInsetBottom: 5.0), CGRect(x: 10.0, y: 27.0, width: 2.0, height: 32.0))
    }

    func testSelectionPreservationAndAutocorrectionDrop() {
        XCTAssertFalse(TlkEditableTextRules.preservesSelection(selectedRange: NSRange(location: 7, length: 0), textLength: 7))
        XCTAssertTrue(TlkEditableTextRules.preservesSelection(selectedRange: NSRange(location: 3, length: 0), textLength: 7))
        XCTAssertEqual(TlkEditableTextRules.autocorrectionDropRange(NSRange(location: 4, length: 2)), NSRange(location: 3, length: 2))
        XCTAssertEqual(TlkEditableTextRules.autocorrectionDropRange(NSRange(location: 0, length: 0)), NSRange(location: 0, length: 0))
    }

    func testKernedSpaceWidth() {
        XCTAssertEqual(TlkEditableTextRules.kernedSpaceWidth(ordinarySpaceWidth: 4.25, kerning: 0.0, glyphX: 10.0, containerWidth: 300.0), 4.25)
        XCTAssertEqual(TlkEditableTextRules.kernedSpaceWidth(ordinarySpaceWidth: 4.25, kerning: 2.0, glyphX: 10.0, containerWidth: 300.0), 6.25)
        XCTAssertEqual(TlkEditableTextRules.kernedSpaceWidth(ordinarySpaceWidth: 4.25, kerning: 0.0, glyphX: 298.0, containerWidth: 300.0), 2.0)
    }

    func testBlockquoteFirstLine() {
        XCTAssertTrue(TlkEditableTextRules.isBlockquoteFirstLine(characterIndex: 0, previousIsQuoted: true, sameQuoteAsPrevious: true))
        XCTAssertTrue(TlkEditableTextRules.isBlockquoteFirstLine(characterIndex: 5, previousIsQuoted: false, sameQuoteAsPrevious: false))
        XCTAssertTrue(TlkEditableTextRules.isBlockquoteFirstLine(characterIndex: 5, previousIsQuoted: true, sameQuoteAsPrevious: false))
        XCTAssertFalse(TlkEditableTextRules.isBlockquoteFirstLine(characterIndex: 5, previousIsQuoted: true, sameQuoteAsPrevious: true))
    }

    func testActionDecision() {
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "paste:", delegateHasAnswer: true, delegateTargetIsSet: false, firstMenuItemAction: nil), .deny)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "toggleUnderline:", delegateHasAnswer: true, delegateTargetIsSet: true, firstMenuItemAction: nil), .allow)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "paste:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: "toggleBoldface:"), .deny)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "paste:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: "formatAction:"), .allow)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "paste:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: nil), .allow)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "_promptForReplace:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: nil), .deny)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "toggleUnderline:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: nil), .deny)
        XCTAssertEqual(TlkEditableTextRules.actionDecision(action: "copy:", delegateHasAnswer: false, delegateTargetIsSet: false, firstMenuItemAction: nil), .system)
    }

    func testInputLanguage() {
        XCTAssertTrue(TlkEditableTextRules.isEmojiInputLanguage("emoji"))
        XCTAssertFalse(TlkEditableTextRules.isEmojiInputLanguage("en-US"))
        XCTAssertFalse(TlkEditableTextRules.isEmojiInputLanguage(nil))
        let active: [String?] = ["en-US", "ru-RU", "emoji"]
        XCTAssertEqual(TlkEditableTextRules.initialInputModeIndex(activePrimaryLanguages: active, initialPrimaryLanguage: "emoji", alreadyInitialized: false), 2)
        XCTAssertNil(TlkEditableTextRules.initialInputModeIndex(activePrimaryLanguages: active, initialPrimaryLanguage: "emoji", alreadyInitialized: true))
        XCTAssertNil(TlkEditableTextRules.initialInputModeIndex(activePrimaryLanguages: active, initialPrimaryLanguage: "de-DE", alreadyInitialized: false))
        XCTAssertNil(TlkEditableTextRules.initialInputModeIndex(activePrimaryLanguages: active, initialPrimaryLanguage: nil, alreadyInitialized: false))
    }
}
