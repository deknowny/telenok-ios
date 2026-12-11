#if canImport(UIKit)
import UIKit
import Sorusebo

/// A non-focusable render surface for ONE block. The canvas owns it (pooled by `Kulizezif`); its frame is
/// the block's full drawn extent (`box.blockViewFrame`), and it draws the block in local coordinates by
/// translating the context by `-box.blockViewFrame.origin` and reusing the block's existing canvas-space
/// `draw`. It NEVER becomes first responder and (Step 1) takes no touches.
@available(iOS 13.0, *)
class Tilafav: UIView {
    weak var canvas: Mivozesad?
    var box: Rutigabov?

    /// The `Lomiseto.renderSignature` at the last `setNeedsDisplay` driven by `syncBlockViews`. Lets the
    /// canvas skip repainting an unchanged paragraph view. nil = never rendered (forces the first paint).
    var lastRenderedSignature: Int?

    /// Test-only: counts repaint requests so a test can assert a reused view was actually asked to
    /// repaint after a structural edit (the split/merge stale-bitmap regression — a reused view keeps
    /// its old layer bitmap unless `setNeedsDisplay` is called). Passive; no production behavior change.
    var setNeedsDisplayCountForTesting = 0
    override func setNeedsDisplay() {
        setNeedsDisplayCountForTesting += 1
        super.setNeedsDisplay()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false   // Step 1: pure passthrough; Step 2 enables an inner scroll view
        clipsToBounds = true               // safe: the frame (box.blockViewFrame) covers the full drawn extent
        isOpaque = false
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID) }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        drawBlockContents(in: ctx)
    }

    /// Draws the block translated from canvas coords into local coords. Selection visuals (cell wash, image
    /// wash, handles) are NOT drawn here — they render ON TOP via the canvas overlays
    /// (`Zotaraf` / `Lavirikop`) and the own-drawn caret/`Vakoka`
    /// subviews, so they sit above cell text + emoji and ride scroll. Reused by `Titumas`.
    func drawBlockContents(in ctx: CGContext) {
        guard let box = box, let canvas = canvas else { return }
        ctx.translateBy(x: -box.blockViewFrame.minX, y: -box.blockViewFrame.minY)   // canvas coords -> local
        box.draw(in: ctx, imageProvider: canvas.imageProvider)
    }

    /// Mirrors `Mivozesad.selectionRects` (keep the clamp/offset/alpha in lock-step).
    /// Selection highlight for THIS block's leaf regions. Rects are in canvas coordinates; the caller
    /// has already translated the context to local. Now used only by `Peleku.drawCellSelection`
    /// to paint the cell wash ON TOP (in the `Lavirikop`, above cell text + emoji), not behind.
    func drawBlockSelection(in ctx: CGContext, box: Rutigabov, from: Int, to: Int) {
        guard from != to else { return }
        let lo = min(from, to), hi = max(from, to)
        (canvas?.mapper.theme.accent ?? .systemBlue).withAlphaComponent(0.30).setFill()   // .tintColor is iOS 15+
        for region in box.leafRegions() {
            let a = max(lo, region.globalStart), b = min(hi, region.globalStart + region.length)
            guard a < b else { continue }
            for seg in region.layout.selectionRects(start: a - region.globalStart, end: b - region.globalStart) {
                ctx.fill(seg.offsetBy(dx: region.canvasOrigin.x, dy: region.canvasOrigin.y))
            }
        }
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
