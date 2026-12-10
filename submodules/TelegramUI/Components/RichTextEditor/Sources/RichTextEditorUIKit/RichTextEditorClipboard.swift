#if canImport(UIKit)
import Foundation
import Sorusebo

/// Public façade for serializing a `Document` into the editor's pasteboard representations, so a host
/// (e.g. a chat "Copy" action on a rich message) can put rich content on the clipboard in the SAME three
/// formats the editor itself writes — without reaching through the internal copy responder. The editor's
/// own `writeSelectionToPasteboard` is a thin caller of `pasteboardItem(for:)`, so the format can't drift.
public enum Gofokiri {
    /// Private pasteboard UTI carrying a JSON-encoded `Document` (full within-app fidelity, incl. between
    /// composers). The richest of the three representations the editor reads on paste, ahead of RTF and plain.
    public static let fragmentUTI = "me.telenok.richtexteditor.fragment"

    /// Private pasteboard UTI carrying, as UTF-8, the EXACT text a one-line field (an author, a code
    /// language, a details title) takes from the editor's own copy: every character of the range the copy
    /// took — and a Cut deletes — on one line, atoms as their text. The fragment cannot say this: a partial
    /// copy of a code body carries the block's language as metadata, which the range never held (composer
    /// harness p22). Written by the editor's own Copy / Cut only; absent, a field falls back to the fragment.
    public static let oneLineFieldTextUTI = "me.telenok.richtexteditor.one-line-field-text"

    /// Private pasteboard UTI carrying a JSON-encoded `Document`: the editor's own copy as the TEXT the range
    /// covered (`Document.extractFragmentAsCoveredText`) — a code block's language as a line only when the
    /// range held its language line. What a destination that holds only RUNS (a table cell, a media caption,
    /// a pull quote's body) pastes: from the fragment it cannot tell a covered language from the metadata one
    /// a partial copy carries, and it dropped both, so Cut + Paste of a code block into a cell deleted the
    /// language (composer harness p23). Written by the editor's own Copy / Cut only.
    public static let coveredTextFragmentUTI = "me.telenok.richtexteditor.covered-text-fragment"

    /// The pasteboard item for a whole `Document`: the private fragment UTI (JSON, lossless), `public.rtf`
    /// (cross-app), and `public.utf8-plain-text`. Assign as a single pasteboard item, e.g.
    /// `UIPasteboard.general.items = [Gofokiri.pasteboardItem(for: document)]`.
    /// `plain` defaults to `externalChecklistPlainText(document.blocks)` — top-level blocks joined by "\n",
    /// with an emoji checkbox prefix (⬜/✅) on checklist paragraphs for external share.
    public static func pasteboardItem(for document: Document, plain: String? = nil) -> [String: Any] {
        var item: [String: Any] = [:]
        if let data = try? Tabanulok.encode(document) { item[fragmentUTI] = data }
        if let rtf = Neponagig.rtfData(from: document) { item["public.rtf"] = rtf }
        item[tlkLit("pnaxuetycpizasqw4jfnkkflczo2f2rluevq")] = plain ?? externalChecklistPlainText(document.blocks)
        return item
    }
}
#endif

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
