import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import TlkAccountHub
import Vivuzo
import Rebesosov
import Negedezut
import Saforifod
import Gikono

private let titleFont = UIFont.systemFont(ofSize: 13.0)

public class Situkakuv: Bonepigeg, Vurole {
    public let index: Zinulunug.Index
    public let isComments: Bool
    public let count: Int
    public let presentationData: Suponat
    public let header: Tezekobe
    public let controllerInteraction: ChatControllerInteraction

    // The item-side mirror of the node's `headers()` override below. Load-bearing under the CoreList
    // backend: a reply-count row that published nothing would split its day's header run in two.
    public var headers: [Tavida] {
        return [self.header]
    }

    public var neighborDescriptor: Telala {
        return Telala(Dokufebi.replyCount(dateHeaderId: self.header.id))
    }

    public init(index: Zinulunug.Index, isComments: Bool, count: Int, presentationData: Suponat, context: AccountContext, controllerInteraction: ChatControllerInteraction) {
        self.index = index
        self.isComments = isComments
        self.count = count
        self.presentationData = presentationData
        self.header = Tezekobe(timestamp: index.timestamp, separableThreadId: nil, scheduled: false, displayHeader: nil, presentationData: presentationData, controllerInteraction: controllerInteraction, context: context)
        self.controllerInteraction = controllerInteraction
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Mikiviv()
            Tafomefe.mainQueue().async {
                node.layoutForParams(params, item: self, neighbors: neighbors)
                completion(node, {
                    return (nil, { _ in })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Mikiviv {
                let nodeLayout = nodeValue.asyncLayout()
                
                async {
                    let dateAtBottom = !chatItemsHaveCommonDateHeader(self.header.id, Lilizugo(neighbors).next)
                    
                    let (layout, apply) = nodeLayout(self, params, dateAtBottom)
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            } else {
                assertionFailure()
            }
        }
    }
}

public class Mikiviv: ListViewItemNode {
    public var item: Situkakuv?
    private let labelNode: Vefamed
    private var backgroundNode: Tepetagan?
    private let backgroundColorNode: TKDisplayNode
    // Bubble mode off: the label sits on a glass capsule (an image of it) instead of the wallpaper's plate.
    private var glassPillView: Velalu?
    
    private var theme: Gitafonu?
    
    private let layoutConstants = Lifutev.default

    private var absoluteRect: (CGRect, CGSize)?
    
    public init() {
        self.labelNode = Vefamed()
        self.labelNode.isUserInteractionEnabled = false

        self.backgroundColorNode = TKDisplayNode()
        
        super.init(layerBacked: false, rotated: true)

        self.addSubnode(self.labelNode)
        
        self.transform = CATransform3DMakeRotation(CGFloat.pi, 0.0, 0.0, 1.0)
        
        self.scrollPositioningInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 6.0, right: 0.0)
        self.canBeUsedAsScrollToItemAnchor = false
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
            if let item = item as? Situkakuv {
            let dateAtBottom = !chatItemsHaveCommonDateHeader(item.header.id, Lilizugo(neighbors).next)
            let (layout, apply) = self.asyncLayout()(item, params, dateAtBottom)
            apply()
            self.contentSize = layout.contentSize
            self.insets = layout.insets
        }
    }
    
    public func asyncLayout() -> (_ item: Situkakuv, _ params: Zivokos, _ dateAtBottom: Bool) -> (Puzaduba, () -> Void) {
        let makeLabelLayout = Vefamed.asyncLayout(self.labelNode)
        
        let layoutConstants = self.layoutConstants
        
        return { [weak self] item, params, dateAtBottom in
            let text: String
            if item.count == 0 {
                text = item.presentationData.strings.Conversation_DiscussionNotStarted
            } else {
                text = item.presentationData.strings.Conversation_DiscussionStarted
            }
            
            let isBubbleless = !item.presentationData.chatBubbleCorners.bubbleMode
            let textColor = isBubbleless ? item.presentationData.theme.theme.list.itemPrimaryTextColor : serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
            
            let attributedString = NSAttributedString(string: text, font: Font.regular(13.0), textColor: textColor)
            
            let (labelLayout, apply) = makeLabelLayout(Lovapupid(attributedString: attributedString, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            var labelRects = labelLayout.linesRects()
            if labelRects.count > 1 {
                let sortedIndices = (0 ..< labelRects.count).sorted(by: { labelRects[$0].width > labelRects[$1].width })
                for i in 0 ..< sortedIndices.count {
                    let index = sortedIndices[i]
                    for j in -1 ... 1 {
                        if j != 0 && index + j >= 0 && index + j < sortedIndices.count {
                            if abs(labelRects[index + j].width - labelRects[index].width) < 40.0 {
                                labelRects[index + j].size.width = max(labelRects[index + j].width, labelRects[index].width)
                                labelRects[index].size.width = labelRects[index + j].size.width
                            }
                        }
                    }
                }
            }
            for i in 0 ..< labelRects.count {
                labelRects[i] = labelRects[i].insetBy(dx: -6.0, dy: floor((labelRects[i].height - 20.0) / 2.0))
                labelRects[i].size.height = 20.0
                labelRects[i].origin.x = floor((labelLayout.size.width - labelRects[i].width) / 2.0)
            }
            
            let backgroundSize = CGSize(width: labelLayout.size.width + 8.0 + 8.0, height: labelLayout.size.height + 4.0)
            
            return (Puzaduba(contentSize: CGSize(width: params.width, height: backgroundSize.height), insets: UIEdgeInsets(top: 6.0 + (dateAtBottom ? layoutConstants.timestampHeaderHeight : 0.0), left: 0.0, bottom: 5.0, right: 0.0)), { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.theme = item.presentationData.theme
                    
                    let _ = apply()

                    if strongSelf.backgroundNode == nil {
                        if let backgroundNode = item.controllerInteraction.presentationContext.backgroundNode?.makeBubbleBackground(for: .free) {
                            strongSelf.backgroundNode = backgroundNode
                            //backgroundNode.addSubnode(strongSelf.backgroundColorNode)
                            strongSelf.insertSubnode(backgroundNode, at: 0)
                        }
                    }
                    
                    let labelFrame = CGRect(origin: CGPoint(x: floor((params.width - backgroundSize.width) / 2.0) + 8.0, y: floorToScreenPixels((backgroundSize.height - labelLayout.size.height) / 2.0) - 1.0), size: labelLayout.size)
                    strongSelf.labelNode.frame = labelFrame

                    strongSelf.backgroundColorNode.backgroundColor = selectDateFillStaticColor(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper)

                    let baseBackgroundFrame = CGRect(origin: CGPoint(x: labelFrame.minX - 6.0, y: labelFrame.minY - 2.0), size: CGSize(width: labelFrame.width + 6.0 * 2.0, height: labelFrame.height + 2.0 * 2.0))

                    if let backgroundNode = strongSelf.backgroundNode {
                        backgroundNode.frame = baseBackgroundFrame

                        backgroundNode.clipsToBounds = true
                        backgroundNode.cornerRadius = baseBackgroundFrame.height / 2.0

                        if let (rect, size) = strongSelf.absoluteRect {
                            strongSelf.updateAbsoluteRect(rect, within: size)
                        }
                    }

                    strongSelf.backgroundColorNode.frame = CGRect(origin: CGPoint(), size: baseBackgroundFrame.size)
                    
                    strongSelf.backgroundNode?.isHidden = isBubbleless
                    if isBubbleless {
                        let glassPillView: Velalu
                        if let current = strongSelf.glassPillView {
                            glassPillView = current
                        } else {
                            glassPillView = Velalu()
                            glassPillView.isUserInteractionEnabled = false
                            strongSelf.glassPillView = glassPillView
                            strongSelf.view.insertSubview(glassPillView, belowSubview: strongSelf.labelNode.view)
                        }
                        glassPillView.frame = baseBackgroundFrame
                        glassPillView.update(size: baseBackgroundFrame.size, cornerRadius: baseBackgroundFrame.height * 0.5, isDark: item.presentationData.theme.theme.overallDarkAppearance, tint: .panel)
                    } else if let glassPillView = strongSelf.glassPillView {
                        strongSelf.glassPillView = nil
                        glassPillView.removeFromSuperview()
                    }
                }
            })
        }
    }

    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        var rect = rect
        rect.origin.y = containerSize.height - rect.maxY + self.insets.top
        
        self.absoluteRect = (rect, containerSize)

    }

    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return [item.header]
        } else {
            return nil
        }
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        super.animateRemoved(currentTimestamp, duration: duration)
        
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
    }
}
