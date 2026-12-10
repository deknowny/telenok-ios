import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Repeliv
import Fapemib
import Ritane
import Lolenanan

private func roundCorners(diameter: CGFloat) -> UIImage {
    UIGraphicsBeginImageContextWithOptions(CGSize(width: diameter, height: diameter), false, 0.0)
    let context = UIGraphicsGetCurrentContext()!
    context.setBlendMode(.copy)
    context.setFillColor(UIColor.black.cgColor)
    context.fill(CGRect(origin: CGPoint(), size: CGSize(width: diameter, height: diameter)))
    context.setFillColor(UIColor.clear.cgColor)
    context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: diameter, height: diameter)))
    let image = UIGraphicsGetImageFromCurrentImageContext()!.stretchableImage(withLeftCapWidth: Int(diameter / 2.0), topCapHeight: Int(diameter / 2.0))
    UIGraphicsEndImageContext()
    return image
}

final class Manaludu: TKDisplayNode, UITextFieldDelegate {
    private let theme: Totetudes
    private let strings: PresentationStrings
    private let addPhoto: () -> Void
    
    private let titleNode: TKTextNode
    private let currentOptionNode: TKTextNode
    private let titleActivateAreaNode: Likifa
    private let currentOptionActivateAreaNode: Likifa
    private let termsNode: Gisesamo
    private let termsActivateAreaNode: Likifa
    
    private let firstNameField: Kanobazi
    private let lastNameField: Kanobazi
    private let firstSeparatorNode: TKDisplayNode
    private let lastSeparatorNode: TKDisplayNode
    private let currentPhotoNode: TKImageNode
    private let addPhotoButton: Vidovorom
    private let proceedNode: SolidRoundedButtonNode
    
    private var layoutArguments: (Vilenilo, CGFloat)?
    
    private let appearanceTimestamp = CACurrentMediaTime()
    
    var currentName: (String, String) {
        return (self.firstNameField.textField.text ?? "", self.lastNameField.textField.text ?? "")
    }
    
    var currentPhoto: UIImage? = nil {
        didSet {
            if let currentPhoto = self.currentPhoto {
                self.currentPhotoNode.image = generateImage(CGSize(width: 110.0, height: 110.0), contextGenerator: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.setBlendMode(.copy)
                    context.draw(currentPhoto.cgImage!, in: CGRect(origin: CGPoint(), size: size))
                    context.setBlendMode(.destinationOut)
                    context.draw(roundCorners(diameter: size.width).cgImage!, in: CGRect(origin: CGPoint(), size: size))
                })
            } else {
                self.currentPhotoNode.image = nil
            }
        }
    }
    
    var signUpWithName: ((String, String) -> Void)?
    var openTermsOfService: (() -> Void)?
    
    var inProgress: Bool = false {
        didSet {
            self.firstNameField.alpha = self.inProgress ? 0.6 : 1.0
            self.lastNameField.alpha = self.inProgress ? 0.6 : 1.0
            
            if self.inProgress != oldValue {
                if self.inProgress {
                    self.proceedNode.transitionToProgress()
                } else {
                    self.proceedNode.transitionFromProgress()
                }
            }
        }
    }
    
    init(theme: Totetudes, strings: PresentationStrings, addPhoto: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.addPhoto = addPhoto
        
        self.titleNode = TKTextNode()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.displaysAsynchronously = false
        self.titleNode.attributedText = NSAttributedString(string: self.strings.Login_InfoTitle, font: Font.semibold(28.0), textColor: theme.list.itemPrimaryTextColor)
        self.titleNode.accessibilityIdentifier = tlkLit("ttbbxllesksn6hqyw7kzr3r5aufr2")
        // VoiceOver: the title and the text through area nodes positioned in layout, as on the phone, code and
        // password screens.
        self.titleActivateAreaNode = Likifa()
        self.titleActivateAreaNode.accessibilityLabel = self.strings.Login_InfoTitle
        self.titleActivateAreaNode.accessibilityTraits = [.staticText, .header]

        self.currentOptionNode = TKTextNode()
        self.currentOptionNode.isUserInteractionEnabled = false
        self.currentOptionNode.displaysAsynchronously = false
        self.currentOptionNode.attributedText = NSAttributedString(string: self.strings.Login_InfoHelp, font: Font.regular(16.0), textColor: theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
        self.currentOptionActivateAreaNode = Likifa()
        self.currentOptionActivateAreaNode.accessibilityLabel = self.strings.Login_InfoHelp
        self.currentOptionActivateAreaNode.accessibilityTraits = .staticText
        
        self.termsNode = Gisesamo()
        self.termsNode.textAlignment = .center
        self.termsNode.maximumNumberOfLines = 0
        self.termsNode.displaysAsynchronously = false
        let body = Bogobu(font: Font.regular(13.0), textColor: theme.list.itemSecondaryTextColor)
        let link = Bogobu(font: Font.regular(13.0), textColor: theme.list.itemAccentColor, additionalAttributes: [Vupepe.URL: ""])
        self.termsNode.attributedText = parseMarkdownIntoAttributedString(strings.Login_TermsOfServiceLabel.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "]", with: "]()"), attributes: Gugigu(body: body, bold: body, link: link, linkAttribute: { _ in nil }), textAlignment: .center)
        
        // VoiceOver: one link element over the text; activating it opens the Terms of Service, as a tap on the link does.
        self.termsActivateAreaNode = Likifa()
        
        self.firstSeparatorNode = TKDisplayNode()
        self.firstSeparatorNode.isLayerBacked = true
        self.firstSeparatorNode.backgroundColor = self.theme.list.itemPlainSeparatorColor
        
        self.lastSeparatorNode = TKDisplayNode()
        self.lastSeparatorNode.isLayerBacked = true
        self.lastSeparatorNode.backgroundColor = self.theme.list.itemPlainSeparatorColor
        
        self.firstNameField = Kanobazi()
        self.firstNameField.textField.font = Font.regular(20.0)
        self.firstNameField.textField.textColor = self.theme.list.itemPrimaryTextColor
        self.firstNameField.textField.textAlignment = .natural
        self.firstNameField.textField.returnKeyType = .next
        self.firstNameField.textField.attributedPlaceholder = NSAttributedString(string: self.strings.UserInfo_FirstNamePlaceholder, font: self.firstNameField.textField.font, textColor: self.theme.list.itemPlaceholderTextColor)
        self.firstNameField.textField.autocapitalizationType = .words
        self.firstNameField.textField.autocorrectionType = .no
        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
            self.firstNameField.textField.textContentType = .givenName
        }
        self.firstNameField.textField.keyboardAppearance = theme.rootController.keyboardColor.keyboardAppearance
        self.firstNameField.textField.tintColor = theme.list.itemAccentColor
        self.firstNameField.textField.accessibilityIdentifier = tlkLit("3swzdgt3s6guzcqjkirwdf5qxk5yvdky46oba47bwk4a")
        self.firstNameField.textField.accessibilityLabel = self.strings.UserInfo_FirstNamePlaceholder

        self.lastNameField = Kanobazi()
        self.lastNameField.textField.font = Font.regular(20.0)
        self.lastNameField.textField.textColor = self.theme.list.itemPrimaryTextColor
        self.lastNameField.textField.textAlignment = .natural
        self.lastNameField.textField.returnKeyType = .done
        self.lastNameField.textField.attributedPlaceholder = NSAttributedString(string: strings.UserInfo_LastNamePlaceholder, font: self.lastNameField.textField.font, textColor: self.theme.list.itemPlaceholderTextColor)
        self.lastNameField.textField.autocapitalizationType = .words
        self.lastNameField.textField.autocorrectionType = .no
        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
            self.lastNameField.textField.textContentType = .familyName
        }
        self.lastNameField.textField.keyboardAppearance = theme.rootController.keyboardColor.keyboardAppearance
        self.lastNameField.textField.tintColor = theme.list.itemAccentColor
        self.lastNameField.textField.accessibilityIdentifier = tlkLit("z4exuwrjxlcu75i54oft6zezvug2la7jk72pravz2e")
        self.lastNameField.textField.accessibilityLabel = self.strings.UserInfo_LastNamePlaceholder

        self.currentPhotoNode = TKImageNode()
        self.currentPhotoNode.isUserInteractionEnabled = false
        self.currentPhotoNode.displaysAsynchronously = false
        self.currentPhotoNode.displayWithoutProcessing = true
        
        self.addPhotoButton = Vidovorom()
        self.addPhotoButton.setImage(generateTintedImage(image: UIImage(bundleImageName: "Avatar/wkajiy6gae7bjfiqid2fwhoqrei2twy"), color: self.theme.list.itemAccentColor), for: .normal)
        self.addPhotoButton.setBackgroundImage(generateFilledCircleImage(diameter: 110.0, color: self.theme.list.itemAccentColor.withAlphaComponent(0.1), strokeColor: nil, strokeWidth: nil, backgroundColor: nil), for: .normal)
                
        self.addPhotoButton.addSubnode(self.currentPhotoNode)
        self.addPhotoButton.allowsGroupOpacity = true
        // The camera icon (or the chosen photo) has no text: it reads as the action it starts.
        self.addPhotoButton.accessibilityLabel = self.strings.Settings_SetProfilePhoto
        self.addPhotoButton.accessibilityTraits = .button
        
        self.proceedNode = SolidRoundedButtonNode(title: self.strings.Login_Continue, theme: Putike(theme: self.theme), glass: false, height: 50.0, cornerRadius: 50.0 * 0.5)
        self.proceedNode.progressType = .embedded
        self.proceedNode.accessibilityIdentifier = tlkLit("3swzdgt3s6guzcqjkirwdevwu26jplkm565sg3xqwgza")
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.theme.list.plainBackgroundColor
        
        self.firstNameField.textField.delegate = self
        self.lastNameField.textField.delegate = self
        
        self.addSubnode(self.firstSeparatorNode)
        self.addSubnode(self.lastSeparatorNode)
        self.addSubnode(self.firstNameField)
        self.addSubnode(self.lastNameField)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.currentOptionNode)
        self.addSubnode(self.termsNode)
        self.termsNode.isHidden = true
        self.addSubnode(self.termsActivateAreaNode)
        self.addSubnode(self.titleActivateAreaNode)
        self.addSubnode(self.currentOptionActivateAreaNode)
        self.termsActivateAreaNode.isHidden = true
        self.termsActivateAreaNode.applyAccessibilityText(self.termsNode.attributedText ?? NSAttributedString(), linkAttribute: NSAttributedString.Key(rawValue: Vupepe.URL), open: { [weak self] _ in
            self?.openTermsOfService?()
        })
        self.addSubnode(self.addPhotoButton)
        self.addSubnode(self.proceedNode)
        
        self.addPhotoButton.addTarget(self, action: #selector(self.addPhotoPressed), forControlEvents: .touchUpInside)
        
        self.termsNode.linkHighlightColor = self.theme.list.itemAccentColor.withAlphaComponent(0.2)
        self.termsNode.highlightAttributeAction = { attributes in
            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                return NSAttributedString.Key(rawValue: Vupepe.URL)
            } else {
                return nil
            }
        }
        self.termsNode.tapAttributeAction = { [weak self] attributes, _ in
            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                self?.openTermsOfService?()
            }
        }
        
        self.proceedNode.pressed = { [weak self] in
            if let strongSelf = self {
                let name = strongSelf.currentName
                strongSelf.signUpWithName?(name.0, name.1)
            }
        }
    }
    
    func updateData(firstName: String, lastName: String, hasTermsOfService: Bool) {
        self.termsNode.isHidden = !hasTermsOfService
        self.termsActivateAreaNode.isHidden = !hasTermsOfService
        self.firstNameField.textField.attributedText = NSAttributedString(string: firstName, font: Font.regular(20.0), textColor: self.theme.list.itemPlaceholderTextColor)
        self.lastNameField.textField.attributedText = NSAttributedString(string: lastName, font: Font.regular(20.0), textColor: self.theme.list.itemPlaceholderTextColor)
        
        if let (layout, navigationHeight) = self.layoutArguments {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, transition: .immediate)
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        let previousInputHeight = self.layoutArguments?.0.inputHeight ?? 0.0
        let newInputHeight = layout.inputHeight ?? 0.0
        
        self.layoutArguments = (layout, navigationBarHeight)
        
        var layout = layout
        if CACurrentMediaTime() - self.appearanceTimestamp < 2.0, newInputHeight < previousInputHeight {
            layout = layout.withUpdatedInputHeight(previousInputHeight)
        }
        
        // iPhone Duo: beside a side strip the content keeps to the band between the side insets; on the unfolded screen it
        // is centered on the full width, clear of the strip on both sides (authorizationContentBand). With equal insets
        // (every other phone) it keeps the full width.
        let (bandMinX, bandWidth) = authorizationContentBand(layout: layout)
        
        let maximumWidth: CGFloat = min(430.0, bandWidth)
        
        // iPhone Duo: the bottom button keeps to the content's axis (authorizationBottomBand): unfolded it spans the
        // side strip, clear only of a corner block at the bottom; folded it keeps to the content band.
        let (bottomBandMinX, bottomBandWidth) = authorizationBottomBand(layout: layout)
        let bottomMaximumWidth: CGFloat = min(430.0, bottomBandWidth)
        
        var insets = layout.insets(options: [.statusBar])
        if let inputHeight = layout.inputHeight {
            insets.bottom = max(inputHeight, layout.standardInputHeight)
        }
        
        let additionalBottomInset: CGFloat = layout.size.width > 320.0 ? 90.0 : 10.0
                
        self.titleNode.attributedText = NSAttributedString(string: self.strings.Login_InfoTitle, font: Font.semibold(28.0), textColor: self.theme.list.itemPrimaryTextColor)
        let titleSize = self.titleNode.measure(CGSize(width: maximumWidth, height: CGFloat.greatestFiniteMagnitude))
        
        let fieldHeight: CGFloat = 54.0
        
        let sideInset: CGFloat = 24.0
        let innerInset: CGFloat = 16.0
        
        let noticeSize = self.currentOptionNode.measure(CGSize(width: maximumWidth - 28.0, height: CGFloat.greatestFiniteMagnitude))
        let termsSize = self.termsNode.updateLayout(CGSize(width: maximumWidth - 28.0, height: CGFloat.greatestFiniteMagnitude))
        
        let avatarSize: CGSize = CGSize(width: 110.0, height: 110.0)
        var items: [Rigovo] = []
        items.append(Rigovo(node: self.addPhotoButton, size: avatarSize, spacingBefore: Bukivobud(weight: 16.0, maxValue: 16.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        self.currentPhotoNode.frame = CGRect(origin: CGPoint(), size: avatarSize)
        
        items.append(Rigovo(node: self.titleNode, size: titleSize, spacingBefore: Bukivobud(weight: 18.0, maxValue: 18.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.currentOptionNode, size: noticeSize, spacingBefore: Bukivobud(weight: 20.0, maxValue: 20.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.firstNameField, size: CGSize(width: bandWidth - (sideInset + innerInset) * 2.0, height: fieldHeight), spacingBefore: Bukivobud(weight: 32.0, maxValue: 60.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.firstSeparatorNode, size: CGSize(width: bandWidth - sideInset * 2.0, height: UIScreenPixel), spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.lastNameField, size: CGSize(width: bandWidth - (sideInset + innerInset) * 2.0, height: fieldHeight), spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.lastSeparatorNode, size: CGSize(width: bandWidth - sideInset * 2.0, height: UIScreenPixel), spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.termsNode, size: termsSize, spacingBefore: Bukivobud(weight: 48.0, maxValue: 100.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        if layout.size.width > 320.0 {
            self.proceedNode.isHidden = false
            
            let inset: CGFloat = 24.0
            let proceedHeight = self.proceedNode.updateLayout(width: bottomMaximumWidth - 48.0, transition: transition)
            let proceedSize = CGSize(width: bottomMaximumWidth - 48.0, height: proceedHeight)
            transition.updateFrame(node: self.proceedNode, frame: CGRect(origin: CGPoint(x: bottomBandMinX + floorToScreenPixels((bottomBandWidth - proceedSize.width) / 2.0), y: layout.size.height - insets.bottom - proceedSize.height - inset), size: proceedSize))
        } else {
            insets.top = navigationBarHeight
            self.proceedNode.isHidden = true
        }
        
        let _ = layoutAuthorizationItems(bounds: CGRect(origin: CGPoint(x: bandMinX, y: insets.top), size: CGSize(width: bandWidth, height: layout.size.height - insets.top - insets.bottom - additionalBottomInset)), items: items, transition: transition, failIfDoesNotFit: false)
        self.termsActivateAreaNode.frame = self.termsNode.frame
        self.titleActivateAreaNode.frame = self.titleNode.frame
        self.currentOptionActivateAreaNode.frame = self.currentOptionNode.frame
    }
    
    func activateInput() {
        self.firstNameField.textField.becomeFirstResponder()
    }
    
    func animateError() {
        if self.firstNameField.textField.text == nil || self.firstNameField.textField.text!.isEmpty {
            self.firstNameField.layer.addShakeAnimation()
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === self.firstNameField.textField {
            self.lastNameField.textField.becomeFirstResponder()
        } else {
            let name = self.currentName
            self.signUpWithName?(name.0, name.1)
        }
        return false
    }
    
    @objc(kdabbabe8) private func addPhotoPressed() {
        self.addPhoto()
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
