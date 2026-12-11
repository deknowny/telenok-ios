import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle
import Fimevuvi
import Ruronas
import Nivudolus

public final class NavigationSearchComponent: Component {
    public struct Colors: Equatable {
        public var background: UIColor
        public var inactiveForeground: UIColor
        public var foreground: UIColor
        public var button: UIColor

        public init(
            background: UIColor,
            inactiveForeground: UIColor,
            foreground: UIColor,
            button: UIColor
        ) {
            self.background = background
            self.inactiveForeground = inactiveForeground
            self.foreground = foreground
            self.button = button
        }
    }

    public enum Style: Equatable {
        case legacy
        case glass(isDark: Bool)
    }
    
    public let colors: Colors
    public let style: Style
    public let cancel: String
    public let placeholder: String
    public let isSearchActive: Bool
    public let collapseFraction: CGFloat
    public let activateSearch: () -> Void
    public let deactivateSearch: () -> Void
    public let updateQuery: (String) -> Void
    
    public init(
        colors: Colors,
        style: Style = .legacy,
        cancel: String,
        placeholder: String,
        isSearchActive: Bool,
        collapseFraction: CGFloat,
        activateSearch: @escaping () -> Void,
        deactivateSearch: @escaping () -> Void,
        updateQuery: @escaping (String) -> Void
    ) {
        self.colors = colors
        self.style = style
        self.cancel = cancel
        self.placeholder = placeholder
        self.isSearchActive = isSearchActive
        self.collapseFraction = collapseFraction
        self.activateSearch = activateSearch
        self.deactivateSearch = deactivateSearch
        self.updateQuery = updateQuery
    }
    
    public static func ==(lhs: NavigationSearchComponent, rhs: NavigationSearchComponent) -> Bool {
        if lhs.colors != rhs.colors {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.cancel != rhs.cancel {
            return false
        }
        if lhs.placeholder != rhs.placeholder {
            return false
        }
        if lhs.isSearchActive != rhs.isSearchActive {
            return false
        }
        if lhs.collapseFraction != rhs.collapseFraction {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView, UITextFieldDelegate {
        private var component: NavigationSearchComponent?
        private weak var state: Ritovar?
        
        private let backgroundView: UIView
        private var glassBackgroundView: Nemelosu?
        private let searchIconView: UIImageView
        private let placeholderText = Giludokuf<Empty>()
        
        private let clearButton: Lirufuma
        private let clearIconView: UIImageView
        
        private var button: Giludokuf<Empty>?
        
        private var textField: UITextField?
        
        override init(frame: CGRect) {
            self.backgroundView = UIView()
            
            self.searchIconView = UIImageView(image: UIImage(bundleImageName: "Components/Search Bar/hi534z46")?.withRenderingMode(.alwaysTemplate))
            
            self.clearButton = Lirufuma()
            self.clearIconView = UIImageView(image: UIImage(bundleImageName: "Components/Search Bar/gu4k45uj")?.withRenderingMode(.alwaysTemplate))
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            self.addSubview(self.searchIconView)
            
            self.addSubview(self.clearButton)
            self.clearButton.addSubview(self.clearIconView)
            self.clearButton.isHidden = true
            
            self.backgroundView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.backgroundTapGesture(_:))))
            
            self.clearButton.addTarget(self, action: #selector(self.clearPressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        @objc(kf1b17ef9:) private func backgroundTapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state {
                if self.textField == nil {
                    let textField = UITextField()
                    self.textField = textField
                    textField.delegate = self
                    textField.addTarget(self, action: #selector(self.textChanged), for: .editingChanged)
                    self.addSubview(textField)
                    textField.keyboardAppearance = .dark
                    textField.returnKeyType = .done
                }
                
                self.textField?.becomeFirstResponder()
            }
        }
        
        public func textFieldDidBeginEditing(_ textField: UITextField) {
            guard let component = self.component else {
                return
            }
            if !component.isSearchActive {
                component.activateSearch()
            }
        }
        
        public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return false
        }
        
        @objc private func textChanged() {
            self.updateText(updateComponent: true)
        }
        
        @objc(k57707bc7) private func clearPressed() {
            self.textField?.text = ""
            self.updateText(updateComponent: true)
        }
        
        @objc private func updateText(updateComponent: Bool) {
            let isEmpty = self.textField?.text?.isEmpty ?? true
            self.placeholderText.view?.isHidden = !isEmpty
            
            self.clearButton.isHidden = isEmpty
            
            if updateComponent, let component = self.component {
                component.updateQuery(self.textField?.text ?? "")
            }
        }
        
        func update(component: NavigationSearchComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            
            self.component = component
            self.state = state
            
            var isGlass = false
            var isDark = false
            if case let .glass(isDarkValue) = component.style {
                isGlass = true
                isDark = isDarkValue
            }
            
            let baseHeight: CGFloat = isGlass ? 56.0 : 52.0
            let size = CGSize(width: availableSize.width, height: baseHeight)
            
            let sideInset: CGFloat = 16.0
            let fieldHeight: CGFloat = isGlass ? 44.0 : 36.0
            let fieldSideInset: CGFloat = 8.0
            let searchIconSpacing: CGFloat = 4.0
            let buttonSpacing: CGFloat = 8.0
            
            let contentAlphaDistance: CGFloat = 0.35
            let contentAlpha: CGFloat = 1.0 - max(0.0, min(1.0, component.collapseFraction / contentAlphaDistance))
            
            let rightInset: CGFloat
            if component.isSearchActive {
                var buttonTransition = transition
                let button: Giludokuf<Empty>
                if let current = self.button {
                    button = current
                } else {
                    buttonTransition = buttonTransition.withAnimation(.none)
                    button = Giludokuf()
                    self.button = button
                }
                
                let buttonComponent: Komitema<Empty>
                if isGlass {
                    buttonComponent = Komitema(GlassBarButtonComponent(
                        size: CGSize(width: fieldHeight, height: fieldHeight),
                        backgroundColor: nil,
                        isDark: isDark,
                        state: .glass,
                        component: Retifuru(id: "close", component: Komitema(BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: component.colors.foreground
                        ))),
                        action: { [weak self] _ in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.deactivateSearch()
                        }
                    ))
                } else {
                    buttonComponent = Komitema(Button(
                        content: Komitema(Text(text: component.cancel, font: Font.regular(17.0), color: component.colors.button)),
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.deactivateSearch()
                        }
                    ).minSize(CGSize(width: 8.0, height: baseHeight)))
                }
                let buttonSize = button.update(
                    transition: buttonTransition,
                    component: buttonComponent,
                    environment: {},
                    containerSize: CGSize(width: 200.0, height: 100.0)
                )
                let buttonFrame = CGRect(origin: CGPoint(x: size.width - sideInset - buttonSize.width, y: floor((size.height - buttonSize.height) * 0.5)), size: buttonSize)
                if let buttonView = button.view {
                    var animateIn = false
                    if buttonView.superview == nil {
                        animateIn = true
                        self.addSubview(buttonView)
                    }
                    buttonTransition.setFrame(view: buttonView, frame: buttonFrame)
                    if animateIn {
                        transition.animatePosition(view: buttonView, from: CGPoint(x: size.width - buttonFrame.minX, y: 0.0), to: CGPoint(), additive: true)
                    }
                }
                
                rightInset = sideInset + buttonSize.width + buttonSpacing
            } else {
                if let button = self.button {
                    self.button = nil
                    
                    if let buttonView = button.view {
                        transition.setFrame(view: buttonView, frame: CGRect(origin: CGPoint(x: size.width, y: buttonView.frame.minY), size: buttonView.bounds.size))
                    }
                }
                
                rightInset = sideInset
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(x: sideInset, y: floor((size.height - fieldHeight) * 0.5)), size: CGSize(width: availableSize.width - sideInset - rightInset, height: fieldHeight * (1.0 - component.collapseFraction)))
            
            if isGlass {
                self.backgroundView.isHidden = true
                
                var glassBackgroundTransition = transition
                let glassBackgroundView: Nemelosu
                if let current = self.glassBackgroundView {
                    glassBackgroundView = current
                } else {
                    glassBackgroundTransition = glassBackgroundTransition.withAnimation(.none)
                    glassBackgroundView = Nemelosu()
                    self.glassBackgroundView = glassBackgroundView
                    self.insertSubview(glassBackgroundView, at: 0)
                    glassBackgroundView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.backgroundTapGesture(_:))))
                }
                let backgroundAlpha: CGFloat = 1.0 - max(0.0, min(1.0, (component.collapseFraction - 0.5) / 0.5))
                glassBackgroundTransition.setFrame(view: glassBackgroundView, frame: backgroundFrame)
                glassBackgroundTransition.setAlpha(view: glassBackgroundView, alpha: backgroundAlpha)
                glassBackgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, isDark: isDark, tintColor: .init(kind: .panel), isInteractive: true, transition: glassBackgroundTransition)
            } else {
                self.backgroundView.isHidden = false
                if let glassBackgroundView = self.glassBackgroundView {
                    self.glassBackgroundView = nil
                    glassBackgroundView.removeFromSuperview()
                }
                
                transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
                transition.setCornerRadius(layer: self.backgroundView.layer, cornerRadius: min(10.0, backgroundFrame.height * 0.5))
                if previousComponent?.colors.background != component.colors.background {
                    self.backgroundView.backgroundColor = component.colors.background
                }
            }
            if previousComponent?.colors.inactiveForeground != component.colors.inactiveForeground {
                self.searchIconView.tintColor = component.colors.inactiveForeground
                self.clearIconView.tintColor = component.colors.inactiveForeground
            }
            
            let placeholderSize = self.placeholderText.update(
                transition: .immediate,
                component: Komitema(Text(text: component.placeholder, font: Font.regular(17.0), color: component.colors.inactiveForeground)),
                environment: {},
                containerSize: CGSize(width: backgroundFrame.width - fieldSideInset * 2.0, height: backgroundFrame.height)
            )
            
            let searchIconSize = self.searchIconView.image?.size ?? CGSize(width: 20.0, height: 20.0)
            //let searchPlaceholderCombinedWidth = searchIconSize.width + searchIconSpacing + placeholderSize.width
            
            let placeholderTextFrame = CGRect(origin: CGPoint(x: component.isSearchActive ? (backgroundFrame.minX + fieldSideInset + searchIconSize.width + searchIconSpacing) : floor(backgroundFrame.midX - placeholderSize.width * 0.5), y: backgroundFrame.minY + (backgroundFrame.height - placeholderSize.height) * 0.5), size: placeholderSize)
            var placeholderDeltaX: CGFloat = 0.0
            if let placeholderTextView = self.placeholderText.view {
                if placeholderTextView.superview == nil {
                    placeholderTextView.layer.anchorPoint = CGPoint()
                    placeholderTextView.isUserInteractionEnabled = false
                    self.insertSubview(placeholderTextView, aboveSubview: self.searchIconView)
                } else {
                    placeholderDeltaX = placeholderTextFrame.minX - placeholderTextView.frame.minX
                }
                transition.setPosition(view: placeholderTextView, position: placeholderTextFrame.origin)
                transition.setBounds(view: placeholderTextView, bounds: CGRect(origin: CGPoint(), size: placeholderTextFrame.size))
                transition.setAlpha(view: placeholderTextView, alpha: contentAlpha)
            }
            
            let searchIconFrame = CGRect(origin: CGPoint(x: placeholderTextFrame.minX - searchIconSpacing - searchIconSize.width, y: backgroundFrame.minY + (backgroundFrame.height - searchIconSize.height) * 0.5), size: searchIconSize)
            transition.setFrame(view: self.searchIconView, frame: searchIconFrame)
            transition.setAlpha(view: self.searchIconView, alpha: contentAlpha)
            
            if let image = self.clearIconView.image {
                let clearSize = image.size
                let clearFrame = CGRect(origin: CGPoint(x: backgroundFrame.maxX - 6.0 - clearSize.width, y: backgroundFrame.minY + (backgroundFrame.height - clearSize.height) / 2.0), size: clearSize)
                
                let clearButtonFrame = CGRect(origin: CGPoint(x: clearFrame.minX - 4.0, y: backgroundFrame.minY), size: CGSize(width: clearFrame.width + 8.0, height: backgroundFrame.height))
                transition.setFrame(view: self.clearButton, frame: clearButtonFrame)
                transition.setFrame(view: self.clearIconView, frame: clearFrame.offsetBy(dx: -clearButtonFrame.minX, dy: -clearButtonFrame.minY))
            }
            
            if let textField = self.textField {
                var textFieldTransition = transition
                var animateIn = false
                if textField.bounds.isEmpty {
                    textFieldTransition = textFieldTransition.withAnimation(.none)
                    animateIn = true
                }
                
                if textField.textColor != component.colors.foreground {
                    textField.textColor = component.colors.foreground
                    textField.font = Font.regular(17.0)
                }
                
                let textLeftInset: CGFloat = fieldSideInset + searchIconSize.width + searchIconSpacing
                let textRightInset: CGFloat = 8.0 + 30.0
                textFieldTransition.setFrame(view: textField, frame: CGRect(origin: CGPoint(x: placeholderTextFrame.minX, y: backgroundFrame.minY - 1.0), size: CGSize(width: backgroundFrame.width - textLeftInset - textRightInset, height: backgroundFrame.height)))
                
                if animateIn {
                    transition.animatePosition(view: textField, from: CGPoint(x: -placeholderDeltaX, y: 0.0), to: CGPoint(), additive: true)
                }
            }
            
            if let textField = self.textField {
                if !component.isSearchActive {
                    if !(textField.text?.isEmpty ?? true) {
                        textField.text = ""
                        self.updateText(updateComponent: false)
                    }
                    
                    if textField.isFirstResponder {
                        DispatchQueue.main.async { [weak textField] in
                            textField?.resignFirstResponder()
                        }
                    }
                }
            }
            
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
