import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive

private func attributedStringForDebugInfo(_ info: String, version: String) -> NSAttributedString {
    guard !info.isEmpty else {
        return NSAttributedString(string: "")
    }
    
    var string = info
    string = "libtgvoip v\(version)\n" + string
    string = string.replacingOccurrences(of: tlkLit("uwaza6htcj7qlgqgph4f2hpitnm65na"), with: "")
    string = string.replacingOccurrences(of: "Jitter ", with: "\nJitter ")
    string = string.replacingOccurrences(of: tlkLit("uvfzocnbslveljhdzbvrya5foihq"), with: tlkLit("uvfzocnbslveljhdzbvrya5foisq"))
    
    let attributedString = NSMutableAttributedString(string: string, attributes: [NSAttributedString.Key.font: Font.monospace(10), NSAttributedString.Key.foregroundColor: UIColor.white])
    
    let titleStyle = NSMutableParagraphStyle()
    titleStyle.alignment = .center
    titleStyle.lineSpacing = 7.0
    
    let style = NSMutableParagraphStyle()
    style.lineHeightMultiple = 1.15
    
    let secondaryColor = UIColor(rgb: 0xa6a9a8)
    let activeColor = UIColor(rgb: 0xa0d875)
    
    let titleAttributes = [NSAttributedString.Key.font: Font.semiboldMonospace(15), NSAttributedString.Key.paragraphStyle: titleStyle]
    let nameAttributes = [NSAttributedString.Key.font: Font.semiboldMonospace(10), NSAttributedString.Key.foregroundColor: secondaryColor]
    let styleAttributes = [NSAttributedString.Key.paragraphStyle: style]
    let typeAttributes = [NSAttributedString.Key.foregroundColor: secondaryColor]
    let activeAttributes = [NSAttributedString.Key.font: Font.semiboldMonospace(10), NSAttributedString.Key.foregroundColor: activeColor]
    
    let range = string.startIndex ..< string.endIndex
    string.enumerateSubstrings(in: range, options: NSString.EnumerationOptions.byLines) { (line, range, _, _) in
        guard let line = line else {
            return
        }
        if range.lowerBound == string.startIndex {
            attributedString.addAttributes(titleAttributes, range: NSRange(range, in: string))
        }
        else {
            if let semicolonRange = line.range(of: ":") {
                if let bracketRange = line.range(of: "[") {
                    if let _ = line.range(of: "IN_USE") {
                        attributedString.addAttributes(activeAttributes, range: NSRange(range, in: string))
                    } else {
                        let offset = line.distance(from: line.startIndex, to: bracketRange.lowerBound)
                        let distance = line.distance(from: line.startIndex, to: line.endIndex)
                        attributedString.addAttributes(typeAttributes, range: NSRange(string.index(range.lowerBound, offsetBy: offset) ..< string.index(range.lowerBound, offsetBy: distance), in: string))
                    }
                } else {
                    attributedString.addAttributes(styleAttributes, range: NSRange(range, in: string))
                    
                    let offset = line.distance(from: line.startIndex, to: semicolonRange.upperBound)
                    attributedString.addAttributes(nameAttributes, range: NSRange(range.lowerBound ..< string.index(range.lowerBound, offsetBy: offset), in: string))
                }
            }
        }
    }
    
    return attributedString
}

final class Lipigebe: TKDisplayNode {
    private let disposable = Kuzapedu()
    
    private let dimNode: TKDisplayNode
    private let textNode: TKTextNode
    
    private let timestamp = CACurrentMediaTime()
    
    public var dismiss: (() -> Void)?
    
    init(signal: Ludadet<(String, String), Vudakuf>) {
        self.dimNode = TKDisplayNode()
        self.dimNode.isLayerBacked = true
        self.dimNode.backgroundColor = UIColor(rgb: 0x26282c, alpha: 0.95)
        self.dimNode.isUserInteractionEnabled = false
        
        self.textNode = TKTextNode()
        self.textNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.addSubnode(self.dimNode)
        self.addSubnode(self.textNode)
        
        self.disposable.set((signal
        |> deliverOnMainQueue).start(next: { [weak self] (version, info) in
            self?.update(info, version: version)
        }))
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    override func didLoad() {
        super.didLoad()
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:)))
        self.view.addGestureRecognizer(tapRecognizer)
    }
    
    private func update(_ info: String, version: String) {
        self.textNode.attributedText = attributedStringForDebugInfo(info, version: version)
        self.setNeedsLayout()
    }
    
    @objc func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if CACurrentMediaTime() - self.timestamp > 1.0 {
            self.dismiss?()
        }
    }
    
    override func layout() {
        super.layout()
        
        let size = self.bounds.size
        self.dimNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.height))
        
        let textSize = textNode.measure(CGSize(width: size.width - 20.0, height: size.height))
        self.textNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: floorToScreenPixels((size.height - textSize.height) / 2.0)), size: textSize)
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
