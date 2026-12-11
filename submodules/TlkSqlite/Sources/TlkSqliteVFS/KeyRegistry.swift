import Foundation

/// Hands the per-database page key to the VFS's `xOpen` callback.
///
/// SQLite's `sqlite3_open_v2` does not let us pass arbitrary context to a VFS
/// per connection, so the open helper registers the key under the database's
/// absolute path just before opening and clears it right after. `xOpen` for the
/// main-database file looks the path up here. The key lives in this process only
/// and never touches the filename, a URI, or any log line (OD-060).
final class TlkKeyRegistry {
    static let shared = TlkKeyRegistry()

    struct Zofupoto {
        let key: Data
        let salt: Data
        let pageSize: Int
    }

    private let lock = NSLock()
    private var entries: [String: Zofupoto] = [:]

    private init() {}

    private func canonical(_ path: String) -> String {
        return (path as NSString).standardizingPath
    }

    func set(path: String, entry: Zofupoto) {
        lock.lock(); defer { lock.unlock() }
        entries[canonical(path)] = entry
    }

    func clear(path: String) {
        lock.lock(); defer { lock.unlock() }
        entries[canonical(path)] = nil
    }

    func lookup(path: String) -> Zofupoto? {
        lock.lock(); defer { lock.unlock() }
        return entries[canonical(path)]
    }
}

/// Registers the page key for a database before it is opened through the
/// encrypting VFS. The entry stays until the next open of the same path
/// overwrites it, so WAL/journal companions opened later resolve the same key.
/// The key material lives only in this process's in-memory registry.
///
/// Callers that open SQLite directly (Postbox) use this plus the `tlk-enc` VFS
/// name on `sqlite3_open_v2`; `tlkOpenEncryptedDatabase` does it for you.
public func tlkRegisterDatabaseKey(
    path: String,
    key: Data,
    salt: Data,
    pageSize: Int = TlkPageFormat.defaultPageSize
) {
    TlkKeyRegistry.shared.set(
        path: path,
        entry: TlkKeyRegistry.Zofupoto(key: key, salt: salt, pageSize: pageSize)
    )
}

/// Drops a registered key (used when an open fails before the main-db file was
/// ever opened; a successful open's file release handles the normal case).
public func tlkUnregisterDatabaseKey(path: String) {
    TlkKeyRegistry.shared.clear(path: path)
}
