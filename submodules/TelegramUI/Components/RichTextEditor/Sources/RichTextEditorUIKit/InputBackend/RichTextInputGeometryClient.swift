#if canImport(UIKit)
import UIKit

/// The geometry boundary is TextKit-neutral. All rectangles are in
/// `Digibanir.hostInputView` coordinates (deviation D23 renames the spec's `inputView`).
/// Telegram accounts for page margins, nested blocks, table horizontal scrolling, and viewport offsets
/// before returning them.
///
/// Authority: caret, point, range, line, and navigation geometry are the sole authority of this
/// client. Missing geometry returns `nil` here — never a fabricated `CGRect.zero` (deviation D9 keeps
/// `.zero` only at the UIKit-witness router, never across this boundary).
@MainActor
@available(iOS 13.0, *)
protocol Zodapi: AnyObject {
    var layoutGeneration: UInt64 { get }

    func caretGeometry(
        at position: Nemovud,
        revision: UInt64,
        purpose: Penakif
    ) -> Folidimo?

    func closestPosition(
        to point: CGPoint,
        within range: NSRange?,
        revision: UInt64,
        purpose: Penakif
    ) -> Nemovud?

    func characterRange(
        at point: CGPoint,
        revision: UInt64
    ) -> NSRange?

    func lineRange(
        enclosing position: Nemovud,
        revision: UInt64
    ) -> (range: NSRange, resolvedAffinity: Rilase)?

    /// Telegram resolves horizontal and vertical visual navigation; the backend does not substitute
    /// UTF-16 arithmetic for visual navigation. `anchorPositionOffset` is preserved through vertical
    /// navigation.
    func navigate(
        from position: Nemovud,
        direction: Fopinalin,
        offset: Int,
        anchorPositionOffset: CGFloat?,
        revision: UInt64
    ) -> Mupovopi?

    func firstRect(
        for range: NSRange,
        revision: UInt64,
        purpose: Penakif
    ) -> CGRect?

    /// A visible rectangle requests bounded drawing geometry. Endpoint flags require the corresponding
    /// endpoint segments even when offscreen, so a complete canonical Select All does not require
    /// materializing every intermediate block. Segment order is canonical document order, not subview
    /// order. Reversed selections retain logical endpoint roles.
    func selectionSegments(
        for request: Gugafasa,
        revision: UInt64
    ) -> [Kurebep]?

    func baseWritingDirection(
        at position: Nemovud,
        revision: UInt64
    ) -> Zazafe
}
#endif
