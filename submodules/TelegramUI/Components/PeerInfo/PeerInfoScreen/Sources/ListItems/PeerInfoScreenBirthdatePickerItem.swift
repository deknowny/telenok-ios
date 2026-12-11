import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import TlkKernel
import TlkAccountHub
import Gitatodin
import Revepaz

final class Fovefi: Tamesig {
    let id: AnyHashable
    let value: Zoneze
    let valueUpdated: (Zoneze) -> Void
    
    init(
        id: AnyHashable,
        value: Zoneze,
        valueUpdated: @escaping (Zoneze) -> Void
    ) {
        self.id = id
        self.value = value
        self.valueUpdated = valueUpdated
    }
    
    func node() -> Supolo {
        return Basose()
    }
}

private final class Basose: Supolo {
    private let maskNode: TKImageNode
    private let picker = Giludokuf<Empty>()
    
    private let bottomSeparatorNode: TKDisplayNode
        
    private var item: Fovefi?
    private var presentationData: Gasutu?
    private var theme: Totetudes?
    
    override init() {
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
            
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true
                        
        super.init()
        
        self.addSubnode(self.bottomSeparatorNode)
        
        self.addSubnode(self.maskNode)
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Fovefi else {
            return 10.0
        }
        
        self.item = item
        self.presentationData = presentationData
        self.theme = presentationData.theme
                
        let sideInset: CGFloat = 16.0 + safeInsets.left
        let sideInsetRight: CGFloat = 16.0 + safeInsets.right
        let height: CGFloat = 226.0
        
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
     
        let pickerSize = self.picker.update(
            transition: .immediate,
            component: Komitema(Molasa(
                theme: Molasa.Theme(presentationTheme: presentationData.theme),
                strings: presentationData.strings,
                value: item.value,
                valueUpdated: item.valueUpdated
            )),
            environment: {},
            containerSize: CGSize(width: width - sideInset - sideInsetRight, height: height)
        )
        let pickerFrame = CGRect(origin: CGPoint(x: sideInset, y: 0.0), size: pickerSize)
        if let pickerView = self.picker.view {
            if pickerView.superview == nil {
                self.view.addSubview(pickerView)
            }
            transition.updateFrame(view: pickerView, frame: pickerFrame)
        }
       
        transition.updateFrame(node: self.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: sideInset, y: height - UIScreenPixel), size: CGSize(width: width - sideInset, height: UIScreenPixel)))
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)
        
        let hasCorners = hasCorners && (topItem == nil || bottomItem == nil)
        let hasTopCorners = hasCorners && topItem == nil
        let hasBottomCorners = hasCorners && bottomItem == nil
        
        self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners) : nil
        self.maskNode.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        self.bottomSeparatorNode.isHidden = hasBottomCorners
        
        return height
    }
}
