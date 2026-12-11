import Foundation
import XCTest
@testable import TlkNetContext

private final class Clock: @unchecked Sendable {
    var value: Double

    init(_ value: Double) {
        self.value = value
    }
}

private final class RecordingListener: TlkNetStateListener {
    var events: [String] = []

    func netStateAddressSetUpdated(datacenterId: Int, addressSet: TlkDatacenterAddressSet) {
        self.events.append("addresses \(datacenterId) \(addressSet.addressList.count)")
    }

    func netStateAddressSetRequired(datacenterId: Int) {
        self.events.append("required \(datacenterId)")
    }

    func netStateTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool) {
        self.events.append("schemes \(datacenterId) \(shouldReset)")
    }

    func netStateAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector) {
        self.events.append("key \(datacenterId) \(selector.rawValue) \(authInfo.map { String($0.authKeyId) } ?? "nil")")
    }

    func netStateAuthTokenUpdated(datacenterId: Int, authToken: Int64?) {
        self.events.append("token \(datacenterId) \(authToken.map { String($0) } ?? "nil")")
    }

    func netStatePasswordRequiredUpdated(datacenterId: Int) {
        self.events.append("password \(datacenterId)")
    }
}

final class TlkNetContextTests: XCTestCase {
    private func address(_ ip: String, media: Bool = false, secret: Data? = nil) -> TlkDatacenterAddress {
        return TlkDatacenterAddress(ip: ip, port: 443, preferForMedia: media, secret: secret)
    }

    private func makeState(store: TlkNetStore?, clock: Clock) -> TlkNetState {
        return TlkNetState(store: store, isTestingEnvironment: false, useTempAuthKeys: true, now: { clock.value })
    }

    // MARK: - Models

    func testIpv6() {
        XCTAssertTrue(self.address("2001:b28:f23d:f001::a").isIpv6)
        XCTAssertFalse(self.address("149.154.167.51").isIpv6)
        XCTAssertFalse(self.address("not an ip").isIpv6)
    }

    func testAddressEqualityTakesEveryField() {
        XCTAssertEqual(self.address("1.1.1.1"), self.address("1.1.1.1"))
        XCTAssertNotEqual(self.address("1.1.1.1"), self.address("1.1.1.1", media: true))
        XCTAssertNotEqual(self.address("1.1.1.1"), self.address("1.1.1.1", secret: Data([1])))
        XCTAssertNotEqual(self.address("1.1.1.1", secret: Data([1])), self.address("1.1.1.1", secret: Data([2])))
    }

    func testSaltWithTheLongestRemainingRangeWins() {
        let info = TlkAuthInfo(authKey: Data(count: 256), authKeyId: 1, saltSet: [
            TlkSaltInfo(salt: 10, firstValidMessageId: 0, lastValidMessageId: 200),
            TlkSaltInfo(salt: 20, firstValidMessageId: 0, lastValidMessageId: 500),
            TlkSaltInfo(salt: 30, firstValidMessageId: 0, lastValidMessageId: 300),
            TlkSaltInfo(salt: 40, firstValidMessageId: 150, lastValidMessageId: 900),
        ])
        XCTAssertEqual(info.salt(forMessageId: 100), 20, "40 is not valid yet at 100")
        XCTAssertEqual(info.salt(forMessageId: 160), 40)
        XCTAssertEqual(info.salt(forMessageId: 1000), 0, "nothing covers it")
    }

    func testMergingSaltsDropsExpiredAndKeepsKnown() {
        let timestamp = 1000.0
        let reference = Int64(timestamp * 4294967296.0)
        let info = TlkAuthInfo(authKey: Data(count: 256), authKeyId: 1, saltSet: [
            TlkSaltInfo(salt: 1, firstValidMessageId: 0, lastValidMessageId: reference - 1),
            TlkSaltInfo(salt: 2, firstValidMessageId: 5, lastValidMessageId: reference + 10),
        ])
        let merged = info.merging(saltSet: [
            TlkSaltInfo(salt: 99, firstValidMessageId: 5, lastValidMessageId: reference + 20),
            TlkSaltInfo(salt: 3, firstValidMessageId: 6, lastValidMessageId: reference + 30),
            TlkSaltInfo(salt: 4, firstValidMessageId: 7, lastValidMessageId: reference - 5),
        ], timestamp: timestamp)
        XCTAssertEqual(merged.saltSet.map(\.salt), [2, 3])
        XCTAssertEqual(merged.authKeyId, 1)
    }

    // MARK: - Store round trip

    func testStateSurvivesARestartAndExpiredTemporaryKeysGo() {
        let store = TlkNetMemoryStore()
        let clock = Clock(1_000_000)
        let state = self.makeState(store: store, clock: clock)
        state.setGlobalTimeDifference(-3.5)
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.1.1.1"), self.address("1.1.1.2", media: true)]), datacenterId: 2, forceUpdateSchemes: false)
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(repeating: 7, count: 256), authKeyId: 11, apiInitializationHash: "h"), datacenterId: 2, selector: .persistent)
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(repeating: 8, count: 256), authKeyId: 12, validUntilTimestamp: 1_000_100, boundTo: 11), datacenterId: 2, selector: .ephemeralMain)
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(repeating: 9, count: 256), authKeyId: 13, validUntilTimestamp: 2_000_000, boundTo: 11), datacenterId: 2, selector: .ephemeralMedia)
        state.updateAuthToken(77, datacenterId: 4)
        state.updatePublicKeys([TlkDatacenterPublicKey(key: "-----BEGIN RSA", fingerprint: -5)], datacenterId: 203)
        state.updateTransportScheme(TlkTransportScheme(address: self.address("1.1.1.1"), media: false), datacenterId: 2, media: false, isProxy: true)
        state.reportTransportSchemeFailure(datacenterId: 2, scheme: TlkTransportScheme(address: self.address("1.1.1.2", media: true), media: true))
        state.flush()

        clock.value = 1_000_200
        let restored = self.makeState(store: store, clock: clock)
        XCTAssertEqual(restored.globalTimeDifference(), -3.5)
        XCTAssertEqual(restored.globalTime(), 1_000_200 - 3.5)
        XCTAssertEqual(restored.addressSet(datacenterId: 2)?.addressList.count, 2)
        XCTAssertEqual(restored.authInfo(datacenterId: 2, selector: .persistent)?.authKeyId, 11)
        XCTAssertEqual(restored.authInfo(datacenterId: 2, selector: .persistent)?.apiInitializationHash, "h")
        XCTAssertNil(restored.authInfo(datacenterId: 2, selector: .ephemeralMain), "expired at 1_000_100")
        XCTAssertEqual(restored.authInfo(datacenterId: 2, selector: .ephemeralMedia)?.boundTo, 11)
        XCTAssertEqual(restored.authToken(datacenterId: 4), 77)
        XCTAssertEqual(restored.publicKeys(datacenterId: 203).first?.fingerprint, -5)
        XCTAssertEqual(restored.transportSchemeStats(datacenterId: 2, address: self.address("1.1.1.2", media: true)).lastFailureTimestamp, 1_000_000)
        XCTAssertEqual(restored.transportSchemeStats(datacenterId: 2, address: self.address("1.1.1.1")).lastResponseTimestamp, 1_000_000)
        XCTAssertFalse(store.keys.contains(where: { !$0.hasPrefix("tlknet:") }))
    }

    func testNoStoreKeepsNothing() {
        let clock = Clock(10)
        let state = self.makeState(store: nil, clock: clock)
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(count: 256), authKeyId: 1), datacenterId: 1, selector: .persistent)
        XCTAssertEqual(state.authInfo(datacenterId: 1, selector: .persistent)?.authKeyId, 1)
        XCTAssertNil(self.makeState(store: nil, clock: clock).authInfo(datacenterId: 1, selector: .persistent))
    }

    // MARK: - Addresses and schemes

    func testSeedIsUsedUntilSomethingIsLearned() {
        let state = self.makeState(store: TlkNetMemoryStore(), clock: Clock(0))
        state.setSeedAddressSet(TlkDatacenterAddressSet(addressList: [self.address("9.9.9.9")]), datacenterId: 1)
        XCTAssertEqual(state.addressSet(datacenterId: 1)?.firstAddress?.ip, "9.9.9.9")
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: []), datacenterId: 1, forceUpdateSchemes: false)
        XCTAssertEqual(state.addressSet(datacenterId: 1)?.firstAddress?.ip, "9.9.9.9", "an empty learned list falls back to the seed")
        state.addAddress(self.address("8.8.8.8"), datacenterId: 1)
        XCTAssertEqual(state.addressSet(datacenterId: 1)?.addressList.map(\.ip), ["8.8.8.8", "9.9.9.9"])
        state.addAddress(self.address("9.9.9.9"), datacenterId: 1)
        XCTAssertEqual(state.addressSet(datacenterId: 1)?.addressList.map(\.ip), ["8.8.8.8", "9.9.9.9"], "already there")
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.1.1.1")]), datacenterId: 3, forceUpdateSchemes: false)
        XCTAssertEqual(state.knownDatacenterIds(), [1, 3])
    }

    func testSchemesFilterMediaAddresses() {
        let state = self.makeState(store: nil, clock: Clock(0))
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.1"), self.address("1.0.0.2", media: true)]), datacenterId: 2, forceUpdateSchemes: false)
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: false, enforceMedia: false, isProxy: false).map(\.address.ip), ["1.0.0.1"])
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: true, enforceMedia: false, isProxy: false).map(\.address.ip), ["1.0.0.2"])
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: true, enforceMedia: true, isProxy: false).map(\.address.ip), ["1.0.0.2"])

        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.1")]), datacenterId: 4, forceUpdateSchemes: false)
        XCTAssertEqual(state.transportSchemes(datacenterId: 4, media: true, enforceMedia: false, isProxy: false).map(\.address.ip), ["1.0.0.1"], "no media address: the main one carries media")
        XCTAssertEqual(state.transportSchemes(datacenterId: 4, media: true, enforceMedia: true, isProxy: false).count, 0)
    }

    func testMissingAddressesAskListeners() {
        let state = self.makeState(store: nil, clock: Clock(0))
        let listener = RecordingListener()
        state.addListener(listener)
        XCTAssertEqual(state.transportSchemes(datacenterId: 5, media: false, enforceMedia: false, isProxy: false).count, 0)
        XCTAssertEqual(listener.events, ["required 5"])
    }

    func testChoosingPrefersTheLongestAgoFailure() {
        let clock = Clock(100_000)
        let state = self.makeState(store: nil, clock: clock)
        let a = TlkTransportScheme(address: self.address("1.0.0.1"), media: false)
        let b = TlkTransportScheme(address: self.address("1.0.0.2"), media: false)
        let c = TlkTransportScheme(address: self.address("1.0.0.3"), media: false)
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [a, b, c]), c, "none failed: the last one")
        state.reportTransportSchemeFailure(datacenterId: 2, scheme: c)
        clock.value += 10
        state.reportTransportSchemeFailure(datacenterId: 2, scheme: b)
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [a, b, c]), a)
        state.reportTransportSchemeFailure(datacenterId: 2, scheme: a)
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [a, b, c]), c, "c failed first")
        XCTAssertNil(state.chooseTransportScheme(datacenterId: 2, schemes: []))
    }

    func testIpv6OnlyAfterItAnsweredWithinTheHour() {
        let clock = Clock(100_000)
        let state = self.makeState(store: nil, clock: clock)
        let v4 = TlkTransportScheme(address: self.address("1.0.0.1"), media: false)
        let v6 = TlkTransportScheme(address: self.address("2001:b28:f23d:f001::a"), media: false)
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [v4, v6]), v4)
        state.reportTransportSchemeSuccess(datacenterId: 2, scheme: v6)
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [v4, v6]), v6)
        clock.value += 2 * 60 * 60
        XCTAssertEqual(state.chooseTransportScheme(datacenterId: 2, schemes: [v4, v6]), v4, "the answer is older than an hour")
    }

    func testManualSchemeJoinsOnlyWhileItsAddressIsListed() {
        let state = self.makeState(store: nil, clock: Clock(0))
        let manual = TlkTransportScheme(address: self.address("1.0.0.1"), media: true)
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.1")]), datacenterId: 2, forceUpdateSchemes: false)
        state.updateTransportScheme(manual, datacenterId: 2, media: false, isProxy: false)
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: false, enforceMedia: false, isProxy: false).count, 2)
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: false, enforceMedia: false, isProxy: true).count, 1, "pinned for direct only")
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.9")]), datacenterId: 2, forceUpdateSchemes: false)
        XCTAssertEqual(state.transportSchemes(datacenterId: 2, media: false, enforceMedia: false, isProxy: false).map(\.address.ip), ["1.0.0.9"])
    }

    // MARK: - Keys, tokens, listeners

    func testListenersHearChangesInOrder() {
        let state = self.makeState(store: nil, clock: Clock(0))
        let listener = RecordingListener()
        state.addListener(listener)
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.1")]), datacenterId: 2, forceUpdateSchemes: false)
        state.updateAddressSet(TlkDatacenterAddressSet(addressList: [self.address("1.0.0.2")]), datacenterId: 2, forceUpdateSchemes: false)
        state.updateAuthInfo(nil, datacenterId: 2, selector: .persistent)
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(count: 256), authKeyId: 5), datacenterId: 2, selector: .persistent)
        state.updateAuthInfo(nil, datacenterId: 2, selector: .persistent)
        state.updateAuthToken(9, datacenterId: 3)
        state.updatePasswordInputRequired(true, datacenterId: 2)
        state.updatePasswordInputRequired(true, datacenterId: 2)
        XCTAssertTrue(state.isPasswordInputRequired(datacenterId: 2))
        XCTAssertEqual(listener.events, [
            "addresses 2 1", "schemes 2 true",
            "addresses 2 1", "schemes 2 false",
            "key 2 0 5", "key 2 0 nil",
            "token 3 9",
            "password 2",
        ])
        state.removeListener(listener)
        state.updateAuthToken(nil, datacenterId: 3)
        XCTAssertEqual(listener.events.count, 8)
    }

    func testModifyChangesOnlyTheSameKey() {
        let state = self.makeState(store: TlkNetMemoryStore(), clock: Clock(0))
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(count: 256), authKeyId: 5, validUntilTimestamp: 100), datacenterId: 2, selector: .ephemeralMain)
        XCTAssertNil(state.modifyAuthInfo(datacenterId: 2, selector: .ephemeralMain, authKeyId: 6, { $0 }))
        let updated = state.modifyAuthInfo(datacenterId: 2, selector: .ephemeralMain, authKeyId: 5, { info in
            var info = info
            info.boundTo = 42
            return info
        })
        XCTAssertEqual(updated?.boundTo, 42)
        XCTAssertEqual(state.authInfo(datacenterId: 2, selector: .ephemeralMain)?.boundTo, 42)
        state.removeAllAuthInfos()
        XCTAssertNil(state.authInfo(datacenterId: 2, selector: .ephemeralMain))
    }

    func testDatacenterZeroIsIgnored() {
        let state = self.makeState(store: nil, clock: Clock(0))
        state.updateAuthInfo(TlkAuthInfo(authKey: Data(count: 256), authKeyId: 5), datacenterId: 0, selector: .persistent)
        state.addAddress(self.address("1.1.1.1"), datacenterId: 0)
        XCTAssertNil(state.authInfo(datacenterId: 0, selector: .persistent))
        XCTAssertEqual(state.knownDatacenterIds(), [])
    }

    func testReadsFromInsideTheQueueDoNotDeadlock() {
        let state = self.makeState(store: nil, clock: Clock(0))
        let done = expectation(description: "inline")
        state.perform {
            state.updateAuthToken(1, datacenterId: 2)
            XCTAssertEqual(state.authToken(datacenterId: 2), 1, "changes made on the queue apply at once")
            done.fulfill()
        }
        wait(for: [done], timeout: 5.0)
    }
}
