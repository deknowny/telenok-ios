import UIKit
import TlkLens

/// The recording progress ring around the story's round video reply: TGVideoMessageRingView
/// (submodules/LegacyComponents/Sources/TGVideoMessageRingView.m@4586e98de3) in Swift. Geometry and colour are
/// TlkRoundReplyRules' (the stock's literals).
public final class TlkRoundReplyRingView: UIView {
    public var accentColor: UIColor = UIColor(white: TlkRoundReplyRules.ringWhite, alpha: TlkRoundReplyRules.ringAlpha)

    public var value: CGFloat = 0.0 {
        didSet {
            self.setNeedsDisplay()
        }
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func draw(_ rect: CGRect) {
        guard let arc = TlkRoundReplyRules.ringArc(side: rect.size.width, value: self.value), let context = UIGraphicsGetCurrentContext() else {
            return
        }
        context.setFillColor(self.accentColor.cgColor)

        let path = CGMutablePath()
        let center = CGPoint(x: rect.size.width / 2.0, y: rect.size.height / 2.0)
        path.addArc(center: center, radius: arc.radius, startAngle: arc.startAngle, endAngle: arc.endAngle, clockwise: false)
        let stroked = path.copy(strokingWithWidth: TlkRoundReplyRules.ringLineWidth, lineCap: .round, lineJoin: .miter, miterLimit: 10.0)
        context.addPath(stroked)
        context.fillPath()
    }
}

/// The moving highlight over the circle before the first frames: TGVideoMessageShimmerEffectForegroundView.
private final class TlkRoundReplyShimmerSweepView: UIView {
    private let imageContainerView = UIView()
    private let imageView = UIView()
    private let size: CGFloat

    private var hasContainerSize = false
    private var absoluteRect: CGRect = .zero
    private var containerSize: CGSize = .zero

    init(size: CGFloat, alpha: CGFloat) {
        self.size = size
        super.init(frame: .zero)

        self.clipsToBounds = true
        self.imageContainerView.addSubview(self.imageView)
        self.addSubview(self.imageContainerView)

        let imageSize = CGSize(width: size, height: TlkRoundReplyRules.shimmerImageHeight)
        UIGraphicsBeginImageContextWithOptions(imageSize, false, 0.0)
        if let context = UIGraphicsGetCurrentContext() {
            let bounds = CGRect(origin: .zero, size: imageSize)
            context.clear(bounds)
            context.clip(to: bounds)

            let transparent = UIColor(white: 1.0, alpha: 0.0).cgColor
            let peak = UIColor(white: 1.0, alpha: alpha).cgColor
            let locations: [CGFloat] = [0.0, 0.5, 1.0]
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [transparent, peak, transparent] as CFArray, locations: locations) {
                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size, y: 0.0), options: [])
            }
        }
        let cap = TlkRoundReplyRules.shimmerStretchCap
        let image = UIGraphicsGetImageFromCurrentImageContext()?.stretchableImage(withLeftCapWidth: cap, topCapHeight: cap)
        UIGraphicsEndImageContext()

        if let image {
            self.imageView.backgroundColor = UIColor(patternImage: image)
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func updateAbsoluteRect(_ absoluteRect: CGRect, containerSize: CGSize) {
        self.hasContainerSize = true

        let previousAbsoluteRect = self.absoluteRect
        let previousContainerSize = self.containerSize
        self.absoluteRect = absoluteRect
        self.containerSize = containerSize

        if previousContainerSize != containerSize {
            self.setupAnimation()
        }
        if previousAbsoluteRect != absoluteRect {
            self.imageContainerView.frame = CGRect(x: -absoluteRect.origin.x, y: -absoluteRect.origin.y, width: containerSize.width, height: containerSize.height)
        }
    }

    private func setupAnimation() {
        if !self.hasContainerSize {
            return
        }
        let gradientWidth = self.size
        self.imageView.frame = CGRect(x: -gradientWidth, y: 0.0, width: gradientWidth, height: self.containerSize.height)

        let sweep = TlkRoundReplyRules.shimmerSweep(gradientWidth: gradientWidth, containerWidth: self.containerSize.width)
        let animation = CABasicAnimation(keyPath: "position.x")
        animation.fromValue = sweep.from
        animation.toValue = sweep.to
        animation.duration = TlkRoundReplyRules.shimmerSweepDuration
        animation.repeatCount = .infinity
        animation.beginTime = TlkRoundReplyRules.shimmerSweepBeginTime
        self.imageView.layer.add(animation, forKey: "position")
    }
}

/// The circle's placeholder shimmer: TGVideoMessageShimmerView — an inner sweep and a 1-point border sweep, both
/// screen-blended, clipped to a circular-curve circle.
public final class TlkRoundReplyShimmerView: UIView {
    private let effectView: TlkRoundReplyShimmerSweepView
    private let borderView: UIView
    private let borderMaskView: UIView
    private let borderEffectView: TlkRoundReplyShimmerSweepView

    override public init(frame: CGRect) {
        self.effectView = TlkRoundReplyShimmerSweepView(size: TlkRoundReplyRules.shimmerSize, alpha: TlkRoundReplyRules.shimmerAlpha)
        self.borderView = UIView(frame: CGRect(origin: .zero, size: frame.size))
        self.borderMaskView = UIView(frame: CGRect(origin: .zero, size: frame.size))
        self.borderEffectView = TlkRoundReplyShimmerSweepView(size: TlkRoundReplyRules.shimmerBorderSize, alpha: TlkRoundReplyRules.shimmerBorderAlpha)

        super.init(frame: frame)

        self.clipsToBounds = true
        self.layer.cornerRadius = frame.size.width / 2.0
        self.layer.cornerCurve = .circular

        self.effectView.layer.compositingFilter = "screenBlendMode"
        self.effectView.frame = self.bounds

        self.borderMaskView.layer.borderWidth = TlkRoundReplyRules.shimmerBorderWidth
        self.borderMaskView.layer.borderColor = UIColor.white.cgColor
        self.borderMaskView.layer.cornerRadius = frame.size.width / 2.0
        self.borderMaskView.layer.cornerCurve = .circular
        self.borderView.mask = self.borderMaskView

        self.borderEffectView.layer.compositingFilter = "screenBlendMode"
        self.borderEffectView.frame = self.bounds

        self.addSubview(self.effectView)
        self.addSubview(self.borderView)
        self.borderView.addSubview(self.borderEffectView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public func updateAbsoluteRect(_ absoluteRect: CGRect, containerSize: CGSize) {
        self.effectView.updateAbsoluteRect(absoluteRect, containerSize: containerSize)
        self.borderEffectView.updateAbsoluteRect(absoluteRect, containerSize: containerSize)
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
