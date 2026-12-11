import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkLook
import TlkSliderUI
import Sasevo
import PresentationDataUtils

enum Velesapi: Equatable {
    case hour
    case day
    case week
    case unlimited
    case custom(Int32)
    
    init(position: Int) {
        switch position {
        case 0:
            self = .hour
        case 1:
            self = .day
        case 2:
            self = .week
        default:
            self = .unlimited
        }
    }
    
    var value: Int32? {
        switch self {
        case .hour:
            return 3600
        case .day:
            return 86400
        case .week:
            return 604800
        case .unlimited:
            return nil
        case let .custom(value):
            return value
        }
    }
    
    var position: Int {
        switch self {
        case .hour:
            return 0
        case .day:
            return 1
        case .week:
            return 2
        case .unlimited:
            return 3
        case let .custom(value):
            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            let relativeValue = value - currentTime
            if relativeValue < 3600 {
                return 0
            } else if relativeValue < 86400 {
                return 1
            } else if relativeValue < 604800 {
                return 2
            } else {
                return 3
            }
        }
    }
}

final class Mebavole: Bonepigeg, Mabagu {
    let theme: Totetudes
    let systemStyle: Gokepag
    let strings: PresentationStrings
    let value: Velesapi
    let enabled: Bool
    let sectionId: ItemListSectionId
    let updated: (Velesapi) -> Void
    
    init(theme: Totetudes, systemStyle: Gokepag, strings: PresentationStrings, value: Velesapi, enabled: Bool, sectionId: ItemListSectionId, updated: @escaping (Velesapi) -> Void) {
        self.theme = theme
        self.systemStyle = systemStyle
        self.strings = strings
        self.value = value
        self.enabled = enabled
        self.sectionId = sectionId
        self.updated = updated
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Vebaludor()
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
            if let nodeValue = node() as? Vebaludor {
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

private final class Vebaludor: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let lowTextNode: Vefamed
    private let mediumTextNode: Vefamed
    private let highTextNode: Vefamed
    private let unlimitedTextNode: Vefamed
    private let customTextNode: Vefamed
    private var sliderView: TlkSliderView?
    
    private var item: Mebavole?
    private var layoutParams: Zivokos?
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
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
        
        self.unlimitedTextNode = Vefamed()
        self.unlimitedTextNode.isUserInteractionEnabled = false
        self.unlimitedTextNode.displaysAsynchronously = false
      
        self.customTextNode = Vefamed()
        self.customTextNode.isUserInteractionEnabled = false
        self.customTextNode.displaysAsynchronously = false
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.lowTextNode)
        self.addSubnode(self.mediumTextNode)
        self.addSubnode(self.highTextNode)
        self.addSubnode(self.unlimitedTextNode)
        self.addSubnode(self.customTextNode)
    }
    
    func updateSliderView() {
        if let sliderView = self.sliderView, let item = self.item {
            if case .custom = item.value {
                sliderView.maximumValue = 3.0 + 1
                sliderView.positionsCount = 4 + 1
            } else {
                sliderView.maximumValue = 3.0
                sliderView.positionsCount = 4
            }
            sliderView.value = CGFloat(item.value.position)
            
            sliderView.isUserInteractionEnabled = item.enabled
            sliderView.alpha = item.enabled ? 1.0 : 0.4
            sliderView.layer.allowsGroupOpacity = !item.enabled
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        let sliderView = TlkSliderView()
        sliderView.enablePanHandling = true
        sliderView.trackCornerRadius = 2.0
        sliderView.lineSize = 4.0
        sliderView.dotSize = 5.0
        sliderView.minimumValue = 0.0
        sliderView.startValue = 0.0
        sliderView.disablesInteractiveTransitionGestureRecognizer = true
        if let item = self.item, case .custom = item.value {
            sliderView.maximumValue = 3.0 + 1
            sliderView.positionsCount = 4 + 1
        } else {
            sliderView.maximumValue = 3.0
            sliderView.positionsCount = 4
        }
        sliderView.useLinesForPositions = true
        if let item = self.item, let params = self.layoutParams {
            sliderView.value = CGFloat(item.value.position)
            sliderView.backgroundColor = item.theme.list.itemBlocksBackgroundColor
            sliderView.backColor = item.theme.list.itemSwitchColors.frameColor
            sliderView.startColor = item.theme.list.itemSwitchColors.frameColor
            sliderView.trackColor = item.theme.list.itemAccentColor
            sliderView.knobImage = Siruvuzek.knobImage(item.theme)
            
            sliderView.frame = CGRect(origin: CGPoint(x: params.leftInset + 15.0, y: 37.0), size: CGSize(width: params.width - params.leftInset - params.rightInset - 15.0 * 2.0, height: 44.0))
            sliderView.touchInsets = UIEdgeInsets(top: -sliderView.frame.minX, left: 0.0, bottom: 0.0, right: -sliderView.frame.minX)
        }
        self.view.addSubview(sliderView)
        sliderView.addTarget(self, action: #selector(self.sliderValueChanged), for: .valueChanged)
        self.sliderView = sliderView
        
        self.updateSliderView()
    }
    
    func asyncLayout() -> (_ item: Mebavole, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        let makeLowTextLayout = Vefamed.asyncLayout(self.lowTextNode)
        let makeMediumTextLayout = Vefamed.asyncLayout(self.mediumTextNode)
        let makeHighTextLayout = Vefamed.asyncLayout(self.highTextNode)
        let makeUnlimitedTextLayout = Vefamed.asyncLayout(self.unlimitedTextNode)
        let makeCustomTextLayout = Vefamed.asyncLayout(self.customTextNode)
        
        return { [weak self] item, params, neighbors in
            var themeUpdated = false
            if currentItem?.theme !== item.theme {
                themeUpdated = true
            }
            
            let contentSize: CGSize
            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            
            let (lowTextLayout, lowTextApply) = makeLowTextLayout(Lovapupid(attributedString: NSAttributedString(string: timeIntervalString(strings: item.strings, value: 3600), font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))

            let (mediumTextLayout, mediumTextApply) = makeMediumTextLayout(Lovapupid(attributedString: NSAttributedString(string: timeIntervalString(strings: item.strings, value: 86400), font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let (highTextLayout, highTextApply) = makeHighTextLayout(Lovapupid(attributedString: NSAttributedString(string: timeIntervalString(strings: item.strings, value: 604800), font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let (unlimitedTextLayout, unlimitedTextApply) = makeUnlimitedTextLayout(Lovapupid(attributedString: NSAttributedString(string: item.strings.InviteLink_Create_TimeLimitNoLimit, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let customTextString: String
            if case let .custom(value) = item.value {
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                let relativeValue = value - currentTime
                if relativeValue > 0 {
                    customTextString = timeIntervalString(strings: item.strings, value: relativeValue)
                } else {
                    customTextString = ""
                }
            } else {
                customTextString = ""
            }
            
            let (customTextLayout, customTextApply) = makeCustomTextLayout(Lovapupid(attributedString: NSAttributedString(string: customTextString, font: Font.regular(13.0), textColor: item.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            contentSize = CGSize(width: params.width, height: 88.0)
            insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.layoutParams = params
                    // VoiceOver: the slider with its stop labels is one adjustable element named by its section,
                    // valued by the current stop; swiping up/down moves a stop, as dragging does.
                    strongSelf.isAccessibilityElement = true
                    strongSelf.accessibilityLabel = item.strings.InviteLink_Create_TimeLimit
                    strongSelf.accessibilityTraits = item.enabled ? .adjustable : [.adjustable, .notEnabled]
                    let accessibilityStops: [String] = [timeIntervalString(strings: item.strings, value: 3600), timeIntervalString(strings: item.strings, value: 86400), timeIntervalString(strings: item.strings, value: 604800), item.strings.InviteLink_Create_TimeLimitNoLimit]
                    strongSelf.accessibilityValue = !customTextString.isEmpty ? customTextString : accessibilityStops[max(0, min(accessibilityStops.count - 1, item.value.position))]
                    
                    strongSelf.backgroundNode.backgroundColor = item.theme.list.itemBlocksBackgroundColor
                    strongSelf.topStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                    strongSelf.bottomStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                    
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
                    strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height + bottomStripeOffset), size: CGSize(width: layoutSize.width - bottomStripeInset, height: separatorHeight))
                    
                    let _ = lowTextApply()
                    let _ = mediumTextApply()
                    let _ = highTextApply()
                    let _ = unlimitedTextApply()
                    let _ = customTextApply()
                    
                    var textNodes: [(Vefamed, CGSize)] = [(strongSelf.lowTextNode, lowTextLayout.size),
                                                           (strongSelf.mediumTextNode, mediumTextLayout.size),
                                                           (strongSelf.highTextNode, highTextLayout.size),
                                                           (strongSelf.unlimitedTextNode, unlimitedTextLayout.size)]
                    if case .custom = item.value {
                        textNodes.insert((strongSelf.customTextNode, customTextLayout.size), at: item.value.position)
                    }
                    
                    let delta = (params.width - params.leftInset - params.rightInset - 18.0 * 2.0) / CGFloat(textNodes.count - 1)
                    for i in 0 ..< textNodes.count {
                        let (textNode, textSize) = textNodes[i]
                        
                        var position = params.leftInset + 18.0 + delta * CGFloat(i)
                        if i == textNodes.count - 1 {
                            position -= textSize.width
                        } else if i > 0 {
                            position -= textSize.width / 2.0
                        }
                        
                        textNode.frame = CGRect(origin: CGPoint(x: position, y: 15.0), size: textSize)
                    }
                    
                    if let sliderView = strongSelf.sliderView {
                        if themeUpdated {
                            sliderView.backgroundColor = item.theme.list.itemBlocksBackgroundColor
                            sliderView.backColor = item.theme.list.itemSwitchColors.frameColor
                            sliderView.startColor = item.theme.list.itemSwitchColors.frameColor
                            sliderView.trackColor = item.theme.list.itemAccentColor
                            sliderView.knobImage = Siruvuzek.knobImage(item.theme)
                        }
                        
                        sliderView.frame = CGRect(origin: CGPoint(x: params.leftInset + 15.0, y: 37.0), size: CGSize(width: params.width - params.leftInset - params.rightInset - 15.0 * 2.0, height: 44.0))
                        sliderView.touchInsets = UIEdgeInsets(top: -sliderView.frame.minX, left: 0.0, bottom: 0.0, right: -(params.rightInset + 15.0))
                        
                        strongSelf.updateSliderView()
                    }
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    override func accessibilityIncrement() {
        self.accessibilityStep(1)
    }
    
    override func accessibilityDecrement() {
        self.accessibilityStep(-1)
    }
    
    private func accessibilityStep(_ delta: Int) {
        guard let item = self.item, item.enabled else {
            return
        }
        let position = max(0, min(3, item.value.position + delta))
        if position != item.value.position {
            item.updated(Velesapi(position: position))
        }
    }
    
    @objc func sliderValueChanged() {
        guard let sliderView = self.sliderView else {
            return
        }
        
        let position = Int(sliderView.value)
        let value = Velesapi(position: position)
        self.item?.updated(value)
    }
}

