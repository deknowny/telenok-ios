import XCTest
import TlkAccess

/// A server in memory: DCs, accounts with and without a password, codes, sessions. It answers the way
/// Telegram documents for `auth.*` / `account.*`, including `*_MIGRATE_X` for numbers that live on another DC.
private actor FakeServer: TlkAuthTransport {
    struct Account {
        var userID: Int64
        var dc: Int32
        var password: String?
        var recoveryEmail: String?
    }

    let algo = TlkPasswordAlgo(salt1: Data(repeating: 0x31, count: 40), salt2: Data(repeating: 0x32, count: 16), g: 3, p: TlkSRP.telegramPrime)
    var accounts: [String: Account] = [:]
    var home: Int32 = 2
    var calls: [(TlkAuthCall, Int32)] = []
    var moves: [Int32] = []
    var codeHash = 0
    var pendingPhone: String?
    var missingReports = 0
    var awaitingPassword: Account?
    var srpID: Int64 = 1000
    var staleOnce = false
    var sessions: [TlkSessionInfo] = []
    var floodOnSend = false
    /// The account whose passkey the device holds (`auth.finishPasskeyLogin` signs it in).
    var passkeyAccount: Account?
    /// The DC the passkey options were asked at.
    var passkeyOptionsDC: Int32?

    func add(_ phone: String, _ account: Account) {
        self.accounts[phone] = account
    }

    func setStaleOnce() {
        self.staleOnce = true
    }

    func setSessions(_ sessions: [TlkSessionInfo]) {
        self.sessions = sessions
    }

    func setPasskey(_ account: Account) {
        self.passkeyAccount = account
    }

    func setFlood() {
        self.floodOnSend = true
    }

    func recorded() -> [TlkAuthCall] {
        return self.calls.map(\.0)
    }

    func moveHome(to dc: Int32) async {
        self.home = dc
        self.moves.append(dc)
    }

    func send(_ call: TlkAuthCall, dc: Int32?) async throws -> TlkAuthReply {
        let at = dc ?? self.home
        self.calls.append((call, at))
        switch call {
        case let .sendCode(phone, _):
            if self.floodOnSend {
                throw TlkRPCError(code: 420, message: "FLOOD_WAIT_30")
            }
            if phone == "000" {
                throw TlkRPCError(code: 400, message: "PHONE_NUMBER_INVALID")
            }
            if let account = self.accounts[phone], account.dc != at {
                throw TlkRPCError(code: 303, message: "PHONE_MIGRATE_\(account.dc)")
            }
            self.codeHash += 1
            self.pendingPhone = phone
            return .sentCode(TlkSentCode(phoneCodeHash: "h\(self.codeHash)", kind: .app, length: 5, next: .sms, timeout: 60))
        case let .resendCode(phone, hash):
            guard phone == self.pendingPhone, hash == "h\(self.codeHash)" else {
                throw TlkRPCError(code: 400, message: "PHONE_CODE_EXPIRED")
            }
            self.codeHash += 1
            return .sentCode(TlkSentCode(phoneCodeHash: "h\(self.codeHash)", kind: .sms, length: 5, next: nil))
        case .cancelCode:
            self.pendingPhone = nil
            return .done
        case let .reportMissingCode(phone, hash, _):
            guard phone == self.pendingPhone, hash == "h\(self.codeHash)" else {
                throw TlkRPCError(code: 400, message: "PHONE_CODE_EXPIRED")
            }
            self.missingReports += 1
            return .done
        case let .signIn(phone, hash, code):
            guard phone == self.pendingPhone, hash == "h\(self.codeHash)" else {
                throw TlkRPCError(code: 400, message: "PHONE_CODE_EXPIRED")
            }
            guard code == "12345" else {
                throw TlkRPCError(code: 400, message: "PHONE_CODE_INVALID")
            }
            guard let account = self.accounts[phone] else {
                return .signUpRequired(TlkTerms(id: "tos", text: "Terms"))
            }
            if account.password != nil {
                self.awaitingPassword = account
                throw TlkRPCError(code: 401, message: "SESSION_PASSWORD_NEEDED")
            }
            return .authorization(TlkAuthorization(userID: account.userID, dc: at))
        case let .signUp(phone, _, firstName, _), let .signUpSilently(phone, _, firstName, _):
            guard firstName != "Bad" else {
                throw TlkRPCError(code: 400, message: "FIRSTNAME_INVALID")
            }
            let account = Account(userID: 900, dc: at)
            self.accounts[phone] = account
            return .authorization(TlkAuthorization(userID: 900, dc: at, isNewAccount: true))
        case .getPassword:
            guard let account = self.awaitingPassword, let password = account.password else {
                return .password(TlkPasswordInfo(hasPassword: false))
            }
            self.srpID += 1
            let server = try SRPCheck(password: password, algo: self.algo, id: self.srpID)
            self.currentCheck = server
            return .password(TlkPasswordInfo(hasPassword: true, hint: "кот", hasRecovery: account.recoveryEmail != nil, algo: self.algo, challenge: server.challenge))
        case let .checkPassword(proof):
            guard let check = self.currentCheck, proof.id == check.challenge.id else {
                throw TlkRPCError(code: 400, message: "SRP_ID_INVALID")
            }
            self.currentCheck = nil
            if self.staleOnce {
                self.staleOnce = false
                throw TlkRPCError(code: 400, message: "SRP_ID_INVALID")
            }
            guard check.accepts(proof), let account = self.awaitingPassword else {
                throw TlkRPCError(code: 400, message: "PASSWORD_HASH_INVALID")
            }
            return .authorization(TlkAuthorization(userID: account.userID, dc: at))
        case .requestPasswordRecovery:
            guard let email = self.awaitingPassword?.recoveryEmail else {
                throw TlkRPCError(code: 400, message: "PASSWORD_RECOVERY_NA")
            }
            return .recoveryEmail(pattern: email)
        case let .recoverPassword(code):
            guard code == "777", let account = self.awaitingPassword else {
                throw TlkRPCError(code: 400, message: "CODE_INVALID")
            }
            return .authorization(TlkAuthorization(userID: account.userID, dc: at))
        case .exportLoginToken, .importLoginToken:
            // The sign-in has no QR (stock 4586e98de3 shows none).
            throw TlkRPCError(code: 400, message: "METHOD_UNUSED")
        case let .acceptLoginToken(token):
            guard token == Data([1, 2, 3]) else {
                throw TlkRPCError(code: 400, message: "AUTH_TOKEN_EXPIRED")
            }
            return .session(TlkSessionInfo(hash: 55, device: "MacBook"))
        case .logOut:
            return .loggedOut(futureAuthToken: Data([7]))
        case .getAuthorizations:
            return .sessions(self.sessions, ttlDays: 180)
        case let .resetAuthorization(hash):
            self.sessions.removeAll { $0.hash == hash }
            return .done
        case .resetAuthorizations:
            self.sessions.removeAll { !$0.isCurrent }
            return .done
        case .initPasskeyLogin:
            self.passkeyOptionsDC = at
            return .passkeyOptions(json: "{\"publicKey\":{\"rpId\":\"telegram.org\",\"challenge\":\"AQID\"}}")
        case let .finishPasskeyLogin(assertion, from):
            guard let account = self.passkeyAccount, let asked = self.passkeyOptionsDC, assertion.signature == Data([0x51]) else {
                throw TlkRPCError(code: 400, message: "PASSKEY_CREDENTIAL_NOT_FOUND")
            }
            // The account's own DC answers; options from another DC count only with that DC's key named.
            guard account.dc == at, asked == at || from == TlkPasskeyOrigin(dc: asked, authKeyID: 0x77) else {
                throw TlkRPCError(code: 400, message: "PASSKEY_ORIGIN_INVALID")
            }
            if account.password != nil {
                self.awaitingPassword = account
                throw TlkRPCError(code: 401, message: "SESSION_PASSWORD_NEEDED")
            }
            return .authorization(TlkAuthorization(userID: account.userID, dc: at))
        case .signInWithEmail, .sendLoginEmailCode, .verifyLoginEmail, .resetLoginEmail, .deleteAccount, .registerDevice, .unregisterDevice:
            // Step 2's calls are served by the wire server (TlkWireTests).
            throw TlkRPCError(code: 400, message: "NOT_IN_THIS_FAKE")
        }
    }

    var currentCheck: SRPCheck?
}

/// The server's side of one password check: it keeps only the verifier v = g^x.
private struct SRPCheck: Sendable {
    let challenge: TlkSRPChallenge
    let algo: TlkPasswordAlgo
    let v: TlkBigUInt
    let b: TlkBigUInt

    init(password: String, algo: TlkPasswordAlgo, id: Int64) throws {
        let p = TlkBigUInt(bigEndian: algo.p)
        let g = TlkBigUInt(UInt64(algo.g))
        self.algo = algo
        self.v = TlkBigUInt(bigEndian: try TlkSRP.verifier(password: password, algo: algo))
        self.b = TlkBigUInt(bigEndian: Data((0 ..< 256).map { UInt8(truncatingIfNeeded: Int($0) &* 13 &+ Int(id)) })).remainder(dividingBy: p)!
        // B = k·v + g^b, k = H(p | g).
        let k = TlkBigUInt(bigEndian: SRPCheck.kHash(algo))
        let publicB = ((k * self.v) + g.power(self.b, modulus: p)!).remainder(dividingBy: p)!
        self.challenge = TlkSRPChallenge(id: id, b: publicB.bigEndianBytes(width: 256)!)
    }

    /// S = (A·v^u)^b on the server side, then M1 as the client computes it.
    func accepts(_ proof: TlkSRPProof) -> Bool {
        let p = TlkBigUInt(bigEndian: self.algo.p)
        let a = TlkBigUInt(bigEndian: proof.a)
        let u = TlkBigUInt(bigEndian: SRPCheck.hash(proof.a + self.challenge.b))
        let s = (a * self.v.power(u, modulus: p)!).remainder(dividingBy: p)!.power(self.b, modulus: p)!
        let key = SRPCheck.hash(s.bigEndianBytes(width: 256)!)
        let g = TlkBigUInt(UInt64(self.algo.g)).bigEndianBytes(width: 256)!
        var pXorG = [UInt8](SRPCheck.hash(self.algo.p))
        let hashG = [UInt8](SRPCheck.hash(g))
        for index in 0 ..< 32 {
            pXorG[index] ^= hashG[index]
        }
        let m1 = SRPCheck.hash(Data(pXorG) + SRPCheck.hash(self.algo.salt1) + SRPCheck.hash(self.algo.salt2) + proof.a + self.challenge.b + key)
        return m1 == proof.m1
    }

    static func kHash(_ algo: TlkPasswordAlgo) -> Data {
        return SRPCheck.hash(algo.p + TlkBigUInt(UInt64(algo.g)).bigEndianBytes(width: 256)!)
    }

    static func hash(_ data: Data) -> Data {
        return SignInSHA256.hash(data)
    }
}

/// FIPS 180-4 SHA-256 (a second copy: test files do not share private helpers).
private enum SignInSHA256 {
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

/// The sign-in flow and the sessions service against the server above.
final class TlkSignInTests: XCTestCase {
    func testCodeSignInFollowsPhoneMigration() async {
        let server = FakeServer()
        await server.add("79990001122", .init(userID: 11, dc: 4))
        let flow = TlkSignIn(transport: server)

        let afterPhone = await flow.submitPhone("+7 999 000-11-22")
        guard case let .code(phone, sent, nil) = afterPhone else {
            return XCTFail("\(afterPhone)")
        }
        XCTAssertEqual(phone, "79990001122")
        XCTAssertEqual(sent.kind, .app)
        XCTAssertEqual(sent.next, .sms)
        let moves = await server.moves
        XCTAssertEqual(moves, [4])

        let wrong = await flow.submitCode("11111")
        XCTAssertEqual(wrong, .code(phone: phone, sent: sent, issue: .invalidCode))

        let resent = await flow.resendCode()
        guard case let .code(_, next, nil) = resent else {
            return XCTFail("\(resent)")
        }
        XCTAssertEqual(next.kind, .sms)
        XCTAssertNil(next.next)
        // Nothing further to resend: the step stays.
        let again = await flow.resendCode()
        XCTAssertEqual(again, resent)

        let done = await flow.submitCode(" 12345 ")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 11, dc: 4)))
    }

    func testPhoneErrors() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        let empty = await flow.submitPhone("+ -")
        XCTAssertEqual(empty, .phone(issue: .invalidPhone))
        let invalid = await flow.submitPhone("000")
        XCTAssertEqual(invalid, .phone(issue: .invalidPhone))
        await server.setFlood()
        let flood = await flow.submitPhone("123")
        XCTAssertEqual(flood, .phone(issue: .floodWait(seconds: 30)))
        // Actions of other steps do nothing here.
        let code = await flow.submitCode("12345")
        XCTAssertEqual(code, flood)
    }

    func testTwoStepPassword() async {
        let server = FakeServer()
        await server.add("100", .init(userID: 21, dc: 2, password: "мурка", recoveryEmail: "m***@x.ru"))
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("100")
        let step = await flow.submitCode("12345")
        XCTAssertEqual(step, .password(hint: "кот", hasRecovery: true, issue: nil))

        let wrong = await flow.submitPassword("барсик")
        XCTAssertEqual(wrong, .password(hint: "кот", hasRecovery: true, issue: .invalidPassword))

        // A stale challenge is fetched once more and the same password goes through.
        await server.setStaleOnce()
        let done = await flow.submitPassword("мурка")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 21, dc: 2)))
        let calls = await server.recorded()
        XCTAssertEqual(calls.filter { if case .checkPassword = $0 { return true } else { return false } }.count, 3)
    }

    func testPasswordRecovery() async {
        let server = FakeServer()
        await server.add("100", .init(userID: 21, dc: 2, password: "мурка", recoveryEmail: "m***@x.ru"))
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("100")
        _ = await flow.submitCode("12345")
        let recovery = await flow.forgotPassword()
        XCTAssertEqual(recovery, .recovery(emailPattern: "m***@x.ru", issue: nil))
        let wrong = await flow.submitRecoveryCode("000")
        XCTAssertEqual(wrong, .recovery(emailPattern: "m***@x.ru", issue: .invalidCode))
        let done = await flow.submitRecoveryCode("777")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 21, dc: 2)))
    }

    /// Stock 4586e98de3: a failed e-mail recovery goes back to the password entry (suggestReset), not straight to a reset.
    func testRecoveryFailedReturnsToPassword() async {
        let server = FakeServer()
        await server.add("100", .init(userID: 21, dc: 2, password: "мурка", recoveryEmail: "m***@x.ru"))
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("100")
        let password = await flow.submitCode("12345")
        guard case .password = password else {
            return XCTFail("\(password)")
        }
        let notYet = await flow.recoveryFailed()
        XCTAssertEqual(notYet, password)
        _ = await flow.forgotPassword()
        let back = await flow.recoveryFailed()
        XCTAssertEqual(back, password)
        let done = await flow.submitPassword("мурка")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 21, dc: 2)))
    }

    func testSignUp() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("555")
        let step = await flow.submitCode("12345")
        XCTAssertEqual(step, .signUp(phone: "555", terms: TlkTerms(id: "tos", text: "Terms"), issue: nil))
        let empty = await flow.signUp(firstName: "  ", lastName: "")
        XCTAssertEqual(empty, .signUp(phone: "555", terms: TlkTerms(id: "tos", text: "Terms"), issue: .invalidName))
        let bad = await flow.signUp(firstName: "Bad", lastName: "")
        XCTAssertEqual(bad, .signUp(phone: "555", terms: TlkTerms(id: "tos", text: "Terms"), issue: .invalidName))
        let done = await flow.signUp(firstName: "Анна", lastName: "К")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 900, dc: 2, isNewAccount: true)))
    }

    func testSignUpWithoutTellingContacts() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("555")
        _ = await flow.submitCode("12345")
        let done = await flow.signUp(firstName: "Анна", lastName: "", announce: false)
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 900, dc: 2, isNewAccount: true)))
        let calls = await server.recorded()
        XCTAssertEqual(calls.last, .signUpSilently(phone: "555", hash: "h1", firstName: "Анна", lastName: ""))
    }

    func testPasskeyOnTheHomeDC() async {
        let server = FakeServer()
        await server.setPasskey(.init(userID: 31, dc: 2))
        let flow = TlkSignIn(transport: server)
        let options = await flow.passkeyOptions()
        XCTAssertEqual(options?.contains("\"rpId\":\"telegram.org\""), true)
        let assertion = TlkPasskeyAssertion(id: "cred", clientData: "{}", authenticatorData: Data([1]), signature: Data([0x51]), userHandle: "2:31")
        XCTAssertEqual(assertion.datacenter, 2)
        let done = await flow.submitPasskey(assertion, origin: TlkPasskeyOrigin(dc: 2, authKeyID: 0x77))
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 31, dc: 2)))
        let calls = await server.recorded()
        XCTAssertEqual(calls.last, .finishPasskeyLogin(assertion, from: nil))
        let moves = await server.moves
        XCTAssertEqual(moves, [])
    }

    func testPasskeyOfAnotherDCMovesHomeAndNamesTheOrigin() async {
        let server = FakeServer()
        await server.setPasskey(.init(userID: 41, dc: 4, password: "кот"))
        let flow = TlkSignIn(transport: server)
        _ = await flow.passkeyOptions()
        let assertion = TlkPasskeyAssertion(id: "cred", clientData: "{}", authenticatorData: Data([1]), signature: Data([0x51]), userHandle: "4:41")
        let step = await flow.submitPasskey(assertion, origin: TlkPasskeyOrigin(dc: 2, authKeyID: 0x77))
        XCTAssertEqual(step, .password(hint: "кот", hasRecovery: false, issue: nil))
        let moves = await server.moves
        XCTAssertEqual(moves, [4])
        let calls = await server.recorded()
        XCTAssertTrue(calls.contains(.finishPasskeyLogin(assertion, from: TlkPasskeyOrigin(dc: 2, authKeyID: 0x77))))
        let done = await flow.submitPassword("кот")
        XCTAssertEqual(done, .signedIn(TlkAuthorization(userID: 41, dc: 4)))
    }

    func testPasskeyRefusedStaysOnThePhone() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        _ = await flow.passkeyOptions()
        let assertion = TlkPasskeyAssertion(id: "cred", clientData: "{}", authenticatorData: Data([1]), signature: Data([0x00]), userHandle: "")
        XCTAssertNil(assertion.datacenter)
        let step = await flow.submitPasskey(assertion, origin: TlkPasskeyOrigin(dc: 2, authKeyID: 0x77))
        XCTAssertEqual(step, .phone(issue: .failed("PASSKEY_CREDENTIAL_NOT_FOUND")))
    }

    func testBackCancelsTheCode() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        _ = await flow.submitPhone("555")
        let back = await flow.back()
        XCTAssertEqual(back, .phone(issue: nil))
        let calls = await server.recorded()
        XCTAssertEqual(calls.last, .cancelCode(phone: "555", hash: "h1"))
    }

    func testMissingCodeIsReportedAndTheStepStays() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        let sent = await flow.submitPhone("555")
        await flow.reportMissingCode(mnc: "01")
        let calls = await server.recorded()
        XCTAssertEqual(calls.last, .reportMissingCode(phone: "555", hash: "h1", mnc: "01"))
        let reports = await server.missingReports
        XCTAssertEqual(reports, 1)
        guard case .code = sent else {
            return XCTFail("auth.sendCode")
        }
        // 555 has no account: the same code goes on to the sign-up.
        let next = await flow.submitCode("12345")
        guard case .signUp = next else {
            return XCTFail("the code still works after the report: \(next)")
        }
    }

    func testStepsStream() async {
        let server = FakeServer()
        let flow = TlkSignIn(transport: server)
        let stream = await flow.steps()
        var iterator = stream.makeAsyncIterator()
        let first = await iterator.next()
        XCTAssertEqual(first, .phone(issue: nil))
        _ = await flow.submitPhone("000")
        let second = await iterator.next()
        XCTAssertEqual(second, .phone(issue: .invalidPhone))
    }

    func testAuthFailureMeanings() {
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 303, message: "USER_MIGRATE_3")), .migrate(dc: 3))
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 303, message: "NETWORK_MIGRATE_1")), .migrate(dc: 1))
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 420, message: "FLOOD_PREMIUM_WAIT_7")), .floodWait(seconds: 7))
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 401, message: "SESSION_REVOKED")), .signedOut)
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 400, message: "SRP_ID_INVALID")), .staleChallenge)
        XCTAssertEqual(TlkAuthFailure(TlkRPCError(code: 400, message: "AUTH_RESTART")), .restart)
        let other = TlkRPCError(code: 500, message: "INTERNAL")
        XCTAssertEqual(TlkAuthFailure(other), .other(other))
        XCTAssertEqual(TlkCodeSettings(logoutTokens: Array(repeating: Data([1]), count: 30)).logoutTokens.count, 20)
    }

    // MARK: Sessions

    func testSessionsListAndTerminate() async throws {
        let server = FakeServer()
        await server.setSessions([
            TlkSessionInfo(hash: 3, device: "Old", active: 10),
            TlkSessionInfo(hash: 0, isCurrent: true, device: "iPhone", active: 99),
            TlkSessionInfo(hash: 2, isUnconfirmed: true, device: "New", active: 50),
            TlkSessionInfo(hash: 1, device: "Mac", active: 40),
        ])
        let keyring = TlkPushKeyring(vault: TlkMemoryVault())
        try keyring.store(TlkPushKey.generate(), account: 8)
        let sessions = TlkSessions(transport: server, account: 8, keyring: keyring)

        let list = try await sessions.list()
        XCTAssertEqual(list.current?.device, "iPhone")
        XCTAssertEqual(list.unconfirmed.map(\.hash), [2])
        XCTAssertEqual(list.others.map(\.hash), [1, 3])
        XCTAssertEqual(list.ttlDays, 180)

        do {
            try await sessions.terminate(0)
            XCTFail("the current session is not terminated")
        } catch {
            XCTAssertEqual(error as? TlkSessionsError, .currentSession)
        }
        try await sessions.terminate(3)
        let afterOne = try await sessions.list()
        XCTAssertEqual(afterOne.others.map(\.hash), [1])
        try await sessions.terminateOthers()
        let afterAll = try await sessions.list()
        XCTAssertEqual(afterAll.others, [])
        XCTAssertEqual(afterAll.unconfirmed, [])

        let approved = try await sessions.approveLogin(link: "tg://login?token=AQID")
        XCTAssertEqual(approved.device, "MacBook")
        do {
            _ = try await sessions.approveLogin(link: "https://example.com")
            XCTFail("not a login link")
        } catch {}

        let token = try await sessions.signOut()
        XCTAssertEqual(token, Data([7]))
        XCTAssertEqual(try keyring.entries(), [])
    }
}
