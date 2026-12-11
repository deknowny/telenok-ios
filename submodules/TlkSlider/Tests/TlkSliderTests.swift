import XCTest
import CoreGraphics
import TlkSlider

final class TlkSliderTests: XCTestCase {
    func testPositiveRangeIsLinear() {
        let geometry = TlkSliderGeometry(minimumValue: 0.0, maximumValue: 1.0)
        XCTAssertEqual(geometry.centerPosition(value: 0.25, currentValue: 0.25, totalLength: 100.0, knobSize: 21.0, vertical: false), 25.0, accuracy: 1e-9)
        XCTAssertEqual(geometry.centerPosition(value: 0.25, currentValue: 0.25, totalLength: 100.0, knobSize: 21.0, vertical: true), 75.0, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: 25.0, totalLength: 100.0, knobSize: 21.0, vertical: false), 0.25, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: 25.0, totalLength: 100.0, knobSize: 21.0, vertical: true), 0.75, accuracy: 1e-9)
    }

    func testPositionsRangeRoundTrips() {
        // Pickers use 0 ... positionsCount - 1.
        let geometry = TlkSliderGeometry(minimumValue: 0.0, maximumValue: 4.0)
        for step in 0 ... 4 {
            let value = CGFloat(step)
            let position = geometry.centerPosition(value: value, currentValue: value, totalLength: 280.0, knobSize: 21.0, vertical: false)
            XCTAssertEqual(position, 70.0 * value, accuracy: 1e-9)
            XCTAssertEqual(geometry.value(centerPosition: position, totalLength: 280.0, knobSize: 21.0, vertical: false), value, accuracy: 1e-9)
        }
    }

    func testNegativeRangeHasDeadZoneAsWideAsKnob() {
        let geometry = TlkSliderGeometry(minimumValue: -100.0, maximumValue: 100.0)
        XCTAssertEqual(geometry.centerPosition(value: 0.0, currentValue: 0.0, totalLength: 200.0, knobSize: 21.0, vertical: false), 100.0, accuracy: 1e-9)
        // Right half starts after the dead zone: (200 + 21) / 2 + (200 - 21) / 2 * 0.5.
        XCTAssertEqual(geometry.centerPosition(value: 50.0, currentValue: 50.0, totalLength: 200.0, knobSize: 21.0, vertical: false), 155.25, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: 155.25, totalLength: 200.0, knobSize: 21.0, vertical: false), 50.0, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: 100.0, totalLength: 200.0, knobSize: 21.0, vertical: false), 0.0, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: 0.0, totalLength: 200.0, knobSize: 21.0, vertical: false), -100.0, accuracy: 1e-9)
    }

    func testNegativeLeftHalfReadsCurrentValue() {
        // The old control used the current value here; the knob is always laid out for it.
        let geometry = TlkSliderGeometry(minimumValue: -100.0, maximumValue: 100.0)
        let position = geometry.centerPosition(value: -50.0, currentValue: -50.0, totalLength: 200.0, knobSize: 21.0, vertical: false)
        XCTAssertEqual(position, 89.5 * 0.5, accuracy: 1e-9)
        XCTAssertEqual(geometry.value(centerPosition: position, totalLength: 200.0, knobSize: 21.0, vertical: false), -50.0, accuracy: 1e-9)
    }

    func testClampHonoursLowerBound() {
        let geometry = TlkSliderGeometry(minimumValue: 0.0, maximumValue: 1.0)
        XCTAssertEqual(geometry.clamp(0.1, lowerBound: 0.3), 0.3)
        XCTAssertEqual(geometry.clamp(-1.0, lowerBound: 0.0), 0.0)
        XCTAssertEqual(geometry.clamp(2.0, lowerBound: 0.3), 1.0)
        XCTAssertEqual(geometry.clamp(0.5, lowerBound: 0.3), 0.5)
    }

    func testTapSnapsOnlyNearAPosition() {
        XCTAssertEqual(TlkSliderGeometry.tapPosition(location: 49.0, totalLength: 100.0, positionsCount: 3), 1.0)
        XCTAssertEqual(TlkSliderGeometry.tapPosition(location: 2.0, totalLength: 100.0, positionsCount: 3), 0.0)
        XCTAssertEqual(TlkSliderGeometry.tapPosition(location: 100.0, totalLength: 100.0, positionsCount: 3), 2.0)
        XCTAssertNil(TlkSliderGeometry.tapPosition(location: 25.0, totalLength: 100.0, positionsCount: 3))
    }

    func testDragSnapsToNearestPositionAboveLowerBound() {
        XCTAssertEqual(TlkSliderGeometry.snappedDragCenter(40.0, totalLength: 100.0, positionsCount: 5, lowerBound: 0.0), 50.0, accuracy: 1e-9)
        XCTAssertEqual(TlkSliderGeometry.snappedDragCenter(40.0, totalLength: 100.0, positionsCount: 5, lowerBound: 3.0), 75.0, accuracy: 1e-9)
        XCTAssertEqual(TlkSliderGeometry.snappedDragCenter(-10.0, totalLength: 100.0, positionsCount: 5, lowerBound: 0.0), 0.0, accuracy: 1e-9)
    }
}
