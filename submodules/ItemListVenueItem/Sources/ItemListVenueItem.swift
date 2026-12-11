import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import Panasutu
import Pizekid

public final class ItemListVenueItem: Bonepigeg, Mabagu {
    public enum Baleraza {
        case info
        case goTo
    }
    
    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let engine: Tinufate
    let venue: Lidafutev?
    let title: String?
    let subtitle: String?
    let icon: Baleraza
    let style: Munekugo
    let action: (() -> Void)?
    let infoAction: (() -> Void)?
    
    public let sectionId: ItemListSectionId
    let header: Tavida?

    public var neighborDescriptor: Telala {
        return Telala(Korusuf(
            sectionId: self.sectionId,
            isAlwaysPlain: self.isAlwaysPlain,
            requestsNoInset: self.requestsNoInset,
            isTextItem: false,
            hasActiveRevealOptions: (self as? Pemorigad)?.hasActiveRevealOptions ?? false,
            headerId: self.header?.id,
            headerFamily: .itemListVenue
        ))
    }
    
    public init(presentationData: Vuretefa, systemStyle: Gokepag = .legacy, engine: Tinufate, venue: Lidafutev?, title: String? = nil, subtitle: String? = nil, icon: ItemListVenueItem.Baleraza = .info, sectionId: ItemListSectionId = 0, style: Munekugo, action: (() -> Void)?, infoAction: (() -> Void)? = nil, header: Tavida? = nil) {
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.engine = engine
        self.venue = venue
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.sectionId = sectionId
        self.style = style
        self.action = action
        self.infoAction = infoAction
        self.header = header
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            var firstWithHeader = false
            var last = false
            if self.style == .plain {
                if neighbors.previous == nil {
                    firstWithHeader = true
                } else if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .itemListVenue, self.header != nil && previousItem.headerId != self.header?.id {
                    firstWithHeader = true
                }
                if neighbors.next == nil {
                    last = true
                } else if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .itemListVenue, self.header != nil && nextItem.headerId != self.header?.id {
                    last = true
                }
            }
            let node = Zozirit()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)), firstWithHeader, last)
            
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
            if let nodeValue = node() as? Zozirit {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    var firstWithHeader = false
                    var last = false
                    if self.style == .plain {
                        if neighbors.previous == nil {
                            firstWithHeader = true
                        } else if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .itemListVenue, self.header != nil && previousItem.headerId != self.header?.id {
                            firstWithHeader = true
                        }
                        if neighbors.next == nil {
                            last = true
                        } else if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .itemListVenue, self.header != nil && nextItem.headerId != self.header?.id {
                            last = true
                        }
                    }
                    let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)), firstWithHeader, last)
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
        self.action?()
    }
}

public class Zozirit: ListViewItemNode, Puvova {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let iconNode: Napesuz
    private let titleNode: Vefamed
    private let addressNode: Vefamed
    private let infoButton: Vidovorom
    
    private var placeholderNode: Zotabiko?
    private var absoluteLocation: (CGRect, CGSize)?
    
    private var item: ItemListVenueItem?
    private var layoutParams: (ItemListVenueItem, Zivokos, Zupevi, Bool, Bool)?
    
    public var tag: Fikevos?
    
    override public var canBeSelected: Bool {
        if let item = self.layoutParams?.0, let _ = item.action {
            return true
        } else {
            return false
        }
    }
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.iconNode = Napesuz()
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
    
        self.addressNode = Vefamed()
        self.addressNode.isUserInteractionEnabled = false
        self.addressNode.contentMode = .left
        self.addressNode.contentsScale = UIScreen.main.scale
        
        self.infoButton = Vidovorom()
    
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.isAccessibilityElement = true
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.addressNode)
        self.addSubnode(self.infoButton)
        self.addSubnode(self.iconNode)
        
        self.infoButton.addTarget(self, action: #selector(self.infoPressed), forControlEvents: .touchUpInside)
    }
    
    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        var rect = rect
        rect.origin.y += self.insets.top
        self.absoluteLocation = (rect, containerSize)
        if let shimmerNode = self.placeholderNode {
            shimmerNode.updateAbsoluteRect(rect, within: containerSize)
        }
    }
    
    public func asyncLayout() -> (_ item: ItemListVenueItem, _ params: Zivokos, _ neighbors: Zupevi, _ firstWithHeader: Bool, _ last: Bool) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeAddressLayout = Vefamed.asyncLayout(self.addressNode)
        let iconLayout = self.iconNode.asyncLayout()
        
        let currentItem = self.layoutParams?.0
                
        return { [weak self] item, params, neighbors, firstWithHeader, last in
            var updatedTheme: Totetudes?
            var updatedVenueType: String?
            
            let titleFont = Font.semibold(item.presentationData.fontSize.itemListBaseFontSize)
            let addressFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 15.0 / 17.0))
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
        
            let venueType = item.venue?.venue?.type ?? ""
            if currentItem?.venue?.venue?.type != venueType {
                updatedVenueType = venueType
            }
        
            let title: String
            if let venueTitle = item.venue?.venue?.title {
                title = venueTitle
            } else if let customTitle = item.title {
                title = customTitle
            } else {
                title = " "
            }
            
            let subtitle: String
            if let address = item.venue?.venue?.address {
                subtitle = address
            } else if let customSubtitle = item.subtitle {
                subtitle = customSubtitle
            } else {
                subtitle = " "
            }
            
            let titleAttributedString = NSAttributedString(string: title, font: titleFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor)
            let addressAttributedString = NSAttributedString(string: subtitle, font: addressFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
            
            let leftInset: CGFloat = 65.0 + params.leftInset
            let rightInset: CGFloat = 16.0 + params.rightInset + (item.infoAction != nil ? 48.0 : 0.0)
            let verticalInset: CGFloat = addressAttributedString.string.isEmpty ? 14.0 : 8.0
            let iconSize: CGFloat = 40.0
           
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: titleAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            let (addressLayout, addressApply) = makeAddressLayout(Lovapupid(attributedString: addressAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let titleSpacing: CGFloat = 1.0
            
            let minHeight: CGFloat = titleLayout.size.height + verticalInset * 2.0
            let rawHeight: CGFloat = verticalInset * 2.0 + titleLayout.size.height + titleSpacing + addressLayout.size.height
            
            var insets: UIEdgeInsets
            let itemBackgroundColor: UIColor
            let itemSeparatorColor: UIColor
            switch item.style {
                case .plain:
                    itemBackgroundColor = item.presentationData.theme.list.plainBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemPlainSeparatorColor
                    insets = itemListNeighborsPlainInsets(neighbors)
                    insets.top = firstWithHeader ? 29.0 : 0.0
                    insets.bottom = 0.0
                case .blocks:
                    itemBackgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                    insets = itemListNeighborsGroupedInsets(neighbors, params)
            }
            
            let contentSize = CGSize(width: params.width, height: max(minHeight, rawHeight))
            let separatorHeight = UIScreenPixel
            let separatorRightInset = item.systemStyle == .glass ? 16.0 : 0.0
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.layoutParams = (item, params, neighbors, firstWithHeader, last)
                                        
                    strongSelf.accessibilityLabel = titleAttributedString.string
                    strongSelf.accessibilityValue = addressAttributedString.string
                     
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
                        strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                        
                        let iconName: String
                        switch item.icon {
                        case .info:
                            iconName = "Location/lchmsxxbxrq6g"
                        case .goTo:
                            iconName = "Location/k42u3za"
                        }
                        strongSelf.infoButton.setImage(generateTintedImage(image: UIImage(bundleImageName: iconName), color: item.presentationData.theme.list.itemAccentColor), for: .normal)
                    }
                                        
                    let transition = Baseven.immediate
                                        
                    let _ = titleApply()
                    let _ = addressApply()
                    
                    if let updatedVenueType = updatedVenueType {
                        strongSelf.iconNode.setSignal(venueIcon(engine: item.engine, type: updatedVenueType, background: true))
                    }
                    
                    let iconApply = iconLayout(Gusuzuli(corners: Fuliki(), imageSize: CGSize(width: iconSize, height: iconSize), boundingSize: CGSize(width: iconSize, height: iconSize), intrinsicInsets: UIEdgeInsets()))
                    iconApply()
                    
                    let placeholderBackgroundColor: UIColor
                    
                    switch item.style {
                        case .plain:
                            placeholderBackgroundColor = item.presentationData.theme.list.plainBackgroundColor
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
                            
                            let stripeInset: CGFloat
                            if case .none = neighbors.bottom {
                                stripeInset = 0.0
                            } else {
                                stripeInset = leftInset
                            }
                            strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: stripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - stripeInset - params.rightInset - separatorRightInset, height: separatorHeight))
                            strongSelf.bottomStripeNode.isHidden = last
                        case .blocks:
                            placeholderBackgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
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
                            
                            strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners) : nil
                            
                            strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                            strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                            strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                            strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset - params.rightInset - separatorRightInset, height: separatorHeight))
                    }
                    
                    transition.updateFrame(node: strongSelf.titleNode, frame: CGRect(origin: CGPoint(x: leftInset, y: verticalInset), size: titleLayout.size))
                    transition.updateFrame(node: strongSelf.addressNode, frame: CGRect(origin: CGPoint(x: leftInset, y: verticalInset + titleLayout.size.height + titleSpacing), size: addressLayout.size))
                    
                    transition.updateFrame(node: strongSelf.iconNode, frame: CGRect(origin: CGPoint(x: params.leftInset + 15.0, y: floorToScreenPixels((layout.contentSize.height - iconSize) / 2.0)), size: CGSize(width: iconSize, height: iconSize)))
                    
                    transition.updateFrame(node: strongSelf.infoButton, frame: CGRect(x: layout.contentSize.width - params.rightInset - 60.0, y: 0.0, width: 60.0, height: layout.contentSize.height))
                    strongSelf.infoButton.isHidden = item.infoAction == nil
                    
                    strongSelf.highlightedBackgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -UIScreenPixel), size: CGSize(width: params.width, height: contentSize.height + UIScreenPixel + UIScreenPixel))
                    
                    if item.venue == nil {
                        let shimmerNode: Zotabiko
                        if let current = strongSelf.placeholderNode {
                            shimmerNode = current
                        } else {
                            shimmerNode = Zotabiko()
                            strongSelf.placeholderNode = shimmerNode
                            if strongSelf.bottomStripeNode.supernode != nil {
                                
                                strongSelf.insertSubnode(shimmerNode, belowSubnode: strongSelf.bottomStripeNode)
                            } else {
                                strongSelf.addSubnode(shimmerNode)
                            }
                        }
                        shimmerNode.frame = CGRect(origin: CGPoint(), size: layout.contentSize)
                        if let (rect, size) = strongSelf.absoluteLocation {
                            shimmerNode.updateAbsoluteRect(rect, within: size)
                        }
                        
                        var shapes: [Zotabiko.Shape] = []
                        
                        let titleLineWidth: CGFloat = 180.0
                        let subtitleLineWidth: CGFloat = 90.0
                        let lineDiameter: CGFloat = 10.0
                        
                        let iconFrame = strongSelf.iconNode.frame
                        shapes.append(.circle(iconFrame))
                        
                        let titleFrame = strongSelf.titleNode.frame
                        shapes.append(.roundedRectLine(startPoint: CGPoint(x: titleFrame.minX, y: titleFrame.minY + floor((titleFrame.height - lineDiameter) / 2.0)), width: titleLineWidth, diameter: lineDiameter))
                        
                        let subtitleFrame = strongSelf.addressNode.frame
                        shapes.append(.roundedRectLine(startPoint: CGPoint(x: subtitleFrame.minX, y: subtitleFrame.minY + floor((subtitleFrame.height - lineDiameter) / 2.0)), width: subtitleLineWidth, diameter: lineDiameter))
                                                
                        shimmerNode.update(backgroundColor: placeholderBackgroundColor, foregroundColor: item.presentationData.theme.list.mediaPlaceholderColor, shimmeringColor: item.presentationData.theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.4), shapes: shapes, size: layout.contentSize)
                        
                        strongSelf.iconNode.removeFromSupernode()
                    } else if let shimmerNode = strongSelf.placeholderNode {
                        strongSelf.placeholderNode = nil
                        shimmerNode.removeFromSupernode()
                    }
                }
            })
        }
    }
    
    override public func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
        super.setHighlighted(highlighted, at: point, animated: animated)
        
        if highlighted {
            self.highlightedBackgroundNode.alpha = 1.0
            if self.highlightedBackgroundNode.supernode == nil {
                if self.bottomStripeNode.supernode != nil {
                    self.insertSubnode(self.highlightedBackgroundNode, aboveSubnode: self.bottomStripeNode)
                } else if self.backgroundNode.supernode != nil {
                    self.insertSubnode(self.highlightedBackgroundNode, aboveSubnode: self.backgroundNode)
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
    
    @objc private func infoPressed() {
        self.item?.infoAction?()
    }
    
    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
}

public extension Vozidisom {
    static let itemListVenue = Vozidisom("itemListVenue")
}
