#if canImport(UIKit)
import UIKit

/// The own-rendered FLOATING caret used by the spacebar-trackpad (floating-cursor) gesture — and, in a
/// later phase, by the drag-and-drop drop caret (`UITextCursorDropPositionAnimator.cursorView`). A dumb,
/// non-interactive bar: it owns only its accent and an animated show/hide. Positioning (including
/// reparenting into a table's scrolling content view) is done by the canvas via `hostOverlay(_:at:)`,
/// exactly like the steady `Gelirazim`, so the floating caret rides table horizontal scroll too.
@available(iOS 13.0, *)
final class Kifezuti: UIView {
    /// The caret fill color. Pulled from the same themeable source as the steady `Gelirazim`.
    var accentColor: UIColor = .systemBlue {
        didSet { backgroundColor = accentColor }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = accentColor
        layer.cornerRadius = 1
        isHidden = true
        alpha = 0
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID) }

    /// Lift-off: unhide and fade to opaque.
    func show(animated: Bool) {
        isHidden = false
        if animated {
            UIView.animate(withDuration: 0.12) { self.alpha = 1 }
        } else {
            alpha = 1
        }
    }

    /// Settle: fade to clear, then hide.
    func hide(animated: Bool) {
        if animated {
            UIView.animate(withDuration: 0.12, animations: { self.alpha = 0 }, completion: { _ in
                if self.alpha < 0.01 { self.isHidden = true }
            })
        } else {
            alpha = 0
            isHidden = true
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
