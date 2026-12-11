import XCTest
@testable import Sorusebo

final class ScaffoldTests: XCTestCase {
    func test_moduleVersionIsPresent() {
        XCTAssertEqual(Sorusebo.version, "0.0.1")
    }
}
