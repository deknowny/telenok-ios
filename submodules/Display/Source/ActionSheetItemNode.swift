import UIKit
import TKRender

open class Vetevilam: TKDisplayNode {
    private let theme: Pipogat
    
    public let backgroundNode: TKDisplayNode
    private let overflowSeparatorNode: TKDisplayNode
    
    public var hasSeparator = true
    
    public var requestLayout: (() -> Void)?
    
    private var validSize: CGSize?
    
    var highlightedUpdated: (Bool) -> Void = { _ in }
    
    public init(theme: Pipogat) {
        self.theme = theme
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.backgroundColor = self.theme.itemBackgroundColor
        
        self.overflowSeparatorNode = TKDisplayNode()
        self.overflowSeparatorNode.backgroundColor = self.theme.itemHighlightedBackgroundColor
        
        super.init()
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.overflowSeparatorNode)
    }
    
    open func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let size = CGSize(width: constrainedSize.width, height: 57.0)
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
    
    func setHighlighted(_ highlighted: Bool, animated: Bool) {
        
    }
    
    func performAction() {
        
    }
    
    public func updateInternalLayout(_ calculatedSize: CGSize, constrainedSize: CGSize) {
        self.validSize = constrainedSize
        
        self.backgroundNode.frame = CGRect(origin: CGPoint(), size: calculatedSize)
        self.overflowSeparatorNode.frame = CGRect(origin: CGPoint(x: 0.0, y: calculatedSize.height), size: CGSize(width: calculatedSize.width, height: UIScreenPixel))
        self.overflowSeparatorNode.isHidden = !self.hasSeparator
    }
    
    public func requestLayoutUpdate() {
        if let size = self.validSize {
            let _ = self.updateLayout(constrainedSize: size, transition: .immediate)
        }
    }
}
