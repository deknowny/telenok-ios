import Foundation

/// Where the module keeps its few secrets (push keys today). The app and the notification extension open the same
/// one in the App Group. Implementations are synchronous: a read is one small file.
public protocol TlkSecretVault: Sendable {
    func read(_ name: String) throws -> Data?
    func write(_ data: Data, as name: String) throws
    func remove(_ name: String) throws
}

/// Files in one directory, written atomically, readable after the first unlock (the extension runs on a locked
/// phone). Not Postbox and not its keychain table: the old storage is never read here.
public struct TlkFileVault: TlkSecretVault {
    public let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    /// `<root>/tlk-access`, beside the old account folders.
    public init(rootPath: String) {
        self.directory = URL(fileURLWithPath: rootPath).appendingPathComponent("tlk-access", isDirectory: true)
    }

    public func read(_ name: String) throws -> Data? {
        let url = try self.url(name)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }
        return try Data(contentsOf: url)
    }

    public func write(_ data: Data, as name: String) throws {
        let url = try self.url(name)
        try FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true)
        #if os(iOS)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #else
        try data.write(to: url, options: [.atomic])
        #endif
    }

    public func remove(_ name: String) throws {
        let url = try self.url(name)
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
    }

    private func url(_ name: String) throws -> URL {
        guard !name.isEmpty, name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "." }), !name.hasPrefix(".") else {
            throw TlkVaultError.badName(name)
        }
        return self.directory.appendingPathComponent(name, isDirectory: false)
    }
}

public enum TlkVaultError: Error, Hashable, Sendable {
    case badName(String)
    case corrupt(String)
}

/// A vault in memory (tests, previews).
public final class TlkMemoryVault: TlkSecretVault, @unchecked Sendable {
    private let lock = NSLock()
    private var files: [String: Data] = [:]

    public init() {}

    public func read(_ name: String) throws -> Data? {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.files[name]
    }

    public func write(_ data: Data, as name: String) throws {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.files[name] = data
    }

    public func remove(_ name: String) throws {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.files[name] = nil
    }
}

/// One account's push key.
public struct TlkPushKeyEntry: Hashable, Sendable, Codable {
    /// The account's own user id.
    public let account: Int64
    public let key: TlkPushKey

    public init(account: Int64, key: TlkPushKey) {
        self.account = account
        self.key = key
    }
}

/// A push the keyring could open: whose it is and what it asks for.
public struct TlkPushReceipt: Hashable, Sendable {
    public let account: Int64
    public let json: Data
    public let push: TlkPush
}

/// The push keys of every signed-in account, in the vault (`push-keys.json`). The extension finds the account by the
/// payload's key id and opens it here, with no account storage at all.
public struct TlkPushKeyring: Sendable {
    static let file = "push-keys.json"

    public let vault: any TlkSecretVault

    public init(vault: any TlkSecretVault) {
        self.vault = vault
    }

    public func entries() throws -> [TlkPushKeyEntry] {
        guard let data = try self.vault.read(TlkPushKeyring.file) else {
            return []
        }
        do {
            return try JSONDecoder().decode([TlkPushKeyEntry].self, from: data)
        } catch {
            throw TlkVaultError.corrupt(TlkPushKeyring.file)
        }
    }

    /// Puts `key` for `account`, replacing its previous one. Returns false if exactly this entry was there already.
    @discardableResult
    public func store(_ key: TlkPushKey, account: Int64) throws -> Bool {
        var entries = (try? self.entries()) ?? []
        if entries.contains(TlkPushKeyEntry(account: account, key: key)) {
            return false
        }
        entries.removeAll { $0.account == account || $0.key.id == key.id }
        entries.append(TlkPushKeyEntry(account: account, key: key))
        try self.save(entries)
        return true
    }

    /// Forgets the account's key (sign-out).
    public func forget(account: Int64) throws {
        let entries = try self.entries()
        let rest = entries.filter { $0.account != account }
        if rest.count != entries.count {
            try self.save(rest)
        }
    }

    public func entry(forKeyID id: Data) throws -> TlkPushKeyEntry? {
        return try self.entries().first { $0.key.id == id }
    }

    /// Decrypts and reads a payload (`p` already base64-decoded). Nil when no account's key matches or the bytes do
    /// not open; `.ignored` pushes come back too, the caller decides what to show.
    public func receive(_ payload: Data) throws -> TlkPushReceipt? {
        guard let id = TlkPushCipher.keyID(of: payload), let entry = try self.entry(forKeyID: id) else {
            return nil
        }
        guard let json = TlkPushCipher.open(payload, with: entry.key), let push = TlkPush.parse(json) else {
            return nil
        }
        return TlkPushReceipt(account: entry.account, json: json, push: push)
    }

    private func save(_ entries: [TlkPushKeyEntry]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try self.vault.write(try encoder.encode(entries), as: TlkPushKeyring.file)
    }
}
