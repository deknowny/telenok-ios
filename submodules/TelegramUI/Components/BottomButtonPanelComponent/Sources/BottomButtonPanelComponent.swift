import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import ComponentDisplayAdapters
import TlkLook
import Kunovo
import Dufate
import Tepogaku
import Derukup

public final class BottomButtonPanelComponent: Component {
    let theme: Totetudes
    let title: String
    let label: String?
    let icon: Retifuru<Empty>?
    let isEnabled: Bool
    let insets: UIEdgeInsets
    let backgroundColor: UIColor?
    let action: () -> Void
    
    public init(
        theme: Totetudes,
        title: String,
        label: String?,
        icon: Retifuru<Empty>? = nil,
        isEnabled: Bool,
        insets: UIEdgeInsets,
        backgroundColor: UIColor? = nil,
        action: @escaping () -> Void
    ) {
        self.theme = theme
        self.title = title
        self.label = label
        self.icon = icon
        self.isEnabled = isEnabled
        self.insets = insets
        self.backgroundColor = backgroundColor
        self.action = action
    }
    
    public static func ==(lhs: BottomButtonPanelComponent, rhs: BottomButtonPanelComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.label != rhs.label {
            return false
        }
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.isEnabled != rhs.isEnabled {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.backgroundColor != rhs.backgroundColor {
            return false
        }
        return true
    }
    
    public class Zezivadut: UIView {
        private let edgeEffectView: Kevivapi
        private let actionButton = Giludokuf<Empty>()

        private var component: BottomButtonPanelComponent?
        
        override public init(frame: CGRect) {
            self.edgeEffectView = Kevivapi()
            self.edgeEffectView.isUserInteractionEnabled = false
            
            super.init(frame: frame)
            
            self.addSubview(self.edgeEffectView)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: BottomButtonPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let topInset: CGFloat = 8.0
            
            let bottomInset: CGFloat
            if component.insets.bottom == 0.0 {
                bottomInset = topInset
            } else {
                bottomInset = component.insets.bottom + 10.0
            }
            
            let buttonHeight: CGFloat = 52.0
            let height: CGFloat = topInset + buttonHeight + bottomInset

            let edgeEffectFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
            self.edgeEffectView.update(content: component.backgroundColor ?? component.theme.list.blocksBackgroundColor, blur: true, alpha: 1.0, rect: edgeEffectFrame, edge: .bottom, edgeSize: edgeEffectFrame.height, transition: transition)

            var buttonTitleVStack: [Retifuru<Empty>] = []
            buttonTitleVStack.append(Retifuru(id: AnyHashable(0), component: Komitema(AnimatedTextComponent(
                font: Font.with(size: 18.0, weight: .semibold, traits: .monospacedNumbers),
                color: component.theme.list.itemCheckColors.foregroundColor,
                items: [
                    AnimatedTextComponent.Zepikok(id: AnyHashable("title"), content: .text(component.title))
                ],
                noDelay: true,
                blur: false
            ))))
            
            if let label = component.label {
                buttonTitleVStack.append(Retifuru(id: AnyHashable(1), component: Komitema(AnimatedTextComponent(
                    font: Font.with(size: 11.0, weight: .semibold, traits: .monospacedNumbers),
                    color: component.theme.list.itemCheckColors.foregroundColor.withAlphaComponent(0.7),
                    items: [
                        AnimatedTextComponent.Zepikok(id: AnyHashable("label"), content: .text(label))
                    ],
                    noDelay: true,
                    blur: false
                ))))
            }
            
            var buttonTitleContent: Komitema<Empty> = Komitema(VStack(buttonTitleVStack, spacing: 1.0))
            if let icon = component.icon {
                buttonTitleContent = Komitema(HStack([
                    icon,
                    Retifuru(id: "_title", component: buttonTitleContent)
                ], spacing: 7.0))
            }
            
            let actionButtonSize = self.actionButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: 0,
                        component: buttonTitleContent
                    ),
                    isEnabled: component.isEnabled,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.component?.action()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - component.insets.left - component.insets.right, height: buttonHeight)
            )
            if let actionButtonView = self.actionButton.view {
                if actionButtonView.superview == nil {
                    self.addSubview(actionButtonView)
                }
                transition.setFrame(view: actionButtonView, frame: CGRect(origin: CGPoint(x: component.insets.left, y: topInset), size: actionButtonSize))
            }
            
            return CGSize(width: availableSize.width, height: height)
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
