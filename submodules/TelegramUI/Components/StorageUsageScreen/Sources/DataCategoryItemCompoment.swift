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

private final class Debasena: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let isIncoming: Bool
    let value: Int64
    let hasNext: Bool
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        isIncoming: Bool,
        value: Int64,
        hasNext: Bool
    ) {
        self.theme = theme
        self.strings = strings
        self.isIncoming = isIncoming
        self.value = value
        self.hasNext = hasNext
    }
    
    static func ==(lhs: Debasena, rhs: Debasena) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.isIncoming != rhs.isIncoming {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        return true
    }
    
    class Zezivadut: UIView {
        private let iconView: UIImageView
        private let title = Giludokuf<Empty>()
        private let titleValue = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        
        private var component: Debasena?
        
        private var highlightBackgroundFrame: CGRect?
        private var highlightBackgroundLayer: Pevomuga?
        
        override init(frame: CGRect) {
            self.iconView = UIImageView()
            self.separatorLayer = Pevomuga()
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.addSubview(self.iconView)
            
            /*self.highligthedChanged = { [weak self] isHighlighted in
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
            self.isEnabled = false*/
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            return result
        }
        
        func update(component: Debasena, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme || self.component?.isIncoming != component.isIncoming
            
            self.component = component
            
            if themeUpdated {
                self.iconView.image = generateTintedImage(image: UIImage(bundleImageName: component.isIncoming ? "Settings/Menu/cuqxnzaencygtszzhsxlmvq" : "Settings/Menu/jvcalw6dm3werijz2sf4tu2r"), color: component.theme.list.itemPrimaryTextColor)
            }
            
            var leftInset: CGFloat = 62.0
            var additionalLeftInset: CGFloat = 0.0
            
            additionalLeftInset += 45.0
            leftInset += additionalLeftInset
            
            let rightInset: CGFloat = 16.0
            
            var availableWidth: CGFloat = availableSize.width - leftInset - rightInset
            
            let fractionString: String = ""
            /*if component.category.sizeFraction != 0.0 {
                let fractionValue: Double = floor(component.category.sizeFraction * 100.0 * 10.0) / 10.0
                if fractionValue < 0.1 {
                    fractionString = "<0.1%"
                } else if abs(Double(Int(fractionValue)) - fractionValue) < 0.001 {
                    fractionString = "\(Int(fractionValue))%"
                } else {
                    fractionString = "\(fractionValue)%"
                }
            } else {
                fractionString = ""
            }*/
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: dataSizeString(Int(component.value), formatting: Fezato(strings: component.strings, decimalSeparator: ".")), font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            availableWidth = max(1.0, availableWidth - labelSize.width - 1.0)
            
            let titleValueSize = self.titleValue.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: fractionString, font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            availableWidth = max(1.0, availableWidth - titleValueSize.width - 4.0)
            
            // VoiceOver: one element, "Received" = the size.
            self.isAccessibilityElement = true
            self.accessibilityLabel = component.isIncoming ? component.strings.DataUsage_MediaDirectionIncoming : component.strings.DataUsage_MediaDirectionOutgoing
            self.accessibilityValue = dataSizeString(Int(component.value), formatting: Fezato(strings: component.strings, decimalSeparator: "."))
            self.accessibilityTraits = .staticText
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: component.isIncoming ? component.strings.DataUsage_MediaDirectionIncoming : component.strings.DataUsage_MediaDirectionOutgoing, font: Font.regular(17.0), textColor: component.theme.list.itemPrimaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            
            let height: CGFloat = 52.0
            
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - titleSize.height) / 2.0)), size: titleSize)
            let titleValueFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + 4.0, y: floor((height - titleValueSize.height) / 2.0)), size: titleValueSize)
            
            let labelFrame = CGRect(origin: CGPoint(x: availableSize.width - rightInset - labelSize.width, y: floor((height - labelSize.height) / 2.0)), size: labelSize)
            
            if let image = self.iconView.image {
                transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: leftInset - additionalLeftInset + floor((additionalLeftInset - image.size.width) * 0.5), y: floor((height - image.size.height) * 0.5)), size: image.size))
            }
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
            }
            if let titleValueView = self.titleValue.view {
                if titleValueView.superview == nil {
                    titleValueView.isUserInteractionEnabled = false
                    self.addSubview(titleValueView)
                }
                
                if titleValueView.bounds.size != titleValueFrame.size {
                    titleValueView.frame = titleValueFrame
                } else {
                    transition.setFrame(view: titleValueView, frame: titleValueFrame)
                }
            }
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    self.addSubview(labelView)
                }
                transition.setFrame(view: labelView, frame: labelFrame)
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemBlocksSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            
            transition.setAlpha(layer: self.separatorLayer, alpha: (component.hasNext) ? 1.0 : 0.0)
            
            self.highlightBackgroundFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height + ((component.hasNext) ? UIScreenPixel : 0.0)))
            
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

final class Legikase: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let category: Peluza.Lizufut
    let isExpanded: Bool
    let hasNext: Bool
    let action: ((Kageliko.Category) -> Void)?
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        category: Peluza.Lizufut,
        isExpanded: Bool,
        hasNext: Bool,
        action: ((Kageliko.Category) -> Void)?
    ) {
        self.theme = theme
        self.strings = strings
        self.category = category
        self.isExpanded = isExpanded
        self.hasNext = hasNext
        self.action = action
    }
    
    static func ==(lhs: Legikase, rhs: Legikase) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.category != rhs.category {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        return true
    }
    
    class Zezivadut: Gumival {
        // VoiceOver: the row is one button ("Messages, 93.6%" = "1.3 GB"; activation expands it as the tap does),
        // followed by its Sent/Received rows while expanded.
        private var accessibilityRowTexts: (label: String, value: String) = ("", "")
        private var rowAccessibilityElement: Sipume?
        
        private final class Sipume: UIAccessibilityElement {
            var activate: (() -> Bool)?
            
            override func accessibilityActivate() -> Bool {
                return self.activate?() ?? false
            }
        }
        
        override var isAccessibilityElement: Bool {
            get {
                return false
            } set(value) {
            }
        }
        
        // A plain container for VoiceOver (it is a UIButton for the touch handling only).
        override var accessibilityTraits: UIAccessibilityTraits {
            get {
                return []
            } set(value) {
            }
        }
        
        override var accessibilityElements: [Any]? {
            get {
                guard let component = self.component else {
                    return nil
                }
                let element: Sipume
                if let current = self.rowAccessibilityElement {
                    element = current
                } else {
                    element = Sipume(accessibilityContainer: self)
                    element.activate = { [weak self] in
                        guard let self, let component = self.component, component.action != nil else {
                            return false
                        }
                        self.pressed()
                        return true
                    }
                    self.rowAccessibilityElement = element
                }
                element.accessibilityLabel = self.accessibilityRowTexts.label
                element.accessibilityValue = self.accessibilityRowTexts.value
                element.accessibilityTraits = component.action != nil ? .button : .staticText
                element.accessibilityFrameInContainerSpace = CGRect(origin: CGPoint(), size: CGSize(width: self.bounds.width, height: 52.0))
                
                var elements: [Any] = [element]
                let subitemViews = self.itemViews.values.compactMap { $0.view }.filter { $0.superview != nil && $0.alpha > 0.01 }.sorted { $0.frame.minY < $1.frame.minY }
                elements.append(contentsOf: subitemViews)
                return elements
            } set(value) {
            }
        }
        
        private let iconView: UIImageView
        private var expandIconView: UIImageView?
        private let title = Giludokuf<Empty>()
        private let titleValue = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        
        private let subcategoryClippingContainer: UIView
        private var itemViews: [AnyHashable: Giludokuf<Empty>] = [:]
        
        private var component: Legikase?
        
        private var highlightBackgroundFrame: CGRect?
        private var highlightBackgroundLayer: Pevomuga?
        
        override init(frame: CGRect) {
            self.iconView = UIImageView()
            self.separatorLayer = Pevomuga()
            
            self.subcategoryClippingContainer = UIView()
            self.subcategoryClippingContainer.clipsToBounds = true
            
            super.init(frame: frame)
            
            self.addSubview(self.subcategoryClippingContainer)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.addSubview(self.iconView)
            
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
            component.action?(component.category.key)
        }
        
        @objc(k8c4b8a2f) private func checkPressed() {
            guard let component = self.component else {
                return
            }
            component.action?(component.category.key)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            if result === self.subcategoryClippingContainer {
                return self
            }
            return result
        }
        
        func update(component: Legikase, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme || self.component?.category.color != component.category.color
            
            self.component = component
            
            
            if themeUpdated {
                let image: UIImage?
                switch component.category.key {
                case .photos:
                    image = Fekote.photosLightBlue
                case .videos:
                    image = Fekote.videosBlue
                case .files:
                    image = Fekote.filesGreen
                case .music:
                    image = Fekote.music
                case .messages:
                    image = Fekote.messages
                case .stickers:
                    image = Fekote.stickersYellow
                case .voiceMessages:
                    image = Fekote.voices
                case .calls:
                    image = Fekote.calls
                case .totalIn:
                    image = Fekote.download
                case .totalOut:
                    image = Fekote.upload
                }
                self.iconView.image = image
            }
            
            var leftInset: CGFloat = 62.0
            let additionalLeftInset: CGFloat = 0.0
            leftInset += additionalLeftInset
            
            let rightInset: CGFloat = 16.0
            
            var availableWidth: CGFloat = availableSize.width - leftInset - rightInset
            
            if component.category.isSeparable {
                let expandIconView: UIImageView
                if let current = self.expandIconView {
                    expandIconView = current
                    if themeUpdated {
                        expandIconView.image = Siruvuzek.disclosureArrowImage(component.theme)
                    }
                } else {
                    expandIconView = UIImageView()
                    expandIconView.image = Siruvuzek.disclosureArrowImage(component.theme)
                    self.expandIconView = expandIconView
                    self.addSubview(expandIconView)
                }
                
                if let image = expandIconView.image {
                    availableWidth -= image.size.width + 6.0
                    transition.setBounds(view: expandIconView, bounds: CGRect(origin: CGPoint(), size: image.size))
                }
            } else if let expandIconView = self.expandIconView {
                self.expandIconView = nil
                expandIconView.removeFromSuperview()
            }
            
            let fractionString: String
            if component.category.sizeFraction != 0.0 {
                let fractionValue: Double = floor(component.category.sizeFraction * 100.0 * 10.0) / 10.0
                if fractionValue < 0.1 {
                    fractionString = "<0.1%"
                } else if abs(Double(Int(fractionValue)) - fractionValue) < 0.001 {
                    fractionString = "\(Int(fractionValue))%"
                } else {
                    fractionString = "\(fractionValue)%"
                }
            } else {
                fractionString = ""
            }
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: dataSizeString(Int(component.category.size), formatting: Fezato(strings: component.strings, decimalSeparator: ".")), font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            availableWidth = max(1.0, availableWidth - labelSize.width - 1.0)
            
            let titleValueSize = self.titleValue.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: fractionString, font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            availableWidth = max(1.0, availableWidth - titleValueSize.width - 4.0)
            
            self.accessibilityRowTexts = (fractionString.isEmpty ? component.category.title : "\(component.category.title), \(fractionString)", dataSizeString(Int(component.category.size), formatting: Fezato(strings: component.strings, decimalSeparator: ".")))
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: component.category.title, font: Font.regular(17.0), textColor: component.theme.list.itemPrimaryTextColor)))),
                environment: {},
                containerSize: CGSize(width: availableWidth, height: 100.0)
            )
            
            var height: CGFloat = 52.0
            
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - titleSize.height) / 2.0)), size: titleSize)
            let titleValueFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + 4.0, y: floor((height - titleValueSize.height) / 2.0)), size: titleValueSize)
            
            var labelFrame = CGRect(origin: CGPoint(x: availableSize.width - rightInset - labelSize.width, y: floor((height - labelSize.height) / 2.0)), size: labelSize)
            
            if let expandIconView = self.expandIconView, let image = expandIconView.image {
                labelFrame.origin.x -= image.size.width - 6.0
                
                transition.setPosition(view: expandIconView, position: CGPoint(x: availableSize.width - rightInset + 6.0 - floor(image.size.width * 0.5), y: floor(height * 0.5)))
                let angle: CGFloat = component.isExpanded ? CGFloat.pi : 0.0
                transition.setTransform(view: expandIconView, transform: CATransform3DMakeRotation(CGFloat.pi * 0.5 - angle, 0.0, 0.0, 1.0))
            }
            
            if let image = self.iconView.image {
                transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: floor((leftInset - image.size.width) * 0.5), y: floor((height - image.size.height) * 0.5)), size: image.size))
            }
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
            }
            if let titleValueView = self.titleValue.view {
                if titleValueView.superview == nil {
                    titleValueView.isUserInteractionEnabled = false
                    self.addSubview(titleValueView)
                }
                
                if titleValueView.bounds.size != titleValueFrame.size {
                    titleValueView.frame = titleValueFrame
                } else {
                    transition.setFrame(view: titleValueView, frame: titleValueFrame)
                }
            }
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    self.addSubview(labelView)
                }
                transition.setFrame(view: labelView, frame: labelFrame)
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemBlocksSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            
            transition.setAlpha(layer: self.separatorLayer, alpha: (component.isExpanded || component.hasNext) ? 1.0 : 0.0)
            
            self.highlightBackgroundFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height + ((component.isExpanded || component.hasNext) ? UIScreenPixel : 0.0)))
            
            var validKeys = Set<AnyHashable>()
            if component.isExpanded, component.category.isSeparable {
                struct Zezopevo {
                    var id: AnyHashable
                    var isIncoming: Bool
                    var value: Int64
                }
                let items: [Zezopevo] = [
                    Zezopevo(id: "in", isIncoming: true, value: component.category.incoming),
                    Zezopevo(id: "out", isIncoming: false, value: component.category.outgoing)
                ]
                
                for i in 0 ..< items.count {
                    let item = items[i]
                    validKeys.insert(item.id)
                    
                    var itemTransition = transition
                    let itemView: Giludokuf<Empty>
                    if let current = self.itemViews[item.id] {
                        itemView = current
                    } else {
                        itemTransition = .immediate
                        itemView = Giludokuf()
                        self.itemViews[item.id] = itemView
                    }
                    
                    itemView.parentState = state
                    let itemSize = itemView.update(
                        transition: itemTransition,
                        component: Komitema(Debasena(
                            theme: component.theme,
                            strings: component.strings,
                            isIncoming: item.isIncoming,
                            value: item.value,
                            hasNext: i != items.count - 1
                        )),
                        environment: {},
                        containerSize: CGSize(width: availableSize.width, height: 1000.0)
                    )
                    let itemFrame = CGRect(origin: CGPoint(x: 0.0, y: height), size: itemSize)
                    if let itemComponentView = itemView.view {
                        if itemComponentView.superview == nil {
                            self.subcategoryClippingContainer.addSubview(itemComponentView)
                            if !transition.animation.isImmediate {
                                itemComponentView.alpha = 0.0
                                transition.setAlpha(view: itemComponentView, alpha: 1.0)
                            }
                        }
                        itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
                    }
                    
                    height += itemSize.height
                }
            }
            var removeKeys: [AnyHashable] = []
            for (key, itemView) in self.itemViews {
                if !validKeys.contains(key) {
                    if let itemComponentView = itemView.view {
                        transition.setAlpha(view: itemComponentView, alpha: 0.0, completion: { [weak itemComponentView] _ in
                            itemComponentView?.removeFromSuperview()
                        })
                    }
                    removeKeys.append(key)
                }
            }
            for key in removeKeys {
                self.itemViews.removeValue(forKey: key)
            }
            
            transition.setFrame(view: self.subcategoryClippingContainer, frame: CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height)))
            
            self.isEnabled = component.action != nil
            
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
