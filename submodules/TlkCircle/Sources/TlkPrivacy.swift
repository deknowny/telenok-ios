import Foundation

/// What a privacy rule set is about (`inputPrivacyKey*`).
public enum TlkPrivacyKey: String, Hashable, Sendable, Codable, CaseIterable {
    /// Last seen and online.
    case lastSeen
    case groupInvites
    case calls
    /// Peer-to-peer in calls.
    case callsDirect
    case profilePhoto
    /// The link to the account in forwarded messages.
    case forwards
    case phoneNumber
    /// Who can find the account by its number (`addedByPhone`): only «everybody» or «contacts».
    case phoneDiscovery
    case voiceMessages
    case bio
    case birthday
    case giftsAutoSave
    case noPaidMessages
    case savedMusic

    /// The keys a «who can see» screen edits with `TlkVisibility` (every key but `phoneDiscovery`).
    public static let visibilityKeys: [TlkPrivacyKey] = TlkPrivacyKey.allCases.filter { $0 != .phoneDiscovery }
}

/// A user or a group/channel inside an exception list. Server ids, as the rules carry them.
public enum TlkPrivacyMember: Hashable, Sendable, Codable, Comparable {
    case user(Int64)
    /// A group's or channel's members.
    case chat(Int64)

    public static func < (lhs: TlkPrivacyMember, rhs: TlkPrivacyMember) -> Bool {
        switch (lhs, rhs) {
        case let (.user(a), .user(b)), let (.chat(a), .chat(b)):
            return a < b
        case (.user, .chat):
            return true
        case (.chat, .user):
            return false
        }
    }
}

/// One rule as the server sends and takes it (`privacyValue*` / `inputPrivacyValue*`).
public enum TlkPrivacyRule: Hashable, Sendable, Codable {
    case allowAll
    case allowContacts
    case allowCloseFriends
    case allowPremium
    case allowBots
    case allowUsers([Int64])
    case allowChats([Int64])
    case disallowAll
    case disallowContacts
    case disallowBots
    case disallowUsers([Int64])
    case disallowChats([Int64])
}

/// Who the base of a rule set lets in.
public enum TlkAudience: String, Hashable, Sendable, Codable, CaseIterable {
    case everybody
    case contacts
    case nobody
}

/// «Who can see X» as the privacy screens show it: a base audience and exceptions. Only the combinations the server
/// keeps are representable: «everybody» has only «never», «nobody» has only «always» (+ close friends), «contacts»
/// has both; Premium users and bots can be let in when the base is not «everybody».
public struct TlkVisibility: Hashable, Sendable, Codable {
    public private(set) var audience: TlkAudience
    public private(set) var alwaysShare: Set<TlkPrivacyMember>
    public private(set) var neverShare: Set<TlkPrivacyMember>
    public private(set) var closeFriends: Bool
    public private(set) var premium: Bool
    public private(set) var bots: Bool

    public init(audience: TlkAudience, alwaysShare: Set<TlkPrivacyMember> = [], neverShare: Set<TlkPrivacyMember> = [], closeFriends: Bool = false, premium: Bool = false, bots: Bool = false) {
        self.audience = audience
        self.alwaysShare = alwaysShare
        self.neverShare = neverShare
        self.closeFriends = closeFriends
        self.premium = premium
        self.bots = bots
        self.normalize()
    }

    /// Changes the base; the exceptions the new base cannot hold are dropped, as the old settings screen did.
    public mutating func setAudience(_ audience: TlkAudience) {
        self.audience = audience
        self.normalize()
    }

    /// Sets the «always share with» list; a member moves out of «never».
    public mutating func setAlwaysShare(_ members: Set<TlkPrivacyMember>) {
        self.alwaysShare = members
        self.neverShare.subtract(members)
        self.normalize()
    }

    /// Sets the «never share with» list; a member moves out of «always».
    public mutating func setNeverShare(_ members: Set<TlkPrivacyMember>) {
        self.neverShare = members
        self.alwaysShare.subtract(members)
        self.normalize()
    }

    public mutating func setCloseFriends(_ value: Bool) {
        self.closeFriends = value
        self.normalize()
    }

    public mutating func setPremium(_ value: Bool) {
        self.premium = value
        self.normalize()
    }

    public mutating func setBots(_ value: Bool) {
        self.bots = value
        self.normalize()
    }

    private mutating func normalize() {
        switch self.audience {
        case .everybody:
            self.alwaysShare = []
            self.closeFriends = false
            self.premium = false
            self.bots = false
        case .contacts:
            self.closeFriends = false
        case .nobody:
            self.neverShare = []
        }
    }

    /// Reads the rules the server sent: the last base rule wins (none = «nobody»), member lists add up, then the
    /// combination is normalized. The same reading the old core had, so a rule set means the same on both paths.
    public init(rules: [TlkPrivacyRule]) {
        var audience = TlkAudience.nobody
        var always = Set<TlkPrivacyMember>()
        var never = Set<TlkPrivacyMember>()
        var closeFriends = false
        var premium = false
        var bots = false
        for rule in rules {
            switch rule {
            case .allowAll:
                audience = .everybody
            case .allowContacts:
                audience = .contacts
            case .disallowAll, .disallowContacts, .disallowBots:
                break
            case let .allowUsers(ids):
                always.formUnion(ids.map(TlkPrivacyMember.user))
            case let .allowChats(ids):
                always.formUnion(ids.map(TlkPrivacyMember.chat))
            case let .disallowUsers(ids):
                never.formUnion(ids.map(TlkPrivacyMember.user))
            case let .disallowChats(ids):
                never.formUnion(ids.map(TlkPrivacyMember.chat))
            case .allowCloseFriends:
                closeFriends = true
            case .allowPremium:
                premium = true
            case .allowBots:
                bots = true
            }
        }
        self.init(audience: audience, alwaysShare: always, neverShare: never, closeFriends: closeFriends, premium: premium, bots: bots)
    }

    /// The rules to send: exceptions first (users, then groups; ids ascending), then the base, then the extra
    /// audiences — the order the old core sent.
    public var rules: [TlkPrivacyRule] {
        var rules: [TlkPrivacyRule] = []
        let alwaysUsers = TlkVisibility.ids(self.alwaysShare, users: true)
        let alwaysChats = TlkVisibility.ids(self.alwaysShare, users: false)
        let neverUsers = TlkVisibility.ids(self.neverShare, users: true)
        let neverChats = TlkVisibility.ids(self.neverShare, users: false)
        switch self.audience {
        case .nobody:
            if !alwaysUsers.isEmpty {
                rules.append(.allowUsers(alwaysUsers))
            }
            if !alwaysChats.isEmpty {
                rules.append(.allowChats(alwaysChats))
            }
            rules.append(.disallowAll)
            if self.closeFriends {
                rules.append(.allowCloseFriends)
            }
            if self.premium {
                rules.append(.allowPremium)
            }
            if self.bots {
                rules.append(.allowBots)
            }
        case .contacts:
            if !alwaysUsers.isEmpty {
                rules.append(.allowUsers(alwaysUsers))
            }
            if !alwaysChats.isEmpty {
                rules.append(.allowChats(alwaysChats))
            }
            if !neverUsers.isEmpty {
                rules.append(.disallowUsers(neverUsers))
            }
            if !neverChats.isEmpty {
                rules.append(.disallowChats(neverChats))
            }
            rules.append(.allowContacts)
            if self.premium {
                rules.append(.allowPremium)
            }
            if self.bots {
                rules.append(.allowBots)
            }
        case .everybody:
            if !neverUsers.isEmpty {
                rules.append(.disallowUsers(neverUsers))
            }
            if !neverChats.isEmpty {
                rules.append(.disallowChats(neverChats))
            }
            rules.append(.allowAll)
        }
        return rules
    }

    private static func ids(_ members: Set<TlkPrivacyMember>, users: Bool) -> [Int64] {
        var result: [Int64] = []
        for member in members {
            switch member {
            case let .user(id) where users:
                result.append(id)
            case let .chat(id) where !users:
                result.append(id)
            default:
                break
            }
        }
        return result.sorted()
    }
}

/// The account's privacy as the privacy screen shows it.
public struct TlkPrivacyOverview: Hashable, Sendable, Codable {
    public var visibility: [TlkPrivacyKey: TlkVisibility]
    /// Anyone can find the account by its number (`addedByPhone` = everybody); otherwise only contacts.
    public var phoneDiscovery: Bool
    /// Days without activity after which the account deletes itself.
    public var accountTTLDays: Int32

    public init(visibility: [TlkPrivacyKey: TlkVisibility], phoneDiscovery: Bool, accountTTLDays: Int32) {
        self.visibility = visibility
        self.phoneDiscovery = phoneDiscovery
        self.accountTTLDays = accountTTLDays
    }

    /// `addedByPhone`'s rules mean «everybody» only with an explicit `allowAll`, as before.
    public static func phoneDiscovery(rules: [TlkPrivacyRule]) -> Bool {
        return rules.contains(.allowAll)
    }

    /// The rules `phoneDiscovery` is set with.
    public static func phoneDiscoveryRules(_ value: Bool) -> [TlkPrivacyRule] {
        return [value ? .allowAll : .allowContacts]
    }

    /// The periods the self-destruct choice offers (1, 3, 6, 12, 18, 24 months, in days, as the old screen).
    public static let accountTTLChoices: [Int32] = [30, 90, 180, 365, 548, 730]
}

/// Privacy of the signed-in account on the new core: reads every rule set and writes one at a time. A write sends
/// the normalized rules and keeps the overview in step; a failed write leaves the overview as the server has it.
public actor TlkPrivacy {
    private let transport: any TlkCircleTransport
    private var overview: TlkPrivacyOverview?

    public init(transport: any TlkCircleTransport) {
        self.transport = transport
    }

    /// What was loaded last, if anything.
    public var current: TlkPrivacyOverview? {
        return self.overview
    }

    /// Fetches every rule set and the self-destruct period.
    public func load() async throws -> TlkPrivacyOverview {
        var visibility: [TlkPrivacyKey: TlkVisibility] = [:]
        for key in TlkPrivacyKey.visibilityKeys {
            visibility[key] = TlkVisibility(rules: try await self.rules(key))
        }
        let discovery = TlkPrivacyOverview.phoneDiscovery(rules: try await self.rules(.phoneDiscovery))
        guard case let .accountTTL(days) = try await self.transport.send(.getAccountTTL) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("ow6usgdvrs3l4ws225cosbt7jqzxnwreoe"))
        }
        let overview = TlkPrivacyOverview(visibility: visibility, phoneDiscovery: discovery, accountTTLDays: days)
        self.overview = overview
        return overview
    }

    /// Sets one «who can see» rule set; returns it as the server now keeps it.
    @discardableResult
    public func set(_ key: TlkPrivacyKey, _ visibility: TlkVisibility) async throws -> TlkVisibility {
        precondition(key != .phoneDiscovery, "phoneDiscovery is set with setPhoneDiscovery", file: #fileID)
        let stored = TlkVisibility(rules: try await self.write(key, visibility.rules))
        self.overview?.visibility[key] = stored
        return stored
    }

    public func setPhoneDiscovery(_ value: Bool) async throws {
        let stored = try await self.write(.phoneDiscovery, TlkPrivacyOverview.phoneDiscoveryRules(value))
        self.overview?.phoneDiscovery = TlkPrivacyOverview.phoneDiscovery(rules: stored)
    }

    public func setAccountTTL(days: Int32) async throws {
        guard case let .bool(ok) = try await self.transport.send(.setAccountTTL(days: days)), ok else {
            throw TlkCircleUnexpectedAnswer(tlkLit("ow6usgdvrs3l4ts225cosbt7jqzxnwreoe"))
        }
        self.overview?.accountTTLDays = days
    }

    private func rules(_ key: TlkPrivacyKey) async throws -> [TlkPrivacyRule] {
        guard case let .privacy(rules) = try await self.transport.send(.getPrivacy(key)) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("xtkazkr7v62ykny4v3qmjuzccacac"))
        }
        return rules
    }

    private func write(_ key: TlkPrivacyKey, _ rules: [TlkPrivacyRule]) async throws -> [TlkPrivacyRule] {
        guard case let .privacy(stored) = try await self.transport.send(.setPrivacy(key, rules)) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("xtkazkr7v62ykiy4v3qmjuzccacac"))
        }
        return stored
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
