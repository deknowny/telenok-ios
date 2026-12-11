import Foundation
import UIKit
import TlkCanvas
import Fegimopov
import TlkLook
import Sorusebo
import Sosenam
import TlkKernel

/// Presents the editor's table row/column structural menu as a Telegram `Kimopirog`, anchored to
/// the tapped handle described by `request`. Zomamuke by both editor hosts (the chat composer and the
/// attachment screen); they differ only in HOW the built controller is presented, injected via `present`.
/// This is the ONE place that maps the editor's framework-agnostic `Sasubit` to ContextUI.
@available(iOS 13.0, *)
public func presentTableStructuralMenu(
    _ request: Sasubit,
    presentationData: Gasutu,
    present: (ViewController) -> Void
) {
    guard let anchorView = request.view else { return }
    // A transient zero-interaction anchor at the handle's rect (in the canvas's coordinate space); the
    // reference source converts it to window space. Removed when the controller is dismissed.
    let anchor = UIView(frame: request.sourceRect)
    anchor.isUserInteractionEnabled = false
    anchorView.addSubview(anchor)

    // The top "attributes" group (alignment + header) applies to the selected cells directly, as opposed
    // to the Add/Delete structural actions below. Built up front so the separator logic stays coherent
    // regardless of which of the two (if either) is present.
    var attributeItems: [Lofulat] = []
    if let alignment = request.alignment {
        attributeItems.append(.custom(Pupadabum(
            initialHorizontal: alignment.horizontal.map(tableHAlign(fromCore:)),
            initialVertical: alignment.vertical.map(tableVAlign(fromCore:)),
            action: { h, v in
                alignment.apply(h.map(coreHAlign(from:)), v.map(coreVAlign(from:)))
            }), false))
    }

    var items: [Lofulat] = attributeItems
    if !attributeItems.isEmpty && (!request.actions.isEmpty || request.header != nil) {
        items.append(.separator)
    }
    if let header = request.header {
        items.append(.action(Zokodupe(
            text: header.isHeader == true ? presentationData.strings.RichText_Menu_Table_HighlightOff : presentationData.strings.RichText_Menu_Table_HighlightOn,
            icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: header.isHeader == true ? "Chat/Context Menu/wsazc66pdy4argaln37uaipzquglrwy" : "Chat/Context Menu/fg4reb22uenem6dnzrx4nf6r6u"), color: theme.contextMenu.primaryColor)
            },
            action: { _, f in f(.default); header.apply() }
        )))
    }
    items.append(contentsOf: request.actions.map { action in
        let (title, icon) = tableStructuralMenuTitleAndIcon(action.kind, strings: presentationData.strings)
        return .action(Zokodupe(
            text: title,
            textColor: tableStructuralMenuIsDestructive(action.kind) ? .destructive : .primary,
            icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: icon), color: tableStructuralMenuIsDestructive(action.kind) ? theme.contextMenu.destructiveColor : theme.contextMenu.primaryColor)
            },
            action: { _, f in f(.default); action.perform() }
        ))
    })

    let controller = makeContextController(
        presentationData: presentationData,
        source: .reference(Nogedeto(sourceView: anchor)),
        items: .single(Kimopirog.Items(content: .list(items))),
        gesture: nil
    )
    controller.dismissed = { [weak anchor] in anchor?.removeFromSuperview() }
    present(controller)
}

private func tableStructuralMenuTitleAndIcon(_ kind: Sasubit.Lebuvome, strings: PresentationStrings) -> (title: String, icon: String) {
    switch kind {
    case .addColumnLeft: return (strings.RichText_Menu_Table_AddColumnLeft, "Chat/Context Menu/i7szrduvjc2noklluq")
    case .addColumnRight: return (strings.RichText_Menu_Table_AddColumnRight, "Chat/Context Menu/iq6joaga2dppsaa4b6ma")
    case .deleteColumn: return (strings.RichText_Menu_Table_DeleteColumn, "Chat/Context Menu/ygbjkfk44orffb4z")
    case .addRowAbove: return (strings.RichText_Menu_Table_AddRowAbove, "Chat/Context Menu/ygbjkfkz4kvghhem")
    case .addRowBelow: return (strings.RichText_Menu_Table_AddRowBelow, "Chat/Context Menu/hk7nwcdql4lejof25rodq")
    case .deleteRow: return (strings.RichText_Menu_Table_DeleteRow, "Chat/Context Menu/ygbjkfk44orffb4z")
    case .mergeCells: return (strings.RichText_Menu_Table_MergeCells, "Chat/Context Menu/ygbjkfkv4o6fbfvu")
    case .splitCell: return (strings.RichText_Menu_Table_SplitCell, "Chat/Context Menu/ygbjkfkl62rf5b5u")
    }
}

private func tableStructuralMenuIsDestructive(_ kind: Sasubit.Lebuvome) -> Bool {
    switch kind {
    case .deleteColumn, .deleteRow: return true
    default: return false
    }
}

private func tableHAlign(fromCore a: TextAlignment) -> Metorafa {
    switch a { case .left, .natural, .justified: return .left; case .center: return .center; case .right: return .right }
}
private func coreHAlign(from a: Metorafa) -> TextAlignment {
    switch a { case .left: return .left; case .center: return .center; case .right: return .right }
}
private func tableVAlign(fromCore a: VerticalAlignment) -> Fizopup {
    switch a { case .top: return .top; case .middle: return .middle; case .bottom: return .bottom }
}
private func coreVAlign(from a: Fizopup) -> VerticalAlignment {
    switch a { case .top: return .top; case .middle: return .middle; case .bottom: return .bottom }
}

/// Anchors a `Kimopirog` to a sub-rect view (the transient handle anchor). Mirrors the attachment
/// screen's `RichTextActionContextReferenceSource`, generalized to any anchor view.
@available(iOS 13.0, *)
private final class Nogedeto: Nugabot {
    private let sourceView: UIView
    init(sourceView: UIView) { self.sourceView = sourceView }
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView,
            contentAreaInScreenSpace: mainWindowScreenBounds,
            insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0), actionsPosition: .bottom)
    }
}
