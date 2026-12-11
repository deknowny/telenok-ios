import Foundation
import UIKit
import TKRender

class TKTransformLayer: CATransformLayer {
    override var contents: Any? {
        get {
            return nil
        } set(value) {
            
        }
    }
    
    override var backgroundColor: CGColor? {
        get {
            return nil
        } set(value) {
            
        }
    }
    
    override func setNeedsLayout() {
    }
    
    override func layoutSublayers() {
    }
}

class TKTransformView: UIView {
    override class var layerClass: AnyClass {
        return TKTransformLayer.self
    }
}

open class TKTransformLayerNode: TKDisplayNode {
    public override init() {
        super.init()
        self.setLayerBlock({
            return TKTransformLayer()
        })
    }
}

open class TKTransformViewNode: TKDisplayNode {
    public override init() {
        super.init()
        
        self.setViewBlock({
            return TKTransformView()
        })
    }
}

open class TKTransformNode: TKDisplayNode {
    public init(layerBacked: Bool = true) {
        if layerBacked {
            super.init()
            self.setLayerBlock({
                return TKTransformLayer()
            })
        } else {
            super.init()
        
            self.setViewBlock({
                return TKTransformView()
            })
        }
    }
}
