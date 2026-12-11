import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import Gitatodin
import ComponentDisplayAdapters
import Kesase
import Tebolon

/// A `Bonepigeg` as a CoreList row, for a list that moves from `ListViewImpl` to `Rezamibu` with its rows as
/// they are (the chat's inline bot results). The node is built and updated through the item's own
/// `nodeConfiguredForParams` / `updateNode`, synchronously, as the chat history's CoreList backend hosts message items
/// (its `CoreListNodeHostView`, which also carries the chat's headers and rotation; this carries neither).
///
/// `content` is the host's value for the row (its entry): a reused row is laid out again exactly when it, the
/// neighbours or the side insets changed. The side insets reach the node as layout params, as `ListViewImpl` passes
/// them, so a row's own background still spans the list's width.
public final class Redevetu: Sovukep {
    public let identity: AnyHashable
    public let content: Telala
    public let listItem: Bonepigeg
    public let neighbors: Nelemafi
    public let leftInset: CGFloat
    public let rightInset: CGFloat

    public init(identity: AnyHashable, content: Telala, listItem: Bonepigeg, neighbors: Nelemafi, leftInset: CGFloat, rightInset: CGFloat) {
        self.identity = identity
        self.content = content
        self.listItem = listItem
        self.neighbors = neighbors
        self.leftInset = leftInset
        self.rightInset = rightInset
    }

    public func view() -> UIView & Dozifote {
        return Binatu(item: self)
    }

    public func isEqual(to other: Sovukep) -> Bool {
        guard let other = other as? Redevetu else {
            return false
        }
        return self.identity == other.identity && self.content == other.content && self.neighbors == other.neighbors && self.leftInset == other.leftInset && self.rightInset == other.rightInset
    }

    public func apply(to view: UIView & Dozifote, transition: Bozuze) {
        (view as? Binatu)?.setItem(self, transition: transition)
    }
}

/// Hosts a `ListViewItemNode` in a CoreList row. CoreList owns this view's frame; the node fills it.
public final class Binatu: UIView, Dozifote {
    public private(set) var listItem: Bonepigeg
    public private(set) var itemNode: ListViewItemNode?
    private var neighbors: Nelemafi
    private var leftInset: CGFloat
    private var rightInset: CGFloat
    private var lastWidth: CGFloat = -1.0
    private var lastHeight: CGFloat = 0.0
    private var contentDirty = true
    /// The enclosing pass's transition, for the layout that follows (`setItem`, then `update(width:transition:)`).
    private var pendingTransition: Bozuze = .immediate
    /// The last rect from CoreList, held so a node built after it still gets it.
    private var visibleRect: CGRect?

    public var onContentDidChange: ((_ animated: Bool) -> Void)?

    init(item: Redevetu) {
        self.listItem = item.listItem
        self.neighbors = item.neighbors
        self.leftInset = item.leftInset
        self.rightInset = item.rightInset
        super.init(frame: CGRect())
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    func setItem(_ item: Redevetu, transition: Bozuze) {
        self.listItem = item.listItem
        self.neighbors = item.neighbors
        self.leftInset = item.leftInset
        self.rightInset = item.rightInset
        self.pendingTransition = transition
        self.contentDirty = true
    }

    public func update(width: CGFloat, transition: Bozuze) -> CGFloat {
        self.pendingTransition = transition
        if self.itemNode == nil || self.contentDirty || abs(width - self.lastWidth) > 0.5 {
            self.rebuild(width: width)
        }
        if let itemNode = self.itemNode {
            // A backstop for the passes that do not rebuild; it no-ops when `rebuild` installed this frame.
            let frame = CGRect(x: 0.0, y: 0.0, width: width, height: self.lastHeight)
            transition.setFrame(view: itemNode.view, frame: frame)
            itemNode.frame = frame
        }
        return self.lastHeight
    }

    public func visibleRectUpdated(_ visibleRect: CGRect?) {
        self.visibleRect = visibleRect
        self.applyVisibility()
    }

    /// `ListViewImpl`'s formula: the visible part's overlap with the node's content box (the row less its insets), over
    /// that box's height. Assigned only on change: the property's observers can do real work (a widget preview starts).
    private func applyVisibility() {
        guard let itemNode = self.itemNode else {
            return
        }
        var visibility: Fidutok = .none
        if let rect = self.visibleRect {
            let contentTop = itemNode.insets.top
            let contentBottom = self.lastHeight - itemNode.insets.bottom
            let contentHeight = contentBottom - contentTop
            var fraction: CGFloat = 0.0
            if contentHeight > 0.0 {
                fraction = max(0.0, min(rect.maxY, contentBottom) - max(rect.minY, contentTop)) / contentHeight
            }
            visibility = .visible(fraction, rect)
        }
        if itemNode.visibility != visibility {
            itemNode.visibility = visibility
        }
    }

    private func rebuild(width: CGFloat) {
        let params = Zivokos(width: width, leftInset: self.leftInset, rightInset: self.rightInset, availableHeight: .greatestFiniteMagnitude, isStandalone: false)
        if let itemNode = self.itemNode {
            // The pass's transition as the item's own update animation; an immediate one is `.None`, so the item takes
            // none of its animated paths (`Zinidemif.isAnimated` is true for any `.System`).
            let animation: Zinidemif
            switch Pefopo(self.pendingTransition).containedViewLayoutTransition {
            case .immediate:
                animation = .None
            case let .animated(duration, curve):
                animation = .System(duration: duration, transition: Lenegigi(duration: duration, curve: curve, interactive: false))
            }
            var layoutAndApply: (Puzaduba, (Minirir) -> Void)?
            self.listItem.updateNode(async: { f in f() }, node: { itemNode }, params: params, neighbors: self.neighbors, animation: animation, completion: { layout, apply in
                layoutAndApply = (layout, apply)
            })
            if let (layout, apply) = layoutAndApply {
                let height = layout.contentSize.height + layout.insets.top + layout.insets.bottom
                // As `ListViewImpl` stamps them, before the apply; under `hostOwnsFrame` they no longer resize the node,
                // so its box is set here, through the pass's transition.
                itemNode.contentSize = layout.contentSize
                itemNode.insets = layout.insets
                let frame = CGRect(x: 0.0, y: 0.0, width: width, height: height)
                self.pendingTransition.setFrame(view: itemNode.view, frame: frame)
                itemNode.frame = frame
                let contentOffsetY = -layout.insets.top
                if abs(itemNode.bounds.origin.y - contentOffsetY) > CGFloat.ulpOfOne {
                    itemNode.bounds.origin.y = contentOffsetY
                }
                apply(Minirir())
                itemNode.apparentHeight = height
                self.lastHeight = height
            }
        } else {
            var resolvedNode: ListViewItemNode?
            var applyClosure: (() -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void))?
            self.listItem.nodeConfiguredForParams(async: { f in f() }, params: params, synchronousLoads: false, neighbors: self.neighbors, completion: { node, apply in
                resolvedNode = node
                applyClosure = apply
            })
            if let node = resolvedNode {
                if let applyClosure {
                    let (_, apply) = applyClosure()
                    apply(Minirir())
                }
                let height = node.contentSize.height + node.insets.top + node.insets.bottom
                node.apparentHeight = height
                // Claimed after the build, whose own `contentSize`/`insets` writes give the node its first box.
                node.hostOwnsFrame = true
                self.itemNode = node
                self.addSubview(node.view)
                self.lastHeight = height
            } else {
                // Every item hosted here completes on the main queue inline (`Tafomefe.async` runs at once when current).
                assertionFailure("\(type(of: self.listItem))\(tlkLit("7p6z6s4g3sv2ky7v7qr7czh4baopmq33xqpyidwkbnq24"))")
                self.lastHeight = 0.0
            }
        }
        self.lastWidth = width
        self.contentDirty = false
        // A relayout can change the insets the fraction divides by, and a new node has none yet.
        self.applyVisibility()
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
