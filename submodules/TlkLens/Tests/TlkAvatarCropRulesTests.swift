import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar's round crop against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGPhotoAvatarCropView.m, TGPhotoEditorUtils.m, TGImageUtils.mm, TGPhotoEditorInterfaceAssets.m,
/// TGPhotoEditorController.m): every value is the stock's literal (owner hub 15568).
final class TlkAvatarCropRulesTests: XCTestCase {
    func testConstants() {
        XCTAssertEqual(TlkAvatarCropRules.overscreenSize, 1000.0)
        XCTAssertEqual(TlkAvatarCropRules.curtainSize, 300.0)
        XCTAssertEqual(TlkAvatarCropRules.curtainMargin, 200.0)
        XCTAssertEqual(TlkAvatarCropRules.overlayAlpha, 0.7)
        XCTAssertEqual(TlkAvatarCropRules.squareCornerFraction, 0.25)
        XCTAssertEqual(TlkAvatarCropRules.maximumZoomFactor, 3.0)
        XCTAssertEqual(TlkAvatarCropRules.resultMaxSide, 2560.0)
        XCTAssertEqual(TlkAvatarCropRules.resizeThreshold, 4096.0)
        XCTAssertEqual(TlkAvatarCropRules.minimumAvatarSide, 150.0)
    }

    func testAnimationConstants() {
        // POP springs (TGPhotoAvatarCropView.m:287-288, :328-343).
        XCTAssertEqual(TlkAvatarCropRules.springSpeed, 7.0)
        XCTAssertEqual(TlkAvatarCropRules.springBounciness, 1.0)
        XCTAssertEqual(TlkAvatarCropRules.imageFadeInDuration, 0.3)
        XCTAssertEqual(TlkAvatarCropRules.transitionInDuration, 0.3)
        XCTAssertEqual(TlkAvatarCropRules.transitionOutDuration, 0.2)
        XCTAssertEqual(TlkAvatarCropRules.curtainDuration, 0.3)
        XCTAssertEqual(TlkAvatarCropRules.flashInDuration, 0.12)
        XCTAssertEqual(TlkAvatarCropRules.flashOutDuration, 0.2)
    }

    func testAreaAndDiameter() {
        XCTAssertEqual(TlkAvatarCropRules.areaInset(isPad: false), 10.0)
        XCTAssertEqual(TlkAvatarCropRules.areaInset(isPad: true), 20.0)
        XCTAssertEqual(TlkAvatarCropRules.circleDiameter(referenceSize: CGSize(width: 390.0, height: 844.0), isPad: false), 370.0)
        XCTAssertEqual(TlkAvatarCropRules.circleDiameter(referenceSize: CGSize(width: 1024.0, height: 768.0), isPad: true), 728.0)
    }

    func testDefaultCropRectAndZoom() {
        XCTAssertEqual(TlkAvatarCropRules.defaultCropRect(originalSize: CGSize(width: 4032.0, height: 3024.0)), CGRect(x: 504.0, y: 0.0, width: 3024.0, height: 3024.0))
        XCTAssertEqual(TlkAvatarCropRules.defaultCropRect(originalSize: CGSize(width: 1000.0, height: 1500.0)), CGRect(x: 0.0, y: 250.0, width: 1000.0, height: 1000.0))
        let scales = TlkAvatarCropRules.zoomScales(boundsSize: CGSize(width: 370.0, height: 370.0), originalSize: CGSize(width: 740.0, height: 370.0))
        XCTAssertEqual(scales.minimum, 1.0)
        XCTAssertEqual(scales.maximum, 3.0)
        XCTAssertEqual(TlkAvatarCropRules.resetContentOffset(cropRect: CGRect(x: 185.0, y: 0.0, width: 370.0, height: 370.0), minimumZoomScale: 0.5), CGPoint(x: 92.5, y: 0.0))
        XCTAssertEqual(TlkAvatarCropRules.integralCropRect(CGRect(x: 0.4, y: 0.6, width: 10.2, height: 10.2)), CGRect(x: 0.0, y: 0.0, width: 11.0, height: 11.0))
    }

    func testSnapshotFrame() {
        let crop = CGRect(x: 0.0, y: 0.0, width: 300.0, height: 300.0)
        XCTAssertEqual(TlkAvatarCropRules.snapshotFrame(snapshotSize: .zero, cropFrame: crop), crop)
        // Wider than tall: height fills, width keeps the aspect (TGScaleToFillSize), centred.
        XCTAssertEqual(TlkAvatarCropRules.snapshotFrame(snapshotSize: CGSize(width: 200.0, height: 100.0), cropFrame: crop), CGRect(x: -150.0, y: 0.0, width: 600.0, height: 300.0))
    }

    func testOverlayAndCurtains() {
        let bounds = CGSize(width: 370.0, height: 370.0)
        let overlay = TlkAvatarCropRules.overlayFrames(bounds: bounds)
        XCTAssertEqual(overlay.top, CGRect(x: 0.0, y: -1000.0, width: 370.0, height: 1000.0))
        XCTAssertEqual(overlay.left, CGRect(x: -1000.0, y: -1000.0, width: 1000.0, height: 2370.0))
        XCTAssertEqual(overlay.right, CGRect(x: 370.0, y: -1000.0, width: 1000.0, height: 2370.0))
        XCTAssertEqual(overlay.bottom, CGRect(x: 0.0, y: 370.0, width: 370.0, height: 1000.0))
        let open = TlkAvatarCropRules.curtainFrames(bounds: bounds, closed: false)
        XCTAssertEqual(open.top, CGRect(x: -200.0, y: -300.0, width: 770.0, height: 1.0))
        XCTAssertEqual(open.bottom, CGRect(x: -200.0, y: 670.0, width: 770.0, height: 1.0))
        let closed = TlkAvatarCropRules.curtainFrames(bounds: bounds, closed: true)
        XCTAssertEqual(closed.top, CGRect(x: -200.0, y: -300.0, width: 770.0, height: 300.0))
        XCTAssertEqual(closed.bottom, CGRect(x: -200.0, y: 370.0, width: 770.0, height: 300.0))
    }

    func testOrientation() {
        XCTAssertEqual(TlkAvatarCropRules.nextCCW(.up), .left)
        XCTAssertEqual(TlkAvatarCropRules.nextCCW(.left), .down)
        XCTAssertEqual(TlkAvatarCropRules.nextCCW(.down), .right)
        XCTAssertEqual(TlkAvatarCropRules.nextCCW(.right), .up)
        XCTAssertEqual(TlkAvatarCropRules.rotation(for: .up), 0.0)
        XCTAssertEqual(TlkAvatarCropRules.rotation(for: .left), -CGFloat.pi / 2.0)
        XCTAssertEqual(TlkAvatarCropRules.rotation(for: .down), -CGFloat.pi)
        XCTAssertEqual(TlkAvatarCropRules.rotation(for: .right), CGFloat.pi / 2.0)
        XCTAssertTrue(TlkAvatarCropRules.isSideward(.left))
        XCTAssertTrue(TlkAvatarCropRules.isSideward(.right))
        XCTAssertFalse(TlkAvatarCropRules.isSideward(.up))
        XCTAssertFalse(TlkAvatarCropRules.isSideward(.down))
    }

    func testRotationTargetTakesTheShortWay() {
        // down (-π) → right (π/2): |-π - π/2| > π, so the target becomes -3π/2.
        XCTAssertEqual(TlkAvatarCropRules.rotationTarget(current: -CGFloat.pi, orientation: .right), -1.5 * CGFloat.pi, accuracy: 1e-9)
        // up (0) → left (-π/2): stays.
        XCTAssertEqual(TlkAvatarCropRules.rotationTarget(current: 0.0, orientation: .left), -CGFloat.pi / 2.0, accuracy: 1e-9)
    }

    func testCropOutput() {
        XCTAssertTrue(TlkAvatarCropRules.cropResizes(hasImageAdjustments: false, hasPainting: false, imageSize: CGSize(width: 100.0, height: 100.0)))
        XCTAssertFalse(TlkAvatarCropRules.cropResizes(hasImageAdjustments: true, hasPainting: false, imageSize: CGSize(width: 4096.0, height: 3000.0)))
        XCTAssertTrue(TlkAvatarCropRules.cropResizes(hasImageAdjustments: true, hasPainting: false, imageSize: CGSize(width: 4097.0, height: 3000.0)))
        XCTAssertTrue(TlkAvatarCropRules.cropResizes(hasImageAdjustments: true, hasPainting: true, imageSize: CGSize(width: 100.0, height: 100.0)))

        let max = CGSize(width: 2560.0, height: 2560.0)
        XCTAssertEqual(TlkAvatarCropRules.cropOutputSize(cropRect: CGRect(x: 0.0, y: 0.0, width: 3024.0, height: 3024.0), maxSize: max, shouldResize: true, orientation: .up), CGSize(width: 2560.0, height: 2560.0))
        XCTAssertEqual(TlkAvatarCropRules.cropOutputSize(cropRect: CGRect(x: 0.0, y: 0.0, width: 1000.5, height: 800.7), maxSize: max, shouldResize: false, orientation: .left), CGSize(width: 800.0, height: 1000.0))
        XCTAssertEqual(TlkAvatarCropRules.cropResizedSourceSize(referenceSize: CGSize(width: 4032.0, height: 3024.0), cropRect: CGRect(x: 0.0, y: 0.0, width: 3024.0, height: 3024.0), fittedSize: CGSize(width: 1512.0, height: 1512.0)), CGSize(width: 2016.0, height: 1512.0))

        XCTAssertEqual(TlkAvatarCropRules.avatarSourceSize(imageSize: CGSize(width: 8000.0, height: 6000.0), maximumTextureSize: 4096.0), CGSize(width: 4096.0, height: 3072.0))
        XCTAssertEqual(TlkAvatarCropRules.avatarSourceSize(imageSize: CGSize(width: 4000.0, height: 3000.0), maximumTextureSize: 4096.0), CGSize(width: 4000.0, height: 3000.0))
        XCTAssertTrue(TlkAvatarCropRules.avatarResultNeedsUpscale(width: 149.0))
        XCTAssertFalse(TlkAvatarCropRules.avatarResultNeedsUpscale(width: 150.0))
    }

    func testCropTransformCentresTheCropRect() {
        // No turn: the crop rect's centre lands on the output's centre.
        let rect = CGRect(x: 504.0, y: 0.0, width: 3024.0, height: 3024.0)
        let source = CGSize(width: 4032.0, height: 3024.0)
        let t = TlkAvatarCropRules.cropTransform(outputSize: CGSize(width: 3024.0, height: 3024.0), orientation: .up, rotation: 0.0, cropRect: rect, scales: CGSize(width: 1.0, height: 1.0), sourceSize: source)
        // The image is drawn at (-w/2, -h/2), so the crop centre in image space is (midX - w/2, midY - h/2).
        let centre = CGPoint(x: rect.midX - source.width / 2.0, y: rect.midY - source.height / 2.0).applying(t)
        XCTAssertEqual(centre.x, 1512.0, accuracy: 1e-9)
        XCTAssertEqual(centre.y, 1512.0, accuracy: 1e-9)
    }

    func testSizeHelpers() {
        XCTAssertEqual(TlkAvatarCropRules.fitSize(CGSize(width: 0.5, height: 0.5), maxSize: CGSize(width: 10.0, height: 10.0)), CGSize(width: 1.0, height: 1.0))
        XCTAssertEqual(TlkAvatarCropRules.fitSize(CGSize(width: 3000.0, height: 1000.0), maxSize: CGSize(width: 2560.0, height: 2560.0)), CGSize(width: 2560.0, height: 853.0))
        XCTAssertEqual(TlkAvatarCropRules.scaleToFit(CGSize(width: 0.5, height: 10.0), boundsSize: CGSize(width: 10.0, height: 10.0)), CGSize(width: 1.0, height: 1.0))
        XCTAssertEqual(TlkAvatarCropRules.scaleToSize(CGSize(width: 4032.0, height: 3024.0), maxSize: CGSize(width: 1024.0, height: 1024.0)), CGSize(width: 1024.0, height: 768.0))
        XCTAssertEqual(TlkAvatarCropRules.scaleToSize(CGSize(width: 3024.0, height: 4032.0), maxSize: CGSize(width: 1024.0, height: 1024.0)), CGSize(width: 768.0, height: 1024.0))
        XCTAssertEqual(TlkAvatarCropRules.scaleToFillSize(CGSize(width: 100.0, height: 200.0), maxSize: CGSize(width: 300.0, height: 300.0)), CGSize(width: 300.0, height: 600.0))
        let rotated = TlkAvatarCropRules.rotatedContentSize(CGSize(width: 400.0, height: 300.0), rotation: CGFloat.pi / 2.0)
        XCTAssertEqual(rotated.width, 300.0, accuracy: 1e-9)
        XCTAssertEqual(rotated.height, 400.0, accuracy: 1e-9)
    }

    func testEditorLayout() {
        XCTAssertEqual(TlkAvatarCropRules.toolbarSize, 49.0)
        XCTAssertEqual(TlkAvatarCropRules.previewPanelSize, 96.0)
        XCTAssertEqual(TlkAvatarCropRules.previewLandscapePanelSize, 136.0)
        // iPhone 390×844, safe area 47 top, 34 bottom: 844 - 49 - 47 - 34.
        let container = TlkAvatarCropRules.portraitContainerFrame(parentSize: CGSize(width: 390.0, height: 844.0), safeInsets: (47.0, 0.0, 34.0, 0.0))
        XCTAssertEqual(container, CGRect(x: 0.0, y: 47.0, width: 390.0, height: 714.0))
        let crop = TlkAvatarCropRules.cropViewFrame(containerFrame: container, referenceSize: CGSize(width: 390.0, height: 844.0), isPad: false)
        XCTAssertEqual(crop, CGRect(x: 10.0, y: 219.0, width: 370.0, height: 370.0))
        let left = TlkAvatarCropRules.landscapeContainerFrame(parentSize: CGSize(width: 844.0, height: 390.0), toolbarLandscapeSize: 44.0, safeInsets: (0.0, 47.0, 21.0, 47.0), toolbarOnLeft: true)
        XCTAssertEqual(left, CGRect(x: 91.0, y: 0.0, width: 706.0, height: 369.0))
        let right = TlkAvatarCropRules.landscapeContainerFrame(parentSize: CGSize(width: 844.0, height: 390.0), toolbarLandscapeSize: 44.0, safeInsets: (0.0, 47.0, 21.0, 47.0), toolbarOnLeft: false)
        XCTAssertEqual(right, CGRect(x: 47.0, y: 0.0, width: 706.0, height: 369.0))
        XCTAssertEqual(TlkAvatarCropRules.squareWrapperFrame(referenceSize: CGSize(width: 390.0, height: 844.0)), CGRect(x: -227.0, y: 0.0, width: 844.0, height: 844.0))
        let edges = TlkAvatarCropRules.squareWrapperEdges(viewSize: CGSize(width: 390.0, height: 844.0))
        XCTAssertEqual(edges.top, 0.0)
        XCTAssertEqual(edges.left, 227.0)
        XCTAssertEqual(edges.bottom, 844.0)
        XCTAssertEqual(edges.right, 617.0)
    }

    func testSignupTabsHaveNoPaint() {
        XCTAssertEqual(TlkAvatarCropRules.previewTabs(signup: true), [.rotate, .mirror, .tools])
        XCTAssertEqual(TlkAvatarCropRules.previewTabs(signup: false), [.rotate, .mirror, .tools, .paint])
    }
}
