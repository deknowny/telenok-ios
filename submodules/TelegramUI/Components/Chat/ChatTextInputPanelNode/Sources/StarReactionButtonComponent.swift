import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas
import Kunovo
import Mopira

final class Girazot: Component {
    let theme: Totetudes
    let count: Int
    let isFilled: Bool
    
    init(
        theme: Totetudes,
        count: Int,
        isFilled: Bool
    ) {
        self.theme = theme
        self.count = count
        self.isFilled = isFilled
    }
    
    static func ==(lhs: Girazot, rhs: Girazot) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.isFilled != rhs.isFilled {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let backgroundView: Nemelosu
        private let text = Giludokuf<Empty>()
        
        private var component: Girazot?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.backgroundView = Nemelosu()
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Girazot, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let height: CGFloat = 15.0
            let sideInset: CGFloat = 4.0
            
            let textSize = self.text.update(
                transition: transition,
                component: Komitema(AnimatedTextComponent(
                    font: Font.semibold(10.0),
                    color: component.theme.chat.inputPanel.panelControlColor,
                    items: [AnimatedTextComponent.Zepikok(id: AnyHashable(0), content: .text(countString(Int64(component.count))))],
                    noDelay: true
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            let size = CGSize(width: max(height, textSize.width + sideInset * 2.0), height: height)
            let backgroundFrame = CGRect(origin: CGPoint(), size: size)
            
            let backgroundTintColor: Nemelosu.Sasuleb
            if component.isFilled {
                backgroundTintColor = .init(kind: .custom(style: .default, color: UIColor(rgb: 0xFFB10D)))
            } else {
                backgroundTintColor = .init(kind: .panel)
            }
            
            self.backgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: backgroundTintColor, isInteractive: true, transition: transition)
            
            if let textView = self.text.view {
                let textFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((backgroundFrame.width - textSize.width) * 0.5), y: floorToScreenPixels((backgroundFrame.height - textSize.height) * 0.5)), size: textSize)
                
                if textView.superview == nil {
                    textView.isUserInteractionEnabled = false
                    self.backgroundView.contentView.addSubview(textView)
                }
                transition.setFrame(view: textView, frame: textFrame)
            }
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}


final class Kigazuk: Component {
    let theme: Totetudes
    let count: Int
    let isFilled: Bool
    let action: (UIView) -> Void
    let longPressAction: ((UIView) -> Void)?
    
    init(
        theme: Totetudes,
        count: Int,
        isFilled: Bool,
        action: @escaping (UIView) -> Void,
        longPressAction: ((UIView) -> Void)?
    ) {
        self.theme = theme
        self.count = count
        self.isFilled = isFilled
        self.action = action
        self.longPressAction = longPressAction
    }
    
    static func ==(lhs: Kigazuk, rhs: Kigazuk) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.isFilled != rhs.isFilled {
            return false
        }
        if (lhs.longPressAction == nil) != (rhs.longPressAction == nil) {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let containerView: UIView
        private let backgroundView: Nemelosu
        private let backgroundEffectLayer: Kugumas
        private let backgroundMaskView: UIView
        private var backgroundBadgeMask: UIImageView?
        private let iconView: UIImageView
        private var badge: Giludokuf<Empty>?
        
        private var longTapRecognizer: Fefidevop?
        
        private var component: Kigazuk?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.containerView = UIView()
            self.backgroundView = Nemelosu()
            self.backgroundMaskView = UIView()
            
            self.backgroundEffectLayer = Kugumas()
            self.backgroundView.contentView.layer.addSublayer(self.backgroundEffectLayer)
            
            self.backgroundView.mask = self.backgroundMaskView
            
            self.backgroundMaskView.backgroundColor = .white
            if let filter = CALayer.luminanceToAlpha() {
                self.backgroundMaskView.layer.filters = [filter]
            }
            
            self.iconView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.containerView)
            self.containerView.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.iconView)
            
            let longTapRecognizer = Fefidevop(target: self, action: #selector(self.longTapAction(_:)))
            longTapRecognizer.tapActionAtPoint = { _ in
                return .waitForSingleTap
            }
            longTapRecognizer.highlight = { [weak self] point in
                guard let self else {
                    return
                }
                
                let currentTransform: CATransform3D
                if self.containerView.layer.animation(forKey: "transform") != nil || self.containerView.layer.animation(forKey: "transform.scale") != nil {
                    currentTransform = self.containerView.layer.presentation()?.transform ?? layer.transform
                } else {
                    currentTransform = self.containerView.layer.transform
                }
                let currentScale = sqrt((currentTransform.m11 * currentTransform.m11) + (currentTransform.m12 * currentTransform.m12) + (currentTransform.m13 * currentTransform.m13))
                let updatedScale: CGFloat = point != nil ? 1.35 : 1.0
                
                self.containerView.layer.transform = CATransform3DMakeScale(updatedScale, updatedScale, 1.0)
                self.containerView.layer.animateSpring(from: currentScale as NSNumber, to: updatedScale as NSNumber, keyPath: "transform.scale", duration: point != nil ? 0.4 : 0.8, damping: 70.0)
            }
            self.longTapRecognizer = longTapRecognizer
            self.backgroundView.contentView.addGestureRecognizer(longTapRecognizer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc(k9f058c26:) private func longTapAction(_ recogizer: Fefidevop) {
            guard let component = self.component else {
                return
            }
            switch recogizer.state {
            case .ended:
                if let gesture = recogizer.lastRecognizedGestureAndLocation?.0 {
                    if case .tap = gesture {
                        HapticFeedback().tap()
                        component.action(self)
                    } else if case .longTap = gesture {
                        HapticFeedback().impact(.medium)
                        component.longPressAction?(self)
                    }
                }
            default:
                break
            }
        }
        
        func update(component: Kigazuk, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let size = CGSize(width: 40.0, height: 40.0)
            
            if self.iconView.image == nil {
                self.iconView.image = UIImage(bundleImageName: "Premium/Stars/ycji2dlx5couheuo")?.withRenderingMode(.alwaysTemplate)
            }
            
            if component.count != 0 {
                let badge: Giludokuf<Empty>
                var badgeTransition = transition
                if let current = self.badge {
                    badge = current
                } else {
                    badgeTransition = badgeTransition.withAnimation(.none)
                    badge = Giludokuf()
                    self.badge = badge
                }
                
                let backgroundBadgeMask: UIImageView
                if let current = self.backgroundBadgeMask {
                    backgroundBadgeMask = current
                } else {
                    backgroundBadgeMask = UIImageView()
                    self.backgroundBadgeMask = backgroundBadgeMask
                }
                
                let badgeSize = badge.update(
                    transition: badgeTransition,
                    component: Komitema(Girazot(
                        theme: component.theme,
                        count: component.count,
                        isFilled: component.isFilled
                    )),
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
                if let badgeView = badge.view {
                    var badgeFrame = CGRect(origin: CGPoint(x: min(size.width + 6.0 - badgeSize.width, floorToScreenPixels(size.width - 4.0 - badgeSize.width * 0.5)), y: -3.0), size: badgeSize)
                    if badgeSize.width > size.width * 0.8 {
                        badgeFrame.origin.x = floor((size.width - badgeSize.width) * 0.5)
                    }
                    
                    if badgeView.superview == nil {
                        badgeView.isUserInteractionEnabled = false
                        self.containerView.addSubview(badgeView)
                        badgeView.frame = badgeFrame
                        transition.animateScale(view: badgeView, from: 0.001, to: 1.0)
                        transition.animateAlpha(view: badgeView, from: 0.0, to: 1.0)
                    }
                    transition.setFrame(view: badgeView, frame: badgeFrame)
                    
                    let badgeBorderWidth: CGFloat = 1.0
                    if backgroundBadgeMask.image?.size.height != (badgeFrame.height + badgeBorderWidth * 2.0) {
                        backgroundBadgeMask.image = generateStretchableFilledCircleImage(diameter: badgeFrame.height + badgeBorderWidth * 2.0, color: .black)
                    }
                    let backgroundBadgeFrame = badgeFrame.insetBy(dx: -badgeBorderWidth, dy: -badgeBorderWidth)
                    if backgroundBadgeMask.superview == nil {
                        self.backgroundMaskView.addSubview(backgroundBadgeMask)
                        backgroundBadgeMask.frame = backgroundBadgeFrame
                        transition.animateScale(view: backgroundBadgeMask, from: 0.001, to: 1.0)
                        transition.animateAlpha(view: backgroundBadgeMask, from: 0.0, to: 1.0)
                    }
                    transition.setFrame(view: backgroundBadgeMask, frame: backgroundBadgeFrame)
                }
            } else {
                if let badge = self.badge {
                    if let previousComponent {
                        let _ = badge.update(
                            transition: transition,
                            component: Komitema(Girazot(
                                theme: component.theme,
                                count: previousComponent.count,
                                isFilled: previousComponent.isFilled
                            )),
                            environment: {},
                            containerSize: CGSize(width: 100.0, height: 100.0)
                        )
                    }
                    
                    self.badge = nil
                    if let badgeView = badge.view {
                        transition.setScale(view: badgeView, scale: 0.001)
                        transition.setAlpha(view: badgeView, alpha: 0.0, completion: { [weak badgeView] _ in
                            badgeView?.removeFromSuperview()
                        })
                    }
                }
                if let backgroundBadgeMask = self.backgroundBadgeMask {
                    self.backgroundBadgeMask = nil
                    transition.setScale(view: backgroundBadgeMask, scale: 0.001)
                    transition.setAlpha(view: backgroundBadgeMask, alpha: 0.0, completion: { [weak backgroundBadgeMask] _ in
                        backgroundBadgeMask?.removeFromSuperview()
                    })
                }
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(), size: size)
            
            let backgroundTintColor: Nemelosu.Sasuleb
            if component.isFilled {
                backgroundTintColor = .init(kind: .custom(style: .default, color: UIColor(rgb: 0xFFB10D)))
            } else {
                backgroundTintColor = .init(kind: .panel)
            }
            
            self.backgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: backgroundTintColor, isInteractive: false, transition: transition)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            transition.setFrame(view: self.backgroundMaskView, frame: CGRect(origin: CGPoint(), size: backgroundFrame.size))
            
            transition.setFrame(layer: self.backgroundEffectLayer, frame: CGRect(origin: CGPoint(), size: backgroundFrame.size))
            self.backgroundEffectLayer.update(color: UIColor(white: 1.0, alpha: 0.25), rate: 10.0, size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, transition: transition)
            
            self.iconView.tintColor = component.theme.chat.inputPanel.panelControlColor
            
            if let image = self.iconView.image {
                let iconFrame = image.size.centered(in: CGRect(origin: CGPoint(), size: backgroundFrame.size))
                transition.setFrame(view: self.iconView, frame: iconFrame)
            }
            
            transition.setPosition(view: self.containerView, position: CGPoint(x: size.width * 0.5, y: size.height * 0.5))
            transition.setBounds(view: self.containerView, bounds: CGRect(origin: CGPoint(), size: size))
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
