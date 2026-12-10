import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import Tatene
import Nurakif
import TlkAccountHub
import AppBundle

final class Patutar: Bonepigeg, Mabagu {
    let context: AccountContext
    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let title: String
    let application: Kisugu?
    let identifier: String?
    let checked: Bool
    public let sectionId: ItemListSectionId
    let action: () -> Void
    
    public init(context: AccountContext, presentationData: Vuretefa, systemStyle: Gokepag, title: String, application: Kisugu?, identifier: String?, checked: Bool, sectionId: ItemListSectionId, action: @escaping () -> Void) {
        self.context = context
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.title = title
        self.application = application
        self.identifier = identifier
        self.checked = checked
        self.sectionId = sectionId
        self.action = action
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Faraten()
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
            if let nodeValue = node() as? Faraten {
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
    
    public var selectable: Bool = true
    
    public func selected(listView: ListView){
        listView.clearHighlightAnimated(true)
        self.action()
    }
}

private final class Faraten: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let activateArea: Likifa
    
    private let iconNode: Napesuz
    private let checkIconNode: TKImageNode
    private let titleNode: Vefamed
    
    private var item: Patutar?
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        self.checkIconNode = TKImageNode()
        self.checkIconNode.isLayerBacked = true
        self.checkIconNode.displayWithoutProcessing = true
        self.checkIconNode.displaysAsynchronously = false
        
        self.iconNode = Napesuz()
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.activateArea = Likifa()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.iconNode)
        self.addSubnode(self.checkIconNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.activateArea)
        
        self.activateArea.activate = { [weak self] in
            self?.item?.action()
            return true
        }
    }
    
    public func asyncLayout() -> (_ item: Patutar, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeIconLayout = self.iconNode.asyncLayout()
        
        let currentItem = self.item

        
        return { [weak self] item, params, neighbors in
            let leftInset: CGFloat = params.leftInset + 16.0 + 43.0
            
            let iconSize = CGSize(width: 29.0, height: 29.0)
            let arguments = Gusuzuli(corners: Fuliki(radius: 5.0), imageSize: iconSize, boundingSize: iconSize, intrinsicInsets: UIEdgeInsets(), emptyColor: item.presentationData.theme.list.mediaPlaceholderColor)
            let imageApply = makeIconLayout(arguments)
            
            var updatedIconSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
            if currentItem == nil {
                switch item.application {
                case .none:
                    if item.identifier == "default" {
                        let image = renderSettingsIcon(name: "Chat/Context Menu/ge4ki5m6", backgroundColors: [UIColor(rgb: 0x8E8E93)])!
                        updatedIconSignal = openInAppIcon(engine: item.context.engine, appIcon: .image(image: image), withChrome: false)
                    } else {
                        let icons = item.context.sharedContext.applicationBindings.getAvailableAlternateIcons()
                        let current = item.context.sharedContext.applicationBindings.getAlternateIconName()
                        let currentIcon = icons.first(where: { $0.name == current })?.imageName ?? "BlueIcon"
                        if let image = UIImage(named: currentIcon, in: getAppBundle(), compatibleWith: nil) {
                            updatedIconSignal = openInAppIcon(engine: item.context.engine, appIcon: .image(image: image))
                        }
                    }
                case .safari:
                    if let image = UIImage(bundleImageName: "Open In/hwctii32ya") {
                        updatedIconSignal = openInAppIcon(engine: item.context.engine, appIcon: .image(image: image))
                    }
                case .maps:
                    if let image = UIImage(bundleImageName: "Open In/lu5wt6a") {
                        updatedIconSignal = openInAppIcon(engine: item.context.engine, appIcon: .image(image: image))
                    }
                case let .other(_, identifier, _, store):
                    updatedIconSignal = openInAppIcon(engine: item.context.engine, appIcon: .resource(resource: Zivogu(appStoreId: identifier, store: store)))
                }
            }
            
            let titleFont = Font.regular(item.presentationData.fontSize.itemListBaseFontSize)
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.title, font: titleFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - 20.0 - max(0.0, params.rightInset - params.leftInset), height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let separatorHeight = UIScreenPixel
            let separatorRightInset: CGFloat = item.systemStyle == .glass ? 16.0 : 0.0
            
            let verticalInset: CGFloat
            switch item.systemStyle {
            case .glass:
                verticalInset = 15.0
            case .legacy:
                verticalInset = 11.0
            }
            
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            let contentSize = CGSize(width: params.width, height: verticalInset * 2.0 + titleLayout.size.height)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            var updateCheckImage: UIImage?
            var updatedTheme: Totetudes?
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
                updateCheckImage = Siruvuzek.checkIconImage(item.presentationData.theme)
            }

            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.activateArea.accessibilityLabel = item.title
                    strongSelf.activateArea.accessibilityValue = nil
                    strongSelf.activateArea.accessibilityTraits = item.checked ? [.button, .selected] : [.button]
                    
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                    
                    if let updateCheckImage = updateCheckImage {
                        strongSelf.checkIconNode.image = updateCheckImage
                    }
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                        strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                    }
                    
                    let _ = titleApply()
                    let _ = imageApply()
                    if let updatedImageSignal = updatedIconSignal {
                        strongSelf.iconNode.setSignal(updatedImageSignal)
                    }
                    
                    strongSelf.iconNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((leftInset - params.leftInset - iconSize.width) / 2.0), y: floor((layout.contentSize.height - iconSize.height) / 2.0)), size: iconSize)
                    
                    if let image = strongSelf.checkIconNode.image {
                        strongSelf.checkIconNode.frame = CGRect(origin: CGPoint(x: params.width - params.rightInset - image.size.width - floor((44.0 - image.size.width) / 2.0), y: floor((contentSize.height - image.size.height) / 2.0)), size: image.size)
                    }
                    strongSelf.checkIconNode.isHidden = !item.checked
                    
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
                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset - params.rightInset - separatorRightInset, height: separatorHeight))
                    
                    strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: leftInset, y: floorToScreenPixels((contentSize.height - titleLayout.size.height) / 2.0) + 1.0), size: titleLayout.size)
                    
                    strongSelf.highlightedBackgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -UIScreenPixel), size: CGSize(width: params.width, height: contentSize.height + UIScreenPixel + UIScreenPixel))
                }
            })
        }
    }
    
    override public func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
        super.setHighlighted(highlighted, at: point, animated: animated)
        
        if highlighted {
            self.highlightedBackgroundNode.alpha = 1.0
            if self.highlightedBackgroundNode.supernode == nil {
                var anchorNode: TKDisplayNode?
                if self.bottomStripeNode.supernode != nil {
                    anchorNode = self.bottomStripeNode
                } else if self.topStripeNode.supernode != nil {
                    anchorNode = self.topStripeNode
                } else if self.backgroundNode.supernode != nil {
                    anchorNode = self.backgroundNode
                }
                if let anchorNode = anchorNode {
                    self.insertSubnode(self.highlightedBackgroundNode, aboveSubnode: anchorNode)
                } else {
                    self.addSubnode(self.highlightedBackgroundNode)
                }
            }
        } else {
            if self.highlightedBackgroundNode.supernode != nil {
                if animated {
                    self.highlightedBackgroundNode.layer.animateAlpha(from: self.highlightedBackgroundNode.alpha, to: 0.0, duration: 0.4, completion: { [weak self] completed in
                        if let strongSelf = self {
                            if completed {
                                strongSelf.highlightedBackgroundNode.removeFromSupernode()
                            }
                        }
                    })
                    self.highlightedBackgroundNode.alpha = 0.0
                } else {
                    self.highlightedBackgroundNode.removeFromSupernode()
                }
            }
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}
