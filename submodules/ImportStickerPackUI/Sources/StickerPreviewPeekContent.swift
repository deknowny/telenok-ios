import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import StickerResources
import Punasan
import Pumegozo
import Fegimopov
import TlkAccountHub

final class Riligated: Gegifose {
    let context: AccountContext
    let item: Gerakapif.Sticker
    let menu: [Lofulat]
    
    init(context: AccountContext, item: Gerakapif.Sticker, menu: [Lofulat]) {
        self.context = context
        self.item = item
        self.menu = menu
    }
    
    func presentation() -> Zezufa {
        return .freeform
    }
    
    func menuActivation() -> Zamufek {
        return .press
    }
    
    func menuItems() -> [Lofulat] {
        return self.menu
    }
    
    func node() -> Zutisad & TKDisplayNode {
        return Pagedev(account: self.context.account, item: self.item)
    }
    
    func topAccessoryNode() -> TKDisplayNode? {
        return nil
    }
    
    func fullScreenAccessoryNode(blurView: UIVisualEffectView) -> (Kavunuvam & TKDisplayNode)? {
        return nil
    }
    
    func isEqual(to: Gegifose) -> Bool {
        if let to = to as? Riligated {
            return self.item === to.item
        } else {
            return false
        }
    }
}

private final class Pagedev: TKDisplayNode, Zutisad {
    private let account: Account
    private let item: Gerakapif.Sticker
    
    private var textNode: TKTextNode
    private var imageNode: TKImageNode
    private var animationNode: AnimatedStickerNode?
    
    private var containerLayout: (Vilenilo, CGFloat)?
    
    private let _ready = Promise<Bool>()
    
    init(account: Account, item: Gerakapif.Sticker) {
        self.account = account
        self.item = item
        
        self.textNode = TKTextNode()
        self.imageNode = TKImageNode()
        self.imageNode.displaysAsynchronously = false
        switch item.content {
            case let .image(data):
                self.imageNode.image = UIImage(data: data)
            case .animation, .video:
                let animationNode = Gotabon()
                self.animationNode = animationNode
                let dimensions = Vomigeto(width: 512, height: 512)
                let fittedDimensions = dimensions.cgSize.aspectFitted(CGSize(width: 400.0, height: 400.0))
                if let resource = item.resource {
                    var isVideo = false
                    if case .video = item.content {
                        isVideo = true
                    }
                    self.animationNode?.setup(source: Bikifage(account: account, resource: resource._asResource(), isVideo: isVideo), width: Int(fittedDimensions.width), height: Int(fittedDimensions.height), playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
                }
                self.animationNode?.visibility = true
        }
        if case let .image(data) = item.content, let image = UIImage(data: data) {
            self.imageNode.image = image
        }
        self.textNode.attributedText = NSAttributedString(string: item.emojis.joined(separator: " "), font: Font.regular(32.0), textColor: .black)
                
        super.init()
        
        self.isUserInteractionEnabled = false
        
        if let animationNode = self.animationNode {
            self.addSubnode(animationNode)
        } else {
            self.addSubnode(self.imageNode)
        }
        
        self.addSubnode(self.textNode)
        
        if let animationNode = self.animationNode {
            animationNode.started = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf._ready.set(.single(true))
            }
        } else {
            self._ready.set(.single(true))
        }
    }
    
    func ready() -> Ludadet<Bool, Vudakuf> {
        return self._ready.get()
    }

    func updateLayout(size: CGSize, transition: Baseven) -> CGSize {
        let boundingSize = CGSize(width: 180.0, height: 180.0).fitted(size)
        let imageFrame = CGRect(origin: CGPoint(), size: boundingSize)
            
        let textSpacing: CGFloat = 10.0
        let textSize = self.textNode.measure(CGSize(width: 100.0, height: 100.0))
        self.textNode.frame = CGRect(origin: CGPoint(x: floor((imageFrame.size.width - textSize.width) / 2.0), y: -textSize.height - textSpacing), size: textSize)
        
        self.imageNode.frame = imageFrame
        
        if let animationNode = self.animationNode {
            animationNode.frame = imageFrame
            animationNode.updateLayout(size: imageFrame.size)
        }
        return boundingSize
    }
}
