import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas
import Forubifet
import Fimevuvi
import Derukup
import Rifetup

public final class Pafazup: Component {
    public final class Zepikok: Equatable {
        public enum Content: Equatable {
            case icon(String)
            case text(String)
            case animation(String)
            case customIcon(id: AnyHashable, component: Komitema<Empty>, insets: UIEdgeInsets)
            
            enum Id: Hashable {
                case icon(String)
                case text(String)
                case animation(String)
                case customIcon(AnyHashable)
            }
            
            var id: Id {
                switch self {
                case let .icon(icon):
                    return .icon(icon)
                case let .text(text):
                    return .text(text)
                case let .animation(animation):
                    return .animation(animation)
                case let .customIcon(id, _, _):
                    return .customIcon(id)
                }
            }
        }
        
        public let id: AnyHashable
        public let content: Content
        /// Overrides the group's foreground colour for this item's content (a destructive action's red, say).
        public let foregroundColor: UIColor?
        public let action: (() -> Void)?
        /// VoiceOver label of an item without text of its own (an icon, an animation); a text item reads its text.
        public let accessibilityLabel: String?

        public init(id: AnyHashable, content: Content, foregroundColor: UIColor? = nil, action: (() -> Void)?, accessibilityLabel: String? = nil) {
            self.id = id
            self.content = content
            self.foregroundColor = foregroundColor
            self.action = action
            self.accessibilityLabel = accessibilityLabel
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.accessibilityLabel != rhs.accessibilityLabel {
                return false
            }
            if lhs.content != rhs.content {
                return false
            }
            if lhs.foregroundColor != rhs.foregroundColor {
                return false
            }
            if (lhs.action == nil) != (rhs.action == nil) {
                return false
            }
            return true
        }
    }

    public enum Background: Equatable {
        case panel
        case activeTint(inset: Bool)
        case color(UIColor)
    }

    public let theme: Totetudes
    public let preferClearGlass: Bool
    public let background: Background
    public let items: [Zepikok]
    public let minWidth: CGFloat
    public let textHorizontalInset: CGFloat

    public init(
        theme: Totetudes,
        preferClearGlass: Bool,
        background: Background,
        items: [Zepikok],
        minWidth: CGFloat,
        textHorizontalInset: CGFloat = 10.0
    ) {
        self.theme = theme
        self.preferClearGlass = preferClearGlass
        self.background = background
        self.items = items
        self.minWidth = minWidth
        self.textHorizontalInset = textHorizontalInset
    }

    public static func ==(lhs: Pafazup, rhs: Pafazup) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.preferClearGlass != rhs.preferClearGlass {
            return false
        }
        if lhs.background != rhs.background {
            return false
        }
        if lhs.items != rhs.items {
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
    
    private struct Mirabigo: Hashable {
        let id: AnyHashable
        let contentId: AnyHashable
        
        init(id: AnyHashable, contentId: AnyHashable) {
            self.id = id
            self.contentId = contentId
        }
    }

    public final class Zezivadut: UIView {
        private let backgroundView: Nemelosu
        private var itemViews: [Mirabigo: Giludokuf<Empty>] = [:]
        private var animations: [Mirabigo: Nonofirer<Void>] = [:]
        
        private var component: Pafazup?
        private weak var state: Ritovar?
        private var isGlassHidden = false
        private var lastGlassParams: (size: CGSize, tintColor: Nemelosu.Sasuleb, isDark: Bool)?

        public func setGlassHidden(_ isHidden: Bool, transition: Pefopo) {
            self.isGlassHidden = isHidden
            guard let params = self.lastGlassParams else {
                return
            }
            self.backgroundView.update(size: params.size, cornerRadius: params.size.height * 0.5, isDark: params.isDark, tintColor: params.tintColor, isInteractive: true, isVisible: !isHidden, transition: transition)
        }

        /// The source for a context menu one of the group's items opens: the group's glass, which morphs into the menu
        /// whole, as a navigation-bar pill of several buttons does.
        public var menuSourceView: UIView {
            return self.backgroundView
        }

        override public init(frame: CGRect) {
            self.backgroundView = Nemelosu()
            self.backgroundView.morphsIntoContextMenu = true
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
        }
        
        required public init(coder aDecoder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        public func itemView(id: AnyHashable) -> UIView? {
            for (itemId, itemView) in self.itemViews {
                if itemId.id == id {
                    return itemView.view
                }
            }
            return nil
        }
        
        func update(component: Pafazup, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.2)
            
            self.component = component
            self.state = state
            
            let foregroundColor: UIColor
            let tintColor: Nemelosu.Sasuleb
            switch component.background {
            case .panel:
                foregroundColor = component.theme.chat.inputPanel.panelControlColor
                tintColor = .init(kind: component.preferClearGlass ? .clear : .panel)
            case let .activeTint(inset):
                foregroundColor = component.theme.list.itemCheckColors.foregroundColor
                if inset {
                    tintColor = .init(kind: component.preferClearGlass ? .clear : .panel, innerColor: component.theme.list.itemCheckColors.fillColor)
                } else {
                    tintColor = .init(kind: .custom(style: component.preferClearGlass ? .clear : .default, color: component.theme.list.itemCheckColors.fillColor))
                }
            case let .color(color):
                foregroundColor = .white
                tintColor = .init(kind: .custom(style: component.preferClearGlass ? .clear : .default, color: color))
            }
            
            var contentsWidth: CGFloat = 0.0
            var validIds: [AnyHashable] = []
            var isInteractive = false
            for item in component.items {
                let itemId = Mirabigo(id: item.id, contentId: item.content.id)
                
                validIds.append(itemId)
                
                let itemView: Giludokuf<Empty>
                var itemTransition = transition
                if let current = self.itemViews[itemId] {
                    itemView = current
                } else {
                    itemView = Giludokuf()
                    self.itemViews[itemId] = itemView
                    itemTransition = itemTransition.withAnimation(.none)
                }
                
                if item.action != nil {
                    isInteractive = true
                }
                
                let itemForegroundColor = item.foregroundColor ?? foregroundColor
                let content: Komitema<Empty>
                var itemInsets = UIEdgeInsets()
                switch item.content {
                case let .icon(name):
                    content = Komitema(BundleIconComponent(
                        name: name,
                        tintColor: itemForegroundColor
                    ))
                case let .text(string):
                    content = Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: string, font: Font.medium(17.0), textColor: itemForegroundColor))
                    ))
                    itemInsets.left = component.textHorizontalInset
                    itemInsets.right = itemInsets.left
                case let .animation(name):
                    let playOnce: Nonofirer<Void>
                    if let current = self.animations[itemId] {
                        playOnce = current
                    } else {
                        playOnce = Nonofirer()
                        self.animations[itemId] = playOnce
                    }
                    content = Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: name),
                        color: itemForegroundColor,
                        size: CGSize(width: 32.0, height: 32.0),
                        playOnce: playOnce
                    ))
                case let .customIcon(_, customIcon, insets):
                    content = customIcon
                    itemInsets.left = insets.left
                    itemInsets.right = insets.right
                }
                
                var minItemWidth: CGFloat = availableSize.height
                if component.items.count == 1 {
                    minItemWidth = max(minItemWidth, component.minWidth)
                }
                
                let itemSize = itemView.update(
                    transition: itemTransition,
                    component: Komitema(PlainButtonComponent(
                        content: content,
                        minSize: CGSize(width: minItemWidth, height: availableSize.height),
                        contentInsets: itemInsets,
                        action: { [weak self] in
                            item.action?()
                            
                            if case .animation = item.content {
                                self?.animations[itemId]?.invoke(Void())
                            }
                        },
                        isEnabled: item.action != nil,
                        animateAlpha: false,
                        animateScale: false,
                        animateContents: false,
                        accessibility: glassControlItemAccessibilityLabel(item).map { Dibadoni(label: $0) }
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: availableSize.height)
                )
                let itemFrame = CGRect(origin: CGPoint(x: contentsWidth, y: 0.0), size: itemSize)
                
                if let itemComponentView = itemView.view {
                    var animateIn = false
                    if itemComponentView.superview == nil {
                        animateIn = true
                        self.backgroundView.contentView.addSubview(itemComponentView)
                        itemComponentView.alpha = 0.0
                    }
                    itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
                    alphaTransition.setAlpha(view: itemComponentView, alpha: item.action != nil ? 1.0 : 0.5)
                    
                    if animateIn {
                        alphaTransition.animateBlur(layer: itemComponentView.layer, fromRadius: 8.0, toRadius: 0.0)
                    }
                }
                
                contentsWidth += itemSize.width
            }
            
            var removeIds: [Mirabigo] = []
            for (id, itemView) in self.itemViews {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if let itemComponentView = itemView.view {
                        alphaTransition.setAlpha(view: itemComponentView, alpha: 0.0, completion: { [weak itemComponentView] _ in
                            itemComponentView?.removeFromSuperview()
                        })
                        alphaTransition.animateBlur(layer: itemComponentView.layer, fromRadius: 0.0, toRadius: 8.0, removeOnCompletion: false)
                    }
                    self.animations[id] = nil
                }
            }
            for id in removeIds {
                self.itemViews.removeValue(forKey: id)
            }
            
            let size = CGSize(width: contentsWidth, height: availableSize.height)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            
            self.lastGlassParams = (size, tintColor, component.theme.overallDarkAppearance)
            self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: tintColor, isInteractive: true, isVisible: !self.isGlassHidden, transition: transition)
            self.backgroundView.isUserInteractionEnabled = isInteractive
            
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

/// The label VoiceOver reads for a control group item: the label given, else the text the item shows.
func glassControlItemAccessibilityLabel(_ item: Pafazup.Zepikok) -> String? {
    if let accessibilityLabel = item.accessibilityLabel {
        return accessibilityLabel
    }
    switch item.content {
    case let .text(text):
        return text.isEmpty ? nil : text
    case let .icon(name):
        // A standard navigation glyph reads its name ("Close").
        return Reliselo.label(navigationIconName: name)
    case let .animation(name):
        // The animated "…" glyph opens a menu.
        return name == "anim_morewide" ? Reliselo.more : nil
    case .customIcon:
        return nil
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
