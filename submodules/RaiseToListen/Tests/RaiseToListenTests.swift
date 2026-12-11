import Foundation
import XCTest
@testable import Bidudu
@testable import Tagobafa

private final class FakeSensor: DeviceProximitySensor {
    var proximityState: Bool = false
    var isMonitoringEnabled: Bool = false
}

private final class FakeGesture: RaiseGestureSource {
    var raised: (() -> Void)?
    var stopped = false

    func stop() {
        self.stopped = true
    }
}

final class RaiseToListenTests: XCTestCase {
    private struct Harness {
        let sensor: FakeSensor
        let proximity: DeviceProximityManager
        let gesture: FakeGesture
        let activator: RaiseToListenActivator
    }

    private var log: [String] = []
    private var allow = true

    private func makeHarness() -> Harness {
        let sensor = FakeSensor()
        let proximity = DeviceProximityManager(sensor: sensor, observeDevice: false)
        proximity.setGloballyEnabled(true)
        let gesture = FakeGesture()
        let activator = RaiseToListenActivator(proximity: proximity, makeGestureSource: { raised in
            gesture.raised = raised
            return gesture
        }, shouldActivate: { [unowned self] in
            return self.allow
        }, activate: { [unowned self] in
            self.log.append("activate")
        }, deactivate: { [unowned self] in
            self.log.append("deactivate")
        })
        return Harness(sensor: sensor, proximity: proximity, gesture: gesture, activator: activator)
    }

    func testRaiseToEarActivatesAndMovingAwayDeactivates() {
        let h = self.makeHarness()
        h.activator.enabled = true
        h.sensor.proximityState = true
        h.gesture.raised?()
        XCTAssertEqual(self.log, ["activate"])
        XCTAssertTrue(h.activator.activated)
        h.sensor.proximityState = false
        h.proximity.sensorChanged()
        XCTAssertEqual(self.log, ["activate", "deactivate"])
        XCTAssertFalse(h.activator.activated)
        XCTAssertFalse(h.sensor.isMonitoringEnabled)
    }

    func testRaiseThenEarWithinTheSecondActivates() {
        let h = self.makeHarness()
        h.activator.enabled = true
        h.gesture.raised?()
        XCTAssertEqual(self.log, [])
        XCTAssertTrue(h.sensor.isMonitoringEnabled)
        h.sensor.proximityState = true
        h.proximity.sensorChanged()
        XCTAssertEqual(self.log, ["activate"])
    }

    func testShouldActivateFalseIgnoresTheGesture() {
        let h = self.makeHarness()
        self.allow = false
        h.activator.enabled = true
        h.sensor.proximityState = true
        h.gesture.raised?()
        XCTAssertEqual(self.log, [])
        XCTAssertFalse(h.sensor.isMonitoringEnabled)
    }

    func testDisablingStopsTheGestureAndDeactivates() {
        let h = self.makeHarness()
        h.activator.enabled = true
        h.sensor.proximityState = true
        h.gesture.raised?()
        h.activator.enabled = false
        XCTAssertTrue(h.gesture.stopped)
        XCTAssertEqual(self.log, ["activate", "deactivate"])
    }

    func testClassNameShift() {
        XCTAssertEqual(shiftedString("DNHftuvsfNbobhfs", by: -1), "CMGestureManager")
    }
}
