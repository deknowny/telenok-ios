import Foundation
import CoreGraphics
import TlkModel

// Where a photo bubble's parts go (S2a, step 1). OD-345: one-to-one with the chat's own photo bubble, so this is the
// arithmetic the chat uses for one photo without a caption in a one-to-one chat (no name, no reply, no forward header,
// no reactions): the photo's size from its pixels, the bubble around it, the item's spacing. Pure, any thread,
// host-tested (Tests/TlkFeedCoreTests.swift).

/// The chat's constants for media bubbles (`ChatMessageItemLayoutConstants`' `image` and `bubble`), copied in by the
/// screen so that the arithmetic here needs nothing of the old modules.
public struct TlkPhotoConstants: Equatable, Sendable {
    /// The photo's largest box (300×380 on a phone, 440×440 on a tablet) and its smallest (170×74).
    public var maxDimensions: CGSize
    public var minDimensions: CGSize
    /// The photo's distance from the bubble's edge on each side (2 pt; 1 pt on a plain-colour wallpaper).
    public var bubbleInset: CGFloat
    /// The bubble's distance from the screen edge, the room on its tail side, its smallest height.
    public var edgeInset: CGFloat
    public var contentInsetLeft: CGFloat
    public var contentInsetRight: CGFloat
    public var minimumHeight: CGFloat
    /// Space above and below a bubble that does not join its neighbour; the date header's room.
    public var defaultSpacing: CGFloat
    public var mergedSpacing: CGFloat
    public var timestampHeaderHeight: CGFloat
    public var timestampDateAndTopicHeaderHeight: CGFloat
    /// The time pill's distance from the photo's lower right corner.
    public var statusInsetRight: CGFloat
    public var statusInsetBottom: CGFloat

    public init(maxDimensions: CGSize, minDimensions: CGSize, bubbleInset: CGFloat, edgeInset: CGFloat, contentInsetLeft: CGFloat, contentInsetRight: CGFloat, minimumHeight: CGFloat, defaultSpacing: CGFloat, mergedSpacing: CGFloat, timestampHeaderHeight: CGFloat, timestampDateAndTopicHeaderHeight: CGFloat, statusInsetRight: CGFloat, statusInsetBottom: CGFloat) {
        self.maxDimensions = maxDimensions
        self.minDimensions = minDimensions
        self.bubbleInset = bubbleInset
        self.edgeInset = edgeInset
        self.contentInsetLeft = contentInsetLeft
        self.contentInsetRight = contentInsetRight
        self.minimumHeight = minimumHeight
        self.defaultSpacing = defaultSpacing
        self.mergedSpacing = mergedSpacing
        self.timestampHeaderHeight = timestampHeaderHeight
        self.timestampDateAndTopicHeaderHeight = timestampDateAndTopicHeaderHeight
        self.statusInsetRight = statusInsetRight
        self.statusInsetBottom = statusInsetBottom
    }
}

/// The photo's own sizes: the box it shows in and the size it is drawn at inside the box (a little larger when the
/// box is within 4 pt of the photo's shape, so that no thin empty strip shows).
public struct TlkPhotoSize: Equatable, Sendable {
    /// The size the photo would take with all the room in the world (its pixels fitted to the bubble's width).
    public var nativeSize: CGSize
    public var boundingSize: CGSize
    public var drawingSize: CGSize
}

public struct TlkPhotoBubbleInput: Equatable, Sendable {
    public var pixelSize: TlkPixelSize
    public var width: CGFloat
    public var leftInset: CGFloat
    public var rightInset: CGFloat
    /// The widest content the chat allows a bubble on this screen.
    public var maximumContentWidth: CGFloat
    public var incoming: Bool
    public var mergedTop: Bool
    public var mergedBottom: Bool
    public var hasDateHeader: Bool
    public var hasTopicHeader: Bool
    /// The bubble is not drawn (a plain wallpaper): the photo floats, and the bubble's smallest height is 1 pt.
    public var hidesBackground: Bool

    public init(pixelSize: TlkPixelSize, width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, maximumContentWidth: CGFloat, incoming: Bool, mergedTop: Bool, mergedBottom: Bool, hasDateHeader: Bool, hasTopicHeader: Bool, hidesBackground: Bool) {
        self.pixelSize = pixelSize
        self.width = width
        self.leftInset = leftInset
        self.rightInset = rightInset
        self.maximumContentWidth = maximumContentWidth
        self.incoming = incoming
        self.mergedTop = mergedTop
        self.mergedBottom = mergedBottom
        self.hasDateHeader = hasDateHeader
        self.hasTopicHeader = hasTopicHeader
        self.hidesBackground = hidesBackground
    }
}

/// Every frame of a photo bubble, in the list item's coordinates (y down from the item's top, before the list's
/// rotation).
public struct TlkPhotoBubbleFrames: Equatable, Sendable {
    public var itemSize: CGSize
    public var backgroundFrame: CGRect
    /// The photo's box.
    public var imageFrame: CGRect
    public var photo: TlkPhotoSize
}

public enum TlkPhotoGeometry {
    /// The photo's sizes for the bubble's room, as the chat's media node computes them for a photo.
    public static func photoSize(pixelSize: TlkPixelSize, maximumContentWidth: CGFloat, constants c: TlkPhotoConstants) -> TlkPhotoSize {
        let insets = c.bubbleInset * 2.0
        // Half the pixels, never under 10 pt.
        let unbound = CGSize(width: max(10.0, floor(CGFloat(pixelSize.width) * 0.5)), height: max(10.0, floor(CGFloat(pixelSize.height) * 0.5)))
        // The first pass: the photo fitted to the bubble's widest content (wide photos by width, tall ones by height).
        let constrainedWidth = max(0.0, maximumContentWidth - insets)
        let native: CGSize
        if unbound.width > unbound.height {
            native = fit(unbound, into: CGSize(width: constrainedWidth, height: CGFloat.greatestFiniteMagnitude))
        } else {
            native = fit(unbound, into: CGSize(width: CGFloat.greatestFiniteMagnitude, height: constrainedWidth))
        }
        // The second pass: the room is the narrower of the bubble's widest content and the photo's largest box.
        let refinedConstrainedWidth = min(maximumContentWidth, c.maxDimensions.width + insets) - insets
        let maxFitted = fit(native, into: c.maxDimensions)
        var resultWidth = min(native.width, min(maxFitted.width, min(refinedConstrainedWidth, c.maxDimensions.width)))
        resultWidth = max(resultWidth, c.minDimensions.width)

        // The box: the photo at that width, cut at the largest height, never under the smallest box.
        let fitted = fitToWidthOrSmaller(native, width: resultWidth)
        let filled = fill(fitted, into: CGSize(width: resultWidth, height: fitted.height))
        var bounding = CGSize(width: resultWidth, height: min(filled.height, c.maxDimensions.height))
        bounding.height = max(bounding.height, c.minDimensions.height)
        bounding.width = max(bounding.width, c.minDimensions.width)
        let drawing = fitWithOverflow(native, into: bounding, leeway: 4.0)
        return TlkPhotoSize(nativeSize: native, boundingSize: bounding, drawingSize: drawing)
    }

    public static func layout(_ input: TlkPhotoBubbleInput, constants c: TlkPhotoConstants) -> TlkPhotoBubbleFrames {
        let photo = self.photoSize(pixelSize: input.pixelSize, maximumContentWidth: input.maximumContentWidth, constants: c)
        let contentSize = CGSize(width: photo.boundingSize.width + c.bubbleInset * 2.0, height: photo.boundingSize.height + c.bubbleInset * 2.0)
        let minimumHeight: CGFloat = input.hidesBackground ? 1.0 : c.minimumHeight
        let bubbleSize = CGSize(width: contentSize.width + c.contentInsetLeft + c.contentInsetRight, height: max(minimumHeight, contentSize.height))
        var contentVerticalOffset: CGFloat = 0.0
        if minimumHeight > contentSize.height + 2.0 {
            contentVerticalOffset = floor((minimumHeight - contentSize.height) / 2.0)
        }

        var itemTopInset = input.mergedTop ? c.mergedSpacing : c.defaultSpacing
        let itemBottomInset = input.mergedBottom ? c.mergedSpacing : c.defaultSpacing
        if input.hasDateHeader && input.hasTopicHeader {
            itemTopInset += c.timestampDateAndTopicHeaderHeight
        } else {
            if input.hasDateHeader {
                itemTopInset += c.timestampHeaderHeight
            }
            if input.hasTopicHeader {
                itemTopInset += c.timestampHeaderHeight
            }
        }

        let backgroundX: CGFloat
        if input.incoming {
            backgroundX = input.leftInset + c.edgeInset
        } else {
            backgroundX = input.width - input.rightInset - bubbleSize.width - c.edgeInset
        }
        let backgroundFrame = CGRect(origin: CGPoint(x: backgroundX, y: itemTopInset), size: bubbleSize)
        let contentOrigin = CGPoint(x: backgroundFrame.minX + (input.incoming ? c.contentInsetLeft : c.contentInsetRight), y: backgroundFrame.minY + contentVerticalOffset)
        let imageFrame = CGRect(origin: CGPoint(x: contentOrigin.x + c.bubbleInset, y: contentOrigin.y + c.bubbleInset), size: photo.boundingSize)

        let itemSize = CGSize(width: input.width, height: bubbleSize.height + itemTopInset + itemBottomInset)
        return TlkPhotoBubbleFrames(itemSize: itemSize, backgroundFrame: backgroundFrame, imageFrame: imageFrame, photo: photo)
    }

    /// The time pill in the photo's box: its lower right corner, at the chat's insets.
    public static func statusFrame(statusSize: CGSize, imageWidth: CGFloat, imageHeight: CGFloat, constants c: TlkPhotoConstants) -> CGRect {
        return CGRect(origin: CGPoint(x: imageWidth - c.statusInsetRight - statusSize.width, y: imageHeight - c.statusInsetBottom - statusSize.height), size: statusSize)
    }

    // MARK: - Size arithmetic (whole points, as the chat rounds)

    static func fit(_ size: CGSize, into box: CGSize) -> CGSize {
        let scale = min(box.width / max(1.0, size.width), box.height / max(1.0, size.height))
        return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
    }

    static func fill(_ size: CGSize, into box: CGSize) -> CGSize {
        let scale = max(box.width / max(1.0, size.width), box.height / max(1.0, size.height))
        return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
    }

    static func fitToWidthOrSmaller(_ size: CGSize, width: CGFloat) -> CGSize {
        let scale = min(1.0, width / max(1.0, size.width))
        return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
    }

    static func fitWithOverflow(_ size: CGSize, into box: CGSize, leeway: CGFloat) -> CGSize {
        var result = self.fit(size, into: box)
        if result.width < box.width && result.width > box.width - leeway {
            result.height += box.width - result.width
            result.width = box.width
        }
        if result.height < box.height && result.height > box.height - leeway {
            result.width += box.height - result.height
            result.height = box.height
        }
        return result
    }
}
