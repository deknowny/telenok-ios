import Foundation
import CoreGraphics

/// The sign-up avatar's round crop as the stock drew and computed it: TGPhotoAvatarCropView (the circle over the
/// image, pan and pinch in a scroll view, 90° turns), TGPhotoEditorUtils (orientation, rotation, crop output) and
/// TGPhotoEditorController's avatar result (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/*.m).
/// Audit item 3 (parity-objc-ui-20261202): LegacyComponents is gone, the crop comes back in our UIKit code with these
/// literal constants (owner hub 15568: a host test per value).
public enum TlkAvatarCropRules {
    // MARK: - Geometry (TGPhotoAvatarCropView.m :13-15, :695-701)

    /// `TGPhotoAvatarCropViewOverscreenSize` (:13): the four dim views reach this far past the crop view.
    public static let overscreenSize: CGFloat = 1000.0
    /// `TGPhotoAvatarCropViewCurtainSize` (:14): the black curtains' height when closed.
    public static let curtainSize: CGFloat = 300.0
    /// `TGPhotoAvatarCropViewCurtainMargin` (:15): the curtains' overhang on each side.
    public static let curtainMargin: CGFloat = 200.0
    /// `cropTransparentOverlayColor` (TGPhotoEditorInterfaceAssets.m:21-24): black at 0.7 around and outside the circle.
    public static let overlayAlpha: CGFloat = 0.7
    /// `updateCircleImageWithReferenceSize:` (:190): the square variant (not used at sign-up) rounds the area by a quarter.
    public static let squareCornerFraction: CGFloat = 0.25

    /// `areaInsetSize` (:695-701): 10 on the phone, 20 on iPad.
    public static func areaInset(isPad: Bool) -> CGFloat {
        return isPad ? 20.0 : 10.0
    }

    /// `updateCircleImageWithReferenceSize:` (:174-178): the circle's diameter, the reference's short side less the
    /// inset on both sides.
    public static func circleDiameter(referenceSize: CGSize, isPad: Bool) -> CGFloat {
        return min(referenceSize.width, referenceSize.height) - areaInset(isPad: isPad) * 2.0
    }

    /// `_defaultCropRect` (:362-366, init :60-61): the centred square of the original's short side.
    public static func defaultCropRect(originalSize: CGSize) -> CGRect {
        let shortSide = min(originalSize.width, originalSize.height)
        return CGRect(x: (originalSize.width - shortSide) / 2.0, y: (originalSize.height - shortSide) / 2.0, width: shortSide, height: shortSide)
    }

    /// `adjustScrollView` (:445-464): the scroll view's zoom scales — the image fills the crop area at the minimum,
    /// three times that at the maximum.
    public static let maximumZoomFactor: CGFloat = 3.0

    public static func zoomScales(boundsSize: CGSize, originalSize: CGSize) -> (minimum: CGFloat, maximum: CGFloat) {
        let minimum = max(boundsSize.width / originalSize.width, boundsSize.height / originalSize.height)
        return (minimum, minimum * maximumZoomFactor)
    }

    /// `resetAnimated:` (:322-323): the content offset that shows `cropRect` at the minimum zoom.
    public static func resetContentOffset(cropRect: CGRect, minimumZoomScale: CGFloat) -> CGPoint {
        return CGPoint(x: cropRect.origin.x * minimumZoomScale, y: cropRect.origin.y * minimumZoomScale)
    }

    /// `setCropRect:` (:476-481): an incoming rect is made integral (CGRectIntegral).
    public static func integralCropRect(_ rect: CGRect) -> CGRect {
        return rect.integral
    }

    /// `layoutSubviews` (:676-686): the snapshot fills the crop frame keeping its aspect (TGScaleToFillSize), centred.
    public static func snapshotFrame(snapshotSize: CGSize, cropFrame: CGRect) -> CGRect {
        if snapshotSize == .zero {
            return cropFrame
        }
        let size = scaleToFillSize(snapshotSize, maxSize: cropFrame.size)
        return CGRect(x: cropFrame.midX - size.width / 2.0, y: cropFrame.midY - size.height / 2.0, width: size.width, height: size.height)
    }

    // MARK: - Overlay and curtains (:612-657)

    /// `_layoutOverlayViews` (:612-623): top, left, right and bottom dim frames around `bounds`.
    public static func overlayFrames(bounds: CGSize) -> (top: CGRect, left: CGRect, right: CGRect, bottom: CGRect) {
        let o = overscreenSize
        return (
            CGRect(x: 0.0, y: -o, width: bounds.width, height: o),
            CGRect(x: -o, y: -o, width: o, height: bounds.height + 2.0 * o),
            CGRect(x: bounds.width, y: -o, width: o, height: bounds.height + 2.0 * o),
            CGRect(x: 0.0, y: bounds.height, width: bounds.width, height: o)
        )
    }

    /// The curtains' frames (`closeCurtains`/`openCurtains`, :625-657): open is one point tall past the edges,
    /// closed is `curtainSize` tall against them.
    public static func curtainFrames(bounds: CGSize, closed: Bool) -> (top: CGRect, bottom: CGRect) {
        let width = bounds.width + curtainMargin * 2.0
        if closed {
            return (
                CGRect(x: -curtainMargin, y: -curtainSize, width: width, height: curtainSize),
                CGRect(x: -curtainMargin, y: bounds.height, width: width, height: curtainSize)
            )
        } else {
            return (
                CGRect(x: -curtainMargin, y: -curtainSize, width: width, height: 1.0),
                CGRect(x: -curtainMargin, y: bounds.height + curtainSize, width: width, height: 1.0)
            )
        }
    }

    // MARK: - Animations (owner hub 15568: the stock's literal values)

    /// POP springs of `rotate90DegreesCCWAnimated:` and `resetAnimated:` (:287-288, :328-343): speed 7, bounciness 1.
    public static let springSpeed: Double = 7.0
    public static let springBounciness: Double = 1.0
    /// `fadeInImageView` (:526-537): the image and the circle fade in over 0.3 (UIView default curve).
    public static let imageFadeInDuration: Double = 0.3
    /// `animateTransitionIn` (:539-560): the dim and the circle fade in over 0.3.
    public static let transitionInDuration: Double = 0.3
    /// `animateTransitionOutSwitching:`/`animateTransitionOut` (:571-603): 0.2.
    public static let transitionOutDuration: Double = 0.2
    /// `closeCurtains` (ease-out) and `openCurtains` (ease-in), 0.3 each (:632, :649).
    public static let curtainDuration: Double = 0.3
    /// `flash:` (:703-713): white in over 0.12, out over 0.2.
    public static let flashInDuration: Double = 0.12
    public static let flashOutDuration: Double = 0.2

    // MARK: - Orientation (TGPhotoEditorUtils.m :447-520)

    /// UIImageOrientation's four unmirrored values, as the crop turned through them.
    public enum Orientation: Int, Sendable, CaseIterable {
        case up = 0
        case down = 1
        case left = 2
        case right = 3
    }

    /// `TGNextCCWOrientationForOrientation` (:447-468): up → left → down → right → up.
    public static func nextCCW(_ orientation: Orientation) -> Orientation {
        switch orientation {
        case .up:
            return .left
        case .left:
            return .down
        case .down:
            return .right
        case .right:
            return .up
        }
    }

    /// `TGRotationForOrientation` (:494-511).
    public static func rotation(for orientation: Orientation) -> CGFloat {
        switch orientation {
        case .down:
            return -CGFloat.pi
        case .left:
            return -CGFloat.pi / 2.0
        case .right:
            return CGFloat.pi / 2.0
        case .up:
            return 0.0
        }
    }

    /// `TGOrientationIsSideward` (:588-...): left or right.
    public static func isSideward(_ orientation: Orientation) -> Bool {
        return orientation == .left || orientation == .right
    }

    /// `rotate90DegreesCCWAnimated:` (:278-280): the spring's target, taken the short way round from the current angle.
    public static func rotationTarget(current: CGFloat, orientation: Orientation) -> CGFloat {
        var target = rotation(for: orientation)
        if abs(current - target) > CGFloat.pi {
            target = -2.0 * CGFloat.pi + target
        }
        return target
    }

    // MARK: - Output (TGPhotoEditorUtils.m :254-345, TGPhotoEditorController.m :975-1140)

    /// `TGPhotoEditorResultImageMaxSize` (TGPhotoEditorUtils.m:9): the result's longest side.
    public static let resultMaxSide: CGFloat = 2560.0
    /// A source longer than this is resized even without adjustments (TGPhotoEditorController.m:1056).
    public static let resizeThreshold: CGFloat = 4096.0
    /// `avatar && image.size.width < 150` → scaled up to 150×150 (TGPhotoEditorController.m:1133-1135).
    public static let minimumAvatarSide: CGFloat = 150.0

    /// TGPhotoEditorController.m:1056 — whether the crop resizes: always without tool adjustments, or with painting,
    /// or for a source longer than 4096.
    public static func cropResizes(hasImageAdjustments: Bool, hasPainting: Bool, imageSize: CGSize) -> Bool {
        return !hasImageAdjustments || hasPainting || max(imageSize.width, imageSize.height) > resizeThreshold
    }

    /// TGPhotoEditorController.m:985-993 — the full-size source for an avatar, fitted into the device's texture limit.
    public static func avatarSourceSize(imageSize: CGSize, maximumTextureSize: CGFloat) -> CGSize {
        if max(imageSize.width, imageSize.height) > maximumTextureSize {
            return scaleToFit(imageSize, boundsSize: CGSize(width: maximumTextureSize, height: maximumTextureSize))
        }
        return imageSize
    }

    /// TGPhotoEditorVideoExtCrop (:273-280): the output size — the crop rect fitted (TGFitSize) when resizing,
    /// floored, swapped for a sideward orientation.
    public static func cropOutputSize(cropRect: CGRect, maxSize: CGSize, shouldResize: Bool, orientation: Orientation) -> CGSize {
        let fitted = shouldResize ? fitSize(cropRect.size, maxSize: maxSize) : cropRect.size
        var output = CGSize(width: fitted.width.rounded(.down), height: fitted.height.rounded(.down))
        if isSideward(orientation) {
            output = CGSize(width: output.height, height: output.width)
        }
        return output
    }

    /// TGPhotoEditorVideoExtCrop (:290-294): the size the source is resized to before drawing.
    public static func cropResizedSourceSize(referenceSize: CGSize, cropRect: CGRect, fittedSize: CGSize) -> CGSize {
        return CGSize(
            width: referenceSize.width * fittedSize.width / cropRect.width,
            height: referenceSize.height * fittedSize.height / cropRect.height
        )
    }

    /// TGPhotoEditorVideoExtCrop (:315-331): the drawing transform — to the output's centre, the orientation's turn,
    /// the crop rect's centre to the origin (scaled), the free rotation; the image is then drawn centred.
    public static func cropTransform(outputSize: CGSize, orientation: Orientation, rotation: CGFloat, cropRect: CGRect, scales: CGSize, sourceSize: CGSize) -> CGAffineTransform {
        let rotated = rotatedContentSize(sourceSize, rotation: rotation)
        var t = CGAffineTransform.identity
        t = t.translatedBy(x: outputSize.width / 2.0, y: outputSize.height / 2.0)
        t = t.rotated(by: self.rotation(for: orientation))
        t = t.translatedBy(x: (rotated.width / 2.0 - cropRect.midX) * scales.width, y: (rotated.height / 2.0 - cropRect.midY) * scales.height)
        t = t.rotated(by: rotation)
        return t
    }

    /// TGPhotoEditorController.m:1133-1135.
    public static func avatarResultNeedsUpscale(width: CGFloat) -> Bool {
        return width < minimumAvatarSide
    }

    // MARK: - Editor screen layout (TGPhotoEditorTabController.m :21-22, :516-534; TGPhotoAvatarPreviewController.m)

    /// `TGPhotoEditorToolbarSize` (TGPhotoEditorTabController.m:22): the editor's bottom toolbar.
    public static let toolbarSize: CGFloat = 49.0
    /// `TGPhotoAvatarPreviewPanelSize` (TGPhotoAvatarPreviewController.m:26) and its landscape value (:27, +40).
    public static let previewPanelSize: CGFloat = 96.0
    public static let previewLandscapePanelSize: CGFloat = 96.0 + 40.0

    /// `photoContainerFrameForParentViewFrame:…` (TGPhotoEditorTabController.m:516-534) in portrait (the sign-up
    /// editor on iPhone, and iPad always: TGPhotoAvatarPreviewController.m `updateToolViews`), panel size 0.
    public static func portraitContainerFrame(parentSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), panelSize: CGFloat = 0.0) -> CGRect {
        let panelToolbarPortraitSize = toolbarSize + panelSize
        return CGRect(
            x: safeInsets.left,
            y: safeInsets.top,
            width: parentSize.width - safeInsets.left - safeInsets.right,
            height: parentSize.height - panelToolbarPortraitSize - safeInsets.top - safeInsets.bottom
        )
    }

    /// The same for landscape (:524-528): the toolbar on the side; `left` puts it at the left edge.
    public static func landscapeContainerFrame(parentSize: CGSize, toolbarLandscapeSize: CGFloat, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), toolbarOnLeft: Bool, panelSize: CGFloat = 0.0) -> CGRect {
        let panelToolbarLandscapeSize = toolbarLandscapeSize + panelSize
        let width = parentSize.width - panelToolbarLandscapeSize - safeInsets.left - safeInsets.right
        let x = toolbarOnLeft ? panelToolbarLandscapeSize + safeInsets.left : safeInsets.left
        return CGRect(x: x, y: 0.0, width: width, height: parentSize.height - safeInsets.bottom)
    }

    /// `updateLayout:` (TGPhotoAvatarPreviewController.m :947-954): the crop view, a circle of the reference's short
    /// side less the insets, centred in the container (offset by the square wrapper's screen edges).
    public static func cropViewFrame(containerFrame: CGRect, referenceSize: CGSize, isPad: Bool) -> CGRect {
        let diameter = circleDiameter(referenceSize: referenceSize, isPad: isPad)
        return CGRect(
            x: containerFrame.origin.x + (containerFrame.width - diameter) / 2.0,
            y: containerFrame.origin.y + (containerFrame.height - diameter) / 2.0,
            width: diameter,
            height: diameter
        )
    }

    /// `updateLayout:` (:938-941): the square wrapper of the screen's long side, centred, and its edges.
    public static func squareWrapperFrame(referenceSize: CGSize) -> CGRect {
        let screenSide = max(referenceSize.width, referenceSize.height)
        return CGRect(x: (referenceSize.width - screenSide) / 2.0, y: (referenceSize.height - screenSide) / 2.0, width: screenSide, height: screenSide)
    }

    public static func squareWrapperEdges(viewSize: CGSize) -> (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
        let screenSide = max(viewSize.width, viewSize.height)
        return ((screenSide - viewSize.height) / 2.0, (screenSide - viewSize.width) / 2.0, (screenSide + viewSize.height) / 2.0, (screenSide + viewSize.width) / 2.0)
    }

    /// The editor's tabs for an avatar (TGPhotoEditorController.m:2640 `defaultTabsForAvatarIntent:` → crop + tools;
    /// the preview controller's `availableTabs`, TGPhotoAvatarPreviewController.m:957-963: rotate, mirror, tools, and
    /// paint except at sign-up).
    public struct Tabs: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
        public static let rotate = Tabs(rawValue: 1 << 0)
        public static let mirror = Tabs(rawValue: 1 << 1)
        public static let tools = Tabs(rawValue: 1 << 2)
        public static let paint = Tabs(rawValue: 1 << 3)
    }

    public static func previewTabs(signup: Bool) -> Tabs {
        var tabs: Tabs = [.rotate, .mirror, .tools]
        if !signup {
            tabs.insert(.paint)
        }
        return tabs
    }

    // MARK: - Size helpers (TGImageUtils.mm, TGPhotoEditorUtils.m)

    /// `TGFitSize` (TGImageUtils.mm:547-565).
    public static func fitSize(_ size: CGSize, maxSize: CGSize) -> CGSize {
        var s = size
        if s.width < 1.0 {
            s.width = 1.0
        }
        if s.height < 1.0 {
            s.height = 1.0
        }
        if s.width > maxSize.width {
            s.height = (s.height * maxSize.width / s.width).rounded(.down)
            s.width = maxSize.width
        }
        if s.height > maxSize.height {
            s.width = (s.width * maxSize.height / s.height).rounded(.down)
            s.height = maxSize.height
        }
        return s
    }

    /// `TGScaleToFit` (TGImageUtils.mm:650-657).
    public static func scaleToFit(_ size: CGSize, boundsSize: CGSize) -> CGSize {
        if size.width < 1.0 || size.height < 1.0 {
            return CGSize(width: 1.0, height: 1.0)
        }
        let scale = min(boundsSize.width / size.width, boundsSize.height / size.height)
        return CGSize(width: (size.width * scale).rounded(.down), height: (size.height * scale).rounded(.down))
    }

    /// `TGScaleToSize` (TGPhotoEditorUtils.m:78-91): the full preview's fit into 1024×1024 (TGPhotoAvatarCropView.m:82).
    public static func scaleToSize(_ size: CGSize, maxSize: CGSize) -> CGSize {
        var s = CGSize(width: maxSize.width, height: (maxSize.width * size.height / size.width).rounded(.down))
        if s.height > maxSize.height {
            s.height = maxSize.height
            s.width = (s.height * size.width / size.height).rounded(.down)
        }
        return s
    }

    /// `TGScaleToFillSize` (TGPhotoEditorUtils.m:93-112).
    public static func scaleToFillSize(_ size: CGSize, maxSize: CGSize) -> CGSize {
        var s = size
        if s.width < 1.0 {
            s.width = 1.0
        }
        if s.height < 1.0 {
            s.height = 1.0
        }
        if s.height > s.width {
            s.height = (maxSize.width * s.height / max(1.0, s.width)).rounded(.down)
            s.width = maxSize.width
        } else {
            s.width = (maxSize.height * s.width / max(1.0, s.height)).rounded(.down)
            s.height = maxSize.height
        }
        return s
    }

    /// `TGRotatedContentSize` (TGPhotoEditorUtils.m:438-445): the bounding size of the content turned by `rotation`.
    public static func rotatedContentSize(_ size: CGSize, rotation: CGFloat) -> CGSize {
        var t = CGAffineTransform(translationX: size.width / 2.0, y: size.height / 2.0)
        t = t.rotated(by: rotation)
        t = t.translatedBy(x: -size.width / 2.0, y: -size.height / 2.0)
        return CGRect(origin: .zero, size: size).applying(t).size
    }
}
