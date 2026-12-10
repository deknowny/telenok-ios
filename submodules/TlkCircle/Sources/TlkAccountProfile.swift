import Foundation

/// The signed-in account's own profile as the edit screens show it.
public struct TlkOwnProfile: Hashable, Sendable, Codable {
    public var user: TlkCircleUser
    public var about: String

    public init(user: TlkCircleUser, about: String = "") {
        self.user = user
        self.about = about
    }
}

/// What is wrong with a username before it is sent (the old core's local check, plus the length cap the field had).
public enum TlkUsernameProblem: Hashable, Sendable {
    case startsWithUnderscore
    case endsWithUnderscore
    case startsWithDigit
    case tooShort
    case tooLong
    case invalidCharacters
}

public enum TlkUsernameRule {
    public static let minLength = 4
    public static let maxLength = 32

    /// Latin letters, digits and «_»; not starting with a digit or «_», not ending with «_»; 4…32 long. Empty is
    /// fine only with `allowEmpty` (removing the username). The checks run in the old order, so the same input gets
    /// the same message.
    public static func check(_ value: String, allowEmpty: Bool = false) -> TlkUsernameProblem? {
        let length = value.count
        var index = 0
        for character in value {
            if character == "_" {
                if index == 0 {
                    return .startsWithUnderscore
                } else if index == length - 1 {
                    return length < TlkUsernameRule.minLength ? .tooShort : .endsWithUnderscore
                }
            }
            if index == 0 && character >= "0" && character <= "9" {
                return .startsWithDigit
            }
            let isLatin = (character >= "a" && character <= "z") || (character >= "A" && character <= "Z")
            if !(isLatin || (character >= "0" && character <= "9") || character == "_") {
                return .invalidCharacters
            }
            index += 1
        }
        if length < TlkUsernameRule.minLength && (!allowEmpty || length != 0) {
            return .tooShort
        }
        if length > TlkUsernameRule.maxLength {
            return .tooLong
        }
        return nil
    }
}

/// The answer to «is this username free?».
public enum TlkUsernameAvailability: Hashable, Sendable {
    case available
    case taken
    case invalid(TlkUsernameProblem?)
    /// Sold on Fragment.
    case purchasable
}

/// Limits of the name and bio fields.
public enum TlkProfileLimits {
    public static let nameLength = 64
    /// `about_length_limit_default` / `about_length_limit_premium` of the app configuration, when it has none.
    public static let aboutLength = 70
    public static let aboutLengthPremium = 140
}

/// What is wrong with a profile edit before it is sent.
public enum TlkProfileProblem: Error, Hashable, Sendable {
    case emptyFirstName
    case nameTooLong
    case aboutTooLong(limit: Int)
}

/// The account's own name, bio and username on the new core. Values are trimmed and checked here, so the screens
/// and the server see the same text; the profile changes only after the server agrees.
public actor TlkAccountEditor {
    private let transport: any TlkCircleTransport
    private var profile: TlkOwnProfile

    public init(transport: any TlkCircleTransport, profile: TlkOwnProfile) {
        self.transport = transport
        self.profile = profile
    }

    public var current: TlkOwnProfile {
        return self.profile
    }

    /// The name as it will be sent: trimmed; an empty first name is refused (the server would refuse it too).
    public static func cleanName(first: String, last: String) throws -> (first: String, last: String) {
        let first = first.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = last.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !first.isEmpty else {
            throw TlkProfileProblem.emptyFirstName
        }
        guard first.count <= TlkProfileLimits.nameLength, last.count <= TlkProfileLimits.nameLength else {
            throw TlkProfileProblem.nameTooLong
        }
        return (first, last)
    }

    /// The bio as it will be sent: trimmed, within the limit (by characters, as the field counts).
    public static func cleanAbout(_ about: String, limit: Int) throws -> String {
        let about = about.trimmingCharacters(in: .whitespacesAndNewlines)
        guard about.count <= limit else {
            throw TlkProfileProblem.aboutTooLong(limit: limit)
        }
        return about
    }

    @discardableResult
    public func setName(first: String, last: String) async throws -> TlkOwnProfile {
        let name = try TlkAccountEditor.cleanName(first: first, last: last)
        if name.first == self.profile.user.firstName && name.last == self.profile.user.lastName {
            return self.profile
        }
        let user = try await self.update(.updateProfile(firstName: name.first, lastName: name.last, about: nil))
        self.profile.user = user
        return self.profile
    }

    @discardableResult
    public func setAbout(_ about: String, limit: Int = TlkProfileLimits.aboutLength) async throws -> TlkOwnProfile {
        let about = try TlkAccountEditor.cleanAbout(about, limit: limit)
        if about == self.profile.about {
            return self.profile
        }
        let user = try await self.update(.updateProfile(firstName: nil, lastName: nil, about: about))
        self.profile.user = user
        self.profile.about = about
        return self.profile
    }

    /// Checks locally first; asks the server only for a well-formed name that is not the current one.
    public func checkUsername(_ value: String) async throws -> TlkUsernameAvailability {
        if let problem = TlkUsernameRule.check(value) {
            return .invalid(problem)
        }
        if value.lowercased() == self.profile.user.username?.lowercased() {
            return .available
        }
        do {
            guard case let .bool(free) = try await self.transport.send(.checkUsername(value)) else {
                throw TlkCircleUnexpectedAnswer(tlkLit("ow6usgdvrs3l4xsxyztocmddlqxwz3y5la"))
            }
            return free ? .available : .taken
        } catch let error as TlkCircleServerError {
            switch TlkCircleFailure(error) {
            case .usernameInvalid:
                return .invalid(nil)
            case .usernamePurchasable:
                return .purchasable
            case .usernameTaken:
                return .taken
            default:
                throw error
            }
        }
    }

    /// Sets the username; "" removes it. Setting the current one again is not an error.
    @discardableResult
    public func setUsername(_ value: String) async throws -> TlkOwnProfile {
        if let problem = TlkUsernameRule.check(value, allowEmpty: true) {
            throw TlkUsernameRefused(problem: problem)
        }
        do {
            let user = try await self.update(.updateUsername(value))
            self.profile.user = user
        } catch let error as TlkCircleServerError where TlkCircleFailure(error) == .usernameUnchanged {
            self.profile.user.username = value.isEmpty ? nil : value
        }
        return self.profile
    }

    private func update(_ call: TlkCircleCall) async throws -> TlkCircleUser {
        guard case let .user(user) = try await self.transport.send(call), user.id == self.profile.user.id else {
            throw TlkCircleUnexpectedAnswer("account.update")
        }
        return user
    }
}

/// A username refused before sending.
public struct TlkUsernameRefused: Error, Hashable, Sendable {
    public let problem: TlkUsernameProblem

    public init(problem: TlkUsernameProblem) {
        self.problem = problem
    }
}

/// The account data the settings root (S4, `TlkPanelRootInput`) shows, from the new core: whether there is a photo
/// and a username, the «!» on Contacts, and how many other devices are signed in (K6's `TlkSessionList`).
public struct TlkCircleSummary: Hashable, Sendable {
    public var hasPhoto: Bool
    public var hasUsername: Bool
    public var contactsWarning: Bool
    /// nil until the sessions are loaded.
    public var otherSessionsCount: Int?

    public init(hasPhoto: Bool, hasUsername: Bool, contactsWarning: Bool, otherSessionsCount: Int?) {
        self.hasPhoto = hasPhoto
        self.hasUsername = hasUsername
        self.contactsWarning = contactsWarning
        self.otherSessionsCount = otherSessionsCount
    }

    /// - `otherSessions`: K6's `TlkSessionList.unconfirmed.count + others.count`, when loaded.
    public static func make(profile: TlkOwnProfile, consent: TlkContactConsent, access: TlkContactAccess, warningDismissed: Bool, otherSessions: Int?) -> TlkCircleSummary {
        return TlkCircleSummary(
            hasPhoto: profile.user.hasPhoto,
            hasUsername: !(profile.user.username ?? "").isEmpty,
            contactsWarning: TlkContactSyncGate.showsWarning(consent: consent, access: access, dismissed: warningDismissed),
            otherSessionsCount: otherSessions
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
