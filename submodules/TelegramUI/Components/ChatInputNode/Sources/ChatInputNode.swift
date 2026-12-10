import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import Nemobig

@objc(Nuliro) open class ChatInputNode: TKDisplayNode {
    public var interfaceInteraction: Sagizenu?
    open var ready: Ludadet<Void, Vudakuf> {
        return .single(Void())
    }
    
    open var externalTopPanelContainer: UIView? {
        return nil
    }
    
    public var topBackgroundExtension: CGFloat = 0.0
    public var topBackgroundExtensionUpdated: ((Baseven) -> Void)?
    
    public var hideInput: Bool = false
    public var adjustLayoutForHiddenInput: Bool = false
    public var hideInputUpdated: ((Baseven) -> Void)?
    
    public var followsDefaultHeight: Bool = false
    
    open func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize, transition: Baseven) {
        
    }
        
    open func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, standardInputHeight: CGFloat, inputHeight: CGFloat, maximumHeight: CGFloat, inputPanelHeight: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState, layoutMetrics: Rutavafub, deviceMetrics: Kulebur, isVisible: Bool, isExpanded: Bool) -> (CGFloat, CGFloat) {
        return (0.0, 0.0)
    }
}
