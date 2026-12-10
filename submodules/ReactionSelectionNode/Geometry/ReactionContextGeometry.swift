import Foundation
import CoreGraphics

/// The horizontal insets a reaction bar keeps from the screen edges. A bar lined up with its anchor's leading edge (a
/// lifted message's card, bubble-free mode) may come as close to the edges as the anchor itself; its right edge keeps
/// master's extra right inset (iPhone Duo's side strip). Everything else is master's.
public func reactionContextBarInsets(sideInset: CGFloat, rightSideInset: CGFloat, anchorMinX: CGFloat, alignsToAnchorLeadingEdge: Bool, forceTailToRight: Bool) -> (left: CGFloat, right: CGFloat) {
    if !alignsToAnchorLeadingEdge || forceTailToRight {
        return (sideInset, rightSideInset)
    }
    let leadingInset = min(sideInset, max(0.0, anchorMinX))
    return (leadingInset, min(rightSideInset, leadingInset + (rightSideInset - sideInset)))
}

/// Master's clamp of the bar's x between the insets: left, then right, then left again.
public func reactionContextClampedBarX(x: CGFloat, width: CGFloat, containerWidth: CGFloat, leftInset: CGFloat, rightInset: CGFloat) -> CGFloat {
    var x = max(leftInset, x)
    x = min(containerWidth - width - rightInset, x)
    if x + width > containerWidth - rightInset {
        x = containerWidth - rightInset - width
    }
    if x < leftInset {
        x = leftInset
    }
    return x
}

/// Where the tail of a bar lined up with a card hangs: beside the card, past its trailing edge, when the bar reaches that
/// far (the tail would otherwise cover the card's corner). Nil when it does not.
public func reactionContextTailBesideAnchor(anchorRect: CGRect, barMaxX: CGFloat, largeCircleSize: CGFloat) -> CGFloat? {
    let tail = anchorRect.maxX + 4.0 + largeCircleSize / 2.0
    if tail <= barMaxX - 46.0 / 2.0 {
        return tail
    }
    return nil
}

/// The width a bar lined up with a card has: from the card's left edge to a margin mirrored on the right.
public func reactionContextAvailableWidth(containerWidth: CGFloat, anchorMinX: CGFloat, sideInset: CGFloat, rightInset: CGFloat) -> CGFloat {
    let anchorX = max(0.0, anchorMinX)
    return containerWidth - anchorX - min(11.0 + sideInset, anchorX) - rightInset
}

/// The item size that keeps a bar's item count in the width it has; nil when the bar already fits.
public func reactionContextShrunkItemSize(visibleContentWidth: CGFloat, availableWidth: CGFloat, visibleItemCount: CGFloat, itemSpacing: CGFloat, sideInset: CGFloat) -> CGFloat? {
    guard visibleItemCount > 0.0, visibleContentWidth > availableWidth else {
        return nil
    }
    return floor((availableWidth - (visibleItemCount - 1.0) * itemSpacing - sideInset * 2.0) / visibleItemCount)
}

/// What the reaction panel's background covers: the panel with a 10pt margin, and the tail's circles below it. Hidden
/// circles (`displayTail` false) keep the height they give it but do not widen it: the tail's anchor can lie well past
/// the panel's end (a story's input row, which it points to, is wider than iPhone Duo's landscape card), and the glass
/// then reached out to it, past the reactions and the story. Circles under the panel give the same bounds either way.
public func reactionContextBackgroundContentBounds(backgroundFrame: CGRect, largeCircleFrame: CGRect, smallCircleFrame: CGRect, displayTail: Bool) -> CGRect {
    let panelBounds = backgroundFrame.insetBy(dx: -10.0, dy: -10.0)
    let bounds = panelBounds.union(largeCircleFrame).union(smallCircleFrame)
    if displayTail {
        return bounds
    }
    return CGRect(x: panelBounds.minX, y: bounds.minY, width: panelBounds.width, height: bounds.height)
}

/// Where a chosen reaction flies to, in the reaction bar's coordinates: the target button's converted rect when it is
/// a finite rect, otherwise the reaction's own rect (it then expands in place). A target view caught mid-layout or
/// under a non-invertible transform converts to an infinite or NaN rect, and the effect node framed from it tripped
/// TKDisplayNode's invalid-frame assertion, an NSException in the dev build (crash 100032).
/// "Finite" here is TKDisplayNode's notion (ASIsCGRectValidForLayout), not just Float.isFinite: CGRect.infinite and
/// similar conversions are made of huge finite numbers, a negative size is just as invalid, and the frames derived from
/// the target (expanded, effect) widen it by a few hundred points, so the bound keeps well under its 1e7.
public func reactionFlightTargetRect(converted target: CGRect, source: CGRect) -> CGRect {
    if reactionRectIsUsableForLayout(target) {
        return target
    }
    if reactionRectIsUsableForLayout(source) {
        return source
    }
    return CGRect()
}

/// The fallback a flight with no on-screen source (a standalone reaction animation) lands on: a rect of the target's
/// size centred in the host's bounds. Non-finite inputs give a non-finite rect, which reactionFlightTargetRect turns
/// into a zero rect.
public func reactionRectCentered(size: CGSize, in bounds: CGRect) -> CGRect {
    return CGRect(x: bounds.midX - size.width / 2.0, y: bounds.midY - size.height / 2.0, width: size.width, height: size.height)
}

private let reactionLayoutPointsLimit: CGFloat = 1000000.0

func reactionRectIsUsableForLayout(_ rect: CGRect) -> Bool {
    let coordinates = [rect.origin.x, rect.origin.y]
    let sizes = [rect.size.width, rect.size.height]
    return coordinates.allSatisfy { $0.isFinite && abs($0) < reactionLayoutPointsLimit }
        && sizes.allSatisfy { $0.isFinite && $0 >= 0.0 && $0 < reactionLayoutPointsLimit }
}
