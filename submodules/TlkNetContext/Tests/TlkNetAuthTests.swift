import Foundation
import XCTest
@testable import TlkNetContext

private final class ManualSchedule: @unchecked Sendable {
    var pending: [(delay: Double, block: @Sendable () -> Void)] = []

    func fire(_ state: TlkNetState) {
        let pending = state.performSync { () -> [(delay: Double, block: @Sendable () -> Void)] in
            let pending = self.pending
            self.pending.removeAll()
            return pending
        }
        for item in pending {
            item.block()
        }
        state.performSync {}
    }
}

private final class FakeAction: TlkAuthAction {
    var cancelled = false

    func cancel() {
        self.cancelled = true
    }
}

private final class FakeFactory: TlkAuthActionFactory, @unchecked Sendable {
    var keyStarts: [(datacenterId: Int, selector: TlkAuthKeySelector, completion: @Sendable (TlkAuthActionResult) -> Void, action: FakeAction)] = []
    var transferStarts: [(master: Int, datacenterId: Int, token: Int64, completion: @Sendable (Bool) -> Void)] = []
    var logoutStarts: [(datacenterId: Int, authKeyId: Int64, completion: @Sendable (Bool) -> Void)] = []

    func startKeyAction(datacenterId: Int, selector: TlkAuthKeySelector, isCdn: Bool, skipBind: Bool, completion: @escaping @Sendable (TlkAuthActionResult) -> Void) -> TlkAuthAction {
        let action = FakeAction()
        self.keyStarts.append((datacenterId, selector, completion, action))
        return action
    }

    func startTransferAction(masterDatacenterId: Int, datacenterId: Int, authToken: Int64, completion: @escaping @Sendable (Bool) -> Void) -> TlkAuthAction {
        self.transferStarts.append((masterDatacenterId, datacenterId, authToken, completion))
        return FakeAction()
    }

    func startLogoutCheck(datacenterId: Int, authInfo: TlkAuthInfo, completion: @escaping @Sendable (Bool) -> Void) -> TlkAuthAction {
        self.logoutStarts.append((datacenterId, authInfo.authKeyId, completion))
        return FakeAction()
    }
}

private final class AuthListener: TlkNetAuthListener {
    var events: [String] = []

    func netAuthInfoRequestFailed(datacenterId: Int, selector: TlkAuthKeySelector) {
        self.events.append("keyFailed \(datacenterId) \(selector.rawValue)")
    }

    func netAuthTokenTransferFailed(datacenterId: Int) {
        self.events.append("transferFailed \(datacenterId)")
    }

    func netPermanentKeyUnknown(datacenterId: Int, authKeyId: Int64) {
        self.events.append("unknown \(datacenterId) \(authKeyId)")
    }
}

private final class Clock: @unchecked Sendable {
    var value: Double = 1000.0
}

final class TlkNetAuthTests: XCTestCase {
    private var schedule = ManualSchedule()
    private var clock = Clock()
    private var factory = FakeFactory()
    private var listener = AuthListener()

    private func make() -> (TlkNetState, TlkNetAuthCoordinator) {
        let clock = self.clock
        let schedule = self.schedule
        let state = TlkNetState(store: nil, isTestingEnvironment: false, useTempAuthKeys: true, now: { clock.value })
        let coordinator = TlkNetAuthCoordinator(state: state, now: { clock.value }, schedule: { delay, block in
            schedule.pending.append((delay, block))
        })
        coordinator.factory = self.factory
        coordinator.addListener(self.listener)
        state.performSync {}
        return (state, coordinator)
    }

    private func key(_ id: Int64) -> TlkAuthInfo {
        return TlkAuthInfo(authKey: Data(repeating: UInt8(truncatingIfNeeded: id), count: 256), authKeyId: id)
    }

    // MARK: - Environment

    func testDeviceTableKeepsMtProtoKitNames() {
        XCTAssertEqual(TlkDeviceModel.name(machine: "iPhone1,1"), "iPhone")
        XCTAssertEqual(TlkDeviceModel.name(machine: "iPhone3,3"), "iPhone 4", "prefix rule")
        XCTAssertEqual(TlkDeviceModel.name(machine: "iPad17,4"), "iPad Pro 13 inch (M5)")
        XCTAssertEqual(TlkDeviceModel.name(machine: "iPhone99,1"), "Unknown iPhone")
        XCTAssertEqual(TlkDeviceModel.name(machine: "arm64"), "iPhone Simulator")
        XCTAssertEqual(TlkDeviceModel.name(machine: "Watch1,1"), "Unknown iOS device")
    }

    func testInitializationHashFollowsWhatInitConnectionSends() {
        var environment = TlkApiEnvironment(deviceModelName: "Test", bundle: Bundle(for: TlkNetAuthTests.self), preferredLanguages: ["ru"])
        environment.apiId = 1
        environment.layer = 200
        let base = environment.apiInitializationHash
        XCTAssertTrue(base.contains("deviceModel=Test"))
        XCTAssertTrue(base.contains("langCode=ru"))
        XCTAssertTrue(base.contains("layer=200"))

        var sameAgain = environment
        sameAgain.systemCode = Data([1, 2, 3])
        var sameCode = environment
        sameCode.systemCode = Data([1, 2, 3])
        XCTAssertEqual(sameAgain.apiInitializationHash, sameCode.apiInitializationHash, "stable for equal data")
        XCTAssertNotEqual(sameAgain.apiInitializationHash, base)

        var proxied = environment
        proxied.proxySettings = TlkProxySettings(ip: "1.2.3.4", port: 443, username: "u", password: "secret-password")
        XCTAssertNotEqual(proxied.apiInitializationHash, base)
        XCTAssertFalse(proxied.apiInitializationHash.contains("secret-password"), "no credentials in the hash")
        XCTAssertFalse(proxied.proxySettings!.description.contains("secret-password"))

        var noUpdates = environment
        noUpdates.disableUpdates = true
        XCTAssertEqual(noUpdates.apiInitializationHash, base, "not part of initConnection")
    }

    func testProxyKinds() {
        XCTAssertEqual(TlkProxySettings(ip: "h", port: 1).kind, .socks5)
        XCTAssertEqual(TlkProxySettings(ip: "h", port: 1, secret: Data([0xdd])).kind, .mtProxy)
        XCTAssertEqual(TlkProxySettings(ip: "h", port: 1, secret: Data([0xdd]), webProxy: true).kind, .web)
    }

    func testEnvironmentUpdatesOnlyOnChange() {
        final class Listener: TlkNetStateListener {
            var langCodes: [String] = []
            func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
                self.langCodes.append(apiEnvironment.langPackCode)
            }
        }
        let listener = Listener()
        let state = TlkNetState(store: nil, isTestingEnvironment: false, useTempAuthKeys: true)
        state.addListener(listener)
        state.updateApiEnvironment { current in
            var updated = current
            updated.langPackCode = "ru"
            return updated
        }
        state.updateApiEnvironment { current in
            return current
        }
        state.updateApiEnvironment { _ in
            return nil
        }
        state.performSync {}
        XCTAssertEqual(listener.langCodes, ["ru"])
        XCTAssertEqual(state.apiEnvironment.langPackCode, "ru")
    }

    // MARK: - Keys

    func testOneActionPerDatacenterAndSelector() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.count, 1)
    }

    func testTemporaryKeyWaitsForThePermanentOne() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .ephemeralMain, allowUnboundEphemeralKeys: false)
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.map { $0.selector }, [.persistent])

        state.updateAuthInfo(self.key(7), datacenterId: 2, selector: .persistent)
        self.factory.keyStarts[0].completion(.success)
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.map { $0.selector }, [.persistent, .ephemeralMain])
    }

    func testUnboundTemporaryKeyDoesNotWait() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 4, isCdn: true, selector: .ephemeralMedia, allowUnboundEphemeralKeys: true)
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.map { $0.selector }, [.ephemeralMedia])
    }

    func testFailureBacksOffThenWaitersAskAgain() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        self.factory.keyStarts[0].completion(.failure)
        state.performSync {}
        XCTAssertEqual(self.schedule.pending.map { $0.delay }, [1.0])

        // During the backoff a new request does nothing.
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.count, 1)

        self.schedule.fire(state)
        XCTAssertEqual(self.listener.events, ["keyFailed 2 0"])

        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        self.factory.keyStarts[1].completion(.failure)
        state.performSync {}
        XCTAssertEqual(self.schedule.pending.map { $0.delay }, [2.0], "second failure in a row doubles")
    }

    func testUnknownPermanentKeyIsNotRetriedOnATimer() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .ephemeralMain, allowUnboundEphemeralKeys: true)
        state.performSync {}
        self.factory.keyStarts[0].completion(.permanentKeyUnknown)
        state.performSync {}
        XCTAssertTrue(self.schedule.pending.isEmpty)
        XCTAssertTrue(coordinator.pendingKeyActions().isEmpty)
    }

    func testRetryDelayCurve() {
        XCTAssertEqual(TlkNetAuthCoordinator.retryDelay(failureCount: 0), 0.0)
        XCTAssertEqual(TlkNetAuthCoordinator.retryDelay(failureCount: 1), 1.0)
        XCTAssertEqual(TlkNetAuthCoordinator.retryDelay(failureCount: 6), 32.0)
        XCTAssertEqual(TlkNetAuthCoordinator.retryDelay(failureCount: 7), 60.0)
        XCTAssertEqual(TlkNetAuthCoordinator.retryDelay(failureCount: 50), 60.0)
    }

    func testAbandonedActionsRestartOnTheNextFactory() {
        let (state, coordinator) = self.make()
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        let first = self.factory.keyStarts[0]
        coordinator.abandonRunningActions()
        state.performSync {}
        XCTAssertTrue(first.action.cancelled)
        XCTAssertEqual(self.factory.keyStarts.count, 2)
        // The cancelled action's late completion is not taken for the new one.
        first.completion(.failure)
        state.performSync {}
        XCTAssertTrue(self.schedule.pending.isEmpty)
        XCTAssertEqual(coordinator.pendingKeyActions().count, 1)
    }

    func testNothingStartsWithoutAFactory() {
        let (state, coordinator) = self.make()
        coordinator.factory = nil
        coordinator.authInfoRequired(datacenterId: 2, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        state.performSync {}
        XCTAssertTrue(self.factory.keyStarts.isEmpty)
        coordinator.factory = self.factory
        state.performSync {}
        XCTAssertEqual(self.factory.keyStarts.count, 1)
    }

    // MARK: - Transfers

    func testTransferOnlyToOtherDatacentersAndOnce() {
        let (state, coordinator) = self.make()
        coordinator.authTokenRequired(datacenterId: 2, authToken: 99, masterDatacenterId: 2)
        coordinator.authTokenRequired(datacenterId: 4, authToken: nil, masterDatacenterId: 2)
        coordinator.authTokenRequired(datacenterId: 4, authToken: 99, masterDatacenterId: 2)
        coordinator.authTokenRequired(datacenterId: 4, authToken: 99, masterDatacenterId: 2)
        state.performSync {}
        XCTAssertEqual(self.factory.transferStarts.count, 1)
        XCTAssertEqual(self.factory.transferStarts[0].master, 2)
        XCTAssertEqual(self.factory.transferStarts[0].datacenterId, 4)

        self.factory.transferStarts[0].completion(false)
        state.performSync {}
        self.schedule.fire(state)
        XCTAssertEqual(self.listener.events, ["transferFailed 4"])
    }

    // MARK: - Logout check

    func testLogoutCheckOncePerMinuteAndOnlyForTheProbedKey() {
        let (state, coordinator) = self.make()
        coordinator.checkIfLoggedOut(datacenterId: 2)
        state.performSync {}
        XCTAssertTrue(self.factory.logoutStarts.isEmpty, "no permanent key, nothing to check")

        state.updateAuthInfo(self.key(7), datacenterId: 2, selector: .persistent)
        coordinator.checkIfLoggedOut(datacenterId: 2)
        coordinator.checkIfLoggedOut(datacenterId: 2)
        state.performSync {}
        XCTAssertEqual(self.factory.logoutStarts.count, 1)

        self.clock.value += 61
        coordinator.checkIfLoggedOut(datacenterId: 2)
        state.performSync {}
        XCTAssertEqual(self.factory.logoutStarts.count, 2)

        // The first check's verdict comes after the key was replaced: ignored.
        state.updateAuthInfo(self.key(8), datacenterId: 2, selector: .persistent)
        self.factory.logoutStarts[0].completion(true)
        state.performSync {}
        XCTAssertTrue(self.listener.events.isEmpty)

        self.clock.value += 61
        coordinator.checkIfLoggedOut(datacenterId: 2)
        state.performSync {}
        self.factory.logoutStarts[2].completion(true)
        state.performSync {}
        XCTAssertEqual(self.listener.events, ["unknown 2 8"])
    }
}
