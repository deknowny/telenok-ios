import Foundation
import XCTest

import TlkUtils

// Compressed inputs from Python's gzip/zlib modules, not from TlkUtils.
final class TlkGunzipTests: XCTestCase {
    private func bytes(_ hex: String) -> Data {
        var result = Data()
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)
            result.append(UInt8(hex[index ..< next], radix: 16)!)
            index = next
        }
        return result
    }

    private var zeros200k: Data {
        return self.bytes("1f8b08000000000000ffedc13101000000c2a0f54f6d067fa0" + String(repeating: "0", count: 386) + "80d7007b58e05c400d0300")
    }

    func testGzipAndZlib() {
        let gzip = self.bytes("1f8b08000000000000ff2b49cd49cdcbcf56282193060020569d5d40000000")
        XCTAssertEqual(tlkGunzip(gzip, sizeLimit: 0), Data(String(repeating: "telenok ", count: 8).utf8))
        let zlib = self.bytes("789cab562a53b25232d533d53352aa050017030329")
        XCTAssertEqual(tlkGunzip(zlib, sizeLimit: 1024), Data("{\"v\":\"5.5.2\"}".utf8))
        // A slice that does not start at index 0.
        let shifted = Data([0]) + gzip
        XCTAssertEqual(tlkGunzip(shifted.dropFirst(), sizeLimit: 0), Data(String(repeating: "telenok ", count: 8).utf8))
    }

    func testLargeOutputAndLimit() {
        XCTAssertEqual(self.zeros200k.count, 229)
        XCTAssertEqual(tlkGunzip(self.zeros200k, sizeLimit: 0), Data(count: 200000))
        XCTAssertEqual(tlkGunzip(self.zeros200k, sizeLimit: 1024 * 1024), Data(count: 200000))
        XCTAssertNil(tlkGunzip(self.zeros200k, sizeLimit: 1000))
    }

    func testNotCompressedOrDamaged() {
        XCTAssertNil(tlkGunzip(Data(), sizeLimit: 0))
        XCTAssertNil(tlkGunzip(Data("{\"v\":1}".utf8), sizeLimit: 0))
        let gzip = self.bytes("1f8b08000000000000ff2b49cd49cdcbcf56282193060020569d5d40000000")
        XCTAssertNil(tlkGunzip(gzip.prefix(20), sizeLimit: 0))
    }
}
