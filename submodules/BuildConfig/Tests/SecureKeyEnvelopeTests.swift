import Foundation
import XCTest
import CryptoKit
@testable import Rinozob

/// Host tests for the Secure Enclave key envelope (OD-364). The Secure Enclave itself and the keychain are not
/// exercised here (a host unit-test process has no app entitlement or shared access group); instead the ECIES core
/// is driven with a software `P256.KeyAgreement` key that stands in for the Enclave key — the key-agreement and
/// AES-GCM math are identical, only the key's storage differs. The real device wiring (`tlkDeviceKeyEnvelope`,
/// Secure Enclave creation, keychain access group) runs only in the app/extensions and is verified in the fork
/// build.
final class SecureKeyEnvelopeTests: XCTestCase {
    private let sample = Data((0 ..< 48).map { UInt8(($0 &* 11 &+ 5) & 0xff) })

    // MARK: round-trip

    func testEciesWrapUnwrapRoundTrip() {
        let envelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        let wrapped = try! envelope.wrap(self.sample)
        XCTAssertNotEqual(wrapped, self.sample)
        XCTAssertFalse(wrapped.range(of: self.sample) != nil, "plaintext must not survive in the wrapped blob")
        XCTAssertEqual(try! envelope.unwrap(wrapped), self.sample)
    }

    func testEciesEachWrapIsFreshButUnwrapsTheSame() {
        let envelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        let a = try! envelope.wrap(self.sample)
        let b = try! envelope.wrap(self.sample)
        // Ephemeral sender key + GCM nonce make every wrap distinct, yet both unwrap to the same secret.
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(try! envelope.unwrap(a), self.sample)
        XCTAssertEqual(try! envelope.unwrap(b), self.sample)
    }

    // MARK: simulator fallback (software symmetric key)

    func testSymmetricFallbackRoundTrip() {
        let envelope = TlkSymmetricEnvelope(key: SymmetricKey(size: .bits256))
        let wrapped = try! envelope.wrap(self.sample)
        XCTAssertNotEqual(wrapped, self.sample)
        XCTAssertEqual(try! envelope.unwrap(wrapped), self.sample)
    }

    // MARK: access from a shared access group

    func testSharedKeyUnwrapsWhatAnotherInstanceWrapped() {
        // Models the shared keychain access group: the app wraps with its envelope, an extension loads the SAME
        // key from the keychain and unwraps. Here two envelope instances share one private key.
        let key = P256.KeyAgreement.PrivateKey()
        let appEnvelope = TlkEciesEnvelope(key: key)
        let wrapped = try! appEnvelope.wrap(self.sample)

        let reconstructed = try! P256.KeyAgreement.PrivateKey(rawRepresentation: key.rawRepresentation)
        let extensionEnvelope = TlkEciesEnvelope(key: reconstructed)
        XCTAssertEqual(try! extensionEnvelope.unwrap(wrapped), self.sample)
    }

    func testSymmetricSharedKeyUnwrapsAcrossInstances() {
        let keyData = SymmetricKey(size: .bits256).withUnsafeBytes { Data($0) }
        let wrapped = try! TlkSymmetricEnvelope(key: SymmetricKey(data: keyData)).wrap(self.sample)
        let reader = TlkSymmetricEnvelope(key: SymmetricKey(data: keyData))
        XCTAssertEqual(try! reader.unwrap(wrapped), self.sample)
    }

    // MARK: negative cases

    func testDifferentKeyCannotUnwrap() {
        let wrapped = try! TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey()).wrap(self.sample)
        let otherEnvelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        XCTAssertThrowsError(try otherEnvelope.unwrap(wrapped))
    }

    func testTamperedCiphertextFailsAuthentication() {
        let envelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        var wrapped = try! envelope.wrap(self.sample)
        // Flip a bit in the last byte (inside the GCM tag): AES-GCM must reject it.
        let lastIndex = wrapped.count - 1
        wrapped[lastIndex] ^= 0x01
        XCTAssertThrowsError(try envelope.unwrap(wrapped))
    }

    func testShortBlobIsRejected() {
        let envelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        XCTAssertThrowsError(try envelope.unwrap(Data(count: 10)))
    }

    // MARK: provider seam

    func testProviderExposesDatabaseKeyAndSalt() {
        let root = (NSTemporaryDirectory() as NSString).appendingPathComponent("SEProvider-\(UUID().uuidString)")
        try! FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
        let envelope: TlkKeyEnvelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        let material = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(envelope))
        // The provider contract C relies on: 32-byte key + 16-byte salt out of the same material.
        XCTAssertEqual(material.subdata(in: 0 ..< 32).count, 32)
        XCTAssertEqual(material.subdata(in: 32 ..< 48).count, 16)
    }

    // MARK: concurrency — the P0 regression (divergent wrapping keys)

    private func fixedSource(_ envelope: TlkKeyEnvelope) -> TlkDeviceKeyEnvelopeSource {
        return TlkDeviceKeyEnvelopeSource(makeEnvelope: { envelope }, wrappingKeyExists: { true })
    }

    private func makeRoot() -> String {
        let root = (NSTemporaryDirectory() as NSString).appendingPathComponent("SEConc-\(UUID().uuidString)")
        try! FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
        return root
    }

    /// A shared in-memory stand-in for the keychain item, with the production WRITE-ONCE semantics: the first
    /// `add` wins, later ones see a duplicate and must re-read. Shared between two sources it models two processes
    /// sharing one keychain access group.
    private final class FakeSharedKeychain: @unchecked Sendable {
        private let lock = NSLock()
        private var stored: Data?
        func addIfAbsent(_ data: Data) -> Bool {
            self.lock.lock(); defer { self.lock.unlock() }
            if self.stored != nil { return false }
            self.stored = data
            return true
        }
        func load() -> Data? {
            self.lock.lock(); defer { self.lock.unlock() }
            return self.stored
        }
        var exists: Bool {
            self.lock.lock(); defer { self.lock.unlock() }
            return self.stored != nil
        }
    }

    /// A source whose wrapping key is created write-once in a shared fake keychain, mirroring the production
    /// Secure-Enclave path (which the host cannot exercise). Concurrent callers converge on ONE key.
    private func sharedKeychainSource(_ keychain: FakeSharedKeychain) -> TlkDeviceKeyEnvelopeSource {
        return TlkDeviceKeyEnvelopeSource(
            makeEnvelope: {
                if let data = keychain.load(), let key = try? P256.KeyAgreement.PrivateKey(rawRepresentation: data) {
                    return TlkEciesEnvelope(key: key)
                }
                let candidate = P256.KeyAgreement.PrivateKey()
                if keychain.addIfAbsent(candidate.rawRepresentation) {
                    return TlkEciesEnvelope(key: candidate)
                }
                let data = keychain.load()!
                return TlkEciesEnvelope(key: try! P256.KeyAgreement.PrivateKey(rawRepresentation: data))
            },
            wrappingKeyExists: { keychain.exists }
        )
    }

    func testConcurrentSourcesConvergeOnOneWrappingKey() {
        // 8 threads over two "processes" (two sources, one shared keychain) all acquire the wrapping key at once.
        let keychain = FakeSharedKeychain()
        let sourceA = sharedKeychainSource(keychain)
        let sourceB = sharedKeychainSource(keychain)
        let reference = Data((0 ..< 48).map { UInt8($0) })

        let lock = NSLock()
        var blobs: [Data] = []
        let group = DispatchGroup()
        for i in 0 ..< 8 {
            group.enter()
            DispatchQueue.global().async {
                let env = (i % 2 == 0 ? sourceA : sourceB).makeEnvelope()
                let wrapped = try! env.wrap(reference)
                lock.lock(); blobs.append(wrapped); lock.unlock()
                group.leave()
            }
        }
        group.wait()

        // One key for all: every blob unwraps under a freshly loaded key, and any source's key opens any blob.
        let keyData = keychain.load()
        XCTAssertNotNil(keyData)
        let reader = TlkEciesEnvelope(key: try! P256.KeyAgreement.PrivateKey(rawRepresentation: keyData!))
        for blob in blobs {
            XCTAssertEqual(try? reader.unwrap(blob), reference, "every wrap must open under the one converged key")
        }
    }

    func testConcurrentBuildConfigDeviceKeyDataIsStable() {
        // 8 threads opening one fresh install at once must all get the same DB key, and `.tempkey` must unwrap.
        let root = makeRoot()
        let keychain = FakeSharedKeychain()
        let source = sharedKeychainSource(keychain)

        let lock = NSLock()
        var keys: Set<Data> = []
        let group = DispatchGroup()
        for _ in 0 ..< 8 {
            group.enter()
            DispatchQueue.global().async {
                let key = buildConfigDeviceKeyData(rootPath: root, source: source)
                lock.lock(); keys.insert(key); lock.unlock()
                group.leave()
            }
        }
        group.wait()

        XCTAssertEqual(keys.count, 1, "all concurrent opens must return the same DB key")
        let onDisk = try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        XCTAssertTrue(onDisk.starts(with: tlkWrappedKeyMagic))
        let env = source.makeEnvelope()
        let wrapped = Data(onDisk.subdata(in: tlkWrappedKeyMagic.count ..< onDisk.count))
        XCTAssertEqual((try? env.unwrap(wrapped))?.count, 48)
    }

    func testTransientUnwrapMissRetriesAndDoesNotRegenerate() {
        // `.tempkey` is wrapped with the real key, but the first makeEnvelope calls hand back a WRONG key (a
        // transient keychain miss / pre-unlock state). The retry must find the real key and never regenerate.
        let root = makeRoot()
        let realKey = P256.KeyAgreement.PrivateKey()
        let realEnvelope = TlkEciesEnvelope(key: realKey)
        // Seed a wrapped `.tempkey` with the real key.
        let material = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(realEnvelope))
        let diskBefore = try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))

        var calls = 0
        let flakySource = TlkDeviceKeyEnvelopeSource(
            makeEnvelope: {
                calls += 1
                // First two acquisitions return a wrong key; afterwards the real one (as if the keychain settled).
                if calls <= 2 {
                    return TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
                }
                return realEnvelope
            },
            wrappingKeyExists: { true }
        )
        let recovered = buildConfigDeviceKeyData(rootPath: root, source: flakySource)
        XCTAssertEqual(recovered, material, "retry must recover the original DB key, not regenerate")
        let diskAfter = try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        XCTAssertEqual(diskAfter, diskBefore, "a transient miss must not rewrite .tempkey")
    }

    func testUnwrapFailsAndKeyExistsDoesNotClobber() {
        // `.tempkey` present, key never unwraps, but an item "exists": must NOT regenerate / rewrite the file.
        let root = makeRoot()
        let seedEnvelope = TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey())
        _ = buildConfigDeviceKeyData(rootPath: root, source: fixedSource(seedEnvelope))
        let diskBefore = try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))

        let wrongButExists = TlkDeviceKeyEnvelopeSource(
            makeEnvelope: { TlkEciesEnvelope(key: P256.KeyAgreement.PrivateKey()) },
            wrappingKeyExists: { true }
        )
        let result = buildConfigDeviceKeyData(rootPath: root, source: wrongButExists)
        XCTAssertEqual(result, Data(count: 48), "unrecoverable-but-present returns a non-persisted placeholder")
        let diskAfter = try! Data(contentsOf: URL(fileURLWithPath: (root as NSString).appendingPathComponent(".tempkey")))
        XCTAssertEqual(diskAfter, diskBefore, ".tempkey must be left intact when the key exists but cannot unwrap")
    }
}
