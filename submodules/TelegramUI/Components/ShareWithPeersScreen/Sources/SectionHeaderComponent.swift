import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Derukup

final class SectionHeaderComponent: Component {
    let theme: Totetudes
    let style: Zubesope.Style
    let title: String
    let actionTitle: String?
    let action: (() -> Void)?
    // Insets of the title and the action beyond their margin (iPhone Duo's side strip, which the background spans).
    let leftInset: CGFloat
    let rightInset: CGFloat
    
    init(
        theme: Totetudes,
        style: Zubesope.Style,
        title: String,
        actionTitle: String?,
        action: (() -> Void)?,
        leftInset: CGFloat = 0.0,
        rightInset: CGFloat = 0.0
    ) {
        self.theme = theme
        self.style = style
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
        self.leftInset = leftInset
        self.rightInset = rightInset
    }
    
    static func ==(lhs: SectionHeaderComponent, rhs: SectionHeaderComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.actionTitle != rhs.actionTitle {
            return false
        }
        if lhs.leftInset != rhs.leftInset {
            return false
        }
        if lhs.rightInset != rhs.rightInset {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {        
        private let title = Giludokuf<Empty>()
        private let backgroundView: Gifebef
        private let action = Giludokuf<Empty>()
        
        private var component: SectionHeaderComponent?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {            
            self.backgroundView = Gifebef(color: .clear, enableBlur: true)
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: SectionHeaderComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            self.component = component
            self.state = state
            
            let height: CGFloat = 28.0
            let sideInset: CGFloat = 16.0
            let titleMinX: CGFloat = sideInset + component.leftInset
            let trailingInset: CGFloat = component.rightInset
            
            let previousTitleFrame = self.title.view?.frame
            
            if themeUpdated {
                switch component.style {
                case .plain:
                    self.backgroundView.isHidden = false
                    self.backgroundView.updateColor(color: component.theme.rootController.navigationBar.blurredBackgroundColor, transition: .immediate)
                case .blocks:
                    self.backgroundView.isHidden = true
                }
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - titleMinX - trailingInset, height: 100.0)
            )
            
            let titleFrame = CGRect(origin: CGPoint(x: titleMinX, y: floor((height - titleSize.height) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
                if let previousTitleFrame, previousTitleFrame.origin.x != titleFrame.origin.x {
                    transition.animatePosition(view: titleView, from: CGPoint(x: previousTitleFrame.origin.x - titleFrame.origin.x, y: 0.0), to: CGPoint(), additive: true)
                }
            }
            
            if let actionTitle = component.actionTitle {
                let actionSize = self.action.update(
                    transition: .immediate,
                    component: Komitema(
                        Button(content: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(string: actionTitle, font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                        )), action: { [weak self] in
                            if let self, let component = self.component {
                                component.action?()
                            }
                        })
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - titleMinX - trailingInset, height: 100.0)
                )
                if let view = self.action.view {
                    if view.superview == nil {
                        self.addSubview(view)
                        if !transition.animation.isImmediate {
                            view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                            view.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                        }
                    }
                    let actionFrame = CGRect(origin: CGPoint(x: availableSize.width - sideInset - trailingInset - actionSize.width, y: floor((height - titleSize.height) / 2.0)), size: actionSize)
                    view.frame = actionFrame
                }
            } else if let view = self.action.view, view.superview != nil {
                if !transition.animation.isImmediate {
                    view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { finished in
                        if finished {
                            view.removeFromSuperview()
                            view.layer.removeAllAnimations()
                        }
                    })
                    view.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                } else {
                    view.removeFromSuperview()
                }
            }
            
            let size = CGSize(width: availableSize.width, height: height)
            
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            self.backgroundView.update(size: size, transition: transition.containedViewLayoutTransition)
            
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
