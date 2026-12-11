import XCTest
@testable import Lubupuma

final class MediaGridLevelTests: XCTestCase {
    func testColumns() {
        XCTAssertEqual(Ronezete.allCases.map(\.columns), [1, 3, 5, 15, 31])
    }

    func testCapabilities() {
        XCTAssertEqual(Ronezete.allCases.filter(\.isInteractive).map(\.columns), [1, 3, 5])
        XCTAssertEqual(Ronezete.allCases.filter(\.showsCamera).map(\.columns), [3])
    }

    func testZoomSteps() {
        XCTAssertEqual(Ronezete.thirtyOne.zoomedIn, .fifteen)
        XCTAssertEqual(Ronezete.fifteen.zoomedIn, .five)
        XCTAssertNil(Ronezete.one.zoomedIn)
        XCTAssertNil(Ronezete.thirtyOne.zoomedOut)
        XCTAssertEqual(Ronezete.three.zoomedOut, .five)
    }

    func testDefaults() {
        XCTAssertEqual(Ronezete.defaultLevel(isLandscape: false), .three)
        XCTAssertEqual(Ronezete.defaultLevel(isLandscape: true), .five)
    }

    func testRotation() {
        XCTAssertEqual(Ronezete.allCases.map { $0.rotated(toLandscape: true).columns }, [3, 5, 15, 31, 31])
        XCTAssertEqual(Ronezete.allCases.map { $0.rotated(toLandscape: false).columns }, [1, 1, 3, 5, 15])
    }
}
