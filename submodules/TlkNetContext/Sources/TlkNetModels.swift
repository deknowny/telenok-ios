import Foundation
#if canImport(Darwin)
import Darwin
#endif

/// One address of a datacenter: MtProtoKit's `MTDatacenterAddress` in Swift (OD-342, plan 1.1 step 3).
/// Equality is MtProtoKit's `isEqualToAddress:` — every field, the secret included.
public struct TlkDatacenterAddress: Codable, Hashable, Sendable, CustomStringConvertible {
    public var host: String?
    public var ip: String
    public var port: UInt16
    public var preferForMedia: Bool
    public var restrictToTcp: Bool
    public var cdn: Bool
    public var preferForProxy: Bool
    public var secret: Data?

    public init(ip: String, port: UInt16, preferForMedia: Bool = false, restrictToTcp: Bool = false, cdn: Bool = false, preferForProxy: Bool = false, secret: Data? = nil, host: String? = nil) {
        self.host = host
        self.ip = ip
        self.port = port
        self.preferForMedia = preferForMedia
        self.restrictToTcp = restrictToTcp
        self.cdn = cdn
        self.preferForProxy = preferForProxy
        self.secret = secret
    }

    /// The textual address parses as IPv6 (`inet_pton(AF_INET6)`), as `MTDatacenterAddress.isIpv6`.
    public var isIpv6: Bool {
        var storage = in6_addr()
        return self.ip.withCString { inet_pton(AF_INET6, $0, &storage) } == 1
    }

    public var description: String {
        return "\(self.ip):\(self.port)\(self.preferForMedia ? " media" : "")\(self.cdn ? " cdn" : "")\(self.secret != nil ? " secret" : "")"
    }
}

/// The ordered address list of one datacenter (`MTDatacenterAddressSet`).
public struct TlkDatacenterAddressSet: Codable, Hashable, Sendable {
    public var addressList: [TlkDatacenterAddress]

    public init(addressList: [TlkDatacenterAddress]) {
        self.addressList = addressList
    }

    public var firstAddress: TlkDatacenterAddress? {
        return self.addressList.first
    }
}

/// A server salt with the message id range it is valid for (`MTDatacenterSaltInfo`).
public struct TlkSaltInfo: Codable, Hashable, Sendable {
    public var salt: Int64
    public var firstValidMessageId: Int64
    public var lastValidMessageId: Int64

    public init(salt: Int64, firstValidMessageId: Int64, lastValidMessageId: Int64) {
        self.salt = salt
        self.firstValidMessageId = firstValidMessageId
        self.lastValidMessageId = lastValidMessageId
    }

    /// How many message ids after `messageId` this salt still covers; 0 before its range starts.
    public func validMessageCount(after messageId: Int64) -> Int64 {
        if messageId < self.firstValidMessageId {
            return 0
        }
        let (remaining, overflow) = self.lastValidMessageId.subtractingReportingOverflow(messageId)
        return overflow ? 0 : max(0, remaining)
    }

    public func isValidFutureSalt(forMessageId messageId: Int64) -> Bool {
        return self.lastValidMessageId > messageId
    }
}

/// Which key of a datacenter: the permanent one or a temporary (PFS) key for main or media
/// connections. Raw values are MtProtoKit's `MTDatacenterAuthInfoSelector`.
public enum TlkAuthKeySelector: Int64, Codable, Hashable, Sendable, CaseIterable {
    case persistent = 0
    case ephemeralMain = 1
    case ephemeralMedia = 2
}

/// An auth key of a datacenter with its salts (`MTDatacenterAuthInfo`). MtProtoKit's free-form
/// `authKeyAttributes` had exactly two keys in this fork; they are typed fields here:
/// `apiInitializationHash` (the initConnection the key was last initialized with) and `boundTo`
/// (`rustEngineBoundTo`: the permanent key id a temporary key is bound to).
public struct TlkAuthInfo: Codable, Hashable, Sendable, CustomStringConvertible {
    public var authKey: Data
    public var authKeyId: Int64
    public var validUntilTimestamp: Int32
    public var saltSet: [TlkSaltInfo]
    public var apiInitializationHash: String?
    public var boundTo: Int64?

    public init(authKey: Data, authKeyId: Int64, validUntilTimestamp: Int32 = Int32.max, saltSet: [TlkSaltInfo] = [], apiInitializationHash: String? = nil, boundTo: Int64? = nil) {
        self.authKey = authKey
        self.authKeyId = authKeyId
        self.validUntilTimestamp = validUntilTimestamp
        self.saltSet = saltSet
        self.apiInitializationHash = apiInitializationHash
        self.boundTo = boundTo
    }

    /// The salt that stays valid for the most message ids after `messageId`, 0 if none covers it.
    /// MtProtoKit meant the same but never advanced its best count, so it took the last covering salt.
    public func salt(forMessageId messageId: Int64) -> Int64 {
        var bestSalt: Int64 = 0
        var bestCount: Int64 = 0
        for saltInfo in self.saltSet {
            let count = saltInfo.validMessageCount(after: messageId)
            if count != 0 && count > bestCount {
                bestSalt = saltInfo.salt
                bestCount = count
            }
        }
        return bestSalt
    }

    /// Keeps the salts still valid at `timestamp` (unix seconds) and adds the new ones not already
    /// known by their first valid message id (`mergeSaltSet:forTimestamp:`).
    public func merging(saltSet updated: [TlkSaltInfo], timestamp: Double) -> TlkAuthInfo {
        let referenceMessageId = Int64(timestamp * 4294967296.0)
        var merged = self.saltSet.filter { $0.isValidFutureSalt(forMessageId: referenceMessageId) }
        for saltInfo in updated {
            if merged.contains(where: { $0.firstValidMessageId == saltInfo.firstValidMessageId }) {
                continue
            }
            if saltInfo.isValidFutureSalt(forMessageId: referenceMessageId) {
                merged.append(saltInfo)
            }
        }
        var result = self
        result.saltSet = merged
        return result
    }

    public var description: String {
        return "TlkAuthInfo(authKeyId: \(self.authKeyId), key: \(self.authKey.count) bytes, validUntil: \(self.validUntilTimestamp), salts: \(self.saltSet.count))"
    }
}

/// How to reach a datacenter: an address, for main or media traffic (`MTTransportScheme`; the
/// transport class is gone, mthell has one TCP transport).
public struct TlkTransportScheme: Codable, Hashable, Sendable {
    public var address: TlkDatacenterAddress
    public var media: Bool

    public init(address: TlkDatacenterAddress, media: Bool) {
        self.address = address
        self.media = media
    }
}

/// When an address last failed and last answered (`MTTransportSchemeStats`), unix seconds; 0 — never.
public struct TlkTransportSchemeStats: Codable, Hashable, Sendable {
    public var lastFailureTimestamp: Int32
    public var lastResponseTimestamp: Int32

    public init(lastFailureTimestamp: Int32 = 0, lastResponseTimestamp: Int32 = 0) {
        self.lastFailureTimestamp = lastFailureTimestamp
        self.lastResponseTimestamp = lastResponseTimestamp
    }
}

/// An RSA public key the server announced for a (CDN) datacenter: `{key, fingerprint}` of MtProtoKit's
/// `datacenterPublicKeysById` dictionaries.
public struct TlkDatacenterPublicKey: Codable, Hashable, Sendable {
    public var key: String
    public var fingerprint: Int64

    public init(key: String, fingerprint: Int64) {
        self.key = key
        self.fingerprint = fingerprint
    }
}
