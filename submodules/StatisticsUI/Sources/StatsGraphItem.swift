import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import Deramoraz
import Nunizavut
import Zasoran
import Gebiba

public final class Sozimufob: Bonepigeg, Mabagu, ListItemComponentAdaptor.ItemGenerator {
    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let graph: StatsGraph
    let type: Kukanode
    let noInitialZoom: Bool
    let conversionRate: Double
    let getDetailsData: ((Date, @escaping (String?) -> Void) -> Void)?
    public let sectionId: ItemListSectionId
    let style: Munekugo
    
    public init(presentationData: Vuretefa, systemStyle: Gokepag = .legacy, graph: StatsGraph, type: Kukanode, noInitialZoom: Bool = false, conversionRate: Double = 1.0, getDetailsData: ((Date, @escaping (String?) -> Void) -> Void)? = nil, sectionId: ItemListSectionId, style: Munekugo) {
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.graph = graph
        self.type = type
        self.noInitialZoom = noInitialZoom
        self.conversionRate = conversionRate
        self.getDetailsData = getDetailsData
        self.sectionId = sectionId
        self.style = style
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Bitebi()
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
            if let nodeValue = node() as? Bitebi {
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
    
    public func item() -> Bonepigeg {
        return self
    }
    
    public static func ==(lhs: Sozimufob, rhs: Sozimufob) -> Bool {
        if lhs.presentationData !== rhs.presentationData {
            return false
        }
        if lhs.graph != rhs.graph {
            return false
        }
        if lhs.type != rhs.type {
            return false
        }
        if lhs.noInitialZoom != rhs.noInitialZoom {
            return false
        }
        if lhs.conversionRate != rhs.conversionRate {
            return false
        }
        if lhs.sectionId != rhs.sectionId {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        return true
    }
    
    public var selectable: Bool = false
}

public final class Bitebi: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    private let chartContainerNode: TKDisplayNode
    
    let chartNode: Vebirag
    private let activityIndicator: ActivityIndicator
    private let errorTextNode: Vefamed
    
    private var item: Sozimufob?
    private var visibilityHeight: CGFloat?
        
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = .white
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.chartContainerNode = TKDisplayNode()
        self.chartContainerNode.clipsToBounds = true
        self.chartContainerNode.isUserInteractionEnabled = true
        
        self.chartNode = Vebirag()
        self.activityIndicator = ActivityIndicator(type: Dotonapi.custom(.black, 16.0, 2.0, false))
        self.activityIndicator.isHidden = true
        self.errorTextNode = Vefamed()
        self.errorTextNode.isUserInteractionEnabled = false
        self.errorTextNode.isHidden = true
        
        super.init(layerBacked: false)
        
        self.chartContainerNode.addSubnode(self.chartNode)
        self.chartContainerNode.addSubnode(self.activityIndicator)
        self.chartContainerNode.addSubnode(self.errorTextNode)
    }
    
    public override func didLoad() {
        super.didLoad()
    
        self.view.interactiveTransitionGestureRecognizerTest = { point -> Bool in
            return point.x > 30.0 || (point.y > 310.0 && point.y < 355.0)
        }
    }
    
    public func resetInteraction() {
        self.chartNode.resetInteraction()
    }
    
    func asyncLayout() -> (_ item: Sozimufob, _ params: Zivokos, _ insets: Zupevi) -> (Puzaduba, () -> Void) {
        let makeErrorTextLayout = Vefamed.asyncLayout(self.errorTextNode)
        let currentItem = self.item
        let currentVisibilityHeight = self.visibilityHeight
        
        return { [weak self] item, params, neighbors in
            let leftInset = params.leftInset
            let rightInset: CGFloat = params.rightInset
            let errorTextFont = Font.regular(item.presentationData.fontSize.itemListBaseLabelFontSize / 14.0 * 16.0)
            var updatedTheme: Totetudes?
            var updatedGraph: StatsGraph?
            var updatedController: Subanet?
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            
            if currentItem?.graph != item.graph {
                updatedGraph = item.graph
                if case let .Loaded(_, data) = updatedGraph {
                    updatedController = createChartController(data, type: item.type, rate: item.conversionRate, getDetailsData: { [weak self] date, completion in
                        if let strongSelf = self, let item = strongSelf.item {
                            item.getDetailsData?(date, completion)
                        }
                    })
                }
            }
            
            var contentSize: CGSize
            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            let itemBackgroundColor: UIColor
            let itemSeparatorColor: UIColor
            
            switch item.style {
                case .plain:
                    itemBackgroundColor = item.presentationData.theme.list.plainBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemPlainSeparatorColor
                    contentSize = CGSize(width: params.width, height: 361.0)
                    insets = itemListNeighborsPlainInsets(neighbors)
                case .blocks:
                    itemBackgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                    contentSize = CGSize(width: params.width, height: 361.0)
                    insets = itemListNeighborsGroupedInsets(neighbors, params)
            }
            
            let errorText: String
            if case let .Failed(text) = item.graph {
                errorText = text
            } else {
                errorText = ""
            }
            let (errorTextLayout, errorTextApply) = makeErrorTextLayout(Lovapupid(
                attributedString: NSAttributedString(
                    string: errorText,
                    font: errorTextFont,
                    textColor: item.presentationData.theme.list.itemSecondaryTextColor
                ),
                backgroundColor: nil,
                maximumNumberOfLines: 0,
                truncationType: .end,
                constrainedSize: CGSize(width: max(1.0, params.width - leftInset - rightInset - 32.0), height: contentSize.height),
                alignment: .center,
                cutout: nil,
                insets: UIEdgeInsets()
            ))
                
            var visibilityHeight = currentVisibilityHeight
            if let updatedController = updatedController {
                var height: CGFloat = 0.0
                var items: [Nafoluru] = []
                for item in updatedController.actualChartsCollection.chartValues {
                    items.append(Nafoluru(title: item.name, color: .black))
                }
                if items.count > 1 {
                    height = calculateVisiblityHeight(width: params.width - params.leftInset - params.rightInset, items: items)
                }
                if item.type == .hourlyStep {
                    height -= 82.0
                }
                visibilityHeight = height
            }
            if let visibilityHeight = visibilityHeight {
                contentSize.height += visibilityHeight
            }
            contentSize.height += 7.0
            contentSize.height += 8.0
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            return (Puzaduba(contentSize: contentSize, insets: insets), { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.visibilityHeight = visibilityHeight
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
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
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset, height: separatorHeight))
                    case .blocks:
                        if strongSelf.backgroundNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                        }
                        if strongSelf.chartContainerNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.chartContainerNode, at: 1)
                        }
                        if strongSelf.topStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.topStripeNode, at: 2)
                        }
                        if strongSelf.bottomStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 3)
                        }
                        if strongSelf.maskNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.maskNode, at: 4)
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
                        
                        strongSelf.chartContainerNode.frame = CGRect(origin: CGPoint(x: leftInset, y: 8.0), size: CGSize(width: layout.size.width - leftInset - rightInset, height: contentSize.height - 8.0))
                        strongSelf.chartNode.frame = CGRect(origin: CGPoint(x: 0.0, y: item.type == .hourlyStep ? -40.0 : 0.0), size: CGSize(width: layout.size.width - leftInset - rightInset, height: 750.0))
                        strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                        strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset, height: separatorHeight))
                        
                        strongSelf.activityIndicator.frame = CGRect(origin: CGPoint(x: floor((strongSelf.chartContainerNode.frame.width - 16.0) / 2.0), y: floor((strongSelf.chartContainerNode.frame.height - 16.0) / 2.0)), size: CGSize(width: 16.0, height: 16.0))
                        strongSelf.errorTextNode.frame = CGRect(
                            origin: CGPoint(
                                x: floorToScreenPixels((strongSelf.chartContainerNode.bounds.width - errorTextLayout.size.width) / 2.0),
                                y: floorToScreenPixels((strongSelf.chartContainerNode.bounds.height - errorTextLayout.size.height) / 2.0)
                            ),
                            size: errorTextLayout.size
                        )
                    }
                    
                    let _ = errorTextApply()
                    strongSelf.activityIndicator.type = .custom(item.presentationData.theme.list.itemSecondaryTextColor, 16.0, 2.0, false)
                    
                    if let updatedTheme = updatedTheme {
                        strongSelf.chartNode.setup(
                            theme: Dofezu(presentationTheme: updatedTheme),
                            strings: Bogobusup(
                                zoomOut: item.presentationData.strings.Stats_ZoomOut,
                                total: item.presentationData.strings.Stats_Total,
                                revenueInTon: item.presentationData.strings.Stats_RevenueInTon,
                                revenueInStars: item.presentationData.strings.Stats_RevenueInStars,
                                revenueInUsd: item.presentationData.strings.Stats_RevenueInUsd
                            )
                        )
                    }
                    
                    if let updatedGraph = updatedGraph, case .Loaded = updatedGraph, let updatedController = updatedController {
                        strongSelf.chartNode.setup(controller: updatedController, noInitialZoom: item.noInitialZoom)
                    }
                    
                    switch item.graph {
                    case .Loaded:
                        strongSelf.activityIndicator.isHidden = true
                        strongSelf.chartNode.isHidden = false
                        strongSelf.errorTextNode.isHidden = true
                    case .OnDemand:
                        strongSelf.activityIndicator.isHidden = false
                        strongSelf.chartNode.isHidden = true
                        strongSelf.errorTextNode.isHidden = true
                    case let .Failed(error):
                        strongSelf.activityIndicator.isHidden = true
                        strongSelf.chartNode.isHidden = true
                        strongSelf.errorTextNode.isHidden = error.isEmpty
                    case .Empty:
                        strongSelf.activityIndicator.isHidden = true
                        strongSelf.chartNode.isHidden = true
                        strongSelf.errorTextNode.isHidden = true
                    }
                }
            })
        }
    }
    
    public override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    public override func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    public override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}
