import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Lolenanan
import Punasan
import Pumegozo
import Ritane

final class Tisafaz: TKDisplayNode {
    private let titleNode: Gisesamo
    private let leftLineNode: TKDisplayNode
    private let rightLineNode: TKDisplayNode
    
    init(theme: Totetudes, strings: PresentationStrings) {
        self.titleNode = Gisesamo()
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.attributedText = NSAttributedString(string: strings.Login_Or, font: Font.regular(17.0), textColor: theme.list.itemSecondaryTextColor)

        self.leftLineNode = TKDisplayNode()
        self.leftLineNode.backgroundColor = theme.list.itemSecondaryTextColor
        
        self.rightLineNode = TKDisplayNode()
        self.rightLineNode.backgroundColor = theme.list.itemSecondaryTextColor
        
        super.init()
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.leftLineNode)
        self.addSubnode(self.rightLineNode)
    }
    
    func updateLayout(width: CGFloat) -> CGSize {
        let lineSize = CGSize(width: 33.0, height: UIScreenPixel)
        let spacing: CGFloat = 7.0
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: width - (lineSize.width + spacing) * 2.0, height: .greatestFiniteMagnitude))
       
        let height: CGFloat = 40.0
        let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((width - lineSize.width) / 2.0), y: floor((height - titleSize.height) / 2.0)), size: titleSize)
        self.titleNode.frame = titleFrame
        self.leftLineNode.frame = CGRect(origin: CGPoint(x: titleFrame.minX - spacing - lineSize.width, y: floorToScreenPixels(height / 2.0)), size: lineSize)
        self.rightLineNode.frame = CGRect(origin: CGPoint(x: titleFrame.maxX + spacing, y: floorToScreenPixels(height / 2.0)), size: lineSize)
        return CGSize(width: width, height: height)
    }
}

final class Pekeni: TKDisplayNode, UITextFieldDelegate {
    private let strings: PresentationStrings
    private let theme: Totetudes
    private let mode: Zudedin.Sizirilur
    
    private let animationNode: AnimatedStickerNode
    private let titleNode: TKTextNode
    private let noticeNode: TKTextNode
    
    private let dividerNode: Tisafaz
    private let proceedNode: SolidRoundedButtonNode
    
    private let codeField: Kanobazi
    private let codeSeparatorNode: TKDisplayNode
    
    private var layoutArguments: (Vilenilo, CGFloat)?
    
    var currentEmail: String {
        return self.codeField.textField.text ?? ""
    }
    
    var proceedWithEmail: ((String) -> Void)?
        
    var inProgress: Bool = false {
        didSet {
            self.codeField.alpha = self.inProgress ? 0.6 : 1.0
            
            if self.inProgress != oldValue {
                if self.inProgress {
                    self.proceedNode.transitionToProgress()
                } else {
                    self.proceedNode.transitionFromProgress()
                }
            }
        }
    }
    
    private let appearanceTimestamp = CACurrentMediaTime()
    
    init(strings: PresentationStrings, theme: Totetudes, mode: Zudedin.Sizirilur) {
        self.strings = strings
        self.theme = theme
        self.mode = mode
        
        self.animationNode = Gotabon()
        self.animationNode.setup(source: Lurisan(name: "IntroMail"), width: 256, height: 256, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
        
        self.titleNode = TKTextNode()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.displaysAsynchronously = false
        
        self.noticeNode = TKTextNode()
        self.noticeNode.isUserInteractionEnabled = false
        self.noticeNode.displaysAsynchronously = false
        self.noticeNode.lineSpacing = 0.1
        self.noticeNode.attributedText = NSAttributedString(string: self.strings.LoginEmail_Description, font: Font.regular(16.0), textColor: self.theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
        
        self.proceedNode = SolidRoundedButtonNode(title: self.strings.Login_Continue, theme: Putike(theme: self.theme), glass: false, height: 50.0, cornerRadius: 50.0 * 0.5)
        self.proceedNode.progressType = .embedded
        
        self.codeSeparatorNode = TKDisplayNode()
        self.codeSeparatorNode.isLayerBacked = true
        self.codeSeparatorNode.backgroundColor = self.theme.list.itemPlainSeparatorColor
        
        self.codeField = Kanobazi()
        self.codeField.textField.font = Font.regular(20.0)
        self.codeField.textField.textColor = self.theme.list.itemPrimaryTextColor
        self.codeField.textField.textAlignment = .natural
        self.codeField.textField.autocorrectionType = .no
        self.codeField.textField.autocapitalizationType = .none
        self.codeField.textField.keyboardType = .emailAddress
        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
            self.codeField.textField.textContentType = UITextContentType(rawValue: "")
        }
        self.codeField.textField.returnKeyType = .done
        self.codeField.textField.keyboardAppearance = self.theme.rootController.keyboardColor.keyboardAppearance
        self.codeField.textField.disableAutomaticKeyboardHandling = [.forward, .backward]
        self.codeField.textField.tintColor = self.theme.list.itemAccentColor
        self.codeField.textField.placeholder = self.strings.Login_AddEmailPlaceholder
                
        self.dividerNode = Tisafaz(theme: self.theme, strings: self.strings)
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.theme.list.plainBackgroundColor
        
        self.codeField.textField.delegate = self
        
        self.addSubnode(self.codeSeparatorNode)
        self.addSubnode(self.codeField)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.proceedNode)
        self.addSubnode(self.noticeNode)
        self.addSubnode(self.animationNode)
        self.addSubnode(self.dividerNode)
        
        self.codeField.textField.addTarget(self, action: #selector(self.textDidChange), for: .editingChanged)
        self.proceedNode.pressed = { [weak self] in
            self?.proceedPressed()
        }
    }
    
    @objc private func textDidChange() {
        self.updateButtonsVisibility(transition: .animated(duration: 0.2, curve: .easeInOut))
    }
    
    private func updateButtonsVisibility(transition: Baseven) {
        transition.updateAlpha(node: self.proceedNode, alpha: 1.0)
        transition.updateAlpha(node: self.dividerNode, alpha: 0.0)
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        let previousInputHeight = self.layoutArguments?.0.inputHeight ?? 0.0
        let newInputHeight = layout.inputHeight ?? 0.0
        
        self.layoutArguments = (layout, navigationBarHeight)
        
        var layout = layout
        if CACurrentMediaTime() - self.appearanceTimestamp < 2.0, newInputHeight < previousInputHeight {
            layout = layout.withUpdatedInputHeight(previousInputHeight)
        }
                
        var insets = layout.insets(options: [])
        insets.top = layout.statusBarHeight ?? 20.0
        if let inputHeight = layout.inputHeight {
            insets.bottom = max(inputHeight, insets.bottom)
        }
        
        let titleInset: CGFloat = layout.size.width > 320.0 ? 18.0 : 0.0
        
        self.titleNode.attributedText = NSAttributedString(string: self.mode == .setup ? self.strings.LoginEmail_Title : self.strings.Login_EnterNewEmailTitle, font: Font.bold(28.0), textColor: self.theme.list.itemPrimaryTextColor)

        
        // iPhone Duo: beside a side strip the content keeps to the band between the side insets; on the unfolded screen it
        // is centered on the full width, clear of the strip on both sides (authorizationContentBand). With equal insets
        // (every other phone) it keeps the full width.
        let (bandMinX, bandWidth) = authorizationContentBand(layout: layout)
        
        let inset: CGFloat = 24.0
        let maximumWidth: CGFloat = min(430.0, bandWidth)
        
        // iPhone Duo: the bottom button and the divider above it keep to the content's axis (authorizationBottomBand):
        // unfolded they span the side strip, clear only of a corner block at the bottom; folded they keep to the
        // content band.
        let (bottomBandMinX, bottomBandWidth) = authorizationBottomBand(layout: layout)
        let bottomMaximumWidth: CGFloat = min(430.0, bottomBandWidth)
        
        let animationSize = CGSize(width: 100.0, height: 100.0)
        let titleSize = self.titleNode.measure(CGSize(width: maximumWidth, height: CGFloat.greatestFiniteMagnitude))
        
        let noticeSize = self.noticeNode.measure(CGSize(width: maximumWidth - 80.0, height: CGFloat.greatestFiniteMagnitude))
        let proceedHeight = self.proceedNode.updateLayout(width: bottomMaximumWidth - 48.0, transition: transition)
        let proceedSize = CGSize(width: bottomMaximumWidth - 48.0, height: proceedHeight)
        
        var items: [Rigovo] = []
        
        items.append(Rigovo(node: self.titleNode, size: titleSize, spacingBefore: Bukivobud(weight: titleInset, maxValue: titleInset), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.noticeNode, size: noticeSize, spacingBefore: Bukivobud(weight: 18.0, maxValue: 18.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        items.append(Rigovo(node: self.codeField, size: CGSize(width: maximumWidth - 88.0, height: 44.0), spacingBefore: Bukivobud(weight: 18.0, maxValue: 30.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        items.append(Rigovo(node: self.codeSeparatorNode, size: CGSize(width: maximumWidth - 48.0, height: UIScreenPixel), spacingBefore: Bukivobud(weight: 0.0, maxValue: 0.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)))
        
        if layout.size.width > 320.0 {
            items.insert(Rigovo(node: self.animationNode, size: animationSize, spacingBefore: Bukivobud(weight: 10.0, maxValue: 10.0), spacingAfter: Bukivobud(weight: 0.0, maxValue: 0.0)), at: 0)
            self.animationNode.updateLayout(size: animationSize)
            self.proceedNode.isHidden = false
            if !authorizationLayoutItemsFit(height: layout.size.height - insets.top - insets.bottom - 120.0, items: items) {
                items.removeFirst()
                insets.top = navigationBarHeight
            }
        } else {
            insets.top = navigationBarHeight
            self.proceedNode.isHidden = true
        }
        if items.first?.node === self.animationNode {
            self.animationNode.isHidden = false
            self.animationNode.visibility = true
        } else {
            self.animationNode.isHidden = true
        }
        
        let buttonFrame = CGRect(origin: CGPoint(x: bottomBandMinX + floorToScreenPixels((bottomBandWidth - proceedSize.width) / 2.0), y: layout.size.height - insets.bottom - proceedSize.height - inset), size: proceedSize)
        transition.updateFrame(node: self.proceedNode, frame: buttonFrame)
        
        let dividerSize = self.dividerNode.updateLayout(width: bottomMaximumWidth)
        transition.updateFrame(node: self.dividerNode, frame: CGRect(origin: CGPoint(x: bottomBandMinX + floorToScreenPixels((bottomBandWidth - dividerSize.width) / 2.0), y: buttonFrame.minY - dividerSize.height), size: dividerSize))
        
        self.dividerNode.isHidden = true
        
        let _ = layoutAuthorizationItems(bounds: CGRect(origin: CGPoint(x: bandMinX, y: insets.top), size: CGSize(width: bandWidth, height: layout.size.height - insets.top - insets.bottom - 120.0)), items: items, transition: transition, failIfDoesNotFit: false)
    }
    
    func activateInput() {
        self.codeField.textField.becomeFirstResponder()
    }
    
    func animateError() {
        self.codeField.layer.addShakeAnimation()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.proceedWithEmail?(self.currentEmail)
        return false
    }
    
    @objc(kec51eda1) func proceedPressed() {
        self.proceedWithEmail?(self.currentEmail)
    }
}
