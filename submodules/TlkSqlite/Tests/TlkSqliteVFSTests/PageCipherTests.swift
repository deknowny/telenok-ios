import XCTest
import CryptoKit
@testable import TlkSqliteVFS

final class PageCipherTests: XCTestCase {
    private let pageSize = TlkPageFormat.defaultPageSize
    private let reserved = TlkPageFormat.reservedBytes

    private func randomBytes(_ n: Int) -> Data {
        var d = Data(count: n)
        d.withUnsafeMutableBytes { _ = SecRandomCopyBytes(kSecRandomDefault, n, $0.baseAddress!) }
        return d
    }

    private func makeCipher(key: Data? = nil, salt: Data? = nil) -> TlkPageCipher {
        return TlkPageCipher(key: key ?? randomBytes(32), salt: salt ?? randomBytes(16))
    }

    /// A full plaintext page: payload region filled with recognizable content.
    private func makePage() -> [UInt8] {
        var page = [UInt8](repeating: 0, count: pageSize)
        for i in 0..<(pageSize - reserved) { page[i] = UInt8((i * 7 + 3) & 0xff) }
        return page
    }

    func testEncryptDecryptRoundTrip() throws {
        let cipher = makeCipher()
        let page = makePage()
        let enc = try cipher.encrypt(page: page, pageIndex: 0)
        XCTAssertEqual(enc.count, pageSize)
        let dec = try cipher.decrypt(page: enc, pageIndex: 0)
        // Payload region round-trips exactly.
        XCTAssertEqual(Array(dec[0..<cipher.payloadSize]), Array(page[0..<cipher.payloadSize]))
    }

    func testCiphertextDiffersFromPlaintext() throws {
        let cipher = makeCipher()
        let page = makePage()
        let enc = try cipher.encrypt(page: page, pageIndex: 3)
        // The content region must not be stored in the clear.
        XCTAssertNotEqual(Array(enc[0..<cipher.payloadSize]), Array(page[0..<cipher.payloadSize]))
    }

    func testNonceAndTagLiveInReservedArea() throws {
        let cipher = makeCipher()
        let page = makePage()
        let enc = try cipher.encrypt(page: page, pageIndex: 0)
        let nonceStart = cipher.payloadSize
        let nonce = Array(enc[nonceStart..<(nonceStart + TlkPageFormat.nonceSize)])
        let tag = Array(enc[(nonceStart + TlkPageFormat.nonceSize)..<(nonceStart + TlkPageFormat.nonceSize + TlkPageFormat.tagSize)])
        // Nonce + tag sit within the reserved tail and are (overwhelmingly) non-zero.
        XCTAssertEqual(nonce.count, 12)
        XCTAssertEqual(tag.count, 16)
        XCTAssertFalse(nonce.allSatisfy { $0 == 0 })
        XCTAssertFalse(tag.allSatisfy { $0 == 0 })
        // Decrypting this page must reconstruct the same nonce from the reserved area.
        let dec = try cipher.decrypt(page: enc, pageIndex: 0)
        XCTAssertEqual(dec.count, pageSize)
    }

    func testNonceIsFreshPerEncryption() throws {
        let cipher = makeCipher()
        let page = makePage()
        let a = try cipher.encrypt(page: page, pageIndex: 0)
        let b = try cipher.encrypt(page: page, pageIndex: 0)
        // Same page, same key, but a fresh random nonce → different bytes on disk.
        XCTAssertNotEqual(a, b)
    }

    func testWrongKeyFailsAuthentication() throws {
        let page = makePage()
        let enc = try makeCipher(key: randomBytes(32), salt: randomBytes(16)).encrypt(page: page, pageIndex: 0)
        let other = makeCipher(key: randomBytes(32), salt: randomBytes(16))
        XCTAssertThrowsError(try other.decrypt(page: enc, pageIndex: 0)) { error in
            XCTAssertEqual(error as? TlkPageCipherError, .authenticationFailed)
        }
    }

    func testTamperedCiphertextFails() throws {
        let cipher = makeCipher()
        var enc = try cipher.encrypt(page: makePage(), pageIndex: 0)
        enc[10] ^= 0xff
        XCTAssertThrowsError(try cipher.decrypt(page: enc, pageIndex: 0)) { error in
            XCTAssertEqual(error as? TlkPageCipherError, .authenticationFailed)
        }
    }

    func testPageIndexIsBound() throws {
        let cipher = makeCipher()
        let enc = try cipher.encrypt(page: makePage(), pageIndex: 5)
        // A page relocated to a different index fails authentication (AAD = page index).
        XCTAssertThrowsError(try cipher.decrypt(page: enc, pageIndex: 6)) { error in
            XCTAssertEqual(error as? TlkPageCipherError, .authenticationFailed)
        }
    }
}
