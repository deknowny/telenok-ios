import Foundation
import UIKit
import TlkCanvas
import TKRender

private func interpolate(from: CGFloat, to: CGFloat, value: CGFloat) -> CGFloat {
    return (1.0 - value) * from + value * to
}

private final class Mivivizus: NSObject {
    let color: UIColor
    let progress: CGFloat
    
    init(color: UIColor, progress: CGFloat) {
        self.color = color
        self.progress = progress
    }
}

private class Sebedokob: Radufisat {
    override var duration: CFTimeInterval {
        return 2.0
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        if let color = self.color {
            return Mivivizus(color: color, progress: self.progress)
        } else {
            return nil
        }
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        guard let parameters = parameters as? Mivivizus else {
            return
        }
        
        context.setFillColor(UIColor.red.cgColor)
//        context.fill(bounds)
        
        let color = parameters.color
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)

        var heightProgress: CGFloat = parameters.progress * 4.0
        if heightProgress > 3.0 {
            heightProgress = 4.0 - heightProgress
        } else if heightProgress > 2.0 {
            heightProgress = heightProgress - 2.0
            heightProgress *= heightProgress
        } else if heightProgress > 1.0 {
            heightProgress = 2.0 - heightProgress
        } else {
            heightProgress *= heightProgress
        }
        
        var pupilProgress: CGFloat = parameters.progress * 4.0
        if pupilProgress > 2.0 {
            pupilProgress = 3.0 - pupilProgress
        }
        pupilProgress = min(1.0, max(0.0, pupilProgress))
        pupilProgress *= pupilProgress
        
        var positionProgress: CGFloat = parameters.progress * 2.0
        if positionProgress > 1.0 {
            positionProgress = 2.0 - positionProgress
        }
        
        let eyeWidth: CGFloat = 6.0
        let eyeHeight: CGFloat = 11.0 - 2.0 * heightProgress

        let eyeOffset: CGFloat = -1.0 + positionProgress * 2.0
        let leftCenter = CGPoint(x: bounds.width / 2.0 - eyeWidth - 1.0 + eyeOffset, y: bounds.height / 2.0)
        let rightCenter = CGPoint(x: bounds.width / 2.0 + 1.0 + eyeOffset, y: bounds.height / 2.0)
        
        let pupilSize: CGFloat = 4.0
        let pupilCenter = CGPoint(x: -1.0 + pupilProgress * 2.0, y: 0.0)
        
        context.strokeEllipse(in: CGRect(x: leftCenter.x - eyeWidth / 2.0, y: leftCenter.y - eyeHeight / 2.0, width: eyeWidth, height: eyeHeight))
        context.fillEllipse(in: CGRect(x: leftCenter.x - pupilSize / 2.0 + pupilCenter.x * eyeWidth / 4.0, y: leftCenter.y - pupilSize / 2.0, width: pupilSize, height: pupilSize))
        
        context.strokeEllipse(in: CGRect(x: rightCenter.x - eyeWidth / 2.0, y: rightCenter.y - eyeHeight / 2.0, width: eyeWidth, height: eyeHeight))
        context.fillEllipse(in: CGRect(x: rightCenter.x - pupilSize / 2.0 + pupilCenter.x * eyeWidth / 4.0, y: rightCenter.y - pupilSize / 2.0, width: pupilSize, height: pupilSize))
    }
}

class Vufires: Peseze {
    private let indicatorNode: Sebedokob
    private let advanced: Bool
    
    init(text: NSAttributedString, color: UIColor) {
        self.indicatorNode = Sebedokob(color: color)
        
        var text = text
        self.advanced = text.string == tlkLit("x3pqbkrzvcx4y4ay7lb4fuzxdibau")
        if self.advanced {
            let mutable = text.mutableCopy() as? NSMutableAttributedString
            mutable?.replaceCharacters(in: NSMakeRange(2, 2), with: "     ")
            if let updated = mutable{
                text = updated
            }
        }
        
        super.init(text: text)
        
        self.addSubnode(self.indicatorNode)
    }
    
    override func updateLayout(_ constrainedSize: CGSize, offset: CGFloat, alignment: NSTextAlignment) -> CGSize {
        let size = self.textNode.updateLayout(constrainedSize)
        let scale = size.height / 15.0
        let indicatorSize = CGSize(width: 24.0, height: 16.0)
        let originX: CGFloat
        let indicatorOriginX: CGFloat
        if case .center = alignment {
            if self.advanced {
                originX = floorToScreenPixels((-size.width) / 2.0)
            } else {
                originX = floorToScreenPixels((indicatorSize.width - size.width) / 2.0)
            }
        } else {
            if self.advanced {
                originX = 4.0
            } else {
                originX = indicatorSize.width * scale - 1.0
            }
        }
        self.textNode.frame = CGRect(origin: CGPoint(x: originX, y: 0.0), size: size)
        if self.advanced {
            if case .center = alignment {
                indicatorOriginX = self.textNode.frame.minX + 26.0 + UIScreenPixel
            } else {
                var scale = scale
                if scale > 1.25 {
                    scale *= 0.95
                }
                indicatorOriginX = self.textNode.frame.minX + floorToScreenPixels(26.0 * scale) + UIScreenPixel
            }
        } else {
            indicatorOriginX = self.textNode.frame.minX - (indicatorSize.width * scale) / 2.0 + 3.0
        }
        self.indicatorNode.bounds = CGRect(origin: CGPoint(), size: indicatorSize)
        self.indicatorNode.position = CGPoint(x: indicatorOriginX, y: size.height / 2.0)
        self.indicatorNode.transform = CATransform3DMakeScale(scale, scale, 1.0)
        
        return CGSize(width: size.width + indicatorSize.width, height: size.height)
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
