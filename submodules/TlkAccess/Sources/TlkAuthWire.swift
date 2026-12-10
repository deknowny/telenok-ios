import Foundation

// The calls sign-in and sessions make and the answers they get, in the module's own terms. The network is a protocol
// (TlkAuthTransport): on step 2 the mthell path implements it with K2's typed TL (`auth.*`, `account.*`), so the
// whole flow — migrations, password, QR, errors — is tested on the host without a network and without MtProtoKit.

/// How the code may be delivered (`auth.sentCodeType*`).
public enum TlkCodeKind: Hashable, Sendable, Codable {
    /// A message in another signed-in app.
    case app
    case sms
    case call
    /// A missed call from a number with this pattern; the digits are its tail.
    case flashCall(pattern: String)
    case missedCall(prefix: String)
    case email(pattern: String)
    /// A Fragment anonymous number: the code is on this page.
    case fragment(url: String)
    case smsWord(beginning: String?)
    case smsPhrase(beginning: String?)
    /// The server wants a login e-mail set up first (`sentCodeTypeSetUpEmailRequired`); not supported here yet.
    case setUpEmail
}

/// `auth.sentCode`: the code went out.
public struct TlkSentCode: Hashable, Sendable, Codable {
    public var phoneCodeHash: String
    public var kind: TlkCodeKind
    /// Digits in the code, when the kind has a fixed length.
    public var length: Int?
    /// What `auth.resendCode` would use next.
    public var next: TlkCodeKind?
    /// Seconds before `next` may be asked for.
    public var timeout: Int32?
    /// A code sent by e-mail: the login e-mail may be reset after this many seconds
    /// (`reset_available_period`; 0 — at once, nil — not offered).
    public var emailResetPeriod: Int32?
    /// A code sent by e-mail: a reset is already asked for and the code goes another way at this date
    /// (`reset_pending_date`, unix time).
    public var emailResetPendingDate: Int32?

    public init(phoneCodeHash: String, kind: TlkCodeKind, length: Int? = nil, next: TlkCodeKind? = nil, timeout: Int32? = nil, emailResetPeriod: Int32? = nil, emailResetPendingDate: Int32? = nil) {
        self.phoneCodeHash = phoneCodeHash
        self.kind = kind
        self.length = length
        self.next = next
        self.timeout = timeout
        self.emailResetPeriod = emailResetPeriod
        self.emailResetPendingDate = emailResetPendingDate
    }
}

/// A finished sign-in (`auth.authorization`).
public struct TlkAuthorization: Hashable, Sendable, Codable {
    public var userID: Int64
    /// The DC that holds the account: the session's home from now on.
    public var dc: Int32
    public var isNewAccount: Bool
    /// `future_auth_token`, kept for the next sign-in of the same number (`auth.sendCode` settings).
    public var futureAuthToken: Data?
    /// The signed-in `User` as the server sent it (TL, this layer), for the old storage while it still keeps the
    /// account's own peer (step 2); nil from tests and from answers that carry no user.
    public var user: Data?
    /// `otherwise_relogin_days`: the server asks to set a password up, or sign-in will be needed again.
    public var reloginDays: Int32?

    public init(userID: Int64, dc: Int32, isNewAccount: Bool = false, futureAuthToken: Data? = nil, user: Data? = nil, reloginDays: Int32? = nil) {
        self.userID = userID
        self.dc = dc
        self.isNewAccount = isNewAccount
        self.futureAuthToken = futureAuthToken
        self.user = user
        self.reloginDays = reloginDays
    }
}

/// `help.termsOfService` that comes with `auth.authorizationSignUpRequired`.
public struct TlkTerms: Hashable, Sendable, Codable {
    public var id: String
    public var text: String
    public var minAgeConfirm: Int32?
    public var popup: Bool

    public init(id: String, text: String, minAgeConfirm: Int32? = nil, popup: Bool = false) {
        self.id = id
        self.text = text
        self.minAgeConfirm = minAgeConfirm
        self.popup = popup
    }
}

/// `account.password`, the parts sign-in needs.
public struct TlkPasswordInfo: Hashable, Sendable, Codable {
    public var hasPassword: Bool
    public var hint: String?
    public var hasRecovery: Bool
    public var algo: TlkPasswordAlgo?
    public var challenge: TlkSRPChallenge?
    /// The date a requested password reset takes effect (`pending_reset_date`).
    public var pendingResetDate: Int32?

    public init(hasPassword: Bool, hint: String? = nil, hasRecovery: Bool = false, algo: TlkPasswordAlgo? = nil, challenge: TlkSRPChallenge? = nil, pendingResetDate: Int32? = nil) {
        self.hasPassword = hasPassword
        self.hint = hint
        self.hasRecovery = hasRecovery
        self.algo = algo
        self.challenge = challenge
        self.pendingResetDate = pendingResetDate
    }
}

/// One signed-in device (`authorization`).
public struct TlkSessionInfo: Hashable, Sendable, Codable {
    /// 0 for this device.
    public var hash: Int64
    public var isCurrent: Bool
    public var isOfficialApp: Bool
    /// Signed in with the code, waiting for the password.
    public var isPasswordPending: Bool
    /// Signed in recently and not yet confirmed (`unconfirmed`): the app asks «was it you?».
    public var isUnconfirmed: Bool
    public var device: String
    public var platform: String
    public var systemVersion: String
    public var appName: String
    public var appVersion: String
    public var apiID: Int32
    public var created: Int32
    public var active: Int32
    public var ip: String
    public var country: String
    public var region: String
    public var acceptsSecretChats: Bool
    public var acceptsCalls: Bool

    public init(hash: Int64, isCurrent: Bool = false, isOfficialApp: Bool = false, isPasswordPending: Bool = false, isUnconfirmed: Bool = false, device: String = "", platform: String = "", systemVersion: String = "", appName: String = "", appVersion: String = "", apiID: Int32 = 0, created: Int32 = 0, active: Int32 = 0, ip: String = "", country: String = "", region: String = "", acceptsSecretChats: Bool = true, acceptsCalls: Bool = true) {
        self.hash = hash
        self.isCurrent = isCurrent
        self.isOfficialApp = isOfficialApp
        self.isPasswordPending = isPasswordPending
        self.isUnconfirmed = isUnconfirmed
        self.device = device
        self.platform = platform
        self.systemVersion = systemVersion
        self.appName = appName
        self.appVersion = appVersion
        self.apiID = apiID
        self.created = created
        self.active = active
        self.ip = ip
        self.country = country
        self.region = region
        self.acceptsSecretChats = acceptsSecretChats
        self.acceptsCalls = acceptsCalls
    }
}

/// `codeSettings` of `auth.sendCode`.
public struct TlkCodeSettings: Hashable, Sendable, Codable {
    public var allowAppHash: Bool
    public var currentNumber: Bool
    public var allowFlashCall: Bool
    public var allowMissedCall: Bool
    /// Tokens of earlier sign-ins on this device (`logout_tokens`), newest first, at most 20.
    public var logoutTokens: [Data]

    public init(allowAppHash: Bool = false, currentNumber: Bool = false, allowFlashCall: Bool = false, allowMissedCall: Bool = false, logoutTokens: [Data] = []) {
        self.allowAppHash = allowAppHash
        self.currentNumber = currentNumber
        self.allowFlashCall = allowFlashCall
        self.allowMissedCall = allowMissedCall
        self.logoutTokens = Array(logoutTokens.prefix(20))
    }
}

/// A call to the server.
public enum TlkAuthCall: Hashable, Sendable {
    case sendCode(phone: String, settings: TlkCodeSettings)
    case resendCode(phone: String, hash: String)
    case cancelCode(phone: String, hash: String)
    /// The code did not come: tell the server with the mobile network code (`auth.reportMissingCode`).
    case reportMissingCode(phone: String, hash: String, mnc: String)
    case signIn(phone: String, hash: String, code: String)
    case signUp(phone: String, hash: String, firstName: String, lastName: String)
    case getPassword
    case checkPassword(TlkSRPProof)
    case requestPasswordRecovery
    case recoverPassword(code: String)
    case exportLoginToken(exceptIDs: [Int64])
    case importLoginToken(Data)
    /// Approve a QR shown by another device (`auth.acceptLoginToken`).
    case acceptLoginToken(Data)
    case logOut
    case getAuthorizations
    case resetAuthorization(hash: Int64)
    case resetAuthorizations
    /// The code went to the login e-mail: sign in with it (`auth.signIn` with `emailVerificationCode`).
    case signInWithEmail(phone: String, hash: String, code: String)
    /// `sentCodeTypeSetUpEmailRequired`: send a code to this new login e-mail
    /// (`account.sendVerifyEmailCode`, `emailVerifyPurposeLoginSetup`).
    case sendLoginEmailCode(phone: String, hash: String, email: String)
    /// Confirm the login e-mail with its code (`account.verifyEmail`, `emailVerifyPurposeLoginSetup`).
    case verifyLoginEmail(phone: String, hash: String, code: String)
    /// The login e-mail is lost: the code goes another way (`auth.resetLoginEmail`).
    case resetLoginEmail(phone: String, hash: String)
    /// Forgotten password with no way to recover it: the account is deleted and made anew
    /// (`account.deleteAccount` without a password, as the old app's «Reset account»).
    case deleteAccount(reason: String)
    /// Pushes to this device (`account.registerDevice`): APNs is token type 1, VoIP 9; `secret` is the push key.
    case registerDevice(tokenType: Int32, token: String, sandbox: Bool, secret: Data, otherUIDs: [Int64])
    case unregisterDevice(tokenType: Int32, token: String, otherUIDs: [Int64])
    /// A new account without telling the contacts who have the number (`auth.signUp` with `no_joined_notifications`).
    case signUpSilently(phone: String, hash: String, firstName: String, lastName: String)
    /// What the device's passkey must sign (`auth.initPasskeyLogin`): WebAuthn request options as JSON.
    case initPasskeyLogin
    /// Sign in with the signed passkey assertion (`auth.finishPasskeyLogin`). `from` is the DC and its auth key the
    /// options came from, when the passkey's account lives on another DC.
    case finishPasskeyLogin(TlkPasskeyAssertion, from: TlkPasskeyOrigin?)
}

/// A passkey assertion as `ASAuthorizationPlatformPublicKeyCredentialAssertion` gives it (`inputPasskeyCredentialPublicKey`
/// with `inputPasskeyResponseLogin`).
public struct TlkPasskeyAssertion: Hashable, Sendable {
    /// The credential id, base64url.
    public var id: String
    /// `clientDataJSON` as text.
    public var clientData: String
    public var authenticatorData: Data
    public var signature: Data
    /// The user handle as text: `"<dc>:<…>"` for Telegram's passkeys.
    public var userHandle: String

    public init(id: String, clientData: String, authenticatorData: Data, signature: Data, userHandle: String) {
        self.id = id
        self.clientData = clientData
        self.authenticatorData = authenticatorData
        self.signature = signature
        self.userHandle = userHandle
    }

    /// The DC the passkey's account lives on, from the user handle (nil when it does not say).
    public var datacenter: Int32? {
        let parts = self.userHandle.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count >= 2 else {
            return nil
        }
        return Int32(parts[0])
    }
}

/// Where passkey options were asked for (`from_dc_id`, `from_auth_key_id`).
public struct TlkPasskeyOrigin: Hashable, Sendable {
    public var dc: Int32
    public var authKeyID: Int64

    public init(dc: Int32, authKeyID: Int64) {
        self.dc = dc
        self.authKeyID = authKeyID
    }
}

/// An answer.
public enum TlkAuthReply: Hashable, Sendable {
    case sentCode(TlkSentCode)
    /// `auth.sentCodeSuccess`: signed in without a code (a future auth token worked).
    case signedIn(TlkAuthorization)
    case authorization(TlkAuthorization)
    case signUpRequired(TlkTerms?)
    case password(TlkPasswordInfo)
    case recoveryEmail(pattern: String)
    case loginToken(Data, expires: Int32)
    case loginTokenMigrate(dc: Int32, token: Data)
    case loginTokenSuccess(TlkAuthorization)
    case loggedOut(futureAuthToken: Data?)
    case sessions([TlkSessionInfo], ttlDays: Int32)
    case session(TlkSessionInfo)
    /// `account.sentEmailCode`: the code went to the new login e-mail.
    case emailCodeSent(pattern: String, length: Int)
    /// `account.emailVerifiedLogin`: the login e-mail is set; the sign-in code went out as `sent`.
    case emailVerified(email: String, sent: TlkSentCode)
    /// `auth.passkeyLoginOptions`: the WebAuthn request options (JSON) the device's passkey signs.
    case passkeyOptions(json: String)
    /// `boolTrue`.
    case done
    /// `boolFalse`.
    case refused
}

/// An RPC error as the server sends it.
public struct TlkRPCError: Error, Hashable, Sendable {
    public let code: Int32
    public let message: String

    public init(code: Int32, message: String) {
        self.code = code
        self.message = message
    }

    /// The number at the end of `X_MIGRATE_4`, `FLOOD_WAIT_30`.
    public var trailingNumber: Int32? {
        guard let last = self.message.split(separator: "_").last else {
            return nil
        }
        return Int32(last)
    }
}

/// What an error means for sign-in and sessions.
public enum TlkAuthFailure: Hashable, Sendable {
    /// `PHONE_MIGRATE_X`, `NETWORK_MIGRATE_X`, `USER_MIGRATE_X`: repeat at DC X.
    case migrate(dc: Int32)
    case floodWait(seconds: Int32)
    case passwordNeeded
    case invalidPhone
    case bannedPhone
    /// Too many tries for this number or password for now.
    case tooManyAttempts
    case invalidCode
    case expiredCode
    case invalidPassword
    /// The SRP challenge was used or expired: fetch a new one.
    case staleChallenge
    case invalidName
    case restart
    case signedOut
    case invalidToken
    /// The e-mail is not accepted (`EMAIL_INVALID`, `EMAIL_NOT_ALLOWED`).
    case invalidEmail
    /// `2FA_CONFIRM_WAIT_X`: the account may be reset after X seconds (the server sent a notice to the
    /// signed-in devices).
    case resetWait(seconds: Int32)
    /// Anything else, as sent.
    case other(TlkRPCError)

    public init(_ error: TlkRPCError) {
        let message = error.message
        if message.hasPrefix("PHONE_MIGRATE_") || message.hasPrefix("NETWORK_MIGRATE_") || message.hasPrefix("USER_MIGRATE_") {
            if let dc = error.trailingNumber {
                self = .migrate(dc: dc)
                return
            }
        }
        if message.hasPrefix(tlkLit("3ruk65uewtfgjcgd6vdceleydrna")) {
            self = .resetWait(seconds: error.trailingNumber ?? 0)
            return
        }
        if message.hasPrefix("FLOOD_WAIT_") || message.hasPrefix(tlkLit("wgulewgdfahtfmjpidbhslglvevjvyi")) {
            self = .floodWait(seconds: error.trailingNumber ?? 0)
            return
        }
        switch message {
        case "SESSION_PASSWORD_NEEDED":
            self = .passwordNeeded
        case "PHONE_NUMBER_INVALID", "PHONE_NUMBER_APP_SIGNUP_FORBIDDEN":
            self = .invalidPhone
        case "PHONE_NUMBER_BANNED":
            self = .bannedPhone
        case "PHONE_NUMBER_FLOOD", "PHONE_PASSWORD_FLOOD", "PASSWORD_RECOVERY_NA":
            self = .tooManyAttempts
        case "EMAIL_INVALID", "EMAIL_NOT_ALLOWED", "EMAIL_NOT_SETUP":
            self = .invalidEmail
        case "PHONE_CODE_INVALID", "PHONE_CODE_EMPTY", "CODE_INVALID", "CODE_EMPTY", "EMAIL_CODE_INVALID":
            self = .invalidCode
        case "PHONE_CODE_EXPIRED", "CODE_EXPIRED", "PASSWORD_RECOVERY_EXPIRED", "EMAIL_VERIFY_EXPIRED":
            self = .expiredCode
        case "PASSWORD_HASH_INVALID":
            self = .invalidPassword
        case "SRP_ID_INVALID", "SRP_PASSWORD_CHANGED":
            self = .staleChallenge
        case "FIRSTNAME_INVALID", "LASTNAME_INVALID":
            self = .invalidName
        case "AUTH_RESTART", "PHONE_CODE_HASH_EMPTY":
            self = .restart
        case "AUTH_KEY_UNREGISTERED", "SESSION_REVOKED", "SESSION_EXPIRED", "USER_DEACTIVATED", "USER_DEACTIVATED_BAN", "AUTH_KEY_PERM_EMPTY":
            self = .signedOut
        case "AUTH_TOKEN_EXPIRED", "AUTH_TOKEN_INVALID", "AUTH_TOKEN_INVALIDX", "AUTH_TOKEN_ALREADY_ACCEPTED", "AUTH_TOKEN_EXCEPTION":
            self = .invalidToken
        default:
            self = .other(error)
        }
    }
}

/// The network as sign-in and sessions see it. `dc` nil is the home DC (the one the next sign-in goes to);
/// `moveHome` changes it after a `*_MIGRATE_X` — the mthell path switches its main session there.
public protocol TlkAuthTransport: Sendable {
    func send(_ call: TlkAuthCall, dc: Int32?) async throws -> TlkAuthReply
    func moveHome(to dc: Int32) async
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
