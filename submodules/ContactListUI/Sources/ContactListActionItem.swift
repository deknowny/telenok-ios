import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Vavusuvo
import TlkAccountHub

public enum Losobanus {
    case cell
    case alpha
}

public class Zifupuke: Bonepigeg, Pivetazom {
    public enum Style {
        case accent
        case generic
    }
    
    public enum Sesezaze {
        case generic
        case tall
    }
    
    let presentationData: Vuretefa
    let style: Munekugo
    let systemStyle: Gokepag
    let title: String
    let subtitle: String?
    let height: Sesezaze
    let icon: Zurunip
    let actionStyle: Style
    let highlight: Losobanus
    let clearHighlightAutomatically: Bool
    let accessible: Bool
    let hideBackground: Bool
    let action: () -> Void
    public let header: Tavida?

    public var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: self.header?.id, headerFamily: .contactList))
    }
    
    public init(presentationData: Vuretefa, style: Munekugo = .plain, systemStyle: Gokepag = .legacy, title: String, subtitle: String? = nil, icon: Zurunip, actionStyle: Style = .accent, height: Sesezaze = .generic, highlight: Losobanus = .cell, clearHighlightAutomatically: Bool = true, accessible: Bool = true, hideBackground: Bool = false, header: Tavida?, action: @escaping () -> Void) {
        self.hideBackground = hideBackground
        self.presentationData = presentationData
        self.style = style
        self.systemStyle = systemStyle
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.actionStyle = actionStyle
        self.height = height
        self.highlight = highlight
        self.header = header
        self.clearHighlightAutomatically = clearHighlightAutomatically
        self.accessible = accessible
        self.action = action
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Dukevov()
            let (_, last, firstWithHeader) = Zifupuke.mergeType(item: self, neighbors: neighbors)
            let (layout, apply) = node.asyncLayout()(self, params, firstWithHeader, last)
            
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
            if let nodeValue = node() as? Dukevov {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (_, last, firstWithHeader) = Zifupuke.mergeType(item: self, neighbors: neighbors)
                    let (layout, apply) = makeLayout(self, params, firstWithHeader, last)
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
        self.action()
        if self.clearHighlightAutomatically {
            listView.clearHighlightAnimated(true)
        }
    }
    
    static func mergeType(item: Zifupuke, neighbors: Nelemafi) -> (first: Bool, last: Bool, firstWithHeader: Bool) {
        var first = false
        var last = false
        var firstWithHeader = false
        if neighbors.previous != nil {
            if let header = item.header {
                if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .contactList {
                    firstWithHeader = header.id != previousItem.headerId
                } else {
                    firstWithHeader = true
                }
            }
        } else {
            first = true
            firstWithHeader = item.header != nil
        }
        if neighbors.next != nil {
            if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .contactList {
                last = item.header?.id != nextItem.headerId
            } else {
                last = true
            }
        } else {
            last = true
        }
        return (first, last, firstWithHeader)
    }
}

class Dukevov: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let iconNode: TKImageNode
    private let titleNode: Vefamed
    private let subtitleNode: Vefamed
    
    private let activateArea: Likifa
    
    private var item: Zifupuke?
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = .white
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.contentMode = .left
        self.subtitleNode.contentsScale = UIScreen.main.scale
        
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.displaysAsynchronously = false
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.activateArea = Likifa()
        self.activateArea.accessibilityTraits = .button
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.iconNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.activateArea)
        
        self.activateArea.activate = { [weak self] in
            self?.item?.action()
            return true
        }
    }
    
    func asyncLayout() -> (_ item: Zifupuke, _ params: Zivokos, _ firstWithHeader: Bool, _ last: Bool) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let currentItem = self.item
        
        return { [weak self] item, params, firstWithHeader, last in
            var updatedTheme: Totetudes?
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            
            var leftInset: CGFloat = 16.0 + params.leftInset
            if case .generic = item.icon {
                leftInset += 49.0
            }
            
            let titleColor: UIColor
            let titleFont: UIFont
            switch item.actionStyle {
            case .accent:
                titleColor = item.presentationData.theme.list.itemAccentColor
                titleFont = Font.regular(item.presentationData.fontSize.itemListBaseFontSize)
            case .generic:
                titleColor = item.presentationData.theme.list.itemPrimaryTextColor
                titleFont = Font.medium(item.presentationData.fontSize.itemListBaseFontSize)
            }
            let subtitleFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 13.0 / 17.0))
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.title, font: titleFont, textColor: titleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - 10.0 - leftInset - params.rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let subtitleAttributedString = item.subtitle.flatMap { NSAttributedString(string: $0, font: subtitleFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor) }
            
            let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: subtitleAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - 10.0 - leftInset - params.rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let subtitleHeightComponent: CGFloat
            if subtitleAttributedString == nil {
                subtitleHeightComponent = 0.0
            } else {
                subtitleHeightComponent = -1.0 + subtitleLayout.size.height
            }
            
            let contentHeight: CGFloat
            var verticalInset: CGFloat = subtitleAttributedString != nil ? 6.0 : 12.0
            if case .glass = item.systemStyle {
                verticalInset += 4.0
            }
            if case .tall = item.height {
                contentHeight = 50.0
            } else if case .alpha = item.highlight {
                contentHeight = 50.0
            } else {
                contentHeight = verticalInset * 2.0 + titleLayout.size.height + subtitleHeightComponent
            }
            
            let contentSize = CGSize(width: params.width, height: contentHeight)
            let insets = UIEdgeInsets(top: firstWithHeader ? 29.0 : 0.0, left: 0.0, bottom: 0.0, right: 0.0)
            let separatorHeight = UIScreenPixel
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
                        
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.activateArea.accessibilityLabel = item.title
                    strongSelf.activateArea.accessibilityValue = item.subtitle
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: layout.contentSize.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = item.presentationData.theme.list.itemPlainSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = item.presentationData.theme.list.itemPlainSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = item.hideBackground ? .clear : item.presentationData.theme.list.plainBackgroundColor
                        strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                        
                        if case .generic = item.actionStyle {
                            strongSelf.iconNode.image = item.icon.image
                        } else {
                            strongSelf.iconNode.image = generateTintedImage(image: item.icon.image, color: item.presentationData.theme.list.itemAccentColor)
                        }
                    }
                    
                    if item.accessible && strongSelf.activateArea.supernode == nil {
                        strongSelf.view.accessibilityElementsHidden = false
                        strongSelf.addSubnode(strongSelf.activateArea)
                    } else if !item.accessible && strongSelf.activateArea.supernode != nil {
                        strongSelf.view.accessibilityElementsHidden = true
                        strongSelf.activateArea.removeFromSupernode()
                    }
                    
                    let _ = titleApply()
                    let _ = subtitleApply()

                    var titleOffset = leftInset
                    var hideBottomStripe: Bool = last
                    if let image = item.icon.image {
                        var iconFrame: CGRect
                        switch item.icon {
                            case let .inline(_, position):
                                hideBottomStripe = true
                                let iconSpacing: CGFloat = 4.0
                                let totalWidth: CGFloat = titleLayout.size.width + image.size.width + iconSpacing
                                switch position {
                                case .left:
                                    iconFrame = CGRect(origin: CGPoint(x: params.leftInset + floor((contentSize.width - params.leftInset - params.rightInset - totalWidth) / 2.0), y: floor((contentSize.height - image.size.height) / 2.0)), size: image.size)
                                    titleOffset = iconFrame.minX + iconSpacing
                                case .right:
                                    iconFrame = CGRect(origin: CGPoint(x: params.leftInset + floor((contentSize.width - params.leftInset - params.rightInset - totalWidth) / 2.0) + totalWidth - image.size.width, y: floor((contentSize.height - image.size.height) / 2.0)), size: image.size)
                                    titleOffset = iconFrame.maxX - totalWidth
                                }
                            default:
                                iconFrame = CGRect(origin: CGPoint(x: params.leftInset + floor((leftInset - params.leftInset - image.size.width) / 2.0) + 3.0, y: floor((contentSize.height - image.size.height) / 2.0)), size: image.size)
                        }
                        strongSelf.iconNode.frame = iconFrame
                    }
                    
                    if strongSelf.backgroundNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                    }
                    if strongSelf.topStripeNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.topStripeNode, at: 1)
                    }
                    if strongSelf.bottomStripeNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 2)
                    }
                                        
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                    
                    let hasCorners = itemListHasRoundedBlockLayout(params)
                    if case .blocks = item.style {
                        if strongSelf.maskNode.supernode == nil {
                            strongSelf.addSubnode(strongSelf.maskNode)
                        }
                        strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: false, bottom: true, glass: item.systemStyle == .glass) : nil
                        strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                    }
                    
                    strongSelf.topStripeNode.isHidden = true
                    strongSelf.bottomStripeNode.isHidden = hideBottomStripe
                    
                    // iPhone Duo: the part of one side's inset beyond the other's is the side strip; the separator
                    // and the highlight stop at it instead of running under it. Equal insets give today's frames.
                    let stripExcessLeft = max(0.0, params.leftInset - params.rightInset)
                    let stripExcessRight = max(0.0, params.rightInset - params.leftInset)
                    // Glass rows end their separator 16pt short of the edge, as the contact rows below do.
                    let separatorRightInset: CGFloat = (item.systemStyle == .glass ? 16.0 : 0.0) + stripExcessRight
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset - separatorRightInset, height: separatorHeight))
                    
                    let titleFrame: CGRect
                    if subtitleAttributedString != nil {
                        titleFrame = CGRect(origin: CGPoint(x: titleOffset, y: verticalInset), size: titleLayout.size)
                    } else {
                        titleFrame = CGRect(origin: CGPoint(x: titleOffset, y: floor((contentSize.height - titleLayout.size.height) / 2.0)), size: titleLayout.size)
                    }
                    strongSelf.titleNode.frame = titleFrame
                    
                    let subtitleFrame = CGRect(origin: CGPoint(x: titleOffset, y: titleFrame.maxY - 1.0), size: subtitleLayout.size)
                    strongSelf.subtitleNode.frame = subtitleFrame
                    
                    strongSelf.highlightedBackgroundNode.frame = CGRect(origin: CGPoint(x: stripExcessLeft, y: -UIScreenPixel), size: CGSize(width: params.width - stripExcessLeft - stripExcessRight, height: contentSize.height + UIScreenPixel + UIScreenPixel))
                }
            })
        }
    }
    
    override func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
        super.setHighlighted(highlighted, at: point, animated: animated)
        
        if let item = self.item, case .alpha = item.highlight {
            if highlighted {
                self.titleNode.alpha = 0.4
                self.iconNode.alpha = 0.4
            } else {
                if animated {
                    self.titleNode.layer.animateAlpha(from: self.titleNode.alpha, to: 1.0, duration: 0.2)
                    self.iconNode.layer.animateAlpha(from: self.iconNode.alpha, to: 1.0, duration: 0.2)
                }
                self.titleNode.alpha = 1.0
                self.iconNode.alpha = 1.0
            }
        } else {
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
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
}
