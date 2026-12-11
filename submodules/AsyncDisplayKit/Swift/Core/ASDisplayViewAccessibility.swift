import Foundation
import UIKit
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): the accessibility collector of the node views.
// Replaced: submodules/AsyncDisplayKit/Source/_ASDisplayViewAccessiblity.mm at telenok-uniq2 369927abcd (same logic,
// line for line; the Objective-C node API goes through the @objc protocol below, as objc_msgSend would).
//
// How a node's view answers `accessibilityElements` (the order UIKit asks in):
//
// 1. An array set explicitly on the view (`setAccessibilityElements:`) is returned as is.
// 2. If the node or any ancestor view's node sets `accessibilityUsesViewElements`, UIKit's own behaviour
//    (`[super accessibilityElements]`, i.e. UIKit's subview traversal).
// 3. Otherwise the node's `accessibilityElements`: a subclass override is used as is (unsorted; nil falls back to
//    UIKit's behaviour), the default implementation is the collector below, sorted by frame.
//
// The answer is cached on the node for one main run loop turn (`asdkAccessibilityGeneration`, bumped before the main
// run loop waits), so UIKit's `accessibilityElementCount` / `accessibilityElementAtIndex:` /
// `indexOfAccessibilityElement:` share one collection. Each collection is one level deep (child containers are
// listed, not walked), so a client walking the whole tree costs one pass over it. Nothing runs until UIKit (an
// accessibility client) asks: the run loop observer is installed on first use.
//
// The collector exposes only what can be seen: it skips hidden, alpha < 0.01 and `accessibilityElementsHidden`
// subtrees, and elements (and clipping containers) that are zero-size or do not intersect the visible rect, which is
// the window intersected with every clipping ancestor (`clipsToBounds` or a scroll view). ListView is the one
// exception: the rows inside its bounds plus the nearest already-loaded row beyond each edge (`asdkAddListViewEdgeRows`),
// so VoiceOver's swipe reaches the next row and focusing it scrolls it in; three-finger scroll goes through ListView's
// own `accessibilityScroll:`.

/// The TKDisplayNode API the collector uses (this module cannot import AsyncDisplayKit). Never adopted: a node is
/// reinterpreted as this protocol, so each member is an Objective-C message to the node's own method.
@objc private protocol ASDKAccessibilityNode: NSObjectProtocol {
    @objc(isNodeLoaded) var asdkIsNodeLoaded: Bool { get }
    @objc(isLayerBacked) var asdkIsLayerBacked: Bool { get }
    @objc(isHidden) var asdkIsHidden: Bool { get }
    @objc(alpha) var asdkAlpha: CGFloat { get }
    @objc(clipsToBounds) var asdkClipsToBounds: Bool { get }
    @objc(bounds) var asdkBounds: CGRect { get }
    @objc(isAccessibilityContainer) var asdkIsAccessibilityContainer: Bool { get }
    @objc(accessibilityUsesViewElements) var asdkAccessibilityUsesViewElements: Bool { get }
    @objc(subnodes) var asdkSubnodes: NSArray? { get }
    @objc(supernode) var asdkSupernode: AnyObject? { get }
    @objc(view) var asdkView: UIView { get }
    @objc(accessibilityIdentifier) var asdkAccessibilityIdentifier: String? { get }
    @objc(convertRect:fromNode:) func asdkConvert(_ rect: CGRect, fromNode node: AnyObject?) -> CGRect
}

private func asdkAccessibilityNode(_ node: AnyObject) -> any ASDKAccessibilityNode {
    return unsafeBitCast(node, to: (any ASDKAccessibilityNode).self)
}

private func asdkAccessibilitySubnodes(_ node: AnyObject) -> [AnyObject] {
    return (asdkAccessibilityNode(node).asdkSubnodes).map { $0.map { $0 as AnyObject } } ?? []
}

private func asdkViewNode(_ view: UIView) -> AnyObject? {
    return asdkMessageObject(view, TKRNodeSelector.asyncdisplaykitNode)
}

private let asdkInteractiveAccessibilityTraitsMask: UIAccessibilityTraits = [.link, .keyboardKey, .button]

// MARK: - Run loop generation

private var asdkAccessibilityGenerationValue: UInt = 1
private var asdkAccessibilityGenerationObserverInstalled = false

private func asdkAccessibilityCurrentGeneration() -> UInt {
    // Main thread only (every caller asserts it), so the once-flag needs no lock.
    if !asdkAccessibilityGenerationObserverInstalled {
        asdkAccessibilityGenerationObserverInstalled = true
        let observer = CFRunLoopObserverCreateWithHandler(kCFAllocatorDefault, CFRunLoopActivity.beforeWaiting.rawValue, true, 0, { _, _ in
            asdkAccessibilityGenerationValue += 1
        })
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, CFRunLoopMode.commonModes)
    }
    return asdkAccessibilityGenerationValue
}

// MARK: - Sorting

/// The frame an element is sorted by.
private func asdkAccessibilitySortFrame(_ element: AnyObject) -> CGRect {
    if let view = element as? UIView {
        // From the geometry, unclipped: UIKit's `accessibilityFrame` (and UIAccessibilityConvertFrameToScreenCoordinates)
        // of a view outside the window (ListView's edge rows) is null, which would sort it last.
        if let screen = view.window?.screen {
            return view.convert(view.bounds, to: screen.coordinateSpace)
        } else {
            return view.convert(view.bounds, to: nil)
        }
    }
    return (element as? NSObject)?.accessibilityFrame ?? .zero
}

/// Sort accessibility elements first by y and then by x origin (stable; each frame is computed once).
func asdkSortAccessibilityElements<Element: AnyObject>(_ elements: inout [Element]) {
    if elements.count < 2 {
        return
    }
    let keys = elements.enumerated().map { (origin: asdkAccessibilitySortFrame($0.element).origin, index: $0.offset) }
    let sortedKeys = keys.sorted { a, b in
        if a.origin.y != b.origin.y {
            return a.origin.y < b.origin.y
        }
        if a.origin.x != b.origin.x {
            return a.origin.x < b.origin.x
        }
        // Equal origins keep their order (std::stable_sort in the stock).
        return a.index < b.index
    }
    let original = elements
    elements = sortedKeys.map { original[$0.index] }
}

// MARK: - UIAccessibilityElement

private func asdkAccessibilityFrame(node: AnyObject?, containerNode: AnyObject?, container: Any?) -> CGRect {
    var accessibilityFrame: CGRect = .zero
    if let containerNode, let node {
        accessibilityFrame = asdkAccessibilityNode(containerNode).asdkConvert(asdkAccessibilityNode(node).asdkBounds, fromNode: node)
    }
    guard let containerView = container as? UIView else {
        return accessibilityFrame
    }
    return UIAccessibility.convertToScreenCoordinates(accessibilityFrame, in: containerView)
}

@objc(Vusibe)
final class TKRAccessibilityElement: UIAccessibilityElement {
    // Weak: the node keeps its reusable element (`asdkAccessibilityElementForNode`), and the tree owns the nodes.
    weak var node: AnyObject?
    weak var containerNode: AnyObject?

    static func element(container: UIView, node: AnyObject, containerNode: AnyObject) -> TKRAccessibilityElement {
        let accessibilityElement = TKRAccessibilityElement(accessibilityContainer: container)
        accessibilityElement.node = node
        accessibilityElement.containerNode = containerNode
        accessibilityElement.updateFromNode()
        return accessibilityElement
    }

    func updateFromNode() {
        let node = self.node as? NSObject
        // TKDisplayNode declares accessibilityIdentifier without adopting UIAccessibilityIdentification.
        self.accessibilityIdentifier = self.node.flatMap { asdkAccessibilityNode($0).asdkAccessibilityIdentifier }
        self.accessibilityLabel = node?.accessibilityLabel
        self.accessibilityHint = node?.accessibilityHint
        self.accessibilityValue = node?.accessibilityValue
        self.accessibilityTraits = node?.accessibilityTraits ?? []
        self.accessibilityAttributedLabel = node?.accessibilityAttributedLabel
        self.accessibilityAttributedHint = node?.accessibilityAttributedHint
        self.accessibilityAttributedValue = node?.accessibilityAttributedValue
    }

    override var accessibilityFrame: CGRect {
        get {
            return asdkAccessibilityFrame(node: self.node, containerNode: self.containerNode, container: self.accessibilityContainer)
        }
        set {
            super.accessibilityFrame = newValue
        }
    }

    override func accessibilityActivate() -> Bool {
        return (self.node as? NSObject)?.accessibilityActivate() ?? false
    }

    override func accessibilityIncrement() {
        (self.node as? NSObject)?.accessibilityIncrement()
    }

    override func accessibilityDecrement() {
        (self.node as? NSObject)?.accessibilityDecrement()
    }
}

private var asdkAccessibilityElementProxyKey: UInt8 = 0

/// The element standing in for a layer-backed accessible node. Kept on the node and reused while the
/// container stays the same, so VoiceOver sees the same object across queries and keeps its focus on it.
private func asdkAccessibilityElementForNode(_ node: AnyObject, containerNode: AnyObject, container: UIView) -> TKRAccessibilityElement {
    if let element = objc_getAssociatedObject(node, &asdkAccessibilityElementProxyKey) as? TKRAccessibilityElement,
       (element.accessibilityContainer as AnyObject?) === container, element.containerNode === containerNode {
        element.updateFromNode()
        return element
    }
    let element = TKRAccessibilityElement.element(container: container, node: node, containerNode: containerNode)
    objc_setAssociatedObject(node, &asdkAccessibilityElementProxyKey, element, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return element
}

// MARK: - _TKDisplayView / UIAccessibilityContainer

@objc(Zenumefed)
final class TKRAccessibilityCustomAction: UIAccessibilityCustomAction {
    var container: UIView?
    var node: AnyObject?
    var containerNode: AnyObject?

    override var accessibilityFrame: CGRect {
        get {
            return asdkAccessibilityFrame(node: self.node, containerNode: self.containerNode, container: self.container)
        }
        set {
            super.accessibilityFrame = newValue
        }
    }
}

// MARK: - Visibility

/// Whether a rect (in the container's coordinates) has a visible area inside `visibleRect`.
func asdkAccessibilityRectIsVisible(_ rect: CGRect, _ visibleRect: CGRect) -> Bool {
    if rect.size.width <= 0.0 || rect.size.height <= 0.0 {
        return false
    }
    return !rect.intersection(visibleRect).isEmpty
}

/// The part of `view` (in its own coordinates) that can be on screen: the window intersected with every clipping
/// ancestor (`clipsToBounds` views, including `view` itself, and scroll views). CGRect.infinite when nothing clips.
private func asdkAccessibilityVisibleRect(in view: UIView) -> CGRect {
    var rect = CGRect.infinite
    let window = view.window
    var ancestor: UIView? = view
    while let current = ancestor {
        if current === window || current.clipsToBounds || current is UIScrollView {
            let ancestorBounds = (current === view) ? view.bounds : current.convert(current.bounds, to: view)
            rect = rect.intersection(ancestorBounds)
            if rect.isEmpty {
                return .null
            }
        }
        ancestor = current.superview
    }
    return rect
}

private func asdkAccessibilityViewIsShown(_ view: UIView) -> Bool {
    return !view.isHidden && view.alpha >= 0.01 && !view.accessibilityElementsHidden
}

private func asdkAccessibilityNodeIsShown(_ node: AnyObject) -> Bool {
    let accessibilityNode = asdkAccessibilityNode(node)
    return !accessibilityNode.asdkIsHidden && accessibilityNode.asdkAlpha >= 0.01 && !((node as? NSObject)?.accessibilityElementsHidden ?? false)
}

// MARK: - Opt-out

private func asdkAccessibilityViewUsesViewElements(_ view: UIView) -> Bool {
    var current: UIView? = view
    while let currentView = current {
        if let node = asdkViewNode(currentView), asdkAccessibilityNode(node).asdkAccessibilityUsesViewElements {
            return true
        }
        current = currentView.superview
    }
    return false
}

// MARK: - Cache

/// The collector's answer for a node's view, valid while `generation` equals the current main run loop generation;
/// `elements == nil` caches "UIKit's own behaviour". Kept on the node (the stock kept it in two ivars).
private final class ASDKAccessibilityElementsCache {
    let generation: UInt
    let elements: NSArray?

    init(generation: UInt, elements: NSArray?) {
        self.generation = generation
        self.elements = elements
    }
}

private var asdkAccessibilityElementsCacheKey: UInt8 = 0

/// What the node's view answers, or nil for UIKit's own behaviour. Cached for the current main run loop turn.
public func asdkDisplayNodeCachedAccessibilityElements(_ node: AnyObject?) -> NSArray? {
    assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
    guard let node, asdkAccessibilityNode(node).asdkIsNodeLoaded else {
        return nil
    }
    let generation = asdkAccessibilityCurrentGeneration()
    if let cache = objc_getAssociatedObject(node, &asdkAccessibilityElementsCacheKey) as? ASDKAccessibilityElementsCache, cache.generation == generation {
        return cache.elements
    }
    var elements: NSArray?
    if !asdkAccessibilityViewUsesViewElements(asdkAccessibilityNode(node).asdkView) {
        elements = ((node as? NSObject)?.accessibilityElements).map { $0 as NSArray }
    }
    objc_setAssociatedObject(node, &asdkAccessibilityElementsCacheKey, ASDKAccessibilityElementsCache(generation: generation, elements: elements), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return elements
}

// MARK: - Collection

/// Collect the accessible nodes of a layer-backed subtree rooted at `root`, as elements of
/// `container` (the view of `containerNode`). `visibleRect` is in the container's coordinates.
private func asdkCollectLayerBackedAccessibilityElements(_ root: AnyObject, containerNode: AnyObject, container: UIView, visibleRect: CGRect, elements: inout [AnyObject]) {
    let containerAccessibilityNode = asdkAccessibilityNode(containerNode)
    var queue: [(node: AnyObject, rect: CGRect)] = [(root, visibleRect)]
    var head = 0
    while head < queue.count {
        let node = queue[head].node
        var rect = queue[head].rect
        head += 1

        if node !== containerNode {
            if !asdkAccessibilityNodeIsShown(node) {
                continue
            }
            let frame = containerAccessibilityNode.asdkConvert(asdkAccessibilityNode(node).asdkBounds, fromNode: node)
            if (node as? NSObject)?.isAccessibilityElement ?? false {
                if asdkAccessibilityRectIsVisible(frame, rect) {
                    elements.append(asdkAccessibilityElementForNode(node, containerNode: containerNode, container: container))
                }
                continue
            }
            if asdkAccessibilityNode(node).asdkClipsToBounds {
                rect = rect.intersection(frame)
                if rect.isEmpty {
                    continue
                }
            }
        }
        for subnode in asdkAccessibilitySubnodes(node) {
            queue.append((subnode, rect))
        }
    }
}

private func asdkCollectAccessibilityElementsForContainer(_ container: AnyObject, view: UIView, elements: inout [AnyObject]) {
    let accessiblityElement = TKRAccessibilityElement.element(container: view, node: container, containerNode: container)

    var labeledNodes: [TKRAccessibilityElement] = []
    var actions: [TKRAccessibilityCustomAction] = []
    var queue: [AnyObject] = [container]
    var head = 0

    // If the container does not have an accessibility label set, or if the label is meant for custom
    // actions only, then aggregate its subnodes' labels. Otherwise, treat the label as an overriden
    // value and do not perform the aggregation.
    let containerObject = container as? NSObject
    let shouldAggregateSubnodeLabels =
        (containerObject?.accessibilityLabel ?? "").isEmpty ||
        !(containerObject?.accessibilityTraits ?? []).intersection(asdkInteractiveAccessibilityTraitsMask).isEmpty

    while head < queue.count {
        let node = queue[head]
        head += 1

        if node !== container && !asdkAccessibilityNodeIsShown(node) {
            continue
        }

        if node !== container && asdkAccessibilityNode(node).asdkIsAccessibilityContainer {
            asdkCollectAccessibilityElementsForContainer(node, view: view, elements: &elements)
            continue
        }

        let nodeObject = node as? NSObject
        if let label = nodeObject?.accessibilityLabel, !label.isEmpty {
            if !(nodeObject?.accessibilityTraits ?? []).intersection(asdkInteractiveAccessibilityTraitsMask).isEmpty {
                let action = TKRAccessibilityCustomAction(name: label, target: node, selector: Selector((tlkLit("utqfmbsiapqpunlxh7ezacbkatba4qrgwkq7amb5bgi5yr6k4nr4o"))))
                let supernode = asdkAccessibilityNode(node).asdkSupernode
                action.node = node
                action.containerNode = supernode
                action.container = supernode.map { asdkAccessibilityNode($0).asdkView }
                actions.append(action)
            } else if node === container || shouldAggregateSubnodeLabels {
                // Even though not surfaced to UIKit, create a non-interactive element for purposes of building sorted aggregated label.
                let nonInteractiveElement = TKRAccessibilityElement.element(container: view, node: node, containerNode: container)
                labeledNodes.append(nonInteractiveElement)
            }
        }

        for subnode in asdkAccessibilitySubnodes(node) {
            queue.append(subnode)
        }
    }

    asdkSortAccessibilityElements(&labeledNodes)

    let attributedLabel = NSMutableAttributedString()
    for (index, labeledNode) in labeledNodes.enumerated() {
        if index != 0 {
            attributedLabel.append(NSAttributedString(string: ", "))
        }
        if let label = labeledNode.accessibilityAttributedLabel {
            attributedLabel.append(label)
        }
    }
    accessiblityElement.accessibilityAttributedLabel = attributedLabel

    asdkSortAccessibilityElements(&actions)
    accessiblityElement.accessibilityCustomActions = actions

    elements.append(accessiblityElement)
}

private let asdkDisplayListViewClass: AnyClass? = NSClassFromString("TlkCanvas.ListViewImpl")
private let asdkListViewItemNodeClass: AnyClass? = NSClassFromString("TlkCanvas.ListViewItemNode")

private func asdkAccessibilityNodeIsListView(_ node: AnyObject?) -> Bool {
    // `Display.ListView` is a protocol now; the node class is `ListViewImpl`.
    guard let node = node as? NSObject, let displayListViewClass = asdkDisplayListViewClass else {
        return false
    }
    return node.isKind(of: displayListViewClass)
}

/// A view-backed subnode's view goes in the list when it is a visible element, or a container that is shown.
private func asdkAddViewBackedSubnode(_ subnode: AnyObject, subview: UIView, view: UIView, visibleRect: CGRect, elements: inout [AnyObject]) {
    if !(subview is TKRDisplayView) {
        // A node with a custom view (a UIKit control, ListView's backing view): UIKit asks that view itself, and it
        // answers with its own behaviour, so it is kept like a plain view.
        asdkAddPlainSubview(subview, view: view, visibleRect: visibleRect, elements: &elements)
        return
    }
    if !asdkAccessibilityViewIsShown(subview) {
        return
    }
    let frame = subview.convert(subview.bounds, to: view)
    if (subnode as? NSObject)?.isAccessibilityElement ?? false {
        if asdkAccessibilityRectIsVisible(frame, visibleRect) {
            elements.append(subview)
        }
        return
    }
    // A container that does not clip can show children outside its own frame, so only clipping containers are
    // culled by their frame; the others are culled by having no visible elements.
    if subview.clipsToBounds && !asdkAccessibilityRectIsVisible(frame, visibleRect) {
        return
    }
    // A container is added without asking for its own elements: each view's collection stays one level deep, so a
    // client walking the tree over many run loop turns (the cache lasts one) costs one pass, not a re-walk of every
    // subtree per level. An empty container contributes nothing to the tree.
    elements.append(subview)
}

private func asdkAddPlainSubview(_ subview: UIView, view: UIView, visibleRect: CGRect, elements: inout [AnyObject]) {
    if !asdkAccessibilityViewIsShown(subview) {
        return
    }
    let frame = subview.convert(subview.bounds, to: view)
    if subview.isAccessibilityElement {
        if asdkAccessibilityRectIsVisible(frame, visibleRect) {
            elements.append(subview)
        }
        return
    }
    if subview.clipsToBounds && !asdkAccessibilityRectIsVisible(frame, visibleRect) {
        return
    }
    // A plain container (ComponentFlow views among them): UIKit walks it when it reaches it.
    if subview.subviews.count > 0 || subview.accessibilityElementCount() > 0 {
        elements.append(subview)
    }
}

/// ListView's exception to the visibility rule, as UITableView does: besides the rows inside its bounds, the nearest
/// already-loaded row beyond each edge, so VoiceOver's swipe reaches it and focusing it scrolls it into view
/// (`ListViewItemNode.accessibilityElementDidBecomeFocused` → `ensureItemNodeVisible`). Only rows ListView already has
/// nodes for; nothing is loaded for this.
private func asdkAddListViewEdgeRows(_ view: UIView, visibleRect: CGRect, elements: inout [AnyObject]) {
    guard let itemNodeClass = asdkListViewItemNodeClass else {
        return
    }
    var above: UIView?
    var aboveMaxY = -CGFloat.greatestFiniteMagnitude
    var below: UIView?
    var belowMinY = CGFloat.greatestFiniteMagnitude
    for subview in view.subviews {
        guard let subnode = asdkViewNode(subview) as? NSObject, subnode.isKind(of: itemNodeClass), subview is TKRDisplayView else {
            continue
        }
        if !asdkAccessibilityViewIsShown(subview) {
            continue
        }
        let frame = subview.convert(subview.bounds, to: view)
        if frame.size.width <= 0.0 || frame.size.height <= 0.0 || asdkAccessibilityRectIsVisible(frame, visibleRect) {
            continue
        }
        if frame.maxY <= visibleRect.minY {
            if frame.maxY > aboveMaxY {
                aboveMaxY = frame.maxY
                above = subview
            }
        } else if frame.minY >= visibleRect.maxY {
            if frame.minY < belowMinY {
                belowMinY = frame.minY
                below = subview
            }
        }
    }
    // In reading order even before the frame sort (which needs a frame from each element).
    if let above {
        elements.insert(above, at: 0)
    }
    if let below {
        elements.append(below)
    }
}

/// Collect all accessibility elements for a given view and view node
private func asdkCollectAccessibilityElementsForView(_ view: UIView, elements: inout [AnyObject]) {
    let node = asdkViewNode(view)

    if let node, asdkAccessibilityNode(node).asdkIsAccessibilityContainer && !asdkAccessibilityNodeIsListView(node) {
        let containsListView = asdkDisplayNodeFindFirstSubnode(node, { nodeToCheck in
            return ObjCBool(asdkAccessibilityNodeIsListView(nodeToCheck))
        }) != nil
        if !containsListView {
            asdkCollectAccessibilityElementsForContainer(node, view: view, elements: &elements)
            return
        }
    }

    let visibleRect = asdkAccessibilityVisibleRect(in: view)
    if visibleRect.isNull {
        return
    }

    for subview in view.subviews {
        if let subnode = asdkViewNode(subview) {
            asdkAddViewBackedSubnode(subnode, subview: subview, view: view, visibleRect: visibleRect, elements: &elements)
        } else {
            asdkAddPlainSubview(subview, view: view, visibleRect: visibleRect, elements: &elements)
        }
    }

    if asdkAccessibilityNodeIsListView(node) {
        asdkAddListViewEdgeRows(view, visibleRect: visibleRect, elements: &elements)
    }

    // Layer-backed subnodes have no view, so they are not among the subviews above.
    if let node {
        for subnode in asdkAccessibilitySubnodes(node) where asdkAccessibilityNode(subnode).asdkIsLayerBacked {
            asdkCollectLayerBackedAccessibilityElements(subnode, containerNode: node, container: view, visibleRect: visibleRect, elements: &elements)
        }
    }
}

/// The default `-[TKDisplayNode accessibilityElements]` (Swift/Node/TKDisplayNode.swift calls this).
public func asdkDisplayNodeCollectAccessibilityElements(_ node: AnyObject) -> NSArray {
    if !asdkAccessibilityNode(node).asdkIsNodeLoaded {
        assertionFailure(tlkLit("jqos6ybvfbh5jz6il42s43eqifux3cgldrslzh62thm3zydrquyzrnvvgxjgu3dg6epuad72oc5lntjuf5nux5ooubr5r6hy"))
        return []
    }
    var accessibilityElements: [AnyObject] = []
    asdkCollectAccessibilityElementsForView(asdkAccessibilityNode(node).asdkView, elements: &accessibilityElements)
    asdkSortAccessibilityElements(&accessibilityElements)
    return accessibilityElements as NSArray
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
