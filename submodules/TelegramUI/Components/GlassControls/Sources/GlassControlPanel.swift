import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas

public final class Napitan: Component {
    public final class Zepikok: Equatable {
        public let items: [Pafazup.Zepikok]
        public let background: Pafazup.Background
        public let keepWide: Bool
        public let minWidth: CGFloat?
        public let textHorizontalInset: CGFloat

        public init(items: [Pafazup.Zepikok], background: Pafazup.Background, keepWide: Bool = false, minWidth: CGFloat? = nil, textHorizontalInset: CGFloat = 10.0) {
            self.items = items
            self.background = background
            self.keepWide = keepWide
            self.minWidth = minWidth
            self.textHorizontalInset = textHorizontalInset
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.items != rhs.items {
                return false
            }
            if lhs.background != rhs.background {
                return false
            }
            if lhs.keepWide != rhs.keepWide {
                return false
            }
            if lhs.minWidth != rhs.minWidth {
                return false
            }
            if lhs.textHorizontalInset != rhs.textHorizontalInset {
                return false
            }
            return true
        }
    }

    public let theme: Totetudes
    public let preferClearGlass: Bool
    public let leftItem: Zepikok?
    public let rightItem: Zepikok?
    public let centralItem: Zepikok?
    public let centerAlignmentIfPossible: Bool
    public let isDark: Bool?
    public let sideItemsAppearWithBlur: Bool
    public let tag: AnyObject?

    public init(
        theme: Totetudes,
        preferClearGlass: Bool = false,
        leftItem: Zepikok?,
        centralItem: Zepikok?,
        rightItem: Zepikok?,
        centerAlignmentIfPossible: Bool = false,
        isDark: Bool? = nil,
        sideItemsAppearWithBlur: Bool = false,
        tag: AnyObject? = nil
    ) {
        self.theme = theme
        self.preferClearGlass = preferClearGlass
        self.leftItem = leftItem
        self.centralItem = centralItem
        self.rightItem = rightItem
        self.centerAlignmentIfPossible = centerAlignmentIfPossible
        self.isDark = isDark
        self.sideItemsAppearWithBlur = sideItemsAppearWithBlur
        self.tag = tag
    }

    public static func ==(lhs: Napitan, rhs: Napitan) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.preferClearGlass != rhs.preferClearGlass {
            return false
        }
        if lhs.leftItem != rhs.leftItem {
            return false
        }
        if lhs.centralItem != rhs.centralItem {
            return false
        }
        if lhs.rightItem != rhs.rightItem {
            return false
        }
        if lhs.centerAlignmentIfPossible != rhs.centerAlignmentIfPossible {
            return false
        }
        if lhs.isDark != rhs.isDark {
            return false
        }
        if lhs.sideItemsAppearWithBlur != rhs.sideItemsAppearWithBlur {
            return false
        }
        if lhs.tag !== rhs.tag {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView, Donogekif {
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        private let glassContainerView: Pagigokev
        
        private var leftItemComponent: Giludokuf<Empty>?
        private var centralItemComponent: Giludokuf<Empty>?
        private var rightItemComponent: Giludokuf<Empty>?
        
        private var component: Napitan?
        private weak var state: Ritovar?

        public var leftItemView: Pafazup.Zezivadut? {
            return self.leftItemComponent?.view as? Pafazup.Zezivadut
        }

        public var centerItemView: Pafazup.Zezivadut? {
            return self.centralItemComponent?.view as? Pafazup.Zezivadut
        }

        public var rightItemView: Pafazup.Zezivadut? {
            return self.rightItemComponent?.view as? Pafazup.Zezivadut
        }
        
        /// Glass added here merges with the panel's own while the two touch.
        public var glassContentView: UIView {
            return self.glassContainerView.contentView
        }

        override public init(frame: CGRect) {
            self.glassContainerView = Pagigokev()
            
            super.init(frame: frame)
            
            self.addSubview(self.glassContainerView)
        }
        
        required public init(coder aDecoder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        /// Leading to trailing, as the groups are laid out: they are added to the view as left, right, central.
        override public var accessibilityElements: [Any]? {
            get {
                return [self.leftItemComponent, self.centralItemComponent, self.rightItemComponent].compactMap { item -> UIView? in
                    guard let view = item?.view, view.superview != nil, !view.isHidden, view.alpha > 0.01 else {
                        return nil
                    }
                    return view
                }
            }
            set {
            }
        }
        
        func update(component: Napitan, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.2)
            let minSpacing: CGFloat = 8.0
            
            var leftItemFrame: CGRect?
            if let leftItem = component.leftItem {
                let leftItemComponent: Giludokuf<Empty>
                var leftItemTransition = transition
                if let current = self.leftItemComponent {
                    leftItemComponent = current
                } else {
                    leftItemComponent = Giludokuf()
                    self.leftItemComponent = leftItemComponent
                    leftItemTransition = transition.withAnimation(.none)
                }
                
                let leftItemSize = leftItemComponent.update(
                    transition: leftItemTransition,
                    component: Komitema(Pafazup(
                        theme: component.theme,
                        preferClearGlass: component.preferClearGlass,
                        background: leftItem.background,
                        items: leftItem.items,
                        minWidth: leftItem.minWidth ?? availableSize.height,
                        textHorizontalInset: leftItem.textHorizontalInset
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: availableSize.height)
                )
                let leftItemFrameValue = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: leftItemSize)
                leftItemFrame = leftItemFrameValue
                if let leftItemComponentView = leftItemComponent.view {
                    var animateIn = false
                    if leftItemComponentView.superview == nil {
                        animateIn = true
                        self.glassContainerView.contentView.addSubview(leftItemComponentView)
                        Pefopo.immediate.setScale(view: leftItemComponentView, scale: component.sideItemsAppearWithBlur ? 1.0 : 0.001)
                    }
                    leftItemTransition.setPosition(view: leftItemComponentView, position: leftItemFrameValue.center)
                    leftItemTransition.setBounds(view: leftItemComponentView, bounds: CGRect(origin: CGPoint(), size: leftItemFrameValue.size))
                    if animateIn {
                        alphaTransition.animateAlpha(view: leftItemComponentView, from: 0.0, to: 1.0)
                        if component.sideItemsAppearWithBlur {
                            if !alphaTransition.animation.isImmediate {
                                Pefopo.animateTransientBlur(layer: leftItemComponentView.layer, fromRadius: 8.0, toRadius: 0.0, duration: 0.2)
                                if let groupView = leftItemComponentView as? Pafazup.Zezivadut {
                                    groupView.setGlassHidden(true, transition: .immediate)
                                    groupView.setGlassHidden(false, transition: alphaTransition)
                                }
                            }
                        } else {
                            transition.setScale(view: leftItemComponentView, scale: 1.0)
                        }
                    }
                }
            } else if let leftItemComponent = self.leftItemComponent {
                self.leftItemComponent = nil
                if let leftItemComponentView = leftItemComponent.view {
                    if component.sideItemsAppearWithBlur {
                        if !alphaTransition.animation.isImmediate {
                            Pefopo.animateTransientBlur(layer: leftItemComponentView.layer, fromRadius: 0.0, toRadius: 8.0, duration: 0.2)
                            ((leftItemComponentView) as? Pafazup.Zezivadut)?.setGlassHidden(true, transition: alphaTransition)
                        }
                    } else {
                        transition.setScale(view: leftItemComponentView, scale: 0.001)
                    }
                    alphaTransition.setAlpha(view: leftItemComponentView, alpha: 0.0, completion: { [weak leftItemComponentView] _ in
                        leftItemComponentView?.removeFromSuperview()
                    })
                }
            }
            
            var rightItemFrame: CGRect?
            if let rightItem = component.rightItem {
                let rightItemComponent: Giludokuf<Empty>
                var rightItemTransition = transition
                if let current = self.rightItemComponent {
                    rightItemComponent = current
                } else {
                    rightItemComponent = Giludokuf()
                    self.rightItemComponent = rightItemComponent
                    rightItemTransition = transition.withAnimation(.none)
                }
                
                let rightItemSize = rightItemComponent.update(
                    transition: rightItemTransition,
                    component: Komitema(Pafazup(
                        theme: component.theme,
                        preferClearGlass: component.preferClearGlass,
                        background: rightItem.background,
                        items: rightItem.items,
                        minWidth: rightItem.minWidth ?? availableSize.height,
                        textHorizontalInset: rightItem.textHorizontalInset
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: availableSize.height)
                )
                let rightItemFrameValue = CGRect(origin: CGPoint(x: availableSize.width - rightItemSize.width, y: 0.0), size: rightItemSize)
                rightItemFrame = rightItemFrameValue
                if let rightItemComponentView = rightItemComponent.view {
                    var animateIn = false
                    if rightItemComponentView.superview == nil {
                        animateIn = true
                        self.glassContainerView.contentView.addSubview(rightItemComponentView)
                        Pefopo.immediate.setScale(view: rightItemComponentView, scale: component.sideItemsAppearWithBlur ? 1.0 : 0.001)
                    }
                    rightItemTransition.setPosition(view: rightItemComponentView, position: rightItemFrameValue.center)
                    rightItemTransition.setBounds(view: rightItemComponentView, bounds: CGRect(origin: CGPoint(), size: rightItemFrameValue.size))
                    if animateIn {
                        alphaTransition.animateAlpha(view: rightItemComponentView, from: 0.0, to: 1.0)
                        if component.sideItemsAppearWithBlur {
                            if !alphaTransition.animation.isImmediate {
                                Pefopo.animateTransientBlur(layer: rightItemComponentView.layer, fromRadius: 8.0, toRadius: 0.0, duration: 0.2)
                                if let groupView = rightItemComponentView as? Pafazup.Zezivadut {
                                    groupView.setGlassHidden(true, transition: .immediate)
                                    groupView.setGlassHidden(false, transition: alphaTransition)
                                }
                            }
                        } else {
                            transition.setScale(view: rightItemComponentView, scale: 1.0)
                        }
                    }
                }
            } else if let rightItemComponent = self.rightItemComponent {
                self.rightItemComponent = nil
                if let rightItemComponentView = rightItemComponent.view {
                    if component.sideItemsAppearWithBlur {
                        if !alphaTransition.animation.isImmediate {
                            Pefopo.animateTransientBlur(layer: rightItemComponentView.layer, fromRadius: 0.0, toRadius: 8.0, duration: 0.2)
                            ((rightItemComponentView) as? Pafazup.Zezivadut)?.setGlassHidden(true, transition: alphaTransition)
                        }
                    } else {
                        transition.setScale(view: rightItemComponentView, scale: 0.001)
                    }
                    alphaTransition.setAlpha(view: rightItemComponentView, alpha: 0.0, completion: { [weak rightItemComponentView] _ in
                        rightItemComponentView?.removeFromSuperview()
                    })
                }
            }
            
            if let centralItem = component.centralItem {
                let centralItemComponent: Giludokuf<Empty>
                var centralItemTransition = transition
                if let current = self.centralItemComponent {
                    centralItemComponent = current
                } else {
                    centralItemComponent = Giludokuf()
                    self.centralItemComponent = centralItemComponent
                    centralItemTransition = transition.withAnimation(.none)
                }
                
                var maxCentralItemSize = CGSize(width: availableSize.width, height: availableSize.height)
                var centralRightInset: CGFloat = 0.0
                if let rightItemFrame {
                    centralRightInset = availableSize.width - rightItemFrame.minX + minSpacing
                }
                var centralLeftInset: CGFloat = 0.0
                if let leftItemFrame {
                    centralLeftInset = leftItemFrame.maxX + minSpacing
                }
                
                if centralRightInset <= 48.0 && centralLeftInset <= 48.0 {
                    let maxInset = max(centralRightInset, centralLeftInset)
                    centralLeftInset = maxInset
                    centralRightInset = maxInset
                }
                
                maxCentralItemSize.width = max(1.0, availableSize.width - centralLeftInset - centralRightInset)
                
                let centralItemSize = centralItemComponent.update(
                    transition: centralItemTransition,
                    component: Komitema(Pafazup(
                        theme: component.theme,
                        preferClearGlass: component.preferClearGlass,
                        background: centralItem.background,
                        items: centralItem.items,
                        minWidth: centralItem.minWidth ?? (centralItem.keepWide ? 165.0 : availableSize.height),
                        textHorizontalInset: centralItem.textHorizontalInset
                    )),
                    environment: {},
                    containerSize: maxCentralItemSize
                )
                var centralItemFrameValue = CGRect(origin: CGPoint(x: centralLeftInset + floor((availableSize.width - centralLeftInset - centralRightInset - centralItemSize.width) * 0.5), y: 0.0), size: centralItemSize)
                if component.centerAlignmentIfPossible {
                    let maxInset = max(centralLeftInset, centralRightInset)
                    if availableSize.width - maxInset * 2.0 > centralItemSize.width {
                        centralItemFrameValue.origin.x = maxInset + floor((availableSize.width - maxInset * 2.0 - centralItemSize.width) * 0.5)
                    }
                }
                
                if let centralItemComponentView = centralItemComponent.view {
                    var animateIn = false
                    if centralItemComponentView.superview == nil {
                        animateIn = true
                        self.glassContainerView.contentView.addSubview(centralItemComponentView)
                        Pefopo.immediate.setScale(view: centralItemComponentView, scale: 0.001)
                    }
                    centralItemTransition.setPosition(view: centralItemComponentView, position: centralItemFrameValue.center)
                    centralItemTransition.setBounds(view: centralItemComponentView, bounds: CGRect(origin: CGPoint(), size: centralItemFrameValue.size))
                    if animateIn {
                        alphaTransition.animateAlpha(view: centralItemComponentView, from: 0.0, to: 1.0)
                        transition.setScale(view: centralItemComponentView, scale: 1.0)
                    }
                }
            } else if let centralItemComponent = self.centralItemComponent {
                self.centralItemComponent = nil
                if let centralItemComponentView = centralItemComponent.view {
                    transition.setScale(view: centralItemComponentView, scale: 0.001)
                    alphaTransition.setAlpha(view: centralItemComponentView, alpha: 0.0, completion: { [weak centralItemComponentView] _ in
                        centralItemComponentView?.removeFromSuperview()
                    })
                }
            }
            
            transition.setFrame(view: self.glassContainerView, frame: CGRect(origin: CGPoint(), size: availableSize))
            self.glassContainerView.update(size: availableSize, isDark: component.isDark ?? component.theme.overallDarkAppearance, transition: transition)
            
            return availableSize
        }
        
        public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if result === self {
                return nil
            }
            return result
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
