import Foundation

// Sunrise and sunset of the automatic night theme (Paul Schlyter's sunriset.c, public domain, as the EDSunriseSet
// ObjC class had it: upper limb, -35' refraction). Was the Sunrise ObjC module; t-telenok-ios-objc-swift-2.

private let tlkRadiansPerDegree = Double.pi / 180.0
private let tlkDegreesPerRadian = 180.0 / Double.pi

private func tlkSind(_ x: Double) -> Double { return sin(x * tlkRadiansPerDegree) }
private func tlkCosd(_ x: Double) -> Double { return cos(x * tlkRadiansPerDegree) }
private func tlkAtan2d(_ y: Double, _ x: Double) -> Double { return tlkDegreesPerRadian * atan2(y, x) }
private func tlkAcosd(_ x: Double) -> Double { return tlkDegreesPerRadian * acos(x) }

/// Reduce an angle to 0..360 degrees.
private func tlkRevolution(_ x: Double) -> Double {
    return x - 360.0 * floor(x * (1.0 / 360.0))
}

/// Reduce an angle to -180..+180 degrees.
private func tlkRev180(_ x: Double) -> Double {
    return x - 360.0 * floor(x * (1.0 / 360.0) + 0.5)
}

/// Sun's ecliptic longitude and distance at `d` days since 2000 Jan 0.0.
private func tlkSunPosition(_ d: Double) -> (longitude: Double, distance: Double) {
    let m = tlkRevolution(356.0470 + 0.9856002585 * d)
    let w = 282.9404 + 4.70935E-5 * d
    let e = 0.016709 - 1.151E-9 * d

    let eccentricAnomaly = m + e * tlkDegreesPerRadian * tlkSind(m) * (1.0 + e * tlkCosd(m))
    let x = tlkCosd(eccentricAnomaly) - e
    let y = sqrt(1.0 - e * e) * tlkSind(eccentricAnomaly)
    let distance = sqrt(x * x + y * y)
    var longitude = tlkAtan2d(y, x) + w
    if longitude >= 360.0 {
        longitude -= 360.0
    }
    return (longitude, distance)
}

/// Rise and set in hours UT of the given calendar day (sunriset.c's __sunriset__ with altitude -35/60, upper limb).
private func tlkSunRiseSetHours(year: Int, month: Int, day: Int, longitude: Double, latitude: Double) -> (rise: Double, set: Double) {
    let daysSince2000 = 367 * year - (7 * (year + ((month + 9) / 12))) / 4 + (275 * month) / 9 + day - 730530
    let d = Double(daysSince2000) + 0.5 - longitude / 360.0

    let gmst0 = tlkRevolution((180.0 + 356.0470 + 282.9404) + (0.9856002585 + 4.70935E-5) * d)
    let siderealTime = tlkRevolution(gmst0 + 180.0 + longitude)

    let (sunLongitude, distance) = tlkSunPosition(d)
    let xs = distance * tlkCosd(sunLongitude)
    let ys = distance * tlkSind(sunLongitude)
    let obliquity = 23.4393 - 3.563E-7 * d
    let xe = xs
    let ye = ys * tlkCosd(obliquity)
    let ze = ys * tlkSind(obliquity)
    let rightAscension = tlkAtan2d(ye, xe)
    let declination = tlkAtan2d(ze, sqrt(xe * xe + ye * ye))

    let tSouth = 12.0 - tlkRev180(siderealTime - rightAscension) / 15.0
    let sunRadius = 0.2666 / distance
    let altitude = -35.0 / 60.0 - sunRadius

    let cost = (tlkSind(altitude) - tlkSind(latitude) * tlkSind(declination)) / (tlkCosd(latitude) * tlkCosd(declination))
    let t: Double
    if cost >= 1.0 {
        t = 0.0
    } else if cost <= -1.0 {
        t = 12.0
    } else {
        t = tlkAcosd(cost) / 15.0
    }
    return (tSouth - t, tSouth + t)
}

/// Sunrise and sunset of `date`'s calendar day in `timeZone` at the place. Polar day: sunrise 12 h before and sunset
/// 12 h after the noon; polar night: both at the noon — as EDSunriseSet.
public func tlkSunriseSunset(date: Date, timeZone: TimeZone, latitude: Double, longitude: Double) -> (sunrise: Date, sunset: Date) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let components = calendar.dateComponents([.year, .month, .day], from: date)
    let year = components.year ?? 2000
    let month = components.month ?? 1
    let day = components.day ?? 1

    let hours = tlkSunRiseSetHours(year: year, month: month, day: day, longitude: longitude, latitude: latitude)

    var utcCalendar = Calendar(identifier: .gregorian)
    utcCalendar.timeZone = TimeZone(identifier: "UTC") ?? TimeZone(secondsFromGMT: 0)!
    let midnight = utcCalendar.date(from: DateComponents(year: year, month: month, day: day)) ?? date
    // kSecondsInHour was an int; rise/set are doubles multiplied by it.
    return (midnight.addingTimeInterval(hours.rise * 3600.0), midnight.addingTimeInterval(hours.set * 3600.0))
}
