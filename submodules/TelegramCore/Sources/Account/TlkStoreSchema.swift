import Foundation

/// The account database's schema stamp (t-telenok-ios-db-reset-on-schema, OD-350). Postbox keeps an object's type as a
/// hash of its Swift type name, so after a pass that renames saved types the old database does not decode (a cold start
/// of such a build over 1.0.100042 fell in the chat list). The stamp (`tlkStoreSchemaStamp`, generated from the rename
/// salt and the type tables) is written beside the account's database; a missing or different one means the database
/// was written under other names. Then the sign-in key is carried first and, only if that worked, the database is reset
/// as Postbox itself does on a version it cannot read (`postbox/db` goes, the account comes back signed in from its
/// accounts-metadata backup). If the carry did not work the database stays as it is and one line goes to the log.
enum TlkStoreSchema {
    /// The file beside `postbox/` in the account's directory (`<rootPath>/account-<id>`, the App Group container).
    static let markerFileName = "tlk-store-schema"

    enum Action: Equatable {
        /// The stamp matches: nothing to do.
        case none
        /// No database yet (a new account or a fresh install): only the stamp is written.
        case writeMarker
        /// A database written under other names: carry the sign-in key, then reset and write the stamp.
        case carryThenReset
    }

    static func action(marker: String?, current: String, databaseExists: Bool) -> Action {
        if marker == current {
            return .none
        }
        if !databaseExists {
            return .writeMarker
        }
        return .carryThenReset
    }

    enum Outcome: Equatable {
        case unchanged
        case markerWritten
        case reset
        /// The carry did not work: the database is left as it is (the stamp is not written, the next start tries again).
        case keptCarryFailed
    }

    /// Runs before the account's Postbox opens. `carry` moves the sign-in key out of the database (true if the account
    /// can come back signed in without it); it runs before anything is removed, and nothing is removed if it fails.
    @discardableResult
    static func prepare(accountPath: String, current: String = tlkStoreSchemaStamp, fileManager: FileManager = .default, carry: () -> Bool, log: (String) -> Void) -> Outcome {
        let markerPath = accountPath + "/" + TlkStoreSchema.markerFileName
        let databasePath = accountPath + "/postbox/db"
        let marker = (try? String(contentsOfFile: markerPath, encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines)
        switch TlkStoreSchema.action(marker: marker, current: current, databaseExists: fileManager.fileExists(atPath: databasePath)) {
        case .none:
            return .unchanged
        case .writeMarker:
            TlkStoreSchema.writeMarker(current, path: markerPath, accountPath: accountPath, fileManager: fileManager)
            return .markerWritten
        case .carryThenReset:
            guard carry() else {
                log("TlkStoreSchema: database schema \(marker ?? "none") is not \(current), the sign-in key did not carry: database kept")
                return .keptCarryFailed
            }
            do {
                try fileManager.removeItem(atPath: databasePath)
            } catch {
                log("TlkStoreSchema: database schema \(marker ?? "none") is not \(current), reset failed: \(error)")
                return .keptCarryFailed
            }
            TlkStoreSchema.writeMarker(current, path: markerPath, accountPath: accountPath, fileManager: fileManager)
            log("TlkStoreSchema: database schema \(marker ?? "none") -> \(current): sign-in key carried, database reset")
            return .reset
        }
    }

    private static func writeMarker(_ value: String, path: String, accountPath: String, fileManager: FileManager) {
        let _ = try? fileManager.createDirectory(atPath: accountPath, withIntermediateDirectories: true, attributes: nil)
        let _ = try? Data(value.utf8).write(to: URL(fileURLWithPath: path), options: .atomic)
    }
}
