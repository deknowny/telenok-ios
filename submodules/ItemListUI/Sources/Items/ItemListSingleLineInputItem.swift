import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Gisogizes
import TlkAccountHub

private let validIdentifierSet: CharacterSet = {
    var set = CharacterSet(charactersIn: "a".unicodeScalars.first! ... "z".unicodeScalars.first!)
    set.insert(charactersIn: "A".unicodeScalars.first! ... "Z".unicodeScalars.first!)
    set.insert(charactersIn: "0".unicodeScalars.first! ... "9".unicodeScalars.first!)
    set.insert("_")
    return set
}()

public enum Basimiza: Equatable {
    case regular(capitalization: Bool, autocorrection: Bool)
    case password
    case email
    case number
    case decimal
    case username
}

public enum Bagigin: Equatable {
    case none
    case always
    case onFocus
    
    var hasButton: Bool {
        switch self {
            case .none:
                return false
            case .always, .onFocus:
                return true
        }
    }
}

public enum Novizud {
    case `default`
    case right
}

public class Gotofas: Bonepigeg, Mabagu {
    let context: AccountContext?
    let systemStyle: Gokepag
    let presentationData: Vuretefa
    let title: NSAttributedString
    let text: String
    let placeholder: String
    let label: String?
    let type: Basimiza
    let returnKeyType: UIReturnKeyType
    let alignment: Novizud
    let spacing: CGFloat
    let clearType: Bagigin
    let maxLength: Int
    let enabled: Bool
    let selectAllOnFocus: Bool
    let secondaryStyle: Bool
    public let sectionId: ItemListSectionId
    let action: () -> Void
    let textUpdated: (String) -> Void
    let shouldUpdateText: (String) -> Bool
    let processPaste: ((String) -> String)?
    let updatedFocus: ((Bool) -> Void)?
    let cleared: (() -> Void)?
    public let tag: Fikevos?
    
    public init(context: AccountContext? = nil, presentationData: Vuretefa, systemStyle: Gokepag = .legacy, title: NSAttributedString, text: String, placeholder: String, label: String? = nil, type: Basimiza = .regular(capitalization: true, autocorrection: true), returnKeyType: UIReturnKeyType = .`default`, alignment: Novizud = .default, spacing: CGFloat = 0.0, clearType: Bagigin = .none, maxLength: Int = 0, enabled: Bool = true, selectAllOnFocus: Bool = false, secondaryStyle: Bool = false, tag: Fikevos? = nil, sectionId: ItemListSectionId, textUpdated: @escaping (String) -> Void, shouldUpdateText: @escaping (String) -> Bool = { _ in return true }, processPaste: ((String) -> String)? = nil, updatedFocus: ((Bool) -> Void)? = nil, action: @escaping () -> Void, cleared: (() -> Void)? = nil) {
        self.context = context
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.title = title
        self.text = text
        self.placeholder = placeholder
        self.label = label
        self.type = type
        self.returnKeyType = returnKeyType
        self.alignment = alignment
        self.spacing = spacing
        self.clearType = clearType
        self.maxLength = maxLength
        self.enabled = enabled
        self.selectAllOnFocus = selectAllOnFocus
        self.secondaryStyle = secondaryStyle
        self.tag = tag
        self.sectionId = sectionId
        self.textUpdated = textUpdated
        self.shouldUpdateText = shouldUpdateText
        self.processPaste = processPaste
        self.updatedFocus = updatedFocus
        self.action = action
        self.cleared = cleared
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Kebodara()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply() })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Kebodara {
            
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

public class Kebodara: ListViewItemNode, UITextFieldDelegate, Puvova, Kunibaki {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let titleNode: TextNodeWithEntities
    private let measureTitleSizeNode: Vefamed
    private let textNode: Kanobazi
    private let clearIconNode: TKImageNode
    private let clearButtonNode: Vidovorom
    private let labelNode: Vefamed
    
    private var item: Gotofas?
    
    public var tag: Fikevos? {
        return self.item?.tag
    }
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        self.titleNode = TextNodeWithEntities()
        self.measureTitleSizeNode = Vefamed()
        self.textNode = Kanobazi()
        
        self.clearIconNode = TKImageNode()
        self.clearIconNode.isLayerBacked = true
        self.clearIconNode.displayWithoutProcessing = true
        self.clearIconNode.displaysAsynchronously = false
        
        self.clearButtonNode = Vidovorom()
        
        self.labelNode = Vefamed()
        self.labelNode.isUserInteractionEnabled = false
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.titleNode.textNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.clearIconNode)
        self.addSubnode(self.clearButtonNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.labelNode)
        
        self.clearButtonNode.addTarget(self, action: #selector(self.clearButtonPressed), forControlEvents: .touchUpInside)
        self.clearButtonNode.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.clearIconNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.clearIconNode.alpha = 0.4
                } else {
                    strongSelf.clearIconNode.alpha = 1.0
                    strongSelf.clearIconNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
    }
    
    override public func didLoad() {
        super.didLoad()
        
        if let item = self.item {
            self.textNode.textField.typingAttributes = [NSAttributedString.Key.font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize)]
            self.textNode.textField.font = Font.regular(item.presentationData.fontSize.itemListBaseFontSize)
            
            self.textNode.textField.textColor = item.secondaryStyle ? item.presentationData.theme.list.itemSecondaryTextColor : item.presentationData.theme.list.itemPrimaryTextColor
            self.textNode.textField.keyboardAppearance = item.presentationData.theme.rootController.keyboardColor.keyboardAppearance
            self.textNode.textField.tintColor = item.presentationData.theme.list.itemAccentColor
        } else {
            self.textNode.textField.typingAttributes = [NSAttributedString.Key.font: Font.regular(17.0)]
            self.textNode.textField.font = Font.regular(17.0)
        }
        
        self.textNode.clipsToBounds = true
        self.textNode.textField.delegate = self
        self.textNode.textField.addTarget(self, action: #selector(self.textFieldTextChanged(_:)), for: .editingChanged)
        self.textNode.hitTestSlop = UIEdgeInsets(top: -5.0, left: -5.0, bottom: -5.0, right: -5.0)
    }
    
    public func asyncLayout() -> (_ item: Gotofas, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout =  Vefamed.asyncLayout(self.titleNode.textNode)
        let makeTitleWithEntitiesLayout =  TextNodeWithEntities.asyncLayout(self.titleNode)
        let makeMeasureTitleSizeLayout = Vefamed.asyncLayout(self.measureTitleSizeNode)
        let makeLabelLayout = Vefamed.asyncLayout(self.labelNode)
        
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            var updatedTheme: Totetudes?
            
            var updatedClearIcon: UIImage?
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
                updatedClearIcon = Siruvuzek.itemListClearInputIcon(item.presentationData.theme)
            }
            
            var fontUpdated = false
            if currentItem?.presentationData.fontSize != item.presentationData.fontSize {
                fontUpdated = true
            }
            
            var styleUpdated = false
            if currentItem?.secondaryStyle != item.secondaryStyle {
                styleUpdated = true
            }
            
            let leftInset: CGFloat = 16.0 + params.leftInset
            var rightInset: CGFloat = 16.0 + params.rightInset
            
            if item.clearType.hasButton {
                rightInset += 32.0
            }
            
            let titleString = NSMutableAttributedString(attributedString: item.title)
            if !item.title.string.isSingleEmoji {
                titleString.removeAttribute(NSAttributedString.Key.font, range: NSMakeRange(0, titleString.length))
            }
            titleString.addAttributes([NSAttributedString.Key.font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize)], range: NSMakeRange(0, titleString.length))
            
            let titleArguments = Lovapupid(attributedString: titleString, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 32.0 - leftInset - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets())
            
            let (titleLayoutAndApply) = item.context == nil ? makeTitleLayout(titleArguments) : nil
            let (titleWithEntitiesLayoutAndApply) = item.context != nil ? makeTitleWithEntitiesLayout(titleArguments) : nil
            
            let titleLayout: Tupeseti = (titleWithEntitiesLayoutAndApply?.0 ?? titleLayoutAndApply?.0)!
            
            let (measureTitleLayout, measureTitleSizeApply) = makeMeasureTitleSizeLayout(Lovapupid(attributedString: NSAttributedString(string: "A", font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize)), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 32.0 - leftInset - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let (labelLayout, labelApply) = makeLabelLayout(Lovapupid(attributedString: NSAttributedString(string: item.label ?? "", font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize), textColor: item.presentationData.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 32.0 - leftInset - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let separatorHeight = UIScreenPixel
            let separatorRightInset: CGFloat = item.systemStyle == .glass ? 16.0 : 0.0
            
            let verticalInset: CGFloat
            switch item.systemStyle {
            case .glass:
                verticalInset = 15.0
            case .legacy:
                verticalInset = 11.0
            }
            
            let contentSize = CGSize(width: params.width, height: max(titleLayout.size.height, measureTitleLayout.size.height) + verticalInset * 2.0)
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            let attributedPlaceholderText = NSAttributedString(string: item.placeholder, font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize), textColor: item.presentationData.theme.list.itemPlaceholderTextColor)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                        
                        strongSelf.textNode.textField.textColor = item.secondaryStyle ? item.presentationData.theme.list.itemSecondaryTextColor : item.presentationData.theme.list.itemPrimaryTextColor
                        strongSelf.textNode.textField.keyboardAppearance = item.presentationData.theme.rootController.keyboardColor.keyboardAppearance
                        strongSelf.textNode.textField.tintColor = item.presentationData.theme.list.itemAccentColor
                    }
                    
                    if fontUpdated {
                        strongSelf.textNode.textField.typingAttributes = [NSAttributedString.Key.font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize)]
                    }
                    
                    if styleUpdated {
                        strongSelf.textNode.textField.textColor = item.secondaryStyle ? item.presentationData.theme.list.itemSecondaryTextColor : item.presentationData.theme.list.itemPrimaryTextColor
                    }
                    
                    if let titleWithEntitiesApply = titleWithEntitiesLayoutAndApply?.1, let context = item.context {
                        let _ = titleWithEntitiesApply(
                            TextNodeWithEntities.Fisotedub(
                                context: context,
                                cache: context.animationCache,
                                renderer: context.animationRenderer,
                                placeholderColor: item.presentationData.theme.chat.inputPanel.inputTextColor.withAlphaComponent(0.12),
                                attemptSynchronous: false
                            )
                        )
                    } else if let titleApply = titleLayoutAndApply?.1 {
                        let _ = titleApply()
                    }
                    strongSelf.titleNode.textNode.frame = CGRect(origin: CGPoint(x: leftInset, y: floor((layout.contentSize.height - titleLayout.size.height) / 2.0)), size: titleLayout.size)
                    
                    let _ = measureTitleSizeApply()
                    let _ = labelApply()
                    
                    let secureEntry: Bool
                    let capitalizationType: UITextAutocapitalizationType
                    let autocorrectionType: UITextAutocorrectionType
                    let keyboardType: UIKeyboardType
                    
                    switch item.type {
                    case let .regular(capitalization, autocorrection):
                        secureEntry = false
                        capitalizationType = capitalization ? .sentences : .none
                        autocorrectionType = autocorrection ? .default : .no
                        keyboardType = .default
                    case .email:
                        secureEntry = false
                        capitalizationType = .none
                        autocorrectionType = .no
                        keyboardType = .emailAddress
                    case .password:
                        secureEntry = true
                        capitalizationType = .none
                        autocorrectionType = .no
                        keyboardType = .default
                    case .number:
                        secureEntry = false
                        capitalizationType = .none
                        autocorrectionType = .no
                        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
                            keyboardType = .asciiCapableNumberPad
                        } else {
                            keyboardType = .numberPad
                        }
                    case .decimal:
                        secureEntry = false
                        capitalizationType = .none
                        autocorrectionType = .no
                        keyboardType = .decimalPad
                    case .username:
                        secureEntry = false
                        capitalizationType = .none
                        autocorrectionType = .no
                        keyboardType = .asciiCapable
                    }
                    
                    if strongSelf.textNode.textField.isSecureTextEntry != secureEntry {
                        strongSelf.textNode.textField.isSecureTextEntry = secureEntry
                    }
                    if strongSelf.textNode.textField.keyboardType != keyboardType {
                        strongSelf.textNode.textField.keyboardType = keyboardType
                    }
                    if strongSelf.textNode.textField.autocapitalizationType != capitalizationType {
                        strongSelf.textNode.textField.autocapitalizationType = capitalizationType
                    }
                    if strongSelf.textNode.textField.autocorrectionType != autocorrectionType {
                        strongSelf.textNode.textField.autocorrectionType = autocorrectionType
                    }
                    if strongSelf.textNode.textField.returnKeyType != item.returnKeyType {
                        strongSelf.textNode.textField.returnKeyType = item.returnKeyType
                    }
                    
                    if let currentText = strongSelf.textNode.textField.text {
                        if currentText != item.text {
                            strongSelf.textNode.textField.text = item.text
                        }
                    } else {
                        strongSelf.textNode.textField.text = item.text
                    }
                    
                    strongSelf.textNode.frame = CGRect(origin: CGPoint(x: leftInset + titleLayout.size.width + item.spacing, y: 0.0), size: CGSize(width: max(1.0, params.width - (leftInset + rightInset + titleLayout.size.width + item.spacing)), height: layout.contentSize.height - 2.0))
                    
                    strongSelf.labelNode.frame = CGRect(origin: CGPoint(x: layoutSize.width - rightInset - labelLayout.size.width, y: floorToScreenPixels((layout.contentSize.height - labelLayout.size.height) / 2.0)), size: labelLayout.size)
                    
                    switch item.alignment {
                        case .default:
                            strongSelf.textNode.textField.textAlignment = .natural
                        case .right:
                            strongSelf.textNode.textField.textAlignment = .right
                    }
                    
                    if let image = updatedClearIcon {
                        strongSelf.clearIconNode.image = image
                    }
                    
                    let buttonSize = CGSize(width: 38.0, height: layout.contentSize.height)
                    strongSelf.clearButtonNode.frame = CGRect(origin: CGPoint(x: params.width - params.rightInset - buttonSize.width, y: 0.0), size: buttonSize)
                    if let image = strongSelf.clearIconNode.image {
                        strongSelf.clearIconNode.frame = CGRect(origin: CGPoint(x: params.width - params.rightInset - buttonSize.width + floor((buttonSize.width - image.size.width) / 2.0), y: floor((layout.contentSize.height - image.size.height) / 2.0)), size: image.size)
                    }
                    
                    strongSelf.updateClearButtonVisibility()
                    
                    if strongSelf.backgroundNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                    }
                    if strongSelf.topStripeNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.topStripeNode, at: 1)
                    }
                    if strongSelf.bottomStripeNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 2)
                    }
                    if strongSelf.maskNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.maskNode, at: 3)
                    }
                    
                    let hasCorners = itemListHasRoundedBlockLayout(params)
                    var hasTopCorners = false
                    var hasBottomCorners = false
                    switch neighbors.top {
                        case .sameSection(false):
                            strongSelf.topStripeNode.isHidden = true
                        default:
                            hasTopCorners = true
                            strongSelf.topStripeNode.isHidden = hasCorners
                    }
                    let bottomStripeInset: CGFloat
                    switch neighbors.bottom {
                        case .sameSection(false):
                            bottomStripeInset = leftInset
                            strongSelf.bottomStripeNode.isHidden = false
                        default:
                            bottomStripeInset = 0.0
                            hasBottomCorners = true
                            strongSelf.bottomStripeNode.isHidden = hasCorners
                    }
                    
                    strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                    
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                    strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - UIScreenPixel), size: CGSize(width: layoutSize.width - bottomStripeInset - params.rightInset - separatorRightInset, height: separatorHeight))
                    
                    if strongSelf.textNode.textField.attributedPlaceholder == nil || !strongSelf.textNode.textField.attributedPlaceholder!.isEqual(to: attributedPlaceholderText) {
                        strongSelf.textNode.textField.attributedPlaceholder = attributedPlaceholderText
                    }
                    // The field is labelled by the title shown beside it ("Password"), or by its placeholder when
                    // there is no title; a placeholder that differs from the label stays the hint.
                    let accessibilityTitle = item.title.string.trimmingCharacters(in: .whitespacesAndNewlines)
                    if accessibilityTitle.isEmpty {
                        strongSelf.textNode.textField.accessibilityLabel = attributedPlaceholderText.string
                        strongSelf.textNode.textField.accessibilityHint = nil
                    } else {
                        strongSelf.textNode.textField.accessibilityLabel = accessibilityTitle
                        strongSelf.textNode.textField.accessibilityHint = attributedPlaceholderText.string.isEmpty || attributedPlaceholderText.string == accessibilityTitle ? nil : attributedPlaceholderText.string
                    }
                    
                    strongSelf.textNode.isUserInteractionEnabled = item.enabled
                    strongSelf.textNode.alpha = item.enabled ? 1.0 : 0.4
                    
                    strongSelf.clearButtonNode.accessibilityLabel = item.presentationData.strings.VoiceOver_Editing_ClearText
                }
            })
        }
    }
    
    private func updateClearButtonVisibility() {
        guard let item = self.item else {
            return
        }
        let isHidden: Bool
        switch item.clearType {
            case .none:
                isHidden = true
            case .always:
                isHidden = item.text.isEmpty
            case .onFocus:
                isHidden = !self.textNode.textField.isFirstResponder || item.text.isEmpty
        }
        self.clearIconNode.isHidden = isHidden
        self.clearButtonNode.isHidden = isHidden
        // The flag was inverted: the shown button was a container nobody could focus, the hidden one an element.
        self.clearButtonNode.isAccessibilityElement = !isHidden
        self.clearButtonNode.accessibilityTraits = .button
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    @objc(k310996de:) private func textFieldTextChanged(_ textField: UITextField) {
        self.textUpdated(self.textNode.textField.text ?? "")
    }
    
    @objc(kdab20f14) private func clearButtonPressed() {
        self.textNode.textField.text = ""
        self.textUpdated("")
        self.item?.cleared?()
    }
    
    private func textUpdated(_ text: String) {
        self.item?.textUpdated(text)
    }
    
    public func focus() {
        if !self.textNode.textField.isFirstResponder {
            self.textNode.textField.becomeFirstResponder()
        }
    }
    
    public func selectAll() {
        self.textNode.textField.selectAll(nil)
    }
    
    @objc public func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let item = self.item {
            let newText = ((textField.text ?? "") as NSString).replacingCharacters(in: range, with: string)
            if !item.shouldUpdateText(newText) {
                return false
            }
            if item.maxLength != 0 && newText.count > item.maxLength {
                self.textNode.layer.addShakeAnimation()
                let hapticFeedback = HapticFeedback()
                hapticFeedback.error()
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1.0, execute: {
                    let _ = hapticFeedback
                })
                return false
            }
        }
        
        if string.count > 1, let item = self.item, let processPaste = item.processPaste {
            let result = processPaste(string)
            if result != string {
                var text = textField.text ?? ""
                text.replaceSubrange(text.index(text.startIndex, offsetBy: range.lowerBound) ..< text.index(text.startIndex, offsetBy: range.upperBound), with: result)
                textField.text = text
                if case .username = item.type {
                    text = text.folding(options: .diacriticInsensitive, locale: .current).replacingOccurrences(of: " ", with: "_")
                    textField.text = text
                }
                if let startPosition = textField.position(from: textField.beginningOfDocument, offset: range.lowerBound + result.count) {
                    let selectionRange = textField.textRange(from: startPosition, to: startPosition)
                    DispatchQueue.main.async {
                        textField.selectedTextRange = selectionRange
                    }
                }
                self.textFieldTextChanged(textField)
                return false
            }
        }
        
        if let item = self.item, case .username = item.type {
            var cleanString = string.folding(options: .diacriticInsensitive, locale: .current).replacingOccurrences(of: " ", with: "_")
            
            let filtered = cleanString.unicodeScalars.filter { validIdentifierSet.contains($0) }
            let filteredString = String(String.UnicodeScalarView(filtered))
            
            if cleanString != filteredString {
                cleanString = filteredString
                
                self.textNode.layer.addShakeAnimation()
                let hapticFeedback = HapticFeedback()
                hapticFeedback.error()
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1.0, execute: {
                    let _ = hapticFeedback
                })
            }
            
            if cleanString != string {
                var text = textField.text ?? ""
                text.replaceSubrange(text.index(text.startIndex, offsetBy: range.lowerBound) ..< text.index(text.startIndex, offsetBy: range.upperBound), with: cleanString)
                textField.text = text
                if let startPosition = textField.position(from: textField.beginningOfDocument, offset: range.lowerBound + cleanString.count) {
                    let selectionRange = textField.textRange(from: startPosition, to: startPosition)
                    DispatchQueue.main.async {
                        textField.selectedTextRange = selectionRange
                    }
                }
                self.textFieldTextChanged(textField)
                return false
            }
        }
        
        return true
    }
    
    @objc public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.item?.action()
        return false
    }
    
    @objc public func textFieldDidBeginEditing(_ textField: UITextField) {
        self.item?.updatedFocus?(true)
        if self.item?.selectAllOnFocus == true {
            DispatchQueue.main.async {
                let startPosition = self.textNode.textField.beginningOfDocument
                let endPosition = self.textNode.textField.endOfDocument
                self.textNode.textField.selectedTextRange = self.textNode.textField.textRange(from: startPosition, to: endPosition)
            }
        }
        self.updateClearButtonVisibility()
    }
    
    @objc public func textFieldDidEndEditing(_ textField: UITextField) {
        self.item?.updatedFocus?(false)
        self.updateClearButtonVisibility()
    }
    
    public func animateError() {
        self.textNode.layer.addShakeAnimation()
    }
}
