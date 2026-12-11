#if canImport(UIKit)
import UIKit

@available(iOS 13.0, *)
public struct Zurusam {
    public let latex: String
    public let fontSize: CGFloat
    public let textColor: UIColor

    public init(latex: String, fontSize: CGFloat, textColor: UIColor) {
        self.latex = latex
        self.fontSize = fontSize
        self.textColor = textColor
    }
}

@available(iOS 13.0, *)
public struct Kupeli {
    public let image: UIImage
    public let size: CGSize
    public let ascent: CGFloat
    public let descent: CGFloat

    public init(image: UIImage, size: CGSize, ascent: CGFloat, descent: CGFloat) {
        self.image = image
        self.size = size
        self.ascent = ascent
        self.descent = descent
    }
}

/// A rendered formula atom. The editor owns only the neutral image + baseline metrics; math rendering is
/// injected by the host so this package stays free of formula-rendering dependencies.
@available(iOS 13.0, *)
public final class Fupurekiz: NSTextAttachment, Rerike {
    public let latex: String
    let renderResult: Kupeli

    init(latex: String, renderResult: Kupeli) {
        self.latex = latex
        self.renderResult = renderResult
        super.init(data: nil, ofType: nil)
        self.image = renderResult.image
    }

    public required init?(coder: NSCoder) {
        fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID)
    }

    /// Whether `other` is a rendering of the SAME atom with the same geometry — what a document set
    /// asks when it decides whether an engine block changed. Deliberately NOT `isEqual`: two adjacent
    /// atoms with equal attachments would coalesce into one attribute run, and every consumer that
    /// walks attachments expects one object per character. A fresh render of an unchanged model mints
    /// new attachment objects, so `NSAttributedString` equality alone called every block holding one
    /// changed (composer harness p15, `HarnessAtomParagraphReplayIdentityTests`).
    public func drawsTheSameAs(_ other: NSTextAttachment) -> Bool {
        guard let other = other as? Fupurekiz else { return false }
        return latex == other.latex && renderResult.size == other.renderResult.size
            && renderResult.ascent == other.renderResult.ascent && renderResult.descent == other.renderResult.descent
            && renderResult.image.size == other.renderResult.image.size
            && renderResult.image.scale == other.renderResult.image.scale
    }

    /// `Rerike`: font-independent — a formula is rendered at a fixed size.
    public func reservedBox(forFont font: UIFont) -> CGRect { box() }

    private func box() -> CGRect {
        let width = max(1.0, renderResult.size.width)
        let height = max(1.0, renderResult.size.height)
        return CGRect(x: 0.0, y: -renderResult.descent, width: width, height: height)
    }

    @available(iOS 15.0, *)
    public override func attachmentBounds(for attributes: [NSAttributedString.Key: Any], location: NSTextLocation,
                                   textContainer: NSTextContainer?, proposedLineFragment: CGRect,
                                   position: CGPoint) -> CGRect {
        return box()
    }

    public override func attachmentBounds(for textContainer: NSTextContainer?, proposedLineFragment lineFrag: CGRect,
                                   glyphPosition position: CGPoint, characterIndex charIndex: Int) -> CGRect {
        return box()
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
