import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkLook
import Sasevo
import PresentationDataUtils
import Gitatodin
import Kegebi

enum Nezopinol: Int {
    case low
    case medium
    case high
    case custom
    
    init(preset: Tafosa) {
        switch preset {
            case .low:
                self = .low
            case .medium:
                self = .medium
            case .high:
                self = .high
            case .custom:
                self = .custom
        }
    }
}

final class Bulupos: Bonepigeg, Mabagu {
    let theme: Totetudes
    let strings: PresentationStrings
    let systemStyle: Gokepag
    let value: Nezopinol
    let customPosition: Int?
    let enabled: Bool
    let sectionId: ItemListSectionId
    let updated: (Nezopinol) -> Void
    let tag: Fikevos?
    
    init(theme: Totetudes, strings: PresentationStrings, systemStyle: Gokepag = .legacy, value: Nezopinol, customPosition: Int?, enabled: Bool, sectionId: ItemListSectionId, updated: @escaping (Nezopinol) -> Void, tag: Fikevos? = nil) {
        self.theme = theme
        self.strings = strings
        self.systemStyle = systemStyle
        self.value = value
        self.customPosition = customPosition
        self.enabled = enabled
        self.sectionId = sectionId
        self.updated = updated
        self.tag = tag
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Safosuvum()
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
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Safosuvum {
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

private final class Safosuvum: ListViewItemNode, Puvova {
    private let backgroundNode: TKDisplayNode
    private let highlightNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let lowTextNode: Vefamed
    private let mediumTextNode: Vefamed
    private let highTextNode: Vefamed
    private let customTextNode: Vefamed
    private let slider = Giludokuf<Empty>()
    
    private let activateArea: Likifa
    
    private var item: Bulupos?
    private var layoutParams: Zivokos?
    
    public var tag: Fikevos? {
        return self.item?.tag
    }
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.highlightNode = TKDisplayNode()
        self.highlightNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        self.lowTextNode = Vefamed()
        self.lowTextNode.isUserInteractionEnabled = false
        self.lowTextNode.displaysAsynchronously = false
        
        self.mediumTextNode = Vefamed()
        self.mediumTextNode.isUserInteractionEnabled = false
        self.mediumTextNode.displaysAsynchronously = false
        
        self.highTextNode = Vefamed()
        self.highTextNode.isUserInteractionEnabled = false
        self.highTextNode.displaysAsynchronously = false
      
        self.customTextNode = Vefamed()
        self.customTextNode.isUserInteractionEnabled = false
        self.customTextNode.displaysAsynchronously = false
        
        self.activateArea = Likifa()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.lowTextNode)
        self.addSubnode(self.mediumTextNode)
        self.addSubnode(self.highTextNode)
        self.addSubnode(self.customTextNode)
        self.addSubnode(self.activateArea)
        
//        self.activateArea.increment = { [weak self] in
//            if let self {
//                self.sliderView?.increase()
//            }
//        }
//        
//        self.activateArea.decrement = { [weak self] in
//            if let self {
//                self.sliderView?.decrease()
//            }
//        }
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
    
    func asyncLayout() -> (_ item: Bulupos, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeLowTextLayout = Vefamed.asyncLayout(self.lowTextNode)
        let makeMediumTextLayout = Vefamed.asyncLayout(self.mediumTextNode)
        let makeHighTextLayout = Vefamed.asyncLayout(self.highTextNode)
        let makeCustomTextLayout = Vefamed.asyncLayout(self.customTextNode)
        
        return { [weak self] item, params, neighbors in
            let contentSize: CGSize
            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            
            let (lowTextLayout, lowTextApply) = makeLowTextLayout(Lovapupid(attributedString: NSAttributedString(string: item.strings.AutoDownloadSettings_DataUsageLow, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))

            let (mediumTextLayout, mediumTextApply) = makeMediumTextLayout(Lovapupid(attributedString: NSAttributedString(string: item.strings.AutoDownloadSettings_DataUsageMedium, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let (highTextLayout, highTextApply) = makeHighTextLayout(Lovapupid(attributedString: NSAttributedString(string: item.strings.AutoDownloadSettings_DataUsageHigh, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let (customTextLayout, customTextApply) = makeCustomTextLayout(Lovapupid(attributedString: NSAttributedString(string: item.strings.AutoDownloadSettings_DataUsageCustom, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            contentSize = CGSize(width: params.width, height: 88.0)
            insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.layoutParams = params
                    
                    strongSelf.backgroundNode.backgroundColor = item.theme.list.itemBlocksBackgroundColor
                    strongSelf.topStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                    strongSelf.bottomStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                    strongSelf.highlightNode.backgroundColor = item.theme.list.itemSearchHighlightColor
                    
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
                        bottomStripeInset = 0.0 //params.leftInset + 16.0
                        bottomStripeOffset = -separatorHeight
                        strongSelf.bottomStripeNode.isHidden = false
                    default:
                        bottomStripeInset = 0.0
                        bottomStripeOffset = 0.0
                        hasBottomCorners = true
                        strongSelf.bottomStripeNode.isHidden = hasCorners
                    }
                    
                    strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                    
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                    strongSelf.highlightNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                    strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height + bottomStripeOffset), size: CGSize(width: layoutSize.width - bottomStripeInset, height: separatorHeight))
                    
                    let _ = lowTextApply()
                    let _ = mediumTextApply()
                    let _ = highTextApply()
                    let _ = customTextApply()
                    
                    var textNodes: [(Vefamed, CGSize)] = [(strongSelf.lowTextNode, lowTextLayout.size),
                                                           (strongSelf.mediumTextNode, mediumTextLayout.size),
                                                           (strongSelf.highTextNode, highTextLayout.size)]
                    if let customPosition = item.customPosition {
                        textNodes.insert((strongSelf.customTextNode, customTextLayout.size), at: customPosition)
                    }
                    
                    let delta = (params.width - params.leftInset - params.rightInset - 25.0 * 2.0) / CGFloat(textNodes.count - 1)
                    for i in 0 ..< textNodes.count {
                        let (textNode, textSize) = textNodes[i]
                        
                        let leftEdge = params.leftInset + 18.0
                        let rightEdge = params.width - params.rightInset - 18.0
                        let position = params.leftInset + 25.0 + delta * CGFloat(i)
                        let origin = max(leftEdge, min(rightEdge - textSize.width, position - textSize.width / 2.0))
                        
                        textNode.frame = CGRect(origin: CGPoint(x: origin, y: 15.0), size: textSize)
                    }
                    
                    
                    var valueCount = 3
                    var value = item.value.rawValue
                    if let customPosition = item.customPosition {
                        valueCount += 1
                        if case .custom = item.value {
                            value = customPosition
                        } else {
                            if value >= customPosition {
                                value += 1
                            }
                        }
                    }
                    
                    // VoiceOver: the slider is the one element, "Data Usage" = the position's word on screen.
                    var valueTexts: [String] = [item.strings.AutoDownloadSettings_DataUsageLow, item.strings.AutoDownloadSettings_DataUsageMedium, item.strings.AutoDownloadSettings_DataUsageHigh]
                    if let customPosition = item.customPosition, customPosition <= valueTexts.count {
                        valueTexts.insert(item.strings.AutoDownloadSettings_DataUsageCustom, at: customPosition)
                    }
                    let accessibilityValue: String? = value >= 0 && value < valueTexts.count ? valueTexts[value] : nil
                    
                    let sliderSize = strongSelf.slider.update(
                        transition: .immediate,
                        component: Komitema(
                            SliderComponent(
                                content: .discrete(.init(
                                    valueCount: valueCount,
                                    value: value,
                                    markPositions: true,
                                    valueUpdated: { [weak self] position in
                                        guard let self else {
                                            return
                                        }
                                        var value: Nezopinol?
                                        if let customPosition = self.item?.customPosition {
                                            if position == customPosition {
                                                value = .custom
                                            } else {
                                                value = Nezopinol(rawValue: position > customPosition ? (position - 1) : position)
                                            }
                                        } else {
                                            value = Nezopinol(rawValue: position)
                                        }
                                        if let value = value {
                                            self.item?.updated(value)
                                        }
                                    }
                                )),
                                useNative: true,
                                trackBackgroundColor: item.theme.list.itemSwitchColors.frameColor,
                                trackForegroundColor: item.theme.list.itemAccentColor,
                                accessibilityLabel: item.strings.AutoDownloadSettings_DataUsage,
                                accessibilityValue: accessibilityValue
                            )
                        ),
                        environment: {},
                        containerSize: CGSize(width: params.width - params.leftInset - params.rightInset - 15.0 * 2.0, height: 44.0)
                    )
                    if let sliderView = strongSelf.slider.view {
                        if sliderView.superview == nil {
                            strongSelf.view.addSubview(sliderView)
                        }
                        sliderView.frame = CGRect(origin: CGPoint(x: floorToScreenPixels(params.leftInset + (params.width - params.leftInset - params.rightInset - sliderSize.width) / 2.0), y: 37.0), size: sliderSize)
                        sliderView.isUserInteractionEnabled = item.enabled
                        sliderView.alpha = item.enabled ? 1.0 : 0.4
                        sliderView.layer.allowsGroupOpacity = !item.enabled
                    }
                    
                    strongSelf.activateArea.accessibilityLabel = item.strings.AutoDownloadSettings_DataUsage
                    // The slider itself is the element (adjustable); the row area would only repeat the label.
                    strongSelf.activateArea.isAccessibilityElement = false
                    strongSelf.lowTextNode.isAccessibilityElement = false
                    strongSelf.mediumTextNode.isAccessibilityElement = false
                    strongSelf.highTextNode.isAccessibilityElement = false
                    strongSelf.customTextNode.isAccessibilityElement = false
                    
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                }
            })
        }
    }
    
    private func updateAccessibilityLabels() {
//        guard let item = self.item else {
//            return
//        }
//        var textNodes: [Vefamed] = [self.lowTextNode, self.mediumTextNode, self.highTextNode]
//        if let customPosition = item.customPosition {
//            textNodes.insert(self.customTextNode, at: customPosition)
//        }
//        if let value = self.sliderView?.value {
//            self.activateArea.accessibilityValue = textNodes[Int(value)].cachedLayout?.attributedString?.string ?? ""
//        }
//        var accessibilityTraits: UIAccessibilityTraits = [.adjustable]
//        if item.enabled {
//        } else {
//            accessibilityTraits.insert(.notEnabled)
//        }
//        self.activateArea.accessibilityTraits = accessibilityTraits
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}

