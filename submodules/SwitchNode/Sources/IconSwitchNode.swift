import Foundation
import TlkCanvas
import UIKit
import TlkMotion
import TKRender

// The icon switch is ours (group 13, O3.3): a UISwitch with an on/off glyph (or a lock) riding on the knob.
// It replaces TGIconSwitchView of LegacyComponents; the numbers (icon offsets, 30 pt threshold,
// 0.25 s fades, the 0.5 s spring of mass 3 / stiffness 1000 / damping 75) are the old ones. As the old one, only
// the first switch created follows its knob while dragged (TlkIconSwitchKnobFollow); the rest switch on value change.

private var iconSwitchKnobFollow = TlkIconSwitchKnobFollow()

private final class Fefudi: CALayer {
    override func setNeedsDisplay() {
    }
}

private enum IconSwitchImages {
    static let on: UIImage? = UIImage(bundleImageName: "Item List/rxjb3kbdwkzmepyxrhd57trxdeubm")
    static let off: UIImage? = UIImage(bundleImageName: "Item List/u6ay66xoaqwatgymllqf2b77qawkrwa")
    static let lock: UIImage? = UIImage(bundleImageName: "Item List/ai3wx4jcpcggprrwccuzavq")
}

private func iconSwitchSpringScale(_ layer: CALayer, from: CGFloat, to: CGFloat) {
    let animation = CASpringAnimation(keyPath: "transform.scale")
    animation.mass = CGFloat(TlkIconSwitchMotion.grow.mass)
    animation.stiffness = CGFloat(TlkIconSwitchMotion.grow.stiffness)
    animation.damping = CGFloat(TlkIconSwitchMotion.grow.damping)
    animation.duration = TlkIconSwitchMotion.grow.duration
    animation.timingFunction = CAMediaTimingFunction(name: .linear)
    animation.fromValue = from as NSNumber
    animation.toValue = to as NSNumber
    animation.isRemovedOnCompletion = true
    animation.fillMode = .forwards
    let k = Float(UIView.animationDurationFactor())
    if k != 0.0 && k != 1.0 {
        animation.speed = 1.0 / k
    }
    layer.add(animation, forKey: "transform.scale")
}

private final class Venenot: UISwitch {
    override class var layerClass: AnyClass {
        return Fefudi.self
    }

    private let offIconView = UIImageView(image: IconSwitchImages.off)
    private let onIconView = UIImageView(image: IconSwitchImages.on)
    private var positiveContentColor: UIColor?
    private var negativeContentColor: UIColor?
    private var stateIsOn = false
    private var isLocked: Bool?
    private var handlePositionObservation: NSKeyValueObservation?

    override init(frame: CGRect) {
        super.init(frame: frame)

        if #available(iOS 26.0, *) {
            self.layer.cornerRadius = 14.0
        } else {
            self.layer.cornerRadius = 17.0
        }
        self.backgroundColor = .red
        self.tintColor = .red

        self.updateIconFrame()

        if let handleView = self.findHandleView() {
            handleView.addSubview(self.onIconView)
            handleView.addSubview(self.offIconView)
        }
        // The knob's layer position is what UIKit moves while the switch is dragged; the stock watched it for the
        // first switch of the process only (dispatch_once), even when that switch had no knob view.
        if iconSwitchKnobFollow.claim(), let handleView = self.findHandleView() {
            self.handlePositionObservation = handleView.layer.observe(\.position, options: [.new]) { [weak self] _, change in
                guard let self, let position = change.newValue else {
                    return
                }
                self.updateState(position.x > 30.0, animated: true, force: false)
            }
        }

        self.onIconView.alpha = 0.0

        self.addTarget(self, action: #selector(self.currentValueChanged), for: .valueChanged)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.handlePositionObservation?.invalidate()
    }

    private func findHandleView() -> UIView? {
        guard let root = self.subviews.first else {
            return nil
        }
        if #available(iOS 26.0, *) {
            return root.subviews.last
        } else if #available(iOS 13.0, *) {
            guard root.subviews.count > 1 else {
                return root.subviews.last
            }
            return root.subviews[1].subviews.last
        } else {
            return root.subviews.last
        }
    }

    override func setOn(_ on: Bool, animated: Bool) {
        super.setOn(on, animated: animated)
        self.updateState(on, animated: animated, force: true)
    }

    private var showsLockGlyph: Bool {
        return self.isLocked == true || self.positiveContentColor == UIColor.clear
    }

    private func updateIconFrame() {
        var offset = CGPoint()
        if #available(iOS 26.0, *) {
            offset = CGPoint(x: -10.0, y: -9.0 - UIScreenPixel)
        } else if #available(iOS 12.0, *) {
            offset = CGPoint(x: -7.0, y: -3.0)
        }

        let offY: CGFloat = self.showsLockGlyph ? 12.5 : 14.5
        self.offIconView.frame = self.offIconView.bounds.offsetBy(dx: floorToScreenPixels(21.5) + offset.x, dy: floorToScreenPixels(offY) + offset.y)
        self.onIconView.frame = self.onIconView.bounds.offsetBy(dx: 20.0 + offset.x, dy: 15.0 + offset.y)
    }

    private func updateState(_ on: Bool, animated: Bool, force: Bool) {
        guard self.stateIsOn != on || force else {
            return
        }
        self.stateIsOn = on

        self.onIconView.alpha = on ? 1.0 : 0.0
        self.offIconView.alpha = on ? 0.0 : 1.0

        if animated {
            let hiding = on ? self.offIconView : self.onIconView
            let showing = on ? self.onIconView : self.offIconView
            let shrinkScale = CGFloat(TlkIconSwitchMotion.shrinkScale)
            hiding.layer.animateAlpha(from: 1.0, to: 0.0, duration: TlkIconSwitchMotion.fade.duration, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
            hiding.layer.animateScale(from: 1.0, to: shrinkScale, duration: TlkIconSwitchMotion.shrink.duration, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
            showing.layer.animateAlpha(from: 0.0, to: 1.0, duration: TlkIconSwitchMotion.fade.duration, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
            iconSwitchSpringScale(showing.layer, from: shrinkScale, to: 1.0)
        }
    }

    func setPositiveContentColor(_ color: UIColor) {
        self.positiveContentColor = color
        self.onIconView.image = generateTintedImage(image: IconSwitchImages.on, color: color)

        if color == UIColor.clear {
            self.tintColor = nil
            self.backgroundColor = nil
            self.offIconView.alpha = self.isLocked == true ? 1.0 : 0.0
            self.onIconView.isHidden = true
        } else {
            self.tintColor = .red
            self.backgroundColor = .red
        }
    }

    func setNegativeContentColor(_ color: UIColor) {
        self.negativeContentColor = color
        let source = self.showsLockGlyph ? IconSwitchImages.lock : IconSwitchImages.off
        self.offIconView.image = generateTintedImage(image: source, color: color)
        let imageSize = self.offIconView.image?.size ?? CGSize()
        self.offIconView.frame = CGRect(origin: self.offIconView.frame.origin, size: imageSize)
        self.updateIconFrame()
    }

    func updateIsLocked(_ isLocked: Bool) {
        guard self.isLocked != isLocked else {
            return
        }
        self.isLocked = isLocked

        if self.positiveContentColor == UIColor.clear {
            let offIconView = self.offIconView
            UIView.animate(withDuration: TlkIconSwitchMotion.lockFade.duration, animations: {
                offIconView.alpha = isLocked ? 1.0 : 0.0
            })
            self.onIconView.isHidden = true
        } else {
            self.offIconView.alpha = 1.0
            self.offIconView.isHidden = false
            self.onIconView.isHidden = false
        }

        if let negativeContentColor = self.negativeContentColor {
            self.setNegativeContentColor(negativeContentColor)
        }
        self.updateIconFrame()
    }

    @objc(kc326356a) private func currentValueChanged() {
        self.updateState(self.isOn, animated: true, force: false)
    }
}

open class Febalos: TKDisplayNode {
    public var valueUpdated: ((Bool) -> Void)?

    public var frameColor = UIColor(rgb: 0xe0e0e0) {
        didSet {
            if self.isNodeLoaded {
                (self.view as! UISwitch).tintColor = self.frameColor
            }
        }
    }
    public var handleColor = UIColor(rgb: 0xffffff) {
        didSet {
            if self.isNodeLoaded {
                //(self.view as! UISwitch).thumbTintColor = self.handleColor
            }
        }
    }
    public var contentColor = UIColor(rgb: 0x42d451) {
        didSet {
            if self.isNodeLoaded {
                (self.view as! UISwitch).onTintColor = self.contentColor
            }
        }
    }
    public var positiveContentColor = UIColor(rgb: 0x00ff00) {
        didSet {
            if self.isNodeLoaded {
                (self.view as! Venenot).setPositiveContentColor(self.positiveContentColor)
            }
        }
    }
    public var negativeContentColor = UIColor(rgb: 0xff0000) {
        didSet {
            if self.isNodeLoaded {
                (self.view as! Venenot).setNegativeContentColor(self.negativeContentColor)
            }
        }
    }

    private var _isOn: Bool = false
    public var isOn: Bool {
        get {
            return self._isOn
        } set(value) {
            if (value != self._isOn) {
                self._isOn = value
                if self.isNodeLoaded {
                    (self.view as! UISwitch).setOn(value, animated: false)
                }
            }
        }
    }

    private var _isLocked: Bool = false

    override public init() {
        super.init()

        self.setViewBlock({
            return Venenot(frame: CGRect())
        })
    }

    override open func didLoad() {
        super.didLoad()

        (self.view as! UISwitch).backgroundColor = self.backgroundColor
        (self.view as! UISwitch).tintColor = self.frameColor
        (self.view as! UISwitch).onTintColor = self.contentColor
        (self.view as? Venenot)?.updateIsLocked(self._isLocked)
        (self.view as! Venenot).setNegativeContentColor(self.negativeContentColor)
        (self.view as! Venenot).setPositiveContentColor(self.positiveContentColor)

        (self.view as! UISwitch).setOn(self._isOn, animated: false)

        (self.view as! UISwitch).addTarget(self, action: #selector(switchValueChanged(_:)), for: .valueChanged)
    }

    public func setOn(_ value: Bool, animated: Bool) {
        self._isOn = value
        if self.isNodeLoaded {
            (self.view as! UISwitch).setOn(value, animated: animated)
        }
    }

    public func updateIsLocked(_ value: Bool) {
        if self._isLocked == value {
            return
        }
        self._isLocked = value
        if self.isNodeLoaded {
            (self.view as? Venenot)?.updateIsLocked(value)
        }
    }

    override open func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: 51.0, height: 31.0)
    }

    @objc func switchValueChanged(_ view: UISwitch) {
        self.valueUpdated?(view.isOn)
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
