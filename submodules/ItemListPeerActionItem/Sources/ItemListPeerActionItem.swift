import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils

public enum Demula {
    case generic
    case compactPeerList
    case peerList
}

public enum Mukulot {
    case accent
    case destructive
    case disabled
}

public class ItemListPeerActionItem: Bonepigeg, Mabagu {
    let presentationData: Vuretefa
    let style: Munekugo
    let systemStyle: Gokepag
    let icon: UIImage?
    let iconSignal: Ludadet<UIImage?, Vudakuf>?
    let title: String
    let additionalBadgeIcon: UIImage?
    public let alwaysPlain: Bool
    let hasSeparator: Bool
    let editing: Bool
    let height: Demula
    let color: Mukulot
    let noInsets: Bool
    public let sectionId: ItemListSectionId
    public let action: (() -> Void)?
    public let tag: Any?
    
    public init(presentationData: Vuretefa, style: Munekugo = .blocks, systemStyle: Gokepag = .legacy, icon: UIImage?, iconSignal: Ludadet<UIImage?, Vudakuf>? = nil, title: String, additionalBadgeIcon: UIImage? = nil, alwaysPlain: Bool = false, hasSeparator: Bool = true, sectionId: ItemListSectionId, height: Demula = .peerList, color: Mukulot = .accent, noInsets: Bool = false, editing: Bool = false, action: (() -> Void)?, tag: Any? = nil) {
        self.presentationData = presentationData
        self.style = style
        self.systemStyle = systemStyle
        self.icon = icon
        self.iconSignal = iconSignal
        self.title = title
        self.additionalBadgeIcon = additionalBadgeIcon
        self.alwaysPlain = alwaysPlain
        self.hasSeparator = hasSeparator
        self.editing = editing
        self.height = height
        self.noInsets = noInsets
        self.color = color
        self.sectionId = sectionId
        self.action = action
        self.tag = tag
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Dibelika()
            var itemNeighbors = itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self))
            if self.alwaysPlain {
                itemNeighbors.top = .sameSection(alwaysPlain: false)
            }
            if self.alwaysPlain {
                itemNeighbors.bottom = .sameSection(alwaysPlain: false)
            }
            let (layout, apply) = node.asyncLayout()(self, params, itemNeighbors)
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply(false) })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Dibelika {
                let makeLayout = nodeValue.asyncLayout()
                
                var animated = true
                if case .None = animation {
                    animated = false
                }
                
                async {
                    var itemNeighbors = itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self))
                    if self.alwaysPlain {
                        itemNeighbors.top = .sameSection(alwaysPlain: false)
                    }
                    if self.alwaysPlain {
                        itemNeighbors.bottom = .sameSection(alwaysPlain: false)
                    }
                    let (layout, apply) = makeLayout(self, params, itemNeighbors)
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply(animated)
                        })
                    }
                }
            }
        }
    }
    
    public var selectable: Bool {
        return self.action != nil
    }
    
    public func selected(listView: ListView){
        listView.clearHighlightAnimated(true)
        self.action?()
    }
}

public final class Dibelika: ListViewItemNode, Puvova {
    private let backgroundNode: TKDisplayNode
    private let highlightNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let iconNode: TKImageNode
    private let titleNode: Vefamed
    private var additionalLabelBadgeNode: TKImageNode?
    
    private let activateArea: Likifa
    
    private var item: ItemListPeerActionItem?
    
    private let iconDisposable = Kuzapedu()
    
    public var tag: Fikevos? {
        return self.item?.tag as? Fikevos
    }
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.highlightNode = TKDisplayNode()
        self.highlightNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.displaysAsynchronously = false
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.activateArea = Likifa()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.iconNode)
        self.addSubnode(self.titleNode)
        
        self.addSubnode(self.activateArea)
    }
    
    deinit {
        self.iconDisposable.dispose()
    }
    
    public func displayHighlight() {
        if self.backgroundNode.supernode != nil {
            self.insertSubnode(self.highlightNode, aboveSubnode: self.backgroundNode)
        } else {
            self.insertSubnode(self.highlightNode, at: 0)
        }
        
        Tafomefe.mainQueue().after(1.2, {
            self.highlightNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { _ in
                self.highlightNode.removeFromSupernode()
            })
        })
    }
    
    public func asyncLayout() -> (_ item: ItemListPeerActionItem, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, (Bool) -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            var updatedTheme: Totetudes?
            
            let titleFont = Font.regular(item.presentationData.fontSize.itemListBaseFontSize)
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            let leftInset: CGFloat
            let iconOffset: CGFloat
            let verticalInset: CGFloat
            switch item.height {
                case .generic:
                    iconOffset = 1.0
                    switch item.systemStyle {
                    case .glass:
                        verticalInset = 15.0
                    case .legacy:
                        verticalInset = 12.0
                    }
                    leftInset = (item.icon == nil && item.iconSignal == nil ? 16.0 : 59.0) + params.leftInset
                case .peerList:
                    iconOffset = 3.0
                    switch item.systemStyle {
                    case .glass:
                        verticalInset = 15.0
                    case .legacy:
                        verticalInset = 14.0
                    }
                    leftInset = 65.0 + params.leftInset
                case .compactPeerList:
                    iconOffset = 3.0
                    switch item.systemStyle {
                    case .glass:
                        verticalInset = 15.0
                    case .legacy:
                        verticalInset = 11.0
                    }
                    leftInset = 65.0 + params.leftInset
            }
            
            let editingOffset: CGFloat = (item.editing ? 38.0 : 0.0)
            
            let textColor: UIColor
            switch item.color {
                case .accent:
                    textColor = item.presentationData.theme.list.itemAccentColor
                case .destructive:
                    textColor = item.presentationData.theme.list.itemDestructiveColor
                case .disabled:
                    textColor = item.presentationData.theme.list.itemDisabledTextColor
            }
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.title, font: titleFont, textColor: textColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - editingOffset - max(0.0, params.rightInset - params.leftInset), height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let separatorHeight = UIScreenPixel
            let separatorRightInset: CGFloat = item.systemStyle == .glass ? 16.0 : 0.0
            
            var insets = itemListNeighborsGroupedInsets(neighbors, params)
            if item.noInsets {
                insets.top = 0.0
                insets.bottom = 0.0
            }
            let contentSize = CGSize(width: params.width, height: titleLayout.size.height + verticalInset * 2.0)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            return (layout, { [weak self] animated in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                    strongSelf.activateArea.accessibilityLabel = item.title
                    strongSelf.activateArea.accessibilityTraits = item.action == nil ? [.button, .notEnabled] : .button
                    
                    if let _ = updatedTheme {
                        switch item.style {
                        case .blocks:
                            strongSelf.topStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                            strongSelf.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                            if !item.alwaysPlain {
                                strongSelf.backgroundNode.backgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                            }
                            strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                        case .plain:
                            strongSelf.topStripeNode.backgroundColor = item.presentationData.theme.list.itemPlainSeparatorColor
                            strongSelf.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemPlainSeparatorColor
                            if !item.alwaysPlain {
                                strongSelf.backgroundNode.backgroundColor = item.presentationData.theme.list.plainBackgroundColor
                            }
                            strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                        }
                        strongSelf.highlightNode.backgroundColor = item.presentationData.theme.list.itemSearchHighlightColor
                    }
                    
                    let _ = titleApply()
                    
                    let transition: Baseven
                    if animated {
                        transition = Baseven.animated(duration: 0.4, curve: .spring)
                    } else {
                        transition = .immediate
                    }
                    
                    strongSelf.iconNode.image = item.icon
                    if let image = item.icon {
                        transition.updateFrame(node: strongSelf.iconNode, frame: CGRect(origin: CGPoint(x: params.leftInset + editingOffset + floor((leftInset - params.leftInset - image.size.width) / 2.0) + iconOffset, y: floorToScreenPixels((contentSize.height - image.size.height) / 2.0)), size: image.size))
                    } else if let iconSignal = item.iconSignal {
                        let imageSize = CGSize(width: 28.0, height: 28.0)
                        strongSelf.iconDisposable.set((iconSignal
                        |> deliverOnMainQueue).start(next: { [weak self] image in
                            if let strongSelf = self, let image {
                                strongSelf.iconNode.image = image
                            }
                        }))
                        transition.updateFrame(node: strongSelf.iconNode, frame: CGRect(origin: CGPoint(x: params.leftInset + editingOffset + floor((leftInset - params.leftInset - imageSize.width) / 2.0) + iconOffset, y: floor((contentSize.height - imageSize.height) / 2.0)), size: imageSize))
                    }
                    
                    switch item.style {
                    case .plain:
                        if strongSelf.backgroundNode.supernode != nil {
                            strongSelf.backgroundNode.removeFromSupernode()
                        }
                        if strongSelf.topStripeNode.supernode != nil {
                            strongSelf.topStripeNode.removeFromSupernode()
                        }
                        if strongSelf.bottomStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 0)
                        }
                        if strongSelf.maskNode.supernode != nil {
                            strongSelf.maskNode.removeFromSupernode()
                        }
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset - params.rightInset - separatorRightInset, height: separatorHeight))
                    case .blocks:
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
                        let bottomStripeOffset: CGFloat
                        switch neighbors.bottom {
                            case .sameSection(false):
                                bottomStripeInset = leftInset + editingOffset
                                bottomStripeOffset = -separatorHeight
                                strongSelf.bottomStripeNode.isHidden = !item.hasSeparator
                            default:
                                bottomStripeInset = 0.0
                                bottomStripeOffset = 0.0
                                hasBottomCorners = true
                                strongSelf.bottomStripeNode.isHidden = hasCorners || !item.hasSeparator
                        }
                            
                        strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        strongSelf.highlightNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        // Per side: the margins differ beside iPhone Duo's strip; equal margins give the symmetric frame.
                        let backgroundFrame = strongSelf.backgroundNode.frame
                        strongSelf.maskNode.frame = CGRect(x: backgroundFrame.minX + params.leftInset, y: backgroundFrame.minY, width: backgroundFrame.width - params.leftInset - params.rightInset, height: backgroundFrame.height)
                        strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                        transition.updateFrame(node: strongSelf.bottomStripeNode, frame: CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height + bottomStripeOffset), size: CGSize(width: layoutSize.width - bottomStripeInset - separatorRightInset - params.rightInset, height: separatorHeight)))
                    }
                    
                    let titleFrame = CGRect(origin: CGPoint(x: leftInset + editingOffset, y: floorToScreenPixels((contentSize.height - titleLayout.size.height) / 2.0) + 1.0), size: titleLayout.size)
                    transition.updateFrame(node: strongSelf.titleNode, frame: titleFrame)
                    
                    // Plain style: the highlight spans the full-width separator's extent (ChatListItem's rule), out of the
                    // side safe areas and ending where the separators end when there is a right inset (iPhone Duo's strip).
                    let highlightLeftInset: CGFloat = item.style == .plain ? params.leftInset : 0.0
                    let highlightRightInset: CGFloat = item.style == .plain && !params.rightInset.isZero ? params.rightInset + separatorRightInset : 0.0
                    strongSelf.highlightedBackgroundNode.frame = CGRect(origin: CGPoint(x: highlightLeftInset, y: -UIScreenPixel), size: CGSize(width: params.width - highlightLeftInset - highlightRightInset, height: layout.contentSize.height + UIScreenPixel + UIScreenPixel))
                    
                    if let additionalBadgeIcon = item.additionalBadgeIcon {
                        let additionalLabelBadgeNode: TKImageNode
                        if let current = strongSelf.additionalLabelBadgeNode {
                            additionalLabelBadgeNode = current
                        } else {
                            additionalLabelBadgeNode = TKImageNode()
                            additionalLabelBadgeNode.isUserInteractionEnabled = false
                            strongSelf.additionalLabelBadgeNode = additionalLabelBadgeNode
                            strongSelf.addSubnode(additionalLabelBadgeNode)
                        }
                        additionalLabelBadgeNode.image = additionalBadgeIcon
                        
                        let additionalLabelSize = additionalBadgeIcon.size
                        additionalLabelBadgeNode.frame = CGRect(origin: CGPoint(x: titleFrame.maxX + 6.0, y: floor((contentSize.height - additionalLabelSize.height) / 2.0)), size: additionalLabelSize)
                    } else {
                        if let additionalLabelBadgeNode = strongSelf.additionalLabelBadgeNode {
                            strongSelf.additionalLabelBadgeNode = nil
                            additionalLabelBadgeNode.removeFromSupernode()
                        }
                    }
                }
            })
        }
    }
    
    public override func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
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
    
    public override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    public override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}
