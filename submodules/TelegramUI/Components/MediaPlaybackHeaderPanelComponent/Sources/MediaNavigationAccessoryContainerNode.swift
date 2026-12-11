import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub

@objc(Bavolim) public final class MediaNavigationAccessoryContainerNode: TKDisplayNode, TKGestureRecognizerDelegate {
    public let headerNode: MediaNavigationAccessoryHeaderNode
    private var presentationData: Gasutu
    
    init(context: AccountContext, presentationData: Gasutu) {
        self.presentationData = presentationData
        
        self.headerNode = MediaNavigationAccessoryHeaderNode(context: context, presentationData: presentationData)
        
        super.init()
        
        self.addSubnode(self.headerNode)
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.headerNode.updatePresentationData(presentationData)
    }

    func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) {
        transition.updateFrame(node: self.headerNode, frame: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.height)))
        self.headerNode.updateLayout(size: CGSize(width: size.width, height: size.height), leftInset: leftInset, rightInset: rightInset, transition: transition)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !self.headerNode.frame.contains(point) {
            return nil
        }
        return super.hitTest(point, with: event)
    }
}
