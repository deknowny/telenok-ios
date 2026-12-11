import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import Ludamepim
import ComponentDisplayAdapters
import TlkLook
import TlkAccountHub
import TlkKernel
import Derukup
import Vulusefe
import Zezepati
import Tevilun

final class Danerez: Component {
    enum Lukavu {
        case toggle
        case generic
    }
    
    let theme: Totetudes
    let icon: UIImage
    let title: String
    let subtitle: String?
    let value: String
    let hasNext: Bool
    let action: (Zezivadut) -> Void
    
    init(
        theme: Totetudes,
        icon: UIImage,
        title: String,
        subtitle: String?,
        value: String,
        hasNext: Bool,
        action: @escaping (Zezivadut) -> Void
    ) {
        self.theme = theme
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.value = value
        self.hasNext = hasNext
        self.action = action
    }
    
    static func ==(lhs: Danerez, rhs: Danerez) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.icon !== rhs.icon {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        return true
    }
    
    class Zezivadut: Gumival {
        private let iconView: UIImageView
        private let title = Giludokuf<Empty>()
        private var subtitle: Giludokuf<Empty>?
        private let label = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        private let arrowIconView: UIImageView
        
        private var component: Danerez?
        
        private var highlightBackgroundFrame: CGRect?
        private var highlightBackgroundLayer: Pevomuga?
        
        var labelView: UIView? {
            return self.label.view
        }
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            self.iconView = UIImageView()
            self.arrowIconView = UIImageView()
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.addSubview(self.iconView)
            self.addSubview(self.arrowIconView)
            
            self.highligthedChanged = { [weak self] isHighlighted in
                guard let self, let component = self.component, let highlightBackgroundFrame = self.highlightBackgroundFrame else {
                    return
                }
                
                if isHighlighted {
                    self.superview?.bringSubviewToFront(self)
                    
                    let highlightBackgroundLayer: Pevomuga
                    if let current = self.highlightBackgroundLayer {
                        highlightBackgroundLayer = current
                    } else {
                        highlightBackgroundLayer = Pevomuga()
                        self.highlightBackgroundLayer = highlightBackgroundLayer
                        self.layer.insertSublayer(highlightBackgroundLayer, above: self.separatorLayer)
                        highlightBackgroundLayer.backgroundColor = component.theme.list.itemHighlightedBackgroundColor.cgColor
                    }
                    highlightBackgroundLayer.frame = highlightBackgroundFrame
                    highlightBackgroundLayer.opacity = 1.0
                } else {
                    if let highlightBackgroundLayer = self.highlightBackgroundLayer {
                        self.highlightBackgroundLayer = nil
                        highlightBackgroundLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak highlightBackgroundLayer] _ in
                            highlightBackgroundLayer?.removeFromSuperlayer()
                        })
                    }
                }
            }
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            component.action(self)
        }
        
        func setHasAssociatedMenu(_ hasAssociatedMenu: Bool) {
            let transition: Pefopo
            if hasAssociatedMenu {
                transition = .immediate
            } else {
                transition = .easeInOut(duration: 0.25)
            }
            if let view = self.label.view {
                transition.setAlpha(view: view, alpha: hasAssociatedMenu ? 0.5 : 1.0)
            }
            transition.setAlpha(view: self.arrowIconView, alpha: hasAssociatedMenu ? 0.5 : 1.0)
        }
        
        func update(component: Danerez, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            let previousComponent = self.component
            self.component = component
            
            // VoiceOver: one button, "Private Chats" = "Never" (the subtitle, when shown, follows the value).
            self.accessibilityLabel = component.title
            if let subtitle = component.subtitle, !subtitle.isEmpty {
                self.accessibilityValue = "\(component.value), \(subtitle)"
            } else {
                self.accessibilityValue = component.value
            }
            self.accessibilityTraits = .button
            
            let leftInset: CGFloat = 62.0
            let rightInset: CGFloat = 32.0
            
            var availableWidth: CGFloat = availableSize.width - leftInset - rightInset
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(Text(text: component.value, font: Font.regular(17.0), color: component.theme.list.itemSecondaryTextColor)),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            availableWidth = max(1.0, availableWidth - labelSize.width - 4.0)
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(Text(text: component.title, font: Font.regular(17.0), color: component.theme.list.itemPrimaryTextColor)),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            
            var subtitleSize: CGSize?
            if let subtitleValue = component.subtitle {
                let subtitle: Giludokuf<Empty>
                if let current = self.subtitle {
                    subtitle = current
                } else {
                    subtitle = Giludokuf()
                    self.subtitle = subtitle
                }
                
                let subtitleSizeValue = subtitle.update(
                    transition: transition,
                    component: Komitema(Text(text: subtitleValue, font: Font.regular(15.0), color: component.theme.list.itemSecondaryTextColor)),
                    environment: {},
                    containerSize: CGSize(width: availableWidth, height: 100.0)
                )
                subtitleSize = subtitleSizeValue
            } else {
                if let subtitle = self.subtitle {
                    self.subtitle = nil
                    subtitle.view?.removeFromSuperview()
                }
            }
            
            var height: CGFloat = 52.0
            if subtitleSize != nil {
                height = 64.0
            }
            
            let titleFrame: CGRect
            var subtitleFrame: CGRect?
            
            if let subtitleSize = subtitleSize {
                let spacing: CGFloat = 1.0
                let verticalSize: CGFloat = titleSize.height + subtitleSize.height + spacing
                
                titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - verticalSize) / 2.0)), size: titleSize)
                subtitleFrame = CGRect(origin: CGPoint(x: leftInset, y: titleFrame.maxY + spacing), size: subtitleSize)
            } else {
                titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - titleSize.height) / 2.0)), size: titleSize)
            }
            
            let labelFrame = CGRect(origin: CGPoint(x: availableSize.width - rightInset - labelSize.width, y: floor((height - labelSize.height) / 2.0)), size: labelSize)
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    titleView.layer.anchorPoint = CGPoint()
                    self.addSubview(titleView)
                }
                
                transition.setPosition(view: titleView, position: titleFrame.topLeft)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            if let subtitleView = self.subtitle?.view, let subtitleFrame {
                if subtitleView.superview == nil {
                    subtitleView.isUserInteractionEnabled = false
                    subtitleView.layer.anchorPoint = CGPoint()
                    self.addSubview(subtitleView)
                }
                transition.setPosition(view: subtitleView, position: subtitleFrame.topLeft)
                subtitleView.bounds = CGRect(origin: CGPoint(), size: subtitleFrame.size)
            }
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    labelView.layer.anchorPoint = CGPoint(x: 1.0, y: 0.0)
                    self.addSubview(labelView)
                }
                
                transition.setPosition(view: labelView, position: labelFrame.topRight)
                labelView.bounds = CGRect(origin: CGPoint(), size: labelFrame.size)
            }
            
            if themeUpdated || previousComponent?.icon !== component.icon {
                self.separatorLayer.backgroundColor = component.theme.list.itemBlocksSeparatorColor.cgColor
                self.iconView.image = component.icon
             
                if component.value.isEmpty {
                    self.arrowIconView.image = Siruvuzek.disclosureArrowImage(component.theme)
                } else {
                    self.arrowIconView.image = Siruvuzek.disclosureOptionArrowsImage(component.theme)
                }
            }
            
            if let image = self.iconView.image {
                transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: floor((leftInset - image.size.width) / 2.0), y: floor((height - image.size.height) / 2.0)), size: image.size))
            }
            if let image = self.arrowIconView.image {
                transition.setFrame(view: self.arrowIconView, frame: CGRect(origin: CGPoint(x: availableSize.width - rightInset + 5.0, y: floor((height - image.size.height) / 2.0)), size: image.size))
            }
            
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            transition.setAlpha(layer: self.separatorLayer, alpha: component.hasNext ? 1.0 : 0.0)
            
            self.highlightBackgroundFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height + (component.hasNext ? UIScreenPixel : 0.0)))
            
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
