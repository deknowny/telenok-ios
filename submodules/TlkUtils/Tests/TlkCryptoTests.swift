import Foundation
import XCTest

import TlkUtils

// Digests from Python's hashlib, the AES-256-CBC block from `openssl enc -aes-256-cbc -nopad` — not from TlkUtils.
final class TlkCryptoTests: XCTestCase {
    private func hex(_ data: Data) -> String {
        return data.map { String(format: "%02x", $0) }.joined()
    }

    private func digests(_ data: Data) -> [String] {
        return data.withUnsafeBytes { bytes -> [String] in
            let base = bytes.baseAddress ?? UnsafeRawPointer(bitPattern: 1)!
            return [
                self.hex(tlkMD5(base, count: bytes.count)),
                self.hex(tlkSHA1(base, count: bytes.count)),
                self.hex(tlkSHA256(base, count: bytes.count)),
                self.hex(tlkSHA512(base, count: bytes.count)),
            ]
        }
    }

    func testDigests() {
        let empty = self.digests(Data())
        XCTAssertEqual(empty[0], "d41d8cd98f00b204e9800998ecf8427e")
        XCTAssertTrue(empty[1].hasPrefix("da39a3ee5e6b4b0d"))
        XCTAssertTrue(empty[2].hasPrefix("e3b0c44298fc1c14"))
        XCTAssertTrue(empty[3].hasPrefix("cf83e1357eefb8bd"))

        let abc = self.digests(Data("abc".utf8))
        XCTAssertEqual(abc[0], "900150983cd24fb0d6963f7d28e17f72")
        XCTAssertTrue(abc[1].hasPrefix("a9993e364706816a"))
        XCTAssertTrue(abc[2].hasPrefix("ba7816bf8f01cfea"))
        XCTAssertTrue(abc[3].hasPrefix("ddaf35a193617aba"))

        let range = self.digests(Data((0 ..< 200).map { UInt8($0) }))
        XCTAssertEqual(range[0], "fb7001d34b8e82c9b579be5005d5b0a5")
        XCTAssertEqual(range[1].count, 40)
        XCTAssertEqual(range[3].count, 128)
    }

    func testIncrementalMD5InPartsIsTheWholeOne() {
        let data = Data((0 ..< 200).map { UInt8($0) })
        let md5 = TlkIncrementalMD5()
        data.withUnsafeBytes { bytes in
            md5.update(bytes.baseAddress!, count: 64)
            md5.update(bytes.baseAddress!.advanced(by: 64), count: 100)
        }
        md5.update(data.subdata(in: 164 ..< 200))
        XCTAssertEqual(self.hex(md5.complete()), "fb7001d34b8e82c9b579be5005d5b0a5")
    }

    func testAES256CBC() {
        let key = Data((0 ..< 32).map { UInt8($0) })
        let iv = Data((0 ..< 16).map { UInt8(0xf0 + $0) })
        let plain = Data("0123456789abcdef0123456789abcdef".utf8)
        let cipher = tlkAES256CBC(encrypt: true, key: key, iv: iv, data: plain)
        XCTAssertEqual(cipher.map(self.hex), "cd951146cc74046a56c93a30e4a7cd504382b0cfb2b1dcfebeb9914799e6e32b")
        XCTAssertEqual(cipher.flatMap { tlkAES256CBC(encrypt: false, key: key, iv: iv, data: $0) }, plain)

        XCTAssertNil(tlkAES256CBC(encrypt: true, key: key.prefix(16), iv: iv, data: plain))
        XCTAssertNil(tlkAES256CBC(encrypt: true, key: key, iv: iv.prefix(8), data: plain))
        XCTAssertNil(tlkAES256CBC(encrypt: true, key: key, iv: iv, data: plain.prefix(20)))
    }
}
