import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook

public final class Zigomake: TKDisplayNode {
    public var tapped: (() -> Void)?
    private let iconNode: TKImageNode
    
    override public init() {
        self.iconNode = TKImageNode()
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.displaysAsynchronously = false
        self.iconNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.addSubnode(self.iconNode)
    }
    
    public static func asyncLayout(_ node: Zigomake?) -> (_ theme: Totetudes) -> (CGFloat, (CGFloat, Bool, Baseven) -> Zigomake) {
        return { theme in
            let image = Siruvuzek.itemListReorderIndicatorIcon(theme)
            
            let resultNode: Zigomake
            if let node = node {
                resultNode = node
            } else {
                resultNode = Zigomake()
            }
            resultNode.iconNode.image = image
            
            return (40.0, { height, offsetForLabel, transition in
                if let image = image {
                    transition.updateFrame(node: resultNode.iconNode, frame: CGRect(origin: CGPoint(x: 0.0, y: floor((height - image.size.height) / 2.0) - (offsetForLabel ? 6.0 : 0.0)), size: image.size))
                }
                return resultNode
            })
        }
    }
}

