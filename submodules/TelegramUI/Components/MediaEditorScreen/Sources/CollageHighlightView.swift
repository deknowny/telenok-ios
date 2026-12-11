import Foundation
import UIKit
import TlkCanvas

final class Gedamakur: UIView {
    private let borderLayer = Pevomuga()
    private let gradientView = UIImageView()
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
                
        self.borderLayer.cornerRadius = 12.0
        self.borderLayer.borderWidth = 4.0
        self.borderLayer.borderColor = UIColor.white.cgColor
        
        self.layer.mask = self.borderLayer
        
        self.addSubview(self.gradientView)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
        
    func update(size: CGSize, corners: CACornerMask, completion: @escaping () -> Void) {
        self.borderLayer.maskedCorners = corners
        self.borderLayer.frame = CGRect(origin: .zero, size: size)
        
        let color = UIColor.white.withAlphaComponent(0.7)
        
        let gradientWidth = size.width * 3.0
        self.gradientView.image = generateGradientImage(
            size: CGSize(width: gradientWidth, height: 24.0),
            colors: [UIColor.white.withAlphaComponent(0.0), color, color, color, UIColor.white.withAlphaComponent(0.0)],
            locations: [0.0, 0.2, 0.5, 0.8, 1.0],
            direction: .horizontal
        )
        
        self.gradientView.frame = CGRect(origin: CGPoint(x: -gradientWidth, y: 0.0), size: CGSize(width: gradientWidth, height: size.height))
        self.gradientView.layer.animatePosition(from: .zero, to: CGPoint(x: gradientWidth * 2.0, y: 0.0), duration: 1.4, additive: true, completion: { _ in
            completion()
        })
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
