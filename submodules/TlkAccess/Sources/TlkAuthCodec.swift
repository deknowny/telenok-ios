import Foundation

/// Sign-in and sessions calls as bytes, and their answers back: the TL of the layer the app speaks
/// (submodules/TelegramApi/swift_scheme.tl). This is what puts `TlkAuthTransport` on any transport that carries raw
/// RPC bodies (`TlkRawRPC`): the mthell session today, K2's typed TL once it is in the fork. Only what sign-in reads
/// is decoded; the signed-in `User` stays bytes (`TlkAuthorization.user`).
public struct TlkAuthCodec: Sendable {
    public let apiID: Int32
    public let apiHash: String

    public init(apiID: Int32, apiHash: String) {
        self.apiID = apiID
        self.apiHash = apiHash
    }

    // MARK: Calls

    public func encode(_ call: TlkAuthCall) -> Data {
        var w = TlkTLWriter()
        switch call {
        case let .sendCode(phone, settings):
            w.uint32(0xa677244f)
            w.string(phone)
            w.int32(self.apiID)
            w.string(self.apiHash)
            TlkAuthCodec.writeCodeSettings(settings, into: &w)
        case let .resendCode(phone, hash):
            w.uint32(0xcae47523)
            w.int32(0)
            w.string(phone)
            w.string(hash)
        case let .cancelCode(phone, hash):
            w.uint32(0x1f040578)
            w.string(phone)
            w.string(hash)
        case let .reportMissingCode(phone, hash, mnc):
            w.uint32(0xcb9deff6)
            w.string(phone)
            w.string(hash)
            w.string(mnc)
        case let .signIn(phone, hash, code):
            w.uint32(0x8d52a951)
            w.int32(1 << 0)
            w.string(phone)
            w.string(hash)
            w.string(code)
        case let .signInWithEmail(phone, hash, code):
            w.uint32(0x8d52a951)
            w.int32(1 << 1)
            w.string(phone)
            w.string(hash)
            TlkAuthCodec.writeEmailCode(code, into: &w)
        case let .signUp(phone, hash, firstName, lastName):
            w.uint32(0xaac7b717)
            w.int32(0)
            w.string(phone)
            w.string(hash)
            w.string(firstName)
            w.string(lastName)
        case .getPassword:
            w.uint32(0x548a30f5)
        case let .checkPassword(proof):
            w.uint32(0xd18b4d16)
            w.uint32(0xd27ff082)
            w.int64(proof.id)
            w.bytes(proof.a)
            w.bytes(proof.m1)
        case .requestPasswordRecovery:
            w.uint32(0xd897bc66)
        case let .recoverPassword(code):
            w.uint32(0x37096c70)
            w.int32(0)
            w.string(code)
        case let .exportLoginToken(exceptIDs):
            w.uint32(0xb7e085fe)
            w.int32(self.apiID)
            w.string(self.apiHash)
            w.vectorInt64(exceptIDs)
        case let .importLoginToken(token):
            w.uint32(0x95ac5ce4)
            w.bytes(token)
        case let .acceptLoginToken(token):
            w.uint32(0xe894ad4d)
            w.bytes(token)
        case .logOut:
            w.uint32(0x3e72ba19)
        case .getAuthorizations:
            w.uint32(0xe320c158)
        case let .resetAuthorization(hash):
            w.uint32(0xdf77f3bc)
            w.int64(hash)
        case .resetAuthorizations:
            w.uint32(0x9fab0d1a)
        case let .sendLoginEmailCode(phone, hash, email):
            w.uint32(0x98e037bb)
            TlkAuthCodec.writeLoginSetup(phone: phone, hash: hash, into: &w)
            w.string(email)
        case let .verifyLoginEmail(phone, hash, code):
            w.uint32(0x032da4cf)
            TlkAuthCodec.writeLoginSetup(phone: phone, hash: hash, into: &w)
            TlkAuthCodec.writeEmailCode(code, into: &w)
        case let .resetLoginEmail(phone, hash):
            w.uint32(0x7e960193)
            w.string(phone)
            w.string(hash)
        case let .deleteAccount(reason):
            w.uint32(0xa2c0cf74)
            w.int32(0)
            w.string(reason)
        case let .registerDevice(tokenType, token, sandbox, secret, otherUIDs):
            w.uint32(0xec86017a)
            w.int32(0)
            w.int32(tokenType)
            w.string(token)
            w.bool(sandbox)
            w.bytes(secret)
            w.vectorInt64(otherUIDs)
        case let .unregisterDevice(tokenType, token, otherUIDs):
            w.uint32(0x6a0d3206)
            w.int32(tokenType)
            w.string(token)
            w.vectorInt64(otherUIDs)
        case let .signUpSilently(phone, hash, firstName, lastName):
            w.uint32(0xaac7b717)
            w.int32(1 << 0)
            w.string(phone)
            w.string(hash)
            w.string(firstName)
            w.string(lastName)
        case .initPasskeyLogin:
            w.uint32(0x518ad0b7)
            w.int32(self.apiID)
            w.string(self.apiHash)
        case let .finishPasskeyLogin(assertion, origin):
            w.uint32(0x9857ad07)
            w.int32(origin == nil ? 0 : 1 << 0)
            // inputPasskeyCredentialPublicKey: the raw id is the same base64url id, as the old app sent it.
            w.uint32(0x3c27b78f)
            w.string(assertion.id)
            w.string(assertion.id)
            w.uint32(0xc31fc14a)
            w.uint32(0x7d748d04)
            w.string(assertion.clientData)
            w.bytes(assertion.authenticatorData)
            w.bytes(assertion.signature)
            w.string(assertion.userHandle)
            if let origin = origin {
                w.int32(origin.dc)
                w.int64(origin.authKeyID)
            }
        }
        return w.data
    }

    /// The TL function's name, for logs (never the arguments: they hold codes and proofs).
    public static func name(of call: TlkAuthCall) -> String {
        switch call {
        case .sendCode: return "auth.sendCode"
        case .resendCode: return "auth.resendCode"
        case .cancelCode: return "auth.cancelCode"
        case .reportMissingCode: return tlkLit("njawyfr7aknjkuicvyvmyn5zczo6rxjbxu5a")
        case .signIn, .signInWithEmail: return "auth.signIn"
        case .signUp, .signUpSilently: return "auth.signUp"
        case .initPasskeyLogin: return "auth.initPasskeyLogin"
        case .finishPasskeyLogin: return "auth.finishPasskeyLogin"
        case .getPassword: return tlkLit("s2dz46hsdevu5eyhpxdvkahpt4glzwq")
        case .checkPassword: return tlkLit("xtbbxlleuku44mysrli4lsjddykry")
        case .requestPasswordRecovery: return tlkLit("xlvj4swe3lxlu6nq4e4mkyfpbajpoutxtqkysdwjdv724")
        case .recoverPassword: return tlkLit("h3hkwymzudbqhqemypko23tatpegqjc5")
        case .exportLoginToken: return tlkLit("owvv4hzoq65oausn25e6katzk4ew3zivkm")
        case .importLoginToken: return tlkLit("owvv4hzorox6ausn25e6katzk4ew3zivkm")
        case .acceptLoginToken: return tlkLit("owvv4hzoqoq7gwcp25e6katzk4ew3zivkm")
        case .logOut: return "auth.logOut"
        case .getAuthorizations: return tlkLit("ay55pxccrhjqsewzdgldm5di2w56ik2327y75syx")
        case .resetAuthorization: return tlkLit("54pw2xlsq7kblsiz7wfwk2mnviiyjehnjdj6ldv23m")
        case .resetAuthorizations: return tlkLit("cth6vq5k5kjm5tqkisiv3nnyvq626g66gyq72ti")
        case .sendLoginEmailCode: return tlkLit("7s5ynhjavkobnnynkerbtnflugxipbsu5oiduwplxk4q")
        case .verifyLoginEmail: return tlkLit("s2dz46hsdevu5aqhpp7fecwzqubkpuq")
        case .resetLoginEmail: return tlkLit("h3hkwymzudbrhsuo5le5uzt5vxjgmp2v")
        case .deleteAccount: return tlkLit("ow6usgdvrs3l4wk2z5qp4acrli7g36y6je")
        case .registerDevice: return tlkLit("njlxweled2f4wtavxuhnmmfpbv36v2bhxi5a")
        case .unregisterDevice: return tlkLit("ctm73rhr62bzhxqqo6au5nfeviy2opwpfet7awy")
        }
    }

    // MARK: Answers

    /// Reads the answer to `call`. `dc` is where it was sent: it becomes `TlkAuthorization.dc`.
    public func decode(_ data: Data, for call: TlkAuthCall, dc: Int32) throws -> TlkAuthReply {
        var r = TlkTLReader(data)
        switch call {
        case .sendCode, .resendCode, .resetLoginEmail:
            return try TlkAuthCodec.readSentCode(&r, dc: dc)
        case .signIn, .signInWithEmail, .checkPassword, .recoverPassword, .finishPasskeyLogin:
            return try TlkAuthCodec.readAuthorization(&r, dc: dc, isNewAccount: false)
        case .signUp, .signUpSilently:
            return try TlkAuthCodec.readAuthorization(&r, dc: dc, isNewAccount: true)
        case .initPasskeyLogin:
            let constructor = try r.uint32()
            guard constructor == 0xe2037789 else {
                throw TlkTLError.unexpected(constructor: constructor, at: "auth.PasskeyLoginOptions")
            }
            let json = try r.uint32()
            guard json == 0x7d748d04 else {
                throw TlkTLError.unexpected(constructor: json, at: "DataJSON")
            }
            return .passkeyOptions(json: try r.string())
        case .getPassword:
            return .password(try TlkAuthCodec.readPassword(&r))
        case .requestPasswordRecovery:
            let constructor = try r.uint32()
            guard constructor == 0x137948a5 else {
                throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("owvv4hzowkr6gtsizr364n3vlizhj2yciq"))
            }
            return .recoveryEmail(pattern: try r.string())
        case .exportLoginToken, .importLoginToken:
            return try TlkAuthCodec.readLoginToken(&r, dc: dc)
        case .acceptLoginToken:
            return .session(try TlkAuthCodec.readSession(&r))
        case .logOut:
            let constructor = try r.uint32()
            guard constructor == 0xc3a2835f else {
                throw TlkTLError.unexpected(constructor: constructor, at: "auth.LoggedOut")
            }
            let flags = try r.int32()
            return try .loggedOut(futureAuthToken: TlkTL.flag(flags, 0) ? r.bytes() : nil)
        case .getAuthorizations:
            let constructor = try r.uint32()
            guard constructor == 0x4bff8ea0 else {
                throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("njlxweled2f4w7yfvyh4unvdavjpx5zbw4wa"))
            }
            let ttl = try r.int32()
            let count = try r.vectorCount(at: "Vector<Authorization>")
            var sessions: [TlkSessionInfo] = []
            for _ in 0 ..< count {
                sessions.append(try TlkAuthCodec.readSession(&r))
            }
            return .sessions(sessions, ttlDays: ttl)
        case .sendLoginEmailCode:
            let constructor = try r.uint32()
            guard constructor == 0x811f854f else {
                throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("ow6usgdvrs3l43s2zvy46cdrkayudyiula"))
            }
            let pattern = try r.string()
            return .emailCodeSent(pattern: pattern, length: Int(try r.int32()))
        case .verifyLoginEmail:
            let constructor = try r.uint32()
            switch constructor {
            case 0xe1bb0d61:
                let email = try r.string()
                switch try TlkAuthCodec.readSentCode(&r, dc: dc) {
                case let .sentCode(sent):
                    return .emailVerified(email: email, sent: sent)
                case let other:
                    // A future auth token signed the number in right away.
                    return other
                }
            case 0x2b96cd1b:
                throw TlkTLError.unexpected(constructor: constructor, at: "account.emailVerified (not a login setup)")
            default:
                throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("ow6usgdvrs3l46csyjwomm3vjm2gjzyvle"))
            }
        case .cancelCode, .reportMissingCode, .resetAuthorization, .resetAuthorizations, .deleteAccount, .registerDevice, .unregisterDevice:
            return try r.bool() ? .done : .refused
        }
    }

    // MARK: Writers

    static func writeCodeSettings(_ settings: TlkCodeSettings, into w: inout TlkTLWriter) {
        var flags: Int32 = 0
        if settings.allowFlashCall {
            flags |= 1 << 0
        }
        if settings.currentNumber {
            flags |= 1 << 1
        }
        if settings.allowAppHash {
            flags |= 1 << 4
        }
        if settings.allowMissedCall {
            flags |= 1 << 5
        }
        if !settings.logoutTokens.isEmpty {
            flags |= 1 << 6
        }
        w.uint32(0xad253d78)
        w.int32(flags)
        if !settings.logoutTokens.isEmpty {
            w.vectorBytes(settings.logoutTokens)
        }
    }

    static func writeLoginSetup(phone: String, hash: String, into w: inout TlkTLWriter) {
        w.uint32(0x4345be73)
        w.string(phone)
        w.string(hash)
    }

    static func writeEmailCode(_ code: String, into w: inout TlkTLWriter) {
        w.uint32(0x922e55a9)
        w.string(code)
    }

    // MARK: Readers

    static func readSentCode(_ r: inout TlkTLReader, dc: Int32) throws -> TlkAuthReply {
        let constructor = try r.uint32()
        switch constructor {
        case 0x5e002502:
            let flags = try r.int32()
            let type = try TlkAuthCodec.readSentCodeType(&r)
            let hash = try r.string()
            let next = try TlkTL.flag(flags, 1) ? TlkAuthCodec.readCodeType(&r) : nil
            let timeout = try TlkTL.flag(flags, 2) ? r.int32() : nil
            return .sentCode(TlkSentCode(phoneCodeHash: hash, kind: type.kind, length: type.length, next: next, timeout: timeout, emailResetPeriod: type.resetPeriod, emailResetPendingDate: type.resetPendingDate))
        case 0x2390fe44:
            switch try TlkAuthCodec.readAuthorization(&r, dc: dc, isNewAccount: false) {
            case let .authorization(authorization):
                return .signedIn(authorization)
            case let other:
                return other
            }
        case 0xf8827ebf:
            // Sign-in behind a paid subscription (store purchase): not offered here.
            throw TlkRPCError(code: 400, message: "AUTH_PAYMENT_REQUIRED")
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "auth.SentCode")
        }
    }

    /// `auth.SentCodeType`: the kind, the code's length and, for an e-mail code, when the login e-mail may be reset.
    struct SentCodeType {
        var kind: TlkCodeKind
        var length: Int?
        var resetPeriod: Int32? = nil
        var resetPendingDate: Int32? = nil
    }

    static func readSentCodeType(_ r: inout TlkTLReader) throws -> SentCodeType {
        let (kind, length, resetPeriod, resetPendingDate) = try TlkAuthCodec.readSentCodeTypeFields(&r)
        return SentCodeType(kind: kind, length: length, resetPeriod: resetPeriod, resetPendingDate: resetPendingDate)
    }

    private static func readSentCodeTypeFields(_ r: inout TlkTLReader) throws -> (TlkCodeKind, Int?, Int32?, Int32?) {
        let constructor = try r.uint32()
        switch constructor {
        case 0x3dbb5986:
            return (.app, Int(try r.int32()), nil, nil)
        case 0xc000bba2:
            return (.sms, Int(try r.int32()), nil, nil)
        case 0x5353e5a7:
            return (.call, Int(try r.int32()), nil, nil)
        case 0xab03c6d9:
            return (.flashCall(pattern: try r.string()), nil, nil, nil)
        case 0x82006484:
            let prefix = try r.string()
            return (.missedCall(prefix: prefix), Int(try r.int32()), nil, nil)
        case 0xf450f59b:
            let flags = try r.int32()
            let pattern = try r.string()
            let length = Int(try r.int32())
            let resetPeriod = try TlkTL.flag(flags, 3) ? r.int32() : nil
            let resetPendingDate = try TlkTL.flag(flags, 4) ? r.int32() : nil
            return (.email(pattern: pattern), length, resetPeriod, resetPendingDate)
        case 0xa5491dea:
            _ = try r.int32()
            return (.setUpEmail, nil, nil, nil)
        case 0xd9565c39:
            let url = try r.string()
            return (.fragment(url: url), Int(try r.int32()), nil, nil)
        case 0x009fd736:
            // Firebase SMS is never asked for (`allow_firebase` is off); read as a plain SMS.
            let flags = try r.int32()
            if TlkTL.flag(flags, 0) {
                _ = try r.bytes()
            }
            if TlkTL.flag(flags, 2) {
                _ = try r.int64()
                _ = try r.bytes()
            }
            if TlkTL.flag(flags, 1) {
                _ = try r.string()
                _ = try r.int32()
            }
            return (.sms, Int(try r.int32()), nil, nil)
        case 0xa416ac81:
            let flags = try r.int32()
            return try (.smsWord(beginning: TlkTL.flag(flags, 0) ? r.string() : nil), nil, nil, nil)
        case 0xb37794af:
            let flags = try r.int32()
            return try (.smsPhrase(beginning: TlkTL.flag(flags, 0) ? r.string() : nil), nil, nil, nil)
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("r5nzuqpjvdquznos256raonihbqa"))
        }
    }

    static func readCodeType(_ r: inout TlkTLReader) throws -> TlkCodeKind {
        let constructor = try r.uint32()
        switch constructor {
        case 0x72a3158c:
            return .sms
        case 0x741cd3e3:
            return .call
        case 0x226ccefb:
            return .flashCall(pattern: "")
        case 0xd61ad6ee:
            return .missedCall(prefix: "")
        case 0x06ed998c:
            return .fragment(url: "")
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "auth.CodeType")
        }
    }

    static func readAuthorization(_ r: inout TlkTLReader, dc: Int32, isNewAccount: Bool) throws -> TlkAuthReply {
        let constructor = try r.uint32()
        switch constructor {
        case 0x2ea2c0d4:
            let flags = try r.int32()
            let reloginDays = try TlkTL.flag(flags, 1) ? r.int32() : nil
            if TlkTL.flag(flags, 0) {
                _ = try r.int32()
            }
            let futureAuthToken = try TlkTL.flag(flags, 2) ? r.bytes() : nil
            // `user` ends the object: kept as it came, its id read from the header.
            let user = r.rest
            let userID = try TlkAuthCodec.readUserID(&r)
            return .authorization(TlkAuthorization(userID: userID, dc: dc, isNewAccount: isNewAccount, futureAuthToken: futureAuthToken, user: user, reloginDays: reloginDays))
        case 0x44747e9a:
            let flags = try r.int32()
            return try .signUpRequired(TlkTL.flag(flags, 0) ? TlkAuthCodec.readTerms(&r) : nil)
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("xtbbxlleqc2n6oawvdm4zwzadaebm"))
        }
    }

    static func readUserID(_ r: inout TlkTLReader) throws -> Int64 {
        let constructor = try r.uint32()
        switch constructor {
        case 0xd3bc4b7a:
            return try r.int64()
        case 0xb1b8cc83:
            _ = try r.int32()
            _ = try r.int32()
            return try r.int64()
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "User")
        }
    }

    static func readTerms(_ r: inout TlkTLReader) throws -> TlkTerms {
        let constructor = try r.uint32()
        guard constructor == 0x780a0310 else {
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("t6azcz5jem5bfgiri3ywofxotyfk3wy"))
        }
        let flags = try r.int32()
        let json = try r.uint32()
        guard json == 0x7d748d04 else {
            throw TlkTLError.unexpected(constructor: json, at: "DataJSON")
        }
        let id = try r.string()
        let text = try r.string()
        let count = try r.vectorCount(at: "Vector<MessageEntity>")
        for _ in 0 ..< count {
            try TlkAuthCodec.skipEntity(&r)
        }
        let minAge = try TlkTL.flag(flags, 1) ? r.int32() : nil
        return TlkTerms(id: id, text: text, minAgeConfirm: minAge, popup: TlkTL.flag(flags, 0))
    }

    /// Message entities of the terms: the screen shows the text plain, so they are only stepped over.
    static func skipEntity(_ r: inout TlkTLReader) throws {
        let constructor = try r.uint32()
        switch constructor {
        case 0xbb92ba95, 0xfa04579d, 0x6f635b0d, 0x6cef8ac7, 0x6ed02538, 0x64e475c2, 0xbd610bc9, 0x826f8b60, 0x28a20571,
             0x9b69e34b, 0x4c4e743f, 0x9c4e7e8b, 0xbf0693d4, 0x761e6af4, 0x32ca960f, 0x71777116, 0x0652c1c5, 0xfdabbfcd:
            _ = try r.int32()
            _ = try r.int32()
        case 0x73924be0, 0x76a6d327, 0xc6c1e5a7:
            _ = try r.int32()
            _ = try r.int32()
            _ = try r.string()
        case 0xdc7b1140, 0xc8cf05f8:
            _ = try r.int32()
            _ = try r.int32()
            _ = try r.int64()
        case 0xf1ccaaac:
            _ = try r.int32()
            _ = try r.int32()
            _ = try r.int32()
        case 0x904ac7c7:
            _ = try r.int32()
            _ = try r.int32()
            _ = try r.int32()
            _ = try r.int32()
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "MessageEntity")
        }
    }

    static func readPassword(_ r: inout TlkTLReader) throws -> TlkPasswordInfo {
        let constructor = try r.uint32()
        guard constructor == 0x957b50fb else {
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("bo7r2bdhuyeqardf3b2mlooh6u"))
        }
        let flags = try r.int32()
        let hasPassword = TlkTL.flag(flags, 2)
        var algo: TlkPasswordAlgo?
        var challenge: TlkSRPChallenge?
        if hasPassword {
            algo = try TlkAuthCodec.readPasswordAlgo(&r)
            let b = try r.bytes()
            let id = try r.int64()
            challenge = TlkSRPChallenge(id: id, b: b)
        }
        let hint = try TlkTL.flag(flags, 3) ? r.string() : nil
        if TlkTL.flag(flags, 4) {
            _ = try r.string()
        }
        _ = try TlkAuthCodec.readPasswordAlgo(&r)
        try TlkAuthCodec.skipSecureAlgo(&r)
        _ = try r.bytes()
        let pendingResetDate = try TlkTL.flag(flags, 5) ? r.int32() : nil
        if TlkTL.flag(flags, 6) {
            _ = try r.string()
        }
        return TlkPasswordInfo(hasPassword: hasPassword, hint: hint, hasRecovery: TlkTL.flag(flags, 0), algo: algo, challenge: challenge, pendingResetDate: pendingResetDate)
    }

    /// nil for `passwordKdfAlgoUnknown` (the app must be updated to check this password).
    static func readPasswordAlgo(_ r: inout TlkTLReader) throws -> TlkPasswordAlgo? {
        let constructor = try r.uint32()
        switch constructor {
        case 0xd45ab096:
            return nil
        case 0x3a912d4a:
            let salt1 = try r.bytes()
            let salt2 = try r.bytes()
            let g = try r.int32()
            let p = try r.bytes()
            return TlkPasswordAlgo(salt1: salt1, salt2: salt2, g: g, p: p)
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "PasswordKdfAlgo")
        }
    }

    static func skipSecureAlgo(_ r: inout TlkTLReader) throws {
        let constructor = try r.uint32()
        switch constructor {
        case 0x004a8537:
            return
        case 0xbbf2dda0, 0x86471d92:
            _ = try r.bytes()
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: tlkLit("i65usatsq6jpctsm2rvpqak3lu5uhyqxki"))
        }
    }

    static func readLoginToken(_ r: inout TlkTLReader, dc: Int32) throws -> TlkAuthReply {
        let constructor = try r.uint32()
        switch constructor {
        case 0x629f1980:
            let expires = try r.int32()
            return .loginToken(try r.bytes(), expires: expires)
        case 0x068e9916:
            let target = try r.int32()
            return .loginTokenMigrate(dc: target, token: try r.bytes())
        case 0x390d5c5e:
            switch try TlkAuthCodec.readAuthorization(&r, dc: dc, isNewAccount: false) {
            case let .authorization(authorization):
                return .loginTokenSuccess(authorization)
            case let other:
                return other
            }
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "auth.LoginToken")
        }
    }

    static func readSession(_ r: inout TlkTLReader) throws -> TlkSessionInfo {
        let constructor = try r.uint32()
        guard constructor == 0xad01d61d else {
            throw TlkTLError.unexpected(constructor: constructor, at: "Authorization")
        }
        let flags = try r.int32()
        let hash = try r.int64()
        let device = try r.string()
        let platform = try r.string()
        let systemVersion = try r.string()
        let apiID = try r.int32()
        let appName = try r.string()
        let appVersion = try r.string()
        let created = try r.int32()
        let active = try r.int32()
        let ip = try r.string()
        let country = try r.string()
        let region = try r.string()
        return TlkSessionInfo(
            hash: hash,
            isCurrent: TlkTL.flag(flags, 0),
            isOfficialApp: TlkTL.flag(flags, 1),
            isPasswordPending: TlkTL.flag(flags, 2),
            isUnconfirmed: TlkTL.flag(flags, 5),
            device: device,
            platform: platform,
            systemVersion: systemVersion,
            appName: appName,
            appVersion: appVersion,
            apiID: apiID,
            created: created,
            active: active,
            ip: ip,
            country: country,
            region: region,
            acceptsSecretChats: !TlkTL.flag(flags, 3),
            acceptsCalls: !TlkTL.flag(flags, 4)
        )
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
