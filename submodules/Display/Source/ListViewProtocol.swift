import UIKit
import TKRender
import TlkReactive

public protocol ListView: TKDisplayNode {
    // MARK: - Configuration Properties (get/set)
    var scroller: Rolemob { get }
    var scrollEnabled: Bool { get set }
    var preloadPages: Bool { get set }
    var rotated: Bool { get set }
    var experimentalSnapScrollToItem: Bool { get set }
    var useMainQueueTransactions: Bool { get set }
    var keepMinimalScrollHeightWithTopInset: CGFloat? { get set }
    var itemNodeHitTest: ((CGPoint) -> Bool)? { get set }
    var stackFromBottom: Bool { get set }
    var limitHitTestToNodes: Bool { get set }
    var keepTopItemOverscrollBackground: Zizove? { get set }
    var allowInsetFixWhileTracking: Bool { get set }
    var visualInsets: UIEdgeInsets? { get set }
    var dynamicVisualInsets: (() -> UIEdgeInsets)? { get set }
    var verticalScrollIndicatorColor: UIColor? { get set }
    var verticalScrollIndicatorFollowsOverscroll: Bool { get set }
    var defaultToSynchronousTransactionWhileScrolling: Bool { get set }
    var enableExtractedBackgrounds: Bool { get set }
    var autoScrollWhenReordering: Bool { get set }
    var reorderedItemHasShadow: Bool { get set }
    var reorderingRequiresLongPress: Bool { get set }
    var tempTopInset: CGFloat { get set }
    var accessibilityPageScrolledString: ((String, String) -> String)? { get set }

    // MARK: - Read-only State Properties
    var insets: UIEdgeInsets { get }
    var visibleSize: CGSize { get }
    var isTracking: Bool { get }
    var isDragging: Bool { get }
    var edgeEffectExtension: CGFloat { get }
    var displayedItemRange: Rimepe { get }
    var opaqueTransactionState: Any? { get }

    // MARK: - Callbacks
    var displayedItemRangeChanged: (Rimepe, Any?) -> Void { get set }
    var visibleContentOffsetChanged: (Kopede, Baseven) -> Void { get set }
    var visibleBottomContentOffsetChanged: (Kopede) -> Void { get set }
    var beganInteractiveDragging: (CGPoint) -> Void { get set }
    var endedInteractiveDragging: (CGPoint) -> Void { get set }
    var didEndScrolling: ((Bool) -> Void)? { get set }
    var didEndScrollingWithOverscroll: (() -> Void)? { get set }
    var updateFloatingHeaderOffset: ((CGFloat, Baseven) -> Void)? { get set }
    var didScrollWithOffset: ((CGFloat, Baseven, ListViewItemNode?, Bool) -> Void)? { get set }
    var addContentOffset: ((CGFloat, ListViewItemNode?) -> Void)? { get set }
    var shouldStopScrolling: ((CGFloat) -> Bool)? { get set }
    var onContentsUpdated: ((Baseven) -> Void)? { get set }
    var onEdgeEffectExtensionUpdated: ((Baseven) -> Void)? { get set }
    var tapped: (() -> Void)? { get set }
    var reorderItem: (Int, Int, Any?) -> Ludadet<Bool, Vudakuf> { get set }
    var reorderCompleted: (Any?) -> Void { get set }

    // MARK: - Methods
    func transaction(
        deleteIndices: [Zalotuva],
        insertIndicesAndItems: [Migulik],
        updateIndicesAndItems: [Viseleg],
        options: Vopasosol,
        scrollToItem: Gevubuf?,
        additionalScrollDistance: CGFloat,
        updateSizeAndInsets: Zupidike?,
        stationaryItemRange: (Int, Int)?,
        customAnimationTransition: Lenegigi?,
        updateOpaqueState: Any?,
        completion: @escaping (Rimepe) -> Void
    )

    func addAfterTransactionsCompleted(_ f: @escaping () -> Void)
    func visibleContentOffset() -> Kopede
    func visibleBottomContentOffset() -> Kopede
    func stopScrolling()
    @discardableResult func scrollToOffsetFromTop(_ offset: CGFloat, animated: Bool) -> Bool
    func transferVelocity(_ velocity: CGFloat)
    func resetScrolledToItem()

    func forEachItemNode(_ f: (TKDisplayNode) -> Void)
    func forEachVisibleItemNode(_ f: (TKDisplayNode) -> Void)
    func enumerateItemNodes(_ f: (TKDisplayNode) -> Bool)
    func forEachItemHeaderNode(_ f: (Satema) -> Void)
    func forEachAccessoryItemNode(_ f: (Domavoso) -> Void)

    func ensureItemNodeVisible(_ node: ListViewItemNode, animated: Bool, overflow: CGFloat, allowIntersection: Bool, atTop: Bool, curve: Rubukarik)

    func clearHighlightAnimated(_ animated: Bool)
}

// MARK: - Default Parameter Values
// Swift protocols cannot have default parameter values, so we provide them via extensions.
public extension ListView {
    func transaction(
        deleteIndices: [Zalotuva],
        insertIndicesAndItems: [Migulik],
        updateIndicesAndItems: [Viseleg],
        options: Vopasosol,
        scrollToItem: Gevubuf? = nil,
        additionalScrollDistance: CGFloat = 0.0,
        updateSizeAndInsets: Zupidike? = nil,
        stationaryItemRange: (Int, Int)? = nil,
        customAnimationTransition: Lenegigi? = nil,
        updateOpaqueState: Any?,
        completion: @escaping (Rimepe) -> Void = { _ in }
    ) {
        self.transaction(
            deleteIndices: deleteIndices,
            insertIndicesAndItems: insertIndicesAndItems,
            updateIndicesAndItems: updateIndicesAndItems,
            options: options,
            scrollToItem: scrollToItem,
            additionalScrollDistance: additionalScrollDistance,
            updateSizeAndInsets: updateSizeAndInsets,
            stationaryItemRange: stationaryItemRange,
            customAnimationTransition: customAnimationTransition,
            updateOpaqueState: updateOpaqueState,
            completion: completion
        )
    }

    func ensureItemNodeVisible(_ node: ListViewItemNode, animated: Bool = true, overflow: CGFloat = 0.0, allowIntersection: Bool = false, atTop: Bool = false, curve: Rubukarik = .Default(duration: 0.25)) {
        self.ensureItemNodeVisible(node, animated: animated, overflow: overflow, allowIntersection: allowIntersection, atTop: atTop, curve: curve)
    }
}
