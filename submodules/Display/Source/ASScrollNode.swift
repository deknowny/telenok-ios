import Foundation
import UIKit
import TKRender

// The scroll node in Swift, replacing AsyncDisplayKit's Objective-C TKScrollNode/TKScrollView
// (submodules/AsyncDisplayKit/Source/TKScrollNode.mm @591d0d8f40 telenok-main). Same name and API for the screens.
// The stock's automaticallyManagesContentSize/scrollableDirections (layout-spec sizing) had no users and are not kept:
// with them off the stock's calculateLayoutThatFits: and layout were the plain node's.

/// A UIScrollView on the node's display layer that enters and leaves the node's hierarchy with its window.
private final class TKScrollView: UIScrollView {
    override class var layerClass: AnyClass {
        return _TKDisplayLayer.self
    }

    private var scrollNode: TKScrollNode? {
        return self.asyncdisplaykit_node as? TKScrollNode
    }

    override func touchesShouldCancel(in view: UIView) -> Bool {
        if let scrollNode = self.scrollNode, scrollNode.canCancelAllTouchesInViews {
            return true
        }
        return super.touchesShouldCancel(in: view)
    }

    // _TKDisplayView's behaviour: the node enters its hierarchy before the view gets a window and leaves after.
    override func willMove(toWindow newWindow: UIWindow?) {
        if let node = self.asyncdisplaykit_node, newWindow != nil, !node.isInHierarchy {
            node.__enterHierarchy()
        }
    }

    override func didMoveToWindow() {
        if let node = self.asyncdisplaykit_node, self.window == nil, node.isInHierarchy {
            node.__exitHierarchy()
        }
    }

    override var accessibilityElements: [Any]? {
        get {
            return self.asyncdisplaykit_node?.accessibilityElements
        }
        set {
            super.accessibilityElements = newValue
        }
    }
}

/// A node that wraps UIScrollView.
open class TKScrollNode: TKDisplayNode {
    private let stateLock = NSLock()
    private var _canCancelAllTouchesInViews = false

    /// Touches in the content are cancelled when the scroll view starts dragging, whatever the content view is.
    public var canCancelAllTouchesInViews: Bool {
        get {
            self.stateLock.lock()
            defer { self.stateLock.unlock() }
            return self._canCancelAllTouchesInViews
        }
        set {
            self.stateLock.lock()
            self._canCancelAllTouchesInViews = newValue
            self.stateLock.unlock()
        }
    }

    override public init() {
        super.init()
        self.setViewBlock({
            return TKScrollView()
        })
    }

    /// The node's UIScrollView.
    override open var view: UIScrollView {
        return super.view as! UIScrollView
    }
}
