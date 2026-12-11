import XCTest
import TlkAccess

private func hex(_ text: String) -> Data {
    var out = [UInt8]()
    var iterator = text.makeIterator()
    while let high = iterator.next(), let low = iterator.next() {
        out.append(UInt8(String([high, low]), radix: 16)!)
    }
    return Data(out)
}

private func hexString(_ data: Data) -> String {
    return data.map { String(format: "%02x", $0) }.joined()
}

private func padded(_ bytes: [UInt8]) -> Data {
    return Data(count: 256 - bytes.count) + Data(bytes)
}

/// Big numbers, AES-IGE and SRP-2048 against independent vectors (Python's integers, OpenSSL, grammers/mthell).
final class TlkCryptoTests: XCTestCase {
    // MARK: Big numbers (expected values: Python)

    func testBigNumbersRoundTripBytes() {
        let value = TlkBigUInt(bigEndian: hex("000102030405060708090a0b0c0d0e0f10"))
        XCTAssertEqual(hexString(value.bigEndianBytes), "0102030405060708090a0b0c0d0e0f10")
        XCTAssertEqual(value.bitWidth, 121)
        XCTAssertEqual(value.bigEndianBytes(width: 20).map(hexString), "000000000102030405060708090a0b0c0d0e0f10")
        XCTAssertNil(value.bigEndianBytes(width: 15))
        XCTAssertTrue(TlkBigUInt(bigEndian: Data([0, 0])).isZero)
        XCTAssertEqual(TlkBigUInt.zero.bigEndianBytes, Data())
    }

    func testBigNumbersArithmetic() {
        let a = TlkBigUInt(bigEndian: hex(String(repeating: "f", count: 100)))
        let b = TlkBigUInt(bigEndian: hex("0" + String(repeating: "123456789abcdef", count: 9)))
        XCTAssertEqual(
            hexString((a * b).bigEndianBytes),
            "0123456789abcdef123456789abcdef123456789abcdef123456789abcdef123456789abcdef123456789abcdef123456789aaaaa9aaaaaaaaabaaaa9aaaaaaaaabaaaa99876543210edcba9876543210edcba9876543210edcba9876543210edcba9876543210edcba9876543210edcba9876543211"
        )
        XCTAssertEqual(TlkBigUInt.subtracting(a * b + a, a), a * b)
        XCTAssertNil(TlkBigUInt.subtracting(a, a * b))
        XCTAssertEqual(TlkBigUInt(UInt64.max) + TlkBigUInt(1), TlkBigUInt(limbs: [0, 1]))
        XCTAssertTrue(TlkBigUInt(5) < TlkBigUInt(limbs: [0, 1]))
    }

    func testRemainderOfAWideNumber() {
        let x = TlkBigUInt(bigEndian: hex(String(repeating: "9a", count: 375)))
        let p = TlkBigUInt(bigEndian: TlkSRP.telegramPrime)
        XCTAssertEqual(x.bitWidth, 3000)
        XCTAssertEqual(
            hexString(x.remainder(dividingBy: p)!.bigEndianBytes),
            "2515192e7061b4eb87946b2b29ce87a38a87d31f369424dd7d2b1ebb0bd563388f58c7ccd52c68d02d58c242c78e7e8a36441a8e30ea08965058ac1277128d30fb24e0301ab08919ecb0a3aaff47801e9c3ee99498c2b6f85a44b2da54b9d0e15a285f09e4474896ef3406f2fe8d38ecae6b506d07d55b054e05dbf772c4c8d8d57c03c53ca899e43decf52a9a4f40b582065da99e59484060b6cd49fc73e550f707a2e97ffeea26a23070f92ab101e3f68ddb8e07fb341e027e8c284168506ac58f4822a5dc4820d98a881392f9f281cdc45811663d9caeafc35a43fe6cd4a84337f97780292a1aee86c2ed5a462ede9f8e49243354f5a9d963ab362d034e3a"
        )
        XCTAssertNil(x.remainder(dividingBy: .zero))
    }

    func testModularPower() {
        XCTAssertEqual(TlkBigUInt(7).power(TlkBigUInt(123_456_789), modulus: TlkBigUInt(1_000_003)), TlkBigUInt(568_863))
        XCTAssertEqual(TlkBigUInt(3).power(TlkBigUInt(6), modulus: TlkBigUInt(47)), TlkBigUInt(24))
        XCTAssertEqual(TlkBigUInt(3).power(.zero, modulus: TlkBigUInt(47)), .one)
        XCTAssertNil(TlkBigUInt(3).power(TlkBigUInt(6), modulus: TlkBigUInt(48)))

        let p = TlkBigUInt(bigEndian: TlkSRP.telegramPrime)
        let exponent = TlkBigUInt(bigEndian: hex(String(repeating: "deadbeef", count: 40)))
        XCTAssertEqual(
            TlkBigUInt(3).power(exponent, modulus: p)!.bigEndianBytes(width: 256).map(hexString),
            "990da84cdbfd68743ffad655790df99ae9388d0e37be526cf09b8cc21d407662701f6f2fd82e6d636adca57fde897eb9ee2964c3b0c6fa0dfd9f96d3af0c69013a27da7cea0dfcea7302e807c3d4e426c722b96c2c8b86c28b3d1b2144958744659fe04288ac8bef9318186cdc8d46e5d9e25574a5f6c606dc7f9ab98f463ccdd5681cc6ec73f8877d2cb2106921513fe415097f3e1b3d9e4e8df2fb3a612f09da327825b4d85fb156725c5acaa4352b0af7f0040174e0beba6e3b04b6f4edc49702c9bdb4c5b933f04c083000c3a6bbe0a70375ccecbf711d19e8120fff70c662407726c0b291ccd3008def00fb83bf0c492f0b719ce22a72cbd06dc03dad1d"
        )
    }

    // MARK: AES-IGE

    func testIGEMatchesOpenSSL() {
        // AES-256-IGE of 32 zero bytes, key and IV 00…1f (OpenSSL AES_ige_encrypt; the same Python IGE gives
        // OpenSSL's published AES-128 vector 1a8519a6…).
        let key = Data((0 ..< 32).map { UInt8($0) })
        let iv = Data((0 ..< 32).map { UInt8($0) })
        let cipher = TlkIGE.encrypt(Data(count: 32), key: key, iv: iv)
        XCTAssertEqual(cipher.map(hexString), "4a7f16441cee6781e8374f261edeb88dc77147ebd5121de8d0fae7762423b6bf")
        XCTAssertEqual(TlkIGE.decrypt(cipher!, key: key, iv: iv), Data(count: 32))
        XCTAssertNil(TlkIGE.encrypt(Data(count: 15), key: key, iv: iv))
        XCTAssertNil(TlkIGE.encrypt(Data(count: 16), key: Data(count: 16), iv: iv))
    }

    func testIGERoundTripOnLongData() {
        let key = Data((0 ..< 32).map { UInt8(255 - $0) })
        let iv = Data((0 ..< 32).map { UInt8($0 * 3) })
        let plain = Data((0 ..< 4096).map { UInt8(truncatingIfNeeded: $0 * 31) })
        let cipher = TlkIGE.encrypt(plain, key: key, iv: iv)!
        XCTAssertNotEqual(cipher, plain)
        XCTAssertEqual(TlkIGE.decrypt(cipher, key: key, iv: iv), plain)
    }

    func testBase64URL() {
        XCTAssertEqual(TlkBase64URL.encode(Data([0xfb, 0xff, 0xfe])), "-__-")
        XCTAssertEqual(TlkBase64URL.decode("-__-"), Data([0xfb, 0xff, 0xfe]))
        XCTAssertEqual(TlkBase64URL.decode("YQ"), Data("a".utf8))
    }

    // MARK: SRP (vectors: grammers, as in mthell's crypto/srp.rs)

    func testSRPSmallGroupVector() throws {
        let proof = try TlkSRP.proof(
            password: "\u{07}",
            algo: TlkPasswordAlgo(salt1: Data([1]), salt2: Data([2]), g: 3, p: padded([47])),
            challenge: TlkSRPChallenge(id: 1, b: padded([5])),
            a: padded([6])
        )
        XCTAssertEqual(proof.id, 1)
        XCTAssertEqual(proof.a, padded([24]))
        XCTAssertEqual(hexString(proof.m1), "9d83c46700b874e807c455e711241ede9eea62583b3847d7b77b7a32132036ce")

        // B without its leading zeros is the same number.
        let minimal = try TlkSRP.proof(
            password: "\u{07}",
            algo: TlkPasswordAlgo(salt1: Data([1]), salt2: Data([2]), g: 3, p: padded([47])),
            challenge: TlkSRPChallenge(id: 1, b: Data([5])),
            a: padded([6])
        )
        XCTAssertEqual(minimal, proof)
    }

    func testSRPTelegramGroupVector() throws {
        let algo = TlkPasswordAlgo(
            salt1: hex("5f483c38bd0986e7cdc95ae138ef4f49b951c1f81c713fecdef3af692cec4b4716ac9b770a195ebe"),
            salt2: hex("b616fc6bbedf511119c5ed34629527f1"),
            g: 3,
            p: TlkSRP.telegramPrime
        )
        let challenge = TlkSRPChallenge(id: 1, b: hex("93f70ebd50f6426aca2568769599f91f24d01284cc51a449e62dcc1527dfe50126b2aa44238e4fb2331419ed4aebf1a0ae15e03abd18bfc52ca6baec564c13b5a1d2e357799897757bb736fdc2ceb1b56aacf19ab3548d6d922a522f0b51f40124c3bc9936aff3e1dcfbea39ac9ad2addc6af0ad30783278bbb84cab0ed8464b0ffeb2b0c93a39a5d97dba0105672ca5475373d8d23e54a6ac9bed9519e8bef4f00719f5ad56151be5537648df2f8e3e7265cb57fb94a054ce2a82b8cc664ad060e0d6c6df1879345440eb977fa0f2d36f31a253d8917732f133d40033a34b6152969b600d59cdabfea2ab2393ad659e56d66e13605b1f61e48e3cd65c0f58ac"))
        let a = hex("bf31574f34fce1e53891c59b7f62468a0ca682da8585df8de0a18873359755fbb1818878a9ee919bb1e94d20c5f0607e02a33176199bf3220256c9ea1a69f395a515d20539d88cda750a5252fb864f573f2b032f3b467d08b34fd9c89d1c5d06278e113e51d4e893c1c027455af4653f096607a4156d94fb8e1dc7cee5bfe32850982f941ae4414e83bf22df56270b43b7ccc44c26d40886464da8e344a8540795b8f69b8f508552a723cd6931e1d69204e8e9dc056f0a2a10a0d7951e355f3edef5a5e18a9091295a51eb9db10b8b0d30489c8d29bc0cd86e97781f5e30c5b6bfe7caf4aae81b282e653ac48aa1a8fde789722bc04f4320cd9f86849fe05ca4")
        let proof = try TlkSRP.proof(password: "234567", algo: algo, challenge: challenge, a: a)
        XCTAssertEqual(hexString(proof.m1), "4d7af412c5a2e7b15467376bd118b853604e687b31f51c4980c4d7c1876613e3")
        XCTAssertEqual(hexString(proof.a), "0fa12bc655b1187a28296a69ae565d682782e0ceb05a089c0c41c1dce983dc7f4a53434ea78e065d9e1cb60e427b4468a4780609feba2f55654ee2efe0aeb72edafde2652e26ed5b4d4baad9d2a381806af63416bf6263df45a43d85be5401bc223ebfac09421caddd7e260bd6b86542133c048d6cd54b38d8e2ccdf6b550e875b1353a4acfe3292ffb56a0f58b2a39027c9bfdd91fd4c531d23c77d6e8f7d583eaeea316dedded69935296ce7ea34e9be6ef2fbd829eac4c9bd646dc1563e47f77b91431ca002cf79fc149d968272835c15ca1c6b2c5e03712a2e1b5d52f5e4faa1c16cb177fafd96a6aa5b4b3f4c649915644b63855cfb38561ff17fedfb8a")
        XCTAssertEqual(proof.id, 1)
    }

    func testNewPasswordVerifier() throws {
        // mthell's new_password_hash_matches_telegram_formula: pow(3, PH2("garvis-2fa", salt1, salt2), p).
        var p = [UInt8](repeating: 0x1c, count: 256)
        p[0] = 0xc7
        p[255] = 0xeb
        let algo = TlkPasswordAlgo(salt1: Data(((0 ..< 8).map { $0 } + (100 ..< 132).map { $0 }).map { UInt8($0) }), salt2: Data((8 ..< 24).map { UInt8($0) }), g: 3, p: Data(p))
        XCTAssertEqual(
            hexString(try TlkSRP.verifier(password: "garvis-2fa", algo: algo)),
            "93db9e878f453c01c62df4686729e7b5d45fc558d8a86ea571defc84046ab7522bdc400e4690072f97116249d8ac35c4bff0798961ca08aa7874a19f7fb84ce7df87701b5054300fbbd642167808720f81f0b74f4badda353739755d992dc30bfc7b9a73b839e6b9ddbfcbbd48deccc6e6c3b32856436d4ad32361bbd5912cb9bc4ca62488bdb274423b8a2ac46b7455985bf049c69133e92729fda0b1a9d396d37ec5427a56fcf8a236917ab57ab9f117e559abce4310506cdef49b6dc698faa42fc42b19cc2942e0da851ba2cb705e0e2a46e760fe84db26bc22090789121733b854ecd3baf62490273e19c4c6d99614ff191a846b4cd7889ab9fad3ec6b08"
        )
        let grown = TlkSRP.grownSalt(algo.salt1)
        XCTAssertEqual(grown.count, algo.salt1.count + 32)
        XCTAssertEqual(grown.prefix(algo.salt1.count), algo.salt1)
    }

    /// The whole exchange against a server written from the SRP formulas: the right password passes, a wrong one
    /// does not, and every proof uses a fresh exponent.
    func testSRPAgainstAServer() throws {
        let algo = TlkPasswordAlgo(salt1: Data(repeating: 0x11, count: 40), salt2: Data(repeating: 0x22, count: 16), g: 3, p: TlkSRP.telegramPrime)
        XCTAssertEqual(hexString(sha256(Data("abc".utf8))), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        let server = try SRPServer(password: "correct horse", algo: algo, b: Data((0 ..< 256).map { UInt8(truncatingIfNeeded: $0 &* 37 &+ 5) }))
        let challenge = TlkSRPChallenge(id: 77, b: server.publicB)

        let proof = try TlkSRP.proof(password: "correct horse", algo: algo, challenge: challenge)
        XCTAssertEqual(proof.id, 77)
        XCTAssertEqual(proof.a.count, 256)
        XCTAssertTrue(try server.accepts(proof))

        let again = try TlkSRP.proof(password: "correct horse", algo: algo, challenge: challenge)
        XCTAssertNotEqual(again.a, proof.a)
        XCTAssertTrue(try server.accepts(again))

        XCTAssertFalse(try server.accepts(TlkSRP.proof(password: "correct horse!", algo: algo, challenge: challenge)))
    }

    func testSRPRejectsUnsafeGroupsAndValues() {
        let salts = (Data([1]), Data([2]))
        // Not Telegram's prime.
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: TlkPasswordAlgo(salt1: salts.0, salt2: salts.1, g: 3, p: padded([47])), challenge: TlkSRPChallenge(id: 1, b: padded([5])))) {
            XCTAssertEqual($0 as? TlkSRPError, .unsupportedGroup)
        }
        // Telegram's prime is 3 mod 8: g = 2 does not suit it, g = 3 does (2 mod 3).
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: TlkPasswordAlgo(salt1: salts.0, salt2: salts.1, g: 2, p: TlkSRP.telegramPrime), challenge: TlkSRPChallenge(id: 1, b: padded([5])))) {
            XCTAssertEqual($0 as? TlkSRPError, .unsupportedGroup)
        }
        // B below 2^1984.
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: TlkPasswordAlgo(salt1: salts.0, salt2: salts.1, g: 3, p: TlkSRP.telegramPrime), challenge: TlkSRPChallenge(id: 1, b: padded([5])))) {
            XCTAssertEqual($0 as? TlkSRPError, .unsafeValue("B"))
        }
        // B = 0, B ≥ p, B too long — in any group.
        let small = TlkPasswordAlgo(salt1: salts.0, salt2: salts.1, g: 3, p: padded([47]))
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: small, challenge: TlkSRPChallenge(id: 1, b: padded([0])), a: padded([6])))
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: small, challenge: TlkSRPChallenge(id: 1, b: padded([47])), a: padded([6])))
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: small, challenge: TlkSRPChallenge(id: 1, b: Data(repeating: 1, count: 257)), a: padded([6]))) {
            XCTAssertEqual($0 as? TlkSRPError, .badSize("B"))
        }
        XCTAssertThrowsError(try TlkSRP.proof(password: "x", algo: small, challenge: TlkSRPChallenge(id: 1, b: padded([5])), a: padded([0]))) {
            XCTAssertEqual($0 as? TlkSRPError, .unsafeValue("a"))
        }
    }
}

/// The server's half of SRP, written from the formulas: v = g^x, B = k·v + g^b, S = (A·v^u)^b, M1 = H(H(p)⊕H(g) |
/// H(s1) | H(s2) | A | B | H(S)).
private struct SRPServer {
    let algo: TlkPasswordAlgo
    let p: TlkBigUInt
    let g: TlkBigUInt
    let v: TlkBigUInt
    let b: TlkBigUInt
    let publicB: Data

    init(password: String, algo: TlkPasswordAlgo, b: Data) throws {
        self.algo = algo
        self.p = TlkBigUInt(bigEndian: algo.p)
        self.g = TlkBigUInt(UInt64(algo.g))
        self.v = TlkBigUInt(bigEndian: try TlkSRP.verifier(password: password, algo: algo))
        self.b = TlkBigUInt(bigEndian: b).remainder(dividingBy: self.p)!
        let k = TlkBigUInt(bigEndian: sha256(algo.p + self.g.bigEndianBytes(width: 256)!))
        let gb = self.g.power(self.b, modulus: self.p)!
        self.publicB = ((k * self.v) + gb).remainder(dividingBy: self.p)!.bigEndianBytes(width: 256)!
    }

    func accepts(_ proof: TlkSRPProof) throws -> Bool {
        let a = TlkBigUInt(bigEndian: proof.a)
        let u = TlkBigUInt(bigEndian: sha256(proof.a + self.publicB))
        let base = (a * self.v.power(u, modulus: self.p)!).remainder(dividingBy: self.p)!
        let s = base.power(self.b, modulus: self.p)!
        let key = sha256(s.bigEndianBytes(width: 256)!)
        var pXorG = [UInt8](sha256(self.algo.p))
        let hashG = [UInt8](sha256(self.g.bigEndianBytes(width: 256)!))
        for index in 0 ..< 32 {
            pXorG[index] ^= hashG[index]
        }
        let m1 = sha256(Data(pXorG) + sha256(self.algo.salt1) + sha256(self.algo.salt2) + proof.a + self.publicB + key)
        return m1 == proof.m1
    }
}

/// The test server hashes with its own SHA-256, not the module's.
private func sha256(_ data: Data) -> Data {
    return TestSHA256.hash(data)
}

/// FIPS 180-4 SHA-256, independent of the module (CommonCrypto), for the test server.
/// Shared with TlkWireTests (an independent SHA-256 for the servers in tests).
enum TestSHA256 {
    static let k: [UInt32] = [
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ]

    static func hash(_ data: Data) -> Data {
        var h: [UInt32] = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19]
        var message = [UInt8](data)
        let bitLength = UInt64(message.count) * 8
        message.append(0x80)
        while message.count % 64 != 56 {
            message.append(0)
        }
        for shift in stride(from: 56, through: 0, by: -8) {
            message.append(UInt8(truncatingIfNeeded: bitLength >> UInt64(shift)))
        }
        func rotr(_ x: UInt32, _ n: UInt32) -> UInt32 {
            return (x >> n) | (x << (32 - n))
        }
        var w = [UInt32](repeating: 0, count: 64)
        for chunk in stride(from: 0, to: message.count, by: 64) {
            for i in 0 ..< 16 {
                let j = chunk + i * 4
                w[i] = UInt32(message[j]) << 24 | UInt32(message[j + 1]) << 16 | UInt32(message[j + 2]) << 8 | UInt32(message[j + 3])
            }
            for i in 16 ..< 64 {
                let s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3)
                let s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10)
                w[i] = w[i - 16] &+ s0 &+ w[i - 7] &+ s1
            }
            var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7]
            for i in 0 ..< 64 {
                let s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
                let ch = (e & f) ^ (~e & g)
                let t1 = hh &+ s1 &+ ch &+ k[i] &+ w[i]
                let s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
                let maj = (a & b) ^ (a & c) ^ (b & c)
                let t2 = s0 &+ maj
                hh = g
                g = f
                f = e
                e = d &+ t1
                d = c
                c = b
                b = a
                a = t1 &+ t2
            }
            h[0] = h[0] &+ a
            h[1] = h[1] &+ b
            h[2] = h[2] &+ c
            h[3] = h[3] &+ d
            h[4] = h[4] &+ e
            h[5] = h[5] &+ f
            h[6] = h[6] &+ g
            h[7] = h[7] &+ hh
        }
        var out = Data()
        for word in h {
            out.append(contentsOf: [UInt8(word >> 24), UInt8(truncatingIfNeeded: word >> 16), UInt8(truncatingIfNeeded: word >> 8), UInt8(truncatingIfNeeded: word)])
        }
        return out
    }
}
