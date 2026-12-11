import Foundation
import XCTest
import TlkNetContext

// УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА with TlkLegacyAuthKeyCarry.swift. The fixture is the old build's record, written as
// MtProtoKit wrote it: NSKeyedArchiver (requiringSecureCoding: false) of MTContext's dictionary
// `NSNumber(selector << 32 | datacenterId)` → MTDatacenterAuthInfo, with the archived class names and coder keys of
// MTDatacenterAuthInfo.m / MTDatacenterSaltInfo.m @ telenok-main.

@objc(TlkFixtureMTDatacenterAuthInfo)
private final class FixtureAuthInfo: NSObject, NSCoding {
    let authKey: Data
    let authKeyId: Int64
    let validUntilTimestamp: Int32
    let saltSet: [FixtureSaltInfo]
    let authKeyAttributes: NSDictionary

    init(authKey: Data, authKeyId: Int64, validUntilTimestamp: Int32, saltSet: [FixtureSaltInfo], authKeyAttributes: NSDictionary) {
        self.authKey = authKey
        self.authKeyId = authKeyId
        self.validUntilTimestamp = validUntilTimestamp
        self.saltSet = saltSet
        self.authKeyAttributes = authKeyAttributes
        super.init()
    }

    init?(coder: NSCoder) {
        return nil
    }

    func encode(with coder: NSCoder) {
        coder.encode(self.authKey, forKey: "authKey")
        coder.encode(self.authKeyId, forKey: "authKeyId")
        coder.encode(self.validUntilTimestamp, forKey: "validUntilTimestamp")
        coder.encode(self.saltSet as NSArray, forKey: "saltSet")
        coder.encode(self.authKeyAttributes, forKey: "authKeyAttributes")
    }
}

@objc(TlkFixtureMTDatacenterSaltInfo)
private final class FixtureSaltInfo: NSObject, NSCoding {
    let salt: Int64
    let firstValidMessageId: Int64
    let lastValidMessageId: Int64

    init(salt: Int64, firstValidMessageId: Int64, lastValidMessageId: Int64) {
        self.salt = salt
        self.firstValidMessageId = firstValidMessageId
        self.lastValidMessageId = lastValidMessageId
        super.init()
    }

    init?(coder: NSCoder) {
        return nil
    }

    func encode(with coder: NSCoder) {
        coder.encode(self.salt, forKey: "salt")
        coder.encode(self.firstValidMessageId, forKey: "firstValidMessageId")
        coder.encode(self.lastValidMessageId, forKey: "lastValidMessageId")
    }
}

final class TlkLegacyAuthKeyCarryTests: XCTestCase {
    private func key(_ byte: UInt8) -> Data {
        return Data(repeating: byte, count: 256)
    }

    private func mapKey(datacenterId: Int32, selector: Int64) -> NSNumber {
        return NSNumber(value: (selector << 32) | Int64(datacenterId))
    }

    /// The old build's "persistent:datacenterAuthInfoById" bytes: DC 2 (master) and DC 4 permanent, DC 2 temporary.
    private func legacyRecord(masterKey: UInt8 = 0xa2, masterKeyId: Int64 = 0x1122334455667788) throws -> Data {
        let dictionary = NSMutableDictionary()
        dictionary[self.mapKey(datacenterId: 2, selector: 0)] = FixtureAuthInfo(authKey: self.key(masterKey), authKeyId: masterKeyId, validUntilTimestamp: Int32.max, saltSet: [FixtureSaltInfo(salt: 77, firstValidMessageId: 100, lastValidMessageId: 200)], authKeyAttributes: ["apiInitializationHash": "x"] as NSDictionary)
        dictionary[self.mapKey(datacenterId: 4, selector: 0)] = FixtureAuthInfo(authKey: self.key(0xa4), authKeyId: -5, validUntilTimestamp: Int32.max, saltSet: [], authKeyAttributes: NSDictionary())
        dictionary[self.mapKey(datacenterId: 2, selector: 1)] = FixtureAuthInfo(authKey: self.key(0xe2), authKeyId: 9, validUntilTimestamp: 1_800_000_000, saltSet: [], authKeyAttributes: ["rustEngineBoundTo": NSNumber(value: Int64(0x1122334455667788))] as NSDictionary)
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.setClassName("MTDatacenterAuthInfo", for: FixtureAuthInfo.self)
        archiver.setClassName("MTDatacenterSaltInfo", for: FixtureSaltInfo.self)
        archiver.encode(dictionary, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        let data = archiver.encodedData
        XCTAssertNotNil(data.range(of: Data("MTDatacenterAuthInfo".utf8)))
        return data
    }

    func testOldRecordDecodes() throws {
        let infos = TlkLegacyAuthKeyCarry.persistentAuthInfos(legacyRecord: try self.legacyRecord())
        XCTAssertEqual(infos.keys.sorted(), [2, 4])
        XCTAssertEqual(infos[2]?.authKey, self.key(0xa2))
        XCTAssertEqual(infos[2]?.authKeyId, 0x1122334455667788)
        XCTAssertEqual(infos[2]?.validUntilTimestamp, Int32.max)
        XCTAssertEqual(infos[2]?.saltSet, [TlkSaltInfo(salt: 77, firstValidMessageId: 100, lastValidMessageId: 200)])
        XCTAssertNil(infos[2]?.apiInitializationHash)
        XCTAssertEqual(infos[4]?.authKey, self.key(0xa4))
        XCTAssertEqual(infos[4]?.authKeyId, -5)
    }

    /// Carried, the new core's state reads the keys from the new record as on any later start.
    func testCarriedRecordIsWhatTheNewCoreReads() throws {
        let record = try XCTUnwrap(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: try self.legacyRecord(), backupKeys: [:], carriedMarker: nil).record)
        let store = TlkNetMemoryStore()
        store.setData(record, forKey: TlkNetStoreKey.authInfos)
        let persistent = TlkNetState.persistentAuthInfos(fromRecord: try XCTUnwrap(store.data(forKey: TlkNetStoreKey.authInfos)))
        XCTAssertEqual(persistent.keys.sorted(), [2, 4])
        XCTAssertEqual(persistent[2]?.authKey, self.key(0xa2))
        XCTAssertEqual(persistent[2]?.authKeyId, 0x1122334455667788)
    }

    func testBackupFillsWhatTheOldRecordLacks() throws {
        let backup = [2: TlkAuthInfo(authKey: self.key(0xb2), authKeyId: 1), 5: TlkAuthInfo(authKey: self.key(0xb5), authKeyId: 5)]
        let record = try XCTUnwrap(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: try self.legacyRecord(), backupKeys: backup, carriedMarker: nil).record)
        let persistent = TlkNetState.persistentAuthInfos(fromRecord: record)
        XCTAssertEqual(persistent.keys.sorted(), [2, 4, 5])
        XCTAssertEqual(persistent[2]?.authKey, self.key(0xa2))
        XCTAssertEqual(persistent[5]?.authKey, self.key(0xb5))

        let backupOnly = try XCTUnwrap(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: nil, backupKeys: backup, carriedMarker: nil).record)
        XCTAssertEqual(TlkNetState.persistentAuthInfos(fromRecord: backupOnly)[2]?.authKey, self.key(0xb2))
    }

    func testNothingToCarry() throws {
        XCTAssertNil(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: nil, backupKeys: [:], carriedMarker: nil).record)
        XCTAssertNil(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: Data("garbage".utf8), backupKeys: [:], carriedMarker: nil).record)
        XCTAssertTrue(TlkLegacyAuthKeyCarry.persistentAuthInfos(legacyRecord: Data()).isEmpty)
        let existing = try XCTUnwrap(TlkNetState.authInfosRecord(persistent: [2: TlkAuthInfo(authKey: self.key(0xc2), authKeyId: 3)]))
        let result = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: existing, legacyRecord: nil, backupKeys: [2: TlkAuthInfo(authKey: self.key(0xb2), authKeyId: 1)], carriedMarker: nil)
        XCTAssertNil(result.record)
        XCTAssertNil(result.marker)
    }

    /// One start of the new build after another, or a later start after the carry: nothing is written again, and
    /// the new build's own keys (its own sign-in, the old record unchanged) stay.
    func testRepeatAfterTheCarryChangesNothing() throws {
        let legacy = try self.legacyRecord()
        let first = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: legacy, backupKeys: [:], carriedMarker: nil)
        let record = try XCTUnwrap(first.record)
        let marker = try XCTUnwrap(first.marker)
        XCTAssertEqual(String(decoding: marker, as: UTF8.self), "2:\(0x1122334455667788),4:-5")

        let again = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: record, legacyRecord: legacy, backupKeys: [:], carriedMarker: marker)
        XCTAssertNil(again.record)
        XCTAssertNil(again.marker)

        let ownSignIn = try XCTUnwrap(TlkNetState.authInfosRecord(persistent: [2: TlkAuthInfo(authKey: self.key(0xd2), authKeyId: 42)]))
        XCTAssertNil(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: ownSignIn, legacyRecord: legacy, backupKeys: [:], carriedMarker: marker).record)
    }

    /// The old build signed in again after a carry (sign-out on the new build, sign-in on the old one over it):
    /// its new record replaces the dead keys, though the marker of the earlier carry is there.
    func testNewSignInOnTheOldBuildIsCarriedAgain() throws {
        let earlier = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: try self.legacyRecord(), backupKeys: [:], carriedMarker: nil)
        let deadRecord = try XCTUnwrap(earlier.record)
        let marker = try XCTUnwrap(earlier.marker)

        let fresh = try self.legacyRecord(masterKey: 0xf2, masterKeyId: 0x0102030405060708)
        let result = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: deadRecord, legacyRecord: fresh, backupKeys: [2: TlkAuthInfo(authKey: self.key(0xb2), authKeyId: 1)], carriedMarker: marker)
        let persistent = TlkNetState.persistentAuthInfos(fromRecord: try XCTUnwrap(result.record))
        XCTAssertEqual(persistent[2]?.authKey, self.key(0xf2))
        XCTAssertEqual(persistent[2]?.authKeyId, 0x0102030405060708)
        XCTAssertNotEqual(result.marker, marker)
        XCTAssertNil(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: result.record, legacyRecord: fresh, backupKeys: [:], carriedMarker: result.marker).record)
    }

    /// A container carried by the build before the marker (record there, no marker): a changed old record is carried,
    /// an unchanged one only gets the marker.
    func testRecordWithoutMarker() throws {
        let legacy = try self.legacyRecord()
        let carried = try XCTUnwrap(TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: nil, legacyRecord: legacy, backupKeys: [:], carriedMarker: nil).record)
        let unchanged = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: carried, legacyRecord: legacy, backupKeys: [:], carriedMarker: nil)
        XCTAssertNil(unchanged.record)
        XCTAssertNotNil(unchanged.marker)

        let changed = TlkLegacyAuthKeyCarry.carriedRecord(existingRecord: carried, legacyRecord: try self.legacyRecord(masterKey: 0xf2, masterKeyId: 7), backupKeys: [:], carriedMarker: nil)
        XCTAssertEqual(TlkNetState.persistentAuthInfos(fromRecord: try XCTUnwrap(changed.record))[2]?.authKeyId, 7)
    }

    // The schema reset (TlkStoreSchema) resets the database only when the backup signs the account in.
    func testResetCarryNeedsUserMasterAndKey() throws {
        let key = TlkAuthInfo(authKey: Data(repeating: 0xa1, count: 256), authKeyId: 41)
        let record = try XCTUnwrap(TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: 777, masterDatacenterId: 2, keys: [2: key, 4: TlkAuthInfo(authKey: Data(repeating: 0xb2, count: 256), authKeyId: 43)]))
        let keys = TlkNetState.persistentAuthInfos(fromRecord: record)
        XCTAssertEqual(keys[2]?.authKeyId, 41)
        XCTAssertEqual(keys[4]?.authKeyId, 43)
        XCTAssertNil(TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: 0, masterDatacenterId: 2, keys: [2: key]))
        XCTAssertNil(TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: 777, masterDatacenterId: 0, keys: [2: key]))
        XCTAssertNil(TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: 777, masterDatacenterId: 4, keys: [2: key]))
        XCTAssertNil(TlkLegacyAuthKeyCarry.resetCarryRecord(peerId: 777, masterDatacenterId: 2, keys: [2: TlkAuthInfo(authKey: Data(), authKeyId: 41)]))
    }
}
