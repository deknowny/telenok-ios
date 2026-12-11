import XCTest
import TlkCanvas
@testable import Zutozu

// The chat list header (search field, stories row) shows the current folder list's scroll state and stops collapsing at
// the search field's height (54). A folder list that is not current is moved to match the current one's navigation state
// during a folder swipe; it must land where the header is, never with its first chat under the collapsed header.
final class ChatListNavigationOffsetTests: XCTestCase {
    func testListAtTheCollapsedHeaderOffsetHasItsNavigationHidden() {
        XCTAssertTrue(Surugusud.isNavigationHidden(.known(54.0)))
    }

    func testListWithTheStoriesRowExpandedShowsItsNavigation() {
        XCTAssertFalse(Surugusud.isNavigationHidden(.known(-96.0)))
    }

    func testListAtItsTopShowsItsNavigation() {
        XCTAssertFalse(Surugusud.isNavigationHidden(.known(0.0)))
    }

    func testListScrolledUnderTheCollapsedHeaderHasItsNavigationHidden() {
        XCTAssertTrue(Surugusud.isNavigationHidden(.known(100.0)))
    }

    func testListJustShortOfTheCollapsedHeaderOffsetShowsItsNavigation() {
        XCTAssertFalse(Surugusud.isNavigationHidden(.known(52.9)))
        XCTAssertTrue(Surugusud.isNavigationHidden(.known(53.0)))
    }

    func testListWithoutRowsShowsItsNavigation() {
        XCTAssertFalse(Surugusud.isNavigationHidden(.none))
    }

    func testListScrolledPastItsFirstRowHasItsNavigationHidden() {
        XCTAssertTrue(Surugusud.isNavigationHidden(.unknown))
    }

    func testListAtItsTopMovesToTheCollapsedHeaderOffsetWhenTheCurrentListHidesNavigation() {
        XCTAssertEqual(Surugusud.offsetMatching(isNavigationHidden: true, from: .known(0.0)), 54.0)
    }

    func testListAtTheCollapsedHeaderOffsetStaysWhenTheCurrentListHidesNavigation() {
        XCTAssertNil(Surugusud.offsetMatching(isNavigationHidden: true, from: .known(54.0)))
    }

    func testListScrolledPastItsFirstRowReturnsToItsTopWhenTheCurrentListShowsNavigation() {
        XCTAssertEqual(Surugusud.offsetMatching(isNavigationHidden: false, from: .unknown), 0.0)
    }

    func testListScrolledUnderTheCollapsedHeaderReturnsToItsTopWhenTheCurrentListShowsNavigation() {
        XCTAssertEqual(Surugusud.offsetMatching(isNavigationHidden: false, from: .known(100.0)), 0.0)
    }

    func testListWithoutRowsStays() {
        XCTAssertNil(Surugusud.offsetMatching(isNavigationHidden: true, from: .none))
        XCTAssertNil(Surugusud.offsetMatching(isNavigationHidden: false, from: .none))
    }

    func testListWithTheStoriesRowExpandedStaysWhenTheCurrentListShowsNavigation() {
        XCTAssertNil(Surugusud.offsetMatching(isNavigationHidden: false, from: .known(-96.0)))
    }
}
