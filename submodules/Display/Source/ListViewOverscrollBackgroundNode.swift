import Foundation
import UIKit
import TKRender

final class Femopazab: TKDisplayNode {
    private let backgroundNode: TKDisplayNode
    
    var color: UIColor {
        didSet {
            self.backgroundNode.backgroundColor = color
        }
    }
    
    init(color: UIColor) {
        self.color = color
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.backgroundColor = color
        self.backgroundNode.isLayerBacked = true
        
        super.init()
        
        self.addSubnode(self.backgroundNode)
    }
    
    func updateLayout(size: CGSize, transition: Baseven) {
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(), size: size))
    }
}
