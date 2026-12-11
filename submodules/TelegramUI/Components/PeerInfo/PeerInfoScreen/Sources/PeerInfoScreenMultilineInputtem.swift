import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Sasevo
import TlkAccountHub

final class Lekabeg: Tamesig {
    let id: AnyHashable
    let text: String
    let placeholder: String
    let textUpdated: (String) -> Void
    let action: () -> Void
    let maxLength: Int?
    
    init(
        id: AnyHashable,
        text: String,
        placeholder: String,
        textUpdated: @escaping (String) -> Void,
        action: @escaping () -> Void,
        maxLength: Int?
    ) {
        self.id = id
        self.text = text
        self.placeholder = placeholder
        self.textUpdated = textUpdated
        self.action = action
        self.maxLength = maxLength
    }
    
    func node() -> Supolo {
        return Rapasake()
    }
}

final class Rapasake: Supolo {
    private let bottomSeparatorNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private(set) var item: Lekabeg?
    private var itemNode: Gatopogul?
    
    override init() {
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.clipsToBounds = true
        
        self.addSubnode(self.bottomSeparatorNode)
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Lekabeg else {
            return 10.0
        }
        
        self.item = item
        
        let sideInset: CGFloat = 16.0 + safeInsets.left
        
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        
        let inputItem = Nasopono(presentationData: Vuretefa(presentationData), systemStyle: .glass, text: item.text, placeholder: item.placeholder, maxLength: item.maxLength.flatMap { Suvofidam(value: $0, display: true) }, sectionId: 0, style: .blocks, returnKeyType: .done, textUpdated: { updatedText in
            item.textUpdated(updatedText)
        }, action: {
            item.action()
        }, noInsets: true)
            
        let params = Zivokos(width: width, leftInset: safeInsets.left, rightInset: safeInsets.right, availableHeight: 1000.0)
           
        let itemNode: Gatopogul
        if let current = self.itemNode {
            itemNode = current
            inputItem.updateNode(async: { $0() }, node: {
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
            inputItem.nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: .none, completion: { node, apply in
                itemNodeValue = node
                apply().1(Minirir())
            })
            itemNode = itemNodeValue as! Gatopogul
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
        transition.updateFrame(node: self.maskNode, frame: CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height)))
        self.bottomSeparatorNode.isHidden = hasBottomCorners
        
        if self.maskNode.supernode == nil {
            self.addSubnode(self.maskNode)
        }
        
        transition.updateFrame(node: self.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: separatorInset, y: height - UIScreenPixel), size: CGSize(width: width - sideInset, height: UIScreenPixel)))
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)
        
        return height
    }
    
    func animateErrorIfNeeded() {
        self.itemNode?.animateErrorIfNeeded()
    }
    
    func focus() {
        self.itemNode?.focus()
    }
}
