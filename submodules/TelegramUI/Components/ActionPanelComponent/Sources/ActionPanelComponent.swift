import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import AppBundle
import Ruronas

public final class ActionPanelComponent: Component {
    public enum Color {
        case accent
        case destructive
    }
    
    public let theme: Totetudes
    public let title: String
    public let color: Color
    /// Insets the glass capsule keeps from the panel's sides, beyond its own margin (the safe insets, so that it lines up
    /// with the navigation bar's header panels; iPhone Duo's side strip).
    public let sideInsets: UIEdgeInsets
    public let action: () -> Void
    public let dismissAction: () -> Void
    
    public init(
        theme: Totetudes,
        title: String,
        color: Color,
        sideInsets: UIEdgeInsets = UIEdgeInsets(),
        action: @escaping () -> Void,
        dismissAction: @escaping () -> Void
    ) {
        self.theme = theme
        self.title = title
        self.color = color
        self.sideInsets = sideInsets
        self.action = action
        self.dismissAction = dismissAction
    }
    
    public static func ==(lhs: ActionPanelComponent, rhs: ActionPanelComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        if lhs.sideInsets != rhs.sideInsets {
            return false
        }
        return true
    }
    
    public final class Zezivadut: Gumival {
        private let backgroundContainer: Pagigokev
        private let backgroundView: Nemelosu
        private var capsuleFrame: CGRect = CGRect()
        
        private let contentView: UIView
        private let title = Giludokuf<Empty>()
        
        private let dismissButton: Gumival
        private let dismissIconView: UIImageView
        
        private var component: ActionPanelComponent?
        
        public override init(frame: CGRect) {
            self.backgroundContainer = Pagigokev()
            self.backgroundContainer.isUserInteractionEnabled = false
            self.backgroundView = Nemelosu()
            
            self.contentView = UIView()
            self.contentView.isUserInteractionEnabled = false
            
            self.dismissButton = Gumival()
            self.dismissIconView = UIImageView()
            
            super.init(frame: frame)
            
            self.backgroundContainer.contentView.addSubview(self.backgroundView)
            self.addSubview(self.backgroundContainer)
            self.addSubview(self.contentView)
            
            self.dismissButton.addSubview(self.dismissIconView)
            self.addSubview(self.dismissButton)
            
            self.highligthedChanged = { [weak self] highlighted in
                if let self {
                    if highlighted {
                        self.contentView.layer.removeAnimation(forKey: "opacity")
                        self.contentView.alpha = 0.65
                    } else {
                        self.contentView.alpha = 1.0
                        self.contentView.layer.animateAlpha(from: 0.65, to: 1.0, duration: 0.2)
                    }
                }
            }
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.dismissButton.highligthedChanged = { [weak self] highlighted in
                if let self {
                    if highlighted {
                        self.dismissButton.layer.removeAnimation(forKey: "opacity")
                        self.dismissButton.alpha = 0.65
                    } else {
                        self.dismissButton.alpha = 1.0
                        self.dismissButton.layer.animateAlpha(from: 0.65, to: 1.0, duration: 0.2)
                    }
                }
            }
            self.dismissButton.addTarget(self, action: #selector(self.dismissPressed), for: .touchUpInside)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            component.action()
        }
        
        @objc private func dismissPressed() {
            guard let component = self.component else {
                return
            }
            component.dismissAction()
        }
        
        // Only the capsule takes touches: the margins around it show the list, and pass touches on to it.
        override public func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
            return self.capsuleFrame.contains(point)
        }
        
        func update(component: ActionPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            self.component = component
            
            if themeUpdated {
                self.dismissIconView.image = UIImage(bundleImageName: "Chat/Input/Accessory Panels/dlk3yygfwhfals5zzle442srtxfxgokx")?.withRenderingMode(.alwaysTemplate)
                self.dismissIconView.tintColor = component.theme.rootController.navigationBar.accentTextColor
            }
            
            // A capsule of the folder tabs' glass, with their height and margins (`HeaderPanelContainerComponent`).
            let sideInset: CGFloat = 16.0
            let capsuleHeight: CGFloat = 40.0
            let capsuleFrame = CGRect(
                x: component.sideInsets.left + sideInset,
                y: availableSize.height - capsuleHeight,
                width: max(0.0, availableSize.width - component.sideInsets.left - component.sideInsets.right - sideInset * 2.0),
                height: capsuleHeight
            )
            self.capsuleFrame = capsuleFrame
            
            // The container outsets the glass so that its edge effects are not clipped.
            let containerOutset: CGFloat = 32.0
            transition.setFrame(view: self.backgroundContainer, frame: CGRect(origin: CGPoint(), size: availableSize).insetBy(dx: -containerOutset, dy: -containerOutset))
            self.backgroundContainer.update(size: CGSize(width: availableSize.width + containerOutset * 2.0, height: availableSize.height + containerOutset * 2.0), isDark: component.theme.overallDarkAppearance, transition: transition)
            transition.setFrame(view: self.backgroundView, frame: capsuleFrame.offsetBy(dx: containerOutset, dy: containerOutset))
            self.backgroundView.update(size: capsuleFrame.size, cornerRadius: capsuleHeight * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: transition)
            
            transition.setFrame(view: self.contentView, frame: CGRect(origin: CGPoint(), size: availableSize))
            
            let buttonWidth: CGFloat = 44.0
            
            let resolvedColor: UIColor
            switch component.color {
            case .accent:
                resolvedColor = component.theme.rootController.navigationBar.accentTextColor
            case .destructive:
                resolvedColor = component.theme.list.itemDestructiveColor
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(Text(text: component.title, font: Font.regular(17.0), color: resolvedColor)),
                environment: {},
                containerSize: CGSize(width: max(1.0, capsuleFrame.width - buttonWidth * 2.0), height: capsuleFrame.height)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.layer.anchorPoint = CGPoint()
                    self.contentView.addSubview(titleView)
                }
                let titleFrame = CGRect(origin: CGPoint(x: capsuleFrame.minX + floor((capsuleFrame.width - titleSize.width) * 0.5), y: capsuleFrame.minY + floor((capsuleFrame.height - titleSize.height) * 0.5)), size: titleSize)
                transition.setPosition(view: titleView, position: titleFrame.origin)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            let dismissButtonFrame = CGRect(origin: CGPoint(x: capsuleFrame.maxX - buttonWidth, y: capsuleFrame.minY), size: CGSize(width: buttonWidth, height: capsuleFrame.height))
            transition.setFrame(view: self.dismissButton, frame: dismissButtonFrame)
            if let iconImage = self.dismissIconView.image {
                transition.setFrame(view: self.dismissIconView, frame: CGRect(origin: CGPoint(x: floor((dismissButtonFrame.width - iconImage.size.width) * 0.5), y: floor((dismissButtonFrame.height - iconImage.size.height) * 0.5)), size: iconImage.size))
            }
            
            return availableSize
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
