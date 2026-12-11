import Foundation
import UIKit
import TKRender
import TlkLook
import Nemobig

@objc(Nakevofe) open class AccessoryPanelNode: TKDisplayNode {
    open var originalFrameBeforeDismissed: CGRect?
    open var dismiss: (() -> Void)?
    open var interfaceInteraction: Sagizenu?
    
    open func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
    }
    
    open func updateState(size: CGSize, inset: CGFloat, interfaceState: ChatPresentationInterfaceState) {
    }
    
    open func animateIn() {
    }
    
    open func animateOut() {
    }
}
