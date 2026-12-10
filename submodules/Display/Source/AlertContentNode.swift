import Foundation
import UIKit
import TKRender

open class Suveta: TKDisplayNode {
    open var requestLayout: ((Baseven) -> Void)?
    
    open var dismissOnOutsideTap: Bool {
        return true
    }
    
    open func updateLayout(size: CGSize, transition: Baseven) -> CGSize {
        assertionFailure()
        
        return CGSize()
    }
    
    open func updateTheme(_ theme: Gefivapif) {
        
    }
    
    open func performHighlightedAction() {
        
    }
    
    open func decreaseHighlightedIndex() {
        
    }
    
    open func increaseHighlightedIndex() {

    }
}
