import Foundation
import XCTest
import TlkAccess
@testable import TlkWireCrypto

private func hex(_ string: String) -> Data {
    var out = Data()
    var index = string.startIndex
    while index < string.endIndex {
        let next = string.index(index, offsetBy: 2)
        out.append(UInt8(string[index ..< next], radix: 16)!)
        index = next
    }
    return out
}

private func bytes(_ count: Int, _ f: (Int) -> Int) -> Data {
    return Data((0 ..< count).map { UInt8(truncatingIfNeeded: f($0)) })
}

/// Expected values: FIPS 180 ("abc"), Python's hashlib for PBKDF2-SHA512, OpenSSL's igetest vector and IGE over
/// `openssl enc -aes-256-ecb`, NIST SP 800-38A F.5.5 and `openssl enc -aes-256-ctr`, Python's pow/gzip/zlib. None is
/// computed by this module.
final class TlkWireCryptoTests: XCTestCase {
    // MARK: Hashes

    func testHashes() {
        XCTAssertEqual(TlkWireHash.sha1(Data("abc".utf8)), hex("a9993e364706816aba3e25717850c26c9cd0d89d"))
        XCTAssertEqual(TlkWireHash.sha256(Data("abc".utf8)), hex("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"))
    }

    func testPBKDF2LikeMTPBKDF2() {
        XCTAssertEqual(
            TlkWireHash.pbkdf2SHA512(Data("password".utf8), salt: Data("salt".utf8), rounds: 2),
            hex("e1d9c16aa681708a45f5c7c4e215ceb66e011a2e9f0040713f18aefdb866d53cf76cab2868a39b9f7840edce4fef5a82be67335c77a6068e04112754f27ccf4e")
        )
        // MTPBKDF2 refuses fewer than two rounds.
        XCTAssertNil(TlkWireHash.pbkdf2SHA512(Data("password".utf8), salt: Data("salt".utf8), rounds: 1))
    }

    // MARK: IGE

    func testIGEOpenSSLVector() {
        let key = bytes(16) { $0 }
        let iv = bytes(32) { $0 }
        let cipher = TlkWireAES.igeEncrypt(Data(count: 32), key: key, iv: iv)
        XCTAssertEqual(cipher, hex("1a8519a6557be652e9da8e43da4ef4453cf456b4ca488aa383c79c98b34797cb"))
        XCTAssertEqual(TlkWireAES.igeDecrypt(cipher!, key: key, iv: iv), Data(count: 32))
    }

    private let key256 = bytes(32) { $0 }
    private let iv256 = bytes(32) { 32 + $0 }
    private let plain64 = bytes(64) { ($0 * 7) % 256 }
    private let cipher64 = hex("cc0c5d515adb2aaaae819c8bbd2731cf61b0d03bea09707d9ff68ee10dd151ad0298448342333558988043fdead0e3d8451fd4df8eaf9d97b6659f82bdec1fbe")
    private let ivAfter64 = hex("451fd4df8eaf9d97b6659f82bdec1fbe50575e656c737a81888f969da4abb2b9")

    func testIGE256BothWays() {
        XCTAssertEqual(TlkWireAES.igeEncrypt(self.plain64, key: self.key256, iv: self.iv256), self.cipher64)
        XCTAssertEqual(TlkWireAES.igeDecrypt(self.cipher64, key: self.key256, iv: self.iv256), self.plain64)
    }

    /// The file and upload paths: two parts in place, the IV carried from the first to the second.
    func testIGEInPlaceCarriesTheIV() {
        var buffer = [UInt8](self.plain64)
        var iv = [UInt8](self.iv256)
        buffer.withUnsafeMutableBytes { data in
            iv.withUnsafeMutableBytes { ivBytes in
                XCTAssertTrue(TlkWireAES.igeInPlace(data.baseAddress!, length: 32, key: self.key256, iv: ivBytes.baseAddress!, encrypt: true))
                XCTAssertTrue(TlkWireAES.igeInPlace(data.baseAddress! + 32, length: 32, key: self.key256, iv: ivBytes.baseAddress!, encrypt: true))
            }
        }
        XCTAssertEqual(Data(buffer), self.cipher64)
        XCTAssertEqual(Data(iv), self.ivAfter64)

        var back = [UInt8](self.cipher64)
        var decryptIV = [UInt8](self.iv256)
        back.withUnsafeMutableBytes { data in
            decryptIV.withUnsafeMutableBytes { ivBytes in
                XCTAssertTrue(TlkWireAES.igeInPlace(data.baseAddress!, length: 64, key: self.key256, iv: ivBytes.baseAddress!, encrypt: false))
            }
        }
        XCTAssertEqual(Data(back), self.plain64)
    }

    /// Unaligned buffers (an NSData subrange) work like aligned ones.
    func testIGEUnaligned() {
        var buffer = [UInt8](repeating: 0, count: 65)
        for index in 0 ..< 64 {
            buffer[index + 1] = self.plain64[index]
        }
        var iv = [UInt8](self.iv256)
        buffer.withUnsafeMutableBytes { data in
            iv.withUnsafeMutableBytes { ivBytes in
                XCTAssertTrue(TlkWireAES.igeInPlace(data.baseAddress! + 1, length: 64, key: self.key256, iv: ivBytes.baseAddress!, encrypt: true))
            }
        }
        XCTAssertEqual(Data(buffer[1...]), self.cipher64)
    }

    /// Fails closed: a length that is not whole blocks zeroes the output and keeps the IV.
    func testIGEFailsClosed() {
        XCTAssertNil(TlkWireAES.igeEncrypt(Data(count: 20), key: self.key256, iv: self.iv256))
        XCTAssertNil(TlkWireAES.igeEncrypt(Data(count: 32), key: Data(count: 5), iv: self.iv256))
        var buffer = [UInt8](repeating: 0xaa, count: 20)
        var iv = [UInt8](self.iv256)
        buffer.withUnsafeMutableBytes { data in
            iv.withUnsafeMutableBytes { ivBytes in
                XCTAssertFalse(TlkWireAES.igeInPlace(data.baseAddress!, length: 20, key: self.key256, iv: ivBytes.baseAddress!, encrypt: false))
            }
        }
        XCTAssertEqual(buffer, [UInt8](repeating: 0, count: 20))
        XCTAssertEqual(Data(iv), self.iv256)
        XCTAssertEqual(TlkWireAES.igeEncrypt(Data(), key: self.key256, iv: self.iv256), Data())
    }

    // MARK: CTR

    func testCTRNISTVector() {
        let key = hex("603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4")
        let iv = hex("f0f1f2f3f4f5f6f7f8f9fafbfcfdfeff")
        let plain = hex("6bc1bee22e409f96e93d7e117393172aae2d8a571e03ac9c9eb76fac45af8e51")
        XCTAssertEqual(TlkWireAES.ctr(plain, key: key, iv: iv), hex("601ec313775789a5b7a7f504bbf3d228f443e3ca4d62b59aca84e990cacaf5c5"))
    }

    /// The counter carries across its low 64 bits, and a partial last block uses the head of its keystream.
    func testCTRCarryAndPartialBlock() {
        let iv = bytes(8) { $0 } + Data(repeating: 0xff, count: 8)
        let plain = bytes(40) { ($0 * 13) % 256 }
        let cipher = TlkWireAES.ctr(plain, key: self.key256, iv: iv)
        XCTAssertEqual(cipher, hex("227d9a5d2069444d340aeba16e02e451abacc2cfe779731de974e3c5c3137e2c54d211a0729ffd6c"))
        XCTAssertEqual(TlkWireAES.ctr(cipher!, key: self.key256, iv: iv), plain)
        var counter = [UInt8](repeating: 0xff, count: 16)
        TlkWireAES.increment128(&counter)
        XCTAssertEqual(counter, [UInt8](repeating: 0, count: 16))
        XCTAssertNil(TlkWireAES.ctr(plain, key: Data(count: 16), iv: iv))
    }

    // MARK: DH

    private let telegramPrime = TlkWireDH.telegramPrime

    func testCheckModOnTelegramsPrime() {
        // p mod 8 = 3, mod 3 = 2, mod 5 = 3, mod 24 = 11, mod 7 = 6.
        XCTAssertFalse(TlkWireDH.checkMod(p: self.telegramPrime, g: 2))
        XCTAssertTrue(TlkWireDH.checkMod(p: self.telegramPrime, g: 3))
        XCTAssertTrue(TlkWireDH.checkMod(p: self.telegramPrime, g: 4))
        XCTAssertFalse(TlkWireDH.checkMod(p: self.telegramPrime, g: 5))
        XCTAssertFalse(TlkWireDH.checkMod(p: self.telegramPrime, g: 6))
        XCTAssertTrue(TlkWireDH.checkMod(p: self.telegramPrime, g: 7))
        XCTAssertFalse(TlkWireDH.checkMod(p: self.telegramPrime, g: 8))
        XCTAssertTrue(TlkWireDH.isSafeG(3))
        XCTAssertFalse(TlkWireDH.isSafeG(1))
        XCTAssertFalse(TlkWireDH.isSafeG(8))
    }

    func testSafePrime() {
        XCTAssertTrue(TlkWireDH.isSafePrime(self.telegramPrime))
        var even = self.telegramPrime
        even[even.count - 1] &+= 1
        XCTAssertFalse(TlkWireDH.isSafePrime(even))
        XCTAssertFalse(TlkWireDH.isSafePrime(self.telegramPrime.prefix(255)))
        var low = self.telegramPrime
        low[0] = 0x47
        XCTAssertFalse(TlkWireDH.isSafePrime(low))
    }

    /// The Miller–Rabin path itself, on numbers the shortcut does not cover.
    func testProbablePrime() {
        let p = TlkBigUInt(bigEndian: self.telegramPrime)
        XCTAssertTrue(TlkWireDH.isProbablePrime(p, rounds: 4))
        XCTAssertTrue(TlkWireDH.isProbablePrime(TlkWireDH.shiftedRight(TlkBigUInt.subtracting(p, .one)!, by: 1), rounds: 4))
        // A product of two large primes has no small factor: only Miller–Rabin rejects it.
        let q = TlkWireDH.shiftedRight(TlkBigUInt.subtracting(p, .one)!, by: 1)
        XCTAssertFalse(TlkWireDH.isProbablePrime(p * q, rounds: 4))
        // 561 is a Carmichael number; 65537 and 2^61 - 1 are prime.
        XCTAssertFalse(TlkWireDH.isProbablePrime(TlkBigUInt(561), rounds: 16))
        XCTAssertTrue(TlkWireDH.isProbablePrime(TlkBigUInt(65537), rounds: 16))
        XCTAssertTrue(TlkWireDH.isProbablePrime(TlkBigUInt((1 << 61) - 1), rounds: 16))
        XCTAssertFalse(TlkWireDH.isProbablePrime(TlkBigUInt(1), rounds: 4))
        XCTAssertTrue(TlkWireDH.isProbablePrime(TlkBigUInt(2), rounds: 4))
    }

    func testPowerLikeMTExp() {
        XCTAssertEqual(TlkWireDH.power(base: Data([4]), exponent: Data([13]), modulus: Data([0x01, 0xf1])), Data([0x01, 0xbd]))
        let a = bytes(256) { ($0 * 31 + 5) % 256 }
        let ga = TlkWireDH.power(base: Data([3]), exponent: a, modulus: self.telegramPrime)
        XCTAssertEqual(ga, hex("905384194a0fe56e82f043ab054574d9bdc7d8aabd768a272e926eeffe59492b2320513cfb936d4b8f1da63ab8a041ed9e54cc7a250902ceb31149f36e80985e4c5950336e7a3cb99ae1748eb573d6bce4f5170bc6ee662eee01d371043555e073f0895b886709bc4f1dab3ba34780e1681da56e846f326397940ef64f4db8d90250562d543203d8f1abde9b944a4dccde70cca4727cc4b873df8cf680a76d30686c0b8c6c3e42ba3c813b0cb16fa6c94bdc5b4eb3b969d45a5a3a7c428fc6f54a4c306c9050160f96564f0a73a48b9e29585b8c6659f7ffad7cb2b04fc25655fd90a4146e0216f4f623369f2f83512b0d660dd88534e8f8fc4f7c732401f93b"))
        XCTAssertTrue(TlkWireDH.isSafeGAOrB(ga!, p: self.telegramPrime))
        // BN_bn2bin writes zero as no bytes.
        XCTAssertEqual(TlkWireDH.power(base: Data([7]), exponent: Data([1]), modulus: Data([7])), Data())
        XCTAssertNil(TlkWireDH.power(base: Data([3]), exponent: Data([2]), modulus: Data([8])))
    }

    func testGAOrBBounds() {
        let p = self.telegramPrime
        let bound = TlkWireDH.powerOfTwo(2048 - 64)
        XCTAssertFalse(TlkWireDH.isSafeGAOrB(Data([1]), p: p))
        XCTAssertFalse(TlkWireDH.isSafeGAOrB(bound.bigEndianBytes, p: p))
        XCTAssertTrue(TlkWireDH.isSafeGAOrB((bound + .one).bigEndianBytes, p: p))
        let upper = TlkBigUInt.subtracting(TlkBigUInt(bigEndian: p), bound)!
        XCTAssertFalse(TlkWireDH.isSafeGAOrB(upper.bigEndianBytes, p: p))
        XCTAssertTrue(TlkWireDH.isSafeGAOrB(TlkBigUInt.subtracting(upper, .one)!.bigEndianBytes, p: p))
        XCTAssertFalse(TlkWireDH.isSafeGAOrB(p, p: p))
    }

    func testSafeB() {
        XCTAssertFalse(TlkWireDH.isSafeB(Data(), p: self.telegramPrime))
        XCTAssertFalse(TlkWireDH.isSafeB(Data([0, 0]), p: self.telegramPrime))
        XCTAssertTrue(TlkWireDH.isSafeB(Data([1]), p: self.telegramPrime))
        XCTAssertFalse(TlkWireDH.isSafeB(self.telegramPrime, p: self.telegramPrime))
    }

    func testSmallRemainderAndShift() {
        let value = TlkBigUInt(limbs: [0x0123_4567_89ab_cdef, 0xfedc_ba98_7654_3210])
        XCTAssertEqual(TlkWireDH.smallRemainder(value, 1_000_003), value.remainder(dividingBy: TlkBigUInt(1_000_003))!.limbs.first ?? 0)
        XCTAssertEqual(TlkWireDH.shiftedRight(value, by: 4).limbs, [0x0012_3456_789a_bcde, 0x0fed_cba9_8765_4321])
        XCTAssertEqual(TlkWireDH.shiftedRight(value, by: 64).limbs, [0xfedc_ba98_7654_3210])
        XCTAssertEqual(TlkWireDH.shiftedRight(value, by: 128).limbs, [])
    }

    // MARK: Gzip

    func testGzipReadsGzipAndZlib() {
        let html = Data("<p>Hi</p>".utf8)
        XCTAssertEqual(TlkWireGzip.decompress(hex("1f8b08000000000000ffb329b0f3c8b4d12fb0030053d79b6a09000000")), html)
        XCTAssertEqual(TlkWireGzip.decompress(hex("78dab329b0f3c8b4d12fb003000daf02b5")), html)
    }

    func testGzipRoundTripAndLimits() {
        let big = Data((0 ..< 200_000).map { UInt8(truncatingIfNeeded: $0 * 31 / 7) })
        let packed = TlkWireGzip.compress(big)!
        XCTAssertEqual(packed.prefix(2), Data([0x1f, 0x8b]))
        XCTAssertEqual(TlkWireGzip.decompress(packed), big)
        XCTAssertNil(TlkWireGzip.decompress(packed, maxOutputLength: 100_000))
        XCTAssertNil(TlkWireGzip.decompress(packed.prefix(packed.count / 2)))
        XCTAssertNil(TlkWireGzip.decompress(Data()))
        XCTAssertEqual(TlkWireGzip.compress(Data()), Data())
    }

    // MARK: SRP arithmetic

    func testSRPArithmeticLikeMtProtoKit() {
        // BN_mod_sub's result is in [0, m): (5 - 9) mod 7 = 3.
        XCTAssertEqual(TlkWireDH.modSub(Data([5]), Data([9]), modulus: Data([7])), Data([3]))
        XCTAssertEqual(TlkWireDH.modSub(Data([9]), Data([5]), modulus: Data([7])), Data([4]))
        XCTAssertEqual(TlkWireDH.modSub(Data([5]), Data([5]), modulus: Data([7])), Data())
        XCTAssertEqual(TlkWireDH.modMul(Data([6]), Data([5]), modulus: Data([7])), Data([2]))
        XCTAssertNil(TlkWireDH.modMul(Data([6]), Data([5]), modulus: Data()))
        XCTAssertEqual(TlkWireDH.mul(Data([1, 0]), Data([1, 0])), Data([1, 0, 0]))
        XCTAssertEqual(TlkWireDH.add(Data([0xff]), Data([0x01])), Data([1, 0]))
        XCTAssertTrue(TlkWireDH.isZero(Data([0, 0])))
        XCTAssertTrue(TlkWireDH.isZero(Data()))
        XCTAssertFalse(TlkWireDH.isZero(Data([0, 1])))
    }
}

final class TlkRpcErrorTests: XCTestCase {
    // The same reading as MtProtoKit's MTRpcError: code, text, "%d: %@" description; a nil text is "" (step 2b).
    func testCodeTextAndDescription() {
        let error = TlkRpcError(errorCode: 420, errorDescription: "FLOOD_WAIT_17")
        XCTAssertEqual(error.errorCode, 420)
        XCTAssertEqual(error.errorDescription ?? "", "FLOOD_WAIT_17")
        XCTAssertTrue(error.errorDescription.hasPrefix("FLOOD_WAIT_"))
        XCTAssertEqual(error.description, "420: FLOOD_WAIT_17")
    }

    func testNilTextBecomesEmpty() {
        let text: String? = nil
        let error = TlkRpcError(errorCode: 500, errorDescription: text)
        XCTAssertEqual(error.errorDescription ?? "x", "")
        XCTAssertEqual(error.description, "500: ")
    }
}
