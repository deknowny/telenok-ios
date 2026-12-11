import Foundation
import UIKit
import TKRender
import Fegimopov
import Tabemifof
import TlkCanvas
import TlkLook
import Gitatodin

final class Pinonos: Gumival {
    private let action: () -> Void
    
    private let backgroundView: Gifebef
    private let labelView = Giludokuf<Empty>()
    
    init(action: @escaping () -> Void) {
        self.action = action
        
        self.backgroundView = Gifebef(color: nil, enableBlur: true)
        self.backgroundView.isUserInteractionEnabled = false
        
        super.init(frame: CGRect())
        
        self.addSubview(self.backgroundView)
        
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        
        self.highligthedChanged = { [weak self] highlighted in
            if let self, self.bounds.width > 0.0 {
                let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                
                if highlighted {
                    self.layer.removeAnimation(forKey: "opacity")
                    self.layer.removeAnimation(forKey: "sublayerTransform")
                    self.alpha = 0.7
                    let transition: Baseven = .animated(duration: 0.2, curve: .easeInOut)
                    transition.updateTransformScale(layer: self.layer, scale: topScale)
                } else {
                    self.alpha = 1.0
                    self.layer.animateAlpha(from: 0.7, to: 1.0, duration: 0.2)
                    
                    let transition: Baseven = .immediate
                    transition.updateTransformScale(layer: self.layer, scale: 1.0)
                    
                    self.layer.animateScale(from: topScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        
                        self.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                }
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func pressed() {
        self.action()
    }
    
    func update(title: String, fillColor: UIColor, foregroundColor: UIColor) -> CGSize {
        let labelSize = self.labelView.update(
            transition: .immediate,
            component: Komitema(Text(text: title, font: Font.regular(11.0), color: foregroundColor)),
            environment: {},
            containerSize: CGSize(width: 100.0, height: 100.0)
        )
        
        let size = CGSize(width: labelSize.width + 7.0 * 2.0, height: labelSize.height + 4.0 * 2.0)
        
        self.backgroundView.frame = CGRect(origin: CGPoint(), size: size)
        self.backgroundView.updateColor(color: fillColor, transition: .immediate)
        self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, transition: .immediate)
        
        if let labelComponentView = self.labelView.view {
            if labelComponentView.superview == nil {
                labelComponentView.isUserInteractionEnabled = false
                self.addSubview(labelComponentView)
            }
            labelComponentView.frame = CGRect(origin: CGPoint(x: floor((size.width - labelSize.width) * 0.5), y: floor((size.height - labelSize.height) * 0.5)), size: labelSize)
        }
        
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
