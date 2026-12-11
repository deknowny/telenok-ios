import Foundation

/// What `TlkNetState` tells about its changes. Every method has an empty default; called on
/// `TlkNetState.queue`, listeners are held weakly (`MTContextChangeListener`).
public protocol TlkNetStateListener: AnyObject {
    func netStateAddressSetUpdated(datacenterId: Int, addressSet: TlkDatacenterAddressSet)
    /// The datacenter has no address yet: whoever discovers addresses (CloudData, backup lists) starts.
    func netStateAddressSetRequired(datacenterId: Int)
    func netStateTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool)
    func netStateAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector)
    func netStateAuthTokenUpdated(datacenterId: Int, authToken: Int64?)
    func netStatePasswordRequiredUpdated(datacenterId: Int)
    func netStatePublicKeysUpdated(datacenterId: Int, publicKeys: [TlkDatacenterPublicKey])
    func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment)
}

public extension TlkNetStateListener {
    func netStateAddressSetUpdated(datacenterId: Int, addressSet: TlkDatacenterAddressSet) {}
    func netStateAddressSetRequired(datacenterId: Int) {}
    func netStateTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool) {}
    func netStateAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector) {}
    func netStateAuthTokenUpdated(datacenterId: Int, authToken: Int64?) {}
    func netStatePasswordRequiredUpdated(datacenterId: Int) {}
    func netStatePublicKeysUpdated(datacenterId: Int, publicKeys: [TlkDatacenterPublicKey]) {}
    func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {}
}

/// The network state of one account in Swift: the part of MtProtoKit's `MTContext` that is data, not
/// network (OD-342, plan 1.1 step 3; the map: the migration notes). Keys and salts per
/// datacenter and selector, the foreign-DC auth tokens, datacenter addresses (seed and learned), manually
/// chosen schemes and per-address failure stats, server public keys, the server time difference and the
/// «password required» flags — kept in a `TlkNetStore`, changes told to `TlkNetStateListener`s.
///
/// Key exchange, token transfer, address discovery and the logout check stay with mthell and
/// TelegramCore: this class only holds what they produce. Same threading as `MTContext`: changes go
/// async on `queue`, reads are synchronous (inline when already on `queue`).
public final class TlkNetState: @unchecked Sendable {
    public let queue: DispatchQueue
    public let isTestingEnvironment: Bool
    public let useTempAuthKeys: Bool
    /// RSA keys of a server that is not Telegram (the App Store review server, `TelenokReviewServer`): when set,
    /// keys are made with them instead of Telegram's, and Telegram's web endpoints are not tried.
    public let serverPublicKeysOverride: [String]?
    public var tempKeyExpiration: Int32 = 24 * 60 * 60

    private let queueKey = DispatchSpecificKey<UInt8>()
    private let store: TlkNetStore?
    private let now: @Sendable () -> Double

    private var globalTimeDifferenceValue: Double = 0.0
    private var seedAddressSets: [Int: TlkDatacenterAddressSet] = [:]
    private var addressSets: [Int: TlkDatacenterAddressSet] = [:]
    private var manualSchemes: [ManualSchemeKey: TlkTransportScheme] = [:]
    private var schemeStats: [Int: [TlkDatacenterAddress: TlkTransportSchemeStats]] = [:]
    private var schemeStatsSyncScheduled = false
    private var authInfos: [AuthInfoKey: TlkAuthInfo] = [:]
    private var authTokens: [Int: Int64] = [:]
    private var publicKeys: [Int: [TlkDatacenterPublicKey]] = [:]
    private var passwordRequired: [Int: Bool] = [:]
    private var apiEnvironmentValue: TlkApiEnvironment
    private var listeners: [WeakListener] = []

    /// Delay before scheme stats are written (they change on every connection attempt).
    static let schemeStatsSyncDelay: Double = 5.0

    public init(store: TlkNetStore?, isTestingEnvironment: Bool, useTempAuthKeys: Bool, apiEnvironment: TlkApiEnvironment = TlkApiEnvironment(deviceModelName: nil), queue: DispatchQueue = DispatchQueue(label: "me.telenok.net-state"), now: @escaping @Sendable () -> Double = { Date().timeIntervalSince1970 }, serverPublicKeysOverride: [String]? = nil) {
        self.store = store
        self.serverPublicKeysOverride = serverPublicKeysOverride
        self.apiEnvironmentValue = apiEnvironment
        self.isTestingEnvironment = isTestingEnvironment
        self.useTempAuthKeys = useTempAuthKeys
        self.queue = queue
        self.now = now
        queue.setSpecific(key: self.queueKey, value: 1)
        self.load()
    }

    // MARK: - Queue

    private var isOnQueue: Bool {
        return DispatchQueue.getSpecific(key: self.queueKey) != nil
    }

    private func async(_ f: @escaping () -> Void) {
        if self.isOnQueue {
            f()
        } else {
            nonisolated(unsafe) let f = f
            self.queue.async {
                f()
            }
        }
    }

    private func sync<T>(_ f: () -> T) -> T {
        if self.isOnQueue {
            return f()
        } else {
            return self.queue.sync(execute: f)
        }
    }

    /// Runs `f` on `queue` after the changes already queued (`performBatchUpdates:`).
    public func perform(_ f: @escaping () -> Void) {
        self.async(f)
    }

    /// Runs `f` on `queue` and returns its result (inline when already there).
    public func performSync<T>(_ f: () -> T) -> T {
        return self.sync(f)
    }

    // MARK: - API environment

    /// What `initConnection` says and which proxy the sessions use (`MTContext.apiEnvironment`). In memory only:
    /// the app builds it on every start from its settings.
    public var apiEnvironment: TlkApiEnvironment {
        return self.sync { self.apiEnvironmentValue }
    }

    /// `updateApiEnvironment:`: `f` returns the new value or `nil` for «no change»; listeners hear only real changes.
    public func updateApiEnvironment(_ f: @escaping (TlkApiEnvironment) -> TlkApiEnvironment?) {
        self.async {
            guard let updated = f(self.apiEnvironmentValue), updated != self.apiEnvironmentValue else {
                return
            }
            self.apiEnvironmentValue = updated
            self.notify { $0.netStateApiEnvironmentUpdated(updated) }
        }
    }

    // MARK: - Listeners

    public func addListener(_ listener: TlkNetStateListener) {
        self.async {
            self.listeners.removeAll(where: { $0.target == nil })
            if !self.listeners.contains(where: { $0.target === listener }) {
                self.listeners.append(WeakListener(target: listener))
            }
        }
    }

    public func removeListener(_ listener: TlkNetStateListener) {
        self.sync {
            self.listeners.removeAll(where: { $0.target == nil || $0.target === listener })
        }
    }

    private func notify(_ f: (TlkNetStateListener) -> Void) {
        for listener in self.listeners.compactMap({ $0.target }) {
            f(listener)
        }
    }

    // MARK: - Time

    /// Server time, unix seconds.
    public func globalTime() -> Double {
        return self.now() + self.globalTimeDifference()
    }

    public func globalTimeDifference() -> Double {
        return self.sync { self.globalTimeDifferenceValue }
    }

    public func globalTimeOffsetFromUTC() -> Double {
        return self.globalTimeDifference() + Double(TimeZone.current.secondsFromGMT())
    }

    public func setGlobalTimeDifference(_ value: Double) {
        self.async {
            self.globalTimeDifferenceValue = value
            self.save(value, forKey: TlkNetStoreKey.globalTimeDifference)
        }
    }

    // MARK: - Addresses

    /// Built-in addresses of a datacenter, used while nothing was learned for it. Not persisted.
    public func setSeedAddressSet(_ addressSet: TlkDatacenterAddressSet, datacenterId: Int) {
        self.async {
            self.seedAddressSets[datacenterId] = addressSet
        }
    }

    public func updateAddressSet(_ addressSet: TlkDatacenterAddressSet, datacenterId: Int, forceUpdateSchemes: Bool) {
        if datacenterId == 0 {
            return
        }
        self.async {
            let previousWasEmpty = (self.addressSets[datacenterId]?.addressList.isEmpty ?? true)
            self.addressSets[datacenterId] = addressSet
            self.save(self.addressSets, forKey: TlkNetStoreKey.addressSets)
            self.notify { $0.netStateAddressSetUpdated(datacenterId: datacenterId, addressSet: addressSet) }
            let shouldReset = previousWasEmpty || forceUpdateSchemes
            self.notify { $0.netStateTransportSchemesUpdated(datacenterId: datacenterId, shouldReset: shouldReset) }
        }
    }

    /// Puts `address` first in the datacenter's list unless it is there already.
    public func addAddress(_ address: TlkDatacenterAddress, datacenterId: Int) {
        if datacenterId == 0 {
            return
        }
        self.async {
            let current = self.currentAddressSet(datacenterId: datacenterId)
            let updated: TlkDatacenterAddressSet
            if let current {
                if current.addressList.contains(address) {
                    return
                }
                updated = TlkDatacenterAddressSet(addressList: [address] + current.addressList)
            } else {
                updated = TlkDatacenterAddressSet(addressList: [address])
            }
            self.addressSets[datacenterId] = updated
            self.save(self.addressSets, forKey: TlkNetStoreKey.addressSets)
            self.notify { $0.netStateAddressSetUpdated(datacenterId: datacenterId, addressSet: updated) }
        }
    }

    /// The learned list if it is not empty, else the seed list.
    public func addressSet(datacenterId: Int) -> TlkDatacenterAddressSet? {
        return self.sync { self.currentAddressSet(datacenterId: datacenterId) }
    }

    private func currentAddressSet(datacenterId: Int) -> TlkDatacenterAddressSet? {
        if let learned = self.addressSets[datacenterId], !learned.addressList.isEmpty {
            return learned
        }
        return self.seedAddressSets[datacenterId]
    }

    public func knownDatacenterIds() -> [Int] {
        return self.sync {
            return Set(self.seedAddressSets.keys).union(self.addressSets.keys).sorted()
        }
    }

    // MARK: - Transport schemes

    /// The datacenter's schemes: one per address plus a manually chosen one still in the list. Media
    /// asks keep only media addresses when the datacenter has any; non-media asks drop media addresses;
    /// `enforceMedia` keeps media addresses only. No address yet → empty, and listeners are asked to
    /// discover some.
    public func transportSchemes(datacenterId: Int, media: Bool, enforceMedia: Bool, isProxy: Bool) -> [TlkTransportScheme] {
        var results: [TlkTransportScheme] = self.sync {
            guard let addressSet = self.currentAddressSet(datacenterId: datacenterId) else {
                self.notify { $0.netStateAddressSetRequired(datacenterId: datacenterId) }
                return []
            }
            var results = addressSet.addressList.map { TlkTransportScheme(address: $0, media: $0.preferForMedia) }
            if let manual = self.manualSchemes[ManualSchemeKey(datacenterId: datacenterId, isProxy: isProxy, isMedia: media)], addressSet.addressList.contains(manual.address), !results.contains(manual) {
                results.append(manual)
            }
            return results
        }
        results.removeAll(where: { scheme in
            return (enforceMedia && !scheme.address.preferForMedia) || (!media && scheme.address.preferForMedia)
        })
        if media && results.contains(where: { $0.address.preferForMedia }) {
            results.removeAll(where: { !$0.address.preferForMedia })
        }
        return results
    }

    /// The scheme to try next: the one whose address failed longest ago (never failed first; on a tie the
    /// later one in `schemes`). IPv6 addresses take part only if one of them answered within the hour.
    public func chooseTransportScheme(datacenterId: Int, schemes: [TlkTransportScheme]) -> TlkTransportScheme? {
        return self.sync {
            let timestamp = Int32(clamping: Int64(self.now()))
            let stats = self.schemeStats[datacenterId] ?? [:]
            let scanIpv6 = schemes.contains(where: { scheme in
                return scheme.address.isIpv6 && (stats[scheme.address]?.lastResponseTimestamp ?? 0) > timestamp - 60 * 60
            })
            var best: TlkTransportScheme?
            var earliestFailure = Int32.max
            for scheme in schemes.reversed() {
                if scheme.address.isIpv6 && !scanIpv6 {
                    continue
                }
                let failure = stats[scheme.address]?.lastFailureTimestamp ?? 0
                if best == nil || earliestFailure > failure {
                    best = scheme
                    earliestFailure = failure
                }
            }
            return best
        }
    }

    /// The user (or the engine after a working connection) pinned a scheme for these traffic kinds.
    public func updateTransportScheme(_ scheme: TlkTransportScheme, datacenterId: Int, media: Bool, isProxy: Bool) {
        if datacenterId == 0 {
            return
        }
        self.async {
            self.manualSchemes[ManualSchemeKey(datacenterId: datacenterId, isProxy: isProxy, isMedia: media)] = scheme
            self.save(self.manualSchemes.map { ManualSchemeEntry(key: $0.key, scheme: $0.value) }, forKey: TlkNetStoreKey.manualSchemes)
            let timestamp = Int32(clamping: Int64(self.now()))
            self.updateStats(datacenterId: datacenterId, address: scheme.address) { _ in
                return TlkTransportSchemeStats(lastFailureTimestamp: 0, lastResponseTimestamp: timestamp)
            }
            self.notify { $0.netStateTransportSchemesUpdated(datacenterId: datacenterId, shouldReset: false) }
        }
    }

    public func reportTransportSchemeFailure(datacenterId: Int, scheme: TlkTransportScheme) {
        self.async {
            let timestamp = Int32(clamping: Int64(self.now()))
            self.updateStats(datacenterId: datacenterId, address: scheme.address) { current in
                var updated = current
                updated.lastFailureTimestamp = timestamp
                return updated
            }
        }
    }

    public func reportTransportSchemeSuccess(datacenterId: Int, scheme: TlkTransportScheme) {
        self.async {
            let timestamp = Int32(clamping: Int64(self.now()))
            self.updateStats(datacenterId: datacenterId, address: scheme.address) { current in
                var updated = current
                updated.lastResponseTimestamp = timestamp
                return updated
            }
        }
    }

    public func transportSchemeStats(datacenterId: Int, address: TlkDatacenterAddress) -> TlkTransportSchemeStats {
        return self.sync { self.schemeStats[datacenterId]?[address] ?? TlkTransportSchemeStats() }
    }

    private func updateStats(datacenterId: Int, address: TlkDatacenterAddress, _ f: (TlkTransportSchemeStats) -> TlkTransportSchemeStats) {
        let current = self.schemeStats[datacenterId]?[address] ?? TlkTransportSchemeStats()
        let updated = f(current)
        if updated == current {
            return
        }
        self.schemeStats[datacenterId, default: [:]][address] = updated
        if !self.schemeStatsSyncScheduled {
            self.schemeStatsSyncScheduled = true
            self.queue.asyncAfter(deadline: .now() + TlkNetState.schemeStatsSyncDelay) { [weak self] in
                self?.syncSchemeStats()
            }
        }
    }

    private func syncSchemeStats() {
        self.schemeStatsSyncScheduled = false
        var entries: [SchemeStatsEntry] = []
        for (datacenterId, byAddress) in self.schemeStats {
            for (address, stats) in byAddress {
                entries.append(SchemeStatsEntry(datacenterId: datacenterId, address: address, stats: stats))
            }
        }
        self.save(entries, forKey: TlkNetStoreKey.schemeStats)
    }

    /// Writes what is waiting for a timer now (scheme stats). Synchronous.
    public func flush() {
        self.sync {
            if self.schemeStatsSyncScheduled {
                self.syncSchemeStats()
            }
        }
    }

    // MARK: - Auth keys

    public func authInfo(datacenterId: Int, selector: TlkAuthKeySelector) -> TlkAuthInfo? {
        return self.sync { self.authInfos[AuthInfoKey(datacenterId: datacenterId, selector: selector)] }
    }

    /// Sets (or with nil removes) a key of the datacenter. Removing a key that is not there tells nobody.
    public func updateAuthInfo(_ authInfo: TlkAuthInfo?, datacenterId: Int, selector: TlkAuthKeySelector) {
        if datacenterId == 0 {
            return
        }
        self.async {
            let key = AuthInfoKey(datacenterId: datacenterId, selector: selector)
            if let authInfo {
                self.authInfos[key] = authInfo
            } else {
                if self.authInfos.removeValue(forKey: key) == nil {
                    return
                }
            }
            self.saveAuthInfos()
            self.notify { $0.netStateAuthInfoUpdated(datacenterId: datacenterId, authInfo: authInfo, selector: selector) }
        }
    }

    /// Changes a stored key in place (salts merged, initConnection hash, binding) if it is still the
    /// one with `authKeyId`. Synchronous; returns the stored result or nil if the key changed meanwhile.
    @discardableResult
    public func modifyAuthInfo(datacenterId: Int, selector: TlkAuthKeySelector, authKeyId: Int64, _ f: (TlkAuthInfo) -> TlkAuthInfo) -> TlkAuthInfo? {
        return self.sync {
            let key = AuthInfoKey(datacenterId: datacenterId, selector: selector)
            guard let current = self.authInfos[key], current.authKeyId == authKeyId else {
                return nil
            }
            let updated = f(current)
            if updated == current {
                return current
            }
            self.authInfos[key] = updated
            self.saveAuthInfos()
            self.notify { $0.netStateAuthInfoUpdated(datacenterId: datacenterId, authInfo: updated, selector: selector) }
            return updated
        }
    }

    /// Drops every key (tokens: `removeAllAuthTokens`): the account logged out or its permanent key is gone.
    public func removeAllAuthInfos() {
        self.async {
            let removed = Array(self.authInfos.keys)
            self.authInfos.removeAll()
            self.saveAuthInfos()
            for key in removed.sorted() {
                self.notify { $0.netStateAuthInfoUpdated(datacenterId: key.datacenterId, authInfo: nil, selector: key.selector) }
            }
        }
    }

    private func saveAuthInfos() {
        self.save(self.authInfos.map { AuthInfoEntry(datacenterId: $0.key.datacenterId, selector: $0.key.selector, authInfo: $0.value) }.sorted(by: { AuthInfoKey(datacenterId: $0.datacenterId, selector: $0.selector) < AuthInfoKey(datacenterId: $1.datacenterId, selector: $1.selector) }), forKey: TlkNetStoreKey.authInfos)
    }

    // MARK: - Auth tokens (exported authorization of the main DC, imported on another)

    public func authToken(datacenterId: Int) -> Int64? {
        return self.sync { self.authTokens[datacenterId] }
    }

    public func updateAuthToken(_ authToken: Int64?, datacenterId: Int) {
        self.async {
            if let authToken {
                self.authTokens[datacenterId] = authToken
            } else {
                self.authTokens.removeValue(forKey: datacenterId)
            }
            self.save(self.authTokens, forKey: TlkNetStoreKey.authTokens)
            self.notify { $0.netStateAuthTokenUpdated(datacenterId: datacenterId, authToken: authToken) }
        }
    }

    public func removeAllAuthTokens() {
        self.async {
            self.authTokens.removeAll()
            self.save(self.authTokens, forKey: TlkNetStoreKey.authTokens)
        }
    }

    // MARK: - Public keys

    public func publicKeys(datacenterId: Int) -> [TlkDatacenterPublicKey] {
        return self.sync { self.publicKeys[datacenterId] ?? [] }
    }

    public func updatePublicKeys(_ publicKeys: [TlkDatacenterPublicKey], datacenterId: Int) {
        self.async {
            self.publicKeys[datacenterId] = publicKeys
            self.save(self.publicKeys, forKey: TlkNetStoreKey.publicKeys)
            self.notify { $0.netStatePublicKeysUpdated(datacenterId: datacenterId, publicKeys: publicKeys) }
        }
    }

    // MARK: - Password required (SESSION_PASSWORD_NEEDED)

    public func isPasswordInputRequired(datacenterId: Int) -> Bool {
        return self.sync { self.passwordRequired[datacenterId] ?? false }
    }

    /// Sets the flag; returns the previous value. Listeners hear only an actual change.
    @discardableResult
    public func updatePasswordInputRequired(_ required: Bool, datacenterId: Int) -> Bool {
        return self.sync {
            let previous = self.passwordRequired[datacenterId] ?? false
            self.passwordRequired[datacenterId] = required
            if previous != required {
                self.notify { $0.netStatePasswordRequiredUpdated(datacenterId: datacenterId) }
            }
            return previous
        }
    }

    // MARK: - Store

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        guard let store = self.store else {
            return
        }
        guard let data = try? JSONEncoder().encode(value) else {
            assertionFailure("TlkNetState: cannot encode \(key)")
            return
        }
        store.setData(data, forKey: key)
    }

    private func read<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = self.store?.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(type, from: data)
    }

    /// Reads the stored state; temporary keys that expired are dropped (the permanent key stays).
    private func load() {
        if let value = self.read(Double.self, forKey: TlkNetStoreKey.globalTimeDifference) {
            self.globalTimeDifferenceValue = value
        }
        if let value = self.read([Int: TlkDatacenterAddressSet].self, forKey: TlkNetStoreKey.addressSets) {
            self.addressSets = value
        }
        if let entries = self.read([ManualSchemeEntry].self, forKey: TlkNetStoreKey.manualSchemes) {
            for entry in entries {
                self.manualSchemes[entry.key] = entry.scheme
            }
        }
        if let entries = self.read([AuthInfoEntry].self, forKey: TlkNetStoreKey.authInfos) {
            let timestamp = Int64(self.now())
            for entry in entries {
                if entry.selector != .persistent && entry.authInfo.validUntilTimestamp != Int32.max && timestamp > Int64(entry.authInfo.validUntilTimestamp) {
                    continue
                }
                self.authInfos[AuthInfoKey(datacenterId: entry.datacenterId, selector: entry.selector)] = entry.authInfo
            }
        }
        if let value = self.read([Int: Int64].self, forKey: TlkNetStoreKey.authTokens) {
            self.authTokens = value
        }
        if let value = self.read([Int: [TlkDatacenterPublicKey]].self, forKey: TlkNetStoreKey.publicKeys) {
            self.publicKeys = value
        }
        if let entries = self.read([SchemeStatsEntry].self, forKey: TlkNetStoreKey.schemeStats) {
            for entry in entries {
                self.schemeStats[entry.datacenterId, default: [:]][entry.address] = entry.stats
            }
        }
    }
}

public extension TlkNetState {
    /// The permanent keys per datacenter in a stored `TlkNetStoreKey.authInfos` record (the account backup
    /// of the share extension and the notification service; nothing else of the record).
    static func persistentAuthInfos(fromRecord data: Data) -> [Int: TlkAuthInfo] {
        guard let entries = try? JSONDecoder().decode([AuthInfoEntry].self, from: data) else {
            return [:]
        }
        var result: [Int: TlkAuthInfo] = [:]
        for entry in entries where entry.selector == .persistent {
            result[entry.datacenterId] = entry.authInfo
        }
        return result
    }

    /// A `TlkNetStoreKey.authInfos` record with just these permanent keys (an account restored from a backup).
    static func authInfosRecord(persistent: [Int: TlkAuthInfo]) -> Data? {
        let entries = persistent.sorted(by: { $0.key < $1.key }).map { AuthInfoEntry(datacenterId: $0.key, selector: .persistent, authInfo: $0.value) }
        return try? JSONEncoder().encode(entries)
    }
}

struct AuthInfoKey: Hashable, Comparable {
    var datacenterId: Int
    var selector: TlkAuthKeySelector

    static func < (lhs: AuthInfoKey, rhs: AuthInfoKey) -> Bool {
        if lhs.datacenterId != rhs.datacenterId {
            return lhs.datacenterId < rhs.datacenterId
        }
        return lhs.selector.rawValue < rhs.selector.rawValue
    }
}

struct ManualSchemeKey: Codable, Hashable {
    var datacenterId: Int
    var isProxy: Bool
    var isMedia: Bool
}

private struct ManualSchemeEntry: Codable {
    var key: ManualSchemeKey
    var scheme: TlkTransportScheme
}

fileprivate struct AuthInfoEntry: Codable {
    var datacenterId: Int
    var selector: TlkAuthKeySelector
    var authInfo: TlkAuthInfo
}

private struct SchemeStatsEntry: Codable {
    var datacenterId: Int
    var address: TlkDatacenterAddress
    var stats: TlkTransportSchemeStats
}

private final class WeakListener {
    weak var target: TlkNetStateListener?

    init(target: TlkNetStateListener) {
        self.target = target
    }
}
