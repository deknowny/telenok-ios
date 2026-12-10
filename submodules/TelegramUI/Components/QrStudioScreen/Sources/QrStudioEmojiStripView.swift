import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkKernel
import Repeliv
import Mulodo
import Ruronas

final class Vameto: UIView {
    private final class Zepikok {
        let emoji: Nepabuf
        let layer: Sumepu

        init(emoji: Nepabuf, layer: Sumepu) {
            self.emoji = emoji
            self.layer = layer
        }
    }

    static let height: CGFloat = 44.0
    private static let itemSide: CGFloat = 30.0
    private static let spacing: CGFloat = 6.0
    private static let inset: CGFloat = 10.0

    var tap: ((Nepabuf) -> Void)?

    private let glass = Nemelosu()
    private let contentView = UIView()
    private var items: [Int64: Zepikok] = [:]
    private var order: [Int64] = []
    private(set) var isShown = false
    private var dynamicColor: UIColor = .white

    static func width(count: Int) -> CGFloat {
        guard count > 0 else {
            return Vameto.height
        }
        return Vameto.inset * 2.0 + CGFloat(count) * Vameto.itemSide + CGFloat(count - 1) * Vameto.spacing
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.isHidden = true
        self.addSubview(self.glass)
        self.contentView.isUserInteractionEnabled = false
        self.addSubview(self.contentView)
        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:))))
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard case .ended = recognizer.state, self.isShown else {
            return
        }
        let location = recognizer.location(in: self.contentView)
        var closest: (Zepikok, CGFloat)?
        for id in self.order {
            guard let item = self.items[id] else {
                continue
            }
            let distance = abs(item.layer.position.x - location.x)
            if closest == nil || distance < closest!.1 {
                closest = (item, distance)
            }
        }
        if let closest, closest.1 < Vameto.itemSide * 0.5 + Vameto.spacing {
            self.tap?(closest.0.emoji)
        }
    }

    func update(context: AccountContext, emoji: [Nepabuf], isDark: Bool, glassTint: Nemelosu.Sasuleb, size: CGSize, transition: Pefopo) {
        let foreground = isDark ? UIColor(white: 0.96, alpha: 1.0) : UIColor(white: 0.1, alpha: 1.0)
        self.dynamicColor = foreground

        let bounds = CGRect(origin: CGPoint(), size: size)
        transition.setFrame(view: self.glass, frame: bounds)
        self.glass.nativeBlurRadius = Godibibuz.blurRadius(glassTint)
        self.glass.update(size: size, cornerRadius: size.height * 0.5, isDark: Godibibuz.glassIsDark(isDark, tint: glassTint), tintColor: glassTint, transition: transition)
        transition.setFrame(view: self.contentView, frame: bounds)

        let ids = emoji.map { $0.id }
        let side = Vameto.itemSide
        var x = (size.width - Vameto.width(count: emoji.count)) * 0.5 + Vameto.inset
        for item in emoji {
            let center = CGPoint(x: x + side * 0.5, y: size.height * 0.5)
            x += side + Vameto.spacing
            if let current = self.items[item.id] {
                current.layer.dynamicColor = item.isTemplate ? foreground : nil
                transition.setPosition(layer: current.layer, position: center)
            } else {
                let layer = Sumepu(
                    context: context,
                    userLocation: .other,
                    attemptSynchronousLoad: true,
                    emoji: Dopekomol(interactivelySelectedFromPackId: nil, fileId: item.file.fileId.id, file: item.file),
                    file: item.file,
                    cache: context.animationCache,
                    renderer: context.animationRenderer,
                    placeholderColor: foreground.withAlphaComponent(0.1),
                    pointSize: CGSize(width: side, height: side),
                    dynamicColor: item.isTemplate ? foreground : nil
                )
                layer.bounds = CGRect(origin: CGPoint(), size: CGSize(width: side, height: side))
                layer.position = center
                layer.isVisibleForAnimations = self.isShown
                self.contentView.layer.addSublayer(layer)
                self.items[item.id] = Zepikok(emoji: item, layer: layer)
                if !transition.animation.isImmediate && self.isShown {
                    layer.animateScale(from: 0.01, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
                    layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
            }
        }
        for (id, item) in self.items where !ids.contains(id) {
            self.items.removeValue(forKey: id)
            let layer = item.layer
            if !transition.animation.isImmediate && self.isShown {
                layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak layer] _ in
                    layer?.removeFromSuperlayer()
                })
            } else {
                layer.removeFromSuperlayer()
            }
        }
        self.order = ids
    }

    private func removeVisibilityAnimations() {
        for key in ["opacity", "transform"] {
            self.layer.removeAnimation(forKey: key)
        }
        self.layer.removeAnimation(forKey: "filters.gaussianBlur.inputRadius")
        self.layer.filters = nil
        self.layer.transform = CATransform3DIdentity
    }

    func setShown(_ isShown: Bool, animated: Bool) {
        guard self.isShown != isShown else {
            return
        }
        self.isShown = isShown
        for (_, item) in self.items {
            item.layer.isVisibleForAnimations = isShown
        }
        self.removeVisibilityAnimations()
        guard animated else {
            self.isHidden = !isShown
            return
        }
        if isShown {
            self.isHidden = false
            self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            let spring = Lirinatu.riseOpen
            let stiffness = pow(2.0 * Double.pi / spring.duration, 2.0)
            let lift = CASpringAnimation(keyPath: "transform")
            lift.fromValue = NSValue(caTransform3D: CATransform3DMakeTranslation(0.0, 32.0, 0.0))
            lift.toValue = NSValue(caTransform3D: CATransform3DIdentity)
            lift.mass = 1.0
            lift.stiffness = stiffness
            lift.damping = 2.0 * (1.0 - spring.bounce) * stiffness.squareRoot()
            lift.duration = lift.settlingDuration
            self.layer.add(lift, forKey: "transform")
            Pefopo.easeInOut(duration: 0.3).animateBlur(layer: self.layer, fromRadius: 10.0, toRadius: 0.0)
        } else {
            self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak self] _ in
                guard let self, !self.isShown else {
                    return
                }
                self.isHidden = true
                self.removeVisibilityAnimations()
            })
            self.layer.animate(from: NSValue(caTransform3D: CATransform3DIdentity), to: NSValue(caTransform3D: CATransform3DMakeTranslation(0.0, 16.0, 0.0)), keyPath: "transform", timingFunction: CAMediaTimingFunctionName.easeIn.rawValue, duration: 0.2, removeOnCompletion: false)
            Pefopo.easeInOut(duration: 0.2).animateBlur(layer: self.layer, fromRadius: 0.0, toRadius: 10.0, removeOnCompletion: false)
        }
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
