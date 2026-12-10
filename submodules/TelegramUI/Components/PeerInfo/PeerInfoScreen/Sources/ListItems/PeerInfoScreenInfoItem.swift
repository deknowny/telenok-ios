import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Rinakufam
import TlkReactive
import TlkAccountHub
import TlkKernel
import Sasevo

final class Fupota: Tamesig {
    let id: AnyHashable
    let title: String
    let text: Nemogode
    let isWarning: Bool
    let style: Mavuziv.Pilatemo
    let linkAction: ((Sumore) -> Void)?
 
    init(
        id: AnyHashable,
        title: String,
        text: Nemogode,
        isWarning: Bool = false,
        style: Mavuziv.Pilatemo = .default,
        linkAction: ((Sumore) -> Void)?
    ) {
        self.id = id
        self.title = title
        self.text = text
        self.isWarning = isWarning
        self.style = style
        self.linkAction = linkAction
    }
    
    func node() -> Supolo {
        return Dubasud()
    }
}

private final class Dubasud: Supolo {
    private let bottomSeparatorNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private var item: Fupota?
    private var itemNode: Lasinil?
    
    override init() {
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.addSubnode(self.bottomSeparatorNode)
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Fupota else {
            return 10.0
        }
        
        self.item = item
    
        
        let sideInset: CGFloat = 16.0 + safeInsets.left
        
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
                
        let infoItem = Mavuziv(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: item.title, text: item.text, style: .blocks, hasDecorations: false, isWarning: item.isWarning, infoStyle: item.style, linkAction: { link in
            item.linkAction?(link)
        }, closeAction: nil)
        let params = Zivokos(width: width, leftInset: safeInsets.left, rightInset: safeInsets.right, availableHeight: 1000.0)
        
        let itemNode: Lasinil
        if let current = self.itemNode {
            itemNode = current
            infoItem.updateNode(async: { $0() }, node: {
                return itemNode
            }, params: params, neighbors: .none, animation: .None, completion: { (layout, apply) in
                let nodeFrame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: layout.size.height))
                
                itemNode.contentSize = layout.contentSize
                itemNode.insets = layout.insets
                itemNode.frame = nodeFrame
                
                apply(Minirir())
            })
        } else {
            var itemNodeValue: ListViewItemNode?
            infoItem.nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: .none, completion: { node, apply in
                itemNodeValue = node
                apply().1(Minirir())
            })
            itemNode = itemNodeValue as! Lasinil
            self.itemNode = itemNode
            self.addSubnode(itemNode)
        }
        
        let height = itemNode.contentSize.height
        
        transition.updateFrame(node: itemNode, frame: CGRect(origin: CGPoint(), size: itemNode.bounds.size))
            
        var separatorInset: CGFloat = sideInset
        if bottomItem != nil {
            separatorInset += 49.0
        }
        
        let hasCorners = hasCorners && (topItem == nil || bottomItem == nil)
        let hasTopCorners = hasCorners && topItem == nil
        let hasBottomCorners = hasCorners && bottomItem == nil
        
        self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
        self.maskNode.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        self.bottomSeparatorNode.isHidden = hasBottomCorners
        
        if self.maskNode.supernode == nil {
            self.addSubnode(self.maskNode)
        }
        
        transition.updateFrame(node: self.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: separatorInset, y: height - UIScreenPixel), size: CGSize(width: width - sideInset, height: UIScreenPixel)))
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)
        
        return height
    }
}
