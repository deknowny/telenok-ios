import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Lugubi
import AppBundle

class Remafi: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let theme: Totetudes
    let strings: PresentationStrings
    
    let selectable: Bool = false
    
    init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Subizi()
            
            let (nodeLayout, apply) = node.asyncLayout()(self, params, false)
            
            node.insets = nodeLayout.insets
            node.contentSize = nodeLayout.contentSize
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in
                        apply()
                    })
                })
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            assert(node() is Subizi)
            if let nodeValue = node() as? Subizi {
                
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params, neighbors.next == nil)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

private let separatorHeight = 1.0 / UIScreen.main.scale

private let titleFont = Font.regular(20.0)
private let textFont = Font.regular(15.0)

private final class Kukevu: TKDisplayNode {
    private let iconNodeBase: TKImageNode
    private let iconNodeContent: TKImageNode
    private let titleNode: Vefamed
    private let textNode: Vefamed
    
    private var theme: Totetudes?
    
    override init() {
        self.iconNodeBase = TKImageNode()
        self.iconNodeBase.displaysAsynchronously = false
        self.iconNodeBase.displayWithoutProcessing = true
        
        self.iconNodeContent = TKImageNode()
        self.iconNodeContent.displaysAsynchronously = false
        self.iconNodeContent.displayWithoutProcessing = true
        
        self.titleNode = Vefamed()
        self.titleNode.displaysAsynchronously = false
        
        self.textNode = Vefamed()
        self.textNode.displaysAsynchronously = false
        
        super.init()
        
        self.addSubnode(self.iconNodeBase)
        self.addSubnode(self.iconNodeContent)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
    }
    
    func asyncLayout() -> (_ theme: Totetudes, _ strings: PresentationStrings, _ width: CGFloat, _ index: Int) -> (CGFloat, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeTextLayout = Vefamed.asyncLayout(self.textNode)
        return { [weak self] theme, strings, width, index in
            let title: String
            let text: String
            if index == 0 {
                title = strings.ArchivedChats_IntroTitle1
                text = strings.ArchivedChats_IntroText1
            } else if index == 1 {
                title = strings.ArchivedChats_IntroTitle2
                text = strings.ArchivedChats_IntroText2
            } else {
                title = strings.ArchivedChats_IntroTitle3
                text = strings.ArchivedChats_IntroText3
            }
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: title, font: titleFont, textColor: theme.list.itemPrimaryTextColor, paragraphAlignment: nil), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: min(300.0, width - 16.0), height: .greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            let (textLayout, textApply) = makeTextLayout(Lovapupid(attributedString: NSAttributedString(string: text, font: textFont, textColor: theme.list.itemPrimaryTextColor, paragraphAlignment: nil), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: min(300.0, width - 16.0), height: .greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            
            let topContentInset: CGFloat = 98.0
            let bottomContentInset: CGFloat = 64.0 + 28.0
            let textSpacing: CGFloat = 6.0
            
            let contentHeight = topContentInset + titleLayout.size.height + textSpacing + textLayout.size.height + bottomContentInset
            
            return (contentHeight, {
                guard let strongSelf = self else {
                    return
                }
                
                if strongSelf.theme !== theme {
                    strongSelf.theme = theme
                    if index == 0 {
                        strongSelf.iconNodeBase.image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/zoey2c3xw6gfnaez"), color: theme.list.itemPrimaryTextColor)
                    } else {
                        strongSelf.iconNodeBase.image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/zoey2c3xwsgfnaez"), color: theme.list.itemPrimaryTextColor)
                    }
                    if index == 0 {
                        strongSelf.iconNodeContent.image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/gc24gfs6biywton27vosc"), color: theme.chatList.unreadBadgeActiveBackgroundColor)
                    } else if index == 1 {
                        strongSelf.iconNodeContent.image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/gc24gfs6beywton27vosc"), color: theme.chatList.unreadBadgeInactiveBackgroundColor)
                    } else {
                        strongSelf.iconNodeContent.image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/gc24gfs6baywton27vosc"), color: theme.chatList.unreadBadgeActiveBackgroundColor)
                    }
                }
                
                let topIconInset: CGFloat = 110.0
                
                if let baseImage = strongSelf.iconNodeBase.image, let contentImage = strongSelf.iconNodeContent.image {
                    strongSelf.iconNodeBase.frame = CGRect(origin: CGPoint(x: floor((width - baseImage.size.width) / 2.0), y: floor((topIconInset - baseImage.size.height) / 2.0)), size: baseImage.size)
                    strongSelf.iconNodeContent.frame = CGRect(origin: CGPoint(x: floor((width - contentImage.size.width) / 2.0), y: floor((topIconInset - contentImage.size.height) / 2.0)), size: contentImage.size)
                }
                
                let _ = titleApply()
                let _ = textApply()
                
                let titleFrame = CGRect(origin: CGPoint(x: floor((width - titleLayout.size.width) / 2.0), y: topContentInset), size: titleLayout.size)
                strongSelf.titleNode.frame = titleFrame
                strongSelf.textNode.frame = CGRect(origin: CGPoint(x: floor((width - textLayout.size.width) / 2.0), y: titleFrame.maxY + textSpacing), size: textLayout.size)
            })
        }
    }
}

class Subizi: ListViewItemNode, TKScrollViewDelegate {
    private var item: Remafi?
    
    private let scrollNode: TKScrollNode
    private let pageControlNode: Nomeguz
    private var headerNode: ListSectionHeaderNode?
    private let infoPageNodes: [Kukevu]
    
    required init() {
        self.scrollNode = TKScrollNode()
        
        self.pageControlNode = Nomeguz(dotSize: 7.0, dotSpacing: 9.0, dotColor: .blue, inactiveDotColor: .gray)
        
        self.infoPageNodes = (0 ..< 3).map({ _ in Kukevu() })
        self.pageControlNode.pagesCount = self.infoPageNodes.count
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.scrollNode)
        self.infoPageNodes.forEach(self.scrollNode.addSubnode)
        
        self.addSubnode(self.pageControlNode)
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.view.disablesInteractiveTransitionGestureRecognizer = true
        
        self.scrollNode.view.scrollsToTop = false
        self.scrollNode.view.showsHorizontalScrollIndicator = false
        self.scrollNode.view.isPagingEnabled = true
        self.scrollNode.view.delegate = self.wrappedScrollViewDelegate
        self.pageControlNode.setPage(0.0)
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        let layout = self.asyncLayout()
        let (_, apply) = layout(item as! Remafi, params, neighbors.next == nil)
        apply()
    }
    
    func asyncLayout() -> (_ item: Remafi, _ params: Zivokos, _ isLast: Bool) -> (Puzaduba, () -> Void) {
        let previousItem = self.item
        
        let makeInfoPageLayouts = self.infoPageNodes.map({ $0.asyncLayout() })
        
        return { [weak self] item, params, last in
            let baseWidth = params.width - params.leftInset - params.rightInset
            let bottomInset: CGFloat = 22.0 + 28.0
            
            let themeUpdated = previousItem?.theme !== item.theme
            
            var infoPageLayoutsAndApply: [(CGFloat, () -> Void)] = []
            var maxHeight: CGFloat = 0.0
            for i in 0 ..< makeInfoPageLayouts.count {
                let sizeAndApply = makeInfoPageLayouts[i](item.theme, item.strings, baseWidth, i)
                maxHeight = max(maxHeight, sizeAndApply.0)
                infoPageLayoutsAndApply.append(sizeAndApply)
            }
            
            let layout = Puzaduba(contentSize: CGSize(width: params.width, height: maxHeight), insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    if themeUpdated {
                        strongSelf.pageControlNode.dotColor = item.theme.chatList.unreadBadgeActiveBackgroundColor
                        strongSelf.pageControlNode.inactiveDotColor = item.theme.list.pageIndicatorInactiveColor
                    }
                    
                    let resetOffset = !strongSelf.scrollNode.frame.width.isEqual(to: baseWidth)
                    strongSelf.scrollNode.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: baseWidth, height: layout.contentSize.height))
                    strongSelf.scrollNode.view.contentSize = CGSize(width: baseWidth * CGFloat(infoPageLayoutsAndApply.count), height: layout.contentSize.height)
                    if resetOffset {
                        strongSelf.scrollNode.view.contentOffset = CGPoint(x: 0.0, y: 0.0)
                    }
                    for i in 0 ..< infoPageLayoutsAndApply.count {
                        strongSelf.infoPageNodes[i].frame = CGRect(origin: CGPoint(x: baseWidth * CGFloat(i), y: 0.0), size: CGSize(width: baseWidth, height: layout.contentSize.height))
                        infoPageLayoutsAndApply[i].1()
                    }
                    
                    let pageControlSize = strongSelf.pageControlNode.measure(CGSize(width: baseWidth, height: 100.0))
                    strongSelf.pageControlNode.frame = CGRect(origin: CGPoint(x: floor((params.width - pageControlSize.width) / 2.0), y: layout.contentSize.height - bottomInset - pageControlSize.height), size: pageControlSize)
                    
                    if strongSelf.headerNode == nil {
                        let headerNode = ListSectionHeaderNode(theme: item.theme)
                        headerNode.title = item.strings.ChatList_ArchivedChatsTitle.uppercased()
                        strongSelf.addSubnode(headerNode)
                        strongSelf.headerNode = headerNode
                    }
                    
                    if let headerNode = strongSelf.headerNode {
                        if themeUpdated {
                            headerNode.updateTheme(theme: item.theme)
                        }
                        headerNode.frame = CGRect(origin: CGPoint(x: 0.0, y: layout.contentSize.height - 28.0), size: CGSize(width: params.width, height: 28.0))
                        headerNode.updateLayout(size: CGSize(width: params.width, height: 28.0), leftInset: params.leftInset, rightInset: params.rightInset)
                    }
                    
                    strongSelf.contentSize = layout.contentSize
                    strongSelf.insets = layout.insets
                }
            })
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let bounds = scrollView.bounds
        if !bounds.width.isZero {
            self.pageControlNode.setPage(scrollView.contentOffset.x / bounds.width)
        }
    }
}
