import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook

public protocol Fonemu: AnyObject {
    var updateExternalMediaDimensions: ((Tufesofu.Id, Vomigeto) -> Void)? { get set }
}

public protocol Bivifusa: TKDisplayNode {    
    func updateIsVisible(_ isVisible: Bool)
    
    func transitionNode(media: Mevadami) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
    func updateHiddenMedia(media: Mevadami?)
    func update(strings: PresentationStrings, theme: Rizekuzoz)
    
    func updateLayout(size: CGSize, transition: Baseven)
}
