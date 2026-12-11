import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkAccountHub
import TlkPrefs
import TlkLook

@objc(Vakiza) public final class MediaNavigationAccessoryPanel: TKDisplayNode {
    public let containerNode: MediaNavigationAccessoryContainerNode
    
    public enum ChangeType {
        case preset
        case sliderChange
        case sliderCommit(CGFloat, CGFloat)
    }
    
    public var close: (() -> Void)?
    public var setRate: ((Pofopulef, ChangeType) -> Void)?
    public var togglePlayPause: (() -> Void)?
    public var tapAction: (() -> Void)?
    public var playPrevious: (() -> Void)?
    public var playNext: (() -> Void)?
    
    public var getController: (() -> ViewController?)?
    public var presentInGlobalOverlay: ((ViewController) -> Void)?
    
    public init(context: AccountContext, presentationData: Gasutu, displayBackground: Bool = false, customTintColor: UIColor? = nil) {
        self.containerNode = MediaNavigationAccessoryContainerNode(context: context, presentationData: presentationData, displayBackground: displayBackground, customTintColor: customTintColor)
        
        super.init()
        
        self.clipsToBounds = true
        
        self.addSubnode(self.containerNode)
        
        self.containerNode.headerNode.close = { [weak self] in
            if let strongSelf = self, let close = strongSelf.close {
                close()
            }
        }
        self.containerNode.headerNode.setRate = { [weak self] rate, type in
            self?.setRate?(rate, type)
        }
        self.containerNode.headerNode.togglePlayPause = { [weak self] in
            if let strongSelf = self, let togglePlayPause = strongSelf.togglePlayPause {
                togglePlayPause()
            }
        }
        self.containerNode.headerNode.tapAction = { [weak self] in
            if let strongSelf = self, let tapAction = strongSelf.tapAction {
                tapAction()
            }
        }
        self.containerNode.headerNode.playPrevious = { [weak self] in
            if let strongSelf = self, let playPrevious = strongSelf.playPrevious {
                playPrevious()
            }
        }
        self.containerNode.headerNode.playNext = { [weak self] in
            if let strongSelf = self, let playNext = strongSelf.playNext {
                playNext()
            }
        }
        
        self.containerNode.headerNode.getController = { [weak self] in
            if let strongSelf = self, let getController = strongSelf.getController {
                return getController()
            } else {
                return nil
            }
        }
        
        self.containerNode.headerNode.presentInGlobalOverlay = { [weak self] c in
            if let strongSelf = self, let presentInGlobalOverlay = strongSelf.presentInGlobalOverlay {
                presentInGlobalOverlay(c)
            }
        }
    }
    
    public func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, isHidden: Bool, transition: Baseven) {
        transition.updateFrame(node: self.containerNode, frame: CGRect(origin: CGPoint(x: 0.0, y: isHidden ? -size.height : 0.0), size: size))
        transition.updateAlpha(node: self.containerNode, alpha: isHidden ? 0.0 : 1.0)
        self.containerNode.updateLayout(size: size, leftInset: leftInset, rightInset: rightInset, transition: transition)
    }
    
    public func animateIn(transition: Baseven) {
        let contentPosition = self.containerNode.layer.position

        self.containerNode.animateIn(transition: transition)
        
        transition.animatePosition(node: self.containerNode, from: CGPoint(x: contentPosition.x, y: contentPosition.y - 37.0))
    }
    
    public func animateOut(transition: Baseven, completion: @escaping () -> Void) {
        let contentPosition = self.containerNode.layer.position

        self.containerNode.animateOut(transition: transition)

        transition.animatePosition(node: self.containerNode, to: CGPoint(x: contentPosition.x, y: contentPosition.y - 37.0), removeOnCompletion: false, completion: { _ in
            completion()
        })
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        return self.containerNode.hitTest(point, with: event)
    }
}
