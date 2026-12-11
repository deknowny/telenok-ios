import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Mokuketo
import Pupedubud

/// The chat list's proxy status as a bar button's content (`NavigationBarComponent.Button.Content.custom`):
/// a 30pt `Rofipofa` centered in a 44pt cell. The bar handles taps and highlight.
public final class Virime: Component {
    public typealias EnvironmentType = Lebukog

    public let theme: Totetudes
    public let status: Nesozepo

    public init(theme: Totetudes, status: Nesozepo) {
        self.theme = theme
        self.status = status
    }

    public static func ==(lhs: Virime, rhs: Virime) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.status != rhs.status {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var proxyNode: Rofipofa?

        func update(component: Virime, availableSize: CGSize, state: Ritovar, environment: Environment<Lebukog>, transition: Pefopo) -> CGSize {
            let proxyNode: Rofipofa
            if let current = self.proxyNode {
                proxyNode = current
            } else {
                proxyNode = Rofipofa(theme: component.theme)
                proxyNode.isUserInteractionEnabled = false
                self.proxyNode = proxyNode
                self.addSubnode(proxyNode)
            }

            let size = CGSize(width: 44.0, height: availableSize.height)
            let proxySize = CGSize(width: 30.0, height: 30.0)

            proxyNode.theme = component.theme
            proxyNode.status = component.status

            proxyNode.frame = CGRect(origin: CGPoint(x: floor((size.width - proxySize.width) / 2.0), y: floor((availableSize.height - proxySize.height) / 2.0)), size: proxySize)

            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Lebukog>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
