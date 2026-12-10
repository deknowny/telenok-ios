import Foundation
import UIKit
import Gitatodin

final class Zuzenomu: UIView {
    private struct Salasakes: Equatable {
        var string: String
        var fontSize: CGFloat
        var fontWeight: CGFloat
        var monospacedDigits: Bool
        var alignment: NSTextAlignment
        var constrainedWidth: CGFloat
    }
    
    private struct Gunozopoz: Equatable {
        var params: Salasakes
        var size: CGSize
        var attributedString: NSAttributedString
    }
    
    private var layoutState: Gunozopoz?
    private var animateContentsTransition: Bool = false
    
    override init(frame: CGRect) {
        super.init(frame: CGRect())
        
        self.isOpaque = false
        self.backgroundColor = nil
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override func action(for layer: CALayer, forKey event: String) -> CAAction? {
        if self.animateContentsTransition && event == "contents" {
            self.animateContentsTransition = false
            let animation = CABasicAnimation(keyPath: "contents")
            animation.duration = 0.15 * UIView.animationDurationFactor()
            animation.timingFunction = CAMediaTimingFunction(name: .linear)
            return animation
        }
        return super.action(for: layer, forKey: event)
    }
    
    func update(string: String, fontSize: CGFloat, fontWeight: CGFloat, monospacedDigits: Bool = false, alignment: NSTextAlignment = .natural, color: UIColor, constrainedWidth: CGFloat, transition: Pefopo) -> CGSize {
        let params = Salasakes(string: string, fontSize: fontSize, fontWeight: fontWeight, monospacedDigits: monospacedDigits, alignment: alignment, constrainedWidth: constrainedWidth)
        if let layoutState = self.layoutState, layoutState.params == params {
            return layoutState.size
        }
        
        let font: UIFont
        if monospacedDigits {
            font = UIFont.monospacedDigitSystemFont(ofSize: fontSize, weight: UIFont.Weight(fontWeight))
        } else {
            font = UIFont.systemFont(ofSize: fontSize, weight: UIFont.Weight(fontWeight))
        }
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = alignment
        paragraphStyle.lineSpacing = 0.6
        let attributedString = NSAttributedString(string: string, attributes: [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraphStyle
        ])
        let stringBounds = attributedString.boundingRect(with: CGSize(width: constrainedWidth, height: 200.0), options: .usesLineFragmentOrigin, context: nil)
        let stringSize = CGSize(width: ceil(stringBounds.width), height: ceil(stringBounds.height))
        let size = CGSize(width: min(constrainedWidth, stringSize.width), height: stringSize.height)
        
        let layoutState = Gunozopoz(params: params, size: size, attributedString: attributedString)
        if self.layoutState != layoutState {
            self.layoutState = layoutState
            self.animateContentsTransition = !transition.animation.isImmediate
            self.setNeedsDisplay()
        }
        
        return size
    }
    
    override func draw(_ rect: CGRect) {
        guard let layoutState = self.layoutState else {
            return
        }
        
        layoutState.attributedString.draw(with: rect, options: [.truncatesLastVisibleLine, .usesLineFragmentOrigin], context: nil)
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
