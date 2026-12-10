import Foundation

/// Where `TlkNetState` keeps what outlives the process: keys, addresses, tokens, time difference.
/// In place of MtProtoKit's `MTKeychain` (group + key → NSKeyedArchiver object): plain bytes under a
/// string key, JSON inside (OD-342, plan 1.1 step 3; no migration of the old records, hub 15492).
///
/// The account's store is TelegramCore's: the same Postbox keychain table `MTKeychain` was written to,
/// so auth keys stay inside the encrypted database. Called on `TlkNetState.queue` only.
public protocol TlkNetStore: AnyObject {
    func data(forKey key: String) -> Data?
    func setData(_ data: Data, forKey key: String)
    func removeData(forKey key: String)
}

/// A store in memory: for tests and for a state that must not persist anything.
public final class TlkNetMemoryStore: TlkNetStore, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: Data] = [:]

    public init() {
    }

    public func data(forKey key: String) -> Data? {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.values[key]
    }

    public func setData(_ data: Data, forKey key: String) {
        self.lock.lock()
        self.values[key] = data
        self.lock.unlock()
    }

    public func removeData(forKey key: String) {
        self.lock.lock()
        self.values.removeValue(forKey: key)
        self.lock.unlock()
    }

    public var keys: [String] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.values.keys.sorted()
    }
}

/// A store over get/set/remove closures, as TelegramCore's `Keychain` is built (Postbox keychain table).
public final class TlkNetClosureStore: TlkNetStore {
    private let get: (String) -> Data?
    private let set: (String, Data) -> Void
    private let remove: (String) -> Void

    public init(get: @escaping (String) -> Data?, set: @escaping (String, Data) -> Void, remove: @escaping (String) -> Void) {
        self.get = get
        self.set = set
        self.remove = remove
    }

    public func data(forKey key: String) -> Data? {
        return self.get(key)
    }

    public func setData(_ data: Data, forKey key: String) {
        self.set(key, data)
    }

    public func removeData(forKey key: String) {
        self.remove(key)
    }
}

/// The record names of `TlkNetState` in its store. New names, nothing read from MtProtoKit's.
public enum TlkNetStoreKey {
    public static let globalTimeDifference = "tlknet:globalTimeDifference"
    public static let addressSets = "tlknet:addressSets"
    public static let manualSchemes = "tlknet:manualSchemes"
    public static let authInfos = "tlknet:authInfos"
    public static let authTokens = "tlknet:authTokens"
    public static let publicKeys = "tlknet:publicKeys"
    public static let schemeStats = "tlknet:schemeStats"
}
