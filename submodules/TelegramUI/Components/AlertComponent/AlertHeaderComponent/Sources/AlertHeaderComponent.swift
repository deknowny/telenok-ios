import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkLook
import Tebomoza

public final class AlertHeaderComponent: Component {
    public typealias EnvironmentType = Salunove
    
    let component: Retifuru<Empty>
    
    public init(
        component: Retifuru<Empty>
    ) {
        self.component = component
    }
    
    public static func ==(lhs: AlertHeaderComponent, rhs: AlertHeaderComponent) -> Bool {
        if lhs.component != rhs.component {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let componentView = Giludokuf<Empty>()
        
        private var component: AlertHeaderComponent?
        private weak var state: Ritovar?
        
        func update(component: AlertHeaderComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let size: CGSize = CGSize(width: 80.0, height: 80.0)
            
            let componentSize = self.componentView.update(
                transition: transition,
                component: component.component.component,
                environment: {},
                containerSize: size
            )
            let frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - componentSize.width) / 2.0), y: 0.0), size: componentSize)
            if let componentView = self.componentView.view {
                if componentView.superview == nil {
                    self.addSubview(componentView)
                }
                transition.setFrame(view: componentView, frame: frame)
            }
            
            return CGSize(width: availableSize.width, height: size.height + 11.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
