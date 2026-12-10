import UIKit
import CoreText
import TlkKit

/// One line of text drawn with Core Text the way the old text nodes draw it: the baseline at the font's ascent
/// (floored to the pixel grid) from the box's top, cut with "…" to the box's width.
@MainActor
public final class TlkTextLineView: UIView {
    private var line: CTLine?
    private var baseline: CGFloat = 0.0
    private var key: Key?

    private struct Key: Equatable {
        let text: String
        let style: TlkTextStyle
        let color: TlkColor
        let width: CGFloat
        let typography: TlkTypography
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.isOpaque = false
        self.backgroundColor = nil
        self.isUserInteractionEnabled = false
        self.contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Shows `box` (its frame is set by the caller) in `color`.
    public func update(_ box: TlkTextBox, color: TlkColor, measurer: TlkTextMeasurer) {
        let key = Key(text: box.text, style: box.style, color: color, width: box.frame.width, typography: measurer.typography)
        if key == self.key {
            return
        }
        self.key = key
        self.line = measurer.line(box.text, style: box.style, color: color.cgColor, width: box.frame.width)
        let pixel = tlkScreenPixel
        self.baseline = floor(measurer.ascent(box.style) / pixel) * pixel
        self.accessibilityLabel = box.text
        self.setNeedsDisplay()
    }

    public override func draw(_ rect: CGRect) {
        guard let line = self.line, let context = UIGraphicsGetCurrentContext() else {
            return
        }
        context.saveGState()
        context.textMatrix = CGAffineTransform(scaleX: 1.0, y: -1.0)
        context.textPosition = CGPoint(x: 0.0, y: self.baseline)
        CTLineDraw(line, context)
        context.restoreGState()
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
