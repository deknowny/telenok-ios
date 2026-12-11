import Foundation
import XCTest
@testable import Bidudu

private final class FakeSensor: DeviceProximitySensor {
    var proximityState: Bool = false
    var isMonitoringEnabled: Bool = false
}

final class DeviceProximityTests: XCTestCase {
    func testSensorIsOnOnlyWithSubscribersAndGlobalSwitch() {
        let sensor = FakeSensor()
        let manager = DeviceProximityManager(sensor: sensor, observeDevice: false)
        let key = manager.add { _ in }
        XCTAssertFalse(sensor.isMonitoringEnabled)
        manager.setGloballyEnabled(true)
        XCTAssertTrue(sensor.isMonitoringEnabled)
        manager.remove(key)
        XCTAssertFalse(sensor.isMonitoringEnabled)
    }

    func testSubscriberGetsCurrentStateAndChanges() {
        let sensor = FakeSensor()
        let manager = DeviceProximityManager(sensor: sensor, observeDevice: false)
        manager.setGloballyEnabled(true)
        var seen: [Bool] = []
        var global: [Bool] = []
        manager.proximityChanged = { global.append($0) }
        let key = manager.add { seen.append($0) }
        XCTAssertEqual(seen, [false])
        sensor.proximityState = true
        manager.sensorChanged()
        XCTAssertTrue(manager.currentValue())
        XCTAssertEqual(seen, [false, true])
        XCTAssertEqual(global, [true])
        // Leaving while still at the ear: everyone hears «away», the sensor stays on until the phone moves.
        manager.remove(key)
        XCTAssertFalse(manager.currentValue())
        XCTAssertEqual(global, [true, false])
        XCTAssertTrue(sensor.isMonitoringEnabled)
        sensor.proximityState = false
        manager.sensorChanged()
        XCTAssertFalse(sensor.isMonitoringEnabled)
    }

    func testAlreadyAtEarWhenEnabled() {
        let sensor = FakeSensor()
        sensor.proximityState = true
        let manager = DeviceProximityManager(sensor: sensor, observeDevice: false)
        var seen: [Bool] = []
        _ = manager.add { seen.append($0) }
        manager.setGloballyEnabled(true)
        XCTAssertEqual(seen, [false, true])
        manager.setGloballyEnabled(false)
        XCTAssertEqual(seen, [false, true, false])
    }

    func testKeysAreUniqueAndRemoveOnlyTheirOwn() {
        let sensor = FakeSensor()
        let manager = DeviceProximityManager(sensor: sensor, observeDevice: false)
        manager.setGloballyEnabled(true)
        var a = 0
        var b = 0
        let keyA = manager.add { _ in a += 1 }
        let keyB = manager.add { _ in b += 1 }
        XCTAssertNotEqual(keyA, keyB)
        manager.remove(keyA)
        manager.remove(keyA)
        XCTAssertTrue(sensor.isMonitoringEnabled)
        sensor.proximityState = true
        manager.sensorChanged()
        XCTAssertEqual(a, 1)
        XCTAssertEqual(b, 2)
        manager.remove(keyB)
    }
}
