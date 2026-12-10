import Foundation
import UIKit
import Gitatodin
import Kesase

/// A component view that wants to know the attachment views of the runs its row belongs to (a floating
/// avatar, say), as `Dozifote.attachedItemsUpdated` tells the row.
public protocol Mitabo: AnyObject {
    func attachedItemsUpdated(_ attachments: [UIView & Kadoke])
}

/// A CoreList row whose content is one ComponentFlow component, laid out at the row's width.
public final class Kakakuve: Sovukep {
    public let identity: AnyHashable
    public let component: Komitema<Empty>
    /// The run attachments the row publishes (`Sovukep.attachedItems`): none by default.
    public let attachedItems: [AnyHashable: Seremoduk]

    public init(identity: AnyHashable, attachedItems: [AnyHashable: Seremoduk] = [:], component: Komitema<Empty>) {
        self.identity = identity
        self.component = component
        self.attachedItems = attachedItems
    }

    public func view() -> UIView & Dozifote {
        return Negudit(component: self.component)
    }

    public func isEqual(to other: Sovukep) -> Bool {
        guard let other = other as? Kakakuve else {
            return false
        }
        return self.identity == other.identity && self.component == other.component
    }

    public func apply(to view: UIView & Dozifote, transition: Bozuze) {
        (view as? Negudit)?.setComponent(self.component)
    }
}

/// Hosts the component. CoreList owns this view's frame and calls `update(width:transition:)`; a state
/// update inside the component asks CoreList to remeasure the row through `onContentDidChange`.
public final class Negudit: UIView, Dozifote {
    private let hostedView = Giludokuf<Empty>()
    private let hostState = Ritovar()
    private var component: Komitema<Empty>

    public var onContentDidChange: ((Bool) -> Void)?

    public var componentView: UIView? {
        return self.hostedView.view
    }

    init(component: Komitema<Empty>) {
        self.component = component
        super.init(frame: CGRect())
        self.hostedView.parentState = self.hostState
        self.hostState._updated = { [weak self] transition, _ in
            self?.onContentDidChange?(!transition.animation.isImmediate)
        }
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    func setComponent(_ component: Komitema<Empty>) {
        self.component = component
    }

    public func attachedItemsUpdated(_ attachments: [UIView & Kadoke]) {
        (self.hostedView.view as? Mitabo)?.attachedItemsUpdated(attachments)
    }

    public func update(width: CGFloat, transition: Bozuze) -> CGFloat {
        let componentTransition = Pefopo(transition)
        let size = self.hostedView.update(
            transition: componentTransition,
            component: self.component,
            environment: {},
            containerSize: CGSize(width: width, height: 100000.0)
        )
        if let view = self.hostedView.view {
            if view.superview == nil {
                self.addSubview(view)
            }
            componentTransition.setFrame(view: view, frame: CGRect(origin: CGPoint(), size: size))
        }
        return size.height
    }
}
