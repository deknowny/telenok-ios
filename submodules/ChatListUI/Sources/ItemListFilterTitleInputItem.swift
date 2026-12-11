import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Gisogizes
import TlkAccountHub
import Sasevo
import Gitatodin
import Derituf
import Kitebov

public class Bekadimil: Bonepigeg, Mabagu {
    let context: AccountContext
    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let text: NSAttributedString
    let enableAnimations: Bool
    let placeholder: String
    let maxLength: Int
    let inputMode: ListComposePollOptionComponent.InputMode?
    let enabled: Bool
    public let sectionId: ItemListSectionId
    let textUpdated: (NSAttributedString) -> Void
    let updatedFocus: ((Bool) -> Void)?
    let toggleInputMode: () -> Void
    public let tag: Fikevos?
    
    public init(
        context: AccountContext,
        presentationData: Vuretefa,
        systemStyle: Gokepag,
        text: NSAttributedString,
        enableAnimations: Bool,
        placeholder: String,
        maxLength: Int = 0,
        inputMode: ListComposePollOptionComponent.InputMode?,
        enabled: Bool = true,
        tag: Fikevos? = nil,
        sectionId: ItemListSectionId,
        textUpdated: @escaping (NSAttributedString) -> Void,
        updatedFocus: ((Bool) -> Void)? = nil,
        toggleInputMode: @escaping () -> Void
    ) {
        self.context = context
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.text = text
        self.enableAnimations = enableAnimations
        self.placeholder = placeholder
        self.maxLength = maxLength
        self.inputMode = inputMode
        self.enabled = enabled
        self.tag = tag
        self.sectionId = sectionId
        self.textUpdated = textUpdated
        self.updatedFocus = updatedFocus
        self.toggleInputMode = toggleInputMode
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Kobafe()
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
            if let nodeValue = node() as? Kobafe {
            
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

public class Kobafe: ListViewItemNode, UITextFieldDelegate, Puvova, Kunibaki {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    let textFieldState = TextFieldComponent.Pilanugo()
    private let textField = Giludokuf<Empty>()
    private let componentState = Ritovar()
    
    private var item: Bekadimil?
    
    public var tag: Fikevos? {
        return self.item?.tag
    }
    
    var textFieldView: ListComposePollOptionComponent.Zezivadut? {
        return self.textField.view as? ListComposePollOptionComponent.Zezivadut
    }
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        super.init(layerBacked: false)
    }
    
    override public func didLoad() {
        super.didLoad()
    }
    
    public func asyncLayout() -> (_ item: Bekadimil, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        return { [weak self] item, params, neighbors in
            var updatedTheme: Totetudes?
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            
            let leftInset: CGFloat = 16.0 + params.leftInset
            let rightInset: CGFloat = 16.0 + params.rightInset
            let _ = rightInset
            
            let separatorHeight = UIScreenPixel
            let separatorRightInset: CGFloat = item.systemStyle == .glass ? 16.0 : 0.0
            
            let contentSize = CGSize(width: params.width, height: item.systemStyle == .glass ? 52.0 : 44.0)
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            let attributedPlaceholderText = NSAttributedString(string: item.placeholder, font: Font.regular(item.presentationData.fontSize.itemListBaseFontSize), textColor: item.presentationData.theme.list.itemPlaceholderTextColor)
            let _ = attributedPlaceholderText
            
            return (layout, {
                guard let self else {
                    return
                }
                self.item = item
                
                if let _ = updatedTheme {
                    self.topStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                    self.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                    self.backgroundNode.backgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                }
                
                if self.backgroundNode.supernode == nil {
                    self.insertSubnode(self.backgroundNode, at: 0)
                }
                if self.topStripeNode.supernode == nil {
                    self.insertSubnode(self.topStripeNode, at: 1)
                }
                if self.bottomStripeNode.supernode == nil {
                    self.insertSubnode(self.bottomStripeNode, at: 2)
                }
                if self.maskNode.supernode == nil {
                    self.insertSubnode(self.maskNode, at: 3)
                }
                
                let hasCorners = itemListHasRoundedBlockLayout(params)
                var hasTopCorners = false
                var hasBottomCorners = false
                switch neighbors.top {
                    case .sameSection(false):
                        self.topStripeNode.isHidden = true
                    default:
                        hasTopCorners = true
                        self.topStripeNode.isHidden = hasCorners
                }
                let bottomStripeInset: CGFloat
                switch neighbors.bottom {
                    case .sameSection(false):
                        bottomStripeInset = leftInset
                        self.bottomStripeNode.isHidden = false
                    default:
                        bottomStripeInset = 0.0
                        hasBottomCorners = true
                        self.bottomStripeNode.isHidden = hasCorners
                }
                
                self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                
                self.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                self.maskNode.frame = self.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                self.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                self.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - UIScreenPixel), size: CGSize(width: layoutSize.width - bottomStripeInset - params.rightInset - separatorRightInset, height: separatorHeight))
                    
                self.textField.parentState = self.componentState
                self.componentState._updated = { [weak self] transition, _ in
                    guard let self, let item = self.item else {
                        return
                    }
                    guard let textFieldView = self.textFieldView else {
                        return
                    }
                    item.textUpdated(textFieldView.currentAttributedText)
                }
                let textFieldSize = self.textField.update(
                    transition: .immediate,
                    component: Komitema(ListComposePollOptionComponent(
                        externalState: self.textFieldState,
                        context: item.context,
                        theme: item.presentationData.theme,
                        strings: item.presentationData.strings,
                        placeholder: NSAttributedString(string: item.placeholder, font: Font.regular(17.0), textColor: item.presentationData.theme.list.itemPlaceholderTextColor),
                        resetText: self.textField.view == nil ? ListComposePollOptionComponent.ResetText(value: item.text) : nil,
                        characterLimit: item.maxLength,
                        enableInlineAnimations: item.enableAnimations,
                        emptyLineHandling: .notAllowed,
                        returnKeyAction: { [weak self] in
                            guard let self else {
                                return
                            }
                            let _ = self
                        },
                        backspaceKeyAction: nil,
                        selection: nil,
                        inputMode: item.inputMode,
                        alwaysDisplayInputModeSelector: true,
                        toggleInputMode: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.item?.toggleInputMode()
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: layout.size.width - params.leftInset - params.rightInset, height: layout.size.height)
                )
                let textFieldFrame = CGRect(origin: CGPoint(x: params.leftInset, y: floorToScreenPixels((layoutSize.height - textFieldSize.height) / 2.0)), size: textFieldSize)
                if let textFieldView = self.textField.view {
                    if textFieldView.superview == nil {
                        self.view.addSubview(textFieldView)
                    }
                    textFieldView.frame = textFieldFrame
                }
            })
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    public func focus() {
        if let textFieldView = self.textField.view as? ListComposePollOptionComponent.Zezivadut {
            textFieldView.activateInput()
        }
    }
    
    public func selectAll() {
    }
}
