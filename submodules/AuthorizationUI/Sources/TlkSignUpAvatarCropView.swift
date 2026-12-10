import Foundation
import UIKit
import TlkLens
import TlkMotion
import TlkMotionUI

/// The sign-up avatar's round crop: TGPhotoAvatarCropView in our UIKit code (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoAvatarCropView.m). A scroll view pans and pinches the image under a
/// circle cut out of a 0.7 black overlay; turns go 90° counter-clockwise on a POP spring (speed 7, bounciness 1).
/// Values: TlkAvatarCropRules (host tests TlkAvatarCropRulesTests). The sign-up intent has no painting, stickers or
/// full-size GPU preview (`enableStickers = false`, TGPhotoEditorController.m:178), so those layers are not ported.
final class TlkSignUpAvatarCropView: UIView, UIScrollViewDelegate {
    private let originalSize: CGSize
    private(set) var cropRect: CGRect
    private(set) var cropOrientation: TlkAvatarCropRules.Orientation = .up
    private(set) var cropMirrored = false
    private(set) var isAnimating = false

    var image: UIImage? {
        didSet {
            self.imageReloadingNeeded = true
            if self.scrollView.isTracking {
                return
            }
            self.reloadImageIfNeeded()
        }
    }

    var tapped: (() -> Void)?
    var croppingChanged: (() -> Void)?
    var interactionBegan: (() -> Void)?
    var interactionEnded: (() -> Void)?

    let clipView = UIView()

    private let scrollView = UIScrollView()
    private let wrapperView: UIView
    private let imageView: UIImageView
    /// `_fullPreviewView` (:83-89): PGPhotoEditor's whole processed photo (`cropOnLast`) over the image view, its
    /// frame the original size fitted into 1024×1024, scaled to the image view's width (TlkAvatarCropLastRules).
    private let fullPreviewView = UIImageView()
    private var snapshotView: UIView?
    private var snapshotSize = CGSize()
    private let flashView = UIView()
    private let topOverlayView = UIView()
    private let leftOverlayView = UIView()
    private let rightOverlayView = UIView()
    private let bottomOverlayView = UIView()
    private let topCurtainView = UIView()
    private let bottomCurtainView = UIView()
    private let areaMaskView = UIImageView()
    private var imageReloadingNeeded = false
    private var currentDiameter: CGFloat = 0.0
    private let isPad: Bool

    /// `initWithOriginalSize:screenSize:…square:` (:54-158).
    init(originalSize: CGSize, screenSize: CGSize, square: Bool = false) {
        self.originalSize = originalSize
        self.cropRect = TlkAvatarCropRules.defaultCropRect(originalSize: originalSize)
        self.isPad = UIDevice.current.userInterfaceIdiom == .pad
        self.wrapperView = UIView(frame: CGRect(origin: CGPoint(), size: originalSize))
        self.imageView = UIImageView(frame: CGRect(origin: CGPoint(), size: originalSize))

        super.init(frame: CGRect())

        self.scrollView.alwaysBounceHorizontal = true
        self.scrollView.alwaysBounceVertical = true
        self.scrollView.clipsToBounds = false
        self.scrollView.contentSize = originalSize
        self.scrollView.decelerationRate = .fast
        self.scrollView.delegate = self
        self.scrollView.isHidden = true
        self.scrollView.showsHorizontalScrollIndicator = false
        self.scrollView.showsVerticalScrollIndicator = false
        self.scrollView.addSubview(self.wrapperView)

        self.imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.imageView.isUserInteractionEnabled = false
        self.wrapperView.addSubview(self.imageView)

        let fullPreviewSize = TlkAvatarCropLastRules.fullPreviewSize(originalSize: originalSize)
        self.fullPreviewView.frame = CGRect(origin: CGPoint(), size: fullPreviewSize)
        self.fullPreviewView.center = self.imageView.center
        self.fullPreviewView.isUserInteractionEnabled = false
        self.updateFullPreviewTransform()
        self.wrapperView.addSubview(self.fullPreviewView)

        self.flashView.alpha = 0.0
        self.flashView.backgroundColor = .white
        self.flashView.isUserInteractionEnabled = false
        self.addSubview(self.flashView)

        self.topCurtainView.backgroundColor = .black
        self.addSubview(self.topCurtainView)
        self.bottomCurtainView.backgroundColor = .black
        self.addSubview(self.bottomCurtainView)

        let overlayColor = UIColor(white: 0.0, alpha: TlkAvatarCropRules.overlayAlpha)
        for view in [self.topOverlayView, self.leftOverlayView, self.rightOverlayView, self.bottomOverlayView] {
            view.backgroundColor = overlayColor
            view.isUserInteractionEnabled = false
            self.addSubview(view)
        }

        self.areaMaskView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(self.areaMaskView)

        self.updateCircleImage(referenceSize: screenSize, square: square)

        self.wrapperView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleTap)))

        self.clipView.clipsToBounds = true
        self.clipView.isUserInteractionEnabled = false
        self.addSubview(self.clipView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.scrollView.delegate = nil
    }

    @objc private func handleTap() {
        self.tapped?()
    }

    /// `updateCircleImageWithReferenceSize:square:` (:174-202): an even-odd fill of the overlay colour outside the
    /// circle (or the rounded square), drawn once per diameter.
    func updateCircleImage(referenceSize: CGSize, square: Bool) {
        let diameter = TlkAvatarCropRules.circleDiameter(referenceSize: referenceSize, isPad: self.isPad)
        if abs(diameter - self.currentDiameter) < CGFloat.ulpOfOne {
            return
        }
        self.currentDiameter = diameter

        let rect = CGRect(x: 0.0, y: 0.0, width: diameter, height: diameter)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: rect.size, format: format)
        self.areaMaskView.image = renderer.image { _ in
            UIColor(white: 0.0, alpha: TlkAvatarCropRules.overlayAlpha).setFill()
            let path: UIBezierPath
            if square {
                path = UIBezierPath(roundedRect: rect, cornerRadius: diameter * TlkAvatarCropRules.squareCornerFraction)
            } else {
                path = UIBezierPath(ovalIn: rect)
            }
            path.append(UIBezierPath(rect: rect))
            path.usesEvenOddFillRule = true
            path.fill()
        }
    }

    var isTracking: Bool {
        return self.scrollView.isTracking
    }

    // MARK: - Setup (:211-268)

    private func reloadImageIfNeeded() {
        if !self.imageReloadingNeeded {
            return
        }
        self.imageReloadingNeeded = false
        self.imageView.image = self.image

        if self.snapshotView != nil && !self.scrollView.isHidden {
            DispatchQueue.main.async {
                self.fadeInImageView()
            }
        }
    }

    func setSnapshotImage(_ snapshotImage: UIImage) {
        self.snapshotView?.removeFromSuperview()
        self.imageView.alpha = 0.0
        self.snapshotSize = snapshotImage.size
        let view = UIImageView(image: snapshotImage)
        self.snapshotView = view
        self.wrapperView.insertSubview(view, belowSubview: self.imageView)
    }

    func setSnapshotView(_ snapshotView: UIView) {
        self.snapshotView?.removeFromSuperview()
        self.imageView.alpha = 0.0
        self.snapshotView = snapshotView
        self.wrapperView.insertSubview(snapshotView, belowSubview: self.imageView)
    }

    // MARK: - Rotation (:271-360)

    private var scrollRotation: CGFloat {
        return (self.scrollView.layer.value(forKeyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd")) as? NSNumber).flatMap { CGFloat($0.doubleValue) } ?? 0.0
    }

    private func springAnimation(from: CGFloat, to: CGFloat, write: @escaping (NSObject, CGFloat) -> Void) -> TlkMotionAnimation {
        return TlkMotionAnimation(from: from, to: to, curve: .spring(bounciness: TlkAvatarCropRules.springBounciness, speed: TlkAvatarCropRules.springSpeed), write: write)
    }

    private static func writeRotation(_ object: NSObject, _ value: CGFloat) {
        (object as? CALayer)?.setValue(NSNumber(value: Double(value)), forKeyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"))
    }

    func rotate90DegreesCCW(animated: Bool) {
        self.cropOrientation = TlkAvatarCropRules.nextCCW(self.cropOrientation)
        if animated {
            self.isAnimating = true
            let current = self.scrollRotation
            let target = TlkAvatarCropRules.rotationTarget(current: current, orientation: self.cropOrientation)
            let rotation = self.springAnimation(from: current, to: target, write: TlkSignUpAvatarCropView.writeRotation)
            rotation.completion = { [weak self] finished in
                if finished {
                    self?.isAnimating = false
                }
            }
            self.scrollView.layer.tlk_add(rotation, forKey: "rotation")
        } else {
            self.scrollView.transform = CGAffineTransform(rotationAngle: TlkAvatarCropRules.rotation(for: self.cropOrientation))
        }
        self.croppingChanged?()
    }

    func mirror() {
        self.setCropMirrored(!self.cropMirrored)
        self.croppingChanged?()
    }

    func reset(animated: Bool) {
        self.cropRect = TlkAvatarCropRules.defaultCropRect(originalSize: self.originalSize)
        self.cropOrientation = .up

        if animated {
            self.isAnimating = true
            let target = TlkAvatarCropRules.resetContentOffset(cropRect: self.cropRect, minimumZoomScale: self.scrollView.minimumZoomScale)
            let offset = self.scrollView.contentOffset

            // POP's kPOPScrollViewContentOffset springs both components on one solver; the spring is linear per
            // component, so two scalar springs with the same parameters move the same way.
            var pending = 4
            let finishOne: (Bool) -> Void = { [weak self] finished in
                pending -= 1
                if pending == 0 && finished {
                    self?.isAnimating = false
                }
            }
            let offsetX = self.springAnimation(from: offset.x, to: target.x, write: { object, value in
                guard let scrollView = object as? UIScrollView else {
                    return
                }
                scrollView.contentOffset = CGPoint(x: value, y: scrollView.contentOffset.y)
            })
            offsetX.completion = finishOne
            let offsetY = self.springAnimation(from: offset.y, to: target.y, write: { object, value in
                guard let scrollView = object as? UIScrollView else {
                    return
                }
                scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: value)
            })
            offsetY.completion = finishOne
            let zoom = self.springAnimation(from: self.scrollView.zoomScale, to: self.scrollView.minimumZoomScale, write: { object, value in
                (object as? UIScrollView)?.zoomScale = value
            })
            zoom.completion = finishOne
            let rotation = self.springAnimation(from: self.scrollRotation, to: 0.0, write: TlkSignUpAvatarCropView.writeRotation)
            rotation.completion = finishOne

            self.scrollView.tlk_add(offsetX, forKey: "contentOffset.x")
            self.scrollView.tlk_add(offsetY, forKey: "contentOffset.y")
            self.scrollView.tlk_add(zoom, forKey: "zoomScale")
            self.scrollView.layer.tlk_add(rotation, forKey: "rotation")
        } else {
            self.scrollView.transform = .identity
            self.scrollView.zoom(to: self.cropRect, animated: false)
        }
        self.croppingChanged?()
    }

    // MARK: - Scroll view (:370-464)

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.interactionBegan?()
    }

    func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
        self.interactionBegan?()
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        self.adjustScrollView()
    }

    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        self.adjustScrollView()
        self.updateCropRect()
        self.croppingChanged?()
        self.reloadImageIfNeeded()
        DispatchQueue.main.async {
            self.interactionEnded?()
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            self.scrollViewDidEndDecelerating(scrollView)
            self.croppingChanged?()
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        self.isAnimating = false
        self.updateCropRect()
        if !scrollView.isTracking {
            self.croppingChanged?()
        }
        self.reloadImageIfNeeded()
        DispatchQueue.main.async {
            self.interactionEnded?()
        }
    }

    func scrollViewWillBeginDecelerating(_ scrollView: UIScrollView) {
        self.isAnimating = true
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return self.wrapperView
    }

    private func adjustScrollView() {
        let scales = TlkAvatarCropRules.zoomScales(boundsSize: self.scrollView.bounds.size, originalSize: self.originalSize)
        if self.scrollView.minimumZoomScale != scales.minimum {
            self.scrollView.minimumZoomScale = scales.minimum
        }
        if self.scrollView.maximumZoomScale != scales.maximum {
            self.scrollView.maximumZoomScale = scales.maximum
        }
    }

    // MARK: - Cropping (:466-524)

    private func updateCropRect() {
        self.cropRect = self.scrollView.convert(self.scrollView.bounds, to: self.wrapperView)
    }

    func setCropRect(_ cropRect: CGRect) {
        self.cropRect = TlkAvatarCropRules.integralCropRect(cropRect)
        if !self.frame.isEmpty {
            self.invalidateCropRect()
        }
    }

    /// The synthesized `setCropOrientation:` (TGPhotoAvatarCropView.h): the value only; the first layout turns the
    /// scroll view by it (:674).
    func setCropOrientation(_ cropOrientation: TlkAvatarCropRules.Orientation) {
        self.cropOrientation = cropOrientation
    }

    func setCropMirrored(_ cropMirrored: Bool) {
        self.cropMirrored = cropMirrored
        self.imageView.transform = CGAffineTransform(scaleX: cropMirrored ? -1.0 : 1.0, y: 1.0)
        self.updateFullPreviewTransform()
    }

    /// :86-87, :488-490: the full preview scaled to the image view's width, mirrored with the crop.
    private func updateFullPreviewTransform() {
        let scale = TlkAvatarCropLastRules.fullPreviewScale(imageViewWidth: self.imageView.bounds.width, originalSize: self.originalSize, mirrored: self.cropMirrored)
        self.fullPreviewView.transform = CGAffineTransform(scaleX: scale.x, y: scale.y)
    }

    /// A processed frame of the whole photo from PGPhotoEditor's additional output.
    func setFullPreviewImage(_ image: UIImage?) {
        self.fullPreviewView.image = image
    }

    private func invalidateCropRect() {
        self.scrollView.zoom(to: self.cropRect, animated: false)
    }

    func contentFrame(for view: UIView) -> CGRect {
        return self.scrollView.convert(self.wrapperView.frame, to: view)
    }

    func cropRectFrame(for view: UIView) -> CGRect {
        return self.convert(self.scrollView.frame, to: view)
    }

    func cropSnapshotView() -> UIView? {
        let snapshotView = self.scrollView.snapshotView(afterScreenUpdates: false)
        snapshotView?.transform = self.scrollView.transform
        return snapshotView
    }

    var currentImage: UIImage? {
        return self.imageView.image
    }

    /// `croppedImageWithMaxSize:` (:519-522) → TGPhotoEditorCrop(image, nil, orientation, 0, cropRect, false, maxSize,
    /// originalSize, true).
    func croppedImage(maxSize: CGSize) -> UIImage? {
        guard let image = self.imageView.image else {
            return nil
        }
        return TlkSignUpAvatarCrop.crop(image: image, orientation: self.cropOrientation, rotation: 0.0, cropRect: self.cropRect, mirrored: false, maxSize: maxSize, originalSize: self.originalSize, shouldResize: true)
    }

    // MARK: - Transition (:526-610)

    private func fadeInImageView() {
        UIView.animate(withDuration: TlkAvatarCropRules.imageFadeInDuration, animations: {
            self.imageView.alpha = 1.0
            self.areaMaskView.alpha = 1.0
        }, completion: { _ in
            self.snapshotView?.removeFromSuperview()
            self.snapshotView = nil
        })
    }

    private var overlayViews: [UIView] {
        return [self.topOverlayView, self.leftOverlayView, self.rightOverlayView, self.bottomOverlayView]
    }

    func animateTransitionIn() {
        if !self.scrollView.isHidden {
            return
        }
        // `toolbarBackgroundColor` (TGPhotoEditorInterfaceAssets.m:11-14): black.
        self.scrollView.backgroundColor = .black
        self.areaMaskView.alpha = 0.0
        for view in self.overlayViews {
            view.alpha = 0.0
        }
        UIView.animate(withDuration: TlkAvatarCropRules.transitionInDuration, animations: {
            for view in self.overlayViews {
                view.alpha = 1.0
            }
            self.areaMaskView.alpha = 1.0
        })
    }

    func transitionInFinished(fromCamera: Bool) {
        self.scrollView.isHidden = false
        self.scrollView.backgroundColor = .clear
        if self.imageView.image != nil && self.snapshotView != nil {
            self.fadeInImageView()
        }
    }

    func animateTransitionOut(switching: Bool) {
        if switching, let snapshotView = self.scrollView.snapshotView(afterScreenUpdates: false) {
            snapshotView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            snapshotView.frame = self.scrollView.frame
            snapshotView.transform = self.scrollView.transform
            self.insertSubview(snapshotView, aboveSubview: self.scrollView)
        }
        UIView.animate(withDuration: TlkAvatarCropRules.transitionOutDuration, animations: {
            self.scrollView.alpha = 0.0
            for view in self.overlayViews {
                view.alpha = 0.0
            }
            self.areaMaskView.alpha = 0.0
        })
    }

    func animateTransitionOut() {
        UIView.animate(withDuration: TlkAvatarCropRules.transitionOutDuration, animations: {
            for view in self.overlayViews {
                view.alpha = 0.0
            }
            self.areaMaskView.alpha = 0.0
        })
    }

    func hideImageForCustomTransition() {
        self.scrollView.isHidden = true
    }

    // MARK: - Layout (:612-693)

    private func layoutOverlayViews() {
        let frames = TlkAvatarCropRules.overlayFrames(bounds: self.bounds.size)
        self.topOverlayView.frame = frames.top
        self.leftOverlayView.frame = frames.left
        self.rightOverlayView.frame = frames.right
        self.bottomOverlayView.frame = frames.bottom
    }

    func closeCurtains() {
        let open = TlkAvatarCropRules.curtainFrames(bounds: self.bounds.size, closed: false)
        self.topCurtainView.frame = open.top
        self.bottomCurtainView.frame = open.bottom
        UIView.animate(withDuration: TlkAvatarCropRules.curtainDuration, delay: 0.0, options: .curveEaseOut, animations: {
            let closed = TlkAvatarCropRules.curtainFrames(bounds: self.bounds.size, closed: true)
            self.topCurtainView.frame = closed.top
            self.bottomCurtainView.frame = closed.bottom
        }, completion: nil)
    }

    func openCurtains() {
        let closed = TlkAvatarCropRules.curtainFrames(bounds: self.bounds.size, closed: true)
        self.topCurtainView.frame = closed.top
        self.bottomCurtainView.frame = closed.bottom
        UIView.animate(withDuration: TlkAvatarCropRules.curtainDuration, delay: 0.0, options: .curveEaseIn, animations: {
            let open = TlkAvatarCropRules.curtainFrames(bounds: self.bounds.size, closed: false)
            self.topCurtainView.frame = open.top
            self.bottomCurtainView.frame = open.bottom
        }, completion: nil)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.layoutOverlayViews()
        self.clipView.frame = self.bounds
        self.flashView.frame = self.bounds

        if self.scrollView.superview == nil {
            self.scrollView.frame = self.bounds
            self.scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            self.insertSubview(self.scrollView, at: 0)

            self.adjustScrollView()
            self.scrollView.transform = CGAffineTransform(rotationAngle: TlkAvatarCropRules.rotation(for: self.cropOrientation))
            self.invalidateCropRect()

            if let snapshotView = self.snapshotView {
                let cropFrame = self.convert(self.scrollView.frame, to: self.wrapperView)
                snapshotView.frame = TlkAvatarCropRules.snapshotFrame(snapshotSize: self.snapshotSize, cropFrame: cropFrame)
            }
        }
    }

    /// `flash:` (:703-713).
    func flash(completion: @escaping () -> Void) {
        UIView.animate(withDuration: TlkAvatarCropRules.flashInDuration, animations: {
            self.flashView.alpha = 1.0
        }, completion: { _ in
            UIView.animate(withDuration: TlkAvatarCropRules.flashOutDuration, animations: {
                self.flashView.alpha = 0.0
            }, completion: { _ in
                completion()
            })
        })
    }
}

/// TGPhotoEditorVideoExtCrop (TGPhotoEditorUtils.m:254-345) for an image without painting: black opaque canvas at
/// scale 1, high interpolation, the source resized to the fitted scale (the stock used a Lanczos resize, here Core
/// Graphics' high-quality interpolation), then drawn centred under TlkAvatarCropRules.cropTransform.
enum TlkSignUpAvatarCrop {
    static func crop(image inputImage: UIImage, orientation: TlkAvatarCropRules.Orientation, rotation: CGFloat, cropRect: CGRect, mirrored: Bool, maxSize: CGSize, originalSize: CGSize, shouldResize: Bool) -> UIImage? {
        let fittedImageSize = shouldResize ? TlkAvatarCropRules.fitSize(cropRect.size, maxSize: maxSize) : cropRect.size
        let outputSize = TlkAvatarCropRules.cropOutputSize(cropRect: cropRect, maxSize: maxSize, shouldResize: shouldResize, orientation: orientation)
        if outputSize.width < 1.0 || outputSize.height < 1.0 {
            return nil
        }

        var image = inputImage
        if shouldResize {
            let resizedSize = TlkAvatarCropRules.cropResizedSourceSize(referenceSize: originalSize, cropRect: cropRect, fittedSize: fittedImageSize)
            image = TlkSignUpAvatarCrop.resize(inputImage, to: resizedSize) ?? inputImage
        }
        let imageSize = image.size

        let scales = CGSize(width: fittedImageSize.width / cropRect.width, height: fittedImageSize.height / cropRect.height)
        let transform = TlkAvatarCropRules.cropTransform(outputSize: outputSize, orientation: orientation, rotation: rotation, cropRect: cropRect, scales: scales, sourceSize: inputImage.size)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: outputSize, format: format)
        return renderer.image { context in
            let cgContext = context.cgContext
            cgContext.saveGState()
            cgContext.setFillColor(UIColor.black.cgColor)
            cgContext.fill(CGRect(origin: CGPoint(), size: outputSize))
            cgContext.interpolationQuality = .high
            cgContext.concatenate(transform)
            if mirrored {
                cgContext.scaleBy(x: -1.0, y: 1.0)
            }
            image.draw(at: CGPoint(x: -imageSize.width / 2.0, y: -imageSize.height / 2.0))
            cgContext.restoreGState()
        }
    }

    /// TGPhotoLanczosResize's place: the image redrawn at `size` pixels, keeping its orientation.
    private static func resize(_ image: UIImage, to size: CGSize) -> UIImage? {
        let pixelSize = CGSize(width: size.width.rounded(.down), height: size.height.rounded(.down))
        if pixelSize.width < 1.0 || pixelSize.height < 1.0 {
            return nil
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: pixelSize, format: format)
        let resized = renderer.image { context in
            context.cgContext.interpolationQuality = .high
            image.draw(in: CGRect(origin: CGPoint(), size: pixelSize))
        }
        return resized
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
