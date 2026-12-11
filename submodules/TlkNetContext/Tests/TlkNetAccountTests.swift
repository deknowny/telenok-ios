import Foundation
import XCTest
@testable import TlkNetContext

private final class StubSerialization: TlkNetSerialization {
    var currentLayer: Int32 {
        return 233
    }

    func parseMessage(_ data: Data) -> Any? {
        return data
    }

    func requestNoop() -> Data {
        return Data([1])
    }

    func exportAuthorization(datacenterId: Int32) -> (payload: Data, parse: (Data) -> TlkExportedAuthorization?) {
        return (Data([2]), { data in TlkExportedAuthorization(id: 7, bytes: data) })
    }

    func importAuthorization(id: Int64, bytes: Data) -> Data {
        return bytes
    }

    func requestConfig() -> (payload: Data, parse: (Data) -> [Int: [TlkDatacenterAddress]]?) {
        return (Data([3]), { _ in nil })
    }
}

private final class Box: @unchecked Sendable {
    var values: [String] = []
}

/// TlkNetAccount: the object the engine gets in place of MtProtoKit's MTContext (OD-342, plan 1.1 step 3).
final class TlkNetAccountTests: XCTestCase {
    private func makeAccount(store: TlkNetStore? = TlkNetMemoryStore()) -> TlkNetAccount {
        let state = TlkNetState(store: store, isTestingEnvironment: false, useTempAuthKeys: true)
        return TlkNetAccount(state: state, serialization: StubSerialization())
    }

    func testVerificationWithoutAVerifierAnswersNilAtOnce() {
        let account = self.makeAccount()
        let box = Box()
        let _ = account.verify(.apns(nonce: "n"), completion: { value in
            box.values.append(value ?? "nil")
        })
        XCTAssertEqual(box.values, ["nil"])
    }

    func testVerificationGoesToTheVerifierAndCancelReachesIt() {
        let account = self.makeAccount()
        let box = Box()
        account.setVerification({ verification, completion in
            switch verification {
            case let .apns(nonce):
                completion("secret-\(nonce)")
            }
            return {
                box.values.append("cancelled")
            }
        })
        let cancelApns = account.verify(.apns(nonce: "n1"), completion: { box.values.append($0 ?? "nil") })
        let _ = account.verify(.apns(nonce: "n2"), completion: { box.values.append($0 ?? "nil") })
        cancelApns()
        XCTAssertEqual(box.values, ["secret-n1", "secret-n2", "cancelled"])
    }

    func testTransportReportsUpdateStatsAndReachTheObserver() {
        let account = self.makeAccount()
        let box = Box()
        account.setTransportObserver(failed: { dc in
            box.values.append("failed \(dc)")
        }, works: { dc in
            box.values.append("works \(dc)")
        })
        let scheme = TlkTransportScheme(address: TlkDatacenterAddress(ip: "1.2.3.4", port: 443), media: false)
        account.transportSchemeFailed(datacenterId: 2, scheme: scheme)
        account.transportSchemeWorks(datacenterId: 2, scheme: scheme)
        XCTAssertEqual(box.values, ["failed 2", "works 2"])
        let stats = account.state.transportSchemeStats(datacenterId: 2, address: scheme.address)
        XCTAssertGreaterThan(stats.lastFailureTimestamp, 0)
        XCTAssertGreaterThan(stats.lastResponseTimestamp, 0)

        account.setTransportObserver(failed: nil, works: nil)
        account.transportSchemeFailed(datacenterId: 2, scheme: scheme)
        XCTAssertEqual(box.values.count, 2, "a cleared observer hears nothing")
    }

    func testPublicKeysRequestReachesTheProvider() {
        let account = self.makeAccount()
        let box = Box()
        account.publicKeysRequired(datacenterId: 203)
        account.setPublicKeysProvider({ dc in
            box.values.append("keys \(dc)")
        })
        account.publicKeysRequired(datacenterId: 203)
        XCTAssertEqual(box.values, ["keys 203"])
    }

    func testAttachmentIsMadeOncePerKey() {
        let account = self.makeAccount()
        let first = account.attachment("registry", make: { NSObject() })
        let second = account.attachment("registry", make: { NSObject() })
        let other = account.attachment("other", make: { NSObject() })
        XCTAssertTrue(first === second)
        XCTAssertFalse(first === other)
    }

    func testDefaultServerKeysArePemAndDifferPerEnvironment() {
        let production = TlkDatacenterDefaultKeys.keys(isTestingEnvironment: false)
        let testing = TlkDatacenterDefaultKeys.keys(isTestingEnvironment: true)
        XCTAssertEqual(production.count, 1)
        XCTAssertEqual(testing.count, 1)
        XCTAssertNotEqual(production, testing)
        for key in production + testing {
            XCTAssertTrue(key.hasPrefix("-----BEGIN RSA PUBLIC KEY-----\n"))
            XCTAssertTrue(key.hasSuffix("\n-----END RSA PUBLIC KEY-----"))
        }
    }

    /// The account backup (share extension, `accountBackupData`) writes and reads the permanent keys through the
    /// same record `TlkNetState` loads.
    func testAuthInfosRecordRoundTripsThroughTheState() {
        let key2 = Data(repeating: 2, count: 256)
        let key4 = Data(repeating: 4, count: 256)
        let record = TlkNetState.authInfosRecord(persistent: [
            2: TlkAuthInfo(authKey: key2, authKeyId: 22),
            4: TlkAuthInfo(authKey: key4, authKeyId: 44)
        ])
        let data = try! XCTUnwrap(record)
        let store = TlkNetMemoryStore()
        store.setData(data, forKey: TlkNetStoreKey.authInfos)
        let state = TlkNetState(store: store, isTestingEnvironment: false, useTempAuthKeys: true)
        XCTAssertEqual(state.authInfo(datacenterId: 2, selector: .persistent)?.authKeyId, 22)
        XCTAssertEqual(state.authInfo(datacenterId: 4, selector: .persistent)?.authKey, key4)
        XCTAssertNil(state.authInfo(datacenterId: 2, selector: .ephemeralMain))

        state.updateAuthInfo(TlkAuthInfo(authKey: Data(repeating: 9, count: 256), authKeyId: 99, validUntilTimestamp: Int32.max, boundTo: 22), datacenterId: 2, selector: .ephemeralMain)
        state.flush()
        let read = TlkNetState.persistentAuthInfos(fromRecord: try! XCTUnwrap(store.data(forKey: TlkNetStoreKey.authInfos)))
        XCTAssertEqual(Set(read.keys), [2, 4], "only permanent keys come out")
        XCTAssertEqual(read[2]?.authKeyId, 22)
        XCTAssertEqual(TlkNetState.persistentAuthInfos(fromRecord: Data("not json".utf8)), [:])
    }
}
