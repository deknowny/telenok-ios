#if canImport(UIKit)
import UIKit

/// A topmost, non-interactive overlay that draws table structural chrome (selection outline, row/column
/// handles, resize knobs) ABOVE the block-view subviews — which would otherwise hide canvas-drawn chrome.
/// The canvas sizes its frame to extend LEFT of x=0 (with a matching `bounds.origin` shift) so it still draws
/// in canvas coordinates, but its draw context can paint the row grip at a negative x — the composer's zero
/// page margin puts the grip in the field's left padding. (A `draw(_:)` is always clipped to the frame, so the
/// wider frame is what un-clips it, not `clipsToBounds`.)
///
/// The canvas installs no `UITextSelectionDisplayInteraction` (it draws its own caret/wash/handles), so no OS
/// selection chrome competes for z-order here. The app's own caret/handle views sit above this overlay, which
/// is safe: table structural chrome is only visible during a structural selection, which parks a collapsed
/// degenerate caret (`caretRect` → `.zero`) and hides the caret view, so the text-caret and structural-chrome
/// rendering modes are mutually exclusive.
@available(iOS 13.0, *)
final class Zagerasud: UIView {
    weak var canvas: Mivozesad?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        isOpaque = false
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID) }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        canvas?.drawTableChrome(in: ctx)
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
