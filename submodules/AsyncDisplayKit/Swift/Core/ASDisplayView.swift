import Foundation
import UIKit
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): _TKDisplayView, the UIView of every view-backed TKDisplayNode, with its
// UIAccessibilityContainer and UIAccessibilityAction categories (they share the view's state). Same runtime name and
// selectors; the Swift screens see it as AsyncDisplayKit's `_TKDisplayView` (Swift/Node).
// The node is AnyObject here (this module cannot import AsyncDisplayKit); its methods go through IMPs.
// Replaced: submodules/AsyncDisplayKit/Source/_TKDisplayView.mm and the _TKDisplayView categories of
// _ASDisplayViewAccessiblity.mm at telenok-main 42591cffda.

// TKDisplayNodeMethodOverrides (ASDisplayNodeInternal.h@42591cffda): what a node subclass overrides.
private enum ASDKNodeMethodOverride {
    static let touchesBegan: UInt = 1 << 0
    static let touchesCancelled: UInt = 1 << 1
    static let touchesEnded: UInt = 1 << 2
    static let touchesMoved: UInt = 1 << 3
    static let canBecomeFirstResponder: UInt = 1 << 7
    static let becomeFirstResponder: UInt = 1 << 8
    static let canResignFirstResponder: UInt = 1 << 9
    static let resignFirstResponder: UInt = 1 << 10
    static let isFirstResponder: UInt = 1 << 11
}

// _ASDisplayViewMethodOverrides: what a _TKDisplayView subclass overrides.
private enum ASDKViewMethodOverride {
    static let canBecomeFirstResponder: UInt = 1 << 0
    static let becomeFirstResponder: UInt = 1 << 1
    static let canResignFirstResponder: UInt = 1 << 2
    static let resignFirstResponder: UInt = 1 << 3
    static let isFirstResponder: UInt = 1 << 4
}

// The stock computes these once per class in +initialize; here once per class on first use, under a lock.
private final class ASDKViewMethodOverridesCache: @unchecked Sendable {
    let lock = NSLock()
    var values: [ObjectIdentifier: UInt] = [:]
}

private let asdkViewMethodOverridesCache = ASDKViewMethodOverridesCache()

private func asdkViewMethodOverrides(_ viewClass: AnyClass) -> UInt {
    let cache = asdkViewMethodOverridesCache
    let key = ObjectIdentifier(viewClass)
    cache.lock.lock()
    if let value = cache.values[key] {
        cache.lock.unlock()
        return value
    }
    cache.lock.unlock()

    let base: AnyClass = TKRDisplayView.self
    var overrides: UInt = 0
    if asdkSubclassOverridesSelector(base, viewClass, #selector(getter: UIResponder.canBecomeFirstResponder)).boolValue {
        overrides |= ASDKViewMethodOverride.canBecomeFirstResponder
    }
    if asdkSubclassOverridesSelector(base, viewClass, #selector(UIResponder.becomeFirstResponder)).boolValue {
        overrides |= ASDKViewMethodOverride.becomeFirstResponder
    }
    if asdkSubclassOverridesSelector(base, viewClass, #selector(getter: UIResponder.canResignFirstResponder)).boolValue {
        overrides |= ASDKViewMethodOverride.canResignFirstResponder
    }
    if asdkSubclassOverridesSelector(base, viewClass, #selector(UIResponder.resignFirstResponder)).boolValue {
        overrides |= ASDKViewMethodOverride.resignFirstResponder
    }
    if asdkSubclassOverridesSelector(base, viewClass, #selector(getter: UIResponder.isFirstResponder)).boolValue {
        overrides |= ASDKViewMethodOverride.isFirstResponder
    }

    cache.lock.lock()
    cache.values[key] = overrides
    cache.lock.unlock()
    return overrides
}

// Node messages with arguments, through the node's IMP (a nil or non-responding node answers nil/NO/zero).
private typealias ASDKUIntGetterIMP = @convention(c) (AnyObject, Selector) -> UInt
private typealias ASDKObjectArgIMP = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
private typealias ASDKObjectArgBoolIMP = @convention(c) (AnyObject, Selector, AnyObject?) -> ObjCBool
private typealias ASDKTouchesIMP = @convention(c) (AnyObject, Selector, NSSet, UIEvent?) -> Void
private typealias ASDKHitTestIMP = @convention(c) (AnyObject, Selector, CGPoint, UIEvent?) -> Unmanaged<UIView>?
private typealias ASDKPointInsideIMP = @convention(c) (AnyObject, Selector, CGPoint, UIEvent?) -> ObjCBool
private typealias ASDKRectArgIMP = @convention(c) (AnyObject, Selector, CGRect) -> Void
// -_layoutSizeThatFits:(ASSizeRange): ASSizeRange is { CGSize min; CGSize max; }, four CGFloats like CGRect, so it
// travels in the same registers; the CGRect here carries (min.width, min.height, max.width, max.height).
private typealias ASDKLayoutSizeThatFitsIMP = @convention(c) (AnyObject, Selector, CGRect) -> CGSize
private typealias ASDKScrollIMP = @convention(c) (AnyObject, Selector, Int) -> ObjCBool

private func asdkIMP(_ receiver: AnyObject?, _ selector: Selector) -> (AnyObject, IMP)? {
    guard let receiver, let method = class_getInstanceMethod(object_getClass(receiver), selector) else {
        return nil
    }
    return (receiver, method_getImplementation(method))
}

private enum ASDKViewNodeSelector {
    static let methodOverrides = Selector(("methodOverrides"))
    static let isInHierarchy = Selector(("isInHierarchy"))
    static let enterHierarchy = Selector((tlkLit("gwbrwblgvuhwm7lb3ftmbno55a")))
    static let exitHierarchy = Selector(("__exitHierarchy"))
    static let isLayerBacked = Selector(("isLayerBacked"))
    static let view = Selector(("view"))
    static let addSubnode = Selector(("_addSubnode:"))
    static let removeFromSupernode = Selector((tlkLit("ade3uzgyutbsnxmvzp24q73wtliwqms4")))
    static let layoutSizeThatFits = Selector(("_layoutSizeThatFits:"))
    static let setThreadSafeBounds = Selector((tlkLit("ftpkwxo7udbqds5jy7anqtl4txiwgjid")))
    static let nodeViewDidAddGestureRecognizer = Selector((tlkLit("wjpecyc7xlivbji7czaknwiuxxd3yieomsvx2eibfdvj2w3dmq")))
    static let touchesBegan = Selector((tlkLit("bjleoiyxkuremjcbl4s556xhp37of6uoqptdu")))
    static let touchesMoved = Selector((tlkLit("bjleoiyxkureslsqlmx556xhp37of6uoqptdu")))
    static let touchesEnded = Selector((tlkLit("bjleoiyxkurecl2clmx556xhp37of6uoqptdu")))
    static let touchesCancelled = Selector((tlkLit("5g3zbej5ugnxxjiglqrshpn4vtzitksn4k6ca77kvlta")))
    static let hitTest = Selector(("hitTest:withEvent:"))
    static let pointInside = Selector(("pointInside:withEvent:"))
    static let gestureRecognizerShouldBegin = Selector((tlkLit("ndazwaeq5jyt7m3bwsol7c2d6shcyynmhppbf5hcyuzevda")))
    static let tintColorDidChange = Selector((tlkLit("vhpadmijv2w4iir5wpkplurvd4ab2")))
    static let safeAreaInsetsDidChange = Selector((tlkLit("bvmfijj6ii2gkccijuxjb7wkmpzojzekqp2wk")))
    static let canBecomeFirstResponder = Selector((tlkLit("dvmfyaq2km7gsjdak44zp6o4n7s5py4frh3xe")))
    static let becomeFirstResponder = Selector((tlkLit("hxplyzw2w7qatxmj2l2nq7ddq7iwgm2l")))
    static let canResignFirstResponder = Selector((tlkLit("dvmfyeq2im4ggl3ak44zp6o4n7s5py4frh3xe")))
    static let resignFirstResponder = Selector((tlkLit("fxpkyygqxtqatxmj2l2nq7ddq7iwgm2l")))
    static let isFirstResponder = Selector((tlkLit("aoxtqataxmexy4lx3nunzmwq4m")))
    static let nodeCanBecomeFirstResponder = Selector((tlkLit("had5puszuxbeigwrbcisu4ttz2n6qiskzt3plqaw")))
    static let nodeBecomeFirstResponder = Selector((tlkLit("krvxug3sd6jia6azvakncfvpbrb6b4bkxqwq")))
    static let nodeCanResignFirstResponder = Selector((tlkLit("had5puszwxbfihg3aoisu4ttz2n6qiskzt3plqaw")))
    static let nodeResignFirstResponder = Selector((tlkLit("krvwug3cdgmiw6azvakncfvpbrb6b4bkxqwq")))
    static let nodeIsFirstResponder = Selector((tlkLit("qluannqmvcz5qjblx7b4nvj2cubau")))
    static let accessibilityElementDidBecomeFocused = Selector((tlkLit("jnmncjomezobwcte4mcsumrkfghejrgabettisewxqpa4oywv2vfxdzdva")))
    static let accessibilityActivate = Selector((tlkLit("ow6usettsgv7evctzjy7gjdtju2hj3yela")))
    static let accessibilityIncrement = Selector((tlkLit("njlxwg3caoliovy4wmj5ydnedra6v4zlw4vq")))
    static let accessibilityDecrement = Selector((tlkLit("njlxwg3caoliovy4wmj5yafpdra6v4zlw4vq")))
    static let accessibilityScroll = Selector((tlkLit("h3mly3geuhhqfruwz7jmixdqtligwoqd")))
    static let accessibilityPerformEscape = Selector((tlkLit("54pw2v3utlevtuqq46ngq6e5vqpyjehjo7a7fbvf2a")))
    static let accessibilityPerformMagicTap = Selector((tlkLit("xl6isr4z3prksznz7m4oyunzbeb7out6qmiy2cg4frwko")))
}

private func asdkNodeMethodOverrides(_ node: AnyObject?) -> UInt {
    guard let (receiver, implementation) = asdkIMP(node, ASDKViewNodeSelector.methodOverrides) else {
        return 0
    }
    return unsafeBitCast(implementation, to: ASDKUIntGetterIMP.self)(receiver, ASDKViewNodeSelector.methodOverrides)
}

private func asdkNodeTouches(_ node: AnyObject?, _ selector: Selector, _ touches: Set<UITouch>, _ event: UIEvent?) {
    guard let (receiver, implementation) = asdkIMP(node, selector) else {
        return
    }
    unsafeBitCast(implementation, to: ASDKTouchesIMP.self)(receiver, selector, touches as NSSet, event)
}

private func asdkNodeObjectArg(_ node: AnyObject?, _ selector: Selector, _ argument: AnyObject?) {
    guard let (receiver, implementation) = asdkIMP(node, selector) else {
        return
    }
    unsafeBitCast(implementation, to: ASDKObjectArgIMP.self)(receiver, selector, argument)
}

private func asdkNodeObjectArgBool(_ node: AnyObject?, _ selector: Selector, _ argument: AnyObject?) -> Bool {
    guard let (receiver, implementation) = asdkIMP(node, selector) else {
        return false
    }
    return unsafeBitCast(implementation, to: ASDKObjectArgBoolIMP.self)(receiver, selector, argument).boolValue
}

@objc(_TKDisplayView)
open class TKRDisplayView: UIView {
    // The header's real property over the UIView category's associated object.
    @objc(asyncdisplaykit_node) public weak var asdkNode: AnyObject?

    // Keep the node alive while its view is in a view hierarchy. If you create a view, add its layer to a layer
    // hierarchy, then release the view, the layer retains the view to prevent a crash; this replicates that for nodes.
    private var keepaliveNode: AnyObject?

    private var inHitTest = false
    private var inPointInside = false
    private var accessibilityElementsValue: [Any]?
    private var methodOverrides: UInt = 0

    open override class var layerClass: AnyClass {
        return TKRDisplayLayer.self
    }

    // MARK: - NSObject Overrides

    public override init(frame: CGRect) {
        super.init(frame: frame)
        methodOverrides = asdkViewMethodOverrides(type(of: self))
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        methodOverrides = asdkViewMethodOverrides(type(of: self))
    }

    // MARK: - UIView Overrides

    open override func willMove(toWindow newWindow: UIWindow?) {
        let node = asdkNode // Strong reference to the weak node.
        let visible = newWindow != nil
        if visible && !asdkMessageBool(node, ASDKViewNodeSelector.isInHierarchy) {
            asdkMessageVoid(node, ASDKViewNodeSelector.enterHierarchy)
        }
    }

    open override func didMoveToWindow() {
        let node = asdkNode
        let visible = window != nil
        if !visible && asdkMessageBool(node, ASDKViewNodeSelector.isInHierarchy) {
            asdkMessageVoid(node, ASDKViewNodeSelector.exitHierarchy)
        }
    }

    open override func willMove(toSuperview newSuperview: UIView?) {
        // Keep the node alive while the view is in a view hierarchy, so async-drawing views can always display their
        // contents while visible, and the node's lifecycle follows the view's.
        let node = asdkNode
        let currentSuperview = superview
        if currentSuperview == nil && newSuperview != nil {
            keepaliveNode = node
        }

        if let newSuperview {
            let supernode = asdkMessageObject(node, TKRNodeSelector.supernode)
            let supernodeLoaded = asdkMessageBool(supernode, TKRNodeSelector.isNodeLoaded)
            assert(!asdkMessageBool(supernode, ASDKViewNodeSelector.isLayerBacked), tlkLit("e7iq77w2sr7oumloks64rk3ydxqzocw4wexxfizf7pal3v7pg3nad2peeriiixaspwcyyxdo2cvf367zpq4sihc63ycm6dn2w3b6rs3pwb4xzlbgxqba"))

            var needsSupernodeUpdate = false
            if let supernode {
                if supernodeLoaded {
                    if asdkMessageBool(supernode, ASDKViewNodeSelector.isLayerBacked) {
                        // See -didMoveToSuperview. Should be avoided, but possible with app-level coding errors.
                        needsSupernodeUpdate = asdkMessageObject(supernode, TKRNodeSelector.layer) !== newSuperview.layer
                    } else {
                        // Compensate for users directly messing with views by hitching up to any new supernode.
                        needsSupernodeUpdate = asdkMessageObject(supernode, ASDKViewNodeSelector.view) !== newSuperview
                    }
                } else {
                    needsSupernodeUpdate = true
                }
            } else {
                // No supernode and now in a view hierarchy: hook up to a supernode if there is one.
                needsSupernodeUpdate = true
            }

            if needsSupernodeUpdate {
                // -removeFromSupernode is called by -addSubnode:, if it is needed.
                let newSupernode = asdkMessageObject(newSuperview, TKRNodeSelector.asyncdisplaykitNode)
                asdkNodeObjectArg(newSupernode, ASDKViewNodeSelector.addSubnode, node)
            }
        }
    }

    open override func didMoveToSuperview() {
        let node = asdkNode
        let superview = self.superview
        if superview == nil {
            // Clearing keepaliveNode may deallocate the node; leave the display state first (-didMoveToWindow may come
            // after the node is gone), as the API guarantees.
            if asdkMessageBool(node, ASDKViewNodeSelector.isInHierarchy) {
                asdkMessageVoid(node, ASDKViewNodeSelector.exitHierarchy)
            }
            keepaliveNode = nil
        }

        let supernode = asdkMessageObject(node, TKRNodeSelector.supernode)
        assert(!asdkMessageBool(supernode, ASDKViewNodeSelector.isLayerBacked), tlkLit("twsapdrc4u6fgxpq2mehenfqcxod2c2ejtrxcqmx2vcydm5mnh644gqztsx5oj4xg67gnnvkyfhurizleaxot7n4xnamwz65glcq"))

        if let supernode {
            assert(asdkMessageBool(node, TKRNodeSelector.isNodeLoaded))
            let supernodeLoaded = asdkMessageBool(supernode, TKRNodeSelector.isNodeLoaded)
            var needsSupernodeRemoval = false

            if let superview {
                // If the new superview is not the supernode's view, or the supernode has no view, disconnect.
                if supernodeLoaded {
                    if asdkMessageBool(supernode, ASDKViewNodeSelector.isLayerBacked) {
                        // Not supported, but possible in production with assertions off; behave as well as feasible.
                        needsSupernodeRemoval = asdkMessageObject(supernode, TKRNodeSelector.layer) !== superview.layer
                    } else {
                        needsSupernodeRemoval = asdkMessageObject(supernode, ASDKViewNodeSelector.view) !== superview
                    }
                } else {
                    needsSupernodeRemoval = true
                }
            } else {
                // Supernode loaded but no superview: the user likely removed us manually, so disconnect.
                needsSupernodeRemoval = supernodeLoaded
            }

            if needsSupernodeRemoval {
                // The node only disconnects from its supernode here, it does not removeFromSuperview.
                asdkMessageVoid(node, ASDKViewNodeSelector.removeFromSupernode)
            }
        }
    }

    open override func sizeThatFits(_ size: CGSize) -> CGSize {
        // ASSizeRangeMake(size): min = max = size.
        guard let (receiver, implementation) = asdkIMP(asdkNode, ASDKViewNodeSelector.layoutSizeThatFits) else {
            return super.sizeThatFits(size)
        }
        let range = CGRect(x: size.width, y: size.height, width: size.width, height: size.height)
        return unsafeBitCast(implementation, to: ASDKLayoutSizeThatFitsIMP.self)(receiver, ASDKViewNodeSelector.layoutSizeThatFits, range)
    }

    open override func setNeedsDisplay() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        // The standard implementation does not get to the layer, at least for views that don't implement drawRect:.
        layer.setNeedsDisplay()
    }

    open override var contentMode: UIView.ContentMode {
        get {
            return asdkContentMode(fromContentsGravity: layer.contentsGravity.rawValue as NSString)
        }
        set {
            assert(newValue != .redraw, tlkLit("rmkjzsfi3w4qdm3ow4vpxtzcykqxheay4gveeceyblpjefj24qf4vh65tbbx7sybpfz5xvl4h5pqpzha5xmze5y"))
            // Our own mapping so as not to call super and muck up needsDisplayOnBoundsChange; production falls back
            // to resize on redraw.
            if newValue != .redraw, let gravity = asdkContentsGravity(fromContentMode: newValue) {
                layer.contentsGravity = CALayerContentsGravity(rawValue: gravity as String)
            } else {
                layer.contentsGravity = .resize
            }
        }
    }

    open override var bounds: CGRect {
        get {
            return super.bounds
        }
        set {
            let node = asdkNode
            super.bounds = newValue
            if let (receiver, implementation) = asdkIMP(node, ASDKViewNodeSelector.setThreadSafeBounds) {
                unsafeBitCast(implementation, to: ASDKRectArgIMP.self)(receiver, ASDKViewNodeSelector.setThreadSafeBounds, newValue)
            }
        }
    }

    open override func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        super.addGestureRecognizer(gestureRecognizer)
        asdkMessageVoid(asdkNode, ASDKViewNodeSelector.nodeViewDidAddGestureRecognizer)
    }

    // MARK: - Event Handling + UIResponder Overrides

    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let node = asdkNode
        if asdkNodeMethodOverrides(node) & ASDKNodeMethodOverride.touchesBegan != 0 {
            asdkNodeTouches(node, ASDKViewNodeSelector.touchesBegan, touches, event)
        } else {
            super.touchesBegan(touches, with: event)
        }
    }

    open override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        let node = asdkNode
        if asdkNodeMethodOverrides(node) & ASDKNodeMethodOverride.touchesMoved != 0 {
            asdkNodeTouches(node, ASDKViewNodeSelector.touchesMoved, touches, event)
        } else {
            super.touchesMoved(touches, with: event)
        }
    }

    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        let node = asdkNode
        if asdkNodeMethodOverrides(node) & ASDKNodeMethodOverride.touchesEnded != 0 {
            asdkNodeTouches(node, ASDKViewNodeSelector.touchesEnded, touches, event)
        } else {
            super.touchesEnded(touches, with: event)
        }
    }

    open override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        let node = asdkNode
        if asdkNodeMethodOverrides(node) & ASDKNodeMethodOverride.touchesCancelled != 0 {
            asdkNodeTouches(node, ASDKViewNodeSelector.touchesCancelled, touches, event)
        } else {
            super.touchesCancelled(touches, with: event)
        }
    }

    @objc(__forwardTouchesBegan:withEvent:)
    public func forwardTouchesBegan(_ touches: NSSet, withEvent event: UIEvent?) {
        super.touchesBegan(touches as! Set<UITouch>, with: event)
    }

    @objc(__forwardTouchesMoved:withEvent:)
    public func forwardTouchesMoved(_ touches: NSSet, withEvent event: UIEvent?) {
        super.touchesMoved(touches as! Set<UITouch>, with: event)
    }

    @objc(__forwardTouchesEnded:withEvent:)
    public func forwardTouchesEnded(_ touches: NSSet, withEvent event: UIEvent?) {
        super.touchesEnded(touches as! Set<UITouch>, with: event)
    }

    @objc(__forwardTouchesCancelled:withEvent:)
    public func forwardTouchesCancelled(_ touches: NSSet, withEvent event: UIEvent?) {
        super.touchesCancelled(touches as! Set<UITouch>, with: event)
    }

    open override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Re-entrant: if the node wants UIView's hitTest:, it calls it on this view, which then answers as UIView.
        let node = asdkNode
        if !inHitTest {
            inHitTest = true
            var hitView: UIView?
            if let (receiver, implementation) = asdkIMP(node, ASDKViewNodeSelector.hitTest) {
                hitView = unsafeBitCast(implementation, to: ASDKHitTestIMP.self)(receiver, ASDKViewNodeSelector.hitTest, point, event)?.takeUnretainedValue()
            }
            inHitTest = false
            return hitView
        } else {
            return super.hitTest(point, with: event)
        }
    }

    open override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // See -hitTest:withEvent: for the strategy here.
        let node = asdkNode
        if !inPointInside {
            inPointInside = true
            var result = false
            if let (receiver, implementation) = asdkIMP(node, ASDKViewNodeSelector.pointInside) {
                result = unsafeBitCast(implementation, to: ASDKPointInsideIMP.self)(receiver, ASDKViewNodeSelector.pointInside, point, event).boolValue
            }
            inPointInside = false
            return result
        } else {
            return super.point(inside: point, with: event)
        }
    }

    open override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return asdkNodeObjectArgBool(asdkNode, ASDKViewNodeSelector.gestureRecognizerShouldBegin, gestureRecognizer)
    }

    open override func tintColorDidChange() {
        let node = asdkNode
        super.tintColorDidChange()
        asdkMessageVoid(node, ASDKViewNodeSelector.tintColorDidChange)
    }

    // MARK: UIResponder Handling

    // The stock's IMPLEMENT_RESPONDER_METHOD: a node subclass that overrides the method answers; otherwise a view
    // subclass that overrides it (and called super) gets UIView's answer; otherwise the node's __ method decides with
    // the view in mind.
    private func responderAnswer(nodeOverride: UInt, nodeSelector: Selector, viewOverride: UInt, viewAnswer: () -> Bool, nodeInternalSelector: Selector) -> Bool {
        let node = asdkNode
        if asdkNodeMethodOverrides(node) & nodeOverride != 0 {
            return asdkMessageBool(node, nodeSelector)
        } else if methodOverrides & viewOverride != 0 {
            return viewAnswer()
        } else {
            return asdkMessageBool(node, nodeInternalSelector)
        }
    }

    open override var canBecomeFirstResponder: Bool {
        return responderAnswer(nodeOverride: ASDKNodeMethodOverride.canBecomeFirstResponder, nodeSelector: ASDKViewNodeSelector.canBecomeFirstResponder, viewOverride: ASDKViewMethodOverride.canBecomeFirstResponder, viewAnswer: { self.asdkSuperCanBecomeFirstResponder() }, nodeInternalSelector: ASDKViewNodeSelector.nodeCanBecomeFirstResponder)
    }

    open override func becomeFirstResponder() -> Bool {
        return responderAnswer(nodeOverride: ASDKNodeMethodOverride.becomeFirstResponder, nodeSelector: ASDKViewNodeSelector.becomeFirstResponder, viewOverride: ASDKViewMethodOverride.becomeFirstResponder, viewAnswer: { self.asdkSuperBecomeFirstResponder() }, nodeInternalSelector: ASDKViewNodeSelector.nodeBecomeFirstResponder)
    }

    open override var canResignFirstResponder: Bool {
        return responderAnswer(nodeOverride: ASDKNodeMethodOverride.canResignFirstResponder, nodeSelector: ASDKViewNodeSelector.canResignFirstResponder, viewOverride: ASDKViewMethodOverride.canResignFirstResponder, viewAnswer: { self.asdkSuperCanResignFirstResponder() }, nodeInternalSelector: ASDKViewNodeSelector.nodeCanResignFirstResponder)
    }

    open override func resignFirstResponder() -> Bool {
        return responderAnswer(nodeOverride: ASDKNodeMethodOverride.resignFirstResponder, nodeSelector: ASDKViewNodeSelector.resignFirstResponder, viewOverride: ASDKViewMethodOverride.resignFirstResponder, viewAnswer: { self.asdkSuperResignFirstResponder() }, nodeInternalSelector: ASDKViewNodeSelector.nodeResignFirstResponder)
    }

    open override var isFirstResponder: Bool {
        return responderAnswer(nodeOverride: ASDKNodeMethodOverride.isFirstResponder, nodeSelector: ASDKViewNodeSelector.isFirstResponder, viewOverride: ASDKViewMethodOverride.isFirstResponder, viewAnswer: { self.asdkSuperIsFirstResponder() }, nodeInternalSelector: ASDKViewNodeSelector.nodeIsFirstResponder)
    }

    // The __ methods: TKDisplayNode calls them to get UIView's answer when no node subclass overrides the method.
    @objc(__canBecomeFirstResponder)
    public func asdkSuperCanBecomeFirstResponder() -> Bool {
        return super.canBecomeFirstResponder
    }

    @objc(__becomeFirstResponder)
    public func asdkSuperBecomeFirstResponder() -> Bool {
        return super.becomeFirstResponder()
    }

    @objc(__canResignFirstResponder)
    public func asdkSuperCanResignFirstResponder() -> Bool {
        return super.canResignFirstResponder
    }

    @objc(__resignFirstResponder)
    public func asdkSuperResignFirstResponder() -> Bool {
        return super.resignFirstResponder()
    }

    @objc(__isFirstResponder)
    public func asdkSuperIsFirstResponder() -> Bool {
        return super.isFirstResponder
    }

    open override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        // Responder-chain actions the view can't handle go to the node; see -forwardingTargetForSelector:.
        let node = asdkNode
        return super.canPerformAction(action, withSender: sender) || ((node as? NSObjectProtocol)?.responds(to: action) ?? false)
    }

    open override func safeAreaInsetsDidChange() {
        let node = asdkNode
        super.safeAreaInsetsDidChange()
        asdkMessageVoid(node, ASDKViewNodeSelector.safeAreaInsetsDidChange)
    }

    open override func forwardingTarget(for aSelector: Selector!) -> Any? {
        // UIResponder's -targetForAction:withSender: does not walk the chain when -canPerformAction:withSender: fails
        // (rdar://20111500), so -canPerformAction:withSender: claims the node's actions and the node is the
        // forwarding target here.
        return asdkNode
    }

    // MARK: - UIAccessibilityContainer

    open override func accessibilityElementDidBecomeFocused() {
        let viewNode = asdkNode
        if (viewNode as? NSObjectProtocol)?.responds(to: ASDKViewNodeSelector.accessibilityElementDidBecomeFocused) ?? false {
            asdkMessageVoid(viewNode, ASDKViewNodeSelector.accessibilityElementDidBecomeFocused)
        }
    }

    // The forwarded elements, or nil when UIKit's own behaviour applies.
    private func forwardedAccessibilityElements() -> [Any]? {
        if let accessibilityElementsValue {
            return accessibilityElementsValue
        }
        return asdkDisplayNodeCachedAccessibilityElements(asdkNode).map { $0 as [AnyObject] }
    }

    open override var accessibilityElements: [Any]? {
        get {
            assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
            if let elements = forwardedAccessibilityElements() {
                return elements
            }
            return super.accessibilityElements
        }
        set {
            assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
            accessibilityElementsValue = newValue.map { Array($0) }
        }
    }

    open override func accessibilityElementCount() -> Int {
        if let elements = forwardedAccessibilityElements() {
            return elements.count
        }
        return super.accessibilityElementCount()
    }

    open override func accessibilityElement(at index: Int) -> Any? {
        if let elements = forwardedAccessibilityElements() {
            return (index >= 0 && index < elements.count) ? elements[index] : nil
        }
        return super.accessibilityElement(at: index)
    }

    open override func index(ofAccessibilityElement element: Any) -> Int {
        if let elements = forwardedAccessibilityElements() {
            let target = element as AnyObject
            return elements.firstIndex(where: { ($0 as AnyObject) === target }) ?? NSNotFound
        }
        return super.index(ofAccessibilityElement: element)
    }

    // MARK: - UIAccessibilityAction

    open override func accessibilityActivate() -> Bool {
        return asdkMessageBool(asdkNode, ASDKViewNodeSelector.accessibilityActivate)
    }

    open override func accessibilityIncrement() {
        asdkMessageVoid(asdkNode, ASDKViewNodeSelector.accessibilityIncrement)
    }

    open override func accessibilityDecrement() {
        asdkMessageVoid(asdkNode, ASDKViewNodeSelector.accessibilityDecrement)
    }

    open override func accessibilityScroll(_ direction: UIAccessibilityScrollDirection) -> Bool {
        guard let (receiver, implementation) = asdkIMP(asdkNode, ASDKViewNodeSelector.accessibilityScroll) else {
            return false
        }
        return unsafeBitCast(implementation, to: ASDKScrollIMP.self)(receiver, ASDKViewNodeSelector.accessibilityScroll, direction.rawValue).boolValue
    }

    open override func accessibilityPerformEscape() -> Bool {
        return asdkMessageBool(asdkNode, ASDKViewNodeSelector.accessibilityPerformEscape)
    }

    open override func accessibilityPerformMagicTap() -> Bool {
        return asdkMessageBool(asdkNode, ASDKViewNodeSelector.accessibilityPerformMagicTap)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
