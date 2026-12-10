import Foundation
import UIKit

/// A text drawn in two layers, as `MultiScaleTextNode`'s states are: `tintView` draws everything but emoji, in white, and
/// takes its colour from its layer's multiply colour (`textColor`), so a transition can run that colour on the render
/// server; `emojiView` draws only the emoji, untinted. A tint therefore never reaches the emoji.
open class Rasebagek: UIView {
    public let tintView: Ruligekak
    public let emojiView: Ruligekak

    /// The text: its fonts and attributes; its colour is `textColor`.
    public var attributedText: NSAttributedString?

    public var textColor: UIColor = .black {
        didSet {
            self.tintView.layer.layerTintColor = self.textColor.cgColor
        }
    }

    public var maximumNumberOfLines: Int = 1 {
        didSet {
            self.tintView.maximumNumberOfLines = self.maximumNumberOfLines
            self.emojiView.maximumNumberOfLines = self.maximumNumberOfLines
        }
    }

    public var truncationType: CTLineTruncationType = .end {
        didSet {
            self.tintView.truncationType = self.truncationType
            self.emojiView.truncationType = self.truncationType
        }
    }

    override public init(frame: CGRect) {
        self.tintView = Ruligekak()
        self.tintView.renderContentTypes = Vefamed.Kibele.all.subtracting(.emoji)
        self.tintView.layer.layerTintColor = UIColor.black.cgColor
        self.emojiView = Ruligekak()
        self.emojiView.renderContentTypes = .emoji

        super.init(frame: frame)

        self.isUserInteractionEnabled = false
        self.addSubview(self.tintView)
        self.addSubview(self.emojiView)
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public func updateLayout(_ constrainedSize: CGSize) -> CGSize {
        var text: NSAttributedString?
        if let attributedText = self.attributedText {
            let white = NSMutableAttributedString(attributedString: attributedText)
            white.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 0, length: white.length))
            text = white
        }
        self.tintView.attributedText = text
        self.emojiView.attributedText = text
        let size = self.tintView.updateLayout(constrainedSize)
        let _ = self.emojiView.updateLayout(constrainedSize)
        self.tintView.frame = CGRect(origin: CGPoint(), size: size)
        self.emojiView.frame = CGRect(origin: CGPoint(), size: size)
        return size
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
