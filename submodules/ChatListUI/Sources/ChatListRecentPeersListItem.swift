import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Tenebubef
import Fegimopov
import TlkAccountHub

class Zuvepup: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let theme: Totetudes
    let strings: PresentationStrings
    let context: AccountContext
    let peers: [Borusedu]
    let peerSelected: (Borusedu) -> Void
    let peerContextAction: (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void
    
    let header: Tavida?
    
    init(theme: Totetudes, strings: PresentationStrings, context: AccountContext, peers: [Borusedu], peerSelected: @escaping (Borusedu) -> Void, peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void) {
        self.theme = theme
        self.strings = strings
        self.context = context
        self.peers = peers
        self.peerSelected = peerSelected
        self.peerContextAction = peerContextAction
        self.header = nil
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Tagagoba()
            let makeLayout = node.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(self, params, neighbors.next != nil)
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, {
                return (nil, { _ in nodeApply(synchronousLoads) })
            })
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Tagagoba {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params, neighbors.next != nil)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply(false)
                        })
                    }
                }
            }
        }
    }
}

class Tagagoba: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private var peersNode: ChatListSearchRecentPeersNode?
    
    private var item: Zuvepup?
    
    private let ready = Promise<Bool>()
    public var isReady: Ludadet<Bool, Vudakuf> {
        return self.ready.get()
    }
    
    required init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.separatorNode)
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        if let item = self.item {
            let makeLayout = self.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(item, params, neighbors.next == nil)
            self.contentSize = nodeLayout.contentSize
            self.insets = nodeLayout.insets
            let _ = nodeApply(false)
        }
    }
    
    func asyncLayout() -> (_ item: Zuvepup, _ params: Zivokos, _ last: Bool) -> (Puzaduba, (Bool) -> Void) {
        let currentItem = self.item
        
        return { [weak self] item, params, last in
            let nodeLayout = Puzaduba(contentSize: CGSize(width: params.width, height: 96.0), insets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0))
            
            var updatedTheme: Totetudes?
            if currentItem?.theme !== item.theme {
                updatedTheme = item.theme
            }
            
            return (nodeLayout, { [weak self] synchronousLoads in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    if let _ = updatedTheme {
                        strongSelf.separatorNode.backgroundColor = item.theme.list.itemPlainSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = item.theme.list.plainBackgroundColor
                    }
                    
                    let peersNode: ChatListSearchRecentPeersNode
                    if let currentPeersNode = strongSelf.peersNode {
                        peersNode = currentPeersNode
                        peersNode.updateThemeAndStrings(theme: item.theme, strings: item.strings)
                    } else {
                        peersNode = ChatListSearchRecentPeersNode(
                            accountPeerId: item.context.account.peerId,
                            stateManager: item.context.account.stateManager,
                            energyUsageSettings: item.context.sharedContext.energyUsageSettings,
                            contentSettings: item.context.currentContentSettings.with { $0 },
                            animationCache: item.context.animationCache,
                            animationRenderer: item.context.animationRenderer,
                            resolveInlineStickers: item.context.engine.stickers.resolveInlineStickers,
                            theme: item.theme,
                            mode: .list(compact: false),
                            strings: item.strings,
                            peerSelected: { peer in
                                self?.item?.peerSelected(peer)
                            },
                            peerContextAction: { peer, node, gesture, location in
                                self?.item?.peerContextAction(peer, node, gesture, location)
                            },
                            isPeerSelected: { _ in
                                return false
                            }
                        )
                        strongSelf.ready.set(peersNode.isReady)
                        strongSelf.peersNode = peersNode
                        strongSelf.addSubnode(peersNode)
                    }
                    
                    // iPhone Duo: the part of one side's inset beyond the other's is the side strip, whose corner
                    // holds the status corner; the horizontal list stops at it instead of scrolling under it.
                    // Equal insets give today's full-width list, with the insets as its content insets.
                    let stripExcessLeft = max(0.0, params.leftInset - params.rightInset)
                    let stripExcessRight = max(0.0, params.rightInset - params.leftInset)
                    let peersFrame = CGRect(x: stripExcessLeft, y: 0.0, width: nodeLayout.contentSize.width - stripExcessLeft - stripExcessRight, height: nodeLayout.contentSize.height)
                    peersNode.frame = peersFrame
                    peersNode.clipsToBounds = stripExcessLeft > 0.0 || stripExcessRight > 0.0
                    peersNode.updateLayout(size: peersFrame.size, leftInset: params.leftInset - stripExcessLeft, rightInset: params.rightInset - stripExcessRight)
                    
                    let separatorHeight = UIScreenPixel
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: nodeLayout.contentSize.width, height: nodeLayout.contentSize.height))
                    strongSelf.separatorNode.frame = CGRect(origin: CGPoint(x: 0.0, y: nodeLayout.contentSize.height - separatorHeight), size: CGSize(width: nodeLayout.size.width, height: separatorHeight))
                    strongSelf.separatorNode.isHidden = true
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false)
    }
    
    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
    
    func viewAndPeerAtPoint(_ point: CGPoint) -> (UIView, Borusedu.Id)? {
        if let peersNode = self.peersNode {
            let adjustedLocation = self.convert(point, to: peersNode)
            if let result = peersNode.viewAndPeerAtPoint(adjustedLocation) {
                return result
            }
        }
        return nil
    }
}
