import Foundation
import UIKit
import AVFoundation
import TlkLens

/// The palette the stock's scrubber drew with (`legacyInputMicPalette(from:)` @ telenok-main 4586e98de3:
/// backgroundColor = navigationBar.opaqueBackgroundColor, buttonColor = inputPanel.actionControlFillColor,
/// iconColor = inputPanel.actionControlForegroundColor).
struct RoundReplyScrubberPalette {
    let backgroundColor: UIColor
    let buttonColor: UIColor
    let iconColor: UIColor
}

/// TGVideoMessageScrubber (forStory) in Swift: the thumbnail row with masked ends, the curtains over the cut parts and
/// the two trim handles. The stock's playback handle was never added to the view (:274, :299, :303), so it is not here.
final class RoundReplyScrubberView: UIView {
    private typealias R = TlkRoundReplyScrubberRules

    var didBeginEditing: (() -> Void)?
    /// `videoScrubberDidEndEditing:endValueChanged:` — called before the snap, with the getters' values (:131-133).
    var didEndEditing: ((_ start: Double, _ end: Double, _ endValueChanged: Bool) -> Void)?
    var editingStartChanged: ((Double) -> Void)?
    var editingEndChanged: ((Double) -> Void)?
    /// `videoScrubberDidFinishRequestingThumbnails:` — the controls then show the scrubber.
    var thumbnailsArrived: (() -> Void)?

    private let wrapperView: RoundReplyOutsetView
    private let summaryThumbnailWrapperView: UIView
    private let leftMaskView: UIImageView
    private let rightMaskView: UIImageView
    private let leftCurtainView: UIView
    private let rightCurtainView: UIView
    private let trimView: RoundReplyTrimView

    private var duration: Double = 0.0
    private var trimStartRaw: Double = 0.0
    private var trimEndRaw: Double = 0.0

    private var summaryTimestamps: [Double] = []
    private var summaryThumbnailViews: [RoundReplyThumbnailView] = []
    private var thumbnailRequest = 0

    var trimStartValue: Double {
        return R.clampedStart(self.trimStartRaw)
    }

    var trimEndValue: Double {
        return R.clampedEnd(self.trimEndRaw, duration: self.duration)
    }

    init(palette: RoundReplyScrubberPalette) {
        let height = R.height
        self.wrapperView = RoundReplyOutsetView(frame: CGRect(x: 0.0, y: 0.0, width: 0.0, height: height), outsets: R.wrapperOutsets)
        self.summaryThumbnailWrapperView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 0.0, height: height))
        self.summaryThumbnailWrapperView.clipsToBounds = true
        self.leftMaskView = UIImageView()
        self.rightMaskView = UIImageView()
        self.leftCurtainView = UIView()
        self.rightCurtainView = UIView()
        self.trimView = RoundReplyTrimView(frame: .zero)
        self.trimView.isExclusiveTouch = true

        super.init(frame: .zero)

        self.clipsToBounds = true
        self.layer.cornerRadius = R.cornerRadius

        self.addSubview(self.wrapperView)
        self.wrapperView.addSubview(self.summaryThumbnailWrapperView)
        self.wrapperView.addSubview(self.leftMaskView)
        self.wrapperView.addSubview(self.rightMaskView)
        self.wrapperView.addSubview(self.leftCurtainView)
        self.wrapperView.addSubview(self.rightCurtainView)
        self.wrapperView.addSubview(self.trimView)

        self.trimView.didBeginEditing = { [weak self] _ in
            self?.didBeginEditing?()
        }
        self.trimView.didEndEditing = { [weak self] start in
            self?.trimDidEndEditing(start: start)
        }
        self.trimView.startHandleMoved = { [weak self] translation in
            self?.startHandleMoved(translation)
        }
        self.trimView.endHandleMoved = { [weak self] translation in
            self?.endHandleMoved(translation)
        }

        self.apply(palette: palette)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// setPallete: (:308-349).
    private func apply(palette: RoundReplyScrubberPalette) {
        self.leftCurtainView.backgroundColor = palette.backgroundColor.withAlphaComponent(R.curtainAlpha)
        self.rightCurtainView.backgroundColor = palette.backgroundColor.withAlphaComponent(R.curtainAlpha)

        let size = CGSize(width: R.maskWidth, height: R.height)
        let mask = RoundReplyScrubberView.draw(size: size, { context in
            context.setFillColor(palette.backgroundColor.cgColor)
            context.fill(CGRect(origin: .zero, size: size))
            context.setBlendMode(.clear)
            context.setFillColor(UIColor.clear.cgColor)
            context.fillEllipse(in: CGRect(x: 0.0, y: 0.0, width: size.width * 2.0, height: size.height))
        })
        self.leftMaskView.image = mask
        self.rightMaskView.image = RoundReplyScrubberView.mirrored(mask)

        let handleSize = CGSize(width: R.handleWidth, height: R.height)
        let handle = RoundReplyScrubberView.draw(size: handleSize, { context in
            context.setFillColor(palette.buttonColor.cgColor)
            context.fillEllipse(in: CGRect(x: 0.0, y: 0.0, width: handleSize.width * 2.0, height: handleSize.height))
            context.setFillColor(palette.iconColor.cgColor)
            context.addPath(UIBezierPath(roundedRect: R.handleBarRect, cornerRadius: R.handleBarCornerRadius).cgPath)
            context.fillPath()
        })
        self.trimView.setHandleImages(left: handle, right: RoundReplyScrubberView.mirrored(handle))
    }

    /// `UIGraphicsBeginImageContextWithOptions(size, false, 0.0f)`: transparent, the screen's scale.
    private static func draw(size: CGSize, _ body: (CGContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            body(rendererContext.cgContext)
        }
    }

    private static func mirrored(_ image: UIImage) -> UIImage {
        guard let cgImage = image.cgImage else {
            return image
        }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: .upMirrored)
    }

    // MARK: - Layout (setFrame: :917-928, layoutSubviews :930-938)

    override var frame: CGRect {
        didSet {
            self.layoutFixedViews(width: self.frame.width)
        }
    }

    private func layoutFixedViews(width: CGFloat) {
        let height = R.height
        self.summaryThumbnailWrapperView.frame = CGRect(x: 0.0, y: 0.0, width: width, height: height)
        self.leftMaskView.frame = CGRect(x: 0.0, y: 0.0, width: R.maskWidth, height: height)
        self.rightMaskView.frame = CGRect(x: width - R.maskWidth, y: 0.0, width: R.maskWidth, height: height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.wrapperView.frame = CGRect(x: 0.0, y: 0.0, width: self.bounds.width, height: R.height)
        self.layoutTrimView()
    }

    private var scrubberWidth: CGFloat {
        return self.bounds.width
    }

    private func layoutTrimView() {
        self.trimView.frame = R.layoutTrimFrame(start: self.trimStartRaw, end: self.trimEndRaw, duration: self.duration, width: self.scrubberWidth)
        self.layoutTrimCurtainViews()
    }

    private func layoutTrimCurtainViews() {
        let curtains = R.curtainFrames(trimFrame: self.trimView.frame, width: self.scrubberWidth)
        self.leftCurtainView.frame = curtains.left
        self.rightCurtainView.frame = curtains.right
    }

    // MARK: - Trimming

    /// `trimStartValue = 0; trimEndValue = duration; setTrimApplied:false` (TGVideoMessageCaptureController.m :919-921).
    func resetTrim(end: Double) {
        self.trimStartRaw = 0.0
        self.layoutTrimView()
        self.trimEndRaw = end
        self.layoutTrimView()
    }

    private func startHandleMoved(_ translation: CGPoint) {
        guard let move = R.movedStart(trimFrame: self.trimView.frame, translationX: translation.x, width: self.scrubberWidth, duration: self.duration) else {
            return
        }
        self.trimView.frame = move.frame
        self.layoutTrimCurtainViews()
        self.trimStartRaw = move.start
        self.trimEndRaw = move.end
        self.editingStartChanged?(move.start)
    }

    private func endHandleMoved(_ translation: CGPoint) {
        guard let move = R.movedEnd(trimFrame: self.trimView.frame, translationX: translation.x, width: self.scrubberWidth, duration: self.duration) else {
            return
        }
        self.trimView.frame = move.frame
        self.layoutTrimCurtainViews()
        self.trimStartRaw = move.start
        self.trimEndRaw = move.end
        self.editingEndChanged?(move.end)
    }

    private func trimDidEndEditing(start: Bool) {
        self.didEndEditing?(self.trimStartValue, self.trimEndValue, !start)

        let snapped = R.snappedTrimFrame(self.trimView.frame, width: self.scrubberWidth)
        self.trimView.frame = snapped
        let positions = R.trimPositions(trimFrame: snapped, width: self.scrubberWidth, duration: self.duration)
        self.trimStartRaw = positions.start
        self.trimEndRaw = positions.end
    }

    // MARK: - Thumbnails (reloadData :413-438, reloadThumbnails :351-385, setThumbnailImage: :440-481)

    /// Reads the recording's duration and requests the thumbnail row; the scrubber shows once all arrived.
    func reloadData(duration: Double, path: String, rotation: CGFloat) {
        self.duration = duration
        self.layoutTrimView()
        self.resetThumbnails()

        let count = R.thumbnailCount(width: self.summaryThumbnailWrapperView.frame.width)
        let timestamps = R.evenlySpacedTimestamps(count: count, start: 0.0, end: duration, duration: duration)
        self.summaryTimestamps = timestamps
        if timestamps.isEmpty {
            return
        }
        self.thumbnailRequest += 1
        let request = self.thumbnailRequest
        RoundReplyThumbnails.load(path: path, duration: duration, timestamps: timestamps, completion: { [weak self] images in
            guard let self, self.thumbnailRequest == request else {
                return
            }
            for image in images {
                self.setThumbnailImage(image, rotation: rotation)
            }
        })
    }

    private func resetThumbnails() {
        for view in self.summaryThumbnailWrapperView.subviews {
            view.removeFromSuperview()
        }
        self.summaryThumbnailViews = []
        self.summaryTimestamps = []
    }

    private func setThumbnailImage(_ image: UIImage, rotation: CGFloat) {
        let thumbnailView = RoundReplyThumbnailView(image: image, rotation: rotation)
        self.summaryThumbnailWrapperView.addSubview(thumbnailView)
        self.summaryThumbnailViews.append(thumbnailView)

        if R.allThumbnailsArrived(requested: self.summaryTimestamps.count, arrived: self.summaryThumbnailViews.count) {
            self.thumbnailsArrived?()
            let frames = R.thumbnailFrames(count: self.summaryThumbnailViews.count, width: self.summaryThumbnailWrapperView.frame.width)
            for (view, frame) in zip(self.summaryThumbnailViews, frames) {
                view.frame = frame
            }
        }
    }
}

/// The stock's thumbnails were stored by the camera pipeline while recording; ours are read from the recorded file at
/// the same frames (TlkRoundReplyScrubberRules.storedThumbnails) and cut the same way: the centre square at 66 × 66 px,
/// scale 1.
enum RoundReplyThumbnails {
    static func load(path: String, duration: Double, timestamps: [Double], completion: @escaping ([UIImage]) -> Void) {
        let stored = TlkRoundReplyScrubberRules.storedThumbnails(duration: duration)
        let keys = TlkRoundReplyScrubberRules.closestKeys(for: timestamps, in: stored.map { $0.key })
        var frameTimes: [Double] = []
        for key in keys {
            if let item = stored.first(where: { $0.key == key }) {
                frameTimes.append(item.frameTime)
            }
        }
        DispatchQueue.global(qos: .userInitiated).async {
            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: path)))
            generator.appliesPreferredTrackTransform = true
            generator.requestedTimeToleranceBefore = .zero
            generator.requestedTimeToleranceAfter = .zero
            var images: [UIImage] = []
            for time in frameTimes {
                guard let cgImage = try? generator.copyCGImage(at: CMTime(seconds: time, preferredTimescale: 600), actualTime: nil) else {
                    continue
                }
                if let image = RoundReplyThumbnails.thumbnail(cgImage) {
                    images.append(image)
                }
            }
            DispatchQueue.main.async {
                completion(images)
            }
        }
    }

    /// storeThumbnailWithSampleBuffer: (TGVideoCameraPipeline.m :610-654).
    private static func thumbnail(_ cgImage: CGImage) -> UIImage? {
        let crop = TlkRoundReplyRules.thumbnailCropRect(imageSize: CGSize(width: cgImage.width, height: cgImage.height))
        guard let cropped = cgImage.cropping(to: crop) else {
            return nil
        }
        let side = TlkRoundReplyScrubberRules.thumbnailPixelSide
        let bitmapInfo = CGImageByteOrderInfo.order32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: bitmapInfo) else {
            return nil
        }
        context.interpolationQuality = .high
        context.draw(cropped, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let result = context.makeImage() else {
            return nil
        }
        return UIImage(cgImage: result, scale: 1.0, orientation: .up)
    }
}

/// TGVideoMessageScrubberThumbnailView: the image (a full 240 × 240 crop, so it fills the view) and a dark stripe
/// on the right edge.
final class RoundReplyThumbnailView: UIView {
    private let imageView: UIImageView
    private let stripeView: UIView
    private let rotation: CGFloat

    init(image: UIImage, rotation: CGFloat) {
        self.rotation = rotation
        self.imageView = UIImageView(image: image)
        self.stripeView = UIView()
        self.stripeView.backgroundColor = UIColor(white: 0.0, alpha: TlkRoundReplyScrubberRules.thumbnailStripeAlpha)
        super.init(frame: .zero)
        self.clipsToBounds = true
        self.addSubview(self.imageView)
        self.addSubview(self.stripeView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override var frame: CGRect {
        didSet {
            // setFrame: — the crop is the whole frame, so the image covers the view; only the rotation remains.
            self.imageView.transform = CGAffineTransform(rotationAngle: self.rotation)
            self.imageView.frame = CGRect(x: 0.0, y: 0.0, width: self.frame.width, height: self.frame.height)
            let thickness = TlkRoundReplyScrubberRules.thumbnailStripeThickness(screenScale: UIScreen.main.scale)
            self.stripeView.frame = CGRect(x: self.frame.width - thickness, y: 0.0, width: thickness, height: self.frame.height)
        }
    }
}

/// TGVideoMessageTrimView (forStory): two handles, a long press (0.1 s) and a pan on each.
final class RoundReplyTrimView: UIView, UIGestureRecognizerDelegate {
    var didBeginEditing: ((Bool) -> Void)?
    var didEndEditing: ((Bool) -> Void)?
    var startHandleMoved: ((CGPoint) -> Void)?
    var endHandleMoved: ((CGPoint) -> Void)?

    private let leftSegmentView: RoundReplyOutsetImageView
    private let rightSegmentView: RoundReplyOutsetImageView
    private var startHandlePanGestureRecognizer: UIPanGestureRecognizer?
    private var endHandlePanGestureRecognizer: UIPanGestureRecognizer?
    private var beganInteraction = false
    private var endedInteraction = false

    override init(frame: CGRect) {
        let height = TlkRoundReplyScrubberRules.height
        let width = TlkRoundReplyScrubberRules.handleWidth
        self.leftSegmentView = RoundReplyOutsetImageView(frame: CGRect(x: 0.0, y: 0.0, width: width, height: height), outsets: TlkRoundReplyScrubberRules.leftHandleOutsets)
        self.rightSegmentView = RoundReplyOutsetImageView(frame: CGRect(x: 0.0, y: 0.0, width: width, height: height), outsets: TlkRoundReplyScrubberRules.rightHandleOutsets)
        super.init(frame: frame)

        for segment in [self.leftSegmentView, self.rightSegmentView] {
            segment.isExclusiveTouch = true
            segment.isUserInteractionEnabled = true
            self.addSubview(segment)

            let press = UILongPressGestureRecognizer(target: self, action: #selector(self.handleHandlePress(_:)))
            press.delegate = self
            press.minimumPressDuration = TlkRoundReplyScrubberRules.handlePressDuration
            segment.addGestureRecognizer(press)

            let pan = UIPanGestureRecognizer(target: self, action: #selector(self.handleHandlePan(_:)))
            pan.delegate = self
            segment.addGestureRecognizer(pan)
            if segment === self.leftSegmentView {
                self.startHandlePanGestureRecognizer = pan
            } else {
                self.endHandlePanGestureRecognizer = pan
            }
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setHandleImages(left: UIImage, right: UIImage) {
        self.leftSegmentView.image = left
        self.rightSegmentView.image = right
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return TlkRoundReplyScrubberRules.trimViewOutsets.contains(point, in: self.bounds)
    }

    @objc(k11f0aaee:) private func handleHandlePress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        let isStart = gestureRecognizer.view === self.leftSegmentView
        switch gestureRecognizer.state {
        case .began:
            if self.beganInteraction {
                return
            }
            self.didBeginEditing?(isStart)
            self.endedInteraction = false
            self.beganInteraction = true
        case .ended, .cancelled:
            self.beganInteraction = false
            if self.endedInteraction {
                return
            }
            self.didEndEditing?(isStart)
            self.endedInteraction = true
        default:
            break
        }
    }

    @objc(k6805ad91:) private func handleHandlePan(_ gestureRecognizer: UIPanGestureRecognizer) {
        let translation = gestureRecognizer.translation(in: self)
        gestureRecognizer.setTranslation(.zero, in: self)
        let isStart = gestureRecognizer.view === self.leftSegmentView

        switch gestureRecognizer.state {
        case .began:
            if self.beganInteraction {
                return
            }
            self.didBeginEditing?(isStart)
            self.endedInteraction = false
            self.beganInteraction = true
        case .changed:
            if gestureRecognizer === self.startHandlePanGestureRecognizer {
                self.startHandleMoved?(translation)
            } else if gestureRecognizer === self.endHandlePanGestureRecognizer {
                self.endHandleMoved?(translation)
            }
        case .ended, .cancelled:
            self.beganInteraction = false
            if self.endedInteraction {
                return
            }
            self.didEndEditing?(isStart)
            self.endedInteraction = true
        default:
            break
        }
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return gestureRecognizer.view === otherGestureRecognizer.view
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let handleWidth = TlkRoundReplyScrubberRules.handleWidth
        self.leftSegmentView.frame = CGRect(x: 0.0, y: 0.0, width: handleWidth, height: self.bounds.height)
        self.rightSegmentView.frame = CGRect(x: self.bounds.width - handleWidth, y: 0.0, width: handleWidth, height: self.bounds.height)
    }
}

/// `UIControl+HitTestEdgeInsets` for a plain view: the touch area grows by the outsets.
final class RoundReplyOutsetView: UIView {
    private let outsets: TlkRoundReplyScrubberRules.Outsets

    init(frame: CGRect, outsets: TlkRoundReplyScrubberRules.Outsets) {
        self.outsets = outsets
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.outsets.contains(point, in: self.bounds)
    }
}

/// A trim handle: the stock's UIButton with a background image and no highlight is an image that takes touches.
final class RoundReplyOutsetImageView: UIImageView {
    private let outsets: TlkRoundReplyScrubberRules.Outsets

    init(frame: CGRect, outsets: TlkRoundReplyScrubberRules.Outsets) {
        self.outsets = outsets
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.outsets.contains(point, in: self.bounds)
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
