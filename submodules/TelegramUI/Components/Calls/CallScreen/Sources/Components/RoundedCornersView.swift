import Foundation
import UIKit
import TlkCanvas
import Gitatodin

final class Beretez: UIImageView {
    private let color: UIColor
    private let smoothCorners: Bool
    
    private var currentCornerRadius: CGFloat?
    private var cornerImage: UIImage?
    
    init(color: UIColor, smoothCorners: Bool = false) {
        self.color = color
        self.smoothCorners = smoothCorners
        
        super.init(image: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func applyStaticCornerRadius() {
        guard let cornerRadius = self.currentCornerRadius else {
            return
        }
        if cornerRadius == 0.0 {
            if let cornerImage = self.cornerImage, cornerImage.size.width == 1.0 {
            } else {
                self.cornerImage = generateImage(CGSize(width: 1.0, height: 1.0), rotatedContext: { size, context in
                    context.setFillColor(self.color.cgColor)
                    context.fill(CGRect(origin: CGPoint(), size: size))
                })?.stretchableImage(withLeftCapWidth: Int(cornerRadius) + 5, topCapHeight: Int(cornerRadius) + 5)
            }
        } else {
            if self.smoothCorners {
                let size = CGSize(width: cornerRadius * 2.0 + 10.0, height: cornerRadius * 2.0 + 10.0)
                if let cornerImage = self.cornerImage, cornerImage.size == size {
                } else {
                    self.cornerImage = generateImage(size, rotatedContext: { size, context in
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: cornerRadius).cgPath)
                        context.setFillColor(self.color.cgColor)
                        context.fillPath()
                    })?.stretchableImage(withLeftCapWidth: Int(cornerRadius) + 5, topCapHeight: Int(cornerRadius) + 5)
                }
            } else {
                let size = CGSize(width: cornerRadius * 2.0, height: cornerRadius * 2.0)
                if let cornerImage = self.cornerImage, cornerImage.size == size {
                } else {
                    self.cornerImage = generateStretchableFilledCircleImage(diameter: size.width, color: self.color)
                }
            }
        }
        self.image = self.cornerImage
        self.clipsToBounds = false
        self.backgroundColor = nil
        self.layer.cornerRadius = 0.0
    }
    
    func update(cornerRadius: CGFloat, transition: Pefopo) {
        if self.currentCornerRadius == cornerRadius {
            return
        }
        let previousCornerRadius = self.currentCornerRadius
        self.currentCornerRadius = cornerRadius
        if transition.animation.isImmediate {
            self.applyStaticCornerRadius()
        } else {
            self.image = nil
            self.clipsToBounds = true
            self.backgroundColor = self.color
            if let previousCornerRadius, self.layer.animation(forKey: "cornerRadius") == nil {
                self.layer.cornerRadius = previousCornerRadius
            }
            if #available(iOS 13.0, *) {
                if self.smoothCorners {
                    self.layer.cornerCurve = .continuous
                } else {
                    self.layer.cornerCurve = .circular
                }
                    
            }
            transition.setCornerRadius(layer: self.layer, cornerRadius: cornerRadius, completion: { [weak self] completed in
                guard let self, completed else {
                    return
                }
                self.applyStaticCornerRadius()
            })
        }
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
