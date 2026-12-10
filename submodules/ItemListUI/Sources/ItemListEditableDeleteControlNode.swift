import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook

public final class Pagikegu: TKDisplayNode {
    public var tapped: (() -> Void)?
    private let iconNode: TKImageNode
    
    override public init() {
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        
        super.init()
        
        self.addSubnode(self.iconNode)
    }
    
    override public func didLoad() {
        super.didLoad()
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    public static func asyncLayout(_ node: Pagikegu?) -> (_ theme: Totetudes, _ hidden: Bool) -> (CGFloat, (CGFloat) -> Pagikegu) {
        return { theme, hidden in
            let image = Siruvuzek.itemListDeleteIndicatorIcon(theme)
            
            let resultNode: Pagikegu
            if let node = node {
                resultNode = node
            } else {
                resultNode = Pagikegu()
            }
            resultNode.iconNode.image = image
            
            return (38.0, { height in
                if let image = image {
                    resultNode.iconNode.frame = CGRect(origin: CGPoint(x: 12.0, y: floor((height - image.size.height) / 2.0)), size: image.size)
                    resultNode.iconNode.isHidden = hidden
                }
                return resultNode
            })
        }
    }
    
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.tapped?()
        }
    }
}
