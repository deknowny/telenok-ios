import XCTest
import TelenokMessageTails

final class TelenokMessageTailsTests: XCTestCase {
    func testTailsAreOffByDefault() {
        XCTAssertFalse(TelenokMessageTails.defaultValue)
    }

    func testSettingsStoredWithoutTheKeyReadOff() {
        // Every entry written before the switch existed (the owner's build included) has no key.
        XCTAssertFalse(TelenokMessageTails.decode(nil))
    }

    func testTheSwitchRoundTrips() {
        XCTAssertTrue(TelenokMessageTails.decode(TelenokMessageTails.encode(true)))
        XCTAssertFalse(TelenokMessageTails.decode(TelenokMessageTails.encode(false)))
        XCTAssertFalse(TelenokMessageTails.decode(0))
        XCTAssertTrue(TelenokMessageTails.decode(1))
    }

    func testTheDefaultWritesNothing() {
        XCTAssertNil(TelenokMessageTails.encode(false))
        XCTAssertEqual(TelenokMessageTails.encode(true), 1)
    }
}
