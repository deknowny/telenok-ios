import Foundation
import UIKit
import TlkCanvas
import TKRender

enum Dizemigi {
    case custom(UIImage)
    case timeout
    case play(UIColor)
    case pause(UIColor)
}

private final class Sibomuli: NSObject {
    let icon: Dizemigi
    
    init(icon: Dizemigi) {
        self.icon = icon
        
        super.init()
    }
}

final class Gilisoz: Pavezo {
    let icon: Dizemigi
    
    private var animationNode: FireIconNode?
    
    init(icon: Dizemigi, synchronous: Bool) {
        self.icon = icon
        
        super.init()
        
        self.displaysAsynchronously = !synchronous
//        self.isLayerBacked = true
        self.isOpaque = false
        
        if case .timeout = icon {
            let animationNode = FireIconNode(animate: true)
            self.animationNode = animationNode
            self.addSubnode(animationNode)
        }
    }
    
    override func layout() {
        super.layout()
        
        var factor: CGFloat = 0.75
        var offset: CGFloat = 0.0415
        if self.bounds.width < 30.0 {
            factor = 1.0
            offset = 0.0
        }
        let size = floorToScreenPixels(self.bounds.width * factor)
        self.animationNode?.frame = CGRect(x: floorToScreenPixels((self.bounds.width - size) / 2.0), y: ceil(self.bounds.height * offset), width: size, height: size)
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Sibomuli(icon: self.icon)
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Sibomuli {
            let diameter = min(bounds.size.width, bounds.size.height)
            switch parameters.icon {
                case .timeout:
                    break
                case let .play(color):
                    context.setFillColor(color.cgColor)
                    
                    let factor = diameter / 50.0
                    
                    let size = CGSize(width: 15.0, height: 18.0)
                    context.translateBy(x: (diameter - size.width) / 2.0 + 1.5, y: (diameter - size.height) / 2.0)
                    if (diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: factor, y: factor)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5882a3076588)
                    context.fillPath()
                    if (diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 1.0 / 0.8, y: 1.0 / 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    context.translateBy(x: -(diameter - size.width) / 2.0 - 1.5, y: -(diameter - size.height) / 2.0)
                case let .pause(color):
                    context.setFillColor(color.cgColor)
                    
                    let factor = diameter / 50.0
                    
                    let size = CGSize(width: 15.0, height: 16.0)
                    context.translateBy(x: (diameter - size.width) / 2.0, y: (diameter - size.height) / 2.0)
                    if (diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: factor, y: factor)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b4efc55b117f7)
                    context.fillPath()
                    if (diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 1.0 / 0.8, y: 1.0 / 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    context.translateBy(x: -(diameter - size.width) / 2.0, y: -(diameter - size.height) / 2.0)
                case let .custom(image):
                    image.draw(at: CGPoint(x: floor((diameter - image.size.width) / 2.0), y: floor((diameter - image.size.height) / 2.0)))
            }
        }
    }
}
