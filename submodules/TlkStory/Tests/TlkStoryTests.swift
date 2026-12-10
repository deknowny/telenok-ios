import XCTest
import CoreGraphics
import TlkModel
import TlkStory

private let me = TlkPeerID(rawValue: 1)
private let alice = TlkPeerID(rawValue: 10)
private let bob = TlkPeerID(rawValue: 20)
private let carol = TlkPeerID(rawValue: 30)

private func requireSendable<T: Sendable>(_ type: T.Type) {}

private func set(_ peer: TlkPeerID, stories: Int = 3, unseen: Int = 0, closeFriends: Bool = false, live: Bool = false, pending: Bool = false) -> TlkStoryPeerSet {
    return TlkStoryPeerSet(peer: peer, storyCount: stories, unseenCount: unseen, hasUnseen: unseen != 0, hasUnseenCloseFriends: closeFriends, hasLive: live, hasPending: pending, lastDate: 1_700_000_000)
}

// MARK: - The old code's numbers, kept verbatim here only to compare against (StoryPeerListItemComponent,
// MediaNavigationStripComponent, StoryPeerListComponent.ItemLayout at telenok-main e6a7876df5).

private func referenceIntersection(center: CGPoint, otherCenter: CGPoint, radius: CGFloat) -> (CGFloat, CGFloat)? {
    let distanceVector = CGPoint(x: otherCenter.x - center.x, y: otherCenter.y - center.y)
    let distance = sqrt(distanceVector.x * distanceVector.x + distanceVector.y * distanceVector.y)
    if distance > radius * 2.0 || distance == 0.0 {
        return nil
    }
    let x1 = center.x
    let y1 = center.y
    let x2 = otherCenter.x
    let y2 = otherCenter.y
    let r1 = radius
    let r2 = radius
    let R = distance
    let ix1: CGFloat = 0.5 * (x1 + x2) + (pow(r1, 2.0) - pow(r2, 2.0)) / (2 * pow(R, 2.0)) * (x2 - x1) + 0.5 * sqrt(2.0 * (pow(r1, 2.0) + pow(r2, 2.0)) / pow(R, 2.0) - pow((pow(r1, 2.0) - pow(r2, 2.0)), 2.0) / pow(R, 4.0) - 1) * (y2 - y1)
    let ix2: CGFloat = 0.5 * (x1 + x2) + (pow(r1, 2.0) - pow(r2, 2.0)) / (2 * pow(R, 2.0)) * (x2 - x1) - 0.5 * sqrt(2.0 * (pow(r1, 2.0) + pow(r2, 2.0)) / pow(R, 2.0) - pow((pow(r1, 2.0) - pow(r2, 2.0)), 2.0) / pow(R, 4.0) - 1) * (y2 - y1)
    let iy1: CGFloat = 0.5 * (y1 + y2) + (pow(r1, 2.0) - pow(r2, 2.0)) / (2 * pow(R, 2.0)) * (y2 - y1) + 0.5 * sqrt(2.0 * (pow(r1, 2.0) + pow(r2, 2.0)) / pow(R, 2.0) - pow((pow(r1, 2.0) - pow(r2, 2.0)), 2.0) / pow(R, 4.0) - 1) * (x1 - x2)
    let iy2: CGFloat = 0.5 * (y1 + y2) + (pow(r1, 2.0) - pow(r2, 2.0)) / (2 * pow(R, 2.0)) * (y2 - y1) - 0.5 * sqrt(2.0 * (pow(r1, 2.0) + pow(r2, 2.0)) / pow(R, 2.0) - pow((pow(r1, 2.0) - pow(r2, 2.0)), 2.0) / pow(R, 4.0) - 1) * (x1 - x2)
    var v1 = CGPoint(x: ix1 - center.x, y: iy1 - center.y)
    let length1 = sqrt(v1.x * v1.x + v1.y * v1.y)
    v1.x /= length1
    v1.y /= length1
    var v2 = CGPoint(x: ix2 - center.x, y: iy2 - center.y)
    let length2 = sqrt(v2.x * v2.x + v2.y * v2.y)
    v2.x /= length2
    v2.y /= length2
    var point1Angle = atan(v1.y / v1.x)
    var point2Angle = atan(v2.y / v2.x)
    if distanceVector.x < 0.0 {
        point1Angle += CGFloat.pi
        point2Angle += CGFloat.pi
    }
    return (point1Angle, point2Angle)
}

private func referenceRing(center: CGPoint, leftCenter: CGPoint?, rightCenter: CGPoint?, radius: CGFloat, totalCount: Int, unseenCount: Int, isSeen: Bool, segmentFraction: CGFloat, rotationFraction: CGFloat) -> CGPath {
    var totalCount = totalCount
    var unseenCount = unseenCount
    let totalCountNorm = CGFloat(totalCount) / 30.0
    if totalCountNorm > 1.0 {
        totalCount = Int(CGFloat(totalCount) / totalCountNorm)
        unseenCount = Int(CGFloat(unseenCount) / totalCountNorm)
    }
    let leftAngles = leftCenter.flatMap { referenceIntersection(center: center, otherCenter: $0, radius: radius) }
    let rightAngles = rightCenter.flatMap { referenceIntersection(center: center, otherCenter: $0, radius: radius) }
    let path = CGMutablePath()
    let segmentCount = max(totalCount, 1)
    if isSeen {
        if unseenCount < totalCount {
        } else {
            return path
        }
    } else {
        if unseenCount != 0 {
        } else {
            return path
        }
    }
    if let leftAngles, let rightAngles {
        path.addArc(center: center, radius: radius, startAngle: leftAngles.0, endAngle: rightAngles.1, clockwise: true)
        path.move(to: CGPoint(x: center.x + cos(rightAngles.0) * radius, y: center.y + sin(rightAngles.0) * radius))
        path.addArc(center: center, radius: radius, startAngle: rightAngles.0, endAngle: leftAngles.1, clockwise: true)
    } else if let angles = leftAngles ?? rightAngles {
        path.addArc(center: center, radius: radius, startAngle: angles.0, endAngle: angles.1, clockwise: true)
    } else {
        if segmentCount == 1 {
            if isSeen {
                if unseenCount == 0 {
                    path.addEllipse(in: CGRect(origin: CGPoint(x: center.x - radius, y: center.y - radius), size: CGSize(width: radius * 2.0, height: radius * 2.0)))
                }
            } else {
                if unseenCount != 0 {
                    path.addEllipse(in: CGRect(origin: CGPoint(x: center.x - radius, y: center.y - radius), size: CGSize(width: radius * 2.0, height: radius * 2.0)))
                }
            }
        } else {
            let segmentSpacing: CGFloat = 4.0 * segmentFraction
            let segmentSpacingAngle: CGFloat = segmentSpacing / radius
            let segmentAngle = (2.0 * CGFloat.pi - segmentSpacingAngle * CGFloat(segmentCount)) / CGFloat(segmentCount)
            for i in 0 ..< segmentCount {
                if isSeen {
                    if i <= segmentCount - unseenCount - 1 {
                    } else {
                        continue
                    }
                } else {
                    if i > segmentCount - unseenCount - 1 {
                    } else {
                        continue
                    }
                }
                var startAngle = segmentSpacingAngle * 0.5 - CGFloat.pi * 0.5 + CGFloat(i) * (segmentSpacingAngle + segmentAngle)
                startAngle += -1.0 * (1.0 - rotationFraction) * CGFloat.pi * 2.0 * 0.25
                let endAngle = startAngle + segmentAngle
                path.move(to: CGPoint(x: center.x + cos(startAngle) * radius, y: center.y + sin(startAngle) * radius))
                path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
            }
        }
    }
    return path
}

private struct ReferenceStrip {
    var frames: [CGRect]
    var progress: [CGFloat]
    var buffering: [Bool]
    var alpha: [CGFloat]
    var indices: [Int]
}

private func referenceStrip(index: Int, count: Int, isSeeking: Bool, width: CGFloat, currentProgress: Double, currentIsBuffering: Bool) -> ReferenceStrip {
    var result = ReferenceStrip(frames: [], progress: [], buffering: [], alpha: [], indices: [])
    let availableSize = CGSize(width: width, height: 6.0)
    let spacing: CGFloat = 3.0
    let itemHeight: CGFloat = 2.0
    let minItemWidth: CGFloat = 2.0
    if count != 0 {
        let idealItemWidth: CGFloat = (availableSize.width - CGFloat(count - 1) * spacing) / CGFloat(count)
        let itemWidth: CGFloat
        if idealItemWidth < minItemWidth {
            itemWidth = minItemWidth
        } else {
            itemWidth = idealItemWidth
        }
        var globalWidth: CGFloat = CGFloat(count) * itemWidth + CGFloat(count - 1) * spacing
        if globalWidth > availableSize.width && globalWidth <= availableSize.width + 1.0 {
            globalWidth = availableSize.width
        }
        let globalFocusedFrame = CGRect(origin: CGPoint(x: CGFloat(index) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: itemHeight))
        var globalOffset: CGFloat = floor(globalFocusedFrame.midX - availableSize.width * 0.5)
        if globalOffset > globalWidth - availableSize.width {
            globalOffset = globalWidth - availableSize.width
        }
        if globalOffset < 0.0 {
            globalOffset = 0.0
        }
        let potentiallyVisibleCount = Int(ceil((availableSize.width + spacing) / (itemWidth + spacing)))
        let potentialOverflowCount = 10
        for i in (index - potentiallyVisibleCount) ... (index + potentiallyVisibleCount + potentialOverflowCount) {
            if i < 0 {
                continue
            }
            if i >= count {
                continue
            }
            var itemFrame = CGRect(origin: CGPoint(x: -globalOffset + CGFloat(i) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: itemHeight))
            if isSeeking {
                itemFrame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: 6.0))
            }
            if itemFrame.maxX < 0.0 || itemFrame.minX >= availableSize.width {
                continue
            }
            let itemProgress: CGFloat
            var itemIsBuffering = false
            if i < index {
                itemProgress = 1.0
            } else if i == index {
                itemProgress = max(0.0, min(1.0, currentProgress))
                itemIsBuffering = currentIsBuffering
            } else {
                itemProgress = 0.0
            }
            result.indices.append(i)
            result.frames.append(itemFrame)
            result.progress.append(itemProgress)
            result.buffering.append(itemIsBuffering)
            result.alpha.append(!isSeeking || i == index ? 1.0 : 0.0)
        }
    }
    return result
}

private func pathElements(_ path: CGPath) -> [String] {
    var result: [String] = []
    path.applyWithBlock { element in
        let e = element.pointee
        var count = 0
        switch e.type {
        case .moveToPoint, .addLineToPoint:
            count = 1
        case .addQuadCurveToPoint:
            count = 2
        case .addCurveToPoint:
            count = 3
        case .closeSubpath:
            count = 0
        @unknown default:
            count = 0
        }
        var parts = ["\(e.type.rawValue)"]
        for i in 0 ..< count {
            let p = e.points[i]
            parts.append(String(format: "%.9f,%.9f", Double(p.x), Double(p.y)))
        }
        result.append(parts.joined(separator: " "))
    }
    return result
}

final class TlkStoryTests: XCTestCase {
    // MARK: Contract

    func testStoryModelsAreSendableAndCodable() throws {
        let strip = TlkStoryStrip(account: set(me, stories: 1), others: [set(alice, unseen: 2, closeFriends: true)], hasMore: true)
        let data = try JSONEncoder().encode(strip)
        XCTAssertEqual(try JSONDecoder().decode(TlkStoryStrip.self, from: data), strip)
        requireSendable(TlkStoryStrip.self)
        requireSendable(TlkStoryPeerSet.self)
        requireSendable(TlkStorySegments.self)
        requireSendable(TlkStoryMove.self)
        requireSendable(TlkStoryRingLook.self)
    }

    // MARK: Row order and fold

    func testOrderPutsTheAccountFirstAndSkipsItAmongOthers() {
        let strip = TlkStoryStrip(account: set(me, stories: 0), others: [set(alice), set(me), set(bob)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.order(strip, account: me, isHiddenList: false), [.account, .other(0), .other(2)])
    }

    func testHiddenListHasNoOwnAvatar() {
        let strip = TlkStoryStrip(account: set(me), others: [set(alice), set(bob)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.order(strip, account: me, isHiddenList: true), [.other(0), .other(1)])
    }

    func testOrderWithoutAnAccountSetOrStrip() {
        let strip = TlkStoryStrip(account: nil, others: [set(alice)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.order(strip, account: me, isHiddenList: false), [.other(0)])
        XCTAssertEqual(TlkStoryStripPlan.order(nil, account: me, isHiddenList: false), [])
    }

    func testCollapseStart() {
        // Hidden list: from the first.
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(nil, itemCount: 5, isHiddenList: true), 0)
        // Nothing loaded: the own place is skipped.
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(nil, itemCount: 5, isHiddenList: false), 1)
        // A short row with own stories: the own avatar stays out of the fold.
        let shortOwn = TlkStoryStrip(account: set(me, stories: 2, unseen: 1), others: [set(alice)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(shortOwn, itemCount: 2, isHiddenList: false), 1)
        // A long row whose own set has something unseen or pending: it folds too.
        let longUnseen = TlkStoryStrip(account: set(me, stories: 2, unseen: 1), others: [set(alice), set(bob)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(longUnseen, itemCount: 3, isHiddenList: false), 0)
        let pending = TlkStoryStrip(account: set(me, stories: 0, pending: true), others: [set(alice)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(pending, itemCount: 2, isHiddenList: false), 0)
        // Seen own stories in a long row: skipped.
        let longSeen = TlkStoryStrip(account: set(me, stories: 2), others: [set(alice), set(bob)], hasMore: false)
        XCTAssertEqual(TlkStoryStripPlan.collapseStartIndex(longSeen, itemCount: 3, isHiddenList: false), 1)
        XCTAssertEqual(TlkStoryStripPlan.collapsedCount(itemCount: 6, collapseStartIndex: 1), 3)
        XCTAssertEqual(TlkStoryStripPlan.collapsedCount(itemCount: 2, collapseStartIndex: 1), 1)
        // As the old code: an empty row with the own place skipped gives -1 (nothing folds).
        XCTAssertEqual(TlkStoryStripPlan.collapsedCount(itemCount: 0, collapseStartIndex: 1), -1)
    }

    // MARK: Ring look

    func testRingTints() {
        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(alice, unseen: 1), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false).tint, .regular)
        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(alice, unseen: 1, closeFriends: true), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false).tint, .closeFriends)
        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(alice, unseen: 1, closeFriends: true, live: true), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false).tint, .live)
        // The own ring is never green.
        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(me, unseen: 1, closeFriends: true), isAccount: true, accountStoryCount: 3, uploadProgress: nil, isLoading: false).tint, .regular)
        XCTAssertFalse(TlkStoryStripPlan.ringLook(set(me, unseen: 1, closeFriends: true), isAccount: true, accountStoryCount: 3, uploadProgress: nil, isLoading: false).isCloseFriends)
        XCTAssertTrue(TlkStoryStripPlan.ringLook(set(alice, unseen: 1, closeFriends: true, live: true), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false).isCloseFriends)
        XCTAssertEqual(TlkStoryStripPlan.tint(hasLive: false, isCloseFriends: true), .closeFriends)
        XCTAssertEqual(TlkStoryStripPlan.arcCounts(storyCount: 5, unseenCount: 0, hasLive: true).unseen, 1)
        XCTAssertTrue(TlkStoryStripPlan.ringLook(set(alice), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false).hasStories)
        XCTAssertFalse(TlkStoryStripPlan.ringLook(set(me), isAccount: true, accountStoryCount: 0, uploadProgress: nil, isLoading: false).hasStories)
        XCTAssertEqual(TlkStoryRingLook.liveColors.top, 0xFF3777)
        XCTAssertEqual(TlkStoryRingLook.liveColors.bottom, 0xFF2D55)
    }

    func testRingArcsAndTitle() {
        let seen = TlkStoryStripPlan.ringLook(set(alice, stories: 4), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false)
        XCTAssertEqual(seen.arcCount, 4)
        XCTAssertEqual(seen.unseenArcCount, 0)
        XCTAssertFalse(seen.hasStrongTitle)
        XCTAssertFalse(seen.usesUnseenColors)

        let live = TlkStoryStripPlan.ringLook(set(alice, stories: 4, live: true), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: false)
        XCTAssertEqual(live.arcCount, 1)
        XCTAssertEqual(live.unseenArcCount, 1)
        XCTAssertTrue(live.hasStrongTitle)
        // The surroundings follow the real unseen count, which a live set may not have.
        XCTAssertFalse(live.usesUnseenColors)

        let own = TlkStoryStripPlan.ringLook(set(me, stories: 2), isAccount: true, accountStoryCount: 2, uploadProgress: nil, isLoading: false)
        XCTAssertTrue(own.hasStrongTitle)
        XCTAssertFalse(own.showsAddBadge)
    }

    func testRingActivityAndAddBadge() {
        let empty = TlkStoryStripPlan.ringLook(set(me, stories: 0), isAccount: true, accountStoryCount: 0, uploadProgress: nil, isLoading: true)
        XCTAssertTrue(empty.showsAddBadge)
        // The own avatar never shows the opening spinner.
        XCTAssertNil(empty.activity)

        let noOwnSet = TlkStoryStripPlan.ringLook(set(me, stories: 5), isAccount: true, accountStoryCount: nil, uploadProgress: nil, isLoading: false)
        XCTAssertTrue(noOwnSet.showsAddBadge)

        let uploading = TlkStoryStripPlan.ringLook(set(me, stories: 0), isAccount: true, accountStoryCount: 0, uploadProgress: 0.4, isLoading: false)
        XCTAssertEqual(uploading.activity, .progress(0.4))
        XCTAssertFalse(uploading.showsAddBadge)

        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(alice), isAccount: false, accountStoryCount: nil, uploadProgress: nil, isLoading: true).activity, .loading)
        // An upload wins over opening.
        XCTAssertEqual(TlkStoryStripPlan.ringLook(set(alice), isAccount: false, accountStoryCount: nil, uploadProgress: 0.1, isLoading: true).activity, .progress(0.1))
    }

    // MARK: Ring outline

    func testRingOutlineMatchesTheOldOneElementForElement() {
        let center = CGPoint(x: 33.0, y: 33.0)
        let radius: CGFloat = 30.66 - 2.33 * 0.5
        let neighbours: [(CGPoint?, CGPoint?)] = [
            (nil, nil),
            (CGPoint(x: 33.0 - 20.0, y: 33.0), nil),
            (nil, CGPoint(x: 33.0 + 20.0, y: 33.0)),
            (CGPoint(x: 33.0 - 18.0, y: 34.0), CGPoint(x: 33.0 + 22.0, y: 31.0)),
            (CGPoint(x: 33.0 - 80.0, y: 33.0), CGPoint(x: 33.0 + 80.0, y: 33.0)),
        ]
        let counts: [(Int, Int)] = [(0, 0), (1, 0), (1, 1), (3, 0), (3, 1), (3, 3), (7, 4), (30, 12), (45, 20), (100, 100)]
        let fractions: [(CGFloat, CGFloat)] = [(0.0, 0.0), (1.0, 1.0), (0.5, 0.25), (1.0, 0.8)]
        var compared = 0
        for (left, right) in neighbours {
            for (total, unseen) in counts {
                for (segment, rotation) in fractions {
                    for isSeen in [false, true] {
                        let ours = TlkStoryRingShape.path(center: center, leftCenter: left, rightCenter: right, radius: radius, totalCount: total, unseenCount: unseen, isSeen: isSeen, segmentFraction: segment, rotationFraction: rotation)
                        let theirs = referenceRing(center: center, leftCenter: left, rightCenter: right, radius: radius, totalCount: total, unseenCount: unseen, isSeen: isSeen, segmentFraction: segment, rotationFraction: rotation)
                        XCTAssertEqual(pathElements(ours), pathElements(theirs), "total \(total) unseen \(unseen) seen \(isSeen) left \(String(describing: left)) right \(String(describing: right))")
                        compared += 1
                    }
                }
            }
        }
        XCTAssertEqual(compared, 400)
    }

    func testRingOutlineParts() {
        let center = CGPoint(x: 30.0, y: 30.0)
        // All seen: only the seen part draws, a whole circle.
        XCTAssertTrue(TlkStoryRingShape.path(center: center, leftCenter: nil, rightCenter: nil, radius: 29.0, totalCount: 1, unseenCount: 0, isSeen: false, segmentFraction: 1.0, rotationFraction: 1.0).isEmpty)
        let seen = TlkStoryRingShape.path(center: center, leftCenter: nil, rightCenter: nil, radius: 29.0, totalCount: 1, unseenCount: 0, isSeen: true, segmentFraction: 1.0, rotationFraction: 1.0)
        let box = seen.boundingBoxOfPath
        XCTAssertEqual(box.minX, 1.0, accuracy: 1e-6)
        XCTAssertEqual(box.minY, 1.0, accuracy: 1e-6)
        XCTAssertEqual(box.width, 58.0, accuracy: 1e-6)
        XCTAssertEqual(box.height, 58.0, accuracy: 1e-6)
        // All unseen: only the unseen part.
        XCTAssertTrue(TlkStoryRingShape.path(center: center, leftCenter: nil, rightCenter: nil, radius: 29.0, totalCount: 4, unseenCount: 4, isSeen: true, segmentFraction: 1.0, rotationFraction: 1.0).isEmpty)
        XCTAssertFalse(TlkStoryRingShape.path(center: center, leftCenter: nil, rightCenter: nil, radius: 29.0, totalCount: 4, unseenCount: 4, isSeen: false, segmentFraction: 1.0, rotationFraction: 1.0).isEmpty)
    }

    func testCirclesCross() {
        XCTAssertNil(TlkStoryRingShape.intersectionAngles(center: .zero, otherCenter: CGPoint(x: 50.0, y: 0.0), radius: 20.0))
        XCTAssertNil(TlkStoryRingShape.intersectionAngles(center: .zero, otherCenter: .zero, radius: 20.0))
        let angles = TlkStoryRingShape.intersectionAngles(center: .zero, otherCenter: CGPoint(x: 20.0, y: 0.0), radius: 20.0)
        XCTAssertNotNil(angles)
        if let angles {
            // Equal circles 20 apart cross at ±60°.
            XCTAssertEqual(abs(angles.first), CGFloat.pi / 3.0, accuracy: 1e-9)
            XCTAssertEqual(abs(angles.second), CGFloat.pi / 3.0, accuracy: 1e-9)
        }
    }

    // MARK: Viewer's progress bar

    func testSegmentsMatchTheOldStrip() {
        let widths: [CGFloat] = [0.0, 1.0, 100.0, 377.0, 393.0 - 16.0, 440.0 - 16.0]
        let counts = [1, 2, 3, 7, 30, 61, 200]
        var compared = 0
        for width in widths {
            for count in counts {
                for index in [0, 1, count / 2, count - 1] where index >= 0 && index < count {
                    for isSeeking in [false, true] {
                        for progress in [-0.5, 0.0, 0.37, 1.0, 2.0] {
                            let ours = TlkStorySegments(index: index, count: count, isSeeking: isSeeking).layout(width: width, currentProgress: progress, currentIsBuffering: true)
                            let theirs = referenceStrip(index: index, count: count, isSeeking: isSeeking, width: width, currentProgress: progress, currentIsBuffering: true)
                            XCTAssertEqual(ours.map { $0.index }, theirs.indices)
                            XCTAssertEqual(ours.map { $0.frame }, theirs.frames)
                            XCTAssertEqual(ours.map { $0.progress }, theirs.progress)
                            XCTAssertEqual(ours.map { $0.isBuffering }, theirs.buffering)
                            XCTAssertEqual(ours.map { $0.alpha }, theirs.alpha)
                            compared += 1
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(compared, 600)
    }

    func testSegmentsBasics() {
        XCTAssertEqual(TlkStorySegments(index: 0, count: 0, isSeeking: false).layout(width: 300.0, currentProgress: 0.5, currentIsBuffering: false), [])
        let three = TlkStorySegments(index: 1, count: 3, isSeeking: false).layout(width: 300.0, currentProgress: 0.5, currentIsBuffering: false)
        XCTAssertEqual(three.count, 3)
        XCTAssertEqual(three[0].frame, CGRect(x: 0.0, y: 0.0, width: 98.0, height: 2.0))
        XCTAssertEqual(three[1].frame, CGRect(x: 101.0, y: 0.0, width: 98.0, height: 2.0))
        XCTAssertEqual(three.map { $0.progress }, [1.0, 0.5, 0.0])
        XCTAssertEqual(three[1].fillFrame, CGRect(x: 0.0, y: 0.0, width: 49.0, height: 2.0))
        XCTAssertEqual(three[1].cornerRadius, 1.0)
        // Scrubbing: the current one, the whole width, 6 pt; the others hidden.
        let seeking = TlkStorySegments(index: 1, count: 3, isSeeking: true).layout(width: 300.0, currentProgress: 0.5, currentIsBuffering: false)
        XCTAssertEqual(seeking.map { $0.alpha }, [0.0, 1.0, 0.0])
        XCTAssertEqual(seeking[1].frame, CGRect(x: 0.0, y: 0.0, width: 300.0, height: 6.0))
        XCTAssertEqual(seeking[1].cornerRadius, 3.0)
    }

    func testManySegmentsScrollToTheCurrentOne() {
        // 200 stories in 377 pt: 2 pt segments, scrolled so the current one is in the middle.
        let layout = TlkStorySegments(index: 150, count: 200, isSeeking: false).layout(width: 377.0, currentProgress: 0.0, currentIsBuffering: false)
        guard let current = layout.first(where: { $0.index == 150 }) else {
            return XCTFail("the current segment is not shown")
        }
        XCTAssertEqual(current.frame.width, 2.0)
        XCTAssertLessThanOrEqual(abs(current.frame.midX - 377.0 * 0.5), 1.0)
        XCTAssertTrue(layout.allSatisfy { $0.frame.maxX >= 0.0 && $0.frame.minX < 377.0 })
    }

    func testShimmer() {
        XCTAssertEqual(TlkStorySegments.shimmerBandWidth(segmentWidth: 5.0), 10.0)
        XCTAssertEqual(TlkStorySegments.shimmerBandWidth(segmentWidth: 100.0), 60.0)
        XCTAssertEqual(TlkStorySegments.shimmerTravel(segmentWidth: 100.0), 220.0)
        let alphas = TlkStorySegments.shimmerStopAlphas()
        XCTAssertEqual(alphas.count, 7)
        XCTAssertEqual(alphas[0], 0.0)
        XCTAssertEqual(alphas[6], 0.0)
        XCTAssertEqual(alphas[3], 0.3 * sin(1.0), accuracy: 1e-12)
        XCTAssertEqual(alphas[1], alphas[5], accuracy: 1e-12)
    }

    // MARK: Viewer's moves

    func testTapZones() {
        XCTAssertEqual(TlkStoryNavigator.step(tapX: 0.0, width: 400.0), .previous)
        XCTAssertEqual(TlkStoryNavigator.step(tapX: 99.9, width: 400.0), .previous)
        XCTAssertEqual(TlkStoryNavigator.step(tapX: 100.0, width: 400.0), .next)
        XCTAssertEqual(TlkStoryNavigator.step(tapX: 399.0, width: 400.0), .next)
    }

    func testForwardMoves() {
        let middle = TlkStoryPosition(hasPreviousStory: true, hasNextStory: true, index: 1, count: 3, hasPreviousAuthor: true, hasNextAuthor: true)
        XCTAssertEqual(TlkStoryNavigator.move(.next, from: middle, hasBackAction: false, secondsSinceArmed: nil), .story(.next))

        let lastWithNextAuthor = TlkStoryPosition(hasPreviousStory: true, hasNextStory: false, index: 2, count: 3, hasPreviousAuthor: false, hasNextAuthor: true)
        XCTAssertEqual(TlkStoryNavigator.move(.next, from: lastWithNextAuthor, hasBackAction: false, secondsSinceArmed: nil), .nextAuthor)

        let lastOfAll = TlkStoryPosition(hasPreviousStory: true, hasNextStory: false, index: 2, count: 3, hasPreviousAuthor: true, hasNextAuthor: false)
        XCTAssertEqual(TlkStoryNavigator.move(.next, from: lastOfAll, hasBackAction: true, secondsSinceArmed: nil), .close)

        let unknownPlace = TlkStoryPosition(hasPreviousStory: false, hasNextStory: false, index: nil, count: 0, hasPreviousAuthor: false, hasNextAuthor: false)
        XCTAssertEqual(TlkStoryNavigator.move(.next, from: unknownPlace, hasBackAction: false, secondsSinceArmed: nil), .close)

        // The next story is not loaded yet but the author has more: wait.
        let notLoaded = TlkStoryPosition(hasPreviousStory: true, hasNextStory: false, index: 1, count: 3, hasPreviousAuthor: false, hasNextAuthor: true)
        XCTAssertEqual(TlkStoryNavigator.move(.next, from: notLoaded, hasBackAction: false, secondsSinceArmed: nil), .wait)
    }

    func testBackwardMoves() {
        let middle = TlkStoryPosition(hasPreviousStory: true, hasNextStory: true, index: 1, count: 3, hasPreviousAuthor: true, hasNextAuthor: true)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: middle, hasBackAction: true, secondsSinceArmed: 0.1), .story(.previous))

        let firstWithPreviousAuthor = TlkStoryPosition(hasPreviousStory: false, hasNextStory: true, index: 0, count: 3, hasPreviousAuthor: true, hasNextAuthor: false)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: firstWithPreviousAuthor, hasBackAction: false, secondsSinceArmed: nil), .previousAuthor)

        let firstOfAll = TlkStoryPosition(hasPreviousStory: false, hasNextStory: true, index: 0, count: 3, hasPreviousAuthor: false, hasNextAuthor: true)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: firstOfAll, hasBackAction: false, secondsSinceArmed: nil), .restart)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: firstOfAll, hasBackAction: true, secondsSinceArmed: nil), .restartArmingLeave)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: firstOfAll, hasBackAction: true, secondsSinceArmed: 0.5), .leave)
        XCTAssertEqual(TlkStoryNavigator.move(.previous, from: firstOfAll, hasBackAction: true, secondsSinceArmed: 1.0), .restartArmingLeave)
    }

    // MARK: Row grid

    func testGridMatchesTheOldRow() {
        // One avatar: centred between the insets.
        let one = TlkStoryStripLayout(containerSize: CGSize(width: 390.0, height: 94.0), listLeftInset: 0.0, listRightInset: 0.0, itemCount: 1)
        XCTAssertEqual(one.frame(at: 0), CGRect(x: -4.0 + floor((390.0 + 8.0 - 60.0) * 0.5), y: 16.0, width: 60.0, height: 77.0))

        // Three avatars that fit: even gaps (at most 100), centred.
        let three = TlkStoryStripLayout(containerSize: CGSize(width: 390.0, height: 94.0), listLeftInset: 0.0, listRightInset: 0.0, itemCount: 3)
        let gap: CGFloat = min(100.0, floor((398.0 - 180.0) / 4.0))
        let content: CGFloat = 180.0 + gap * 2.0
        XCTAssertEqual(three.frame(at: 0).minX, floor((390.0 - content) * 0.5))
        XCTAssertEqual(three.frame(at: 1).minX - three.frame(at: 0).minX, 60.0 + gap)

        // A long row scrolls from the leading inset at the base spacing.
        let long = TlkStoryStripLayout(containerSize: CGSize(width: 390.0, height: 94.0), listLeftInset: 0.0, listRightInset: 0.0, itemCount: 12)
        XCTAssertEqual(long.itemSpacing, 14.0)
        XCTAssertEqual(long.frame(at: 2), CGRect(x: -4.0 + 74.0 * 2.0, y: 16.0, width: 60.0, height: 77.0))
        XCTAssertEqual(long.contentSize.width, -8.0 + 12.0 * 60.0 + 11.0 * 14.0)
    }

    func testScrollingSpacingAvoidsASliver() {
        // Five avatars fit exactly and the sixth's ring would peek in: the spacing grows.
        let leading: CGFloat = 12.0
        let width = leading + 5.0 * 74.0 + 1.0
        let spacing = TlkStoryStripLayout.scrollingSpacing(containerWidth: width, leadingInset: leading, itemWidth: 60.0, baseSpacing: 14.0, itemCount: 8)
        XCTAssertGreaterThan(spacing, 14.0)
        // A comfortable peek keeps the designed spacing.
        XCTAssertEqual(TlkStoryStripLayout.scrollingSpacing(containerWidth: leading + 5.0 * 74.0 + 30.0, leadingInset: leading, itemWidth: 60.0, baseSpacing: 14.0, itemCount: 8), 14.0)
        // Too few to scroll past the cut: designed spacing.
        XCTAssertEqual(TlkStoryStripLayout.scrollingSpacing(containerWidth: width, leadingInset: leading, itemWidth: 60.0, baseSpacing: 14.0, itemCount: 5), 14.0)
    }

    // MARK: Switch

    func testSwitchIsOffUnlessAsked() {
        XCTAssertFalse(TlkStorySwitch.isOn(environment: [:], storedValue: nil))
        XCTAssertTrue(TlkStorySwitch.isOn(environment: ["TLK_STORY": "1"], storedValue: nil))
        XCTAssertFalse(TlkStorySwitch.isOn(environment: ["TLK_STORY": "0"], storedValue: true))
        XCTAssertTrue(TlkStorySwitch.isOn(environment: [:], storedValue: true))
        XCTAssertFalse(TlkStorySwitch.isOn(environment: [:], storedValue: "yes"))
    }
}
