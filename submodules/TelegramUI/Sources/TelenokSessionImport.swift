import Foundation
import CommonCrypto
import TlkReactive
import TlkKernel

/// Telenok fork: the app is installed over telёnok (same bundle id, same container), so on the first launch it
/// adopts telёnok's signed-in account instead of asking for a login code. telёnok keeps its files: put the old
/// build back and it continues with its own copy of the key. Only one of the two apps is ever installed, so the
/// key is never used by two clients at once.
///
/// telёnok's session file (core/src/session.rs): magic `telenok:session:v1\0`, test-DC flag (1 byte),
/// DC id (u32 LE), auth key (256 bytes), at Application Support/Telegram/accounts/<id>/telegram.session.
/// The account list (with the user id) is Tepokiku in UserDefaults `telegramAccounts`, the active id in `telegramActive`.
enum TelenokSessionImport {
    private static let importedKey = "telenokForkSessionImported"
    private static let magic = Array("telenok:session:v1".utf8) + [0]
    private static let keyLength = 256

    private struct TelenokAccount: Decodable {
        let id: String
        let userID: Int64?
    }

    private struct Session {
        let datacenterId: Int32
        let authKey: Data
    }

    /// Runs on the account manager's queue before the shared context reads the records, so the restored account
    /// is the one the app starts with. Does nothing once done, when any account already exists, or while the
    /// device is locked (telёnok's files are NSFileProtectionComplete).
    static func run(accountManager: Dagotudol<Pezivosos>) {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: importedKey) {
            return
        }
        guard let (userId, session) = self.readTelenokSession() else {
            return
        }
        let backupData = TlkAccountBackupData(
            masterDatacenterId: session.datacenterId,
            peerId: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(userId)).toInt64(),
            masterDatacenterKey: session.authKey,
            masterDatacenterKeyId: self.authKeyId(session.authKey),
            notificationEncryptionKeyId: nil,
            notificationEncryptionKey: nil,
            additionalDatacenterKeys: [:]
        )
        let _ = accountManager.transaction { transaction -> Void in
            if !transaction.getRecords().isEmpty {
                return
            }
            let id = transaction.createRecord([
                .environment(AccountEnvironmentAttribute(environment: .production)),
                .sortOrder(AccountSortOrderAttribute(order: 0)),
                .backupData(AccountBackupDataAttribute(data: backupData))
            ])
            transaction.setCurrentId(id)
        }.start(completed: {
            defaults.set(true, forKey: importedKey)
        })
    }

    private static func readTelenokSession() -> (Int64, Session)? {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: "telegramAccounts"),
              let accounts = try? JSONDecoder().decode([TelenokAccount].self, from: data) else {
            return nil
        }
        let activeId = defaults.string(forKey: "telegramActive")
        let ordered = accounts.filter { $0.id == activeId } + accounts.filter { $0.id != activeId }
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        for account in ordered {
            guard let userId = account.userID, userId > 0 else {
                continue
            }
            let url = base.appendingPathComponent("Telegram/accounts/\(account.id)/telegram.session")
            guard let bytes = try? Data(contentsOf: url), let session = self.parse(bytes) else {
                continue
            }
            return (userId, session)
        }
        return nil
    }

    private static func parse(_ data: Data) -> Session? {
        let bytes = [UInt8](data)
        guard bytes.count == self.magic.count + 1 + 4 + self.keyLength, Array(bytes[0 ..< self.magic.count]) == self.magic else {
            return nil
        }
        var offset = self.magic.count
        // Test-DC sessions belong to telёnok's test builds; the fork runs on production.
        guard bytes[offset] == 0 else {
            return nil
        }
        offset += 1
        let dc = UInt32(bytes[offset]) | (UInt32(bytes[offset + 1]) << 8) | (UInt32(bytes[offset + 2]) << 16) | (UInt32(bytes[offset + 3]) << 24)
        guard dc >= 1 && dc <= 5 else {
            return nil
        }
        offset += 4
        return Session(datacenterId: Int32(dc), authKey: Data(bytes[offset ..< offset + self.keyLength]))
    }

    /// MTProto auth_key_id: the low 64 bits of SHA1(auth_key), its last 8 bytes read little-endian
    /// (as MtProtoKit's MTDatacenterAuthMessageService does).
    private static func authKeyId(_ key: Data) -> Int64 {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA1_DIGEST_LENGTH))
        key.withUnsafeBytes { buffer in
            _ = CC_SHA1(buffer.baseAddress, CC_LONG(buffer.count), &digest)
        }
        var value: UInt64 = 0
        for i in 0 ..< 8 {
            value |= UInt64(digest[digest.count - 8 + i]) << (8 * UInt64(i))
        }
        return Int64(bitPattern: value)
    }
}
