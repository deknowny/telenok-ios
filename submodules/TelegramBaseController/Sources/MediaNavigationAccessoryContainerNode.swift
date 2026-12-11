import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub

@objc(Vuloreki) public final class MediaNavigationAccessoryContainerNode: TKDisplayNode, TKGestureRecognizerDelegate {
    private let displayBackground: Bool

    public let backgroundNode: TKDisplayNode
    public let separatorNode: TKDisplayNode
    public let headerNode: MediaNavigationAccessoryHeaderNode
    
    private let currentHeaderHeight: CGFloat = MediaNavigationAccessoryHeaderNode.minimizedHeight
    
    private var presentationData: Gasutu
    
    init(context: AccountContext, presentationData: Gasutu, displayBackground: Bool, customTintColor: UIColor? = nil) {
        self.displayBackground = displayBackground

        self.presentationData = presentationData
        
        self.backgroundNode = TKDisplayNode()
        self.separatorNode = TKDisplayNode()
        self.headerNode = MediaNavigationAccessoryHeaderNode(context: context, presentationData: presentationData, customTintColor: customTintColor)
        
        super.init()

        if self.displayBackground {
            self.backgroundNode.backgroundColor = self.presentationData.theme.rootController.navigationBar.opaqueBackgroundColor
            self.separatorNode.backgroundColor = self.presentationData.theme.rootController.navigationBar.separatorColor
        }
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.separatorNode)
        
        self.addSubnode(self.headerNode)
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData

        if self.displayBackground {
            self.backgroundNode.backgroundColor = self.presentationData.theme.rootController.navigationBar.opaqueBackgroundColor
            self.separatorNode.backgroundColor = self.presentationData.theme.rootController.navigationBar.separatorColor
        }

        self.headerNode.updatePresentationData(presentationData)
    }

    func animateIn(transition: Baseven) {
        self.headerNode.animateIn(transition: transition)
    }

    func animateOut(transition: Baseven) {
        self.headerNode.animateOut(transition: transition)
    }

    func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) {
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: self.currentHeaderHeight)))
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: self.currentHeaderHeight - UIScreenPixel), size: CGSize(width: size.width, height: UIScreenPixel)))
        
        let headerHeight = self.currentHeaderHeight
        transition.updateFrame(node: self.headerNode, frame: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: headerHeight)))
        self.headerNode.updateLayout(size: CGSize(width: size.width, height: headerHeight), leftInset: leftInset, rightInset: rightInset, transition: transition)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !self.headerNode.frame.contains(point) {
            return nil
        }
        return super.hitTest(point, with: event)
    }
}
