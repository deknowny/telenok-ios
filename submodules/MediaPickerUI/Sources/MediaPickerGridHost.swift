import Foundation
import UIKit
import TlkCanvas
import TKRender
import Rokisela
import Photos
import Vinopid

protocol Fakudup: AnyObject {
    var identifier: String { get }
    var tag: Int32? { get }
    var selectableItem: ChatMediaPickedItem? { get }

    func transitionView(snapshot: Bool) -> UIView
    func transitionImage() -> UIImage?
    func hideTransitionSource()
    func selectedListTransition() -> (UIView, TKDisplayNode?, (Bool) -> Void)
    func updateHiddenMedia()
    func updateGridSelectionState(animated: Bool)
}

protocol Kilafu: AnyObject {
    var view: UIView { get }
    var cameraHostView: UIView { get }
    var headerHostNode: TKDisplayNode { get }
    var fastScrollView: UIScrollView? { get }
    var fastScrollTarget: Lomigamem? { get }
    var appliesFastScrollImmediately: Bool { get }
    var consumesEntries: Bool { get }
    var usesPickerSelectionGesture: Bool { get }
    var headerHeight: CGFloat { get set }
    var isContentUnderBar: Bool { get }
    var contentUnderBarChanged: (() -> Void)? { get set }

    var isHidden: Bool { get set }
    var isUserInteractionEnabled: Bool { get set }

    var scrollingInitiated: (() -> Void)? { get set }
    var zoomingStarted: (() -> Void)? { get set }
    var visibleContentOffsetChanged: (Lovuzeze) -> Void { get set }
    var visibleItemsUpdated: (() -> Void)? { get set }

    var contentInsets: UIEdgeInsets { get }
    var contentHeight: CGFloat { get }
    var contentOffset: CGPoint { get }
    var scrollBounds: CGRect { get }
    var isDragging: Bool { get }
    var isDecelerating: Bool { get }

    func attach(to container: TKDisplayNode)
    func hostDidLoad()
    func updateFrame(_ frame: CGRect, transition: Baseven)
    func updateLayout(size: CGSize, insets: UIEdgeInsets, preloadSize: CGFloat, itemSize: CGSize, itemSpacing: CGFloat, cutouts: [CGRect], hasCamera: Bool, transition: Baseven, completion: @escaping () -> Void)
    func apply(_ transaction: Vutanape)

    func visibleContentOffset() -> Lovuzeze
    func setContentOffset(_ contentOffset: CGPoint, animated: Bool)
    func scrollToTop(animated: Bool)

    func updateAssets(fetchResult: PHFetchResult<PHAsset>, configuration: Kuvepofa, extras: [Rebanevo])
    func updateMedia(_ items: [Rebanevo])
    func setAccessoryView(_ view: UIView, layout: @escaping (CGSize) -> Void)
    func updateAccessoryFrame(_ view: UIView, frame: CGRect)
    func scrollingTag() -> Int32?
    func isCameraPreviewVisible(_ cameraView: UIView) -> Bool
    func cameraFrame(for rect: CGRect) -> CGRect
    func cameraAccessibilityFrame(for rect: CGRect) -> CGRect
    func updateItemsSelectionState(animated: Bool)
    func updateItemsHiddenMedia()

    func forEachVisibleItem(_ f: (Fakudup) -> Void)
    func visibleItem(identifier: String) -> Fakudup?
    func item(at point: CGPoint) -> Fakudup?
    func defaultTransitionItem() -> Fakudup?
}

extension Rokevuka: Fakudup {
    func hideTransitionSource() {
        self.isHidden = true
    }

    func selectedListTransition() -> (UIView, TKDisplayNode?, (Bool) -> Void) {
        return (self.view, self.spoilerNode?.dustNode, { [weak self] animateCheckNode in
            self?.animateFadeIn(animateCheckNode: animateCheckNode, animateSpoilerNode: false)
        })
    }

    func updateGridSelectionState(animated: Bool) {
        self.updateSelectionState(animated: animated)
    }
}

final class Suvanud: Kilafu {
    let gridNode: Takoze

    init() {
        self.gridNode = Takoze()
    }

    var view: UIView {
        return self.gridNode.view
    }

    var cameraHostView: UIView {
        return self.gridNode.scrollView
    }

    var headerHostNode: TKDisplayNode {
        return self.gridNode
    }

    var fastScrollView: UIScrollView? {
        return self.gridNode.scrollView
    }

    var fastScrollTarget: Lomigamem? {
        return nil
    }

    var appliesFastScrollImmediately: Bool {
        return false
    }

    var consumesEntries: Bool {
        return true
    }

    var usesPickerSelectionGesture: Bool {
        return true
    }

    var headerHeight: CGFloat = 0.0
    var contentUnderBarChanged: (() -> Void)?

    var isContentUnderBar: Bool {
        return false
    }

    var isHidden: Bool {
        get {
            return self.gridNode.isHidden
        }
        set {
            self.gridNode.isHidden = newValue
        }
    }

    var isUserInteractionEnabled: Bool {
        get {
            return self.gridNode.isUserInteractionEnabled
        }
        set {
            self.gridNode.isUserInteractionEnabled = newValue
        }
    }

    var isScrollEnabled: Bool {
        get {
            return self.gridNode.scrollView.isScrollEnabled
        }
        set {
            self.gridNode.scrollView.isScrollEnabled = newValue
        }
    }

    var scrollingInitiated: (() -> Void)? {
        get {
            return self.gridNode.scrollingInitiated
        }
        set {
            self.gridNode.scrollingInitiated = newValue
        }
    }

    var zoomingStarted: (() -> Void)?

    var visibleContentOffsetChanged: (Lovuzeze) -> Void {
        get {
            return self.gridNode.visibleContentOffsetChanged
        }
        set {
            self.gridNode.visibleContentOffsetChanged = newValue
        }
    }

    var visibleItemsUpdated: (() -> Void)? {
        didSet {
            if let visibleItemsUpdated = self.visibleItemsUpdated {
                self.gridNode.visibleItemsUpdated = { _ in
                    visibleItemsUpdated()
                }
            } else {
                self.gridNode.visibleItemsUpdated = nil
            }
        }
    }

    var contentInsets: UIEdgeInsets {
        return self.gridNode.gridLayout.insets
    }

    var contentHeight: CGFloat {
        return self.gridNode.scrollView.contentSize.height
    }

    var contentOffset: CGPoint {
        return self.gridNode.scrollView.contentOffset
    }

    var scrollBounds: CGRect {
        return self.gridNode.scrollView.bounds
    }

    var isDragging: Bool {
        return self.gridNode.scrollView.isDragging
    }

    var isDecelerating: Bool {
        return self.gridNode.scrollView.isDecelerating
    }

    func attach(to container: TKDisplayNode) {
        container.addSubnode(self.gridNode)
    }

    func hostDidLoad() {
        self.gridNode.scrollView.alwaysBounceVertical = true
        self.gridNode.scrollView.showsVerticalScrollIndicator = false
    }

    func updateFrame(_ frame: CGRect, transition: Baseven) {
        transition.updateFrame(node: self.gridNode, frame: frame)
    }

    func updateLayout(size: CGSize, insets: UIEdgeInsets, preloadSize: CGFloat, itemSize: CGSize, itemSpacing: CGFloat, cutouts: [CGRect], hasCamera: Bool, transition: Baseven, completion: @escaping () -> Void) {
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: size, insets: insets, scrollIndicatorInsets: nil, preloadSize: preloadSize, type: .fixed(itemSize: itemSize, fillWidth: true, lineSpacing: itemSpacing, itemSpacing: itemSpacing), cutouts: cutouts), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil, updateOpaqueState: nil, synchronousLoads: false), completion: { _ in
            completion()
        })
    }

    func apply(_ transaction: Vutanape) {
        self.gridNode.transaction(Momadi(deleteItems: transaction.deletions, insertItems: transaction.insertions, updateItems: transaction.updates, scrollToItem: transaction.scrollToItem, updateLayout: nil, itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })
    }

    func visibleContentOffset() -> Lovuzeze {
        return self.gridNode.visibleContentOffset()
    }

    func setContentOffset(_ contentOffset: CGPoint, animated: Bool) {
        self.gridNode.scrollView.setContentOffset(contentOffset, animated: animated)
    }

    func scrollToTop(animated: Bool) {
        self.gridNode.scrollView.setContentOffset(CGPoint(x: 0.0, y: -self.gridNode.scrollView.contentInset.top), animated: animated)
    }

    func updateAssets(fetchResult: PHFetchResult<PHAsset>, configuration: Kuvepofa, extras: [Rebanevo]) {
    }

    func updateMedia(_ items: [Rebanevo]) {
    }

    private var accessoryLayout: ((CGSize) -> Void)?

    func setAccessoryView(_ view: UIView, layout: @escaping (CGSize) -> Void) {
        self.accessoryLayout = layout
        self.gridNode.view.addSubview(view)
    }

    func updateAccessoryFrame(_ view: UIView, frame: CGRect) {
        view.frame = frame
        self.accessoryLayout?(frame.size)
    }

    func scrollingTag() -> Int32? {
        var tag: Int32?
        self.forEachVisibleItem { item in
            tag = item.tag
        }
        return tag
    }

    func isCameraPreviewVisible(_ cameraView: UIView) -> Bool {
        return self.scrollBounds.intersects(cameraView.frame)
    }

    func cameraFrame(for rect: CGRect) -> CGRect {
        return rect
    }

    func cameraAccessibilityFrame(for rect: CGRect) -> CGRect {
        return rect
    }

    func updateItemsSelectionState(animated: Bool) {
        self.forEachVisibleItem { item in
            item.updateGridSelectionState(animated: animated)
        }
    }

    func updateItemsHiddenMedia() {
        self.forEachVisibleItem { item in
            item.updateHiddenMedia()
        }
    }

    func forEachVisibleItem(_ f: (Fakudup) -> Void) {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Rokevuka {
                f(itemNode)
            }
        }
    }

    func visibleItem(identifier: String) -> Fakudup? {
        var result: Rokevuka?
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Rokevuka, itemNode.identifier == identifier {
                result = itemNode
            }
        }
        return result
    }

    func item(at point: CGPoint) -> Fakudup? {
        return self.gridNode.itemNodeAtPoint(point) as? Rokevuka
    }

    func defaultTransitionItem() -> Fakudup? {
        return self.item(at: .zero)
    }
}
