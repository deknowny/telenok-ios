import Foundation
import CoreGraphics

// The half-open sheet draws in as a card 10 pt narrower than the screen. Stock draws that by scaling the clip node;
// a tab that hosts a view drawn in another process (the system PHPicker) gets the same visible rectangle by frame and
// its content is laid out that much narrower: the remote view is neither scaled nor clipped by an ancestor. The hosted
// picker ignores every touch once an ancestor clips its sides (iOS 27.2 simulator), and the owner's phone dropped taps
// and scrolls under the scaled clip (owner 03.12, hub 16222).
public struct AttachmentClipGeometry: Equatable {
    public var frame: CGRect
    public var scale: CGFloat
    // Taken off the content's width, so the content fits the clip narrowed by frame instead of being clipped.
    public var contentWidthInset: CGFloat

    public init(frame: CGRect, scale: CGFloat, contentWidthInset: CGFloat) {
        self.frame = frame
        self.scale = scale
        self.contentWidthInset = contentWidthInset
    }
}

public func attachmentClipGeometry(clipFrame: CGRect, clipScale: CGFloat, keepsIdentityTransform: Bool, screenScale: CGFloat) -> AttachmentClipGeometry {
    if !keepsIdentityTransform || clipScale == 1.0 {
        return AttachmentClipGeometry(frame: clipFrame, scale: clipScale, contentWidthInset: 0.0)
    }
    let pixels = max(1.0, screenScale)
    func floorPixels(_ value: CGFloat) -> CGFloat {
        return floor(value * pixels) / pixels
    }
    func ceilPixels(_ value: CGFloat) -> CGFloat {
        return ceil(value * pixels) / pixels
    }
    let width = clipFrame.width * clipScale
    let height = clipFrame.height * clipScale
    let minX = floorPixels(clipFrame.midX - width / 2.0)
    let minY = floorPixels(clipFrame.midY - height / 2.0)
    let maxX = ceilPixels(clipFrame.midX + width / 2.0)
    let frame = CGRect(x: minX, y: minY, width: maxX - minX, height: ceilPixels(height))
    return AttachmentClipGeometry(frame: frame, scale: 1.0, contentWidthInset: clipFrame.width - frame.width)
}
