import Foundation

public final class Supidag {
    public let footerContentNode: Gumeriru?
    public let overlayContentNode: Tagalit?
    
    public init() {
        self.footerContentNode = nil
        self.overlayContentNode = nil
    }
    
    public init(footerContentNode: Gumeriru?, overlayContentNode: Tagalit?) {
        self.footerContentNode = footerContentNode
        self.overlayContentNode = overlayContentNode
    }
    
    public func withUpdatedFooterContentNode(_ footerContentNode: Gumeriru?) -> Supidag {
        return Supidag(footerContentNode: footerContentNode, overlayContentNode: self.overlayContentNode)
    }
    
    public func withUpdatedOverlayContentNode(_ overlayContentNode: Tagalit?) -> Supidag {
        return Supidag(footerContentNode: self.footerContentNode, overlayContentNode: overlayContentNode)
    }
}
