import Foundation

// The calls contacts, privacy, the block list and the profile make and the answers they get, in the module's own
// terms. The network is a protocol (TlkCircleTransport): on step 2 the mthell path implements it with K2's typed TL
// (`contacts.*`, `account.*`), so all the logic here is tested on the host without a network and without MtProtoKit.

/// A user as these calls return it: the parts contacts, the block list and the profile need. Ids are the server's
/// (`user.id`); the screens turn them into `TlkPeerID` through the peer service, as K3 packs them.
public struct TlkCircleUser: Hashable, Sendable, Codable {
    public var id: Int64
    public var firstName: String
    public var lastName: String
    public var username: String?
    /// Digits only, nil when hidden.
    public var phone: String?
    public var hasPhoto: Bool
    public var isContact: Bool
    public var isMutualContact: Bool
    public var isBot: Bool
    public var isPremium: Bool

    public init(id: Int64, firstName: String = "", lastName: String = "", username: String? = nil, phone: String? = nil, hasPhoto: Bool = false, isContact: Bool = false, isMutualContact: Bool = false, isBot: Bool = false, isPremium: Bool = false) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.username = username
        self.phone = phone
        self.hasPhoto = hasPhoto
        self.isContact = isContact
        self.isMutualContact = isMutualContact
        self.isBot = isBot
        self.isPremium = isPremium
    }

    /// "First Last", either part may be empty.
    public var displayName: String {
        if self.lastName.isEmpty {
            return self.firstName
        }
        if self.firstName.isEmpty {
            return self.lastName
        }
        return self.firstName + " " + self.lastName
    }
}

/// One phone contact sent to `contacts.importContacts` (`inputPhoneContact`).
public struct TlkPhoneContact: Hashable, Sendable, Codable {
    /// The index inside its batch; the answer refers to contacts by it.
    public var clientID: Int64
    /// Digits only.
    public var phone: String
    public var firstName: String
    public var lastName: String

    public init(clientID: Int64, phone: String, firstName: String, lastName: String) {
        self.clientID = clientID
        self.phone = phone
        self.firstName = firstName
        self.lastName = lastName
    }
}

/// `contacts.importedContacts`.
public struct TlkImportResult: Hashable, Sendable {
    /// client id → user id of the contacts that matched an account.
    public var imported: [Int64: Int64]
    /// client id → how many people already have this number in their contacts (`popularContact.importers`).
    public var importers: [Int64: Int32]
    /// Client ids the server asks to send again later (rate limit).
    public var retry: Set<Int64>
    public var users: [TlkCircleUser]

    public init(imported: [Int64: Int64] = [:], importers: [Int64: Int32] = [:], retry: Set<Int64> = [], users: [TlkCircleUser] = []) {
        self.imported = imported
        self.importers = importers
        self.retry = retry
        self.users = users
    }
}

/// A call to the server.
public enum TlkCircleCall: Hashable, Sendable {
    /// `contacts.getContacts(hash)`.
    case getContacts(hash: Int64)
    case importContacts([TlkPhoneContact])
    /// `contacts.addContact`: add an account seen in a chat, optionally sharing this account's number with it.
    case addContact(userID: Int64, firstName: String, lastName: String, sharePhone: Bool)
    case deleteContacts([Int64])
    /// `contacts.resetSaved`: forget every number imported from this account's devices.
    case resetSavedContacts
    case getPrivacy(TlkPrivacyKey)
    case setPrivacy(TlkPrivacyKey, [TlkPrivacyRule])
    /// `account.getAccountTTL`.
    case getAccountTTL
    case setAccountTTL(days: Int32)
    /// `contacts.getBlocked(offset, limit)`.
    case getBlocked(offset: Int32, limit: Int32)
    case block(userID: Int64)
    case unblock(userID: Int64)
    /// `account.updateProfile`: a nil part is left as it is.
    case updateProfile(firstName: String?, lastName: String?, about: String?)
    case checkUsername(String)
    /// `account.updateUsername`: "" removes it.
    case updateUsername(String)
}

/// An answer.
public enum TlkCircleReply: Hashable, Sendable {
    case contacts([TlkCircleUser], savedCount: Int32)
    case contactsNotModified
    case imported(TlkImportResult)
    case user(TlkCircleUser)
    case privacy([TlkPrivacyRule])
    case accountTTL(days: Int32)
    /// A page of the block list; `total` is the whole list's size: `contacts.blockedSlice.count`, or for
    /// `contacts.blocked` (the rest of the list in one answer) the call's offset + the page's size.
    case blocked([TlkCircleUser], total: Int32)
    /// `boolTrue` / `boolFalse`.
    case bool(Bool)
}

/// An RPC error as the server sends it.
public struct TlkCircleServerError: Error, Hashable, Sendable {
    public let code: Int32
    public let message: String

    public init(code: Int32, message: String) {
        self.code = code
        self.message = message
    }
}

/// What an error means here.
public enum TlkCircleFailure: Hashable, Sendable {
    case floodWait(seconds: Int32)
    case usernameTaken
    case usernameInvalid
    /// The username is for sale on Fragment.
    case usernamePurchasable
    /// `USERNAME_NOT_MODIFIED`: it already was this one.
    case usernameUnchanged
    case nameInvalid
    case aboutTooLong
    case signedOut
    case other(TlkCircleServerError)

    public init(_ error: TlkCircleServerError) {
        let message = error.message
        if message.hasPrefix("FLOOD_WAIT_") || message.hasPrefix(tlkLit("wgulewgdfahtfmjpidbhslglvevjvyi")) {
            self = .floodWait(seconds: message.split(separator: "_").last.flatMap { Int32($0) } ?? 0)
            return
        }
        switch message {
        case "USERNAME_OCCUPIED":
            self = .usernameTaken
        case "USERNAME_INVALID":
            self = .usernameInvalid
        case "USERNAME_PURCHASE_AVAILABLE":
            self = .usernamePurchasable
        case "USERNAME_NOT_MODIFIED":
            self = .usernameUnchanged
        case "FIRSTNAME_INVALID", "LASTNAME_INVALID":
            self = .nameInvalid
        case "ABOUT_TOO_LONG":
            self = .aboutTooLong
        case "AUTH_KEY_UNREGISTERED", "SESSION_REVOKED", "SESSION_EXPIRED", "USER_DEACTIVATED", "USER_DEACTIVATED_BAN":
            self = .signedOut
        default:
            self = .other(error)
        }
    }
}

/// An answer of a kind the call does not expect.
public struct TlkCircleUnexpectedAnswer: Error, Hashable, Sendable {
    public let call: String

    public init(_ call: String) {
        self.call = call
    }
}

/// The network as this module sees it: calls go to the account's home DC.
public protocol TlkCircleTransport: Sendable {
    func send(_ call: TlkCircleCall) async throws -> TlkCircleReply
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
