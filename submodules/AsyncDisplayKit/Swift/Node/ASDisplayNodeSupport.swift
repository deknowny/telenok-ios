import Foundation
import UIKit
import QuartzCore
import ObjectiveC
@_exported import TKRenderCore

// AsyncDisplayKit in Swift (OD-352, group 13): the framework's public declarations besides TKDisplayNode itself —
// the block types, the protocols, the hierarchy state and the UIView/CALayer categories. Replaced:
// submodules/AsyncDisplayKit/Source/PublicHeaders/AsyncDisplayKit/*.h and TKDisplayNode.mm's categories at
// telenok-uniq2 3b0db125de (stock: telenok-main 591d0d8f40).

public typealias TKDisplayNodeViewBlock = () -> UIView
public typealias TKDisplayNodeViewControllerBlock = () -> UIViewController
public typealias TKDisplayNodeLayerBlock = () -> CALayer
public typealias TKDisplayNodeDidLoadBlock = (TKDisplayNode) -> Void
public typealias asdisplaynode_iscancelled_block_t = () -> Bool

/// The header names of the display view and layer (Swift/Core keeps them under its own names, registered with the
/// Objective-C runtime as `_TKDisplayView` and `_TKDisplayLayer`).
public typealias _TKDisplayView = TKRDisplayView
public typealias _TKDisplayLayer = TKRDisplayLayer

/// TKLocking.h: NSLocking with -tryLock.
@objc public protocol TKLocking: NSLocking {
    @objc(tryLock) func tryLock() -> Bool
}

/// Hierarchy state propagated from a node to all of its subnodes (TKDisplayNode+FrameworkPrivate.h).
public struct TKHierarchyState: OptionSet {
    public let rawValue: UInt

    public init(rawValue: UInt) {
        self.rawValue = rawValue
    }

    /// Set while a subnode moves between supernodes; hierarchy notifications are held off meanwhile.
    public static let transitioningSupernodes = TKHierarchyState(rawValue: 1 << 2)
}

/// Which UIResponder and layout methods a node subclass overrides (ASDisplayNodeInternal.h); the display view reads
/// it through `-methodOverrides`, so the bits are the stock's.
struct TKDisplayNodeMethodOverrides: OptionSet {
    let rawValue: UInt

    static let touchesBegan = TKDisplayNodeMethodOverrides(rawValue: 1 << 0)
    static let touchesCancelled = TKDisplayNodeMethodOverrides(rawValue: 1 << 1)
    static let touchesEnded = TKDisplayNodeMethodOverrides(rawValue: 1 << 2)
    static let touchesMoved = TKDisplayNodeMethodOverrides(rawValue: 1 << 3)
    static let calcSizeThatFits = TKDisplayNodeMethodOverrides(rawValue: 1 << 6)
    static let canBecomeFirstResponder = TKDisplayNodeMethodOverrides(rawValue: 1 << 7)
    static let becomeFirstResponder = TKDisplayNodeMethodOverrides(rawValue: 1 << 8)
    static let canResignFirstResponder = TKDisplayNodeMethodOverrides(rawValue: 1 << 9)
    static let resignFirstResponder = TKDisplayNodeMethodOverrides(rawValue: 1 << 10)
    static let isFirstResponder = TKDisplayNodeMethodOverrides(rawValue: 1 << 11)
}

/// UIGestureRecognizerDelegate's methods for a node (TKDisplayNode.h), with the Objective-C selectors of the header.
@objc public protocol TKGestureRecognizerDelegate: NSObjectProtocol {
    @objc(gestureRecognizerShouldBegin:)
    optional func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool
    @objc(gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc(gestureRecognizer:shouldRequireFailureOfGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc(gestureRecognizer:shouldBeRequiredToFailByGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc(gestureRecognizer:shouldReceiveTouch:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool
    @objc(gestureRecognizer:shouldReceivePress:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive press: UIPress) -> Bool
    @available(iOS 13.4, *)
    @objc(gestureRecognizer:shouldReceiveEvent:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive event: UIEvent) -> Bool
}

/// UIScrollViewDelegate's methods for a node (TKDisplayNode.h), with the Objective-C selectors of the header and the
/// Swift names its import gave them (`scrollViewShouldScroll(toTop:)`, not UIKit's spelling).
@objc public protocol TKScrollViewDelegate: NSObjectProtocol {
    @objc(scrollViewDidScroll:)
    optional func scrollViewDidScroll(_ scrollView: UIScrollView)
    @objc(scrollViewDidZoom:)
    optional func scrollViewDidZoom(_ scrollView: UIScrollView)
    @objc(scrollViewWillBeginDragging:)
    optional func scrollViewWillBeginDragging(_ scrollView: UIScrollView)
    @objc(scrollViewWillEndDragging:withVelocity:targetContentOffset:)
    optional func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>)
    @objc(scrollViewDidEndDragging:willDecelerate:)
    optional func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool)
    @objc(scrollViewWillBeginDecelerating:)
    optional func scrollViewWillBeginDecelerating(_ scrollView: UIScrollView)
    @objc(scrollViewDidEndDecelerating:)
    optional func scrollViewDidEndDecelerating(_ scrollView: UIScrollView)
    @objc(scrollViewDidEndScrollingAnimation:)
    optional func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView)
    @objc(viewForZoomingInScrollView:)
    optional func viewForZooming(in scrollView: UIScrollView) -> UIView?
    @objc(scrollViewWillBeginZooming:withView:)
    optional func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?)
    @objc(scrollViewDidEndZooming:withView:atScale:)
    optional func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat)
    @objc(scrollViewShouldScrollToTop:)
    optional func scrollViewShouldScroll(toTop scrollView: UIScrollView) -> Bool
    @objc(scrollViewDidScrollToTop:)
    optional func scrollViewDidScroll(toTop scrollView: UIScrollView)
    @objc(scrollViewDidChangeAdjustedContentInset:)
    optional func scrollViewDidChangeAdjustedContentInset(_ scrollView: UIScrollView)
    @objc(accessibilityScrollStatusForScrollView:)
    optional func accessibilityScrollStatus(for scrollView: UIScrollView) -> String?
    @objc(accessibilityAttributedScrollStatusForScrollView:)
    optional func accessibilityAttributedScrollStatus(for scrollView: UIScrollView) -> NSAttributedString?
}

/// The ASDK accessibility collector's cached answer for a node's view (Swift/Core/ASDisplayViewAccessibility.swift);
/// TKDisplayNode.h's C function. Main thread only.
public func ASDisplayNodeCachedAccessibilityElements(_ node: TKDisplayNode?) -> [Any]? {
    return asdkDisplayNodeCachedAccessibilityElements(node) as? [Any]
}

// MARK: - UIView / CALayer categories

// A weak reference through ASWeakProxy, as the stock's associated object: the node retains the view or layer. Used
// for views and layers that are not _TKDisplayView/_TKDisplayLayer; those two keep their own weak property under the
// same selector, which the runtime prefers.
private var asdkAssociatedNodeKey: UInt8 = 0

private func asdkAssociatedNode(_ owner: AnyObject) -> TKDisplayNode? {
    guard let proxy = objc_getAssociatedObject(owner, &asdkAssociatedNodeKey) else {
        return nil
    }
    // ASWeakProxy answers -isKindOfClass: for its target, so it is not cast dynamically; only a proxy is stored here.
    return unsafeBitCast(proxy as AnyObject, to: TKRWeakProxy.self).target as? TKDisplayNode
}

private func asdkSetAssociatedNode(_ owner: AnyObject, _ node: TKDisplayNode?) {
    let proxy = TKRWeakProxy.asdkWeakProxy(target: node)
    objc_setAssociatedObject(owner, &asdkAssociatedNodeKey, proxy, .OBJC_ASSOCIATION_RETAIN)
}

extension UIView {
    @objc(asyncdisplaykit_node) public dynamic var asyncdisplaykit_node: TKDisplayNode? {
        get {
            return asdkAssociatedNode(self)
        }
        @objc(setAsyncdisplaykit_node:) set {
            asdkSetAssociatedNode(self, newValue)
        }
    }

    /// Adds the node's view (or layer, for a layer-backed node), through the view's own node when it has one.
    @objc(addSubnode:) public dynamic func addSubnode(_ subnode: TKDisplayNode) {
        if subnode.isLayerBacked {
            // Call -addSubnode: so that we use the asyncdisplaykit_node path if possible.
            self.layer.addSubnode(subnode)
        } else {
            if let selfNode = self.asyncdisplaykit_node {
                selfNode.addSubnode(subnode)
            } else {
                if subnode.supernode != nil {
                    subnode.removeFromSupernode()
                }
                self.addSubview(subnode.view)
            }
        }
    }
}

extension CALayer {
    @objc(asyncdisplaykit_node) public dynamic var asyncdisplaykit_node: TKDisplayNode? {
        get {
            return asdkAssociatedNode(self)
        }
        @objc(setAsyncdisplaykit_node:) set {
            asdkSetAssociatedNode(self, newValue)
        }
    }

    @objc(addSubnode:) public dynamic func addSubnode(_ subnode: TKDisplayNode) {
        if let selfNode = self.asyncdisplaykit_node {
            selfNode.addSubnode(subnode)
        } else {
            if subnode.supernode != nil {
                subnode.removeFromSupernode()
            }
            self.addSublayer(subnode.layer)
        }
    }
}

// MARK: - Locks

/// The node's instance lock: a recursive mutex, as the stock's AS::RecursiveMutex (ASRecursiveUnfairLock). A node's
/// own methods re-enter it (a subclass's -calculateSizeThatFits: reads properties while measuring holds it).
final class TKRRecursiveMutex {
    private let mutex: UnsafeMutablePointer<pthread_mutex_t>

    init() {
        mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        var attributes = pthread_mutexattr_t()
        pthread_mutexattr_init(&attributes)
        pthread_mutexattr_settype(&attributes, PTHREAD_MUTEX_RECURSIVE)
        pthread_mutex_init(mutex, &attributes)
        pthread_mutexattr_destroy(&attributes)
    }

    deinit {
        pthread_mutex_destroy(mutex)
        mutex.deallocate()
    }

    @inline(__always) func lock() {
        pthread_mutex_lock(mutex)
    }

    @inline(__always) func unlock() {
        pthread_mutex_unlock(mutex)
    }

    @inline(__always) func tryLock() -> Bool {
        return pthread_mutex_trylock(mutex) == 0
    }
}

/// The stock's std::atomic members of a node (the synchronous flag, the display sentinel), read without the instance
/// lock: an unfair lock around each access.
final class TKRNodeAtomics {
    private let unfairLock: UnsafeMutablePointer<os_unfair_lock>
    private var synchronousValue = false
    private var displaySentinelValue: UInt32 = 0

    init() {
        unfairLock = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
        unfairLock.initialize(to: os_unfair_lock())
    }

    deinit {
        unfairLock.deinitialize(count: 1)
        unfairLock.deallocate()
    }

    var synchronous: Bool {
        get {
            os_unfair_lock_lock(unfairLock)
            defer { os_unfair_lock_unlock(unfairLock) }
            return synchronousValue
        }
        set {
            os_unfair_lock_lock(unfairLock)
            synchronousValue = newValue
            os_unfair_lock_unlock(unfairLock)
        }
    }

    var displaySentinel: UInt32 {
        os_unfair_lock_lock(unfairLock)
        defer { os_unfair_lock_unlock(unfairLock) }
        return displaySentinelValue
    }

    /// `++_displaySentinel` (std::atomic_uint wraps).
    func incrementDisplaySentinel() -> UInt32 {
        os_unfair_lock_lock(unfairLock)
        defer { os_unfair_lock_unlock(unfairLock) }
        displaySentinelValue &+= 1
        return displaySentinelValue
    }
}

/// A reference the stock's nonnull getters returned as nil (a layer-backed node's -view, a deallocating node's
/// -view/-layer): Objective-C handed nil through the nonnull annotation, so Swift callers got the same null
/// reference. Kept so behaviour stays the stock's.
@inline(__always) func asdkNullReference<T: AnyObject>(_ type: T.Type) -> T {
    return unsafeBitCast(Optional<T>.none, to: T.self)
}
