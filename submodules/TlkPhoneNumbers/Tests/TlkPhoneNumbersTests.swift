import XCTest
import TlkPhoneNumbers

// The expected strings are what libPhoneNumber-iOS (the stock ObjC library this module replaces) printed for the
// same metadata: the port must not change how a number looks anywhere in the app.
final class TlkPhoneNumbersTests: XCTestCase {
    func testInternationalFormatByCountry() {
        let cases: [(String, String)] = [
            ("+79123456789", "+7 912 345-67-89"),
            ("+74951234567", "+7 495 123-45-67"),
            ("+77012345678", "+7 701 234 5678"),
            ("+16502530000", "+1 650-253-0000"),
            ("+12125551234", "+1 212-555-1234"),
            ("+4930123456", "+49 30 123456"),
            ("+4915123456789", "+49 1512 3456789"),
            ("+442071234567", "+44 20 7123 4567"),
            ("+447911123456", "+44 7911 123456"),
            ("+33612345678", "+33 6 12 34 56 78"),
            ("+390612345678", "+39 06 1234 5678"),
            ("+393123456789", "+39 312 345 6789"),
            ("+380501234567", "+380 50 123 4567"),
            ("+375291234567", "+375 29 123-45-67"),
            ("+998901234567", "+998 90 123 45 67"),
            ("+8613812345678", "+86 138 1234 5678"),
            ("+81312345678", "+81 3-1234-5678"),
            ("+34612345678", "+34 612 34 56 78"),
            ("+5511987654321", "+55 11 98765-4321"),
            ("+971501234567", "+971 50 123 4567"),
            ("+905321234567", "+90 532 123 4567"),
            ("+48512345678", "+48 512 345 678"),
            ("+31612345678", "+31 6 12345678"),
            ("+4366412345678", "+43 664 12345678"),
            ("+888812345678", "+888 812345678"),
        ]
        for (input, expected) in cases {
            XCTAssertEqual(TlkPhone.formatInternational(input), expected, input)
        }
    }

    func testInternationalFormatIgnoresPunctuationAndKeepsExtension() {
        XCTAssertEqual(TlkPhone.formatInternational("+7 (912) 345-67-89"), "+7 912 345-67-89")
        XCTAssertEqual(TlkPhone.formatInternational("++79123456789"), "+7 912 345-67-89")
        XCTAssertEqual(TlkPhone.formatInternational("+1 650 253 0000 ext. 123"), "+1 650-253-0000 ext. 123")
    }

    func testUnparseableNumbersGiveNil() {
        XCTAssertNil(TlkPhone.formatInternational(""))
        XCTAssertNil(TlkPhone.formatInternational("+"))
        XCTAssertNil(TlkPhone.formatInternational("+2"))
        XCTAssertNil(TlkPhone.formatInternational("+999123"))
        XCTAssertNil(TlkPhone.formatInternational("+0123456"))
        XCTAssertNil(TlkPhone.formatInternational("hello"))
    }

    func testViability() {
        XCTAssertTrue(TlkPhone.isViable("12"))
        XCTAssertTrue(TlkPhone.isViable("12345"))
        XCTAssertTrue(TlkPhone.isViable("+1 (650) 253-0000"))
        XCTAssertTrue(TlkPhone.isViable("+7 912 345-67-89"))
        XCTAssertTrue(TlkPhone.isViable("8 800 555 35 35"))
        XCTAssertFalse(TlkPhone.isViable("1"))
        XCTAssertFalse(TlkPhone.isViable(""))
        XCTAssertFalse(TlkPhone.isViable("abc"))
        XCTAssertFalse(TlkPhone.isViable("hello123"))
    }

    private func typed(_ text: String) -> [String] {
        let formatter = PhoneAsYouTypeFormatter(regionCode: "US")
        var outputs: [String] = []
        for character in text {
            outputs.append(formatter.inputDigit(String(character)))
        }
        return outputs
    }

    func testAsYouTypeRussianNumber() {
        XCTAssertEqual(self.typed("+79123456789"), [
            "+",
            "+7",
            "+7 9",
            "+7 91",
            "+7 912",
            "+7 912 3",
            "+7 912 34",
            "+7 912 345",
            "+7 912 345-6",
            "+7 912 345-67",
            "+7 912 345-67-8",
            "+7 912 345-67-89",
        ])
        let formatter = PhoneAsYouTypeFormatter(regionCode: "US")
        XCTAssertEqual(formatter.inputString("+79123456789"), "+7 912 345-67-89")
        XCTAssertEqual(formatter.regionPrefix, "+7 ")
    }

    func testAsYouTypeUSNumber() {
        let formatter = PhoneAsYouTypeFormatter(regionCode: "US")
        XCTAssertEqual(formatter.inputString("+16502530000"), "+1 650-253-0000")
        XCTAssertEqual(formatter.regionPrefix, "+1 ")
        XCTAssertEqual(formatter.inputString("+1650"), "+1 650")
        XCTAssertEqual(formatter.regionPrefix, "+1 ")
        XCTAssertEqual(formatter.inputString("+7"), "+7")
        XCTAssertEqual(formatter.regionPrefix, "")
    }

    func testAsYouTypeNationalUSNumber() {
        XCTAssertEqual(self.typed("6502530000"), [
            "6",
            "65",
            "650",
            "650-2",
            "650-25",
            "650-253",
            "650-2530",
            "(650) 253-00",
            "(650) 253-000",
            "(650) 253-0000",
        ])
        let formatter = PhoneAsYouTypeFormatter(regionCode: "US")
        XCTAssertEqual(formatter.inputString("16502530000"), "1 650-253-0000")
        XCTAssertEqual(formatter.regionPrefix, "1 ")
    }

    func testAsYouTypeStopsOnUserFormatting() {
        let formatter = PhoneAsYouTypeFormatter(regionCode: "US")
        XCTAssertEqual(formatter.inputString("+7 912"), "+7 912")
        XCTAssertEqual(formatter.inputString(""), "")
    }
}
