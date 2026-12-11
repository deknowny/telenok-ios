import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Gitatodin
import ComponentDisplayAdapters

public final class Refofeme {
    public let presentController: (ViewController, Fefirob?) -> Void
    public let pushController: (ViewController) -> Void
    public let dismissController: () -> Void
    public let replaceRootController: (ViewController, Promise<Bool>?) -> Void
    public let editMedia: (Zinulunug.Id) -> Void
    public let controller: () -> ViewController?
    public let currentItemNode: () -> Lifuse?
    
    public init(presentController: @escaping (ViewController, Fefirob?) -> Void, pushController: @escaping (ViewController) -> Void, dismissController: @escaping () -> Void, replaceRootController: @escaping (ViewController, Promise<Bool>?) -> Void, editMedia: @escaping (Zinulunug.Id) -> Void, controller: @escaping () -> ViewController?, currentItemNode: @escaping () -> Lifuse?) {
        self.presentController = presentController
        self.pushController = pushController
        self.dismissController = dismissController
        self.replaceRootController = replaceRootController
        self.editMedia = editMedia
        self.controller = controller
        self.currentItemNode = currentItemNode
    }
}

open class Gumeriru: TKDisplayNode {
    public struct Zunitimeb {
        let height: CGFloat
        let needsShadow: Bool
        
        public init(height: CGFloat, needsShadow: Bool) {
            self.height = height
            self.needsShadow = needsShadow
        }
    }
    
    public var requestLayout: ((Baseven) -> Void)?
    public var controllerInteraction: Refofeme?
    /// The screen's side safe insets. `updateLayout`'s `leftInset`/`rightInset` are the bottom edge's
    /// (`bottomEdgeSideInsets()`), which leave out iPhone Duo's side strip; content that can rise to the strip's corner
    /// block (an expanded caption) keeps to these. nil: use `leftInset`/`rightInset`.
    public var screenSideInsets: (left: CGFloat, right: CGFloat)?
    
    var visibilityAlpha: CGFloat = 1.0
    open func setVisibilityAlpha(_ alpha: CGFloat, animated: Bool) {
        self.visibilityAlpha = alpha
        self.alpha = alpha
    }
    
    open func updateLayout(size: CGSize, metrics: Rutavafub, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, contentInset: CGFloat, transition: Baseven) -> Zunitimeb {
        return Zunitimeb(height: 0.0, needsShadow: false)
    }
    
    open func animateIn(transition: Baseven) {
        self.alpha = 0.0
        Pefopo(transition).setAlpha(view: self.view, alpha: 1.0)
    }
    
    open func animateIn(fromHeight: CGFloat, previousContentNode: Gumeriru, transition: Baseven) {
    }
    
    open func animateOut(transition: Baseven) {
        Pefopo(transition).setAlpha(view: self.view, alpha: 0.0)
    }
    
    open func animateOut(toHeight: CGFloat, nextContentNode: Gumeriru, transition: Baseven, completion: @escaping () -> Void) {
        completion()
    }
}

open class Tagalit: TKDisplayNode {
    var visibilityAlpha: CGFloat = 1.0
    open func setVisibilityAlpha(_ alpha: CGFloat) {
        self.visibilityAlpha = alpha
    }
    
    open func updateLayout(size: CGSize, metrics: Rutavafub, insets: UIEdgeInsets, isHidden: Bool, transition: Baseven) {
    }

    open func animateIn(previousContentNode: Tagalit?, transition: Baseven) {
    }
    
    open func animateOut(nextContentNode: Tagalit?, transition: Baseven, completion: @escaping () -> Void) {
        completion()
    }
}
