import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkLook
import TlkAccountHub
import Fimevuvi
import Derukup
import Gasulopuk
import Ruronas
import Nivudolus
import Tepogaku

final class Kegori: Component {
    public typealias EnvironmentType = Nebiriviz
    
    let theme: Totetudes
    let strings: PresentationStrings
    let metrics: Rutavafub
    let url: String
    let isSecure: Bool
    let isExpanded: Bool
    let readingProgress: CGFloat
    let loadingProgress: Double?
    let performAction: Nonofirer<Tuzigodi.Action>
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        metrics: Rutavafub,
        url: String,
        isSecure: Bool,
        isExpanded: Bool,
        readingProgress: CGFloat,
        loadingProgress: Double?,
        performAction: Nonofirer<Tuzigodi.Action>
    ) {
        self.theme = theme
        self.strings = strings
        self.metrics = metrics
        self.url = url
        self.isSecure = isSecure
        self.isExpanded = isExpanded
        self.readingProgress = readingProgress
        self.loadingProgress = loadingProgress
        self.performAction = performAction
    }
    
    static func ==(lhs: Kegori, rhs: Kegori) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.metrics != rhs.metrics {
            return false
        }
        if lhs.url != rhs.url {
            return false
        }
        if lhs.isSecure != rhs.isSecure {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        if lhs.readingProgress != rhs.readingProgress {
            return false
        }
        if lhs.loadingProgress != rhs.loadingProgress {
            return false
        }
        return true
    }

    final class Zezivadut: UIView, UITextFieldDelegate {
        @objc(Ropifu) private final class TextField: UITextField {
            override func textRect(forBounds bounds: CGRect) -> CGRect {
                return bounds.integral
            }
            
            override var canBecomeFirstResponder: Bool {
                var canBecomeFirstResponder = super.canBecomeFirstResponder
                if !canBecomeFirstResponder && self.alpha.isZero {
                    canBecomeFirstResponder = true
                }
                return canBecomeFirstResponder
            }
        }
        
        private struct Salasakes: Equatable {
            var theme: Totetudes
            var strings: PresentationStrings
            var size: CGSize
            var isActive: Bool
            var title: String
            var isSecure: Bool
            var collapseFraction: CGFloat
            var isTablet: Bool
            var readingProgress: CGFloat
            var loadingProgress: Double?
            
            static func ==(lhs: Salasakes, rhs: Salasakes) -> Bool {
                if lhs.theme !== rhs.theme {
                    return false
                }
                if lhs.strings !== rhs.strings {
                    return false
                }
                if lhs.size != rhs.size {
                    return false
                }
                if lhs.isActive != rhs.isActive {
                    return false
                }
                if lhs.title != rhs.title {
                    return false
                }
                if lhs.isSecure != rhs.isSecure {
                    return false
                }
                if lhs.collapseFraction != rhs.collapseFraction {
                    return false
                }
                if lhs.isTablet != rhs.isTablet {
                    return false
                }
                if lhs.readingProgress != rhs.readingProgress {
                    return false
                }
                if lhs.loadingProgress != rhs.loadingProgress {
                    return false
                }
                return true
            }
        }
        
        private let activated: (Bool) -> Void = { _ in }
        private let deactivated: (Bool) -> Void = { _ in }
            
        private let backgroundView: Nemelosu
        
        private let clearIconView: UIImageView
        private let clearIconButton: Gumival
        
        private let cancelButton = Giludokuf<Empty>()
        
        private var placeholderContent = Giludokuf<Empty>()
        private var titleContent = Giludokuf<Empty>()
        
        private let clippingView = UIView()
        private var loadingProgress = Giludokuf<Empty>()
        private var readingProgressView = UIView()
        
        private var textFrame: CGRect?
        private var textField: TextField?
                
        private var tapRecognizer: UITapGestureRecognizer?
        
        private var params: Salasakes?
        private var component: Kegori?
        
        public var wantsDisplayBelowKeyboard: Bool {
            return self.textField != nil
        }
        
        init() {
            self.backgroundView = Nemelosu()
            
            self.clearIconView = UIImageView()
            self.clearIconButton = Lirufuma()
            self.clearIconView.isHidden = false
            self.clearIconButton.isHidden = false
                                    
            super.init(frame: CGRect())
            
            self.clippingView.clipsToBounds = true
            
            self.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.clippingView)
            self.clippingView.addSubview(self.readingProgressView)
            
            self.backgroundView.contentView.addSubview(self.clearIconView)
            self.backgroundView.contentView.addSubview(self.clearIconButton)
            
            self.clipsToBounds = true
            
            let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:)))
            self.tapRecognizer = tapRecognizer
            self.addGestureRecognizer(tapRecognizer)
                        
            self.clearIconButton.highligthedChanged = { [weak self] highlighted in
                if let strongSelf = self {
                    if highlighted {
                        strongSelf.clearIconView.layer.removeAnimation(forKey: "opacity")
                        strongSelf.clearIconView.alpha = 0.4
                    } else {
                        strongSelf.clearIconView.alpha = 1.0
                        strongSelf.clearIconView.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    }
                }
            }
            self.clearIconButton.addTarget(self, action: #selector(self.clearPressed), for: .touchUpInside)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private final class Bipono: UIAccessibilityElement {
            var activate: (() -> Void)?
            
            override func accessibilityActivate() -> Bool {
                self.activate?()
                return true
            }
        }
        private var titleAccessibilityElement: Bipono?
        
        /// VoiceOver, collapsed: the page's host as one button (the tap opens the address field). Damuzu: the address
        /// field, Clear while it has text, Cancel. The glass keeps the hidden field, glyph and button of the other state
        /// as subviews, so the list is explicit.
        override var accessibilityElements: [Any]? {
            get {
                guard let component = self.component, let params = self.params else {
                    return nil
                }
                if component.isExpanded {
                    var elements: [Any] = []
                    if let textField = self.textField {
                        textField.accessibilityLabel = params.strings.WebBrowser_AddressPlaceholder
                        elements.append(textField)
                    }
                    if !self.clearIconButton.isHidden {
                        elements.append(self.clearIconButton)
                    }
                    if let cancelButtonView = self.cancelButton.view, cancelButtonView.alpha > 0.01 {
                        elements.append(cancelButtonView)
                    }
                    return elements
                } else {
                    let element: Bipono
                    if let current = self.titleAccessibilityElement {
                        element = current
                    } else {
                        element = Bipono(accessibilityContainer: self)
                        element.accessibilityTraits = .button
                        element.activate = { [weak self] in
                            guard let self, let component = self.component, !component.isExpanded else {
                                return
                            }
                            component.performAction.invoke(.openAddressBar)
                        }
                        self.titleAccessibilityElement = element
                    }
                    element.accessibilityLabel = params.title
                    element.accessibilityFrameInContainerSpace = self.backgroundView.frame
                    return [element]
                }
            } set(value) {
                super.accessibilityElements = value
            }
        }
        
        @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state, let component = self.component, !component.isExpanded {
                component.performAction.invoke(.openAddressBar)
            }
        }

        private func activateTextInput() {
            self.activated(true)
            if let textField = self.textField {
                textField.becomeFirstResponder()
                Tafomefe.mainQueue().after(0.3, {
                    textField.selectAll(nil)
                })
            }
        }
        
        private func deactivateTextInput() {
            self.textField?.endEditing(true)
        }
        
        @objc private func cancelPressed() {
            self.deactivated(self.textField?.isFirstResponder ?? false)
            
            self.component?.performAction.invoke(.closeAddressBar)
        }
        
        @objc(k57707bc7) private func clearPressed() {
            guard let textField = self.textField else {
                return
            }
            textField.text = ""
            self.textFieldChanged(textField)
        }
                
        public func textFieldDidBeginEditing(_ textField: UITextField) {
        }
        
        public func textFieldDidEndEditing(_ textField: UITextField) {
        }
                
        public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            if let component = self.component {
                let finalUrl = explicitUrl(textField.text ?? "")
                component.performAction.invoke(.navigateTo(finalUrl, true))
            }
            textField.endEditing(true)
            return false
        }
        
        @objc(k85bfb49e:) private func textFieldChanged(_ textField: UITextField) {
            let text = textField.text ?? ""
            
            self.clearIconView.isHidden = text.isEmpty
            self.clearIconButton.isHidden = text.isEmpty
            self.placeholderContent.view?.isHidden = !text.isEmpty
            
            if let params = self.params {
                self.update(theme: params.theme, strings: params.strings, size: params.size, isActive: params.isActive, title: params.title, isSecure: params.isSecure, collapseFraction: params.collapseFraction, isTablet: params.isTablet, readingProgress: params.readingProgress, loadingProgress: params.loadingProgress, transition: .immediate)
            }
        }
        
        func update(
            component: Kegori,
            availableSize: CGSize,
            environment: Environment<Nebiriviz>,
            transition: Pefopo
        ) -> CGSize {
            let collapseFraction = environment[Nebiriviz.self].fraction
            
            let wasExpanded = self.component?.isExpanded ?? false
            self.component = component
            
            if !wasExpanded && component.isExpanded {
                self.activateTextInput()
            }
            if wasExpanded && !component.isExpanded {
                self.deactivateTextInput()
            }
            let isActive = self.textField?.isFirstResponder ?? false
            
            let title = getDisplayUrl(component.url, hostOnly: true)
            self.update(
                theme: component.theme,
                strings: component.strings,
                size: availableSize,
                isActive: isActive,
                title: title.lowercased(),
                isSecure: component.isSecure,
                collapseFraction: collapseFraction,
                isTablet: component.metrics.isTablet,
                readingProgress: component.readingProgress,
                loadingProgress: component.loadingProgress,
                transition: transition
            )
            
            return availableSize
        }
        
        public func update(
            theme: Totetudes,
            strings: PresentationStrings,
            size: CGSize,
            isActive: Bool,
            title: String,
            isSecure: Bool,
            collapseFraction: CGFloat,
            isTablet: Bool,
            readingProgress: CGFloat,
            loadingProgress: Double?,
            transition: Pefopo
        ) {
            let params = Salasakes(
                theme: theme,
                strings: strings,
                size: size,
                isActive: isActive,
                title: title,
                isSecure: isSecure,
                collapseFraction: collapseFraction,
                isTablet: isTablet,
                readingProgress: readingProgress,
                loadingProgress: loadingProgress
            )
            
            if self.params == params {
                return
            }
            
            let isActiveWithText = self.component?.isExpanded ?? false
            
            if self.params?.theme !== theme {
                self.clearIconView.image = generateTintedImage(image: UIImage(bundleImageName: "Components/Search Bar/gu4k45uj"), color: .white)?.withRenderingMode(.alwaysTemplate)
                self.clearIconView.tintColor = theme.rootController.navigationSearchBar.inputClearButtonColor
            }
            
            self.params = params
            
            let sideInset: CGFloat = 10.0
            let inputHeight: CGFloat = 44.0
            let topInset: CGFloat = (size.height - inputHeight) / 2.0
            
            let titleSize = self.titleContent.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: title, font: Font.regular(17.0), textColor: theme.rootController.navigationSearchBar.inputTextColor)),
                        horizontalAlignment: .center,
                        truncationType: .start,
                        maximumNumberOfLines: 1
                    )
                ),
                environment: {},
                containerSize: CGSize(width: size.width - 36.0, height: size.height)
            )

            let expandedBackgroundWidth = size.width - 14.0 * 2.0
            let collapsedBackgroundWidth = titleSize.width + 32.0
            var backgroundSize = CGSize(width: expandedBackgroundWidth * (1.0 - collapseFraction) + collapsedBackgroundWidth * collapseFraction, height: 44.0)
                        
            let cancelButtonSpacing: CGFloat = 8.0
            let cancelSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(
                    GlassBarButtonComponent(
                        size: CGSize(width: 44.0, height: 44.0),
                        backgroundColor: nil,
                        isDark: theme.overallDarkAppearance,
                        state: .glass,
                        component: Retifuru(id: "close", component: Komitema(
                            BundleIconComponent(name: "Navigation/gu4kize6", tintColor: theme.chat.inputPanel.panelControlColor)
                        )),
                        action: { [weak self] _ in
                            self?.cancelPressed()
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
           
            if isActiveWithText && !isTablet {
                backgroundSize.width -= cancelSize.width + cancelButtonSpacing + 4.0
            }
            self.backgroundView.update(size: backgroundSize, cornerRadius: backgroundSize.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)

            
            var backgroundFrame = CGRect(origin: CGPoint(x: floor((size.width - backgroundSize.width) / 2.0), y: topInset), size: backgroundSize)
            if isActiveWithText && !isTablet {
                backgroundFrame.origin.x = 16.0
            }
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            
            transition.setFrame(view: self.clippingView, frame: CGRect(origin: .zero, size: backgroundFrame.size))
            transition.setCornerRadius(layer: self.clippingView.layer, cornerRadius: backgroundFrame.size.height * 0.5)
            
            let textX: CGFloat = sideInset
            let textFrame = CGRect(origin: CGPoint(x: textX, y: 0.0), size: CGSize(width: backgroundFrame.maxX - textX, height: backgroundFrame.height))
                                
            let placeholderSize = self.placeholderContent.update(
                transition: transition,
                component: Komitema(
                    Text(text: strings.WebBrowser_AddressPlaceholder, font: Font.regular(17.0), color: theme.rootController.navigationSearchBar.inputPlaceholderTextColor)
                ),
                environment: {},
                containerSize: size
            )
            if let placeholderContentView = self.placeholderContent.view {
                if placeholderContentView.superview == nil {
                    placeholderContentView.alpha = 0.0
                    placeholderContentView.isHidden = true
                    self.backgroundView.contentView.addSubview(placeholderContentView)
                }
                let placeholderContentFrame = CGRect(origin: CGPoint(x: textFrame.minX, y: backgroundFrame.size.height / 2.0 - placeholderSize.height / 2.0), size: placeholderSize)
                transition.setFrame(view: placeholderContentView, frame: placeholderContentFrame)
                transition.setAlpha(view: placeholderContentView, alpha: isActiveWithText ? 1.0 : 0.0)
            }
            
            let titleContentFrame = CGRect(origin: CGPoint(x: isActiveWithText ? textFrame.minX : backgroundFrame.width / 2.0 - titleSize.width / 2.0, y: backgroundFrame.height / 2.0 - titleSize.height / 2.0), size: titleSize)
            if let titleContentView = self.titleContent.view {
                if titleContentView.superview == nil {
                    self.backgroundView.contentView.addSubview(titleContentView)
                }
                transition.setPosition(view: titleContentView, position: titleContentFrame.center)
                titleContentView.bounds = CGRect(origin: .zero, size: titleContentFrame.size)
                transition.setAlpha(view: titleContentView, alpha: isActiveWithText ? 0.0 : 1.0)
            }
                        
            if let image = self.clearIconView.image {
                let iconFrame = CGRect(origin: CGPoint(x: backgroundFrame.width - image.size.width - 4.0, y: floor((backgroundFrame.height - image.size.height) / 2.0)), size: image.size)
                transition.setFrame(view: self.clearIconView, frame: iconFrame)
                transition.setFrame(view: self.clearIconButton, frame: iconFrame.insetBy(dx: -8.0, dy: -10.0))
                transition.setAlpha(view: self.clearIconView, alpha: isActiveWithText ? 1.0 : 0.0)
                self.clearIconButton.isUserInteractionEnabled = isActiveWithText
                // VoiceOver: the glyph is decoration; the button is "Clear" only while editing, when it is shown and
                // takes touches (hidden otherwise, as for a sighted user).
                self.clearIconView.isAccessibilityElement = false
                self.clearIconView.accessibilityElementsHidden = true
                self.clearIconButton.accessibilityLabel = strings.WebSearch_RecentSectionClear
                self.clearIconButton.accessibilityElementsHidden = !isActiveWithText
                self.clearIconButton.isAccessibilityElement = isActiveWithText
            }
            
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: CGRect(origin: CGPoint(x: backgroundFrame.maxX + cancelButtonSpacing, y: floor((size.height - cancelSize.height) / 2.0)), size: cancelSize))
                transition.setAlpha(view: cancelButtonView, alpha: isActiveWithText && !isTablet ? 1.0 : 0.0)
            }
                        
            let textFieldFrame = CGRect(origin: CGPoint(x: sideInset, y: 0.0), size: CGSize(width: backgroundFrame.width - sideInset, height: backgroundFrame.height))
            
            let textField: TextField
            if let current = self.textField {
                textField = current
            } else {
                textField = TextField(frame: textFieldFrame)
                textField.autocapitalizationType = .none
                textField.autocorrectionType = .no
                textField.keyboardType = .URL
                textField.returnKeyType = .go
                self.backgroundView.contentView.insertSubview(textField, belowSubview: self.clearIconView)
                self.textField = textField
                
                textField.delegate = self
                textField.addTarget(self, action: #selector(self.textFieldChanged(_:)), for: .editingChanged)
            }
            
            let address = getDisplayUrl(self.component?.url ?? "", trim: false)
            if textField.text != address {
                textField.text = address
                self.clearIconView.isHidden = address.isEmpty
                self.clearIconButton.isHidden = address.isEmpty
                self.placeholderContent.view?.isHidden = !address.isEmpty
            }
            
            textField.textColor = theme.rootController.navigationSearchBar.inputTextColor
            transition.setFrame(view: textField, frame: CGRect(origin: CGPoint(x: sideInset, y: -UIScreenPixel), size: CGSize(width: backgroundFrame.width - sideInset - 32.0, height: backgroundFrame.height)))
            transition.setAlpha(view: textField, alpha: isActiveWithText ? 1.0 : 0.0)
            textField.isUserInteractionEnabled = isActiveWithText
            
            
            let loadingProgressInset: CGFloat = 12.0
            let loadingProgressSize = CGSize(width: backgroundSize.width - loadingProgressInset * 2.0, height: 2.0)
            let _ = self.loadingProgress.update(
                transition: transition,
                component: Komitema(Zelupuze(
                    color: theme.rootController.navigationBar.accentTextColor,
                    height: loadingProgressSize.height,
                    value: params.loadingProgress ?? 0.0
                )),
                environment: {},
                containerSize: loadingProgressSize
            )
            if let loadingProgressView = self.loadingProgress.view {
                if loadingProgressView.superview == nil {
                    self.clippingView.addSubview(loadingProgressView)
                }
                transition.setFrame(view: loadingProgressView, frame: CGRect(origin: CGPoint(x: loadingProgressInset, y: backgroundSize.height - loadingProgressSize.height), size: loadingProgressSize))
                transition.setAlpha(view: loadingProgressView, alpha: isActiveWithText ? 0.0 : 1.0)
            }
            
            self.readingProgressView.backgroundColor =  theme.rootController.navigationBar.primaryTextColor.withMultipliedAlpha(0.07)
            self.readingProgressView.frame = CGRect(origin: .zero, size: CGSize(width: backgroundSize.width * params.readingProgress, height: backgroundSize.height))
            transition.setAlpha(view: self.readingProgressView, alpha: isActiveWithText ? 0.0 : 1.0)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Nebiriviz>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, environment: environment, transition: transition)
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
