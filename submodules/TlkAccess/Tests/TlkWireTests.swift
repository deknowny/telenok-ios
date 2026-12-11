import Foundation
import XCTest
import TlkAccess
import TlkModel

// Step 2: the flows over raw TL bytes. The server here reads and writes TL with its own little codec (not the
// module's), with constructor ids typed from submodules/TelegramApi/swift_scheme.tl, so a wrong id, flag bit or field
// order on either side fails a test.

private struct TW {
    var data = Data()

    mutating func u32(_ value: UInt32) {
        for index in 0 ..< 4 {
            self.data.append(UInt8((value >> (8 * UInt32(index))) & 0xff))
        }
    }

    mutating func i32(_ value: Int32) {
        self.u32(UInt32(bitPattern: value))
    }

    mutating func i64(_ value: Int64) {
        let bits = UInt64(bitPattern: value)
        self.u32(UInt32(bits & 0xffff_ffff))
        self.u32(UInt32(bits >> 32))
    }

    mutating func bytes(_ value: Data) {
        var header = 1
        if value.count < 254 {
            self.data.append(UInt8(value.count))
        } else {
            header = 4
            self.data.append(254)
            self.data.append(UInt8(value.count & 0xff))
            self.data.append(UInt8((value.count >> 8) & 0xff))
            self.data.append(UInt8((value.count >> 16) & 0xff))
        }
        self.data.append(value)
        while (self.data.count % 4) != 0 {
            self.data.append(0)
        }
        _ = header
    }

    mutating func str(_ value: String) {
        self.bytes(Data(value.utf8))
    }

    mutating func yes() {
        self.u32(0x997275b5)
    }
}

private struct TR {
    let data: [UInt8]
    var at = 0

    init(_ data: Data) {
        self.data = [UInt8](data)
    }

    mutating func u32() -> UInt32 {
        var value: UInt32 = 0
        for index in 0 ..< 4 {
            value |= UInt32(self.data[self.at + index]) << (8 * UInt32(index))
        }
        self.at += 4
        return value
    }

    mutating func i32() -> Int32 {
        return Int32(bitPattern: self.u32())
    }

    mutating func i64() -> Int64 {
        let low = UInt64(self.u32())
        let high = UInt64(self.u32())
        return Int64(bitPattern: low | (high << 32))
    }

    mutating func bytes() -> Data {
        var count = Int(self.data[self.at])
        var header = 1
        if count == 254 {
            count = Int(self.data[self.at + 1]) | Int(self.data[self.at + 2]) << 8 | Int(self.data[self.at + 3]) << 16
            header = 4
        }
        let value = Data(self.data[(self.at + header) ..< (self.at + header + count)])
        self.at += header + count
        while (self.at % 4) != 0 {
            self.at += 1
        }
        return value
    }

    mutating func str() -> String {
        return String(decoding: self.bytes(), as: UTF8.self)
    }

    mutating func longs() -> [Int64] {
        XCTAssertEqual(self.u32(), 0x1cb5c415)
        let count = self.i32()
        return (0 ..< count).map { _ in self.i64() }
    }

    mutating func strings() -> [String] {
        XCTAssertEqual(self.u32(), 0x1cb5c415)
        let count = self.i32()
        return (0 ..< count).map { _ in self.str() }
    }
}

private let prime = TlkSRP.telegramPrime

private func user(_ id: Int64, into w: inout TW) {
    w.u32(0xb1b8cc83)
    w.i32(0)
    w.i32(0)
    w.i64(id)
}

private func authorization(_ id: Int64, into w: inout TW) {
    w.u32(0x2ea2c0d4)
    w.i32((1 << 1) | (1 << 2))
    w.i32(30)
    w.bytes(Data([0xf0, 0x0d]))
    user(id, into: &w)
}

private func phoneProtocol(into w: inout TW) {
    w.u32(0xfc878fc8)
    w.i32(3)
    w.i32(65)
    w.i32(92)
    w.u32(0x1cb5c415)
    w.i32(1)
    w.str("11.0.0")
}

/// A Telegram server in memory that speaks bytes.
private actor WireServer: TlkRawRPC {
    struct Account {
        var userID: Int64
        var dc: Int32
        var password = false
        var needsEmail = false
    }

    var accounts: [String: Account] = [:]
    var homeDC: Int32 = 2
    var names: [String] = []
    var deleted: Set<String> = []
    var resetWaits = 0
    var emailVerified = false
    var codeHash = 0
    var lastSignInViaEmail = false
    var registered: [(Int32, String, Data, [Int64])] = []
    var unregistered = 0
    var receivedCalls = 0
    var discards: [UInt32] = []
    var gB: Data?
    let dhRandom = Data((0 ..< 256).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ 1) })

    func add(_ phone: String, _ account: Account) {
        self.accounts[phone] = account
    }

    func setResetWaits(_ count: Int) {
        self.resetWaits = count
    }

    func home() async -> Int32 {
        return self.homeDC
    }

    func moveHome(to dc: Int32) async {
        self.homeDC = dc
    }

    func invoke(_ body: Data, name: String, dc: Int32?) async throws -> Data {
        let at = dc ?? self.homeDC
        self.names.append(name)
        var r = TR(body)
        var w = TW()
        let constructor = r.u32()
        switch constructor {
        case 0xa677244f:
            let phone = r.str()
            XCTAssertEqual(r.i32(), 123)
            XCTAssertEqual(r.str(), "api-hash")
            XCTAssertEqual(r.u32(), 0xad253d78)
            _ = r.i32()
            if let account = self.accounts[phone], account.dc != at, !self.deleted.contains(phone) {
                throw TlkRPCError(code: 303, message: "PHONE_MIGRATE_\(account.dc)")
            }
            self.codeHash += 1
            w.u32(0x5e002502)
            if let account = self.accounts[phone], account.needsEmail, !self.emailVerified {
                w.i32(0)
                w.u32(0xa5491dea)
                w.i32(0)
                w.str("h\(self.codeHash)")
            } else {
                w.i32((1 << 1) | (1 << 2))
                w.u32(0x3dbb5986)
                w.i32(5)
                w.str("h\(self.codeHash)")
                w.u32(0x72a3158c)
                w.i32(30)
            }
        case 0x8d52a951:
            let flags = r.i32()
            let phone = r.str()
            XCTAssertEqual(r.str(), "h\(self.codeHash)")
            var code = ""
            if flags & 1 != 0 {
                code = r.str()
            }
            self.lastSignInViaEmail = flags & 2 != 0
            if self.lastSignInViaEmail {
                XCTAssertEqual(r.u32(), 0x922e55a9)
                code = r.str()
            }
            guard code == "12345" else {
                throw TlkRPCError(code: 400, message: "PHONE_CODE_INVALID")
            }
            guard let account = self.accounts[phone], !self.deleted.contains(phone) else {
                w.u32(0x44747e9a)
                w.i32(1)
                w.u32(0x780a0310)
                w.i32(1 << 1)
                w.u32(0x7d748d04)
                w.str("tos-1")
                w.str("Terms")
                w.u32(0x1cb5c415)
                w.i32(0)
                w.i32(16)
                return w.data
            }
            if account.password {
                throw TlkRPCError(code: 401, message: "SESSION_PASSWORD_NEEDED")
            }
            authorization(account.userID, into: &w)
        case 0x548a30f5:
            w.u32(0x957b50fb)
            w.i32((1 << 2) | (1 << 3) | (1 << 5))
            w.u32(0x3a912d4a)
            w.bytes(Data(repeating: 1, count: 40))
            w.bytes(Data(repeating: 2, count: 16))
            w.i32(3)
            w.bytes(prime)
            w.bytes(Data(repeating: 0x55, count: 256))
            w.i64(77)
            w.str("кот")
            w.u32(0x3a912d4a)
            w.bytes(Data(repeating: 1, count: 40))
            w.bytes(Data(repeating: 2, count: 16))
            w.i32(3)
            w.bytes(prime)
            w.u32(0xbbf2dda0)
            w.bytes(Data(repeating: 3, count: 8))
            w.bytes(Data(repeating: 4, count: 8))
            w.i32(1_700_000_000)
        case 0xa2c0cf74:
            XCTAssertEqual(r.i32(), 0)
            XCTAssertEqual(r.str(), "Forgot password")
            if self.resetWaits > 0 {
                self.resetWaits -= 1
                throw TlkRPCError(code: 420, message: "2FA_CONFIRM_WAIT_604800")
            }
            for (phone, account) in self.accounts where account.password {
                self.deleted.insert(phone)
            }
            w.yes()
        case 0xaac7b717:
            _ = r.i32()
            _ = r.str()
            _ = r.str()
            XCTAssertEqual(r.str(), "Анна")
            authorization(901, into: &w)
        case 0x98e037bb:
            XCTAssertEqual(r.u32(), 0x4345be73)
            _ = r.str()
            XCTAssertEqual(r.str(), "h\(self.codeHash)")
            XCTAssertEqual(r.str(), "anna@example.com")
            w.u32(0x811f854f)
            w.str("a***@example.com")
            w.i32(6)
        case 0x032da4cf:
            XCTAssertEqual(r.u32(), 0x4345be73)
            _ = r.str()
            _ = r.str()
            XCTAssertEqual(r.u32(), 0x922e55a9)
            guard r.str() == "424242" else {
                throw TlkRPCError(code: 400, message: "EMAIL_CODE_INVALID")
            }
            self.emailVerified = true
            self.codeHash += 1
            w.u32(0xe1bb0d61)
            w.str("anna@example.com")
            w.u32(0x5e002502)
            w.i32(0)
            w.u32(0xf450f59b)
            w.i32(1 << 3)
            w.str("a***@example.com")
            w.i32(5)
            w.i32(3600)
            w.str("h\(self.codeHash)")
        case 0xec86017a:
            XCTAssertEqual(r.i32(), 0)
            let type = r.i32()
            let token = r.str()
            XCTAssertEqual(r.u32(), 0xbc799737)
            let secret = r.bytes()
            self.registered.append((type, token, secret, r.longs()))
            w.yes()
        case 0x6a0d3206:
            self.unregistered += 1
            w.yes()
        case 0x26cf8950:
            XCTAssertEqual(r.i32(), 0)
            XCTAssertEqual(r.i32(), 256)
            w.u32(0x2c221edd)
            w.i32(3)
            w.bytes(prime)
            w.i32(1)
            w.bytes(self.dhRandom)
        case 0x17d54f61:
            XCTAssertEqual(r.u32(), 0x1e36fded)
            self.receivedCalls += 1
            w.yes()
        case 0x3bd2b4a0:
            XCTAssertEqual(r.u32(), 0x1e36fded)
            let id = r.i64()
            let accessHash = r.i64()
            self.gB = r.bytes()
            XCTAssertEqual(r.u32(), 0xfc878fc8)
            XCTAssertEqual(r.i32(), 3)
            XCTAssertEqual(r.i32(), 65)
            XCTAssertEqual(r.i32(), 92)
            XCTAssertEqual(r.strings(), ["11.0.0"])
            w.u32(0xec82e140)
            w.u32(0xc5226f17)
            w.i32(0)
            w.i64(id)
            w.i64(accessHash)
            w.i32(0)
            w.i64(600)
            w.i64(500)
            phoneProtocol(into: &w)
            w.u32(0x1cb5c415)
            w.i32(0)
        case 0xb2cbc1c0:
            _ = r.i32()
            XCTAssertEqual(r.u32(), 0x1e36fded)
            _ = r.i64()
            _ = r.i64()
            XCTAssertEqual(r.i32(), 0)
            self.discards.append(r.u32())
            w.u32(0xe317af7e)
        default:
            throw TlkRPCError(code: 400, message: "NOT_IN_WIRE_SERVER")
        }
        return w.data
    }
}

private func hexBytes(_ data: Data) -> String {
    return data.map { String(format: "%02x", $0) }.joined()
}

/// FIPS 180-4 SHA-1, for the call key fingerprint on the server's side.
private func sha1(_ data: Data) -> Data {
    var h: [UInt32] = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0]
    var message = [UInt8](data)
    let bitLength = UInt64(message.count) * 8
    message.append(0x80)
    while message.count % 64 != 56 {
        message.append(0)
    }
    for shift in stride(from: 56, through: 0, by: -8) {
        message.append(UInt8(truncatingIfNeeded: bitLength >> UInt64(shift)))
    }
    func rotl(_ x: UInt32, _ n: UInt32) -> UInt32 {
        return (x << n) | (x >> (32 - n))
    }
    var w = [UInt32](repeating: 0, count: 80)
    for chunk in stride(from: 0, to: message.count, by: 64) {
        for i in 0 ..< 16 {
            let j = chunk + i * 4
            w[i] = UInt32(message[j]) << 24 | UInt32(message[j + 1]) << 16 | UInt32(message[j + 2]) << 8 | UInt32(message[j + 3])
        }
        for i in 16 ..< 80 {
            w[i] = rotl(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1)
        }
        var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4]
        for i in 0 ..< 80 {
            let f: UInt32
            let k: UInt32
            switch i {
            case 0 ..< 20:
                f = (b & c) | (~b & d)
                k = 0x5a827999
            case 20 ..< 40:
                f = b ^ c ^ d
                k = 0x6ed9eba1
            case 40 ..< 60:
                f = (b & c) | (b & d) | (c & d)
                k = 0x8f1bbcdc
            default:
                f = b ^ c ^ d
                k = 0xca62c1d6
            }
            let t = rotl(a, 5) &+ f &+ e &+ k &+ w[i]
            e = d
            d = c
            c = rotl(b, 30)
            b = a
            a = t
        }
        h[0] = h[0] &+ a
        h[1] = h[1] &+ b
        h[2] = h[2] &+ c
        h[3] = h[3] &+ d
        h[4] = h[4] &+ e
    }
    var out = Data()
    for value in h {
        for shift in stride(from: 24, through: 0, by: -8) {
            out.append(UInt8(truncatingIfNeeded: value >> UInt32(shift)))
        }
    }
    return out
}

final class TlkWireTests: XCTestCase {
    let codec = TlkAuthCodec(apiID: 123, apiHash: "api-hash")

    // MARK: Bytes

    func testCallsAreTheSchemasBytes() {
        XCTAssertEqual(hexBytes(self.codec.encode(.getPassword)), "f5308a54")
        XCTAssertEqual(hexBytes(self.codec.encode(.cancelCode(phone: "7", hash: "ab"))), "7805041f" + "01370000" + "02616200")
        XCTAssertEqual(hexBytes(self.codec.encode(.reportMissingCode(phone: "7", hash: "ab", mnc: "01"))), "f6ef9dcb" + "01370000" + "02616200" + "02303100")
        XCTAssertEqual(TlkAuthCodec.name(of: .reportMissingCode(phone: "7", hash: "ab", mnc: "01")), "auth.reportMissingCode")
        XCTAssertEqual(hexBytes(self.codec.encode(.resetAuthorization(hash: 1))), "bcf377df" + "0100000000000000")
        XCTAssertEqual(hexBytes(self.codec.encode(.signIn(phone: "7", hash: "ab", code: "1"))), "51a9528d" + "01000000" + "01370000" + "02616200" + "01310000")
        XCTAssertEqual(hexBytes(self.codec.encode(.signInWithEmail(phone: "7", hash: "ab", code: "1"))), "51a9528d" + "02000000" + "01370000" + "02616200" + "a9552e92" + "01310000")
        // 254+ bytes: 0xfe and a 3-byte length, padded to 4.
        let long = self.codec.encode(.acceptLoginToken(Data(repeating: 1, count: 301)))
        XCTAssertEqual(hexBytes(long.prefix(8)), "4dad94e8" + "fe2d0100")
        XCTAssertEqual(long.count, 4 + 4 + 301 + 3)
        // codeSettings: allow_app_hash (4) and logout_tokens (6).
        let sendCode = self.codec.encode(.sendCode(phone: "7", settings: TlkCodeSettings(allowAppHash: true, logoutTokens: [Data([1, 2])])))
        XCTAssertTrue(hexBytes(sendCode).hasSuffix("783d25ad" + "50000000" + "15c4b51c" + "01000000" + "02010200"))
        XCTAssertEqual(TlkAuthCodec.name(of: .signInWithEmail(phone: "", hash: "", code: "")), "auth.signIn")
    }

    func testPasskeyAndSilentSignUpAreTheSchemasBytes() throws {
        XCTAssertEqual(hexBytes(self.codec.encode(.initPasskeyLogin)), "b7d08a51" + "7b000000" + "08" + "6170692d68617368" + "000000")
        XCTAssertEqual(hexBytes(self.codec.encode(.signUpSilently(phone: "7", hash: "ab", firstName: "A", lastName: ""))), "17b7c7aa" + "01000000" + "01370000" + "02616200" + "01410000" + "00000000")
        let assertion = TlkPasskeyAssertion(id: "c", clientData: "{}", authenticatorData: Data([1]), signature: Data([2]), userHandle: "4:1")
        let finish = "07ad5798" + "%@" + "8fb7273c" + "01630000" + "01630000" + "4ac11fc3" + "048d747d" + "027b7d00" + "01010000" + "01020000" + "03343a31"
        XCTAssertEqual(hexBytes(self.codec.encode(.finishPasskeyLogin(assertion, from: nil))), finish.replacingOccurrences(of: "%@", with: "00000000"))
        XCTAssertEqual(hexBytes(self.codec.encode(.finishPasskeyLogin(assertion, from: TlkPasskeyOrigin(dc: 2, authKeyID: 0x77)))), finish.replacingOccurrences(of: "%@", with: "01000000") + "02000000" + "7700000000000000")
        XCTAssertEqual(TlkAuthCodec.name(of: .finishPasskeyLogin(assertion, from: nil)), "auth.finishPasskeyLogin")

        var w = TW()
        w.u32(0xe2037789)
        w.u32(0x7d748d04)
        w.str("{\"publicKey\":{}}")
        XCTAssertEqual(try self.codec.decode(w.data, for: .initPasskeyLogin, dc: 2), .passkeyOptions(json: "{\"publicKey\":{}}"))
    }

    func testSentCodeAndAuthorizationAnswers() throws {
        var w = TW()
        w.u32(0x5e002502)
        w.i32((1 << 1) | (1 << 2))
        w.u32(0xf450f59b)
        w.i32((1 << 3) | (1 << 4))
        w.str("a***@b.c")
        w.i32(6)
        w.i32(100)
        w.i32(200)
        w.str("hash")
        w.u32(0x741cd3e3)
        w.i32(60)
        XCTAssertEqual(try self.codec.decode(w.data, for: .sendCode(phone: "7", settings: TlkCodeSettings()), dc: 2), .sentCode(TlkSentCode(phoneCodeHash: "hash", kind: .email(pattern: "a***@b.c"), length: 6, next: .call, timeout: 60, emailResetPeriod: 100, emailResetPendingDate: 200)))

        var success = TW()
        success.u32(0x2390fe44)
        authorization(42, into: &success)
        guard case let .signedIn(signedIn) = try self.codec.decode(success.data, for: .sendCode(phone: "7", settings: TlkCodeSettings()), dc: 4) else {
            return XCTFail("auth.sentCodeSuccess")
        }
        XCTAssertEqual(signedIn.userID, 42)
        XCTAssertEqual(signedIn.dc, 4)
        XCTAssertEqual(signedIn.reloginDays, 30)
        XCTAssertEqual(signedIn.futureAuthToken, Data([0xf0, 0x0d]))
        var userBytes = TW()
        user(42, into: &userBytes)
        XCTAssertEqual(signedIn.user, userBytes.data)

        var paid = TW()
        paid.u32(0xf8827ebf)
        XCTAssertThrowsError(try self.codec.decode(paid.data, for: .resendCode(phone: "7", hash: "h"), dc: 2)) { error in
            XCTAssertEqual(error as? TlkRPCError, TlkRPCError(code: 400, message: "AUTH_PAYMENT_REQUIRED"))
        }
        var odd = TW()
        odd.u32(0xdeadbeef)
        XCTAssertThrowsError(try self.codec.decode(odd.data, for: .getPassword, dc: 2))
        XCTAssertThrowsError(try self.codec.decode(Data([0x02, 0x25]), for: .sendCode(phone: "7", settings: TlkCodeSettings()), dc: 2))
    }

    func testPasswordTermsAndSessionsAnswers() async throws {
        let server = WireServer()
        let transport = TlkWireAuthTransport(rpc: server, codec: self.codec)
        guard case let .password(info) = try await transport.send(.getPassword, dc: nil) else {
            return XCTFail("account.password")
        }
        XCTAssertTrue(info.hasPassword)
        XCTAssertEqual(info.hint, "кот")
        XCTAssertFalse(info.hasRecovery)
        XCTAssertEqual(info.algo?.g, 3)
        XCTAssertEqual(info.algo?.p, prime)
        XCTAssertEqual(info.challenge?.id, 77)
        XCTAssertEqual(info.pendingResetDate, 1_700_000_000)

        var terms = TW()
        terms.u32(0x44747e9a)
        terms.i32(1)
        terms.u32(0x780a0310)
        terms.i32((1 << 0) | (1 << 1))
        terms.u32(0x7d748d04)
        terms.str("tos-2")
        terms.str("Правила")
        terms.u32(0x1cb5c415)
        terms.i32(4)
        terms.u32(0xbd610bc9)
        terms.i32(0)
        terms.i32(3)
        terms.u32(0x76a6d327)
        terms.i32(0)
        terms.i32(3)
        terms.str("https://example.com")
        terms.u32(0xdc7b1140)
        terms.i32(0)
        terms.i32(1)
        terms.i64(5)
        terms.u32(0x904ac7c7)
        terms.i32(1)
        terms.i32(0)
        terms.i32(1)
        terms.i32(1_700_000_000)
        terms.i32(18)
        XCTAssertEqual(try self.codec.decode(terms.data, for: .signIn(phone: "7", hash: "h", code: "1"), dc: 2), .signUpRequired(TlkTerms(id: "tos-2", text: "Правила", minAgeConfirm: 18, popup: true)))

        var sessions = TW()
        sessions.u32(0x4bff8ea0)
        sessions.i32(180)
        sessions.u32(0x1cb5c415)
        sessions.i32(1)
        sessions.u32(0xad01d61d)
        sessions.i32((1 << 0) | (1 << 4) | (1 << 5))
        sessions.i64(0)
        sessions.str("iPhone")
        sessions.str("iOS")
        sessions.str("26.1")
        sessions.i32(4)
        sessions.str("Телёнок")
        sessions.str("1.0")
        sessions.i32(10)
        sessions.i32(20)
        sessions.str("1.2.3.4")
        sessions.str("ES")
        sessions.str("Madrid")
        let decoded = try self.codec.decode(sessions.data, for: .getAuthorizations, dc: 2)
        XCTAssertEqual(decoded, .sessions([TlkSessionInfo(hash: 0, isCurrent: true, isUnconfirmed: true, device: "iPhone", platform: "iOS", systemVersion: "26.1", appName: "Телёнок", appVersion: "1.0", apiID: 4, created: 10, active: 20, ip: "1.2.3.4", country: "ES", region: "Madrid", acceptsSecretChats: true, acceptsCalls: false)], ttlDays: 180))
    }

    // MARK: Flows over bytes

    func testSignInMigratesThenResetsTheForgottenPasswordAndSignsUpAgain() async throws {
        let server = WireServer()
        await server.add("79990001111", WireServer.Account(userID: 77, dc: 4, password: true))
        await server.setResetWaits(1)
        let signIn = TlkSignIn(transport: TlkWireAuthTransport(rpc: server, codec: self.codec))

        guard case .code = await signIn.submitPhone("+7 999 000-11-11") else {
            return XCTFail("the code after PHONE_MIGRATE_4")
        }
        let home = await server.home()
        XCTAssertEqual(home, 4)
        let step1 = await signIn.submitCode("12345")
        XCTAssertEqual(step1, .password(hint: "кот", hasRecovery: false, issue: nil))
        // Reset: the first time the server makes the account wait a week.
        let step2 = await signIn.resetAccount()
        XCTAssertEqual(step2, .password(hint: "кот", hasRecovery: false, issue: .resetAfter(seconds: 604_800)))
        guard case let .code(phone, sent, nil) = await signIn.resetAccount() else {
            return XCTFail("a new code after the reset")
        }
        XCTAssertEqual(phone, "79990001111")
        XCTAssertEqual(sent.kind, .app)
        XCTAssertEqual(sent.next, .sms)
        XCTAssertEqual(sent.timeout, 30)
        let step3 = await signIn.submitCode("12345")
        XCTAssertEqual(step3, .signUp(phone: "79990001111", terms: TlkTerms(id: "tos-1", text: "Terms", minAgeConfirm: 16), issue: nil))
        guard case let .signedIn(authorization) = await signIn.signUp(firstName: "Анна", lastName: "") else {
            return XCTFail("signed up")
        }
        XCTAssertEqual(authorization.userID, 901)
        XCTAssertEqual(authorization.dc, 4)
        XCTAssertTrue(authorization.isNewAccount)
        XCTAssertNotNil(authorization.user)
        let names = await server.names
        XCTAssertEqual(names, ["auth.sendCode", "auth.sendCode", "auth.signIn", "account.getPassword", "account.deleteAccount", "account.deleteAccount", "auth.sendCode", "auth.signIn", "auth.signUp"])
    }

    func testLoginEmailIsSetUpBeforeTheCode() async throws {
        let server = WireServer()
        await server.add("79990002222", WireServer.Account(userID: 88, dc: 2, needsEmail: true))
        let signIn = TlkSignIn(transport: TlkWireAuthTransport(rpc: server, codec: self.codec))

        let step4 = await signIn.submitPhone("79990002222")
        XCTAssertEqual(step4, .setUpEmail(phone: "79990002222", issue: nil))
        let step5 = await signIn.submitLoginEmail("no-at-sign")
        XCTAssertEqual(step5, .setUpEmail(phone: "79990002222", issue: .invalidEmail))
        let step6 = await signIn.submitLoginEmail(" anna@example.com ")
        XCTAssertEqual(step6, .verifyEmail(phone: "79990002222", emailPattern: "a***@example.com", length: 6, issue: nil))
        let step7 = await signIn.submitLoginEmailCode("000000")
        XCTAssertEqual(step7, .verifyEmail(phone: "79990002222", emailPattern: "a***@example.com", length: 6, issue: .invalidCode))
        guard case let .code(_, sent, nil) = await signIn.submitLoginEmailCode("424242") else {
            return XCTFail("the code by e-mail")
        }
        XCTAssertEqual(sent.kind, .email(pattern: "a***@example.com"))
        XCTAssertEqual(sent.length, 5)
        guard case let .signedIn(authorization) = await signIn.submitCode("12345") else {
            return XCTFail("signed in with the e-mail code")
        }
        XCTAssertEqual(authorization.userID, 88)
        let viaEmail = await server.lastSignInViaEmail
        XCTAssertTrue(viaEmail)
    }

    func testPushRegistrationKeepsOneKeyPerAccount() async throws {
        let server = WireServer()
        let transport = TlkWireAuthTransport(rpc: server, codec: self.codec)
        let keyring = TlkPushKeyring(vault: TlkMemoryVault())
        let token = Data([0xab, 0x01, 0xff])
        let first = try await TlkPushRegistration.register(token: token, tokenType: TlkPushRegistration.apnsTokenType, sandbox: false, account: 7, otherAccounts: [7, 8], keyring: keyring, transport: transport)
        let second = try await TlkPushRegistration.register(token: token, tokenType: TlkPushRegistration.voipTokenType, sandbox: false, account: 7, otherAccounts: [8], keyring: keyring, transport: transport)
        XCTAssertEqual(first, second)
        let registered = await server.registered
        XCTAssertEqual(registered.count, 2)
        XCTAssertEqual(registered[0].0, 1)
        XCTAssertEqual(registered[1].0, 9)
        XCTAssertEqual(registered[0].1, "ab01ff")
        XCTAssertEqual(registered[0].2, first.secret)
        XCTAssertEqual(registered[0].3, [8])
        XCTAssertEqual(try keyring.entries().map(\.account), [7])
        try await TlkPushRegistration.unregister(token: token, tokenType: TlkPushRegistration.apnsTokenType, account: 7, otherAccounts: [], keyring: keyring, transport: transport)
        XCTAssertEqual(try keyring.entries(), [])
        let unregistered = await server.unregistered
        XCTAssertEqual(unregistered, 1)
    }

    // MARK: Calls

    private func requested(gAHash: Data) -> Data {
        var w = TW()
        w.u32(0xab0f6b1e)
        w.u32(0x14b0ed0c)
        w.i32(1 << 6)
        w.i64(1)
        w.i64(2)
        w.i32(0)
        w.i64(600)
        w.i64(500)
        w.bytes(gAHash)
        phoneProtocol(into: &w)
        return w.data
    }

    private func ready(gA: Data, fingerprint: Int64) -> Data {
        var w = TW()
        w.u32(0xab0f6b1e)
        w.u32(0x30535af5)
        w.i32((1 << 5) | (1 << 6) | (1 << 7))
        w.i64(1)
        w.i64(2)
        w.i32(0)
        w.i64(600)
        w.i64(500)
        w.bytes(gA)
        w.i64(fingerprint)
        phoneProtocol(into: &w)
        w.u32(0x1cb5c415)
        w.i32(2)
        w.u32(0x9cc123c7)
        w.i32(1)
        w.i64(10)
        w.str("1.2.3.4")
        w.str("")
        w.i32(443)
        w.bytes(Data(repeating: 9, count: 16))
        w.u32(0x635fe375)
        w.i32(1)
        w.i64(11)
        w.str("5.6.7.8")
        w.str("::1")
        w.i32(3478)
        w.str("u")
        w.str("p")
        w.i32(1_700_000_000)
        w.u32(0x7d748d04)
        w.str("{}")
        return w.data
    }

    func testIncomingCallIsAcceptedWithAnAgreedKey() async throws {
        let server = WireServer()
        let p = TlkBigUInt(bigEndian: prime)
        let a = TlkBigUInt(bigEndian: Data((0 ..< 256).map { UInt8(truncatingIfNeeded: $0 &* 31 &+ 5) })).remainder(dividingBy: p)!
        let gA = TlkBigUInt(3).power(a, modulus: p)!.bigEndianBytes(width: 256)!
        let calls = TlkCallSignals(rpc: server, config: TlkCallConfig(selfID: 500, libraryVersions: ["11.0.0"]), peerOf: { TlkPeerID(rawValue: $0) }, random: { Data(repeating: 0x3c, count: $0) })
        var signals = calls.signals().makeAsyncIterator()

        try await calls.ingest(update: self.requested(gAHash: TestSHA256.hash(gA)))
        let ringing = await signals.next()
        XCTAssertEqual(ringing, TlkCallSignal(call: TlkCallID(serial: 1, accessHash: 2), peer: TlkPeerID(rawValue: 600), isIncoming: true, isVideo: true, phase: .ringing))
        let received = await server.receivedCalls
        XCTAssertEqual(received, 1)

        try await calls.accept(TlkCallID(serial: 1, accessHash: 2))
        let connecting = await signals.next()
        XCTAssertEqual(connecting?.phase, .connecting)
        let gBBytes = await server.gB
        let gB = TlkBigUInt(bigEndian: try XCTUnwrap(gBBytes))
        let key = gB.power(a, modulus: p)!.bigEndianBytes(width: 256)!
        var fingerprint: UInt64 = 0
        for (index, byte) in sha1(key).suffix(8).enumerated() {
            fingerprint |= UInt64(byte) << (8 * UInt64(index))
        }
        XCTAssertEqual(TlkCallSignals.keyFingerprint(of: key), Int64(bitPattern: fingerprint))
        // phone.acceptCall's own answer (phoneCallWaiting) keeps it connecting.
        let stillConnecting = await signals.next()
        XCTAssertEqual(stillConnecting?.phase, .connecting)

        try await calls.ingest(update: self.ready(gA: gA, fingerprint: Int64(bitPattern: fingerprint)))
        let active = await signals.next()
        XCTAssertEqual(active?.phase, .active)
        let maybeSetup = await calls.setup(for: TlkCallID(serial: 1, accessHash: 2))
        let setup = try XCTUnwrap(maybeSetup)
        XCTAssertEqual(setup.key, key)
        XCTAssertTrue(setup.isP2PAllowed)
        XCTAssertEqual(setup.connections.map(\.ip), ["1.2.3.4", "5.6.7.8"])
        XCTAssertTrue(setup.connections[0].isTCP)
        XCTAssertEqual(setup.connections[0].peerTag, Data(repeating: 9, count: 16))
        XCTAssertTrue(setup.connections[1].isTURN)
        XCTAssertEqual(setup.customParameters, "{}")

        try await calls.decline(TlkCallID(serial: 1, accessHash: 2))
        let ended = await signals.next()
        XCTAssertEqual(ended?.phase, .ended(.hangUp))
        let discards = await server.discards
        XCTAssertEqual(discards, [0x57adc690])
    }

    func testAForgedKeyEndsTheCall() async throws {
        let server = WireServer()
        let p = TlkBigUInt(bigEndian: prime)
        let gA = TlkBigUInt(3).power(TlkBigUInt(bigEndian: Data(repeating: 0x77, count: 200)), modulus: p)!.bigEndianBytes(width: 256)!
        let calls = TlkCallSignals(rpc: server, config: TlkCallConfig(selfID: 500, libraryVersions: ["11.0.0"]), peerOf: { TlkPeerID(rawValue: $0) })
        var signals = calls.signals().makeAsyncIterator()
        try await calls.ingest(update: self.requested(gAHash: TestSHA256.hash(gA)))
        _ = await signals.next()
        try await calls.accept(TlkCallID(serial: 1, accessHash: 2))
        _ = await signals.next()
        _ = await signals.next()
        // Another g_a than the one announced by its hash.
        var forged = gA
        forged[100] ^= 1
        try await calls.ingest(update: self.ready(gA: forged, fingerprint: 0))
        let ended = await signals.next()
        XCTAssertEqual(ended?.phase, .ended(.failed))
        let discards = await server.discards
        XCTAssertEqual(discards, [0xe095c1a0])
        let setup = await calls.setup(for: TlkCallID(serial: 1, accessHash: 2))
        XCTAssertNil(setup)
    }

    func testDiscardedAndUnknownCalls() async throws {
        let server = WireServer()
        let calls = TlkCallSignals(rpc: server, config: TlkCallConfig(selfID: 500, libraryVersions: ["11.0.0"]), peerOf: { TlkPeerID(rawValue: $0) })
        var signals = calls.signals().makeAsyncIterator()
        try await calls.ingest(update: self.requested(gAHash: Data(repeating: 1, count: 32)))
        _ = await signals.next()
        var w = TW()
        w.u32(0x50ca4de1)
        w.i32((1 << 0) | (1 << 1))
        w.i64(1)
        w.u32(0xfaf7e8c9)
        w.i32(0)
        try await calls.ingest(update: w.data)
        let ended = await signals.next()
        XCTAssertEqual(ended?.phase, .ended(.busy))
        do {
            try await calls.accept(TlkCallID(serial: 1, accessHash: 2))
            XCTFail("an ended call cannot be accepted")
        } catch {
            XCTAssertEqual(error as? TlkCallError, .unknownCall)
        }
        do {
            try await calls.decline(TlkCallID(serial: 99, accessHash: 0))
            XCTFail("no such call")
        } catch {
            XCTAssertEqual(error as? TlkCallError, .unknownCall)
        }
    }
}
