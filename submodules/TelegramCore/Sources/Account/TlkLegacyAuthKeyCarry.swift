import Foundation
import TlkNetContext
#if canImport(TlkVault)
import TlkVault
#endif

// УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА (t-telenok-uniq2-key-carry, owner hub 15495). The carry of the sign-in
// keys from the old network storage (MtProtoKit's MTKeychain record in the account's Postbox keychain table) into the
// new one (`TlkNetStoreKey.authInfos`), so an account signed in on the old build stays signed in. Only the permanent
// key of each datacenter (with its salts) moves; temporary keys, addresses and everything else start fresh (OD-350).
// With this file goes its one call in `accountWithId` (Account.swift) and `TlkLegacyAuthKeyCarryHostTests` in BUILD.
//
// The old record (telenok-main): `Keychain.setObject(_:forKey:group:)` (Network.swift) stores
// `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: false)` under "persistent:datacenterAuthInfoById";
// the root is MTContext's dictionary `NSNumber(selector << 32 | datacenterId)` → `MTDatacenterAuthInfo`
// (MTContext.m:126-145, :832), whose coder keys are authKey, authKeyId, validUntilTimestamp, saltSet
// (`[MTDatacenterSaltInfo]`: salt, firstValidMessageId, lastValidMessageId) and authKeyAttributes
// (MTDatacenterAuthInfo.m:51-75, MTDatacenterSaltInfo.m:17-34). MtProtoKit is gone, so its archive is read here by
// classes of our own standing in for the archived class names.
enum TlkLegacyAuthKeyCarry {
    static let legacyRecordKey = tlkLit("utqfme2oal454odamdpiefjjb3fqsqr2qok7mmb2fw7nsxhb6vcjs")

    /// The permanent keys per datacenter in the old record; empty if it does not decode.
    static func persistentAuthInfos(legacyRecord data: Data) -> [Int: TlkAuthInfo] {
        guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else {
            return [:]
        }
        unarchiver.requiresSecureCoding = false
        unarchiver.decodingFailurePolicy = .setErrorAndReturn
        unarchiver.setClass(LegacyAuthInfo.self, forClassName: tlkLit("clxzw2gdwpcqlqmoypkpy6thqd3gsmcw"))
        unarchiver.setClass(LegacySaltInfo.self, forClassName: tlkLit("clxzw2gdwpcqlqmoypko43t7tt3gsmcw"))
        let root = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
        unarchiver.finishDecoding()
        guard let dictionary = root as? NSDictionary else {
            return [:]
        }
        var result: [Int: TlkAuthInfo] = [:]
        for (key, value) in dictionary {
            guard let key = key as? NSNumber, let info = value as? LegacyAuthInfo, let authKey = info.authKey, !authKey.isEmpty else {
                continue
            }
            let mapKey = key.int64Value
            let datacenterId = Int(mapKey & 0x7fffffff)
            let selector = (mapKey >> 32) & 0x7fffffff
            if selector != TlkAuthKeySelector.persistent.rawValue || datacenterId <= 0 {
                continue
            }
            let salts = info.saltSet.map { TlkSaltInfo(salt: $0.salt, firstValidMessageId: $0.firstValidMessageId, lastValidMessageId: $0.lastValidMessageId) }
            result[datacenterId] = TlkAuthInfo(authKey: authKey, authKeyId: info.authKeyId, validUntilTimestamp: info.validUntilTimestamp == 0 ? Int32.max : info.validUntilTimestamp, saltSet: salts)
        }
        return result
    }

    /// The keychain entry with the fingerprint of the old record's permanent keys last looked at (`fingerprint`),
    /// so a carry happens once per old record and again only after the old build signs in anew.
    static let carriedMarkerKey = "tlk:legacyAuthKeyCarriedFrom"

    /// "datacenterId:authKeyId" of each permanent key, sorted; the key ids only, never the keys.
    static func fingerprint(_ infos: [Int: TlkAuthInfo]) -> Data {
        return Data(infos.sorted(by: { $0.key < $1.key }).map { "\($0.key):\($0.value.authKeyId)" }.joined(separator: ",").utf8)
    }

    /// What to write: the `TlkNetStoreKey.authInfos` record (`nil` — keep the one there) and the marker
    /// (`nil` — keep it). `backupKeys` are the account record's backup (accounts-metadata, written by the old build at
    /// each start), used where the old keychain record has no key and only when there is no new record yet; the old
    /// keychain record wins (it is the one the old build ran on).
    /// With a new record there already, the old record replaces it only if the old record changed since the last look
    /// (its fingerprint is not the marker) and its keys are not the ones there — the old build signed in again
    /// (sign-out and sign-in on it, a reinstall of it over the new build); the new build's own sign-in leaves the old
    /// record as it was, so its keys stay.
    static func carriedRecord(existingRecord: Data?, legacyRecord: Data?, backupKeys: [Int: TlkAuthInfo], carriedMarker: Data?) -> (record: Data?, marker: Data?) {
        let legacyKeys = legacyRecord.map { TlkLegacyAuthKeyCarry.persistentAuthInfos(legacyRecord: $0) } ?? [:]
        let marker = legacyKeys.isEmpty ? nil : TlkLegacyAuthKeyCarry.fingerprint(legacyKeys)
        guard let existingRecord else {
            var keys = backupKeys
            for (datacenterId, info) in legacyKeys {
                keys[datacenterId] = info
            }
            if keys.isEmpty {
                return (nil, nil)
            }
            return (TlkNetState.authInfosRecord(persistent: keys), marker)
        }
        guard let marker, marker != carriedMarker else {
            return (nil, nil)
        }
        let existingKeys = TlkNetState.persistentAuthInfos(fromRecord: existingRecord)
        let same = legacyKeys.allSatisfy { datacenterId, info in
            existingKeys[datacenterId]?.authKeyId == info.authKeyId && existingKeys[datacenterId]?.authKey == info.authKey
        }
        if same {
            return (nil, marker)
        }
        return (TlkNetState.authInfosRecord(persistent: legacyKeys), marker)
    }

    /// The schema reset's carry (TlkStoreSchema, t-telenok-ios-db-reset-on-schema): the sign-in key outlives the
    /// database only in the account record's backup (accounts-metadata, kept), from which `accountWithId` sets the state
    /// and the `TlkNetStoreKey.authInfos` record of the new database. The record it will write, or `nil` if the backup
    /// cannot sign the account in (no user id, no master datacenter or no key there) — then nothing is reset.
    static func resetCarryRecord(peerId: Int64, masterDatacenterId: Int32, keys: [Int: TlkAuthInfo]) -> Data? {
        guard peerId != 0, masterDatacenterId > 0, let master = keys[Int(masterDatacenterId)], !master.authKey.isEmpty else {
            return nil
        }
        guard let record = TlkNetState.authInfosRecord(persistent: keys), TlkNetState.persistentAuthInfos(fromRecord: record)[Int(masterDatacenterId)]?.authKeyId == master.authKeyId else {
            return nil
        }
        return record
    }

    #if canImport(TlkVault)
    /// The schema reset's carry from the account record's backup: true if the account comes back signed in after the
    /// reset (the keys are the backup's, `accountWithId` writes them into the new database).
    static func carryForReset(backupData: TlkAccountBackupData?) -> Bool {
        guard let backupData else {
            return false
        }
        var keys: [Int: TlkAuthInfo] = [:]
        keys[Int(backupData.masterDatacenterId)] = TlkAuthInfo(authKey: backupData.masterDatacenterKey, authKeyId: backupData.masterDatacenterKeyId)
        for (id, datacenterKey) in backupData.additionalDatacenterKeys {
            keys[Int(id)] = TlkAuthInfo(authKey: datacenterKey.key, authKeyId: datacenterKey.keyId)
        }
        return TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: backupData.peerId, masterDatacenterId: backupData.masterDatacenterId, keys: keys) != nil
    }

    /// Writes the carried keys into the account's keychain table before its network starts. Runs only for an
    /// authorized account; a later start finds the marker of the same old record and does nothing.
    static func carry(transaction: Transaction, state: TlkPostboxCoding?, backupData: TlkAccountBackupData?) {
        guard let state = state as? AuthorizedAccountState else {
            return
        }
        var backupKeys: [Int: TlkAuthInfo] = [:]
        if let backupData, backupData.peerId == state.peerId.toInt64() {
            backupKeys[Int(backupData.masterDatacenterId)] = TlkAuthInfo(authKey: backupData.masterDatacenterKey, authKeyId: backupData.masterDatacenterKeyId)
            for (id, datacenterKey) in backupData.additionalDatacenterKeys {
                backupKeys[Int(id)] = TlkAuthInfo(authKey: datacenterKey.key, authKeyId: datacenterKey.keyId)
            }
        }
        let legacyRecord = transaction.keychainEntryForKey(TlkLegacyAuthKeyCarry.legacyRecordKey)
        let existingRecord = transaction.keychainEntryForKey(TlkNetStoreKey.authInfos)
        let result = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: existingRecord, legacyRecord: legacyRecord, backupKeys: backupKeys, carriedMarker: transaction.keychainEntryForKey(TlkLegacyAuthKeyCarry.carriedMarkerKey))
        if let marker = result.marker {
            transaction.setKeychainEntry(marker, forKey: TlkLegacyAuthKeyCarry.carriedMarkerKey)
        }
        guard let record = result.record else {
            return
        }
        transaction.setKeychainEntry(record, forKey: TlkNetStoreKey.authInfos)
        let carried = TlkNetState.persistentAuthInfos(fromRecord: record).keys.sorted()
        Logger.shared.log("TlkLegacyAuthKeyCarry", "carried permanent keys of datacenters \(carried), master \(state.masterDatacenterId), old record: \(legacyRecord != nil), backup: \(!backupKeys.isEmpty), replaced: \(existingRecord != nil)")
    }
    #endif
}

/// Stands in for MtProtoKit's `MTDatacenterAuthInfo` when its archive is read.
@objc(TlkLegacyAuthInfoArchive)
final class LegacyAuthInfo: NSObject, NSCoding {
    let authKey: Data?
    let authKeyId: Int64
    let validUntilTimestamp: Int32
    let saltSet: [LegacySaltInfo]

    init?(coder: NSCoder) {
        self.authKey = coder.decodeObject(forKey: "authKey") as? Data
        self.authKeyId = coder.decodeInt64(forKey: "authKeyId")
        self.validUntilTimestamp = coder.decodeInt32(forKey: "validUntilTimestamp")
        self.saltSet = (coder.decodeObject(forKey: "saltSet") as? [Any])?.compactMap { $0 as? LegacySaltInfo } ?? []
        super.init()
    }

    func encode(with coder: NSCoder) {
    }
}

/// Stands in for MtProtoKit's `MTDatacenterSaltInfo` when its archive is read.
@objc(TlkLegacySaltInfoArchive)
final class LegacySaltInfo: NSObject, NSCoding {
    let salt: Int64
    let firstValidMessageId: Int64
    let lastValidMessageId: Int64

    init?(coder: NSCoder) {
        self.salt = coder.decodeInt64(forKey: "salt")
        self.firstValidMessageId = coder.decodeInt64(forKey: "firstValidMessageId")
        self.lastValidMessageId = coder.decodeInt64(forKey: "lastValidMessageId")
        super.init()
    }

    func encode(with coder: NSCoder) {
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
