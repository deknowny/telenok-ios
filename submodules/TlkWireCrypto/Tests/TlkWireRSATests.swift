import Foundation
import XCTest
import TlkAccess
@testable import TlkWireCrypto

// RSA on TlkBigUInt (TlkWireRSA.swift). The OAEP vectors came from Python's integers and hashlib
// (the former telenok-scripts/crypto/bignum-vectors.py), the fingerprint from hashlib over the TL bytes.

private func rsaHex(_ string: String) -> Data {
    var out = Data()
    var index = string.startIndex
    while index < string.endIndex {
        let next = string.index(index, offsetBy: 2)
        out.append(UInt8(string[index ..< next], radix: 16)!)
        index = next
    }
    return out
}

private let telegramRsaN = "cabfb5f117b1da886d572f2cae818f0705c3dc33a82824a98c3a98a17802a81ee2a259f87830857ce05495f5d412f33f7e7282a45e3a56401fb656f856e3c3790492fd9c596041aa1dacb096ba159d71c88e0aa8c6201dd7ddb1446adeb9721a50a9a4c2533d2480fd592da352c4e9cd0f752fc3043cb27fe33ac1c19b9af16e5f102c020a1d9cf46e48cf3066fa8b4c4bf60ac26475a25cd10b2124c801235d6a8123d16dbf9786f26d15901cce1bae7958861dc95d077c32bf35672f1aa6b4c3f9eb88c0fa9838ca3abc9a9b0d0e3fd42e62030dd02f71316f72f1298fe21f763805a87536206358590b176fe9cb395275bdf8f5af4be5886e487e19a598c7"
private let telegramRsaE = "10001"
private let oaepVectors = [
    (message: "", seed: "35456dbd0c7e6387c1bb47785d6c551d4a980651", cipher: "73939bd43f8fdfe91591b6cc348cd9135614cbc97e65f1685d6ca2fbf95b452c3d74e3782f2f8e32c22ae549e8efcf8e26a76d49cde96b23b45c5c147dbade147249b9d036a26527bfde1f735880d96f21793bc9129dc9132f12329c7428e1d4f70e1d2867797a8c47f5b787b4baef57f79c36c554e46ca70e1bd54ecc84dd9faa9d582bd4da58b21ab68bf7f566043711faa5e21b322058e4c90923ac4639cf30e95923577fb2c105a9d624675867c3eb0f606b583efde7c9cf4e14430df13c4b780753e6058dfe3624b1caa68c071dbbb589117f13043a9c9299295fe0aae2046691ee382e4f09fed9587f3f2284b8fc2a0194225849f3c8f1b597b6712caa"),
    (message: "4e", seed: "9d261db6c4c5b92b6a2ceabbbc4e6add833cd6e4", cipher: "772893529e09616802a6f168db1ef131c8d59beda7880031b86963e4d02cb3fe2c6d074e10c5079f8ca58fb163f0813f22e39fa239a55f0efd75bbe9d509b2b17c47d4b7b8754f02cd0e0e6475a2fd67577a2c7429962e837810e6bbf424d08ed5f4f76b3444bc024f46f3c45117c3f9ad595f48eef3bdef18c43f0b7355d8f1b9c70fc9d83a628557a620db5d26161edc991509312dd1791afcbe622466211e4c01a102be740f48d0f63bbeda28ec224e1352604378677006f825c8d7b3c3062e9f9bcb46427a6b2e78996aa083257481f5cdb9c86f43799b2d8046aacee12a1b8565f4f83b377155b90e9f332a85b9b89ef2d221cdd6a3e00fde4e121b89dd"),
    (message: "d00ab5ad7f9a2686a960c86b33dfb072f14e8c68ef12291de2966860777b195e", seed: "f8c6e65fc05291866c950c662572a6eddd14e0bc", cipher: "03231dfc5a57016c89e8533263788bc5b5ea03a8fa045b16c098474f8f367f58e739e6cb86a173c72582d2845982b05b9a13270148f8badd1dbf595fe87b8c4833956d3facb7e07286719cdf4ff610256d7b61169cd875be5b7124462be8761b95a6c1be23b324656d503589007ac478dddf7deedd0e700efe446c56f9a11f247ccf3b862342e8e140f4df6bcd5de2ea4b83e7d0ce9d588d494980a00a526bc9f4273442e5676890ced1f8d1847968fb4fa48c3a35d07e07742c5c232bf3cede1cf0421cbbf1544916b7cf68b2d7bd20453cea9c9b835c028e1c9093ffbc544d6de6934cda157da758515823af7925d239afb46f41eb603e7e3913046bac7c62"),
    (message: "5aade025531ea2c8efa8a42296dc57dee8f20ba547541b82f7366aaa636c8345141d5d290c08488e4a711d39098cadd2b4e18269c5b09af7d3cd0bea9fb797b64a524e71512e7761d5b949e86b07e816146b51d50fb9b58ce0bdc31324d2adea8796e7b5ec8573057de37847008d3d4ad3699afc956ebc9a8b3029131e54d3d2bbfabe0a884bd1627ae0b84ec00cbda549fd798326c52e3afadfb4e35e4606c8b746fb149338ccafd2e0ce151705716088aaf0e8d784961da4ca3edc48b42adf9c13778968ffea686ed4d841d1cb7ae35113923818c9", seed: "ad4833176d599ffeaa2f5fa0db2fd8503581a34d", cipher: "2de184a6ea0e010588f0a8280be9cd61a3538d5ac5c7b72a50ed3462ad079a103beb7ae4f224657e079bc32e07c725707f76d74ccc3d8b744e12880543593decbd2fc20234b8493cff3f2260bfd9e64ed8984f9cbc35b13d8fdf1b54ef5f96a6d70ef49e80439b351c28740d2405ed7cc70c74f7458bf5037a0a9bbf3aa9e8c0fb2bf08a3da40f950385eee5b012b858f1e03fd5ac43f5f1a50ed757a2c1a78831202a84ac292a60518a4eda806fa9f322a714ed034f11b7591eadad2cb97a32425853984babda4a2b5c660a6a48be14d451f445dc565e9f74aec56ad01cc107e064ca1913e9348e74ec08d7c87bf7760f3caf6d1adf881743881baaa5ddf86a")
]

final class TlkWireRSATests: XCTestCase {
    private let pem = """
        -----BEGIN RSA PUBLIC KEY-----
        MIIBCgKCAQEAyr+18Rex2ohtVy8sroGPBwXD3DOoKCSpjDqYoXgCqB7ioln4eDCF
        fOBUlfXUEvM/fnKCpF46VkAftlb4VuPDeQSS/ZxZYEGqHaywlroVnXHIjgqoxiAd
        192xRGreuXIaUKmkwlM9JID9WS2jUsTpzQ91L8MEPLJ/4zrBwZua8W5fECwCCh2c
        9G5IzzBm+otMS/YKwmR1olzRCyEkyAEjXWqBI9Ftv5eG8m0VkBzOG655WIYdyV0H
        fDK/NWcvGqa0w/nriMD6mDjKOryamw0OP9QuYgMN0C9xMW9y8SmP4h92OAWodTYg
        Y1hZCxdv6cs5UnW9+PWvS+WIbkh+GaWYxwIDAQAB
        -----END RSA PUBLIC KEY-----
        """

    func testPemParsesToTheKey() {
        let key = TlkRsaPublicKey(pem: self.pem)
        XCTAssertEqual(key?.n, TlkBigUInt(bigEndian: rsaHex(telegramRsaN)))
        XCTAssertEqual(key?.e, TlkBigUInt(bigEndian: rsaHex("010001")))
        XCTAssertEqual(key?.size, 256)
        XCTAssertNil(TlkRsaPublicKey(pem: self.pem.replacingOccurrences(of: "RSA PUBLIC KEY", with: "PUBLIC KEY")))
        XCTAssertNil(TlkRsaPublicKey(pem: "-----BEGIN RSA PUBLIC KEY-----\nAAAA\n-----END RSA PUBLIC KEY-----"))
        XCTAssertNil(TlkRsaPublicKey(pem: ""))
    }

    func testSpkiPemIsTheSameKey() {
        let spki = """
        -----BEGIN PUBLIC KEY-----
        MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyr+18Rex2ohtVy8sroGP
        BwXD3DOoKCSpjDqYoXgCqB7ioln4eDCFfOBUlfXUEvM/fnKCpF46VkAftlb4VuPD
        eQSS/ZxZYEGqHaywlroVnXHIjgqoxiAd192xRGreuXIaUKmkwlM9JID9WS2jUsTp
        zQ91L8MEPLJ/4zrBwZua8W5fECwCCh2c9G5IzzBm+otMS/YKwmR1olzRCyEkyAEj
        XWqBI9Ftv5eG8m0VkBzOG655WIYdyV0HfDK/NWcvGqa0w/nriMD6mDjKOryamw0O
        P9QuYgMN0C9xMW9y8SmP4h92OAWodTYgY1hZCxdv6cs5UnW9+PWvS+WIbkh+GaWY
        xwIDAQAB
        -----END PUBLIC KEY-----
        """
        XCTAssertNil(TlkRsaPublicKey(pem: spki))
        XCTAssertEqual(TlkRsaPublicKey(anyPem: spki), TlkRsaPublicKey(pem: self.pem))
        XCTAssertEqual(TlkRsaPublicKey(anyPem: self.pem), TlkRsaPublicKey(pem: self.pem))
        XCTAssertNil(TlkRsaPublicKey(anyPem: self.pem.replacingOccurrences(of: "RSA PUBLIC KEY", with: "PUBLIC KEY")))
    }

    func testFingerprintMatchesPython() {
        XCTAssertEqual(TlkRsaPublicKey(pem: self.pem)?.fingerprint, 0x6f3a701151477715)
    }

    func testTLBytesLongForm() {
        var buffer = Data()
        tlkAppendTLBytes(Data(count: 256), to: &buffer)
        XCTAssertEqual(buffer.count, 260)
        XCTAssertEqual([UInt8](buffer.prefix(4)), [0xfe, 0x00, 0x01, 0x00])
        buffer = Data()
        tlkAppendTLBytes(Data([1, 0, 1]), to: &buffer)
        XCTAssertEqual([UInt8](buffer), [3, 1, 0, 1])
    }

    func testOaepSha1MatchesReference() {
        let key = TlkRsaPublicKey(n: TlkBigUInt(bigEndian: rsaHex(telegramRsaN)), e: TlkBigUInt(bigEndian: rsaHex("010001")))
        for vector in oaepVectors {
            XCTAssertEqual(key.encryptOAEPSHA1(rsaHex(vector.message), seed: rsaHex(vector.seed)), rsaHex(vector.cipher))
        }
        // 256-byte key: at most 256 - 42 = 214 bytes of message.
        XCTAssertNil(key.encryptOAEPSHA1(Data(count: 215)))
        XCTAssertEqual(key.encryptOAEPSHA1(Data(count: 214))?.count, 256)
        XCTAssertNotEqual(key.encryptOAEPSHA1(Data([1])), key.encryptOAEPSHA1(Data([1])))
    }
}
