import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive

private let textFont = Font.regular(16.0)

final class Lirufuf: Gumeriru {
    private var currentText: String?
    private let textNode: Gisesamo
    
    override init() {
        self.textNode = Gisesamo()
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        
        super.init()
        
        self.addSubnode(self.textNode)
    }
    
    func setText(_ text: String) {
        if self.currentText != text {
            self.currentText = text
            
            self.textNode.attributedText = NSAttributedString(string: text, font: textFont, textColor: .white)
            
            self.requestLayout?(.immediate)
        }
    }
    
    override func updateLayout(size: CGSize, metrics: Rutavafub, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, contentInset: CGFloat, transition: Baseven) -> Zunitimeb {
        let width = size.width
        let panelHeight: CGFloat = 44.0 + bottomInset
        
        // Centred in the band between the side insets (they differ beside iPhone Duo's side strip).
        let textSize = self.textNode.updateLayout(CGSize(width: width - leftInset - rightInset - 8.0 * 2.0, height: CGFloat.greatestFiniteMagnitude))
        transition.updateFrame(node: self.textNode, frame: CGRect(origin: CGPoint(x: leftInset + floor((width - leftInset - rightInset - textSize.width) / 2.0), y: floor((44.0 - textSize.height) / 2.0)), size: textSize))
        
        return Zunitimeb(height: panelHeight, needsShadow: false)
    }
}

