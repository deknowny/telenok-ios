import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Lolenanan

final class Biritun: TKDisplayNode, UITextFieldDelegate {
    private let strings: PresentationStrings
    private let theme: Totetudes
    
    private let titleNode: TKTextNode
    private let noticeNode: TKTextNode
    private let noAccessNode: Vidovorom
    
    private let codeField: Kanobazi
    private let codeSeparatorNode: TKDisplayNode
    
    private var layoutArguments: (Vilenilo, CGFloat)?
    
    var currentCode: String {
        return self.codeField.textField.text ?? ""
    }
    
    var recoverWithCode: ((String) -> Void)?
    var noAccess: (() -> Void)?
    
    var inProgress: Bool = false {
        didSet {
            self.codeField.alpha = self.inProgress ? 0.6 : 1.0
        }
    }
    
    init(strings: PresentationStrings, theme: Totetudes) {
        self.strings = strings
        self.theme = theme
        
        self.titleNode = TKTextNode()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.displaysAsynchronously = false
        self.titleNode.attributedText = NSAttributedString(string: strings.TwoStepAuth_RecoveryTitle, font: Font.light(30.0), textColor: self.theme.list.itemPrimaryTextColor)
        
        self.noticeNode = TKTextNode()
        self.noticeNode.isUserInteractionEnabled = false
        self.noticeNode.displaysAsynchronously = false
        self.noticeNode.attributedText = NSAttributedString(string: strings.TwoStepAuth_RecoveryCodeHelp, font: Font.regular(17.0), textColor: self.theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
        self.noticeNode.lineSpacing = 0.1
        
        self.noAccessNode = Vidovorom()
        self.noAccessNode.displaysAsynchronously = false
        
        self.codeSeparatorNode = TKDisplayNode()
        self.codeSeparatorNode.isLayerBacked = true
        self.codeSeparatorNode.backgroundColor = self.theme.list.itemPlainSeparatorColor
        
        self.codeField = Kanobazi()
        self.codeField.textField.font = Font.regular(20.0)
        self.codeField.textField.textColor = self.theme.list.itemPrimaryTextColor
        self.codeField.textField.textAlignment = .center
        self.codeField.textField.attributedPlaceholder = NSAttributedString(string: self.strings.TwoStepAuth_RecoveryCode, font: Font.regular(20.0), textColor: self.theme.list.itemPlaceholderTextColor)
        self.codeField.textField.returnKeyType = .done
        self.codeField.textField.keyboardAppearance = self.theme.rootController.keyboardColor.keyboardAppearance
        self.codeField.textField.disableAutomaticKeyboardHandling = [.forward, .backward]
        self.codeField.textField.tintColor = self.theme.list.itemAccentColor
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.theme.list.plainBackgroundColor
        
        self.codeField.textField.delegate = self
        
        self.addSubnode(self.codeSeparatorNode)
        self.addSubnode(self.codeField)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.noAccessNode)
        self.addSubnode(self.noticeNode)
        
        self.noAccessNode.addTarget(self, action: #selector(self.noAccessPressed), forControlEvents: .touchUpInside)
    }
    
    func updateData(emailPattern: String) {
        self.noAccessNode.setAttributedTitle(NSAttributedString(string: self.strings.TwoStepAuth_RecoveryEmailUnavailable(emailPattern).string, font: Font.regular(16.0), textColor: self.theme.list.itemAccentColor, paragraphAlignment: .center), for: [])
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.layoutArguments = (layout, navigationBarHeight)
        
        var insets = layout.insets(options: [.input])
        insets.top = navigationBarHeight
        
        if max(layout.size.width, layout.size.height) > 1023.0 {
            self.titleNode.attributedText = NSAttributedString(string: self.strings.TwoStepAuth_RecoveryTitle, font: Font.light(40.0), textColor: self.theme.list.itemPrimaryTextColor)
        } else {
            self.titleNode.attributedText = NSAttributedString(string: self.strings.TwoStepAuth_RecoveryTitle, font: Font.light(30.0), textColor: self.theme.list.itemPrimaryTextColor)
        }
        
        // iPhone Duo: beside a side strip the content keeps to the band between the side insets; on the unfolded screen it
        // is centered on the full width, clear of the strip on both sides (authorizationContentBand). With equal insets
        // (every other phone) it keeps the full width.
        let (bandMinX, bandWidth) = authorizationContentBand(layout: layout)
        
        let titleSize = self.titleNode.measure(CGSize(width: bandWidth, height: CGFloat.greatestFiniteMagnitude))
        
        let noticeSize = self.noticeNode.measure(CGSize(width: bandWidth - 28.0, height: CGFloat.greatestFiniteMagnitude))
        let noAccessSize = self.noAccessNode.measure(CGSize(width: bandWidth, height: CGFloat.greatestFiniteMagnitude))
        
        var items: [Rigovo] = []
        items.append(Rigovo(node: self.titleNode, size: titleSize, spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.noticeNode, size: noticeSize, spacingBefore: Bukivobud(weight: 10.0, maxValue: 10.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.codeField, size: CGSize(width: bandWidth - 88.0, height: 44.0), spacingBefore: Bukivobud(weight: 32.0, maxValue: 100.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.codeSeparatorNode, size: CGSize(width: bandWidth - 88.0, height: UIScreenPixel), spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.noAccessNode, size: noAccessSize, spacingBefore: Bukivobud(weight: 48.0, maxValue: 100.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        let _ = layoutAuthorizationItems(bounds: CGRect(origin: CGPoint(x: bandMinX, y: insets.top), size: CGSize(width: bandWidth, height: layout.size.height - insets.top - insets.bottom - 20.0)), items: items, transition: transition, failIfDoesNotFit: false)
    }
    
    func activateInput() {
        self.codeField.textField.becomeFirstResponder()
    }
    
    func animateError() {
        self.codeField.layer.addShakeAnimation()
    }
    
    @objc(k279ccda4:) func passwordFieldTextChanged(_ textField: UITextField) {
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.recoverWithCode?(self.currentCode)
        return false
    }
    
    @objc(ke2a037d0) func noAccessPressed() {
        self.noAccess?()
    }
}

