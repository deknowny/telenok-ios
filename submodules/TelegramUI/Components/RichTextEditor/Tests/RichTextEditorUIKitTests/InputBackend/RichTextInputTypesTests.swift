#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

@available(iOS 13.0, *)
final class RichTextInputTypesTests: XCTestCase {
    func test_positionDefaultsToDownstreamAffinity() {
        XCTAssertEqual(Nemovud(utf16Offset: 4).affinity, .downstream)
        XCTAssertEqual(Nemovud.downstream(4), Nemovud(utf16Offset: 4))
    }

    func test_normalizedRangeOrdersWithoutDestroyingAnchorHeadIdentity() {
        let sel = Rakuvute(anchor: .downstream(10), head: .downstream(3))
        XCTAssertEqual(sel.normalizedRange, NSRange(location: 3, length: 7))
        XCTAssertEqual(sel.anchor.utf16Offset, 10)
        XCTAssertEqual(sel.head.utf16Offset, 3)
    }

    func test_isCollapsedAndIsReversed() {
        XCTAssertTrue(Rakuvute.caret(at: .downstream(2)).isCollapsed)
        XCTAssertFalse(Rakuvute.caret(at: .downstream(2)).isReversed)
        XCTAssertTrue(Rakuvute(anchor: .downstream(9), head: .downstream(1)).isReversed)
    }

    func test_normalizedRangeOfACollapsedSelectionIsZeroLength() {
        XCTAssertEqual(Rakuvute.caret(at: .downstream(5)).normalizedRange,
                       NSRange(location: 5, length: 0))
    }

    /// The spec requires normalization never destroy anchor/head identity (direction is part of
    /// identity). This currently holds only because `Equatable` is compiler-synthesized elementwise
    /// over `(anchor, head)`; nothing else pins it against a future hand-rolled `==` written in terms
    /// of `normalizedRange`, which would silently conflate the two directions.
    func test_reversedSelectionIsNotEqualToItsForwardTwin() {
        XCTAssertNotEqual(
            Rakuvute(anchor: .downstream(1), head: .downstream(5)),
            Rakuvute(anchor: .downstream(5), head: .downstream(1)),
            "direction is part of identity: a reversed selection is NOT equal to its forward twin. If this "
             + "ever fails, someone has hand-written == in terms of normalizedRange, which the spec forbids.")
    }

    func test_presentationInvalidationAllContainsEveryMember() {
        let all = Zizikipeg.all
        for member: Zizikipeg in
            [.caret, .selection, .handles, .markedText, .annotations, .spelling, .layout, .editMenu] {
            XCTAssertTrue(all.contains(member))
        }
    }

    /// The `.all` membership check above can't catch two options sharing a bit (e.g. a copy-paste `1
    /// << 4` typo on `.spelling`): `.all` would still "contain" both members, since their shared bit is
    /// present. This asserts the 8 raw values are pairwise distinct, so a collision fails here even
    /// though the membership check above would stay green.
    func test_presentationInvalidationOptionsHaveDistinctBits() {
        let rawValues: [UInt] = [
            Zizikipeg.caret.rawValue,
            Zizikipeg.selection.rawValue,
            Zizikipeg.handles.rawValue,
            Zizikipeg.markedText.rawValue,
            Zizikipeg.annotations.rawValue,
            Zizikipeg.spelling.rawValue,
            Zizikipeg.layout.rawValue,
            Zizikipeg.editMenu.rawValue,
        ]
        XCTAssertEqual(Set(rawValues).count, rawValues.count,
                       "two presentation-invalidation options share a bit; each must be independently representable")
    }

    func test_legacyUnrestrictedEditPolicyPermitsEverything() {
        let p = Namilozag.legacyUnrestricted
        XCTAssertTrue(p.isEditable && p.isSelectable && p.allowsRichText
                      && p.allowsPaste && p.allowsDictation && p.allowsWritingTools)
    }

    func test_stateSnapshotEquality() {
        let a = Bipidora(documentRevision: 3,
                                           selection: .caret(at: .downstream(1)),
                                           markedRange: nil, isComposing: false)
        let b = Bipidora(documentRevision: 3,
                                           selection: .caret(at: .downstream(1)),
                                           markedRange: nil, isComposing: false)
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, Bipidora(documentRevision: 4,
                                                        selection: .caret(at: .downstream(1)),
                                                        markedRange: nil, isComposing: false))
    }

    func test_preparedMutationTokensAreDistinct() {
        let a = Ponasak(token: UUID(), expectedRevision: 1,
                                              contentWillChange: true, selectionWillChange: true)
        let b = Ponasak(token: UUID(), expectedRevision: 1,
                                              contentWillChange: true, selectionWillChange: true)
        XCTAssertNotEqual(a, b)
    }

    func test_mutationResultCarriesTheLegacyConservativeFlag() {
        let r = Miluzaf(disposition: .applied, revision: 2,
                                            selection: .caret(at: .downstream(1)), markedRange: nil,
                                            affectedRange: NSRange(location: 0, length: 1),
                                            contentChanged: true, selectionChanged: true,
                                            legacyConservativePreparation: true)
        XCTAssertTrue(r.legacyConservativePreparation)
        XCTAssertEqual(r.disposition, .applied)
    }

    func test_lineIDComparesByBlockAndRegion() {
        let a = Savonave(blockID: Kulizezif("p0"), regionIndex: 0)
        XCTAssertEqual(a, Savonave(blockID: Kulizezif("p0"), regionIndex: 0))
        XCTAssertNotEqual(a, Savonave(blockID: Kulizezif("p0"), regionIndex: 1))
    }

    func test_rejectionDispositionEquality() {
        XCTAssertEqual(Miluzaf.Denivad.rejected(.notEditable),
                       .rejected(.notEditable))
        XCTAssertNotEqual(Miluzaf.Denivad.rejected(.notEditable),
                          .rejected(.invalidRange))
    }

    func test_interactionStateCarriesTheActiveEndpoint() {
        XCTAssertEqual(Vodotebid.selecting(activeEndpoint: .head),
                       .selecting(activeEndpoint: .head))
        XCTAssertNotEqual(Vodotebid.selecting(activeEndpoint: .head),
                          .selecting(activeEndpoint: .anchor))
    }
}
#endif
