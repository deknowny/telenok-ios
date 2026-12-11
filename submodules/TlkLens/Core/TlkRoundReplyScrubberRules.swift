import CoreGraphics
import Foundation

/// The story's trim scrubber under the round video reply, the `forStory` branch of the stock
/// (telenok-main 4586e98de3: submodules/LegacyComponents/Sources/TGVideoMessageScrubber.m, TGVideoMessageTrimView.m,
/// TGVideoMessageScrubberThumbnailView.m, the thumbnails of TGVideoCameraPipeline.m and the `videoScrubber*` data
/// source of TGVideoMessageCaptureController.m). Every value is the stock's literal (owner hub 15568), the arithmetic
/// is the stock's — including its offsets (a trim frame of the full width reads −4/+4 points past the ends, the getters
/// clamp) — so the scrubber trims to the same times.
public enum TlkRoundReplyScrubberRules {
    // MARK: - Geometry (TGVideoMessageScrubber.m)

    /// `_forStory ? 40.0 : 33.0` everywhere in the scrubber and the trim view.
    public static let height: CGFloat = 40.0
    /// `self.layer.cornerRadius = 16.0f` with `clipsToBounds` (:77-78).
    public static let cornerRadius: CGFloat = 16.0
    /// The mask images over the thumbnails' ends: 16 wide (VideoMessageScrubberLeftMask@3x is 48 px), 40 high for a
    /// story (:317-320, :926-927).
    public static let maskWidth: CGFloat = 16.0
    /// The trim handles: 16 wide while trimming is allowed (TGVideoMessageTrimView.m layoutSubviews; the story always
    /// trims).
    public static let handleWidth: CGFloat = 16.0
    /// The handle image: a half-ellipse (`CGRect(0, 0, 32, 40)`) in the button colour with a 1.666 × 9 bar at x = 8,
    /// corner radius 0.833, centred vertically, in the icon colour (:336-346).
    public static let handleBarRect = CGRect(x: 8.0, y: (40.0 - 9.0) / 2.0, width: 1.666, height: 9.0)
    public static let handleBarCornerRadius: CGFloat = 0.833
    /// The curtains over the cut parts: the palette's background at alpha 0.8 (:314-315).
    public static let curtainAlpha: CGFloat = 0.8
    /// `TGVideoScrubberMinimumTrimDuration` (:16).
    public static let minimumTrimDuration: Double = 1.0
    /// `TGVideoScrubberTrimRectEpsilon` (:17): a trim within 3 points of an end snaps to it when the drag ends.
    public static let trimRectEpsilon: CGFloat = 3.0
    /// The trim frame's handles cover 12 points of the time line on either side (:864-865, :218, :264).
    public static let handleTimeInset: CGFloat = 12.0

    /// `UIControl+HitTestEdgeInsets`: the touch area grows by these (top, left, bottom, right).
    public struct Outsets: Equatable, Sendable {
        public let top: CGFloat
        public let left: CGFloat
        public let bottom: CGFloat
        public let right: CGFloat

        public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
            self.top = top
            self.left = left
            self.bottom = bottom
            self.right = right
        }

        public func contains(_ point: CGPoint, in bounds: CGRect) -> Bool {
            let rect = CGRect(x: bounds.minX - self.left, y: bounds.minY - self.top, width: bounds.width + self.left + self.right, height: bounds.height + self.top + self.bottom)
            return rect.contains(point)
        }
    }

    /// `_wrapperView.hitTestEdgeInsets = UIEdgeInsetsMake(-5, -10, -5, -10)` (:83).
    public static let wrapperOutsets = Outsets(top: 5.0, left: 10.0, bottom: 5.0, right: 10.0)
    /// TGVideoMessageTrimView `hitTestEdgeInsets = UIEdgeInsetsMake(-5, -25, -5, -25)`.
    public static let trimViewOutsets = Outsets(top: 5.0, left: 25.0, bottom: 5.0, right: 25.0)
    /// The left handle: `UIEdgeInsetsMake(-5, -25, -5, -10)`; the right one mirrors it.
    public static let leftHandleOutsets = Outsets(top: 5.0, left: 25.0, bottom: 5.0, right: 10.0)
    public static let rightHandleOutsets = Outsets(top: 5.0, left: 10.0, bottom: 5.0, right: 25.0)
    /// The handles' long press starts editing after 0.1 s (TGVideoMessageTrimView.m).
    public static let handlePressDuration: Double = 0.1

    /// `_scrubbingRect` with trimming allowed (:784-801): 16 in from either side.
    public static func scrubbingRect(width: CGFloat) -> CGRect {
        return CGRect(x: 16.0, y: 0.0, width: width - 16.0 * 2.0, height: height)
    }

    /// `_trimStartPosition:trimEndPosition:forTrimFrame:duration:` (:857-866).
    public static func trimPositions(trimFrame: CGRect, width: CGFloat, duration: Double) -> (start: Double, end: Double) {
        let trimRect = scrubbingRect(width: width)
        let start = Double((trimFrame.minX + handleTimeInset - trimRect.origin.x) / trimRect.width) * duration
        let end = Double((trimFrame.maxX - handleTimeInset - trimRect.origin.x) / trimRect.width) * duration
        return (start, end)
    }

    /// `_trimFrameForStartPosition:endPosition:duration:` (:868-878).
    public static func trimFrame(start: Double, end: Double, duration: Double, width: CGFloat) -> CGRect {
        let trimRect = scrubbingRect(width: width)
        let normalScrubbingRect = scrubbingRect(width: width)
        let minX = CGFloat(start) * trimRect.width / CGFloat(duration) + trimRect.origin.x - normalScrubbingRect.origin.x
        let maxX = CGFloat(end) * trimRect.width / CGFloat(duration) + trimRect.origin.x + normalScrubbingRect.origin.x
        return CGRect(x: minX, y: 0.0, width: maxX - minX, height: height)
    }

    /// `_layoutTrimView` (:880-896): no duration yet — the wrapper's bounds.
    public static func layoutTrimFrame(start: Double, end: Double, duration: Double, width: CGFloat) -> CGRect {
        if duration > Double.ulpOfOne {
            return trimFrame(start: start, end: end, duration: duration, width: width)
        }
        return CGRect(x: 0.0, y: 0.0, width: width, height: height)
    }

    /// A handle move: the new trim frame and its times, or nil when it would leave less than a second
    /// (`startHandleMoved` :173-223, `endHandleMoved` :224-269; `maximumLength` is never set for a video message).
    public struct Move: Equatable, Sendable {
        public let frame: CGRect
        public let start: Double
        public let end: Double
    }

    public static func movedStart(trimFrame: CGRect, translationX: CGFloat, width: CGFloat, duration: Double) -> Move? {
        let availableTrimRect = scrubbingRect(width: width)
        let normalScrubbingRect = scrubbingRect(width: width)
        let originX = max(0.0, trimFrame.minX + translationX)
        let delta = originX - trimFrame.minX
        let maxWidth = availableTrimRect.width + normalScrubbingRect.origin.x * 2.0 - originX
        let rect = CGRect(x: originX, y: trimFrame.minY, width: min(maxWidth, trimFrame.width - delta), height: trimFrame.height)
        let positions = trimPositions(trimFrame: rect, width: width, duration: duration)
        if positions.end - positions.start < minimumTrimDuration {
            return nil
        }
        return Move(frame: rect, start: positions.start, end: positions.end)
    }

    public static func movedEnd(trimFrame: CGRect, translationX: CGFloat, width: CGFloat, duration: Double) -> Move? {
        let availableTrimRect = scrubbingRect(width: width)
        let normalScrubbingRect = scrubbingRect(width: width)
        let localOriginX = trimFrame.minX - availableTrimRect.origin.x + normalScrubbingRect.origin.x
        let maxWidth = availableTrimRect.width + normalScrubbingRect.origin.x * 2.0 - localOriginX
        let rect = CGRect(x: trimFrame.minX, y: trimFrame.minY, width: min(maxWidth, trimFrame.width + translationX), height: trimFrame.height)
        let positions = trimPositions(trimFrame: rect, width: width, duration: duration)
        if positions.end - positions.start < minimumTrimDuration {
            return nil
        }
        return Move(frame: rect, start: positions.start, end: positions.end)
    }

    /// The drag ended (`didEndEditing` :125-172): a trim within 3 points of an end snaps to it.
    public static func snappedTrimFrame(_ trimFrame: CGRect, width: CGFloat) -> CGRect {
        var newTrimRect = trimFrame
        let trimRect = scrubbingRect(width: width)
        let normalScrubbingRect = scrubbingRect(width: width)
        let maxWidth = trimRect.width + normalScrubbingRect.origin.x * 2.0

        let leftmostPosition = trimRect.origin.x - normalScrubbingRect.origin.x
        if newTrimRect.minX < leftmostPosition + trimRectEpsilon {
            let delta = leftmostPosition - newTrimRect.minX
            newTrimRect.origin.x += delta
            newTrimRect.size.width = min(maxWidth, newTrimRect.width - delta)
        }

        let rightmostPosition = maxWidth
        if newTrimRect.maxX > maxWidth - trimRectEpsilon {
            let delta = rightmostPosition - newTrimRect.maxX
            newTrimRect.size.width = min(maxWidth, newTrimRect.width + delta)
        }
        return newTrimRect
    }

    /// `_layoutTrimCurtainViews` (:898-913).
    public static func curtainFrames(trimFrame: CGRect, width: CGFloat) -> (left: CGRect, right: CGRect) {
        let scrubbingRect = scrubbingRect(width: width)
        let normalScrubbingRect = scrubbingRect
        let left = CGRect(x: scrubbingRect.origin.x - 16.0, y: 0.0, width: trimFrame.minX - scrubbingRect.origin.x + normalScrubbingRect.origin.x + 16.0, height: height)
        let right = CGRect(x: trimFrame.maxX - 16.0, y: 0.0, width: scrubbingRect.origin.x + scrubbingRect.width - trimFrame.maxX - scrubbingRect.origin.x + normalScrubbingRect.origin.x + 32.0, height: height)
        return (left, right)
    }

    /// The getters (:816-819, :834-837).
    public static func clampedStart(_ value: Double) -> Double {
        return max(0.0, value)
    }

    public static func clampedEnd(_ value: Double, duration: Double) -> Double {
        return min(duration, value)
    }

    // MARK: - Thumbnails

    /// A thumbnail is a 40 × 40 square (`_thumbnailSizeWithAspectRatio:` :488-492).
    public static let thumbnailSide: CGFloat = 40.0
    /// The pipeline stored 66 × 66 px thumbnails cut from the frame's centre square (TGVideoCameraPipeline.m :610-654).
    public static let thumbnailPixelSide: Int = 66
    /// The stripe on each thumbnail's right edge: black at 0.3, `1 − TGRetinaPixel` wide (0.5 on a retina screen).
    public static let thumbnailStripeAlpha: CGFloat = 0.3
    public static func thumbnailStripeThickness(screenScale: CGFloat) -> CGFloat {
        return 1.0 - (screenScale > 1.0 ? 0.5 : 0.0)
    }
    /// A summary swap fades the old snapshot out in 0.3 s (:470).
    public static let thumbnailSnapshotFade: Double = 0.3
    /// The camera frame rate the pipeline stored thumbnails at.
    public static let pipelineFrameInterval: Double = 1.0 / 30.0

    /// `NSInteger thumbnailCount = CGCeil(width / 40)` (:374).
    public static func thumbnailCount(width: CGFloat) -> Int {
        return Int(ceil(width / thumbnailSide))
    }

    /// `videoScrubber:evenlySpacedTimestamps:startingAt:endingAt:` (TGVideoMessageCaptureController.m :1515-1534).
    public static func evenlySpacedTimestamps(count: Int, start: Double, end: Double, duration: Double) -> [Double] {
        if end < start || count == 0 {
            return []
        }
        let endTimestamp = end > duration ? duration : end
        let interval = (endTimestamp - start) / Double(count)
        return (0 ..< count).map { start + Double($0) * interval }
    }

    /// `_layoutSummaryThumbnailViews` (:494-507): the row is centred.
    public static func thumbnailFrames(count: Int, width: CGFloat) -> [CGRect] {
        let totalWidth = thumbnailSide * CGFloat(count)
        let originX = (width - totalWidth) / 2.0
        return (0 ..< count).map { CGRect(x: originX + thumbnailSide * CGFloat($0), y: 0.0, width: thumbnailSide, height: thumbnailSide) }
    }

    /// The pipeline's thumbnails while recording (TGVideoCameraPipeline.m :524-543): the first frame under key 0; then a
    /// frame whenever `max(0.1, previous / 10)` passed since the previous stored one, stored under the PREVIOUS one's
    /// relative time (the stock's lag, kept: the key is what the scrubber matches, `frameTime` is the frame shown).
    public struct StoredThumbnail: Equatable, Sendable {
        public let key: Double
        public let frameTime: Double
    }

    public static func storedThumbnails(duration: Double, frameInterval: Double = pipelineFrameInterval) -> [StoredThumbnail] {
        var result: [StoredThumbnail] = []
        if duration < 0.0 || frameInterval <= 0.0 {
            return result
        }
        // Timestamps are camera clock values; a tolerance of 1e-9 stands for their exact 1/30 s steps.
        let tolerance = 1e-9
        var previous = 0.0
        var frame = 0
        while true {
            let time = Double(frame) * frameInterval
            if time > duration + tolerance {
                break
            }
            if frame == 0 {
                result.append(StoredThumbnail(key: 0.0, frameTime: 0.0))
            } else {
                let relative = previous
                let interval = max(0.1, relative / 10.0)
                if time - previous >= interval - tolerance {
                    result.append(StoredThumbnail(key: relative, frameTime: time))
                    previous = time
                }
            }
            frame += 1
        }
        // A dictionary keyed by time: a repeated key keeps the last frame.
        var unique: [Double: Double] = [:]
        for item in result {
            unique[item.key] = item.frameTime
        }
        return unique.keys.sorted().map { StoredThumbnail(key: $0, frameTime: unique[$0]!) }
    }

    /// `thumbnailsForTimestamps:` with `closestTimestampForTimestamp:` (:1536-1577), literally: the search starts at
    /// index 1 and moves on; a request past the stored list gets nothing (the stock then never showed the scrubber).
    public static func closestKeys(for timestamps: [Double], in sortedKeys: [Double]) -> [Double] {
        var result: [Double] = []
        var index = 1
        for timestamp in timestamps {
            var start = index
            while true {
                if start >= sortedKeys.count {
                    break
                }
                let left = sortedKeys[start - 1]
                let right = sortedKeys[start]
                if abs(left - timestamp) < abs(right - timestamp) {
                    index = start
                    result.append(left)
                    break
                }
                if start == sortedKeys.count - 1 {
                    index = start
                    result.append(right)
                    break
                }
                start += 1
            }
        }
        return result
    }

    /// The scrubber appears only once every requested thumbnail arrived (:450-462, :1592-1595).
    public static func allThumbnailsArrived(requested: Int, arrived: Int) -> Bool {
        return requested > 0 && arrived == requested
    }
}
