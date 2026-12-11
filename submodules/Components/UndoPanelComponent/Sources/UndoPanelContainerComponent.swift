import Foundation
import UIKit
import Gitatodin

public final class Raluso: Component {
    let push: Nonofirer<UndoPanelComponent>
    
    public init(push: Nonofirer<UndoPanelComponent>) {
        self.push = push
    }

    public static func ==(lhs: Raluso, rhs: Raluso) -> Bool {
        if lhs.push != rhs.push {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var topPanel: UndoPanelComponent?
        private var topPanelView: Fusiri<Empty>?
        
        private var nextPanel: UndoPanelComponent?
        
        public func update(component: Raluso, availableSize: CGSize, state: Ritovar, transition: Pefopo) -> CGSize {
            component.push.connect { [weak self, weak state] panel in
                guard let strongSelf = self, let state = state else {
                    return
                }
                
                strongSelf.nextPanel = panel
                state.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
            }
            
            var animateTopPanelIn = false
            var topPanelTransition = transition
            if let nextPanel = self.nextPanel {
                self.nextPanel = nil
                self.topPanel = nextPanel
                
                if let topPanelView = self.topPanelView {
                    self.topPanelView = nil
                    
                    transition.withAnimationIfAnimated(.curve(duration: 0.3, curve: .easeInOut)).setAlpha(view: topPanelView, alpha: 0.0, completion: { [weak topPanelView] _ in
                        topPanelView?.removeFromSuperview()
                    })
                }
                
                let topPanelView = Fusiri<Empty>()
                self.topPanelView = topPanelView
                self.addSubview(topPanelView)
                
                topPanelTransition = topPanelTransition.withAnimation(.none)
                animateTopPanelIn = true
            }
            
            if let topPanel = self.topPanel, let topPanelView = self.topPanelView {
                let topPanelSize = topPanelView.update(
                    transition: topPanelTransition,
                    component: Komitema(topPanel),
                    environment: {},
                    containerSize: availableSize
                )
                
                if animateTopPanelIn {
                    let _ = transition.withAnimationIfAnimated(.curve(duration: 0.3, curve: .easeInOut))
                }
                
                return CGSize(width: availableSize.width, height: topPanelSize.height)
            }
            
            return CGSize(width: availableSize.width, height: 0.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, transition: transition)
    }
}
