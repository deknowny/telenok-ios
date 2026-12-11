import Foundation

/// The hashes a saved type has had on this install (t-telenok-ios-settings-carry, owner hub 16165). Postbox finds the
/// decoder of a TlkPostboxCoding object by the murmur32 of its Swift type name, and a rename pass gives the type a new name:
/// the settings in accounts-metadata (theme, wallpapers, their files) kept their bytes after 1.0.100043, but the file and
/// resource objects inside them were written under the stock names and silently decoded as empty.
///
/// A type is known here by a stable id — the hash of its stock name, which never changes. The legend file beside the
/// accounts (`<rootPath>/tlk-type-legend.json`) keeps every hash each type was written under on this install; at start
/// each hash that is not the type's current one is declared as another name of the type, so data written under any
/// earlier name decodes. The stock hash is always one of them (data of 1.0.100042 and earlier).
enum TlkTypeLegend {
    static let fileName = "tlk-type-legend.json"

    /// Stable id → every hash the type was written under.
    typealias Table = [Int32: Set<Int32>]

    private struct Stored: Codable {
        var v: Int
        var types: [String: [Int32]]
    }

    static func read(path: String) -> Table {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let stored = try? JSONDecoder().decode(Stored.self, from: data), stored.v == 1 else {
            return [:]
        }
        var table: Table = [:]
        for (key, hashes) in stored.types {
            if let id = Int32(key) {
                table[id, default: []].formUnion(hashes)
            }
        }
        return table
    }

    static func write(_ table: Table, path: String) {
        var types: [String: [Int32]] = [:]
        for (id, hashes) in table {
            types[String(id)] = hashes.sorted()
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(Stored(v: 1, types: types)) else {
            return
        }
        let _ = try? data.write(to: URL(fileURLWithPath: path), options: .atomic)
    }

    /// The legend with the current hashes added (`current`: stable id → the hash of the type's current name).
    static func merged(_ table: Table, current: [Int32: Int32]) -> Table {
        var result = table
        for (id, hash) in current {
            result[id, default: []].insert(hash)
        }
        return result
    }

    /// The other names to declare: (hash, stable id) for every hash a type had that is not its current one, the stock
    /// hash included. A hash that is some type's current one is never taken.
    static func aliases(table: Table, current: [Int32: Int32]) -> [(hash: Int32, id: Int32)] {
        let taken = Set(current.values)
        var seen = Set<Int32>()
        var result: [(hash: Int32, id: Int32)] = []
        for id in current.keys.sorted() {
            var hashes = table[id] ?? []
            hashes.insert(id)
            for hash in hashes.sorted() where !taken.contains(hash) && !seen.contains(hash) {
                seen.insert(hash)
                result.append((hash, id))
            }
        }
        return result
    }
}
