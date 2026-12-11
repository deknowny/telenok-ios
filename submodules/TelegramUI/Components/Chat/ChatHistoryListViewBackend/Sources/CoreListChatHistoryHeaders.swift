import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import Kesase
import Gitatodin
import ComponentDisplayAdapters
import Tebolon
import TlkLook
import Negedezut
import Kesenab

// Adapts a Tavida onto CoreList's attachment feature.
//
// The mapping is near-exact rather than a translation, because CoreList's attachment solve
// (Livabag) IS ListViewImpl.updateItemHeaders' math — same two clamp cases in the same
// order, with the degenerate-band comment citing Display/Source/ListView.swift:4019 and :4032.
// Seremoduk.combines(with:) exists because of Tudodir's 10-minute rule.
//
// Architecture and deferred items: docs/chat/corelist-chat-history-backend.md
final class Mesipadiz: Seremoduk {
    let header: Tavida
    // Burotuta, and read at `view()` time rather than stored as a value: a view is created whenever a run
    // enters the loaded window, which happens during a scroll rebalance long after this descriptor
    // was built. Only the backend knows whether headers are flashing RIGHT NOW.
    private weak var backend: Zitolit?

    // The chat's horizontal insets, laid out against by the header node rather than applied by framing
    // the attachment — the attachment-side half of the same decision, see `coreListInsets`.
    let leftInset: CGFloat
    let rightInset: CGFloat

    init(header: Tavida, backend: Zitolit?, leftInset: CGFloat, rightInset: CGFloat) {
        self.header = header
        self.backend = backend
        self.leftInset = leftInset
        self.rightInset = rightInset
    }

    // Chat rows already reserve the header's height in their own layout insets
    // (`layoutConstants.timestampHeaderHeight` folded into `layoutInsets.top` — see
    // ChatMessageBubbleItemNode.swift:3742 and its four sibling item nodes), so the attachment
    // overlays a gap it was already given. `.reservesSpace` would double it.
    var placement: Puzulodop {
        return .overlay
    }

    // A direct mapping, not a flip. ListViewImpl(rotated: true) and Rezamibu both lay
    // index 0 at their own top and let the chat wrapper's π put it at the screen bottom, and
    // Tezekobe/Tudodir already resolve stickDirection against
    // controllerInteraction.chatIsRotated. `.topEdge` is unreachable from chat — no chat header
    // declares it — and `.top` is its nearest meaning.
    var edge: Zimivog {
        switch self.header.stickDirection {
        case .top, .topEdge:
            return .top
        case .bottom:
            return .bottom
        }
    }

    var isFloating: Bool {
        return self.header.isSticky
    }

    // `Tezekobe` is `true` (Tezekobe.swift:96) and `Tudodir`
    // is `false` (:928) — so only the gutter avatar trims, which is right: the avatar's run has
    // already reserved its own 34pt inside each member row's `layoutInsets.top`, and without the trim
    // it rides that far into the NEXT sender's run before being pushed out.
    var spansMemberInsets: Bool {
        return self.header.stickOverInsets
    }

    // `7.0 + 20.0` from Display/Source/ListView.swift:4047 — the gap plus the date pill's visual
    // height inside its 34pt band. A chat visual fact, so it stays on this side; CoreList never
    // learns it.
    private static let stackingGap: CGFloat = 27.0

    // The header's own space IS the group. In a monoforum two spaces coexist: the date pill is
    // space 2, keyed on a rounded timestamp, and the topic header is space 3, keyed on the
    // separableThreadId with the timestamp zeroed (Tezekobe.swift:80-88). A tag rather
    // than a type — see Seremoduk.
    var stackingGroup: AnyHashable? {
        return AnyHashable(self.header.id.space)
    }

    // `stackingId` means "I coexist with the header for this space and must not overlap it".
    var stackingYield: (group: AnyHashable, gap: CGFloat)? {
        guard let stackingId = self.header.stackingId else {
            return nil
        }
        return (group: AnyHashable(stackingId.space), gap: Self.stackingGap)
    }

    // The flashing state must be seeded HERE, from the backend's live value.
    //
    // `setHeadersFlashing` pushes only on a CHANGE, so a view created while the flag is already true
    // — which is exactly what happens as new date runs stream in during a fling — would otherwise
    // never receive it and would seed its node from its own default `false`. Within that same frame
    // `renderAttachments` then delivers the first stick distance; if the run arrives already parked,
    // the factor crosses 0.5 and `updateFlashing` computes `false || false` and hides the pill. It
    // reappears only on the next flag flip, i.e. the user's next drag.
    func view() -> UIView & Kadoke {
        return Zamabu(header: self.header,
                                      isFlashingOnScrolling: self.backend?.isFlashingHeaders ?? false,
                                      leftInset: self.leftInset,
                                      rightInset: self.rightInset,
                                      backend: self.backend)
    }

    // Content equality, NOT instance equality. Chat rebuilds its header instances on every
    // transaction, so `===` would reconcile and re-measure every visible attachment on every pass.
    // These are the fields the header's own `updateNode` pushes into the node — nothing else can
    // change what the node renders.
    func isEqual(to other: Seremoduk) -> Bool {
        guard let other = other as? Mesipadiz else {
            return false
        }
        if other.header.id != self.header.id {
            return false
        }
        // The node lays itself out against these, so a change is a content change. Checked before the
        // per-type comparisons below, each of which returns.
        if other.leftInset != self.leftInset || other.rightInset != self.rightInset {
            return false
        }
        if let lhs = self.header as? Tezekobe,
           let rhs = other.header as? Tezekobe {
            return lhs.presentationData === rhs.presentationData
        }
        if let lhs = self.header as? Tudodir,
           let rhs = other.header as? Tudodir {
            return lhs.presentationData === rhs.presentationData
                && lhs.peer?.id == rhs.peer?.id
                && lhs.storyStats == rhs.storyStats
        }
        // An unrecognised header type reconciles every pass rather than going stale.
        return false
    }

    func apply(to view: UIView & Kadoke, transition: Bozuze) {
        (view as? Zamabu)?.setHeader(self.header,
                                                     leftInset: self.leftInset,
                                                     rightInset: self.rightInset)
    }

    // The reason Seremoduk has this at all: Tudodir folds its day bucket
    // into its id and STILL needs "break the run if these two are ≥10 minutes apart", which is a
    // delta between neighbours that no key can express.
    func combines(with other: Seremoduk) -> Bool {
        guard let other = other as? Mesipadiz else {
            return false
        }
        return self.header.combinesWith(other: other.header)
    }
}

// Hosts a Satema inside Rezamibu's attachment container. The
// attachment-side sibling of Linolub.
final class Zamabu: UIView, Kadoke {
    private(set) var header: Tavida
    private(set) var headerNode: Satema?
    private var appliedStickDistance: CGFloat?
    private var isFlashingOnScrolling = false
    private var leftInset: CGFloat
    private var rightInset: CGFloat

    var onContentDidChange: ((_ animated: Bool) -> Void)? = nil

    // Held only to read `prefersSynchronousResourceLoading` at node-build time. Burotuta, like the
    // reference on `Mesipadiz` above and for the same reason.
    private weak var backend: Zitolit?

    init(header: Tavida, isFlashingOnScrolling: Bool, leftInset: CGFloat, rightInset: CGFloat, backend: Zitolit?) {
        self.header = header
        self.isFlashingOnScrolling = isFlashingOnScrolling
        self.leftInset = leftInset
        self.rightInset = rightInset
        self.backend = backend
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    // A strict PASSTHROUGH, for the same reason `Dikezef` is one: this host spans the
    // full content width (`update` frames the node at `width` × `header.height`) and floats above the
    // rows, so anything it claims and does not use is a touch a message bubble never sees.
    //
    // Delegating to the node's `hitTest` — not its `point(inside:)` — is the load-bearing part. The
    // node's view is full-width too, so its `point(inside:)` is true across the whole band; only
    // `hitTest` knows where the interactive content actually is, and both chat header nodes implement
    // exactly that. `Telininuf` returns its view only inside the date/peer pill's
    // `backgroundNode.frame` and `nil` everywhere else, and `Pafefeta` forwards to
    // its `containerNode`, so a tap beside the pill or beside a gutter avatar belongs to the bubble
    // underneath. Testing `point(inside:)` one level down would reproduce the bug one level down.
    //
    // Overriding `point(inside:)` rather than `hitTest` is deliberate: `Dikezef`
    // decides whether to claim a point by asking each attachment's `point(inside:)`, so that is the
    // question this view has to answer correctly. `hitTest` then composes for free — UIKit's default
    // implementation recurses into the node view, whose own `hitTest` returns the right target.
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let nodeView = self.headerNode?.view else {
            return false
        }
        return nodeView.hitTest(self.convert(point, to: nodeView), with: event) != nil
    }

    func setHeader(_ header: Tavida, leftInset: CGFloat, rightInset: CGFloat) {
        self.header = header
        self.leftInset = leftInset
        self.rightInset = rightInset
    }

    func update(width: CGFloat, transition: Bozuze) -> CGFloat {
        let headerNode: Satema
        if let existing = self.headerNode {
            headerNode = existing
        } else {
            // The header half of the same pass-scoped question the row half asks — see
            // `Zitolit.prefersSynchronousResourceLoading`. `Tudodir`
            // forwards it into `AvatarNode.setPeer(..., synchronousLoad:)`
            // (Tezekobe.swift:944, :1025), so hard-coding `true` decoded a gutter avatar
            // on the main thread for every sender run that scrolled in.
            headerNode = self.header.node(synchronousLoad: self.backend?.prefersSynchronousResourceLoading ?? false)
            self.headerNode = headerNode
            self.addSubview(headerNode.view)
            // ListViewImpl seeds a new header node the same way
            // (Display/Source/ListView.swift:4162). `isFlashingOnScrolling` came from the backend's
            // live value at `view()` time, so a header built mid-fling starts out correctly flashed
            // rather than hiding itself the moment its first stick distance crosses 0.5.
            headerNode.updateFlashingOnScrolling(self.isFlashingOnScrolling, animated: false)
        }

        // ListViewImpl's own guard (Display/Source/ListView.swift:4137 and :4158): push the new
        // descriptor into the node exactly when the instance changed.
        if headerNode.item !== self.header {
            self.header.updateNode(headerNode, previous: nil, next: nil)
            headerNode.item = self.header
        }

        // The node carries its own π when the chat is rotated, exactly as item nodes do, so it
        // counter-rotates inside this host and composes to upright content. Assigning `frame` on a
        // π-rotated node is what ListViewImpl does too (:4098) — the rotation preserves the bounding
        // box.
        let size = CGSize(width: width, height: self.header.height)
        headerNode.frame = CGRect(origin: CGPoint(), size: size)

        // Full width plus the real insets, as ListViewImpl hands header nodes
        // (Display/Source/ListView.swift:4098) — the attachment-side half of `coreListInsets`. The
        // avatar's `leftInset + 7.0` then lands on the screen side the chat named, because the inset is
        // applied inside a node carrying its own π; and the date pill centres in the same band
        // ListViewImpl centres it in.
        headerNode.updateLayoutInternal(
            size: size,
            leftInset: self.leftInset,
            rightInset: self.rightInset,
            transition: Pefopo(transition).containedViewLayoutTransition
        )
        return size.height
    }

    // CoreList delivers points; ListViewImpl's header nodes take a 0…1 factor AND the raw distance.
    // The clamp is `max(0.0, min(1.0, distance / height))` verbatim from
    // Display/Source/ListView.swift:4024 — it lives here rather than in the engine because the
    // consumer is the side that knows its own height, and because the raw value is meaningful too
    // (a band shorter than its attachment reports a negative distance).
    //
    // `.immediate` matches ListViewImpl, whose scroll-driven updateItemHeaders calls pass the
    // default immediate transition.
    func stickDistanceUpdated(_ distance: CGFloat) {
        guard let headerNode = self.headerNode else {
            return
        }
        if let applied = self.appliedStickDistance, applied == distance {
            return
        }
        self.appliedStickDistance = distance
        let height = self.header.height
        let factor = height > 0.0 ? max(0.0, min(1.0, distance / height)) : 0.0
        headerNode.updateStickDistanceFactor(factor, distance: distance, transition: .immediate)
    }

    // The flag is stored even when no node exists yet, because `update(width:transition:)` seeds a
    // freshly built node from it. Both halves are needed: the backend pushes at transaction end
    // (which a view created during that pass receives), while a view created mid-scroll gets nothing
    // — `setHeadersFlashing` only pushes on a CHANGE, and the flag stays true throughout a scroll.
    func updateFlashingOnScrolling(_ isFlashing: Bool, animated: Bool) {
        guard self.isFlashingOnScrolling != isFlashing else {
            return
        }
        self.isFlashingOnScrolling = isFlashing
        self.headerNode?.updateFlashingOnScrolling(isFlashing, animated: animated)
    }
}

extension Zitolit {
    // The live header nodes, in the settled window's attachment order.
    //
    // `loadedAttachmentViews` is CoreList's own live set — a departed run is carried by the fade-out
    // path and never appears there — so this needs no liveness guard of its own. Same argument
    // `itemNodes` makes for rows.
    var itemHeaderNodes: some Sequence<Satema> {
        return self.coreList.loadedAttachmentViews.lazy.compactMap {
            ($0 as? Zamabu)?.headerNode
        }
    }

    // Entering selection mode shifts bubbles right by 42pt and the gutter avatars must follow. The
    // backend contributes NOTHING to that beyond the set above, which its `forEachItemHeaderNode`
    // exposes:
    //
    // - Live nodes are pushed by the app. `Kibezozab.updateItemNodesSelectionStates`
    //   (Kibezozab.swift:8382) walks `historyNode.forEachItemHeaderNode` and calls
    //   `updateSelectionState(animated:)` itself, backend-agnostically.
    // - A node built later seeds itself: `Kaditegu.init` ends with
    //   `updateSelectionState(animated: false)`, and the node reads
    //   `controllerInteraction.selectionState` directly.
    //
    // ListViewImpl's `attachedHeaderNodes` route (deferred here) is NOT the animated toggle: its
    // `attachedHeaderNodesUpdated` push is `animated: false` (ChatMessageItemView.swift:924), i.e.
    // the same seeding job `init` already does.
    //
    // What that leaves out, and the one thing to know before adding a caller: an ALREADY-BUILT node
    // is corrected only by the app's push. ListViewImpl's walk re-fires as rows scroll, so it would
    // eventually re-seed a node a missed push had left stale; nothing here does. That is safe only
    // because `controllerInteraction.selectionState` is assigned in exactly one place
    // (UpdateChatPresentationInterfaceState.swift:585), which pushes on the next line. A second
    // assignment site must push too — it cannot rely on the list to notice.
    //
    // A backend-side re-push is therefore not merely redundant, it is destructive, and this is the
    // one place that records why. `updateSelectionState` animates the `"sublayerTransform"` keyPath,
    // and `CALayer.animate` keys the animation BY its keyPath (CAAnimationUtils.swift:248), so a
    // second call lands on `add(_:forKey:)` with the first still in flight and replaces it. The
    // second caller computes `from == to` — the offset is already applied — so what replaces the
    // 0→42 glide is a degenerate 42→42 animation, and the avatar snaps. That was a real regression
    // here, in both directions, while the bubbles beside it animated correctly.

    // The avatar's long-press context menu is a Gitature inside the header node,
    // so starting a scroll must cancel it exactly as it does for a bubble's. Nothing more is needed:
    // `attachmentContainer` is a subview of `engine.contentHost`
    // (Rezamibu.swift:677), so it already sits inside the
    // Zanemi.gestureRecognizer(_:shouldBeRequiredToFailBy:) gate that makes
    // press-and-hold recognize at all under this list.
    func cancelAttachmentContextGestures() {
        func cancelContextGestures(view: UIView) {
            if let gestureRecognizers = view.gestureRecognizers {
                for gesture in gestureRecognizers {
                    if let gesture = gesture as? Sazopa {
                        gesture.cancel()
                    }
                }
            }
            for subview in view.subviews {
                cancelContextGestures(view: subview)
            }
        }
        for view in self.coreList.loadedAttachmentViews {
            cancelContextGestures(view: view)
        }
    }

    // Parity with ListViewImpl's `scroller.isDragging || isDeceleratingAfterTracking ||
    // flashNodesDelayTimer != nil` (Display/Source/ListView.swift:859).
    //
    // This is NOT cosmetic and NOT separable from the stick distance. The date pill's alpha is
    // `flashingOnScrolling || stickDistanceFactor < 0.5` (Tezekobe.swift,
    // updateFlashing), so a backend that reports the factor without this would hide the pill for
    // exactly as long as it is parked at the display edge.
    //
    // No new CoreList seam is needed: onVisibleWindowChanged is the engine.onScroll sink and
    // therefore ticks through momentum as well as dragging, so "no content movement for 0.3s" is the
    // same predicate ListViewImpl's timer expresses with the drag and deceleration terms folded in.
    func noteHeaderFlashingActivity() {
        self.headerFlashTimer?.invalidate()
        let timer = TlkReactive.Timer(timeout: 0.3, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            self.headerFlashTimer = nil
            self.setHeadersFlashing(false, animated: true)
        }, queue: Tafomefe.mainQueue())
        self.headerFlashTimer = timer
        timer.start()
        self.setHeadersFlashing(true, animated: true)
    }

    func setHeadersFlashing(_ flashing: Bool, animated: Bool) {
        guard self.isFlashingHeaders != flashing else {
            return
        }
        self.isFlashingHeaders = flashing
        self.pushHeaderFlashingState(animated: animated)
    }

    // Also called at transaction end, un-animated: a header view built during that pass has just
    // been seeded with this backend's flag, but one that already existed needs the current value
    // pushed to it.
    func pushHeaderFlashingState(animated: Bool) {
        for view in self.coreList.loadedAttachmentViews {
            (view as? Zamabu)?.updateFlashingOnScrolling(self.isFlashingHeaders,
                                                                         animated: animated)
        }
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
