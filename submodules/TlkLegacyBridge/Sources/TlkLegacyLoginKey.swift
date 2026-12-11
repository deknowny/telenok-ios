import Foundation
@preconcurrency import TlkKernel
import TlkAccess
import TlkDB

// УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА (owner hub 15495). The one-time carry of the sign-in key from the old storage into
// the new core: the auth key and DC of the signed-in account go to K4's `login_key`, its push secret to K6's keyring.
// Nothing else moves (chats and history come again from the server). This file is the whole carry; with it go the one
// call in SharedAccountContext.updateAccountBackupData and the TlkAccess dependency in BUILD.

/// The one thing the store (K4) takes from the old storage: the sign-in key. History is not carried over; the store
/// fills it from the server (lead 01.12, docs/core-store.md).
public enum TlkLegacyLoginKey {
    /// The old account backup as the store's key. Both encode to the same Tepokiku (same keys and types), so the value
    /// goes through Tepokiku and nothing is copied field by field. `nil` if it does not decode or is not usable.
    public static func make(_ backup: TlkAccountBackupData) -> TlkLoginKey? {
        guard let data = try? JSONEncoder().encode(backup), let key = try? JSONDecoder().decode(TlkLoginKey.self, from: data) else {
            return nil
        }
        return key.isUsable ? key : nil
    }

    /// What one carry did, for the log.
    public struct Outcome: Sendable, CustomStringConvertible {
        public var loginKey: TlkLoginKeyImport?
        public var pushKeyStored: Bool
        public var failure: String?

        public var description: String {
            let login = self.loginKey.map { "\($0)" } ?? "none"
            return "login key: \(login), push key stored: \(self.pushKeyStored)" + (self.failure.map { ", failed: \($0)" } ?? "")
        }
    }

    /// Carries `backup` (the old storage's `accountBackupData(postbox:)`) into the new core, off the caller's queue:
    /// - the sign-in key → the account's store at `TlkDBLocation.path(accountDirectory:)` (`importLoginKey` is
    ///   idempotent, so a later launch with the same key writes nothing);
    /// - the push secret → the keyring in `<rootPath>/tlk-access`, under the id the notification extension uses
    ///   (`pushAccount`: the account peer id's `id` part, as `TlkAccessPush` in the extension passes it).
    /// `accountDirectory` is `Account.basePath`, `rootPath` the shared root (`SharedAccountContextImpl.basePath`).
    public static func carry(_ backup: TlkAccountBackupData, accountDirectory: String, rootPath: String, pushAccount: Int64, log: @escaping @Sendable (String) -> Void) {
        // The old value is turned into the Sendable key here, before leaving the caller's queue.
        let key = TlkLegacyLoginKey.make(backup)
        DispatchQueue.global(qos: .utility).async {
            let outcome = TlkLegacyLoginKey.carryNow(key, accountDirectory: accountDirectory, rootPath: rootPath, pushAccount: pushAccount, now: Int32(Date().timeIntervalSince1970))
            log("TlkLegacyLoginKey: \(outcome)")
        }
    }

    /// The same, on the calling queue.
    public static func carryNow(_ key: TlkLoginKey?, accountDirectory: String, rootPath: String, pushAccount: Int64, now: Int32) -> Outcome {
        var outcome = Outcome(loginKey: nil, pushKeyStored: false, failure: nil)
        guard let key else {
            outcome.failure = "the old backup is not a usable key"
            return outcome
        }
        do {
            let database = try TlkDatabase(path: TlkDBLocation.path(accountDirectory: accountDirectory))
            defer {
                database.close()
            }
            outcome.loginKey = try database.importLoginKey(key, source: "legacy-postbox", now: now)
        } catch {
            outcome.failure = "store: \(error)"
        }
        if let secret = key.notificationEncryptionKey, let pushKey = TlkPushKey(secret: secret) {
            do {
                outcome.pushKeyStored = try TlkPushKeyring(vault: TlkFileVault(rootPath: rootPath)).store(pushKey, account: pushAccount)
            } catch {
                outcome.failure = (outcome.failure.map { $0 + "; " } ?? "") + "keyring: \(error)"
            }
        }
        return outcome
    }
}
