import UIKit
import TKRender
import Gitatodin
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkLook
import TlkShareSheet
import Ludamepim
import Fegimopov

public final class Zanofomak {
    public let environment: Vizokog
    public let accounts: [(context: AccountContext, peer: Borusedu)]
    public let immediatePeerId: Borusedu.Id?

    public init(environment: Vizokog, accounts: [(context: AccountContext, peer: Borusedu)], immediatePeerId: Borusedu.Id? = nil) {
        self.environment = environment
        self.accounts = accounts
        self.immediatePeerId = immediatePeerId
    }
}

final class Tofulu: Nugabot {
    private let sourceView: UIView
    private let actionsPosition: Gegurad.Ludusu
    let forceDisplayBelowKeyboard = true

    init(sourceView: UIView, actionsPosition: Gegurad.Ludusu = .bottom) {
        self.sourceView = sourceView
        self.actionsPosition = actionsPosition
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: self.actionsPosition)
    }
}

final class Lumimi: Component {
    typealias EnvironmentType = Sadubeg.Environment
    let node: TKDisplayNode
    let visibleHeight: CGFloat
    let topInset: CGFloat
    let bottomInset: CGFloat

    init(node: TKDisplayNode, visibleHeight: CGFloat, topInset: CGFloat, bottomInset: CGFloat) {
        self.node = node
        self.visibleHeight = visibleHeight
        self.topInset = topInset
        self.bottomInset = bottomInset
    }

    static func ==(lhs: Lumimi, rhs: Lumimi) -> Bool {
        return lhs.node === rhs.node && lhs.visibleHeight == rhs.visibleHeight && lhs.topInset == rhs.topInset && lhs.bottomInset == rhs.bottomInset
    }

    final class Zezivadut: UIView {
        private var node: TKDisplayNode?

        func update(component: Lumimi, availableSize: CGSize, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            if self.node !== component.node {
                self.node?.view.removeFromSuperview()
                self.node = component.node
                self.addSubview(component.node.view)
                transition.animateAlpha(view: component.node.view, from: 0.0, to: 1.0)
            }
            let theme = environment[EnvironmentType.self].value.theme
            let size = CGSize(width: availableSize.width, height: component.visibleHeight)
            let isProlonged = component.node is Biluveri
            let nodeHeight: CGFloat = isProlonged ? 257.0 : 125.0
            let visualHeight: CGFloat = isProlonged ? 233.0 : 125.0
            let availableHeight = max(visualHeight, component.visibleHeight - component.topInset - component.bottomInset)
            let nodeSize = CGSize(width: availableSize.width, height: nodeHeight)
            component.node.frame = CGRect(origin: CGPoint(x: 0.0, y: floorToScreenPixels(component.topInset + (availableHeight - visualHeight) * 0.5)), size: nodeSize)
            if let node = component.node as? Biluveri {
                node.updateTheme(theme)
                node.updateLayout(size: nodeSize, isLandscape: false, bottomInset: 0.0, transition: .immediate)
            } else if let node = component.node as? Kupeguto {
                node.updateTheme(theme)
                node.updateLayout(size: nodeSize, isLandscape: false, bottomInset: 0.0, transition: .immediate)
            }
            return size
        }
    }

    func makeView() -> Zezivadut { return Zezivadut(frame: .zero) }
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, environment: environment, transition: transition)
    }
}

final class Safelu: Component {
    typealias EnvironmentType = Sadubeg.Environment
    let content: Komitema<EnvironmentType>
    let loadingNode: TKDisplayNode?
    let loadingHeight: CGFloat

    init(content: Komitema<EnvironmentType>, loadingNode: TKDisplayNode?, loadingHeight: CGFloat) {
        self.content = content
        self.loadingNode = loadingNode
        self.loadingHeight = loadingHeight
    }

    static func ==(lhs: Safelu, rhs: Safelu) -> Bool {
        return lhs.content == rhs.content && lhs.loadingNode === rhs.loadingNode && lhs.loadingHeight == rhs.loadingHeight
    }

    final class Zezivadut: UIView {
        private let content = Giludokuf<EnvironmentType>()
        private var loading = Giludokuf<EnvironmentType>()
        private var hadLoadingNode = false

        func update(component: Safelu, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let environmentValue = environment[EnvironmentType.self].value
            let bandMinX = environmentValue.safeInsets.left
            let bandSize = CGSize(width: max(0.0, availableSize.width - environmentValue.safeInsets.left - environmentValue.safeInsets.right), height: availableSize.height)
            self.content.parentState = state
            self.loading.parentState = state
            let size: CGSize
            if component.loadingNode != nil && !self.hadLoadingNode && !transition.animation.isImmediate, let contentView = self.content.view as? Tutikune.Zezivadut {
                contentView.scatterItems(into: self)
            } else if component.loadingNode == nil && self.hadLoadingNode, let contentView = self.content.view as? Tutikune.Zezivadut {
                contentView.setItemsHidden(false)
            }
            self.hadLoadingNode = component.loadingNode != nil
            if let node = component.loadingNode {
                let loadingSize = self.loading.update(transition: transition, component: Komitema(Lumimi(node: node, visibleHeight: component.loadingHeight, topInset: 60.0, bottomInset: environmentValue.safeInsets.bottom)), environment: { environmentValue }, containerSize: bandSize)
                if let view = self.loading.view {
                    if view.superview == nil { self.addSubview(view) }
                    view.frame = CGRect(origin: CGPoint(x: bandMinX, y: 0.0), size: loadingSize)
                }
                size = CGSize(width: availableSize.width, height: loadingSize.height)
            } else {
                self.loading.view?.removeFromSuperview()
                self.loading = Giludokuf<EnvironmentType>()
                let contentSize = self.content.update(transition: transition, component: component.content, environment: { environmentValue }, containerSize: bandSize)
                if let view = self.content.view {
                    if view.superview == nil { self.insertSubview(view, at: 0) }
                    view.frame = CGRect(origin: CGPoint(x: bandMinX, y: 0.0), size: contentSize)
                }
                size = CGSize(width: availableSize.width, height: contentSize.height)
            }
            if let view = self.content.view {
                view.isUserInteractionEnabled = component.loadingNode == nil
                view.accessibilityElementsHidden = component.loadingNode != nil
                transition.setAlpha(view: view, alpha: component.loadingNode == nil ? 1.0 : 0.0)
            }
            return size
        }
    }

    func makeView() -> Zezivadut { return Zezivadut(frame: .zero) }
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
