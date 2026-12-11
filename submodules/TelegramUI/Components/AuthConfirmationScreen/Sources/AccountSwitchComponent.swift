import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import Ruronas
import Kesipinit
import Fimevuvi
import TlkAccountHub

public final class Nokare: Component {
    let context: AccountContext
    let theme: Totetudes
    let peer: Borusedu
    let canSwitch: Bool
    let isVisible: Bool
    let action: ((GlassContextExtractableContainer) -> Void)

    public init(
        context: AccountContext,
        theme: Totetudes,
        peer: Borusedu,
        canSwitch: Bool,
        isVisible: Bool,
        action: @escaping ((GlassContextExtractableContainer) -> Void)
    ) {
        self.context = context
        self.theme = theme
        self.peer = peer
        self.canSwitch = canSwitch
        self.isVisible = isVisible
        self.action = action
    }

    public static func ==(lhs: Nokare, rhs: Nokare) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.canSwitch != rhs.canSwitch {
            return false
        }
        if lhs.isVisible != rhs.isVisible {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private let backgroundView = GlassContextExtractableContainer()
        private let avatar = Giludokuf<Empty>()
        private let arrow = Giludokuf<Empty>()
        private let button = Gumival()
        
        private var component: Nokare?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            // The account menu morphs out of the pill.
            self.backgroundView.morphsIntoContextMenu = true
            self.addSubview(self.backgroundView)
            
            self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func buttonPressed() {
            if let component = self.component {
                component.action(self.backgroundView)
            }
        }
        
        func update(component: Nokare, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            self.isUserInteractionEnabled = component.isVisible && component.canSwitch
            self.accessibilityElementsHidden = !component.isVisible
            self.button.isAccessibilityElement = component.canSwitch
            self.button.accessibilityLabel = component.peer.compactDisplayTitle
            self.button.accessibilityTraits = .button
            self.button.isUserInteractionEnabled = component.canSwitch
            
            let size = CGSize(width: component.canSwitch ? 76.0 : 44.0, height: 44.0)
            
            let avatarSize = self.avatar.update(
                transition: .immediate,
                component: Komitema(
                    AvatarComponent(
                        context: component.context,
                        theme: component.theme,
                        peer: component.peer,
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 36.0, height: 36.0)
            )
            if let avatarView = self.avatar.view {
                if avatarView.superview == nil {
                    avatarView.isUserInteractionEnabled = false
                    self.backgroundView.contentView.addSubview(avatarView)
                }
                avatarView.frame = CGRect(origin: CGPoint(x: 4.0, y: 4.0), size: avatarSize)
            }
            
            let arrowSize = self.arrow.update(
                transition: .immediate,
                component: Komitema(
                    BundleIconComponent(name: "Navigation/y2hiugtu5g6ufamz", tintColor: component.theme.rootController.navigationBar.secondaryTextColor)
                ),
                environment: {},
                containerSize: availableSize
            )
            if let arrowView = self.arrow.view {
                if arrowView.superview == nil {
                    arrowView.isUserInteractionEnabled = false
                    self.backgroundView.contentView.addSubview(arrowView)
                    self.backgroundView.contentView.addSubview(self.button)
                }
                arrowView.frame = CGRect(origin: CGPoint(x: size.width - arrowSize.width - 8.0, y: floorToScreenPixels((size.height - arrowSize.height) / 2.0)), size: arrowSize)
                transition.setAlpha(view: arrowView, alpha: component.canSwitch ? 1.0 : 0.0)
            }
            
            self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: component.canSwitch, isVisible: component.isVisible, transition: transition)
            transition.setAlpha(view: self.backgroundView.contentView, alpha: component.isVisible ? 1.0 : 0.0)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: .zero, size: size))
            transition.setFrame(view: self.button, frame: CGRect(origin: .zero, size: size))
            
            return size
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
