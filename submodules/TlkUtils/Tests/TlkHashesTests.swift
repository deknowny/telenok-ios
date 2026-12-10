import Foundation
import XCTest

import TlkUtils

// Expected values were printed by the removed C code (MurMurHash32.m built with clang, zlib's crc32 via Python's
// zlib, StringTransliteration.m built against Foundation), not by TlkUtils.
final class TlkHashesTests: XCTestCase {
    func testMurMurHashOfStringsIsTheStockOne() {
        let cases: [(String, Int32)] = [
            ("", 377927480),
            ("a", -1454233464),
            ("ab", -676021280),
            ("abc", -351828165),
            ("abcd", 479231294),
            ("abcde", 336249213),
            ("TelegramMediaFile", 665733176),
            ("Int32", -1497917908),
            ("привет", -1712296422),
            ("🐮 telenok", 1396125942),
        ]
        for (string, expected) in cases {
            XCTAssertEqual(tlkMurMurHashString32(string), expected, string)
        }
    }

    func testMurMurHashOfStringStopsAtNul() {
        XCTAssertEqual(tlkMurMurHashString32("abc\u{0}def"), -351828165)
    }

    func testMurMurHashOfBytes() {
        let data = Data([0, 1, 2, 0xfe, 0xff, 0x80, 0x7f])
        XCTAssertEqual(tlkMurMurHash32(data), -117476962)
        XCTAssertEqual(tlkMurMurHash32(Data("abcd".utf8)), 479231294)
        // An unaligned slice hashes as its own bytes.
        let shifted = Data([9]) + Data("abcde".utf8)
        XCTAssertEqual(tlkMurMurHash32(shifted.dropFirst()), 336249213)
    }

    func testCrc32IsZlibs() {
        let cases: [(Data, UInt32)] = [
            (Data(), 0),
            (Data("a".utf8), 0xe8b7be43),
            (Data("123456789".utf8), 0xcbf43926),
            (Data((0 ..< 256).map { UInt8($0) }), 0x29058c73),
            (Data("привет".utf8), 0x2e763e4e),
        ]
        for (data, expected) in cases {
            let value = data.withUnsafeBytes { tlkCrc32($0) }
            XCTAssertEqual(value, expected)
            let pointerValue = data.withUnsafeBytes { bytes -> UInt32 in
                guard let base = bytes.baseAddress else {
                    return 0
                }
                return tlkCrc32(base, count: bytes.count)
            }
            XCTAssertEqual(pointerValue, expected)
        }
    }

    func testSearchTransformedString() {
        XCTAssertEqual(tlkSearchTransformedString("café", replaceWithTransliterated: false, appendTransliterated: false), "cafe")
        XCTAssertEqual(tlkSearchTransformedString("привет", replaceWithTransliterated: false, appendTransliterated: false), "привет")
        XCTAssertEqual(tlkSearchTransformedString("привет", replaceWithTransliterated: true, appendTransliterated: false), "privet")
        XCTAssertEqual(tlkSearchTransformedString("привет", replaceWithTransliterated: false, appendTransliterated: true), "привет privet")
        XCTAssertEqual(tlkSearchTransformedString("Ёжик", replaceWithTransliterated: false, appendTransliterated: false), "Ежик")
        XCTAssertEqual(tlkSearchTransformedString("plain", replaceWithTransliterated: false, appendTransliterated: true), "plain plain")
    }
}
