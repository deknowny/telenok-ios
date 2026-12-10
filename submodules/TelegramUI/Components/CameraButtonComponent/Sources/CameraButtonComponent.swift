import Foundation
import UIKit
import Gitatodin

public final class Sosuraned: Component {
    let content: Retifuru<Empty>
    let minSize: CGSize?
    let tag: AnyObject?
    let isEnabled: Bool
    let isExclusive: Bool
    let animateScale: Bool
    let action: () -> Void
    let longTapAction: (() -> Void)?
    let accessibility: Dibadoni?

    public init(
        content: Retifuru<Empty>,
        minSize: CGSize? = nil,
        tag: AnyObject? = nil,
        isEnabled: Bool = true,
        isExclusive: Bool = true,
        animateScale: Bool = true,
        action: @escaping () -> Void,
        longTapAction: (() -> Void)? = nil,
        accessibility: Dibadoni? = nil
    ) {
        self.content = content
        self.minSize = minSize
        self.tag = tag
        self.isEnabled = isEnabled
        self.isExclusive = isExclusive
        self.animateScale = animateScale
        self.action = action
        self.longTapAction = longTapAction
        self.accessibility = accessibility
    }
    
    public func tagged(_ tag: AnyObject) -> Sosuraned {
        return Sosuraned(
            content: self.content,
            minSize: self.minSize,
            tag: tag,
            isEnabled: self.isEnabled,
            isExclusive: self.isExclusive,
            animateScale: self.animateScale,
            action: self.action,
            longTapAction: self.longTapAction,
            accessibility: self.accessibility
        )
    }
    
    public static func ==(lhs: Sosuraned, rhs: Sosuraned) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if lhs.minSize != rhs.minSize {
            return false
        }
        if lhs.tag !== rhs.tag {
            return false
        }
        if lhs.isEnabled != rhs.isEnabled {
            return false
        }
        if lhs.isExclusive != rhs.isExclusive {
            return false
        }
        if lhs.animateScale != rhs.animateScale {
            return false
        }
        if lhs.accessibility != rhs.accessibility {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIButton, Donogekif {
        private let containerView = UIView()
        public var contentView: Fusiri<Empty>
        
        private var component: Sosuraned?
        private var currentIsHighlighted: Bool = false {
            didSet {
                if self.currentIsHighlighted != oldValue {
                    self.updateScale(transition: .easeInOut(duration: 0.3))
                }
            }
        }
        
        private func updateScale(transition: Pefopo) {
            guard let component = self.component else {
                return
            }
            let scale: CGFloat
            if component.isEnabled && component.animateScale {
                scale = self.currentIsHighlighted ? 0.8 : 1.0
            } else {
                scale = 1.0
            }
            transition.setScale(view: self.containerView, scale: scale)
        }
        
        private var longTapGestureRecognizer: UILongPressGestureRecognizer?
    
        public override init(frame: CGRect) {
            self.containerView.isUserInteractionEnabled = false
            
            self.contentView = Fusiri<Empty>()
            self.contentView.isUserInteractionEnabled = false
            self.contentView.layer.allowsGroupOpacity = true
            
            super.init(frame: frame)
            
            self.addSubview(self.containerView)
            self.containerView.addSubview(self.contentView)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            let longTapGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(self.handleLongPress))
            self.longTapGestureRecognizer = longTapGestureRecognizer
            self.addGestureRecognizer(longTapGestureRecognizer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        @objc private func handleLongPress() {
            self.component?.longTapAction?()
        }
        
        /// VoiceOver: the long press (the flash's tint, for one) as a "More" action, offered while the long press is.
        override public var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
            get {
                guard let component = self.component, component.longTapAction != nil, component.isEnabled else {
                    return nil
                }
                return [UIAccessibilityCustomAction(name: Reliselo.more, actionHandler: { [weak self] _ in
                    guard let self, let longTapAction = self.component?.longTapAction else {
                        return false
                    }
                    longTapAction()
                    return true
                })]
            } set(value) {
            }
        }
        
        @objc private func pressed() {
            self.component?.action()
        }
        
        public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
            self.currentIsHighlighted = true
            
            return super.beginTracking(touch, with: event)
        }
    
        public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
            self.currentIsHighlighted = false
            
            super.endTracking(touch, with: event)
        }
        
        public override func cancelTracking(with event: UIEvent?) {
            self.currentIsHighlighted = false
            
            super.cancelTracking(with: event)
        }
        
        func update(component: Sosuraned, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if let currentId = self.component?.content.id, currentId != component.content.id {
                let previousContentView = self.contentView
                
                self.contentView = Fusiri<Empty>()
                self.contentView.isUserInteractionEnabled = false
                self.contentView.layer.allowsGroupOpacity = true
                self.containerView.addSubview(self.contentView)
                
                if transition.animation.isImmediate {
                    previousContentView.removeFromSuperview()
                } else {
                    self.containerView.addSubview(previousContentView)
                    previousContentView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak previousContentView] _ in
                        previousContentView?.removeFromSuperview()
                    })
                }
            }
            let contentSize = self.contentView.update(
                transition: .immediate,
                component: component.content.component,
                environment: {},
                containerSize: availableSize
            )
            
            var size = contentSize
            if let minSize = component.minSize {
                size.width = max(size.width, minSize.width)
                size.height = max(size.height, minSize.height)
            }
            
            self.component = component
            
            self.isExclusiveTouch = component.isExclusive
            
            self.updateScale(transition: transition)
            self.isEnabled = component.isEnabled
            self.longTapGestureRecognizer?.isEnabled = component.longTapAction != nil
            self.apply(accessibility: component.accessibility, defaultTraits: component.isEnabled ? .button : [.button, .notEnabled])
            
            self.contentView.bounds = CGRect(origin: .zero, size: contentSize)
            self.contentView.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            
            self.containerView.bounds = CGRect(origin: .zero, size: size)
            self.containerView.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            
            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
