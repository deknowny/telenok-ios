import Foundation
import UIKit
import TKRender

public enum Kutelu {
    case replacement
    case expansion
}

open class Pezeti: TKDisplayNode {
    open var requestContainerLayout: (Baseven) -> Void = { _ in }
    
    open var height: CGFloat {
        return self.nominalHeight
    }
    
    open var clippedHeight: CGFloat {
        return self.nominalHeight
    }
    
    open var nominalHeight: CGFloat {
        return 44.0
    }
    
    open var mode: Kutelu {
        return .replacement
    }
    
    open func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) -> CGSize {
        return size
    }
}
