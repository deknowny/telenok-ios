import Foundation
import XCTest
import CommonCrypto
import Security
import TlkNetContext
@testable import TlkNetBackup

/// Builds TL the way Telegram writes `help.configSimple`.
private struct TLWriter {
    var bytes: [UInt8] = []

    mutating func int32(_ value: UInt32) {
        self.bytes.append(contentsOf: [UInt8(value & 0xff), UInt8((value >> 8) & 0xff), UInt8((value >> 16) & 0xff), UInt8((value >> 24) & 0xff)])
    }

    mutating func int32(_ value: Int32) {
        self.int32(UInt32(bitPattern: value))
    }

    mutating func bytes(_ data: [UInt8]) {
        let start = self.bytes.count
        if data.count < 254 {
            self.bytes.append(UInt8(data.count))
        } else {
            self.bytes.append(contentsOf: [254, UInt8(data.count & 0xff), UInt8((data.count >> 8) & 0xff), UInt8((data.count >> 16) & 0xff)])
        }
        self.bytes.append(contentsOf: data)
        while (self.bytes.count - start) % 4 != 0 {
            self.bytes.append(0)
        }
    }

    mutating func string(_ value: String) {
        self.bytes(Array(value.utf8))
    }
}

private func ip(_ a: UInt32, _ b: UInt32, _ c: UInt32, _ d: UInt32) -> Int32 {
    return Int32(bitPattern: (a << 24) | (b << 16) | (c << 8) | d)
}

/// `help.configSimple` (current layout) with two rules: everyone, and only +7 numbers (with a secret).
private func currentLayoutTL(timestamp: Int32, expires: Int32) -> [UInt8] {
    var w = TLWriter()
    w.int32(UInt32(0x5a592a6c))
    w.int32(timestamp)
    w.int32(expires)
    w.int32(Int32(2))
    w.int32(UInt32(0x4679b65f))
    w.string("")
    w.int32(Int32(2))
    w.int32(Int32(1))
    w.int32(UInt32(0xd433ad73))
    w.int32(ip(149, 154, 175, 50))
    w.int32(Int32(443))
    w.int32(UInt32(0x4679b65f))
    w.string("-1,+7")
    w.int32(Int32(4))
    w.int32(Int32(1))
    w.int32(UInt32(0x37982646))
    w.int32(ip(203, 0, 113, 200))
    w.int32(Int32(8443))
    w.bytes([0xdd, 1, 2, 3])
    return w.bytes
}

private final class TestRSAKey {
    let privateKey: SecKey
    let key: TlkBackupConfigKey

    init() throws {
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeySizeInBits as String: 2048,
        ]
        var error: Unmanaged<CFError>?
        guard let privateKey = SecKeyCreateRandomKey(attributes as CFDictionary, &error), let publicKey = SecKeyCopyPublicKey(privateKey), let der = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            throw error!.takeRetainedValue() as Error
        }
        self.privateKey = privateKey
        let pem = "-----BEGIN RSA PUBLIC KEY-----\n" + der.base64EncodedString(options: [.lineLength64Characters, .endLineWithLineFeed]) + "\n-----END RSA PUBLIC KEY-----"
        guard let key = TlkBackupConfigKey(pem: pem) else {
            throw NSError(domain: "TestRSAKey", code: 1)
        }
        self.key = key
    }

    /// The server's side: `[len][tl][pad][sha256 half]` AES-CBC'd under a key whose bytes 16..<32 are the IV,
    /// then the private-key RSA operation over `aesKey ‖ ciphertext`.
    func sign(_ tl: [UInt8]) throws -> Data {
        precondition(tl.count % 4 == 0 && tl.count <= 208)
        var plain = [UInt8](repeating: 0, count: 224)
        let length = UInt32(tl.count)
        plain[0] = UInt8(length & 0xff)
        plain[1] = UInt8((length >> 8) & 0xff)
        plain[2] = UInt8((length >> 16) & 0xff)
        plain[3] = UInt8((length >> 24) & 0xff)
        plain.replaceSubrange(4 ..< 4 + tl.count, with: tl)
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        CC_SHA256(plain, 208, &hash)
        plain.replaceSubrange(208 ..< 224, with: hash[0 ..< 16])
        var aesKey = (0 ..< 32).map { _ in UInt8.random(in: 0 ... 255) }
        // Below the modulus (its top byte is ≥ 0x80) and not zero, so the RSA output keeps all 256 bytes.
        aesKey[0] = 0x01
        let iv = Array(aesKey[16 ..< 32])
        var cipher = [UInt8](repeating: 0, count: 224)
        var moved = 0
        let status = CCCrypt(CCOperation(kCCEncrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(0), aesKey, 32, iv, plain, 224, &cipher, 224, &moved)
        XCTAssertEqual(status, CCCryptorStatus(kCCSuccess))
        let y = Data(aesKey + cipher)
        var error: Unmanaged<CFError>?
        guard let x = SecKeyCreateDecryptedData(self.privateKey, .rsaEncryptionRaw, y as CFData, &error) as Data? else {
            throw error!.takeRetainedValue() as Error
        }
        return x
    }
}

private final class Box<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: T

    init(_ value: T) {
        self.value = value
    }

    func with<R>(_ f: (inout T) -> R) -> R {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return f(&self.value)
    }
}

final class TlkBackupConfigTests: XCTestCase {
    func testTelegramKeyParses() {
        let key = TlkBackupConfigKey.telegram
        XCTAssertEqual(key.modulus.count, 256)
        XCTAssertEqual(key.modulus.first, 0xca)
        XCTAssertEqual(key.exponent, Data([0x01, 0x00, 0x01]))
    }

    func testDecodeSignedCurrentLayout() throws {
        let rsa = try TestRSAKey()
        let blob = try rsa.sign(currentLayoutTL(timestamp: 1_000, expires: 2_000))
        let plain = TlkBackupConfig.decode(blob, phoneNumber: "79001234567", key: rsa.key)
        XCTAssertEqual(plain?.timestamp, 1_000)
        XCTAssertEqual(plain?.expirationDate, 2_000)
        XCTAssertEqual(plain?.addresses, [
            TlkBackupAddress(datacenterId: 2, ip: "149.154.175.50", port: 443),
            TlkBackupAddress(datacenterId: 4, ip: "203.0.113.200", port: 8443, secret: Data([0xdd, 1, 2, 3])),
        ])
        // The second rule is for +7 only.
        let other = TlkBackupConfig.decode(blob, phoneNumber: "4915112345", key: rsa.key)
        XCTAssertEqual(other?.addresses, [TlkBackupAddress(datacenterId: 2, ip: "149.154.175.50", port: 443)])
    }

    func testDecodeRejectsTamperingAndShortBlobs() throws {
        let rsa = try TestRSAKey()
        var blob = try rsa.sign(currentLayoutTL(timestamp: 1_000, expires: 2_000))
        XCTAssertNil(TlkBackupConfig.decode(blob.prefix(255), phoneNumber: "", key: rsa.key))
        XCTAssertNil(TlkBackupConfig.decode(blob, phoneNumber: "", key: .telegram))
        blob[100] ^= 0x01
        XCTAssertNil(TlkBackupConfig.decode(blob, phoneNumber: "", key: rsa.key))
    }

    func testOldLayout() {
        var w = TLWriter()
        w.int32(UInt32(0xd997c3c5))
        w.int32(Int32(10))
        w.int32(Int32(20))
        w.int32(Int32(2))
        w.int32(UInt32(0x1cb5c415))
        w.int32(Int32(1))
        w.int32(ip(149, 154, 167, 51))
        w.int32(Int32(443))
        let config = TlkBackupConfig.parse(Data(w.bytes), phoneNumber: "")
        XCTAssertEqual(config, TlkBackupConfig(timestamp: 10, expirationDate: 20, addresses: [TlkBackupAddress(datacenterId: 2, ip: "149.154.167.51", port: 443)]))
        XCTAssertNil(TlkBackupConfig.parse(Data(w.bytes.prefix(w.bytes.count - 4)), phoneNumber: ""))
        XCTAssertNil(TlkBackupConfig.parse(Data([1, 2, 3, 4]), phoneNumber: ""))
    }

    func testPhoneRulesLastOneDecides() {
        XCTAssertTrue(TlkBackupConfig.phoneRulesInclude("", phoneNumber: "7900"))
        XCTAssertTrue(TlkBackupConfig.phoneRulesInclude("+7", phoneNumber: "7900"))
        XCTAssertFalse(TlkBackupConfig.phoneRulesInclude("+7", phoneNumber: "4900"))
        XCTAssertFalse(TlkBackupConfig.phoneRulesInclude("-7", phoneNumber: "7900"))
        XCTAssertFalse(TlkBackupConfig.phoneRulesInclude("-7", phoneNumber: "4900"))
        XCTAssertTrue(TlkBackupConfig.phoneRulesInclude("-49,+7", phoneNumber: "7900"))
        XCTAssertFalse(TlkBackupConfig.phoneRulesInclude("+7,-79", phoneNumber: "7900"))
        XCTAssertTrue(TlkBackupConfig.phoneRulesInclude("+1,", phoneNumber: "4900"))
    }

    func testValidityWindow() {
        let config = TlkBackupConfig(timestamp: 10_000, expirationDate: 20_000, addresses: [])
        XCTAssertTrue(config.isValid(at: 15_000))
        XCTAssertTrue(config.isValid(at: 10_000 - 1_199))
        XCTAssertFalse(config.isValid(at: 10_000 - 1_200))
        XCTAssertTrue(config.isValid(at: 20_000 + 1_199))
        XCTAssertFalse(config.isValid(at: 20_000 + 1_200))
    }
}

final class TlkBackupDNSTests: XCTestCase {
    func testNames() {
        XCTAssertEqual(TlkBackupDNS.name(isTestingEnvironment: true, accessHostOverride: "x.example"), "tapv3.stel.com")
        XCTAssertEqual(TlkBackupDNS.name(isTestingEnvironment: false, accessHostOverride: nil), "apv3.stel.com")
        XCTAssertEqual(TlkBackupDNS.name(isTestingEnvironment: false, accessHostOverride: "x.example"), "x.example")
        let url = TlkBackupDNS.resolveURL(name: "apv3.stel.com", padding: "abc")
        XCTAssertEqual(url?.absoluteString, "https://dns.google.com/resolve?name=apv3.stel.com&type=16&random_padding=abc")
        for _ in 0 ..< 50 {
            let padding = TlkBackupDNS.randomPadding()
            XCTAssertTrue((13 ..< 128).contains(padding.count))
            XCTAssertTrue(padding.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) })
        }
    }

    func testBlobFromAnswerLongestFirst() throws {
        let blob = Data((0 ..< 256).map { UInt8($0) })
        let base64 = blob.base64EncodedString()
        let head = String(base64.prefix(200))
        let tail = String(base64.dropFirst(200))
        let json: [String: Any] = ["Status": 0, "Answer": [["name": "apv3.stel.com.", "type": 16, "data": tail], ["name": "apv3.stel.com.", "type": 16, "data": head]]]
        let data = try JSONSerialization.data(withJSONObject: json)
        XCTAssertEqual(TlkBackupDNS.configBlob(fromResponse: data), blob)
        XCTAssertNil(TlkBackupDNS.configBlob(fromResponse: Data("{\"Status\":3}".utf8)))
        XCTAssertNil(TlkBackupDNS.configBlob(fromResponse: Data("not json".utf8)))
    }

    func testShortBlobIsZeroFilled() throws {
        let json: [String: Any] = ["Answer": [["data": Data([1, 2, 3]).base64EncodedString()]]]
        let blob = TlkBackupDNS.configBlob(fromResponse: try JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(blob?.count, 256)
        XCTAssertEqual(blob?.prefix(4), Data([1, 2, 3, 0]))
    }

    func testDateHeader() {
        let date = TlkBackupDNS.serverDate(fromHeader: "Wed, 02 Dec 2026 10:00:00 GMT")
        XCTAssertEqual(date?.timeIntervalSince1970, 1_796_205_600)
    }
}

final class TlkBackupAddressDiscoveryTests: XCTestCase {
    private let now: Double = 1_000_000

    private func makeState() -> TlkNetState {
        let now = self.now
        return TlkNetState(store: nil, isTestingEnvironment: false, useTempAuthKeys: true, now: { now })
    }

    private func config(_ addresses: [TlkBackupAddress]) -> TlkBackupConfig {
        return TlkBackupConfig(timestamp: Int32(self.now) - 100, expirationDate: Int32(self.now) + 3_600, addresses: addresses)
    }

    private final class Harness: @unchecked Sendable {
        let scheduled = Box<[(Double, @Sendable () -> Void)]>([])
        let sourceCompletions = Box<[@Sendable (TlkBackupConfig?) -> Void]>([])
        let cancelledSources = Box(0)
        let fetches = Box<[(TlkBackupAddress, @Sendable ([Int: [TlkDatacenterAddress]]?) -> Void)]>([])
        let cancelledFetches = Box(0)

        var schedule: TlkBackupAddressDiscovery.Schedule {
            return { delay, block in
                self.scheduled.with { $0.append((delay, block)) }
            }
        }

        var source: TlkBackupAddressDiscovery.ConfigSource {
            return { completion in
                self.sourceCompletions.with { $0.append(completion) }
                return {
                    self.cancelledSources.with { $0 += 1 }
                }
            }
        }

        var fetch: TlkBackupAddressDiscovery.ConfigFetch {
            return { address, completion in
                self.fetches.with { $0.append((address, completion)) }
                return {
                    self.cancelledFetches.with { $0 += 1 }
                }
            }
        }

        func runScheduled(at index: Int) {
            let block = self.scheduled.with { $0[index].1 }
            block()
        }
    }

    private func settle(_ state: TlkNetState) {
        state.performSync {}
    }

    func testFailureSchedulesOneRunWithTheDelay() {
        let state = self.makeState()
        let h = Harness()
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [h.source], fetchConfig: h.fetch, schedule: h.schedule)
        state.updateApiEnvironment { env in
            var env = env
            env.networkSettings = TlkNetworkSettings(reducedBackupDiscoveryTimeout: false)
            return env
        }
        discovery.transportFailed()
        discovery.transportFailed()
        self.settle(state)
        XCTAssertEqual(h.scheduled.with { $0.map(\.0) }, [TlkBackupAddressDiscovery.failureDelay])
        XCTAssertTrue(discovery.isActive)
        XCTAssertEqual(h.sourceCompletions.with { $0.count }, 0)
        h.runScheduled(at: 0)
        self.settle(state)
        XCTAssertEqual(h.sourceCompletions.with { $0.count }, 1)
    }

    func testBlockedModeAndNoSettingsUseTheShortDelay() {
        let state = self.makeState()
        let h = Harness()
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [h.source], fetchConfig: h.fetch, schedule: h.schedule)
        discovery.transportFailed()
        self.settle(state)
        XCTAssertEqual(h.scheduled.with { $0.map(\.0) }, [TlkBackupAddressDiscovery.reducedFailureDelay])
    }

    func testWorkingTransportEndsTheScheduledRun() {
        let state = self.makeState()
        let h = Harness()
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [h.source], fetchConfig: h.fetch, schedule: h.schedule)
        discovery.transportFailed()
        discovery.transportWorks()
        self.settle(state)
        XCTAssertFalse(discovery.isActive)
        h.runScheduled(at: 0)
        self.settle(state)
        XCTAssertEqual(h.sourceCompletions.with { $0.count }, 0)
    }

    func testFirstValidConfigWinsThenAddressesAreStaggeredAndFirstAnswerApplies() {
        let state = self.makeState()
        state.setSeedAddressSet(TlkDatacenterAddressSet(addressList: [TlkDatacenterAddress(ip: "149.154.167.50", port: 443)]), datacenterId: 2)
        let h = Harness()
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [h.source, h.source], fetchConfig: h.fetch, schedule: h.schedule)
        discovery.beginExplicit()
        self.settle(state)
        XCTAssertEqual(h.sourceCompletions.with { $0.count }, 2)

        // An expired config does not count; the other source's valid one does and ends the first source.
        let expired = TlkBackupConfig(timestamp: 1, expirationDate: 2, addresses: [TlkBackupAddress(datacenterId: 2, ip: "10.0.0.1", port: 443)])
        h.sourceCompletions.with { $0[0] }(expired)
        self.settle(state)
        XCTAssertEqual(h.fetches.with { $0.count }, 0)
        let a = TlkBackupAddress(datacenterId: 2, ip: "10.0.0.1", port: 443)
        let b = TlkBackupAddress(datacenterId: 2, ip: "10.0.0.2", port: 443)
        h.sourceCompletions.with { $0[1] }(self.config([a, b]))
        self.settle(state)
        XCTAssertEqual(h.cancelledSources.with { $0 }, 2)
        XCTAssertEqual(h.fetches.with { $0.map(\.0) }, [a])
        XCTAssertEqual(h.scheduled.with { $0.map(\.0) }, [TlkBackupAddressDiscovery.addressStagger])
        h.runScheduled(at: 0)
        self.settle(state)
        XCTAssertEqual(h.fetches.with { $0.map(\.0) }, [a, b])

        // The first attempt fails, the second answers: its dc_options replace the seed list.
        h.fetches.with { $0[0].1 }(nil)
        self.settle(state)
        XCTAssertTrue(discovery.isActive)
        let learned = [TlkDatacenterAddress(ip: "149.154.167.51", port: 443), TlkDatacenterAddress(ip: "149.154.167.151", port: 443, preferForMedia: true)]
        h.fetches.with { $0[1].1 }([2: learned])
        self.settle(state)
        XCTAssertFalse(discovery.isActive)
        XCTAssertEqual(state.addressSet(datacenterId: 2), TlkDatacenterAddressSet(addressList: learned))
        XCTAssertEqual(h.cancelledFetches.with { $0 }, 2)

        // A late answer of the ended run changes nothing.
        h.fetches.with { $0[0].1 }([2: [TlkDatacenterAddress(ip: "6.6.6.6", port: 443)]])
        self.settle(state)
        XCTAssertEqual(state.addressSet(datacenterId: 2), TlkDatacenterAddressSet(addressList: learned))
    }

    func testRunWithoutConfigEnds() {
        let state = self.makeState()
        let h = Harness()
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [h.source, h.source], fetchConfig: h.fetch, schedule: h.schedule)
        discovery.beginExplicit()
        self.settle(state)
        h.sourceCompletions.with { $0[0] }(nil)
        self.settle(state)
        XCTAssertTrue(discovery.isActive)
        h.sourceCompletions.with { $0[1] }(nil)
        self.settle(state)
        XCTAssertFalse(discovery.isActive)
        discovery.transportFailed()
        self.settle(state)
        XCTAssertTrue(discovery.isActive)
    }

    func testInlineAnswerEndsTheRunBeforeOtherSourcesStart() {
        let state = self.makeState()
        let h = Harness()
        let a = TlkBackupAddress(datacenterId: 2, ip: "10.0.0.1", port: 443)
        let config = self.config([a])
        let inline: TlkBackupAddressDiscovery.ConfigSource = { completion in
            completion(config)
            return {}
        }
        let discovery = TlkBackupAddressDiscovery(state: state, sources: [inline, h.source], fetchConfig: h.fetch, schedule: h.schedule)
        discovery.beginExplicit()
        self.settle(state)
        XCTAssertEqual(h.sourceCompletions.with { $0.count }, 0)
        XCTAssertEqual(h.fetches.with { $0.map(\.0) }, [a])
        XCTAssertTrue(discovery.isActive)
    }

    func testApplyStoresOnlyChangedLists() {
        let state = self.makeState()
        let list = [TlkDatacenterAddress(ip: "149.154.175.50", port: 443)]
        state.setSeedAddressSet(TlkDatacenterAddressSet(addressList: list), datacenterId: 1)
        let updated = TlkBackupAddressDiscovery.apply([1: list, 2: [TlkDatacenterAddress(ip: "149.154.167.50", port: 443)]], to: state)
        XCTAssertEqual(updated, [2])
    }
}
