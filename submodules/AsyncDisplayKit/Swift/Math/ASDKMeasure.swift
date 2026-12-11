import Foundation
import CoreGraphics

// AsyncDisplayKit in Swift (OD-352, group 13): a node's measurement arithmetic and its measurement cache, on Core
// Graphics only so it runs as a Mac host test. Replaced: submodules/AsyncDisplayKit/Source/ASMeasureMath.h and
// Source/ASDisplayNodeLayout.h at telenok-uniq2 3b0db125de (their stock: ASDimension.mm, ASLayout.mm,
// ASDisplayNodeLayout.h at telenok-main 591d0d8f40).

/// A min/max size a node is measured within (ASDimension.h's ASSizeRange).
public struct TKRSizeRange: Sendable {
    public var min: CGSize
    public var max: CGSize

    public init(min: CGSize, max: CGSize) {
        self.min = min
        self.max = max
    }

    /// ASSizeRangeMake(exactSize).
    public init(exactSize: CGSize) {
        self.min = exactSize
        self.max = exactSize
    }

    public static let zero = TKRSizeRange(min: .zero, max: .zero)

    /// ASSizeRangeEqualToSizeRange: plain `==` on each side (a NaN side is never equal).
    public func isEqual(to other: TKRSizeRange) -> Bool {
        return min.width == other.min.width && min.height == other.min.height
            && max.width == other.max.width && max.height == other.max.height
    }
}

extension TKRMath {
    /// Foundation's MIN and MAX as the stock's .mm files expanded them (NSObjCRuntime.h): with a NaN they answer
    /// differently from Swift's min/max, so they are spelled out.
    public static func foundationMin(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
        return (a < b) ? a : b
    }

    public static func foundationMax(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
        return (a < b) ? b : a
    }

    /// ASPointsValidForSize: the stock wants YGUndefined (10E20) to be invalid, so the bound is 10 000 000.
    public static func pointsValidForSize(_ points: CGFloat) -> Bool {
        return (points.isNormal || points == 0.0) && points >= 0.0 && points < 10000000.0
    }

    /// ASIsCGSizeValidForSize.
    public static func sizeValidForSize(_ size: CGSize) -> Bool {
        return pointsValidForSize(size.width) && pointsValidForSize(size.height)
    }

    /// ASIsCGPositionValidForLayout.
    public static func positionValidForLayout(_ point: CGPoint) -> Bool {
        return positionPointsValidForLayout(point.x) && positionPointsValidForLayout(point.y)
    }

    /// ASSizeRangeClamp.
    public static func clamp(_ sizeRange: TKRSizeRange, _ size: CGSize) -> CGSize {
        return CGSize(width: foundationMax(sizeRange.min.width, foundationMin(sizeRange.max.width, size.width)),
                      height: foundationMax(sizeRange.min.height, foundationMin(sizeRange.max.height, size.height)))
    }

    /// One axis of ASDimension.mm's _Range::intersect: if the ranges do not overlap, the first one "wins" with the
    /// single point of its own closest to the other.
    public static func intersectAxis(min: CGFloat, max: CGFloat, otherMin: CGFloat, otherMax: CGFloat) -> (min: CGFloat, max: CGFloat) {
        let newMin = foundationMax(min, otherMin)
        let newMax = foundationMin(max, otherMax)
        if newMin <= newMax {
            return (newMin, newMax)
        } else if min < otherMin {
            return (max, max)
        } else {
            return (min, min)
        }
    }

    /// The range a node is measured in: the asked range intersected with the node's style size. No node sets a
    /// style, so the style size is the stock's default (every dimension auto), which ASLayoutElementSizeResolve
    /// resolves to {0, 0}–{inf, inf} whatever the parent size.
    public static func resolvedForAutoStyle(_ constrainedSize: TKRSizeRange) -> TKRSizeRange {
        let width = intersectAxis(min: constrainedSize.min.width, max: constrainedSize.max.width, otherMin: 0.0, otherMax: CGFloat.infinity)
        let height = intersectAxis(min: constrainedSize.min.height, max: constrainedSize.max.height, otherMin: 0.0, otherMax: CGFloat.infinity)
        return TKRSizeRange(min: CGSize(width: width.min, height: height.min), max: CGSize(width: width.max, height: height.max))
    }

    /// The size an ASLayout stored for a measured size: an invalid size becomes zero, a valid one is ceiled by
    /// `ceilPixel` (ASCeilPixelValue in the app).
    public static func layoutSizeNormalized(_ size: CGSize, ceilPixel: (CGFloat) -> CGFloat) -> CGSize {
        if !sizeValidForSize(size) {
            return .zero
        }
        return CGSize(width: ceilPixel(size.width), height: ceilPixel(size.height))
    }

    /// What -calculateSizeThatFits:'s answer becomes: clamped to the resolved range and normalized.
    public static func measuredSize(_ resolvedRange: TKRSizeRange, _ calculated: CGSize, ceilPixel: (CGFloat) -> CGFloat) -> CGSize {
        return layoutSizeNormalized(clamp(resolvedRange, calculated), ceilPixel: ceilPixel)
    }
}

/// A node's measurement: the size it measured to, the range and parent size it was asked for and the layout version
/// it was taken at (TKDisplayNode's layout version).
public struct TKRDisplayNodeLayout: Sendable {
    public var hasLayout: Bool
    public var size: CGSize
    public var constrainedSize: TKRSizeRange
    public var parentSize: CGSize
    public var requestedLayoutFromAbove: Bool
    public var version: UInt

    public init(size: CGSize, constrainedSize: TKRSizeRange, parentSize: CGSize, version: UInt) {
        self.hasLayout = true
        self.size = size
        self.constrainedSize = constrainedSize
        self.parentSize = parentSize
        self.requestedLayoutFromAbove = false
        self.version = version
    }

    /// A measurement without a size; dirty.
    public init() {
        self.hasLayout = false
        self.size = .zero
        self.constrainedSize = .zero
        self.parentSize = .zero
        self.requestedLayoutFromAbove = false
        self.version = 0
    }

    /// Valid for a given version.
    public func isValid(_ version: UInt) -> Bool {
        return hasLayout && self.version >= version
    }

    /// Valid for a given constrained size, parent size and version.
    public func isValid(_ constrainedSize: TKRSizeRange, _ parentSize: CGSize, _ version: UInt) -> Bool {
        return isValid(version)
            && self.parentSize.width == parentSize.width && self.parentSize.height == parentSize.height
            && self.constrainedSize.isEqual(to: constrainedSize)
    }

    public mutating func clear() {
        hasLayout = false
        size = .zero
    }
}
