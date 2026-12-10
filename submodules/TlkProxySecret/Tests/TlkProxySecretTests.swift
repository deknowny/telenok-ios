import Foundation
import XCTest
import TlkProxySecret

/// The forms MtProtoKit's MTProxySecret accepted (MTApiEnvironment.m), checked on the host without it.
final class TlkProxySecretTests: XCTestCase {
    private let secretHex = "00112233445566778899aabbccddeeff"

    private var secretBytes: Data {
        return Data((0 ..< 16).map { UInt8($0 * 0x11) })
    }

    func testPlainHexRoundTrips() {
        let parsed = TlkProxySecret.parse(self.secretHex)
        XCTAssertEqual(parsed, .plain(self.secretBytes))
        XCTAssertEqual(parsed?.serialize(), self.secretBytes)
        XCTAssertEqual(parsed?.serializeToString(), self.secretHex)
    }

    func testUppercaseHexIsHex() {
        XCTAssertEqual(TlkProxySecret.parse(self.secretHex.uppercased()), .plain(self.secretBytes))
    }

    func testPaddedHexKeepsTheMarker() {
        let parsed = TlkProxySecret.parse("dd" + self.secretHex)
        XCTAssertEqual(parsed, .padded(self.secretBytes))
        XCTAssertEqual(parsed?.serialize().count, 17)
        XCTAssertEqual(parsed?.serializeToString(), "dd" + self.secretHex)
    }

    func testSeventeenBytesWithoutDdIsRejected() {
        XCTAssertNil(TlkProxySecret.parse("ee" + self.secretHex))
        XCTAssertNil(TlkProxySecret.parse("00" + self.secretHex))
    }

    func testFakeTLSHexAndUrlSafeBase64() {
        let domainHex = Data("example.com".utf8).map { String(format: "%02x", $0) }.joined()
        let parsed = TlkProxySecret.parse("ee" + self.secretHex + domainHex)
        XCTAssertEqual(parsed, .fakeTLS(secret: self.secretBytes, domain: "example.com"))
        guard let parsed else {
            return
        }
        let string = parsed.serializeToString()
        XCTAssertFalse(string.contains("="))
        XCTAssertFalse(string.contains("+"))
        XCTAssertFalse(string.contains("/"))
        XCTAssertEqual(TlkProxySecret.parse(string), parsed)
        XCTAssertEqual(TlkProxySecret.parseData(parsed.serialize()), parsed)
    }

    func testStandardBase64WithPadding() {
        let data = Data([0xee]) + self.secretBytes + Data("a.io".utf8)
        XCTAssertEqual(TlkProxySecret.parse(data.base64EncodedString()), .fakeTLS(secret: self.secretBytes, domain: "a.io"))
    }

    func testShortOrEmptyIsRejected() {
        XCTAssertNil(TlkProxySecret.parse(""))
        XCTAssertNil(TlkProxySecret.parse("00"))
        XCTAssertNil(TlkProxySecret.parseData(Data(repeating: 1, count: 15)))
    }

    func testFakeTLSWithBadUtf8DomainIsRejected() {
        XCTAssertNil(TlkProxySecret.parseData(Data([0xee]) + self.secretBytes + Data([0xff, 0xfe])))
    }
}
