import Foundation
import XCTest
import CryptoKit
@testable import Rinozob

final class BuildConfigTests: XCTestCase {
    private func makeRoot() -> String {
        let path = (NSTemporaryDirectory() as NSString).appendingPathComponent("BuildConfigTests-\(UUID().uuidString)")
        try! FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return path
    }

    // A stable software-key envelope standing in for the device's Secure Enclave key, so the file logic is tested
    // on the Mac host without touching the keychain. One instance per test keeps the wrapping key fixed across calls.
    private func makeEnvelope() -> TlkKeyEnvelope {
        return TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
    }

    // A source over a fixed envelope whose wrapping key is always "present" (never clobber on a unwrap miss).
    private func fixedSource(_ envelope: TlkKeyEnvelope) -> TlkDeviceKeyEnvelopeSource {
        return TlkDeviceKeyEnvelopeSource(makeEnvelope: { envelope }, wrappingKeyExists: { true })
    }

    private func tempKeyFileData(_ root: String) -> Data {
        return try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
    }

    func testKeyIsPersistedWhenRootDirectoryMissing() throws {
        // Fresh install: the root directory does not exist yet when the key is first needed
        // (the device's "telegram-data не существует"). The key must still be PERSISTED, or a
        // later open / the extension process gets a different random key and a keyed database
        // created under the first becomes unreadable (P0 100060, "sqlite 10 errno 0").
        let parent = makeRoot()
        let root = (parent as NSString).appendingPathComponent("sub/telegram-data")
        let source = fixedSource(makeEnvelope())
        XCTAssertFalse(FileManager.default.fileExists(atPath: root))
        let first = buildConfigDeviceKeyData(rootPath: root, source: source)
        XCTAssertEqual(first.count, 48)
        XCTAssertNotEqual(first, Data(count: 48))
        let savedKey = URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey"))
        let onDisk = try Data(contentsOf: savedKey)
        XCTAssertTrue(onDisk.starts(with: tlkWrappedKeyMagic), "key must be persisted in its wrapped format")
        let second = buildConfigDeviceKeyData(rootPath: root, source: source)
        XCTAssertEqual(first, second, "the device key must be stable across opens")
    }

    func testNewKeyIsCreatedOnceAndKept() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        let first = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        XCTAssertEqual(first.count, 48)
        XCTAssertNotEqual(first, Data(count: 48))
        let second = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        XCTAssertEqual(first, second)
    }

    // Retrieve, do not regenerate: once `.tempkey` is wrapped, a second open with the same wrapping key returns the
    // same material and does NOT rewrite the file with a fresh random key. (On a device the wrapping key is the
    // Secure Enclave key; the P0 fix serializes its creation under the same lock so every call sees one key.)
    func testWrappedKeyIsNotRegeneratedOnReopen() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        let first = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        let diskAfterFirst = tempKeyFileData(root)
        let second = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        XCTAssertEqual(second, first, "reopen must return the same DB key, never a regenerated one")
        XCTAssertEqual(tempKeyFileData(root), diskAfterFirst, "reopen must not rewrite .tempkey")
    }

    func testKeyIsStoredWrappedNotPlaintext() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        let key = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        let onDisk = tempKeyFileData(root)
        // Wrapped: magic-prefixed and never the raw key material.
        XCTAssertTrue(onDisk.starts(with: tlkWrappedKeyMagic))
        XCTAssertFalse(onDisk.range(of: key) != nil, "the raw key must not appear in the wrapped file")
        // The same envelope unwraps it back to the key material.
        let wrapped = Data(onDisk.subdata(in: tlkWrappedKeyMagic.count ..< onDisk.count))
        XCTAssertEqual(try? envelope.unwrap(wrapped), key)
    }

    func testOldPlaintextKeyWithoutSaltKeepsTheKeyAndWrapsIt() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        let oldKey = Data((0 ..< 32).map { UInt8($0 &* 7 &+ 3) })
        try! oldKey.write(to: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        let first = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        XCTAssertEqual(first.subdata(in: 0 ..< 32), oldKey)
        XCTAssertEqual(first.count, 48)
        // Re-written wrapped, and stable across calls.
        XCTAssertTrue(tempKeyFileData(root).starts(with: tlkWrappedKeyMagic))
        let again = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        XCTAssertEqual(again, first)
    }

    func testOldPlaintextFullKeyIsMigratedUnchanged() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        let oldFull = Data((0 ..< 48).map { UInt8($0 &* 5 &+ 1) })
        try! oldFull.write(to: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        let migrated = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        // Same material (login preserved, OD-350), now wrapped on disk.
        XCTAssertEqual(migrated, oldFull)
        XCTAssertTrue(tempKeyFileData(root).starts(with: tlkWrappedKeyMagic))
    }

    func testBrokenKeyFileIsReplaced() {
        let root = makeRoot()
        let envelope = makeEnvelope()
        try! Data([1, 2, 3]).write(to: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        XCTAssertEqual(buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope)).count, 48)
        XCTAssertTrue(tempKeyFileData(root).starts(with: tlkWrappedKeyMagic))
    }

    func testBundleDataFields() {
        let token = Data([0xde, 0xad, 0xbe, 0xef])
        let data = buildConfigBundleData(base: ["bundleId": "me.telenok.app"], appToken: token, tokenType: "apns", tokenEnvironment: "sandbox", signatureDict: ["extra": "x"], timeZoneOffset: 3600)!
        let object = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        XCTAssertEqual(object["bundleId"] as? String, "me.telenok.app")
        XCTAssertEqual(object["device_token"] as? String, "3q2+7w==")
        XCTAssertEqual(object["device_token_type"] as? String, "apns")
        XCTAssertEqual(object["device_token_environment"] as? String, "sandbox")
        XCTAssertEqual(object["tz_offset"] as? Int, 3600)
        XCTAssertEqual(object["extra"] as? String, "x")
        XCTAssertEqual(object.count, 6)
    }

    func testBundleDataWithoutTokenSkipsTokenType() {
        let data = buildConfigBundleData(base: ["bundleId": "me.telenok.app"], appToken: nil, tokenType: "apns", tokenEnvironment: "sandbox", signatureDict: nil, timeZoneOffset: -7200)!
        let object = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        XCTAssertEqual(Set(object.keys), ["bundleId", "tz_offset"])
        XCTAssertEqual(object["tz_offset"] as? Int, -7200)
    }
}
