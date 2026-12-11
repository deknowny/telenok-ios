import Foundation
import UIKit
import TlkHud

// The HUD views in Swift (objc-audit stage 3, group 1): the loading/done square and the shield/generic/star toast with
// their display-link spinner. Same views, constants and order of animations as telenok-main's ObjC
// submodules/OverlayStatusController/Impl/Sources/Fumigas/{ProgressSpinnerView,ProgressWindow,
// ProxyWindow}.m @591d0d8f40; the numbers live in TlkHud (host-tested).

private extension TlkHudPalette.RGBA {
    var color: UIColor {
        return UIColor(red: self.red, green: self.green, blue: self.blue, alpha: self.alpha)
    }
}

/// `UIGraphicsBeginImageContextWithOptions(size, false, 0.0)`: transparent, the screen's scale, sRGB.
private func tlkHudImageFormat() -> UIGraphicsImageRendererFormat {
    let format = UIGraphicsImageRendererFormat.preferred()
    format.opaque = false
    format.preferredRange = .standard
    return format
}

private func tlkHudAfter(_ delay: Double, _ block: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + delay, execute: block)
}

/// The display link holds this, not the view, so a HUD that goes away mid-animation is freed.
private final class TlkHudFrameTarget: NSObject {
    weak var view: TlkHudCheckView?

    @objc func tlkHudFrame() {
        self.view?.displayFrame()
    }
}

/// The checkmark (and, after a spinning start, the shrinking arc) drawn frame by frame (stock *SpinnerViewInternal).
private final class TlkHudCheckView: UIView {
    private let light: Bool
    private let style: TlkHudCheckStyle
    private var motion = TlkHudCheckMotion()
    private var displayLink: CADisplayLink?

    var onDraw: (() -> Void)?
    var onSuccess: (() -> Void)?

    init(frame: CGRect, light: Bool, style: TlkHudCheckStyle) {
        self.light = light
        self.style = style
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.isOpaque = false
        self.isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.displayLink?.invalidate()
    }

    private func link() -> CADisplayLink {
        if let displayLink = self.displayLink {
            return displayLink
        }
        let target = TlkHudFrameTarget()
        target.view = self
        let displayLink = CADisplayLink(target: target, selector: #selector(TlkHudFrameTarget.tlkHudFrame))
        displayLink.isPaused = true
        displayLink.add(to: RunLoop.main, forMode: .common)
        self.displayLink = displayLink
        return displayLink
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }
        let foreground = TlkHudPalette.foreground(light: self.light).color
        context.setFillColor(foreground.cgColor)
        context.setStrokeColor(foreground.cgColor)

        if self.motion.isProgressing {
            let arc = TlkHudCheckGeometry.arc(size: rect.size, rotation: self.motion.rotation, check: self.motion.check)
            let path = CGMutablePath()
            path.addArc(center: arc.center, radius: arc.radius, startAngle: arc.start, endAngle: arc.end, clockwise: false)
            let stroked = path.copy(strokingWithWidth: TlkHudCheckGeometry.arcLineWidth, lineCap: .round, lineJoin: .miter, miterLimit: TlkHudCheckGeometry.arcMiterLimit)
            context.addPath(stroked)
            context.fillPath()
        }

        if TlkHudCheckGeometry.drawsCheck(self.motion.check) {
            context.setLineWidth(TlkHudCheckGeometry.checkLineWidth(style: self.style))
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.setMiterLimit(TlkHudCheckGeometry.checkMiterLimit)
            let points = TlkHudCheckGeometry.checkPoints(style: self.style, size: rect.size, check: self.motion.check)
            if let first = points.first {
                context.move(to: first)
                for point in points.dropFirst() {
                    context.addLine(to: point)
                }
            }
            context.strokePath()
        }
    }

    fileprivate func displayFrame() {
        let frame = self.motion.frame(now: CACurrentMediaTime())
        if frame.finished {
            self.link().isPaused = true
            if let onSuccess = self.onSuccess {
                self.onSuccess = nil
                onSuccess()
            }
        }
        if frame.redraw {
            self.setNeedsDisplay()
            if let onDraw = self.onDraw {
                self.onDraw = nil
                onDraw()
            }
        }
    }

    func setSucceed(fromRotation: Bool, progress: CGFloat) {
        if self.motion.succeed(fromRotation: fromRotation, progress: progress) {
            self.link().isPaused = false
        }
    }
}

/// The spinner of the square (an arc image turned by Core Animation, then the checkmark) and of the toasts (the
/// checkmark only) — stock ProgressSpinnerView / ProxySpinnerView.
private final class TlkHudSpinnerView: UIView {
    private let arcView: UIImageView?
    private let checkView: TlkHudCheckView
    private var progressing = false

    var onSuccess: (() -> Void)?

    init(frame: CGRect, light: Bool, style: TlkHudCheckStyle) {
        if style == .square {
            let arc = TlkHudCheckGeometry.staticArc(size: frame.size)
            let image = UIGraphicsImageRenderer(size: frame.size, format: tlkHudImageFormat()).image { rendererContext in
                let context = rendererContext.cgContext
                let foreground = TlkHudPalette.foreground(light: light).color
                context.setFillColor(foreground.cgColor)
                context.setStrokeColor(foreground.cgColor)
                let path = CGMutablePath()
                path.addArc(center: arc.center, radius: arc.radius, startAngle: arc.start, endAngle: arc.end, clockwise: false)
                let stroked = path.copy(strokingWithWidth: TlkHudCheckGeometry.arcLineWidth, lineCap: .round, lineJoin: .miter, miterLimit: TlkHudCheckGeometry.arcMiterLimit)
                context.addPath(stroked)
                context.fillPath()
            }
            let arcView = UIImageView(frame: CGRect(origin: CGPoint(), size: frame.size))
            arcView.image = image
            arcView.isHidden = true
            self.arcView = arcView
        } else {
            self.arcView = nil
        }
        self.checkView = TlkHudCheckView(frame: CGRect(origin: CGPoint(), size: frame.size), light: light, style: style)
        self.checkView.isHidden = true

        super.init(frame: frame)

        self.backgroundColor = .clear
        self.isOpaque = false
        self.isUserInteractionEnabled = false
        if let arcView = self.arcView {
            self.addSubview(arcView)
        }
        self.addSubview(self.checkView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setProgress() {
        guard let arcView = self.arcView else {
            return
        }
        arcView.isHidden = false
        self.progressing = true

        let rotation = CABasicAnimation(keyPath: TlkHudMotion.spinnerRotationKeyPath)
        rotation.toValue = TlkHudMotion.spinnerRotationToValue as NSNumber
        rotation.duration = TlkHudMotion.spinnerRotationDuration
        rotation.isCumulative = TlkHudMotion.spinnerRotationCumulative
        rotation.repeatCount = TlkHudMotion.spinnerRotationRepeatCount
        arcView.layer.add(rotation, forKey: "rotationAnimation")
    }

    func setSucceed() {
        self.checkView.isHidden = false
        if self.progressing, let arcView = self.arcView {
            let angle = (arcView.layer.presentation()?.value(forKeyPath: TlkHudMotion.spinnerRotationKeyPath) as? NSNumber)?.doubleValue ?? 0.0
            self.checkView.setSucceed(fromRotation: true, progress: CGFloat(angle / (-2.0 * Double.pi)))
            self.checkView.onDraw = { [weak arcView] in
                arcView?.isHidden = true
            }
            self.checkView.onSuccess = { [weak self] in
                self?.onSuccess?()
            }
        } else {
            self.checkView.setSucceed(fromRotation: false, progress: 0.0)
        }
    }
}

private func tlkHudBlurBox(_ container: UIView, light: Bool) -> UIVisualEffectView {
    let effectView = UIVisualEffectView(effect: UIBlurEffect(style: light ? .light : .dark))
    effectView.frame = container.bounds
    container.addSubview(effectView)
    if light {
        let tintView = UIView(frame: effectView.bounds)
        tintView.backgroundColor = TlkHudPalette.lightTint.color
        container.addSubview(tintView)
    }
    return effectView
}

/// Pop (0.6 → 1 on the private spring curve) and fade in, then after the fade the success fade out; the checkmark
/// starts 0.15 s in. `requireFinished`: the square called back only when the fade out finished, the toast always.
private func tlkHudPopAndDismiss(_ containerView: UIView, fadeOutDelay: Double, requireFinished: Bool, startCheck: (() -> Void)?, completion: (() -> Void)?) {
    containerView.transform = CGAffineTransform(scaleX: TlkHudMotion.popScale, y: TlkHudMotion.popScale)
    UIView.animate(withDuration: TlkHudMotion.popDuration, delay: TlkHudMotion.popDelay, options: UIView.AnimationOptions(rawValue: TlkHudMotion.popOptionsRawValue), animations: {
        containerView.transform = .identity
    }, completion: nil)
    UIView.animate(withDuration: TlkHudMotion.fadeInDuration, animations: {
        containerView.alpha = 1.0
    }, completion: { _ in
        UIView.animate(withDuration: TlkHudMotion.successFadeOutDuration, delay: fadeOutDelay, options: [], animations: {
            containerView.alpha = 0.0
        }, completion: { finished in
            if finished || !requireFinished {
                completion?()
            }
        })
    })
    if let startCheck {
        tlkHudAfter(TlkHudMotion.succeedDelay, startCheck)
    }
}

/// The loading spinner and the bare done checkmark in a 100-point blurred square (stock ProgressWindowController).
final class TlkHudLoadingController: UIViewController {
    private let light: Bool
    private var containerView: UIView?
    private var spinner: TlkHudSpinnerView?

    var cancelled: (() -> Void)?

    init(light: Bool) {
        self.light = light
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func loadView() {
        super.loadView()

        let containerView = UIView(frame: TlkHudSquareLayout.containerFrame(bounds: self.view.frame.size))
        containerView.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        containerView.alpha = 0.0
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = TlkHudSquareLayout.cornerRadius
        containerView.isUserInteractionEnabled = false
        self.view.addSubview(containerView)
        self.containerView = containerView

        _ = tlkHudBlurBox(containerView, light: self.light)

        let spinner = TlkHudSpinnerView(frame: TlkHudSquareLayout.spinnerFrame(), light: self.light, style: .square)
        containerView.addSubview(spinner)
        self.spinner = spinner

        self.view.isUserInteractionEnabled = true
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tlkHudTap(_:))))
    }

    @objc private func tlkHudTap(_ recognizer: UITapGestureRecognizer) {
        if recognizer.state == .ended {
            self.cancelled?()
        }
    }

    func updateLayout() {
        self.loadViewIfNeeded()
        self.containerView?.frame = TlkHudSquareLayout.containerFrame(bounds: self.view.frame.size)
        self.spinner?.frame = TlkHudSquareLayout.spinnerFrame()
    }

    func show(animated: Bool) {
        self.loadViewIfNeeded()
        guard let containerView = self.containerView else {
            return
        }
        self.spinner?.setProgress()
        if animated {
            containerView.transform = CGAffineTransform(scaleX: TlkHudMotion.popScale, y: TlkHudMotion.popScale)
            UIView.animate(withDuration: TlkHudMotion.popDuration, delay: TlkHudMotion.popDelay, options: UIView.AnimationOptions(rawValue: TlkHudMotion.popOptionsRawValue), animations: {
                containerView.transform = .identity
            }, completion: nil)
            UIView.animate(withDuration: TlkHudMotion.fadeInDuration, animations: {
                containerView.alpha = 1.0
            })
        } else {
            containerView.alpha = 1.0
        }
    }

    func dismissHud(animated: Bool, completion: (() -> Void)?) {
        self.loadViewIfNeeded()
        guard let containerView = self.containerView else {
            completion?()
            return
        }
        if animated {
            UIView.animate(withDuration: TlkHudMotion.loadingFadeOutDuration, delay: TlkHudMotion.loadingFadeOutDelay, options: [.beginFromCurrentState], animations: {
                containerView.alpha = 0.0
            }, completion: { _ in
                completion?()
            })
        } else {
            containerView.alpha = 0.0
            completion?()
        }
    }

    func dismissWithSuccess(_ completion: @escaping () -> Void) {
        self.loadViewIfNeeded()
        guard let containerView = self.containerView else {
            completion()
            return
        }
        tlkHudPopAndDismiss(containerView, fadeOutDelay: TlkHudMotion.successFadeOutDelay, requireFinished: true, startCheck: { [weak self] in
            self?.spinner?.setSucceed()
        }, completion: completion)
    }

    override var canBecomeFirstResponder: Bool {
        return false
    }
}

/// The shield / generic / star toast: an icon (or a ring with the checkmark), the text below (stock ProxyWindowController).
final class TlkHudToastController: UIViewController {
    private let light: Bool
    private let text: String
    private let icon: UIImage?
    private let isShield: Bool
    private let showCheck: Bool

    private var containerView: UIView?
    private var effectView: UIVisualEffectView?
    private var spinner: TlkHudSpinnerView?
    private var iconView: UIImageView?
    private var label: UILabel?

    init(light: Bool, text: String, icon: UIImage?, isShield: Bool, showCheck: Bool) {
        self.light = light
        self.text = text
        self.icon = icon
        self.isShield = isShield
        self.showCheck = showCheck
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// The proxy shield's outline in the HUD's colour (stock `generateShieldImage:`).
    static func shieldImage(light: Bool) -> UIImage {
        return UIGraphicsImageRenderer(size: TlkHudShield.imageSize, format: tlkHudImageFormat()).image { rendererContext in
            let context = rendererContext.cgContext
            context.scaleBy(x: TlkHudShield.scale, y: TlkHudShield.scale)
            context.setLineWidth(TlkHudShield.lineWidth)
            context.setStrokeColor(TlkHudPalette.foreground(light: light).color.cgColor)
            context.addPath(TlkHudShield.path())
            context.strokePath()
        }
    }

    private func makeLabel() -> UILabel {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byWordWrapping
        style.lineSpacing = TlkHudToastLayout.lineSpacing
        style.alignment = .center
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: TlkHudToastLayout.labelFontSize)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.attributedText = NSAttributedString(string: self.text, attributes: [
            .foregroundColor: TlkHudPalette.foreground(light: self.light).color,
            .font: UIFont.systemFont(ofSize: TlkHudToastLayout.fontSize, weight: .medium),
            .paragraphStyle: style
        ])
        return label
    }

    override func loadView() {
        super.loadView()
        if self.view.bounds.size.width > CGFloat(Float.ulpOfOne) {
            self.updateLayout()
        }
    }

    func updateLayout() {
        self.loadViewIfNeeded()
        let hasIcon = self.icon != nil
        var textHeight: CGFloat?
        if !self.text.isEmpty {
            let base = TlkHudToastLayout.baseSize(hasIcon: hasIcon)
            textHeight = self.makeLabel().sizeThatFits(CGSize(width: TlkHudToastLayout.labelFitWidth(containerWidth: base.width), height: CGFloat.greatestFiniteMagnitude)).height
        }
        let containerSize = TlkHudToastLayout.containerSize(hasIcon: hasIcon, textHeight: textHeight)
        let spinnerFrame = TlkHudToastLayout.spinnerFrame(containerSize: containerSize, hasIcon: hasIcon)

        if let containerView = self.containerView {
            containerView.frame = TlkHudToastLayout.containerFrame(bounds: self.view.frame.size, containerSize: containerSize, isFirstLayout: false)
            self.effectView?.frame = containerView.bounds
            self.spinner?.frame = spinnerFrame
            if let iconView = self.iconView {
                iconView.frame = TlkHudToastLayout.iconFrame(containerWidth: containerView.frame.width, iconSize: iconView.frame.size, isShield: self.isShield)
            }
            if let label = self.label {
                label.sizeToFit()
                label.frame = TlkHudToastLayout.labelFrame(containerSize: containerView.frame.size, labelSize: label.frame.size)
            }
            return
        }

        let containerView = UIView(frame: TlkHudToastLayout.containerFrame(bounds: self.view.frame.size, containerSize: containerSize, isFirstLayout: true))
        containerView.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        containerView.alpha = 0.0
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = TlkHudToastLayout.cornerRadius
        self.view.addSubview(containerView)
        self.containerView = containerView

        self.effectView = tlkHudBlurBox(containerView, light: self.light)

        let image: UIImage
        if let icon = self.icon {
            image = icon
        } else {
            let ringSide = TlkHudToastLayout.ringSide
            let color = TlkHudPalette.foreground(light: self.light).color
            image = UIGraphicsImageRenderer(size: CGSize(width: ringSide, height: ringSide), format: tlkHudImageFormat()).image { rendererContext in
                let context = rendererContext.cgContext
                context.setStrokeColor(color.cgColor)
                context.setLineWidth(TlkHudToastLayout.ringLineWidth)
                context.strokeEllipse(in: TlkHudToastLayout.ringRect())
            }
        }
        let iconView = UIImageView(image: image)
        iconView.frame = TlkHudToastLayout.iconFrame(containerWidth: containerView.frame.width, iconSize: iconView.frame.size, isShield: self.isShield)
        containerView.addSubview(iconView)
        self.iconView = iconView

        let spinner = TlkHudSpinnerView(frame: spinnerFrame, light: self.light, style: .toast)
        containerView.addSubview(spinner)
        self.spinner = spinner

        let label = self.makeLabel()
        self.label = label
        let labelSize = label.sizeThatFits(CGSize(width: TlkHudToastLayout.labelFitWidth(containerWidth: containerView.frame.width), height: CGFloat.greatestFiniteMagnitude))
        label.frame = TlkHudToastLayout.labelFrame(containerSize: containerView.frame.size, labelSize: labelSize)
        containerView.addSubview(label)
    }

    func dismiss(success completion: @escaping () -> Void, increasedDelay: Bool) {
        self.loadViewIfNeeded()
        guard let containerView = self.containerView else {
            completion()
            return
        }
        let startCheck: (() -> Void)?
        if self.isShield || self.showCheck {
            startCheck = { [weak self] in
                self?.spinner?.setSucceed()
            }
        } else {
            startCheck = nil
        }
        tlkHudPopAndDismiss(containerView, fadeOutDelay: TlkHudMotion.successFadeOutDelay(increased: increasedDelay), requireFinished: false, startCheck: startCheck, completion: completion)
    }

    override var canBecomeFirstResponder: Bool {
        return false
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
