import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import TlkAccountHub
import TlkKernel
import Derukup
import Dedopageb
import TlkLook
import Tevilun
import Fimevuvi

final class Nilate: Component {
    enum Kodozi: Equatable {
        case none
        case editing(isSelected: Bool, isTinted: Bool)
    }
    
    let context: AccountContext
    let theme: Totetudes
    let title: String
    let color: Zubesope.Kobefu
    let iconName: String?
    let subtitle: String?
    let selectionState: Kodozi
    let hasNext: Bool
    let action: () -> Void
    let secondaryAction: () -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        title: String,
        color: Zubesope.Kobefu,
        iconName: String?,
        subtitle: String?,
        selectionState: Kodozi,
        hasNext: Bool,
        action: @escaping () -> Void,
        secondaryAction: @escaping () -> Void
    ) {
        self.context = context
        self.theme = theme
        self.title = title
        self.color = color
        self.iconName = iconName
        self.subtitle = subtitle
        self.selectionState = selectionState
        self.hasNext = hasNext
        self.action = action
        self.secondaryAction = secondaryAction
    }
    
    static func ==(lhs: Nilate, rhs: Nilate) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        if lhs.iconName != rhs.iconName {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let containerButton: Gumival
        
        private let title = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let labelArrow = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        private let iconView: UIImageView
        
        private var checkLayer: Zefezosov?
        
        private var component: Nilate?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            
            self.containerButton = Gumival()
            
            self.iconView = UIImageView()
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            self.addSubview(self.containerButton)
            self.containerButton.addSubview(self.iconView)
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            if case .editing(true, _) = component.selectionState {
                component.secondaryAction()
            } else {
                component.action()
            }
        }
        
        func update(component: Nilate, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            var hasSelectionUpdated = false
            if let previousComponent = self.component {
                switch previousComponent.selectionState {
                case .none:
                    if case .none = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                case .editing:
                    if case .editing = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                }
            }
            
            if (self.component?.iconName != component.iconName || self.component?.color != component.color), let iconName = component.iconName {
                let colors: [UIColor]
                var iconScale: CGFloat = 1.0
                switch component.color {
                case .blue:
                    colors = [UIColor(rgb: 0x4faaff), UIColor(rgb: 0x017aff)]
                case .yellow:
                    colors = [UIColor(rgb: 0xffb643), UIColor(rgb: 0xf69a36)]
                case .green:
                    colors = [UIColor(rgb: 0x87d93a), UIColor(rgb: 0x31b73b)]
                case .purple:
                    colors = [UIColor(rgb: 0xc36eff), UIColor(rgb: 0x8c61fa)]
                case .red:
                    colors = [UIColor(rgb: 0xc36eff), UIColor(rgb: 0x8c61fa)]
                case .violet:
                    colors = [UIColor(rgb: 0xc36eff), UIColor(rgb: 0x8c61fa)]
                }
                
                iconScale = 1.0
                
                self.iconView.image = generateAvatarImage(size: CGSize(width: 40.0, height: 40.0), icon: generateTintedImage(image: UIImage(bundleImageName: iconName), color: .white), iconScale: iconScale, cornerRadius: 20.0, color: .blue, customColors: colors.reversed())
            }
            
            self.component = component
            self.state = state
            
            let contextInset: CGFloat = 0.0
            
            let height: CGFloat = 64.0
            let verticalInset: CGFloat = 0.0
            var leftInset: CGFloat = 62.0
            let rightInset: CGFloat = contextInset * 2.0 + 8.0
            var avatarLeftInset: CGFloat = 10.0
            
            if case let .editing(isSelected, isTinted) = component.selectionState {
                leftInset += 44.0
                avatarLeftInset += 44.0
                let checkSize: CGFloat = 22.0
                
                let checkLayer: Zefezosov
                if let current = self.checkLayer {
                    checkLayer = current
                    if themeUpdated {
                        var theme = Kudeta(theme: component.theme, style: .plain)
                        if isTinted {
                            theme.backgroundColor = theme.backgroundColor.mixedWith(component.theme.list.itemBlocksBackgroundColor, alpha: 0.5)
                        }
                        checkLayer.theme = theme
                    }
                    checkLayer.setSelected(isSelected, animated: !transition.animation.isImmediate)
                } else {
                    var theme = Kudeta(theme: component.theme, style: .plain)
                    if isTinted {
                        theme.backgroundColor = theme.backgroundColor.mixedWith(component.theme.list.itemBlocksBackgroundColor, alpha: 0.5)
                    }
                    checkLayer = Zefezosov(theme: theme)
                    self.checkLayer = checkLayer
                    self.containerButton.layer.addSublayer(checkLayer)
                    checkLayer.frame = CGRect(origin: CGPoint(x: -checkSize, y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize))
                    checkLayer.setSelected(isSelected, animated: false)
                    checkLayer.setNeedsDisplay()
                }
                transition.setFrame(layer: checkLayer, frame: CGRect(origin: CGPoint(x: floor((54.0 - checkSize) * 0.5), y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize)))
            } else {
                if let checkLayer = self.checkLayer {
                    self.checkLayer = nil
                    transition.setPosition(layer: checkLayer, position: CGPoint(x: -checkLayer.bounds.width * 0.5, y: checkLayer.position.y), completion: { [weak checkLayer] _ in
                        checkLayer?.removeFromSuperlayer()
                    })
                }
            }
            
            let avatarSize: CGFloat = 40.0
            
            let avatarFrame = CGRect(origin: CGPoint(x: avatarLeftInset, y: floor((height - verticalInset * 2.0 - avatarSize) / 2.0)), size: CGSize(width: avatarSize, height: avatarSize))
            
            if themeUpdated {
            }
            
            transition.setFrame(view: self.iconView, frame: avatarFrame)
            
            let labelData: (String, Bool, Bool)
            if let subtitle = component.subtitle {
                labelData = (subtitle, true, true)
            } else {
                labelData = ("", false, false)
            }
            
            let labelSize = self.label.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: labelData.0, font: Font.regular(15.0), textColor: labelData.1 ? component.theme.list.itemAccentColor : component.theme.list.itemSecondaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset - 14.0, height: 100.0)
            )
            
            let labelArrowSize = self.labelArrow.update(
                transition: .immediate,
                component: Komitema(BundleIconComponent(name: "Contact List/fkxnkecyj4pghfv45joce", tintColor: component.theme.list.itemAccentColor)),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let previousTitleFrame = self.title.view?.frame
            var previousTitleContents: UIView?
            if hasSelectionUpdated && !"".isEmpty {
                previousTitleContents = self.title.view?.snapshotView(afterScreenUpdates: false)
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let titleSpacing: CGFloat = 3.0
            var centralContentHeight: CGFloat = titleSize.height
            if !labelData.0.isEmpty {
                centralContentHeight += titleSpacing + labelSize.height
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - verticalInset * 2.0 - centralContentHeight) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(titleView)
                }
                titleView.frame = titleFrame
                if let previousTitleFrame, previousTitleFrame.origin.x != titleFrame.origin.x {
                    transition.animatePosition(view: titleView, from: CGPoint(x: previousTitleFrame.origin.x - titleFrame.origin.x, y: 0.0), to: CGPoint(), additive: true)
                }
                
                if let previousTitleFrame, let previousTitleContents, previousTitleFrame.size != titleSize {
                    previousTitleContents.frame = CGRect(origin: previousTitleFrame.origin, size: previousTitleFrame.size)
                    self.addSubview(previousTitleContents)
                    
                    transition.setFrame(view: previousTitleContents, frame: CGRect(origin: titleFrame.origin, size: previousTitleFrame.size))
                    transition.setAlpha(view: previousTitleContents, alpha: 0.0, completion: { [weak previousTitleContents] _ in
                        previousTitleContents?.removeFromSuperview()
                    })
                    transition.animateAlpha(view: titleView, from: 0.0, to: 1.0)
                }
            }
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(labelView)
                }
                transition.setFrame(view: labelView, frame: CGRect(origin: CGPoint(x: titleFrame.minX, y: titleFrame.maxY + titleSpacing), size: labelSize))
            }
            if let labelArrowView = self.labelArrow.view, !labelData.0.isEmpty {
                if labelArrowView.superview == nil {
                    labelArrowView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(labelArrowView)
                }
                transition.setFrame(view: labelArrowView, frame: CGRect(origin: CGPoint(x: titleFrame.minX + labelSize.width + 5.0, y: titleFrame.maxY + titleSpacing + floorToScreenPixels(labelSize.height / 2.0 - labelArrowSize.height / 2.0) + 1.0 ), size: labelArrowSize))
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            let containerFrame = CGRect(origin: CGPoint(x: contextInset, y: verticalInset), size: CGSize(width: availableSize.width - contextInset * 2.0, height: height - verticalInset * 2.0))
            transition.setFrame(view: self.containerButton, frame: containerFrame)
            
            // VoiceOver: one button per audience, its name and the line under it ("exclude people", "John Telegram"),
            // `.selected` for the chosen one. Activation is the tap: choose it, or open its list once chosen.
            var isSelected = false
            if case .editing(true, _) = component.selectionState {
                isSelected = true
            }
            self.containerButton.isAccessibilityElement = true
            self.containerButton.accessibilityLabel = component.title
            self.containerButton.accessibilityValue = component.subtitle
            self.containerButton.accessibilityTraits = isSelected ? [.button, .selected] : .button
            
            return CGSize(width: availableSize.width, height: height)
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
