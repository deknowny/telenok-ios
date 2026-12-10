import Foundation
import CoreGraphics

/// The progress bar along the top of the story viewer: one rounded segment per story of the author (or of the day),
/// the watched ones full, the current one filling up, the rest empty. When there are more than fit, the bar scrolls so
/// the current segment stays near the middle. While a video is scrubbed only the current segment shows, as a thick bar
/// across the whole width.
public struct TlkStorySegments: Equatable, Sendable {
    public static let spacing: CGFloat = 3.0
    public static let height: CGFloat = 2.0
    public static let minimumWidth: CGFloat = 2.0
    /// The height of the bar while a video is scrubbed.
    public static let seekingHeight: CGFloat = 6.0
    /// How many segments past the visible ones are still laid out (they show as the bar scrolls).
    public static let overflowCount = 10
    /// The track's and the fill's whiteness.
    public static let trackAlpha: CGFloat = 0.5
    public static let fillAlpha: CGFloat = 1.0

    public struct Segment: Equatable, Sendable {
        public let index: Int
        public let frame: CGRect
        /// 0…1: how much of the segment is filled.
        public let progress: CGFloat
        /// The buffering shimmer runs over it.
        public let isBuffering: Bool
        public let alpha: CGFloat

        public init(index: Int, frame: CGRect, progress: CGFloat, isBuffering: Bool, alpha: CGFloat) {
            self.index = index
            self.frame = frame
            self.progress = progress
            self.isBuffering = isBuffering
            self.alpha = alpha
        }

        public var cornerRadius: CGFloat {
            return self.frame.height * 0.5
        }

        /// The filled part, in the segment's own coordinates.
        public var fillFrame: CGRect {
            return CGRect(origin: CGPoint(), size: CGSize(width: self.progress * self.frame.width, height: self.frame.height))
        }
    }

    public let index: Int
    public let count: Int
    public let isSeeking: Bool

    public init(index: Int, count: Int, isSeeking: Bool) {
        self.index = index
        self.count = count
        self.isSeeking = isSeeking
    }

    /// The segments that show in a bar `width` wide (left to right), with the current one at `currentProgress`.
    public func layout(width: CGFloat, currentProgress: Double, currentIsBuffering: Bool) -> [Segment] {
        if self.count == 0 {
            return []
        }
        let spacing = TlkStorySegments.spacing
        let idealWidth: CGFloat = (width - CGFloat(self.count - 1) * spacing) / CGFloat(self.count)
        let itemWidth: CGFloat = idealWidth < TlkStorySegments.minimumWidth ? TlkStorySegments.minimumWidth : idealWidth

        var totalWidth: CGFloat = CGFloat(self.count) * itemWidth + CGFloat(self.count - 1) * spacing
        if totalWidth > width && totalWidth <= width + 1.0 {
            totalWidth = width
        }

        let focusedFrame = CGRect(origin: CGPoint(x: CGFloat(self.index) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: TlkStorySegments.height))
        var offset: CGFloat = floor(focusedFrame.midX - width * 0.5)
        if offset > totalWidth - width {
            offset = totalWidth - width
        }
        if offset < 0.0 {
            offset = 0.0
        }

        let visibleCount = Int(ceil((width + spacing) / (itemWidth + spacing)))
        var result: [Segment] = []
        for i in (self.index - visibleCount) ... (self.index + visibleCount + TlkStorySegments.overflowCount) {
            if i < 0 || i >= self.count {
                continue
            }
            var frame = CGRect(origin: CGPoint(x: -offset + CGFloat(i) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: TlkStorySegments.height))
            if self.isSeeking {
                frame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: TlkStorySegments.seekingHeight))
            }
            if frame.maxX < 0.0 || frame.minX >= width {
                continue
            }

            let progress: CGFloat
            var isBuffering = false
            if i < self.index {
                progress = 1.0
            } else if i == self.index {
                progress = CGFloat(max(0.0, min(1.0, currentProgress)))
                isBuffering = currentIsBuffering
            } else {
                progress = 0.0
            }
            let alpha: CGFloat = !self.isSeeking || i == self.index ? 1.0 : 0.0
            result.append(Segment(index: i, frame: frame, progress: progress, isBuffering: isBuffering, alpha: alpha))
        }
        return result
    }

    /// The buffering shimmer: a soft white band `bandWidth` wide that runs from just before a segment's left edge to
    /// just past its right edge (`travel`) every `shimmerDuration` seconds.
    public static let shimmerDuration: Double = 0.6
    public static let shimmerStopCount = 7
    public static let shimmerPeakAlpha: CGFloat = 0.3

    public static func shimmerBandWidth(segmentWidth: CGFloat) -> CGFloat {
        return floor(max(10.0, segmentWidth * 0.6))
    }

    public static func shimmerTravel(segmentWidth: CGFloat) -> CGFloat {
        return segmentWidth + self.shimmerBandWidth(segmentWidth: segmentWidth) * 2.0
    }

    /// The band's whiteness at its stops, left to right: clear at the edges, brightest in the middle.
    public static func shimmerStopAlphas() -> [CGFloat] {
        return (0 ..< self.shimmerStopCount).map { index -> CGFloat in
            let t = CGFloat(index) / CGFloat(self.shimmerStopCount - 1)
            let fraction: CGFloat = 1.0 - max(0.0, min(1.0, abs(0.5 - t) / 0.5))
            return self.shimmerPeakAlpha * sin(fraction)
        }
    }

    /// How long the shimmer takes to fade out when buffering ends.
    public static let shimmerFadeOutDuration: Double = 0.2
}
