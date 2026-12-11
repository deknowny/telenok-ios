import Foundation
import XCTest

import TlkUtils

// Expected values were printed by the removed EDSunriseSet.m (built with clang against Foundation), not by TlkUtils.
final class TlkSunriseSunsetTests: XCTestCase {
    func testSunriseSunsetIsEDSunriseSets() {
        let cases: [(TimeInterval, Double, Double, String, TimeInterval, TimeInterval)] = [
            (1764633600, 40.4168, -3.7038, "Europe/Madrid", 1764659988.023196, 1764694129.555055),
            (1750000000, 55.7558, 37.6173, "Europe/Moscow", 1749948257.355766, 1750011352.707139),
            // Polar day and polar night.
            (1750000000, 78.2232, 15.6267, "Arctic/Longyearbyen", 1749941883.561603, 1750028283.561603),
            (1766000000, 78.2232, 15.6267, "Arctic/Longyearbyen", 1765968821.036196, 1765968821.036196),
            (1734000000, -33.8688, 151.2093, "Australia/Sydney", 1733942260.380397, 1733994006.818289),
        ]
        for (timestamp, latitude, longitude, zone, sunrise, sunset) in cases {
            let value = tlkSunriseSunset(date: Date(timeIntervalSince1970: timestamp), timeZone: TimeZone(identifier: zone)!, latitude: latitude, longitude: longitude)
            XCTAssertEqual(value.sunrise.timeIntervalSince1970, sunrise, accuracy: 0.001, zone)
            XCTAssertEqual(value.sunset.timeIntervalSince1970, sunset, accuracy: 0.001, zone)
        }
    }
}
