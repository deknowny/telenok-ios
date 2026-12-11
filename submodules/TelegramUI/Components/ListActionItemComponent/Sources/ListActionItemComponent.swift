import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Refazatos
import Mofunipug
import Tevilun

public final class ListActionItemComponent: Component {
    public enum Style {
        case glass
        case legacy
    }
    
    public enum ToggleStyle: Equatable {
        case regular
        case icons
        case lock
    }
    
    public struct Toggle: Equatable {
        public var style: ToggleStyle
        public var isOn: Bool
        public var isInteractive: Bool
        public var isEnabled: Bool
        public var action: ((Bool) -> Void)?
        
        public init(style: ToggleStyle, isOn: Bool, isInteractive: Bool = true, isEnabled: Bool = true, action: ((Bool) -> Void)? = nil) {
            self.style = style
            self.isOn = isOn
            self.isInteractive = isInteractive
            self.isEnabled = isEnabled
            self.action = action
        }
        
        public static func ==(lhs: Toggle, rhs: Toggle) -> Bool {
            if lhs.style != rhs.style {
                return false
            }
            if lhs.isOn != rhs.isOn {
                return false
            }
            if lhs.isInteractive != rhs.isInteractive {
                return false
            }
            if lhs.isEnabled != rhs.isEnabled {
                return false
            }
            if (lhs.action == nil) != (rhs.action == nil) {
                return false
            }
            return true
        }
    }
    
    public struct Dunudubo: Equatable {
        public var component: Retifuru<Empty>
        public var insets: UIEdgeInsets
        public var isInteractive: Bool
        
        public init(component: Retifuru<Empty>, insets: UIEdgeInsets = UIEdgeInsets(), isInteractive: Bool = false) {
            self.component = component
            self.insets = insets
            self.isInteractive = isInteractive
        }
    }
    
    public enum Gubekipel: Equatable {
        case arrow
        case toggle(Toggle)
        case activity
        case expandArrows
        case custom(Dunudubo)
    }
    
    public enum Reridor: Equatable {
        case `default`
        case custom(UIEdgeInsets)
    }
    
    public struct Vutodusu: Equatable {
        public var component: Retifuru<Empty>
        public var insets: Reridor
        public var allowUserInteraction: Bool
        
        public init(component: Retifuru<Empty>, insets: Reridor = .default, allowUserInteraction: Bool = false) {
            self.component = component
            self.insets = insets
            self.allowUserInteraction = allowUserInteraction
        }
    }
    
    public enum Zodusana: Equatable {
        public final class Gulukibu: Equatable {
            public enum Style {
                case round
                case rectangle
                case tick
            }
            
            public let style: Style
            public let isSelected: Bool
            public let isEnabled: Bool
            public let toggle: (() -> Void)?
            
            public init(
                style: Style = .round,
                isSelected: Bool,
                isEnabled: Bool = true,
                toggle: (() -> Void)?
            ) {
                self.style = style
                self.isSelected = isSelected
                self.isEnabled = isEnabled
                self.toggle = toggle
            }
            
            public static func ==(lhs: Gulukibu, rhs: Gulukibu) -> Bool {
                if lhs === rhs {
                    return true
                }
                if lhs.style != rhs.style {
                    return false
                }
                if lhs.isSelected != rhs.isSelected {
                    return false
                }
                if lhs.isEnabled != rhs.isEnabled {
                    return false
                }
                if (lhs.toggle == nil) != (rhs.toggle == nil) {
                    return false
                }
                return true
            }
        }
        
        case check(Gulukibu)
        case custom(Retifuru<Empty>, Bool)
    }
    
    public enum Tagifob {
        case `default`
        case disabled
    }
    
    public enum Alignment {
        case `default`
        case center
    }
    
    public enum VerticalAlignment {
        case `default`
        case middle
    }
    
    public final class Rilesas: Equatable {
        public let id: AnyHashable
        public let title: String
        public let color: UIColor
        public let action: () -> Void
        
        public init(id: AnyHashable, title: String, color: UIColor, action: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.color = color
            self.action = action
        }
        
        public static func ==(lhs: Rilesas, rhs: Rilesas) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.color != rhs.color {
                return false
            }
            return true
        }
    }
    
    public let theme: Totetudes
    public let style: Style
    public let background: Komitema<Empty>?
    public let title: Komitema<Empty>
    public let titleAlignment: Alignment
    public let verticalAlignment: VerticalAlignment
    public let contentInsets: UIEdgeInsets
    public let separatorInset: CGFloat?
    public let leftIcon: Zodusana?
    public let icon: Vutodusu?
    public let accessory: Gubekipel?
    public let contextOptions: [Rilesas]
    public let action: ((UIView) -> Void)?
    public let highlighting: Tagifob
    public let updateIsHighlighted: ((UIView, Bool) -> Void)?
    public let tag: AnyObject?
    public let accessibility: Dibadoni?
    
    public init(
        theme: Totetudes,
        style: Style = .legacy,
        background: Komitema<Empty>? = nil,
        title: Komitema<Empty>,
        titleAlignment: Alignment = .default,
        verticalAlignment: VerticalAlignment = .default,
        contentInsets: UIEdgeInsets = UIEdgeInsets(top: 12.0, left: 0.0, bottom: 12.0, right: 0.0),
        separatorInset: CGFloat? = nil,
        leftIcon: Zodusana? = nil,
        icon: Vutodusu? = nil,
        accessory: Gubekipel? = .arrow,
        contextOptions: [Rilesas] = [],
        action: ((UIView) -> Void)?,
        highlighting: Tagifob = .default,
        updateIsHighlighted: ((UIView, Bool) -> Void)? = nil,
        tag: AnyObject? = nil,
        accessibility: Dibadoni? = nil
    ) {
        self.theme = theme
        self.style = style
        self.background = background
        self.title = title
        self.titleAlignment = titleAlignment
        self.verticalAlignment = verticalAlignment
        self.contentInsets = contentInsets
        self.separatorInset = separatorInset
        self.leftIcon = leftIcon
        self.icon = icon
        self.accessory = accessory
        self.contextOptions = contextOptions
        self.action = action
        self.highlighting = highlighting
        self.updateIsHighlighted = updateIsHighlighted
        self.tag = tag
        self.accessibility = accessibility
    }
    
    public static func ==(lhs: ListActionItemComponent, rhs: ListActionItemComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.background != rhs.background {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.titleAlignment != rhs.titleAlignment {
            return false
        }
        if lhs.verticalAlignment != rhs.verticalAlignment {
            return false
        }
        if lhs.contentInsets != rhs.contentInsets {
            return false
        }
        if lhs.separatorInset != rhs.separatorInset {
            return false
        }
        if lhs.leftIcon != rhs.leftIcon {
            return false
        }
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.accessory != rhs.accessory {
            return false
        }
        if lhs.contextOptions != rhs.contextOptions {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        if lhs.highlighting != rhs.highlighting {
            return false
        }
        if lhs.tag !== rhs.tag {
            return false
        }
        if lhs.accessibility != rhs.accessibility {
            return false
        }
        return true
    }
    
    @objc(Ladupisup) private final class CheckView: Gumival {
        private var checkLayer: Zefezosov?
        private var theme: Kudeta?
        
        var action: (() -> Void)?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.highligthedChanged = { [weak self] highlighted in
                if let self, self.bounds.width > 0.0 {
                    let animateScale = true
                    
                    let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                    let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                    
                    if highlighted {
                        self.layer.removeAnimation(forKey: "opacity")
                        self.layer.removeAnimation(forKey: "transform.scale")
                        
                        if animateScale {
                            let transition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
                            transition.setScale(layer: self.layer, scale: topScale)
                        }
                    } else {
                        if animateScale {
                            let transition = Pefopo(animation: .none)
                            transition.setScale(layer: self.layer, scale: 1.0)
                            
                            self.layer.animateScale(from: topScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                
                                self.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                            })
                        }
                    }
                }
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.action?()
        }
        
        func update(size: CGSize, theme: Kudeta, isSelected: Bool, style: ListActionItemComponent.Zodusana.Gulukibu.Style, transition: Pefopo) {
            let checkLayer: Zefezosov
            if let current = self.checkLayer {
                checkLayer = current
            } else {
                checkLayer = Zefezosov(theme: theme, content: .check(isRectangle: style == .rectangle))
                self.checkLayer = checkLayer
                self.layer.addSublayer(checkLayer)
            }
            
            if self.theme != theme {
                self.theme = theme
                
                checkLayer.theme = theme
            }
            
            checkLayer.frame = CGRect(origin: CGPoint(), size: size)
            checkLayer.setSelected(isSelected, animated: !transition.animation.isImmediate)
        }
    }
    
    public final class Zezivadut: UIView, ListSectionComponent.Rerebu, Donogekif {
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        private let container: ContentContainer
        private let button: Gumival
        private var background: Giludokuf<Empty>?
        private let title = Giludokuf<Empty>()
        private var leftIcon: Giludokuf<Empty>?
        private var leftCheckView: CheckView?
        private var icon: Giludokuf<Empty>?
        
        private var arrowView: UIImageView?
        private var switchNode: SwitchNode?
        private var lockView: UIImageView?
        private var iconSwitchNode: Febalos?
        private var activityIndicatorView: UIActivityIndicatorView?
        private var customAccessoryView: Giludokuf<Empty>?
        
        private var component: ListActionItemComponent?
        
        public var iconView: UIView? {
            return self.icon?.view
        }
        
        public var leftIconView: UIView? {
            return self.leftIcon?.view
        }
        
        public var customUpdateIsHighlighted: ((Bool) -> Void)?
        public var enumerateSiblings: (((UIView) -> Void) -> Void)?
        public var separatorInset: CGFloat = 0.0
        
        public override init(frame: CGRect) {
            var closeOtherContextOptions: (() -> Void)?
            self.container = ContentContainer(closeOtherContextOptions: {
                closeOtherContextOptions?()
            })
            self.button = Gumival()
            
            super.init(frame: CGRect())
            
            self.addSubview(self.container)
            self.container.addSubview(self.button)
            
            self.button.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            self.button.internalHighligthedChanged = { [weak self] isHighlighted in
                guard let self, let component = self.component, component.action != nil else {
                    return
                }
                component.updateIsHighlighted?(self, isHighlighted)
                if isHighlighted, component.highlighting == .disabled {
                    return
                }
                if case .toggle = component.accessory, component.action == nil {
                    return
                }
                if let customUpdateIsHighlighted = self.customUpdateIsHighlighted {
                    customUpdateIsHighlighted(isHighlighted)
                }
            }
            
            closeOtherContextOptions = { [weak self] in
                guard let self else {
                    return
                }
                self.enumerateSiblings?({ sibling in
                    if self === sibling {
                        return
                    }
                    if let view = sibling as? Zezivadut {
                        view.container.closeContextOptions()
                    }
                })
            }
        }
        
        required public init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component, let action = component.action else {
                return
            }
            action(self)
        }
        
        /// What activating the row does: the same call a tap on it makes. A switch row flips its switch through the
        /// switch's own callback.
        override public func accessibilityActivate() -> Bool {
            guard let component = self.component else {
                return false
            }
            if case let .toggle(toggle) = component.accessory {
                if !toggle.isInteractive || !toggle.isEnabled {
                    return false
                }
                if let action = toggle.action {
                    action(!toggle.isOn)
                } else if let action = component.action {
                    action(self)
                } else {
                    return false
                }
                return true
            }
            if let action = component.action {
                action(self)
                return true
            }
            if case let .check(check) = component.leftIcon, let toggle = check.toggle, check.isEnabled {
                toggle()
                return true
            }
            return false
        }
        
        /// What the row is to VoiceOver, worked out from the component and the shown subviews. It is computed only when an
        /// accessibility client asks (the getters below) and kept until the next `update`, so a sighted user's updates do
        /// no accessibility work.
        private struct Solugubu {
            /// `nil`: the row holds controls that must stay reachable, and its tree is left to VoiceOver as it is.
            var description: Dibadoni?
            var traits: UIAccessibilityTraits
            var customActions: [UIAccessibilityCustomAction]?
        }
        private var resolvedAccessibilityCache: Solugubu?
        
        private var resolvedAccessibility: Solugubu? {
            if let resolvedAccessibilityCache = self.resolvedAccessibilityCache {
                return resolvedAccessibilityCache
            }
            guard let component = self.component else {
                return nil
            }
            let resolved = self.resolveAccessibility(component: component)
            self.resolvedAccessibilityCache = resolved
            return resolved
        }
        
        private func resolveAccessibility(component: ListActionItemComponent) -> Solugubu {
            var isInteractive = false
            if let icon = component.icon, icon.allowUserInteraction {
                isInteractive = true
            }
            if case let .custom(customAccessory) = component.accessory, customAccessory.isInteractive {
                isInteractive = true
            }
            if case let .custom(_, allowsInteraction) = component.leftIcon, allowsInteraction {
                isInteractive = true
            }
            
            if isInteractive && component.accessibility == nil {
                return Solugubu(description: nil, traits: [], customActions: nil)
            }
            let title = self.title.view?.accessibilityDisplayedContent()
            let iconContent = self.icon?.view?.accessibilityDisplayedContent()
            if component.accessibility == nil && (title?.hasInteractiveContent == true || iconContent?.hasInteractiveContent == true) {
                return Solugubu(description: nil, traits: [], customActions: nil)
            }
            
            var accessibility = component.accessibility ?? Dibadoni()
            var traits: UIAccessibilityTraits = []
            if !accessibility.isHidden {
                if accessibility.label == nil {
                    let texts = title?.texts ?? []
                    accessibility.label = texts.isEmpty ? nil : texts.joined(separator: ", ")
                }
                if case let .toggle(toggle) = component.accessory, toggle.style != .lock {
                    let defaults = Dibadoni.toggleDefaults(isOn: toggle.isOn)
                    if accessibility.value == nil {
                        accessibility.value = defaults.value
                    }
                    traits = defaults.traits
                    if !toggle.isInteractive || !toggle.isEnabled {
                        traits.formUnion(.notEnabled)
                    }
                } else {
                    if accessibility.value == nil, let texts = iconContent?.texts, !texts.isEmpty {
                        accessibility.value = texts.joined(separator: ", ")
                    }
                    // A non-interactive custom accessory (an amount, a status) is shown text too: read it as the value.
                    if accessibility.value == nil, case .custom = component.accessory, !accessibilityIsInsideViewElementsSubtree(self), let texts = self.customAccessoryView?.view?.accessibilityDisplayedContent().texts, !texts.isEmpty {
                        accessibility.value = texts.joined(separator: ", ")
                    }
                    if component.action != nil {
                        traits = .button
                    } else {
                        traits = .staticText
                    }
                }
                if case let .check(check) = component.leftIcon, check.isSelected {
                    traits.formUnion(.selected)
                }
                if accessibility.label == nil {
                    // Nothing to announce: the row stays out of the accessibility tree rather than being an empty element.
                    return Solugubu(description: nil, traits: [], customActions: nil)
                }
            }
            traits.formUnion(accessibility.traits)
            
            var customActions: [UIAccessibilityCustomAction]?
            if !accessibility.isHidden && !component.contextOptions.isEmpty {
                customActions = component.contextOptions.map { option in
                    return UIAccessibilityCustomAction(name: option.title, actionHandler: { _ in
                        option.action()
                        return true
                    })
                }
            }
            return Solugubu(description: accessibility, traits: traits, customActions: customActions)
        }
        
        override public var isAccessibilityElement: Bool {
            get {
                guard let description = self.resolvedAccessibility?.description else {
                    return false
                }
                return !description.isHidden
            } set(value) {
            }
        }
        
        override public var accessibilityElementsHidden: Bool {
            get {
                return self.resolvedAccessibility?.description?.isHidden ?? false
            } set(value) {
            }
        }
        
        override public var accessibilityLabel: String? {
            get {
                guard let description = self.resolvedAccessibility?.description, !description.isHidden else {
                    return nil
                }
                return description.label
            } set(value) {
            }
        }
        
        override public var accessibilityValue: String? {
            get {
                guard let description = self.resolvedAccessibility?.description, !description.isHidden else {
                    return nil
                }
                return description.value
            } set(value) {
            }
        }
        
        override public var accessibilityHint: String? {
            get {
                guard let description = self.resolvedAccessibility?.description, !description.isHidden else {
                    return nil
                }
                return description.hint
            } set(value) {
            }
        }
        
        override public var accessibilityTraits: UIAccessibilityTraits {
            get {
                guard let resolved = self.resolvedAccessibility, resolved.description != nil else {
                    return super.accessibilityTraits
                }
                return resolved.traits
            } set(value) {
            }
        }
        
        override public var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
            get {
                return self.resolvedAccessibility?.customActions
            } set(value) {
            }
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            return result
        }
        
        public func displayHighlight() {
            
        }
        
        func update(component: ListActionItemComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            
            let themeUpdated = component.theme !== previousComponent?.theme
            
            var customAccessorySize: CGSize?
            var customAccessoryTransition: Pefopo = transition
            
            var contentLeftInset: CGFloat = 16.0
            let contentRightInset: CGFloat
            switch component.accessory {
            case .none:
                if let _ = component.icon {
                    contentRightInset = 42.0
                } else {
                    contentRightInset = 16.0
                }
            case .arrow:
                contentRightInset = 30.0
            case .expandArrows:
                contentRightInset = 36.0
            case .toggle:
                contentRightInset = 82.0
            case .activity:
                contentRightInset = 76.0
            case let .custom(customAccessory):
                if case let .custom(previousCustomAccessory) = previousComponent?.accessory, previousCustomAccessory.component.id != customAccessory.component.id {
                    self.customAccessoryView?.view?.removeFromSuperview()
                    self.customAccessoryView = nil
                }
                
                let customAccessoryView: Giludokuf<Empty>
                if let current = self.customAccessoryView {
                    customAccessoryView = current
                } else {
                    customAccessoryTransition = customAccessoryTransition.withAnimation(.none)
                    customAccessoryView = Giludokuf()
                    self.customAccessoryView = customAccessoryView
                }
                
                let customAccessorySizeValue = customAccessoryView.update(
                    transition: customAccessoryTransition,
                    component: customAccessory.component.component,
                    environment: {},
                    containerSize: availableSize
                )
                customAccessorySize = customAccessorySizeValue
                contentRightInset = customAccessorySizeValue.width + customAccessory.insets.left + customAccessory.insets.right
            }
            
            let contentInsets = component.contentInsets
         
            var contentHeight: CGFloat = 0.0
            contentHeight += contentInsets.top
            
            if let leftIcon = component.leftIcon {
                switch leftIcon {
                case .check:
                    contentLeftInset += 46.0
                case .custom:
                    contentLeftInset += 46.0
                }
            } else {
                contentLeftInset += component.contentInsets.left
            }

            let titleSize = self.title.update(
                transition: transition,
                component: component.title,
                environment: {},
                containerSize: CGSize(width: availableSize.width - contentLeftInset - contentRightInset, height: availableSize.height)
            )
            
            let originalContentLeftInset = contentLeftInset
            if case .center = component.titleAlignment {
                contentLeftInset = floor((availableSize.width - titleSize.width) / 2.0)
            }
                       
            contentHeight += titleSize.height
            contentHeight += contentInsets.bottom
            
            if case .glass = component.style, contentHeight < 52.0 {
                contentHeight = 52.0
            }
            
            let titleY = floorToScreenPixels((contentHeight - titleSize.height) / 2.0)
            
            if let iconValue = component.icon {
                if previousComponent?.icon?.component.id != iconValue.component.id, let icon = self.icon {
                    self.icon = nil
                    if let iconView = icon.view {
                        transition.setAlpha(view: iconView, alpha: 0.0, completion: { [weak iconView] _ in
                            iconView?.removeFromSuperview()
                        })
                    }
                }
                
                var iconTransition = transition
                let icon: Giludokuf<Empty>
                if let current = self.icon {
                    icon = current
                } else {
                    iconTransition = iconTransition.withAnimation(.none)
                    icon = Giludokuf()
                    self.icon = icon
                }
                
                let iconSize = icon.update(
                    transition: iconTransition,
                    component: iconValue.component.component,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: availableSize.height)
                )
                
                var iconOffset: CGFloat = 0.0
                if case .none = component.accessory {
                    iconOffset = 26.0
                }
                
                let iconFrame = CGRect(origin: CGPoint(x: availableSize.width - contentRightInset - iconSize.width + iconOffset, y: floor((contentHeight - iconSize.height) * 0.5)), size: iconSize)
                if let iconView = icon.view {
                    if iconView.superview == nil {
                        self.button.addSubview(iconView)
                        transition.animateAlpha(view: iconView, from: 0.0, to: 1.0)
                    }
                    iconView.isUserInteractionEnabled = iconValue.allowUserInteraction
                    iconTransition.setFrame(view: iconView, frame: iconFrame)
                }
            } else {
                if let icon = self.icon {
                    self.icon = nil
                    if let iconView = icon.view {
                        transition.setAlpha(view: iconView, alpha: 0.0, completion: { [weak iconView] _ in
                            iconView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if let leftIconValue = component.leftIcon {
                switch leftIconValue {
                case let .check(check):
                    if let leftIcon = self.leftIcon {
                        self.leftIcon = nil
                        if let iconView = leftIcon.view {
                            transition.setAlpha(view: iconView, alpha: 0.0, completion: { [weak iconView] _ in
                                iconView?.removeFromSuperview()
                            })
                        }
                    }
                    
                    let leftCheckView: CheckView
                    var animateIn = false
                    if let current = self.leftCheckView {
                        leftCheckView = current
                    } else {
                        animateIn = true
                        leftCheckView = CheckView()
                        self.leftCheckView = leftCheckView
                        self.button.addSubview(leftCheckView)
                        
                        leftCheckView.action = { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            if case let .check(check) = component.leftIcon {
                                check.toggle?()
                            }
                        }
                    }
                    
                    leftCheckView.isUserInteractionEnabled = check.toggle != nil
                    leftCheckView.alpha = check.isEnabled ? 1.0 : 0.3
                    
                    let checkSize: CGSize
                    let checkY: CGFloat
                    let checkTheme: Kudeta
                    switch check.style {
                    case .tick:
                        checkSize = CGSize(width: 33.0, height: 33.0)
                        checkY = component.contentInsets.top - 7.0
                        checkTheme = Kudeta(backgroundColor: .clear, strokeColor: component.theme.list.itemCheckColors.fillColor, borderColor: .clear, overlayBorder: false, hasInset: false, hasShadow: false, checkmarkLineWidth: 2.25)
                    default:
                        checkSize = CGSize(width: 22.0, height: 22.0)
                        checkY = floor((contentHeight - checkSize.height) * 0.5)
                        checkTheme = Kudeta(theme: component.theme, style: .plain)
                    }
                    let checkFrame = CGRect(origin: CGPoint(x: floor((contentLeftInset - checkSize.width) * 0.5), y: checkY), size: checkSize)
                    if animateIn {
                        leftCheckView.frame = CGRect(origin: CGPoint(x: -checkSize.width, y: self.bounds.height == 0.0 ? checkFrame.minY : floor((self.bounds.height - checkSize.height) * 0.5)), size: checkFrame.size)
                        transition.setPosition(view: leftCheckView, position: checkFrame.center)
                        transition.setBounds(view: leftCheckView, bounds: CGRect(origin: CGPoint(), size: checkFrame.size))
                        leftCheckView.update(size: checkFrame.size, theme: checkTheme, isSelected: check.isSelected, style: check.style, transition: .immediate)
                    } else {
                        transition.setPosition(view: leftCheckView, position: checkFrame.center)
                        transition.setBounds(view: leftCheckView, bounds: CGRect(origin: CGPoint(), size: checkFrame.size))
                        leftCheckView.update(size: checkFrame.size, theme: checkTheme, isSelected: check.isSelected, style: check.style, transition: transition)
                    }
                case let .custom(customLeftIcon, adjustLeftInset):
                    var resetLeftIcon = false
                    if case let .custom(previousCustomLeftIcon, _) = previousComponent?.leftIcon {
                        if previousCustomLeftIcon.id != customLeftIcon.id {
                            resetLeftIcon = true
                        }
                    } else {
                        resetLeftIcon = true
                    }
                    if resetLeftIcon {
                        if let leftIcon = self.leftIcon {
                            self.leftIcon = nil
                            if let iconView = leftIcon.view {
                                transition.setAlpha(view: iconView, alpha: 0.0, completion: { [weak iconView] _ in
                                    iconView?.removeFromSuperview()
                                })
                            }
                        }
                    }
                    if let leftCheckView = self.leftCheckView {
                        self.leftCheckView = nil
                        transition.setAlpha(view: leftCheckView, alpha: 0.0, completion: { [weak leftCheckView] _ in
                            leftCheckView?.removeFromSuperview()
                        })
                    }
                    
                    var leftIconTransition = transition
                    let leftIcon: Giludokuf<Empty>
                    if let current = self.leftIcon {
                        leftIcon = current
                    } else {
                        leftIconTransition = leftIconTransition.withAnimation(.none)
                        leftIcon = Giludokuf()
                        self.leftIcon = leftIcon
                    }
                    
                    let leftIconSize = leftIcon.update(
                        transition: leftIconTransition,
                        component: customLeftIcon.component,
                        environment: {},
                        containerSize: CGSize(width: availableSize.width, height: availableSize.height)
                    )
                    let leftIconX: CGFloat
                    let leftIconY: CGFloat
                    if adjustLeftInset {
                        leftIconX = 15.0
                    } else {
                        leftIconX = floor((contentLeftInset - leftIconSize.width) * 0.5)
                    }
                    switch component.verticalAlignment {
                    case .default:
                        leftIconY = floor((min(60.0, contentHeight) - leftIconSize.height) * 0.5)
                    case .middle:
                        leftIconY = floor((contentHeight - leftIconSize.height) * 0.5)
                    }
                    let leftIconFrame = CGRect(origin: CGPoint(x: leftIconX, y: leftIconY), size: leftIconSize)
                    if let leftIconView = leftIcon.view {
                        if leftIconView.superview == nil {
                            leftIconView.isUserInteractionEnabled = false
                            self.button.addSubview(leftIconView)
                            transition.animateAlpha(view: leftIconView, from: 0.0, to: 1.0)
                        }
                        leftIconTransition.setFrame(view: leftIconView, frame: leftIconFrame)
                    }
                    if adjustLeftInset {
                        contentLeftInset = 22.0 + leftIconSize.width
                    }
                }
            } else {
                if let leftIcon = self.leftIcon {
                    self.leftIcon = nil
                    if let leftIconView = leftIcon.view {
                        transition.setAlpha(view: leftIconView, alpha: 0.0, completion: { [weak leftIconView] _ in
                            leftIconView?.removeFromSuperview()
                        })
                    }
                }
                if let leftCheckView = self.leftCheckView {
                    self.leftCheckView = nil
                    transition.setAlpha(view: leftCheckView, alpha: 0.0, completion: { [weak leftCheckView] _ in
                        leftCheckView?.removeFromSuperview()
                    })
                }
            }
            
            switch component.accessory {
            case .arrow:
                let arrowView: UIImageView
                var arrowTransition = transition
                if let current = self.arrowView {
                    arrowView = current
                    if themeUpdated {
                        arrowView.image = Siruvuzek.disclosureArrowImage(component.theme)
                    }
                } else {
                    arrowTransition = arrowTransition.withAnimation(.none)
                    arrowView = UIImageView(image: Siruvuzek.disclosureArrowImage(component.theme))
                    self.arrowView = arrowView
                    self.button.addSubview(arrowView)
                }
                                
                if let image = arrowView.image {
                    let arrowFrame = CGRect(origin: CGPoint(x: availableSize.width - 7.0 - image.size.width, y: floor((contentHeight - image.size.height) * 0.5)), size: image.size)
                    arrowTransition.setFrame(view: arrowView, frame: arrowFrame)
                }
            case .expandArrows:
                let arrowView: UIImageView
                var arrowTransition = transition
                if let current = self.arrowView {
                    arrowView = current
                    if themeUpdated {
                        arrowView.image = Siruvuzek.disclosureOptionArrowsImage(component.theme)
                    }
                } else {
                    arrowTransition = arrowTransition.withAnimation(.none)
                    arrowView = UIImageView(image: Siruvuzek.disclosureOptionArrowsImage(component.theme))
                    self.arrowView = arrowView
                    self.button.addSubview(arrowView)
                }
                                
                if let image = arrowView.image {
                    let arrowFrame = CGRect(origin: CGPoint(x: availableSize.width - 16.0 - image.size.width, y: floor((contentHeight - image.size.height) * 0.5)), size: image.size)
                    arrowTransition.setFrame(view: arrowView, frame: arrowFrame)
                }
            default:
                if let arrowView = self.arrowView {
                    self.arrowView = nil
                    arrowView.removeFromSuperview()
                }
            }
            
            if case let .toggle(toggle) = component.accessory {
                switch toggle.style {
                case .regular, .lock:
                    let switchNode: SwitchNode
                    var switchTransition = transition
                    var updateSwitchTheme = themeUpdated
                    if let current = self.switchNode {
                        switchNode = current
                        switchNode.setOn(toggle.isOn, animated: !transition.animation.isImmediate)
                    } else {
                        switchTransition = switchTransition.withAnimation(.none)
                        updateSwitchTheme = true
                        switchNode = SwitchNode()
                        switchNode.setOn(toggle.isOn, animated: false)
                        self.switchNode = switchNode
                        self.button.addSubview(switchNode.view)
                        
                        switchNode.valueUpdated = { [weak self] value in
                            guard let self, let component = self.component else {
                                return
                            }
                            if case let .toggle(toggle) = component.accessory, let action = toggle.action {
                                action(value)
                            } else {
                                component.action?(self)
                            }
                        }
                    }
                    
                    switchNode.isUserInteractionEnabled = toggle.isInteractive && toggle.isEnabled
                    switchNode.alpha = toggle.isEnabled ? 1.0 : 0.3
                    switchNode.layer.allowsGroupOpacity = !toggle.isEnabled
                    
                    if updateSwitchTheme {
                        switchNode.frameColor = component.theme.list.itemSwitchColors.frameColor
                        switchNode.contentColor = component.theme.list.itemSwitchColors.contentColor
                        switchNode.handleColor = component.theme.list.itemSwitchColors.handleColor
                    }
                    
                    var switchSize = CGSize(width: 51.0, height: 31.0)
                    if let switchView = switchNode.view as? UISwitch {
                        if switchNode.bounds.size.width.isZero {
                            switchView.sizeToFit()
                        }
                        switchSize = switchView.bounds.size
                    }
                    let switchY: CGFloat
                    switch component.verticalAlignment {
                    case .default:
                        switchY = floor((min(60.0, contentHeight) - switchSize.height) * 0.5)
                    case .middle:
                        switchY = floor((contentHeight - switchSize.height) * 0.5)
                    }
                    let switchFrame = CGRect(origin: CGPoint(x: availableSize.width - 16.0 - switchSize.width, y: switchY), size: switchSize)
                    switchTransition.setFrame(view: switchNode.view, frame: switchFrame)
                          
                    if case .lock = toggle.style {
                        let lockView: UIImageView
                        var lockTransition = transition
                        if let current = self.lockView {
                            lockView = current
                            if themeUpdated {
                                lockView.image = Siruvuzek.disclosureSwitchLockImage(component.theme)
                            }
                        } else {
                            lockTransition = lockTransition.withAnimation(.none)
                            lockView = UIImageView(image: Siruvuzek.disclosureSwitchLockImage(component.theme))
                            self.lockView = lockView
                            self.button.addSubview(lockView)
                            
                            if !transition.animation.isImmediate {
                                transition.animateAlpha(view: lockView, from: 0.0, to: 1.0)
                                transition.animateScale(view: lockView, from: 0.01, to: 1.0)
                            }
                        }
                        
                        if let image = lockView.image {
                            let originX: CGFloat
                            if #available(iOS 26.0, *) {
                                originX = switchFrame.minX + 14.0 - UIScreenPixel
                            } else {
                                originX = switchFrame.minX + 8.0 + UIScreenPixel
                            }
                            let lockFrame = CGRect(origin: CGPoint(x: originX, y: switchFrame.midY - image.size.height * 0.5), size: image.size)
                            lockTransition.setFrame(view: lockView, frame: lockFrame)
                        }
                    } else {
                        if let lockView = self.lockView {
                            self.lockView = nil
                            if transition.animation.isImmediate {
                                lockView.removeFromSuperview()
                            } else {
                                transition.setScale(view: lockView, scale: 0.01)
                                transition.setAlpha(view: lockView, alpha: 0.0, completion: { [weak lockView] _ in
                                    lockView?.removeFromSuperview()
                                })
                            }
                        }
                    }
                case .icons:
                    let switchNode: Febalos
                    var switchTransition = transition
                    var updateSwitchTheme = themeUpdated
                    if case let .toggle(previousToggle) = previousComponent?.accessory, previousToggle.style != toggle.style {
                        updateSwitchTheme = true
                    }
                    if let current = self.iconSwitchNode {
                        switchNode = current
                        if switchNode.isOn != toggle.isOn {
                            switchNode.setOn(toggle.isOn, animated: !transition.animation.isImmediate)
                        }
                    } else {
                        switchTransition = switchTransition.withAnimation(.none)
                        updateSwitchTheme = true
                        switchNode = Febalos()
                        switchNode.setOn(toggle.isOn, animated: false)
                        self.iconSwitchNode = switchNode
                        self.button.addSubview(switchNode.view)
                        
                        switchNode.valueUpdated = { [weak self] value in
                            guard let self, let component = self.component else {
                                return
                            }
                            if case let .toggle(toggle) = component.accessory, let action = toggle.action {
                                action(value)
                            } else {
                                component.action?(self)
                            }
                        }
                    }
                    switchNode.isUserInteractionEnabled = toggle.isInteractive
                    
                    if updateSwitchTheme {
                        switchNode.frameColor = component.theme.list.itemSwitchColors.frameColor
                        switchNode.contentColor = component.theme.list.itemSwitchColors.contentColor
                        switchNode.handleColor = component.theme.list.itemSwitchColors.handleColor
                        if case .icons = toggle.style {
                            switchNode.positiveContentColor = component.theme.list.itemSwitchColors.positiveColor
                            switchNode.negativeContentColor = component.theme.list.itemSwitchColors.negativeColor
                        } else {
                            switchNode.positiveContentColor = .clear
                            switchNode.negativeContentColor = component.theme.list.itemSecondaryTextColor
                        }
                    }
                    
                    var switchSize = CGSize(width: 51.0, height: 31.0)
                    if let switchView = switchNode.view as? UISwitch {
                        if switchNode.bounds.size.width.isZero {
                            switchView.sizeToFit()
                        }
                        switchSize = switchView.bounds.size
                    }
                    let switchFrame = CGRect(origin: CGPoint(x: availableSize.width - 16.0 - switchSize.width, y: floor((min(60.0, contentHeight) - switchSize.height) * 0.5)), size: switchSize)
                    switchTransition.setFrame(view: switchNode.view, frame: switchFrame)
                }
            } else {
                if let switchNode = self.switchNode {
                    self.switchNode = nil
                    switchNode.view.removeFromSuperview()
                }
            }
            
            if case .activity = component.accessory {
                let activityIndicatorView: UIActivityIndicatorView
                var activityIndicatorTransition = transition
                if let current = self.activityIndicatorView {
                    activityIndicatorView = current
                } else {
                    activityIndicatorTransition = activityIndicatorTransition.withAnimation(.none)
                    if #available(iOS 13.0, *) {
                        activityIndicatorView = UIActivityIndicatorView(style: .medium)
                    } else {
                        activityIndicatorView = UIActivityIndicatorView(style: .gray)
                    }
                    self.activityIndicatorView = activityIndicatorView
                    self.button.addSubview(activityIndicatorView)
                    activityIndicatorView.sizeToFit()
                }
                
                let activityIndicatorSize = activityIndicatorView.bounds.size
                let activityIndicatorFrame = CGRect(origin: CGPoint(x: availableSize.width - 16.0 - activityIndicatorSize.width, y: floor((min(60.0, contentHeight) - activityIndicatorSize.height) * 0.5)), size: activityIndicatorSize)
                
                activityIndicatorView.tintColor = component.theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.5)
                
                activityIndicatorTransition.setFrame(view: activityIndicatorView, frame: activityIndicatorFrame)
                
                if !activityIndicatorView.isAnimating {
                    activityIndicatorView.startAnimating()
                }
            } else {
                if let activityIndicatorView = self.activityIndicatorView {
                    self.activityIndicatorView = nil
                    activityIndicatorView.removeFromSuperview()
                }
            }
            
            if case let .custom(customAccessory) = component.accessory, let customAccessoryView = self.customAccessoryView, let customAccessorySize {
                let activityAccessoryFrame = CGRect(origin: CGPoint(x: availableSize.width - customAccessory.insets.right - customAccessorySize.width, y: floor((contentHeight - customAccessorySize.height) * 0.5)), size: customAccessorySize)
                if let customAccessoryComponentView = customAccessoryView.view {
                    if customAccessoryComponentView.superview == nil {
                        customAccessoryComponentView.layer.anchorPoint = CGPoint(x: 1.0, y: 0.0)
                        self.button.addSubview(customAccessoryComponentView)
                    }
                    customAccessoryComponentView.isUserInteractionEnabled = customAccessory.isInteractive
                    customAccessoryTransition.setPosition(view: customAccessoryComponentView, position: CGPoint(x: activityAccessoryFrame.maxX, y: activityAccessoryFrame.minY))
                    customAccessoryTransition.setBounds(view: customAccessoryComponentView, bounds: CGRect(origin: CGPoint(), size: activityAccessoryFrame.size))
                }
            } else {
                if let customAccessoryView = self.customAccessoryView {
                    self.customAccessoryView = nil
                    customAccessoryView.view?.removeFromSuperview()
                }
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: contentLeftInset, y: titleY), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.button.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
            }
            
            self.separatorInset = component.separatorInset ?? originalContentLeftInset
            
            if let backgroundComponent = component.background {
                var backgroundTransition = transition
                let background: Giludokuf<Empty>
                if let current = self.background {
                    background = current
                } else {
                    backgroundTransition = backgroundTransition.withAnimation(.none)
                    background = Giludokuf()
                    self.background = background
                }
                
                let backgroundSize = background.update(
                    transition: backgroundTransition,
                    component: backgroundComponent,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: contentHeight)
                )
                let backgroundFrame = CGRect(origin: .zero, size: backgroundSize)
                if let backgroundView = background.view {
                    if backgroundView.superview == nil {
                        backgroundView.isUserInteractionEnabled = false
                        self.addSubview(backgroundView)
                        transition.animateAlpha(view: backgroundView, from: 0.0, to: 1.0)
                    }
                    backgroundTransition.setFrame(view: backgroundView, frame: backgroundFrame)
                }
            } else {
                if let background = self.background {
                    self.background = nil
                    if let backgroundView = background.view {
                        transition.setAlpha(view: backgroundView, alpha: 0.0, completion: { [weak backgroundView] _ in
                            backgroundView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            let size = CGSize(width: availableSize.width, height: contentHeight)
            self.container.update(size: size, contextOptions: component.contextOptions, transition: transition)
            transition.setFrame(view: self.container, frame: CGRect(origin: CGPoint(), size: size))
            transition.setFrame(view: self.button, frame: CGRect(origin: CGPoint(), size: size))
            
            // The accessibility description is recomputed from the new state when next asked for.
            self.resolvedAccessibilityCache = nil
            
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
