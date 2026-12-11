import Foundation
import CoreGraphics

/// The outline of an avatar's story ring in the stories row: one circle, or one arc per story with gaps between them,
/// split into the seen part and the unseen part (each is stroked with its own gradient). When the row collapses into
/// the title the avatars overlap; then the ring is the arc outside its neighbours' circles.
public enum TlkStoryRingShape {
    /// More stories than this are drawn as this many arcs, with the unseen ones scaled down alike.
    public static let maximumArcCount = 30
    /// The gap between two arcs, in points, at a full `segmentFraction`.
    public static let arcSpacing: CGFloat = 4.0

    /// The angles (radians) where the circle at `center` crosses the circle of the same radius at `otherCenter`, or
    /// nil when they do not cross (too far apart) or coincide.
    public static func intersectionAngles(center: CGPoint, otherCenter: CGPoint, radius: CGFloat) -> (first: CGFloat, second: CGFloat)? {
        let dx = otherCenter.x - center.x
        let dy = otherCenter.y - center.y
        let distance = sqrt(dx * dx + dy * dy)
        if distance > radius * 2.0 || distance == 0.0 {
            return nil
        }

        let x1 = center.x
        let y1 = center.y
        let x2 = otherCenter.x
        let y2 = otherCenter.y
        let r1 = radius
        let r2 = radius
        let d = distance

        // Two equal circles: the crossing points lie on the perpendicular through the midpoint.
        let along = (pow(r1, 2.0) - pow(r2, 2.0)) / (2 * pow(d, 2.0))
        let across = 0.5 * sqrt(2.0 * (pow(r1, 2.0) + pow(r2, 2.0)) / pow(d, 2.0) - pow((pow(r1, 2.0) - pow(r2, 2.0)), 2.0) / pow(d, 4.0) - 1)

        let px1: CGFloat = 0.5 * (x1 + x2) + along * (x2 - x1) + across * (y2 - y1)
        let px2: CGFloat = 0.5 * (x1 + x2) + along * (x2 - x1) - across * (y2 - y1)
        let py1: CGFloat = 0.5 * (y1 + y2) + along * (y2 - y1) + across * (x1 - x2)
        let py2: CGFloat = 0.5 * (y1 + y2) + along * (y2 - y1) - across * (x1 - x2)

        var u1 = CGPoint(x: px1 - center.x, y: py1 - center.y)
        let length1 = sqrt(u1.x * u1.x + u1.y * u1.y)
        u1.x /= length1
        u1.y /= length1

        var u2 = CGPoint(x: px2 - center.x, y: py2 - center.y)
        let length2 = sqrt(u2.x * u2.x + u2.y * u2.y)
        u2.x /= length2
        u2.y /= length2

        var first = atan(u1.y / u1.x)
        var second = atan(u2.y / u2.x)
        if dx < 0.0 {
            first += CGFloat.pi
            second += CGFloat.pi
        }
        return (first, second)
    }

    /// The seen (`isSeen`) or the unseen part of the ring around `center`. `leftCenter` / `rightCenter`: the
    /// neighbours' centres while the row is collapsed. `segmentFraction` scales the gaps (0 in the title, 1 in the
    /// expanded row); `rotationFraction` turns the arcs a quarter back as the row expands. Empty when that part has
    /// nothing to draw.
    public static func path(center: CGPoint, leftCenter: CGPoint?, rightCenter: CGPoint?, radius: CGFloat, totalCount: Int, unseenCount: Int, isSeen: Bool, segmentFraction: CGFloat, rotationFraction: CGFloat) -> CGPath {
        var totalCount = totalCount
        var unseenCount = unseenCount

        let scale = CGFloat(totalCount) / CGFloat(self.maximumArcCount)
        if scale > 1.0 {
            totalCount = Int(CGFloat(totalCount) / scale)
            unseenCount = Int(CGFloat(unseenCount) / scale)
        }

        let leftAngles = leftCenter.flatMap { self.intersectionAngles(center: center, otherCenter: $0, radius: radius) }
        let rightAngles = rightCenter.flatMap { self.intersectionAngles(center: center, otherCenter: $0, radius: radius) }

        let path = CGMutablePath()
        let arcCount = max(totalCount, 1)

        if isSeen {
            if unseenCount >= totalCount {
                return path
            }
        } else {
            if unseenCount == 0 {
                return path
            }
        }

        if let leftAngles, let rightAngles {
            path.addArc(center: center, radius: radius, startAngle: leftAngles.first, endAngle: rightAngles.second, clockwise: true)
            path.move(to: CGPoint(x: center.x + cos(rightAngles.first) * radius, y: center.y + sin(rightAngles.first) * radius))
            path.addArc(center: center, radius: radius, startAngle: rightAngles.first, endAngle: leftAngles.second, clockwise: true)
        } else if let angles = leftAngles ?? rightAngles {
            path.addArc(center: center, radius: radius, startAngle: angles.first, endAngle: angles.second, clockwise: true)
        } else if arcCount == 1 {
            let circle = CGRect(origin: CGPoint(x: center.x - radius, y: center.y - radius), size: CGSize(width: radius * 2.0, height: radius * 2.0))
            if isSeen {
                if unseenCount == 0 {
                    path.addEllipse(in: circle)
                }
            } else {
                if unseenCount != 0 {
                    path.addEllipse(in: circle)
                }
            }
        } else {
            let spacingAngle: CGFloat = self.arcSpacing * segmentFraction / radius
            let arcAngle = (2.0 * CGFloat.pi - spacingAngle * CGFloat(arcCount)) / CGFloat(arcCount)
            // The seen arcs come first clockwise from the top, the unseen ones last.
            let firstUnseen = arcCount - unseenCount
            for i in 0 ..< arcCount {
                if isSeen != (i < firstUnseen) {
                    continue
                }
                var startAngle = spacingAngle * 0.5 - CGFloat.pi * 0.5 + CGFloat(i) * (spacingAngle + arcAngle)
                startAngle += -1.0 * (1.0 - rotationFraction) * CGFloat.pi * 2.0 * 0.25
                let endAngle = startAngle + arcAngle
                path.move(to: CGPoint(x: center.x + cos(startAngle) * radius, y: center.y + sin(startAngle) * radius))
                path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
            }
        }

        return path
    }
}
