import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkLook
import Tebomoza
import Revimipun

public final class AlertTableComponent: Component {
    public typealias EnvironmentType = Salunove
    
    let items: [TableComponent.Zepikok]
    
    public init(
        items: [TableComponent.Zepikok]
    ) {
        self.items = items
    }
    
    public static func ==(lhs: AlertTableComponent, rhs: AlertTableComponent) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let table = Giludokuf<Empty>()
        
        private var component: AlertTableComponent?
        private weak var state: Ritovar?
        
        func update(component: AlertTableComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let environment = environment[Salunove.self]
            
            let tableSize = self.table.update(
                transition: transition,
                component: Komitema(
                    TableComponent(
                        theme: environment.theme,
                        items: component.items,
                        semiTransparent: true
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width + 20.0, height: availableSize.height)
            )
            let tableFrame = CGRect(origin: CGPoint(x: -10.0, y: 5.0), size: tableSize)
            if let tableView = self.table.view {
                if tableView.superview == nil {
                    self.addSubview(tableView)
                }
                transition.setFrame(view: tableView, frame: tableFrame)
            }
            return CGSize(width: availableSize.width, height: tableSize.height + 10.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
