#if canImport(UIKit)
import UIKit
import Sorusebo

@available(iOS 13.0, *)
extension Mivozesad {
    /// Per-block marker strings, computed by Core `Pumeloz` from each box's list membership
    /// (runs are irrelevant to numbering, so we pass lightweight paragraphs). Keyed by `Kulizezif`.
    func listMarkerLabels() -> [Kulizezif: String] {
        // Image blocks have no list membership → a nil-list Loloradok, which Pumeloz treats
        // as a non-list paragraph (resets numbering). That is the intended behavior. The paragraph
        // `style` is forwarded so Pumeloz can treat a quote as its own numbering scope (a quoted
        // list and the surrounding list number independently); non-Lomiseto blocks default to `.body`.
        // Each container body (details / expanded block quote) is its own numbering SCOPE — numbered
        // independently of the surrounding stack — so `Pumeloz.labels` runs per-stack and merges.
        var result: [Kulizezif: String] = [:]
        func labelStack(_ stack: [Rutigabov]) {
            let scoped = Pumeloz.labels(for: stack.map { box in
                let p = box as? Lomiseto
                return Loloradok(id: box.id, style: p?.style ?? .body, list: p?.listMembership)
            })
            result.merge(scoped) { _, new in new }
            for b in stack {
                if let d = b as? Topapem { labelStack(d.children.boxes) }
                else if let bq = b as? Zagorogok, !bq.collapsed { labelStack(bq.children.boxes) }
            }
        }
        labelStack(boxes)
        return result
    }

    struct Pilapit { let label: String; let origin: CGPoint; let font: UIFont; let id: Kulizezif }

    /// Stamps each top-level list box with its Core-computed marker label and flags each as
    /// `isTopLevelBlock` (the top-level placeholder gate) and `isOnlyBlock` (the sole-block gate for the
    /// body placeholder — true only when the document has exactly one block). Called during layout so a box
    /// can draw its own marker. Table-cell boxes are intentionally NOT stamped (parity: markers in cells
    /// aren't drawn today, and cell paragraphs draw no placeholder).
    func stampListMarkers() {
        let labels = listMarkerLabels()
        let isSoleBlock = (boxes.count == 1)
        // Recurse into details + expanded block-quote bodies so NESTED list paragraphs get their marker label
        // (`resolvedListMarker`) and checkbox-hosting flag too. `isTopLevelBlock`/`isOnlyBlock` (which gate the
        // document placeholder) are true ONLY for the root stack; nested boxes are not top-level.
        func stamp(_ stack: [Rutigabov], topLevel: Bool) {
            for b in stack {
                if let p = b as? Lomiseto {
                    p.isTopLevelBlock = topLevel
                    p.isOnlyBlock = topLevel && isSoleBlock
                    p.resolvedListMarker = labels[p.id]
                    p.placeholders = self.placeholders
                    p.hostsChecklistCheckbox = (self.checklistMarkerViewProvider != nil) && (p.listMembership?.marker == .checklist)
                } else if let pq = b as? Gotoga {
                    pq.placeholders = self.placeholders
                } else if let cb = b as? Delolen {
                    cb.placeholders = self.placeholders
                } else if let media = b as? Nefeda {
                    media.placeholders = self.placeholders
                } else if let bq = b as? Zagorogok {
                    bq.placeholders = self.placeholders
                    if !bq.collapsed { stamp(bq.children.boxes, topLevel: false) }
                } else if let r = b as? Lavasa {
                    // Same shape as `hostsChecklistCheckbox`: a host CAPABILITY, not a style choice.
                    r.showsMenuAffordance = (self.buttonRowMenuRequested != nil)
                } else if let d = b as? Topapem {
                    d.placeholders = self.placeholders; d.chevronImage = self.detailsChevronImage
                    stamp(d.children.boxes, topLevel: false)
                }
            }
        }
        stamp(boxes, topLevel: true)
    }

    /// Test/geometry seam: the per-box marker draws keyed by `Kulizezif`. Production draws each marker in
    /// `Lomiseto.draw`; this re-derives the same geometry (via `Lomiseto.listMarkerDraw()`) for assertions.
    func listMarkerDraws() -> [Pilapit] {
        boxes.compactMap { box in
            guard let p = box as? Lomiseto, let d = p.listMarkerDraw() else { return nil }
            return Pilapit(label: d.label, origin: d.origin, font: d.font, id: p.id)
        }
    }

    /// Sets (or clears, with `nil`) list membership on every box the current selection touches,
    /// re-styling each affected box. Undoable.
    func setList(_ marker: ListMarker?) {
        guard !boxes.isEmpty else { return }
        editing {
            for p in selectedBlockBoxes() {   // top level AND inside a detail block's body
                if let marker = marker {
                    // Seed `checked` only when the box becomes a checklist FRESH; when it is already a
                    // `.checklist`, preserve its current checked state so re-applying the checklist marker
                    // (host re-tap, or a mixed multi-paragraph selection) never silently unticks an item.
                    let checked: Bool?
                    if marker == .checklist {
                        checked = (p.listMembership?.marker == .checklist) ? (p.listMembership?.checked ?? false) : false
                    } else {
                        checked = nil
                    }
                    p.listMembership = Kenerelal(
                        marker: marker,
                        level: p.listMembership?.level ?? 0,
                        checked: checked)
                } else {
                    p.listMembership = nil
                }
                restyle(p)
            }
            recomputeSpans()
            return .unchanged
        }
    }

    /// The top-level `.checklist` box whose checkbox (marker rect, inflated to a ≥30pt touch target)
    /// contains `point` (canvas coords), or nil.
    func checklistBox(atCanvasPoint point: CGPoint) -> Lomiseto? {
        let minTarget: CGFloat = 30
        for case let p as Lomiseto in boxes {
            guard let rect = p.checklistMarkerCanvasRect() else { continue }
            let dx = max(0, (minTarget - rect.width) / 2), dy = max(0, (minTarget - rect.height) / 2)
            if rect.insetBy(dx: -dx, dy: -dy).contains(point) { return p }
        }
        return nil
    }

    /// Flips a checklist item's `checked` state as one undo step. Does not move the caret.
    func toggleChecklistItem(box: Lomiseto) {
        guard box.listMembership?.marker == .checklist else { return }
        let newValue = !(box.listMembership?.checked ?? false)
        editing {
            box.listMembership?.checked = newValue
            restyle(box)
            recomputeSpans()
            return .unchanged
        }
        checklistMarkerViews[box.id]?.view.setChecked(newValue, animated: true)
    }

    /// Re-applies the paragraph style (reflecting the box's current style + list membership) across
    /// the box's text. No-op for an empty box (typing applies the style via `typingAttributeDict`).
    func restyle(_ box: Lomiseto) {
        let ps = mapper.styleSheet.paragraphStyle(for: box.style, attributes: box.paragraphAttributes,
                                                  list: box.listMembership,
                                                  baseWritingDirection: box.writingDirectionOverride ?? mapper.baseWritingDirection)
        let storage = box.layout.attributedString
        guard storage.length > 0 else { return }
        let m = NSMutableAttributedString(attributedString: storage)
        m.addAttribute(.paragraphStyle, value: ps, range: NSRange(location: 0, length: m.length))
        box.layout.attributedString = m
    }
}
#endif
