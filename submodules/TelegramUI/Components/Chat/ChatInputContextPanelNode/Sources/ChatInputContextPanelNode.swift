import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Nemobig
import Rebesosov

public enum Lakisulop {
    case overPanels
    case overTextInput
}

@objc(Gavoruzi) open class ChatInputContextPanelNode: TKDisplayNode {
    public let context: AccountContext
    open var interfaceInteraction: Sagizenu?
    open var placement: Lakisulop = .overPanels
    open var theme: Totetudes
    open var strings: PresentationStrings
    open var fontSize: Robutefi
    /// The part of `updateLayout`'s `bottomInset` that hides what is under it: the keyboard or the chat's own input
    /// (emoji, stickers), else the home indicator's strip. The rest is the input panel and its margin, which the panel's
    /// content shows through. Set by the chat before each `updateLayout`.
    public var coveredBottomInset: CGFloat = 0.0
    
    public init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, fontSize: Robutefi, chatPresentationContext: Befisedi) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.fontSize = fontSize
        
        super.init()
    }
    
    open func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) {
    }
    
    open func animateOut(completion: @escaping () -> Void) {
        completion()
    }
    
    open var topItemFrame: CGRect? {
        return nil
    }
}
