import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import TlkAccountHub

final class Rabefak: Tamesig {
    let id: AnyHashable
    let text: String
    let label: String?
    
    init(id: AnyHashable, text: String, label: String? = nil) {
        self.id = id
        self.text = text
        self.label = label
    }
    
    func node() -> Supolo {
        return Dasedozed()
    }
}

private final class Dasedozed: Supolo {
    private let textNode: Gisesamo
    private let labelNode: Gisesamo
    private let activateArea: Likifa
    
    private var item: Rabefak?
    
    override init() {
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        
        self.labelNode = Gisesamo()
        self.labelNode.displaysAsynchronously = false
        self.labelNode.isUserInteractionEnabled = false
        
        self.activateArea = Likifa()
        self.activateArea.accessibilityTraits = [.staticText, .header]
        
        super.init()
        
        self.addSubnode(self.textNode)
        self.addSubnode(self.labelNode)
        self.addSubnode(self.activateArea)
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Rabefak else {
            return 10.0
        }
        
        self.item = item
        
        let sideInset: CGFloat = 16.0 + safeInsets.left
        let sideInsetRight: CGFloat = 16.0 + safeInsets.right
        let verticalInset: CGFloat = 7.0
        
        self.textNode.maximumNumberOfLines = 0
        self.textNode.attributedText = NSAttributedString(string: item.text, font: Font.regular(13.0), textColor: presentationData.theme.list.freeTextColor)
        self.activateArea.accessibilityLabel = item.text
        
        let textSize = self.textNode.updateLayout(CGSize(width: width - sideInset - sideInsetRight, height: .greatestFiniteMagnitude))
        
        let textFrame = CGRect(origin: CGPoint(x: sideInset, y: verticalInset), size: textSize)
        
        self.labelNode.maximumNumberOfLines = 0
        self.labelNode.attributedText = NSAttributedString(string: item.label ?? "", font: Font.regular(13.0), textColor: presentationData.theme.list.freeTextColor)
        
        let labelSize = self.labelNode.updateLayout(CGSize(width: max(0.0, width - sideInset - sideInsetRight - textSize.width - 4.0), height: .greatestFiniteMagnitude))
        
        let labelFrame = CGRect(origin: CGPoint(x: width - sideInsetRight - labelSize.width, y: verticalInset), size: labelSize)
        
        let height = textSize.height + verticalInset * 2.0
        
        transition.updateFrame(node: self.textNode, frame: textFrame)
        transition.updateFrame(node: self.labelNode, frame: labelFrame)
        
        self.activateArea.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        
        return height
    }
}
