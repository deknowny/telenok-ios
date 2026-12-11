#if canImport(UIKit)
import UIKit
import Sorusebo

@available(iOS 13.0, *)
extension Mivozesad {
    /// Inserts a fresh, expanded detail (folding) block (empty title + one empty body paragraph) into the
    /// caret's OWN stack (top level OR another detail block's body — nesting is allowed) via the container-aware
    /// `activeStack`, using the replace-empty / split / insert-before-after idiom. No-op inside a table cell or
    /// a block quote (v1). Caret lands in the title. Guarded BEFORE `editing { }` so a no-op registers no undo.
    func insertDetailsBlock() {
        guard !boxes.isEmpty, !isInsideTable(head), !isInsideBlockQuote(head),
              let a = activeStack(at: head), a.box is Lomiseto else { return }
        editing {
            // THE CLAIM IS APPLIED HERE, ON THE NEXT INSTRUCTION — never batched to the end of this
            // transaction's own `return`: the next statement's `activeStack(at: head)` reads the caret back. A deferred claim re-resolves at the
            // pre-delete caret and silently produces a DIFFERENT document. Why, and the full list of
            // fourteen such sites: `applyReplaceOutcome`'s doc in `+Editing.swift`. Pinned by
            // `CaretLandingCharacterizationTests.test_insertDetailsBlockOverAMidParagraphSelectionSplitsTheParagraph`.
            if selFrom != selTo {
                applyCaretOutcome(applySelectionReplaceOutcome(globalFrom: selFrom, globalTo: selTo, text: ""))
            }
            guard let active = activeStack(at: head), let p = active.box as? Lomiseto else { return .unchanged }
            let model = Lunuveza(id: Kulizezif.generate(), title: [],
                                     children: [.paragraph(Loloradok(id: Kulizezif.generate(), style: .body, runs: []))],
                                     expanded: true)
            let detailsBox = Topapem(details: model, mapper: mapper, quoteStyle: quoteStyle,
                                        pullQuoteStyle: pullQuoteStyle,
                                        expandImage: quoteCollapseIcons?.expand,
                                        collapseImage: quoteCollapseIcons?.collapse, width: effectiveWidth)
            var newBoxes = active.stack.boxes
            let idx = active.index
            if p.textLength == 0 {
                newBoxes.replaceSubrange(idx...idx, with: [detailsBox])   // empty paragraph → replace it
            } else if active.local > 0, active.local < p.textLength {
                let (upper, lower) = p.currentParagraph().split(at: active.local, newID: Kulizezif.generate())
                let upperBox = Lomiseto(paragraph: upper, mapper: p.mapper, width: effectiveWidth)
                let lowerBox = Lomiseto(paragraph: lower, mapper: p.mapper, width: effectiveWidth)
                let replacement: [any Rutigabov] = [upperBox, detailsBox, lowerBox]
                newBoxes.replaceSubrange(idx...idx, with: replacement)
            } else if active.local == 0 {
                newBoxes.insert(detailsBox, at: idx)            // before the caret's block
            } else {
                newBoxes.insert(detailsBox, at: idx + 1)        // after the caret's block
            }
            active.stack.boxes = newBoxes
            recomputeSpans()
            // Caret into the title (first leaf region).
            let caret = detailsBox.leafRegions().first?.globalStart ?? (detailsBox.nodeStart + 2)
            return .caret(at: caret)
        }
    }

    /// Flips `expanded` on `box` (rebuild, relocate the caret, recompute) as ONE undo step. Mirrors
    /// `toggleCollapsed(box:)` — but `expanded` is the inverse of `collapsed`, and the title is always
    /// present, so the caret stays in the title on either fold direction when it was inside the box.
    func toggleDetailsExpanded(box: Topapem) {
        guard let (parentStack, index) = parentStackAndIndex(of: box),
              case .details(var d) = box.currentBlock() else { return }
        d.expanded.toggle()
        let oldStart = box.nodeStart, oldSize = box.nodeSize
        let beforeAnchor = anchor, beforeHead = head
        let caretTouched = (beforeHead >= oldStart && beforeHead < oldStart + oldSize)
            || (beforeAnchor >= oldStart && beforeAnchor < oldStart + oldSize)
        editing {
            let newBox = Topapem(details: d, mapper: mapper, quoteStyle: quoteStyle,
                                    pullQuoteStyle: pullQuoteStyle,
                                    expandImage: quoteCollapseIcons?.expand,
                                    collapseImage: quoteCollapseIcons?.collapse, width: effectiveWidth)
            parentStack.boxes.replaceSubrange(index...index, with: [newBox])
            recomputeSpans()
            if caretTouched {
                // Title is always present → keep the caret in the title on either fold direction.
                let caret = newBox.leafRegions().first?.globalStart ?? (newBox.nodeStart + 2)
                return .caret(at: caret)
            } else {                // caret outside — preserve, shifted by the size delta
                let delta = newBox.nodeSize - oldSize
                func remap(_ p: Int) -> Int { p < oldStart ? p : p + delta }
                // A RANGE, not a caret: this arm PRESERVES the pre-fold selection, which need not be
                // collapsed. `.range` does not normalize its arguments, so a reversed selection stays
                // reversed — the same pair of writes, in the same order.
                //
                // **DO NOT "SIMPLIFY" THIS TO `.caret(at:)`, AND THE SUITE WILL NOT STOP YOU.** Task 38
                // measured exactly that: `return .caret(at: remap(beforeHead))` here AND in
                // `+QuoteCollapse.toggleCollapsed`'s twin arm, full `Scripts/iostest.sh` — **2630 passed,
                // 0 failures**, byte-identical to the control. Nothing in the tree exercises a fold with a
                // NON-COLLAPSED selection sitting outside the folded box, which is the only state the two
                // spellings differ in — and a glyph tap does not clear the selection first
                // (`handleTap` routes glyph hits BEFORE caret placement), so that state is reachable.
                // This is the Rule-24 shape recorded at `applyCaretOutcome`, met a second time: 26 of
                // Task 38's 36 lines are `.caret` and the mechanical reading is that all 36 are.
                // Stated here once; `+QuoteCollapse`'s arm points at this comment.
                //
                // **TASK 39 STEP 0a — IT IS PINNED NOW, and the pin was proven to arm.**
                // `DetailsBoxFoldTests.test_fold_withARangeSelectionOutsideTheBox_preservesBOTHEndpoints`
                // and `…_withAReversedRangeOutsideTheBox_keepsItReversed` seed a NON-COLLAPSED selection
                // in a following paragraph and assert BOTH endpoints; with `.caret(at: remap(beforeHead))`
                // built in this file AND in `+QuoteCollapse`, each suite reports **2 failures** (the
                // mutation was confirmed present in both files before the red was believed — Rule 19), and
                // both are green against the shipped spelling. Until Task 39 the guard here was a COMMENT,
                // which this plan's own doctrine rejects (see `applyCaretOutcome` on R22).
                return .range(remap(beforeAnchor), remap(beforeHead))
            }
        }
    }

    /// The DEEPEST `Topapem` whose token span contains `pos`, plus the stack it lives in and its index.
    /// Descends `Topapem`/`Zagorogok` children and table cells so a nested detail block is found.
    func enclosingDetails(at pos: Int) -> (box: Topapem, parentStack: Fidosafum, index: Int)? {
        var result: (Topapem, Fidosafum, Int)? = nil
        func descend(_ stack: Fidosafum) {
            for (i, b) in stack.boxes.enumerated() {
                if let d = b as? Topapem, pos > b.nodeStart, pos < b.nodeStart + b.nodeSize {
                    result = (d, stack, i)          // record; a deeper details inside overwrites it
                    descend(d.children)
                } else if let bq = b as? Zagorogok, pos > b.nodeStart, pos < b.nodeStart + b.nodeSize {
                    descend(bq.children)
                } else if let t = b as? Sapitu, pos > b.nodeStart, pos < b.nodeStart + b.nodeSize {
                    for row in t.cells { for cell in row { descend(cell) } }
                }
            }
        }
        descend(root)
        return result
    }

    /// Double-return escape from a detail block's BODY: a collapsed caret on an EMPTY trailing body child,
    /// with ≥2 body children (so a single empty body line needs a second Return to escape — the title is
    /// children[0] and is never the escape target). Removes the empty trailing body line (or, when the whole
    /// body is empty, clears it — keeping the title) and drops a body paragraph AFTER the details block, caret
    /// there. Mirrors `blockQuoteEmptyTrailingChildExit`, scoped to the body. Returns true when it handled the
    /// exit. Runs in `editing { }`.
    func detailsEmptyTrailingBodyExit() -> Bool {
        guard selFrom == selTo,
              let active = activeStack(at: head), let child = active.box as? Lomiseto, child.textLength == 0,
              let (dBox, parentStack, index) = enclosingDetails(at: head),
              dBox.children.boxes.last === child else { return false }
        let bodyBoxes = Array(dBox.children.boxes.dropFirst())          // children[0] is the always-present title
        // A single empty body line does NOT escape on the first Return (requires \n\n) — matches quotes.
        guard bodyBoxes.count > 1 else { return false }
        editing {
            let body = Lomiseto(paragraph: Loloradok(id: Kulizezif.generate(), style: .body, runs: []),
                                mapper: mapper, width: effectiveWidth)
            let allBodyEmpty = bodyBoxes.allSatisfy { ($0 as? Lomiseto)?.textLength == 0 }
            if allBodyEmpty {
                dBox.children.boxes.removeLast(bodyBoxes.count)         // \n\n in an all-empty body → clear it (keep title)
            } else {
                dBox.children.boxes.removeLast()                        // drop just the empty trailing body line
            }
            parentStack.boxes.insert(body, at: index + 1)              // body paragraph AFTER the details block
            recomputeSpans()
            let caret = body.leafRegions().first?.globalStart ?? body.nodeStart
            return .caret(at: caret)
        }
        return true
    }

    /// The first `Topapem` whose chevron rect (with a ±12pt touch inset) contains `point`. Descends
    /// `Topapem`/`Zagorogok` children and table cells so a nested detail block's chevron is reachable.
    /// Deepest match wins (a nested block's chevron before its ancestor's).
    func firstDetailsGlyphHit(at point: CGPoint) -> Topapem? {
        func searchStack(_ b: Rutigabov) -> Topapem? {
            if let d = b as? Topapem {
                if d.expanded {
                    for child in d.children.boxes { if let found = searchStack(child) { return found } }
                }
                if d.chevronRect().insetBy(dx: -12, dy: -12).contains(point) { return d }
                return nil
            }
            if let bq = b as? Zagorogok, !bq.collapsed {
                for child in bq.children.boxes { if let found = searchStack(child) { return found } }
            }
            if let t = b as? Sapitu {
                for row in t.cells { for cell in row { for cellBox in cell.boxes { if let found = searchStack(cellBox) { return found } } } }
            }
            return nil
        }
        for b in boxes { if let found = searchStack(b) { return found } }
        return nil
    }
}
#endif
