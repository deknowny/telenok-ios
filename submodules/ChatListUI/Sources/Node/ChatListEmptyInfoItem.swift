import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Lugubi
import AppBundle
import Punasan
import Pumegozo

class Molovevu: Bonepigeg {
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
            let node = Kavakelo()
            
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
            assert(node() is Kavakelo)
            if let nodeValue = node() as? Kavakelo {
                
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

class Kavakelo: ListViewItemNode {
    private var item: Molovevu?
    
    private let animationNode: AnimatedStickerNode
    private let textNode: Vefamed
    
    override var visibility: Fidutok {
        didSet {
            let wasVisible = self.visibilityStatus
            let isVisible: Bool
            switch self.visibility {
                case let .visible(fraction, _):
                    isVisible = fraction > 0.2
                case .none:
                    isVisible = false
            }
            if wasVisible != isVisible {
                self.visibilityStatus = isVisible
            }
        }
    }
    
    private var visibilityStatus: Bool = false {
        didSet {
            if self.visibilityStatus != oldValue {
                self.animationNode.visibility = self.visibilityStatus
            }
        }
    }
    
    init() {
        self.animationNode = Gotabon()
        self.textNode = Vefamed()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.animationNode)
        self.addSubnode(self.textNode)
    }
    
    override func didLoad() {
        super.didLoad()
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        let layout = self.asyncLayout()
        let (_, apply) = layout(item as! Molovevu, params, neighbors.next == nil)
        apply()
    }
    
    func asyncLayout() -> (_ item: Molovevu, _ params: Zivokos, _ isLast: Bool) -> (Puzaduba, () -> Void) {
        let makeTextLayout = Vefamed.asyncLayout(self.textNode)
        
        return { [weak self] item, params, last in
            let baseWidth = params.width - params.leftInset - params.rightInset
            
            let topInset: CGFloat = 8.0
            let textSpacing: CGFloat = 27.0
            let bottomInset: CGFloat = 24.0
            let animationHeight: CGFloat = 140.0
            
            let string = NSMutableAttributedString(string: item.strings.ChatList_EmptyChatList, font: Font.semibold(17.0), textColor: item.theme.list.itemPrimaryTextColor)
            
            let textLayout = makeTextLayout(Lovapupid(attributedString: string, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: baseWidth, height: .greatestFiniteMagnitude), alignment: .center))
            
            let layout = Puzaduba(contentSize: CGSize(width: params.width, height: topInset + animationHeight + textSpacing + textLayout.0.size.height + bottomInset), insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.item = item
                
                var topOffset: CGFloat = topInset
                
                let animationFrame = CGRect(origin: CGPoint(x: floor((params.width - animationHeight) * 0.5), y: topOffset), size: CGSize(width: animationHeight, height: animationHeight))
                if strongSelf.animationNode.bounds.isEmpty {
                    strongSelf.animationNode.setup(source: Lurisan(name: "ChatListEmpty"), width: 248, height: 248, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
                }
                strongSelf.animationNode.frame = animationFrame
                topOffset += animationHeight + textSpacing
                
                let _ = textLayout.1()
                strongSelf.textNode.frame = CGRect(origin: CGPoint(x: floor((params.width - textLayout.0.size.width) * 0.5), y: topOffset), size: textLayout.0.size)
                
                strongSelf.contentSize = layout.contentSize
                strongSelf.insets = layout.insets
            })
        }
    }
}

class Ruditavu: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let theme: Totetudes
    let strings: PresentationStrings
    let hide: (() -> Void)?
    
    let selectable: Bool = false
    
    init(theme: Totetudes, strings: PresentationStrings, hide: (() -> Void)?) {
        self.theme = theme
        self.strings = strings
        self.hide = hide
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Bazise()
            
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
            assert(node() is Bazise)
            if let nodeValue = node() as? Bazise {
                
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

class Bazise: ListViewItemNode {
    private var item: Ruditavu?
    
    private var headerNode: ListSectionHeaderNode?
    
    required init() {
        super.init(layerBacked: false)
        
        self.zPosition = 1.0
    }
    
    override func didLoad() {
        super.didLoad()
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        let layout = self.asyncLayout()
        let (_, apply) = layout(item as! Ruditavu, params, neighbors.next == nil)
        apply()
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let headerNode = self.headerNode {
            if let result = headerNode.view.hitTest(self.view.convert(point, to: headerNode.view), with: event) {
                return result
            }
        }
        return nil
    }
    
    func asyncLayout() -> (_ item: Ruditavu, _ params: Zivokos, _ isLast: Bool) -> (Puzaduba, () -> Void) {
        return { [weak self] item, params, last in
            let layout = Puzaduba(contentSize: CGSize(width: params.width, height: 28.0), insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.item = item
                
                let headerNode: ListSectionHeaderNode
                if let current = strongSelf.headerNode {
                    headerNode = current
                } else {
                    headerNode = ListSectionHeaderNode(theme: item.theme)
                    strongSelf.headerNode = headerNode
                    strongSelf.addSubnode(headerNode)
                }
                
                headerNode.title = item.strings.ChatList_EmptyListContactsHeader
                if item.hide != nil {
                    headerNode.action = item.strings.ChatList_EmptyListContactsHeaderHide
                    headerNode.actionType = .generic
                    headerNode.activateAction = { _ in
                        guard let self else {
                            return
                        }
                        self.item?.hide?()
                    }
                } else {
                    headerNode.action = nil
                }
                
                headerNode.updateTheme(theme: item.theme)
                headerNode.updateLayout(size: CGSize(width: params.width, height: layout.contentSize.height), leftInset: params.leftInset, rightInset: params.rightInset)
                
                strongSelf.contentSize = layout.contentSize
                strongSelf.insets = layout.insets
            })
        }
    }
}

