import Foundation
import XCTest

import TlkUtils

// Expected values follow the removed Objective-C runtime of PresentationStrings.m (its regex
// `%(((\d+)\$)?)([@df])`, extractArgumentRanges/formatWithArgumentRanges) and formatNumberWithGroupingSeparator of
// NumberPluralizationForm.m, worked by hand from that code.
final class TlkStringFormatTests: XCTestCase {
    private func placeholders(_ format: String) -> [String] {
        return tlkFormatPlaceholders(format).map { "\($0.index)@\($0.location)+\($0.length)" }
    }

    func testPlaceholders() {
        XCTAssertEqual(self.placeholders("%@ and %d"), ["0@0+2", "1@7+2"])
        XCTAssertEqual(self.placeholders("%2$@ then %1$@"), ["1@0+4", "0@10+4"])
        XCTAssertEqual(self.placeholders("%1$@ %@"), ["0@0+4", "1@5+2"])
        XCTAssertEqual(self.placeholders("%f%%d"), ["0@0+2", "1@3+2"])
        XCTAssertEqual(self.placeholders("100% sure %12d"), [])
        XCTAssertEqual(self.placeholders("%1$x %@"), ["0@5+2"])
        XCTAssertEqual(self.placeholders("end %"), [])
        XCTAssertEqual(self.placeholders("end %1$"), [])
        XCTAssertEqual(self.placeholders("🐮 %@"), ["0@3+2"])
    }

    func testFormat() {
        let format = "%2$@ invited %1$@"
        let result = tlkFormatString(format, tlkFormatPlaceholders(format), ["Ann", "Bob"])
        XCTAssertEqual(result.string, "Bob invited Ann")
        XCTAssertEqual(result.ranges, [
            TlkFormatPlaceholder(index: 1, location: 0, length: 3),
            TlkFormatPlaceholder(index: 0, location: 12, length: 3),
        ])

        let missing = tlkFormatString("%@ and %@", tlkFormatPlaceholders("%@ and %@"), ["one"])
        XCTAssertEqual(missing.string, "one and ?")

        let emoji = tlkFormatString("🐮 %@!", tlkFormatPlaceholders("🐮 %@!"), ["Телёнок"])
        XCTAssertEqual(emoji.string, "🐮 Телёнок!")
        XCTAssertEqual(emoji.ranges.first?.range, NSRange(location: 3, length: 7))

        let plain = tlkFormatString("no placeholders", [], ["x"])
        XCTAssertEqual(plain.string, "no placeholders")
        XCTAssertEqual(plain.ranges, [])
    }

    func testGroupedNumber() {
        XCTAssertEqual(tlkGroupedNumber(999, separator: " "), "999")
        XCTAssertEqual(tlkGroupedNumber(1000, separator: " "), "1 000")
        XCTAssertEqual(tlkGroupedNumber(1234567, separator: ","), "1,234,567")
        XCTAssertEqual(tlkGroupedNumber(1234567, separator: ""), "1234567")
        XCTAssertEqual(tlkGroupedNumber(-1000, separator: " "), "-1 000")
        XCTAssertEqual(tlkGroupedNumber(-100000, separator: " "), "- 100 000")
        XCTAssertEqual(tlkGroupedNumber(-999, separator: " "), "-999")
        XCTAssertEqual(tlkGroupedNumber(Int32.min, separator: " "), "-2 147 483 648")
    }

    func testKeyIds() {
        var data = Data([3, 0, 0, 0])
        for key in ["A.B", "", "Привет"] {
            let bytes = Array(key.utf8)
            data.append(UInt8(bytes.count))
            data.append(contentsOf: bytes)
        }
        XCTAssertEqual(tlkStringKeyIds(data), ["A.B", "", "Привет"])
        XCTAssertNil(tlkStringKeyIds(Data([1, 0])))
        XCTAssertNil(tlkStringKeyIds(Data([1, 0, 0, 0, 5, 0x41])))
        XCTAssertEqual(tlkStringKeyIds(Data([0, 0, 0, 0])), [])
    }

    func testBundledKeys() {
        let plain = ["Chat.Title": "Chat"]
        XCTAssertEqual(tlkDecodeBundledKeys(plain), plain)
        let marked = ["~yghzqdjw2ktuhh4z": "Chat", "PUSH_KEY": "Push", "Chat.Title": "old"]
        XCTAssertEqual(tlkDecodeBundledKeys(marked), ["Chat.Title": "Chat", "PUSH_KEY": "Push"])
    }
}
