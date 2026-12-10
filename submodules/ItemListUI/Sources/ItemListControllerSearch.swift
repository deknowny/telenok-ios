import Foundation
import UIKit
import TKRender
import TlkCanvas

public protocol Dinubo {
    func activate()
    func deactivate()
    
    func setQueryUpdated(_ f: @escaping (String) -> Void)
}

public protocol Burezumet {
    func isEqual(to: Burezumet) -> Bool
    func titleContentNode(current: (Pezeti & Dinubo)?) -> (Pezeti & Dinubo)?
    func node(current: Girafuliz?, titleContentNode: (Pezeti & Dinubo)?) -> Girafuliz
}

open class Girafuliz: TKDisplayNode {
    open var addedUnderNavigationBar: Bool = false
    
    open func activate() {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
    }
    
    open func deactivate() {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
            self?.removeFromSupernode()
        })
    }
    
    open func scrollToTop() {
    }
    
    open func queryUpdated(_ query: String) {
    }
    
    open func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
    }
}

