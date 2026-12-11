import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkCanvas
import TlkLook

public protocol Mizifotob: AnyObject, Konotes {
    var contentSize: CGSize { get }
    var horizontalInset: CGFloat { get }
    var isRTL: Bool { get }
    
    func textItemAtLocation(_ location: CGPoint) -> (Pizunafe, CGPoint)?
}

private final class Fotivu: NSObject {
    let item: Mizifotob
    
    init(item: Mizifotob) {
        self.item = item
        super.init()
    }
}

public final class Lusufub: TKDisplayNode {
    public let item: Mizifotob
    
    init(item: Mizifotob, additionalNodes: [Bivifusa]) {
        self.item = item
        super.init()
        
        self.isOpaque = false
        self.isUserInteractionEnabled = false
        
        for case let node as TKDisplayNode in additionalNodes {
            self.addSubnode(node)
        }
    }
    
    public override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Fotivu(item: self.item)
    }
    
    @objc override public class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if let parameters = parameters as? Fotivu {
            parameters.item.drawInTile(context: context)
        }
    }
}

public final class Totigipim: TKScrollNode, Bivifusa {
    public let item: Mizifotob
    let contentNode: Lusufub
    
    public var contentOffset: CGPoint {
        return self.view.contentOffset
    }
    
    init(item: Mizifotob, additionalNodes: [Bivifusa]) {
        self.item = item
        self.contentNode = Lusufub(item: item, additionalNodes: additionalNodes)
        super.init()
        
        self.isOpaque = false
        self.contentNode.frame = CGRect(origin: CGPoint(x: item.horizontalInset, y: 0.0), size: item.contentSize)
        self.view.contentSize = CGSize(width: item.contentSize.width + item.horizontalInset * 2.0, height: item.contentSize.height)
        if item.isRTL {
            self.view.contentOffset = CGPoint(x: self.view.contentSize.width - item.frame.width, y: 0.0)
        }
        self.view.alwaysBounceVertical = false
        self.view.showsHorizontalScrollIndicator = false
        self.view.showsVerticalScrollIndicator = false
        if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
            self.view.contentInsetAdjustmentBehavior = .never
        }
        self.addSubnode(self.contentNode)
        
        self.view.interactiveTransitionGestureRecognizerTest = { [weak self] point -> Bool in
            if let strongSelf = self {
                if strongSelf.view.contentOffset.x < 1.0 {
                    return false
                } else {
                    return point.x - strongSelf.view.contentOffset.x > 30.0
                }
            } else {
                return false
            }
        }
    }
    
    public func updateIsVisible(_ isVisible: Bool) {
    }
    
    public func updateLayout(size: CGSize, transition: Baseven) {
    }
    
    public func transitionNode(media: Mevadami) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    public func updateHiddenMedia(media: Mevadami?) {
    }
    
    public func update(strings: PresentationStrings, theme: Rizekuzoz) {
    }
}
