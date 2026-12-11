import XCTest
import TlkAccess

/// The App Store reviewer's number (OD-363): recognised in any formatting (it routes the sign-in to our review
/// server), and a normal number is never diverted. The code is checked by the server, not here.
final class TelenokDemoLoginTests: XCTestCase {
    // MARK: Number

    func testConfiguredNumberIsRecognisedInAnyFormatting() {
        let digits = TelenokDemoLogin.phoneDigits
        XCTAssertTrue(TelenokDemoLogin.matchesNumber(digits))
        XCTAssertTrue(TelenokDemoLogin.matchesNumber("+" + digits))
        // The same digits with punctuation and spaces the phone field may insert.
        let spaced = "+" + digits.map { String($0) }.joined(separator: " ")
        XCTAssertTrue(TelenokDemoLogin.matchesNumber(spaced))
        XCTAssertTrue(TelenokDemoLogin.matchesNumber("(" + digits + ")"))
    }

    func testOrdinaryNumbersAreNotTheDemo() {
        XCTAssertFalse(TelenokDemoLogin.matchesNumber("+1 650 555 0123"))
        XCTAssertFalse(TelenokDemoLogin.matchesNumber("79991234567"))
        XCTAssertFalse(TelenokDemoLogin.matchesNumber(""))
        XCTAssertFalse(TelenokDemoLogin.matchesNumber("+"))
        // A prefix of the demo number is not the demo number.
        XCTAssertFalse(TelenokDemoLogin.matchesNumber(String(TelenokDemoLogin.phoneDigits.dropLast())))
    }
}
