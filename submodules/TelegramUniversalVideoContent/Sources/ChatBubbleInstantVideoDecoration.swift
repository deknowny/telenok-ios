import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import Danavuru
import TlkAccountHub

public final class Niratuzi: Gazazusov {
    public let backgroundNode: TKDisplayNode?
    public let contentContainerNode: TKDisplayNode
    public let foregroundNode: TKDisplayNode?
    
    private let tapped: () -> Void
    
    private var contentNode: (TKDisplayNode & Kuvefaze)?
    private let inset: CGFloat
    
    private var validLayout: (size: CGSize, actualSize: CGSize)?
    
    public init(inset: CGFloat, backgroundImage: UIImage?, tapped: @escaping () -> Void) {
        self.inset = inset
        self.tapped = tapped
        
        let backgroundNode = TKImageNode()
        backgroundNode.isLayerBacked = true
        backgroundNode.displaysAsynchronously = false
        backgroundNode.displayWithoutProcessing = true
        backgroundNode.image = backgroundImage
        self.backgroundNode = backgroundNode
        
        self.contentContainerNode = TKDisplayNode()
        self.contentContainerNode.clipsToBounds = true
        
        let foregroundNode = TKDisplayNode()
        self.foregroundNode = foregroundNode
        //foregroundNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    public func updateContentNode(_ contentNode: (Kuvefaze & TKDisplayNode)?) {
        if self.contentNode !== contentNode {
            let previous = self.contentNode
            self.contentNode = contentNode
            
            if let previous = previous {
                if previous.supernode === self.contentContainerNode {
                    previous.removeFromSupernode()
                }
            }
            
            if let contentNode = contentNode {
                if contentNode.supernode !== self.contentContainerNode {
                    self.contentContainerNode.addSubnode(contentNode)
                    if let validLayout = self.validLayout {
                        contentNode.frame = CGRect(origin: CGPoint(), size: validLayout.size)
                        contentNode.updateLayout(size: validLayout.size, actualSize: validLayout.actualSize, transition: .immediate)
                    }
                }
            }
        }
    }
    
    public func updateContentNodeSnapshot(_ snapshot: UIView?) {
    }
    
    public func updateLayout(size: CGSize, actualSize: CGSize, transition: Baseven) {
        self.validLayout = (size, actualSize)
        
        let diameter = size.width + inset
        self.contentContainerNode.cornerRadius = (diameter - 3.0) / 2.0
        
        if let backgroundNode = self.backgroundNode {
            transition.updateFrame(node: backgroundNode, frame: CGRect(origin: CGPoint(), size: size))
        }
        if let foregroundNode = self.foregroundNode {
            transition.updateFrame(node: foregroundNode, frame: CGRect(origin: CGPoint(), size: size))
        }
        let contentFrame = CGRect(origin: CGPoint(x: 1.5, y: 1.5), size: CGSize(width: size.width - 3.0, height: size.height - 3.0))
        transition.updateFrame(node: self.contentContainerNode, frame: contentFrame)
        self.contentContainerNode.subnodeTransform = CATransform3DMakeScale((contentFrame.width + 2.0) / contentFrame.width, (contentFrame.width + 2.0) / contentFrame.width, 1.0)
        if let contentNode = self.contentNode {
            transition.updateFrame(node: contentNode, frame: CGRect(origin: CGPoint(), size: size))
            contentNode.updateLayout(size: size, actualSize: actualSize, transition: transition)
        }
    }
    
    public func setStatus(_ status: Ludadet<Safokafis?, Vudakuf>) {
    }
    
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            //self.tapped()
        }
    }
    
    public func tap() {
        self.tapped()
    }
}
