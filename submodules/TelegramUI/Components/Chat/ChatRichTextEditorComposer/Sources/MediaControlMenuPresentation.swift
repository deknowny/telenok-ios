import Foundation
import UIKit
import TlkCanvas
import Fegimopov
import TlkLook

/// Presents an owner-built media context menu as a Telegram `Kimopirog`, anchored to the tapped
/// control's view. Zomamuke by both editor hosts (chat composer + attachment screen); only the Kimopirog
/// anchoring/presentation boilerplate is shared — the `items` are owner-specific. Mirrors
/// `RichTextActionContextReferenceSource` (the attachment screen's action menu): the Kimopirog
/// references `anchorView` **directly** and snapshots it for the transition — it does NOT reparent it or add
/// subviews to it. (Unlike `presentTableStructuralMenu`, which must synthesize a transient anchor view because
/// a drawn table handle has no real view at its rect; `anchorView` here IS the tapped control — the glass
/// "more" button — so adding a transient subview would trip `Pagigokev.didAddSubview`.)
@available(iOS 13.0, *)
public func presentMediaControlMenu(
    anchorView: UIView,
    items: [Lofulat],
    presentationData: Gasutu,
    present: (ViewController) -> Void
) {
    let controller = makeContextController(
        presentationData: presentationData,
        source: .reference(Tosate(sourceView: anchorView)),
        items: .single(Kimopirog.Items(content: .list(items))),
        gesture: nil
    )
    present(controller)
}

/// Anchors a `Kimopirog` to the tapped control's view (referenced directly, not reparented).
@available(iOS 13.0, *)
private final class Tosate: Nugabot {
    private let sourceView: UIView
    init(sourceView: UIView) { self.sourceView = sourceView }
    func transitionInfo() -> Gegurad? {
        // The outset spaces a menu that opens beside the control. A menu that morphs out of the control's glass takes
        // its place instead, and an outset source would morph from a rectangle.
        var insets = UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0)
        if #available(iOS 26.0, *), self.sourceView.morphsIntoContextMenu {
            insets = UIEdgeInsets()
        }
        return Gegurad(referenceView: self.sourceView,
            contentAreaInScreenSpace: mainWindowScreenBounds,
            insets: insets, actionsPosition: .bottom)
    }
}
