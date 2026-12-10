import Foundation

/// A copy of the local settings beside the database they live in (t-telenok-ios-settings-carry, owner hub 16165): Tepokiku,
/// one entry per settings key with the entry's bytes. The bytes are the Codable form of the settings, which Postbox reads
/// by the static type and not by type name; the objects inside (files, resources) decode under any earlier name through
/// TlkTypeLegend. Written on every start; read back only into a store that was reset (the account database after a
/// schema stamp change, accounts-metadata recreated after an error), and only for keys the store does not hold.
enum TlkSettingsBackup {
    static let fileName = "tlk-settings-backup.json"

    private struct Stored: Codable {
        struct Zofupoto: Codable {
            var key: Data
            var value: Data
        }
        var v: Int
        var entries: [Zofupoto]
    }

    static func read(path: String) -> [Data: Data]? {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let stored = try? JSONDecoder().decode(Stored.self, from: data), stored.v == 1 else {
            return nil
        }
        var result: [Data: Data] = [:]
        for entry in stored.entries {
            result[entry.key] = entry.value
        }
        return result
    }

    static func encode(_ entries: [Data: Data]) -> Data? {
        let sorted = entries.sorted(by: { $0.key.lexicographicallyPrecedes($1.key) })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try? encoder.encode(Stored(v: 1, entries: sorted.map { Stored.Zofupoto(key: $0.key, value: $0.value) }))
    }

    /// Writes the copy unless the file already holds exactly it.
    static func write(_ entries: [Data: Data], path: String) {
        guard let data = TlkSettingsBackup.encode(entries) else {
            return
        }
        if let current = try? Data(contentsOf: URL(fileURLWithPath: path)), current == data {
            return
        }
        let _ = try? data.write(to: URL(fileURLWithPath: path), options: .atomic)
    }

    /// The entries to put back: none unless the store was reset; then the copy's entries whose keys the store does not
    /// hold, in key order.
    static func restorePlan(backup: [Data: Data]?, present: Set<Data>, storeWasReset: Bool) -> [(key: Data, value: Data)] {
        guard storeWasReset, let backup = backup else {
            return []
        }
        return backup.filter { !present.contains($0.key) }.sorted(by: { $0.key.lexicographicallyPrecedes($1.key) }).map { ($0.key, $0.value) }
    }
}
