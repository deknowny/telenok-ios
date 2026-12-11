import Foundation
import XCTest
import Rokisela

final class ChatMediaGalleryRoutingTests: XCTestCase {
    func testNonFileRoute() {
        XCTAssertEqual(chatMediaGalleryRoute(asFile: false), .chat)
    }

    func testFileSubjectRoutesToFilePreview() {
        XCTAssertEqual(chatMediaGalleryRoute(asFile: true), .filePreview)
    }

    func testGallerySelectionOffWhenLimitIsOne() {
        XCTAssertFalse(chatMediaGalleryUsesSelection(selectionLimit: 1))
        XCTAssertTrue(chatMediaGalleryUsesSelection(selectionLimit: 2))
        XCTAssertTrue(chatMediaGalleryUsesSelection(selectionLimit: 100))
    }

    func testLegacySelectionIndexIsZeroBased() {
        XCTAssertEqual(chatMediaGalleryZeroBasedSelectionIndex(legacyIndex: 1), 0)
        XCTAssertEqual(chatMediaGalleryZeroBasedSelectionIndex(legacyIndex: 3), 2)
        XCTAssertNil(chatMediaGalleryZeroBasedSelectionIndex(legacyIndex: 0))
        XCTAssertNil(chatMediaGalleryZeroBasedSelectionIndex(legacyIndex: NSNotFound))
    }
}
