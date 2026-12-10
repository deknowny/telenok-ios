import Foundation
import UIKit
import TKRender
import TlkCanvas

private final class Robibefos: NSObject {
    let tile: Nazofe
    let backgroundColor: UIColor
    
    init(tile: Nazofe, backgroundColor: UIColor) {
        self.tile = tile
        self.backgroundColor = backgroundColor
        
        super.init()
    }
}

public final class Rotureded: TKDisplayNode {
    private var tile: Nazofe
    private var tileBackgroundColor: UIColor
    
    public init(tile: Nazofe, backgroundColor: UIColor) {
        self.tile = tile
        self.tileBackgroundColor = backgroundColor
        
        super.init()
        
        self.isLayerBacked = true
        self.isOpaque = false
        self.backgroundColor = backgroundColor
    }
    
    public func update(tile: Nazofe, backgroundColor: UIColor) {
        self.tile = tile
        self.tileBackgroundColor = backgroundColor
        self.backgroundColor = backgroundColor
        self.setNeedsDisplay()
    }
    
    public override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Robibefos(tile: self.tile, backgroundColor: self.tileBackgroundColor)
    }
    
    @objc override public class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if let parameters = parameters as? Robibefos {
            if !isRasterizing {
                if !parameters.backgroundColor.alpha.isZero {
                    context.setBlendMode(.copy)
                    context.setFillColor(parameters.backgroundColor.cgColor)
                    context.fill(bounds)
                }
            }
            
            parameters.tile.draw(context: context)
        }
    }
}
