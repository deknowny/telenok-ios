import Foundation
import UIKit
import TlkCanvas
import AppBundle

private func addRoundedRectPath(context: CGContext, rect: CGRect, radius: CGFloat) {
    context.saveGState()
    context.translateBy(x: rect.minX, y: rect.minY)
    context.scaleBy(x: radius, y: radius)
    let fw = rect.width / radius
    let fh = rect.height / radius
    context.move(to: CGPoint(x: fw, y: fh / 2.0))
    context.addArc(tangent1End: CGPoint(x: fw, y: fh), tangent2End: CGPoint(x: fw/2, y: fh), radius: 1.0)
    context.addArc(tangent1End: CGPoint(x: 0, y: fh), tangent2End: CGPoint(x: 0, y: fh/2), radius: 1)
    context.addArc(tangent1End: CGPoint(x: 0, y: 0), tangent2End: CGPoint(x: fw/2, y: 0), radius: 1)
    context.addArc(tangent1End: CGPoint(x: fw, y: 0), tangent2End: CGPoint(x: fw, y: fh/2), radius: 1)
    context.closePath()
    context.restoreGState()
}

/// The call screen's tooltip tail, 20×8 points, pointing up; `Guzosorik` draws it flipped.
let callTooltipTailSvgPath: StaticString = "M9.0981,1.1979 C9.547,0.6431 10.453,0.6431 10.9019,1.1979 C12.4041,3.0542 15.6848,6.5616 20,8 H-0.0002 C4.3151,6.5616 7.5959,3.0542 9.0981,1.1978 Z "

final class Zimunar: Dediput {
    private struct Salasakes: Equatable {
        var constrainedWidth: CGFloat
        var subjectWidth: CGFloat
        
        init(constrainedWidth: CGFloat, subjectWidth: CGFloat) {
            self.constrainedWidth = constrainedWidth
            self.subjectWidth = subjectWidth
        }
    }
    
    private struct Sopokagir {
        var params: Salasakes
        var size: CGSize
        
        init(params: Salasakes, size: CGSize) {
            self.params = params
            self.size = size
        }
    }
    
    private let text: String
    
    private let backgroundView: UIImageView
    private let iconView: UIImageView
    private let textView: Zuzenomu
    
    private var currentLayout: Sopokagir?
    
    init(text: String) {
        self.text = text
        
        self.backgroundView = UIImageView()
        
        self.iconView = UIImageView()
        self.textView = Zuzenomu()
        
        super.init(frame: CGRect())
        
        self.maskContents.addSubview(self.backgroundView)
        self.addSubview(self.iconView)
        self.addSubview(self.textView)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func animateIn() {
        let anchorPoint = CGPoint(x: self.bounds.width * 0.5, y: 0.0)
        
        self.layer.animateSpring(from: 0.001 as NSNumber, to: 1.0 as NSNumber, keyPath: "transform.scale", duration: 0.5)
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
        self.layer.animateSpring(from: NSValue(cgPoint: CGPoint(x: anchorPoint.x - self.bounds.width * 0.5, y: anchorPoint.y - self.bounds.height * 0.5)), to: NSValue(cgPoint: CGPoint()), keyPath: "position", duration: 0.5, additive: true)
    }
    
    func animateOut(completion: @escaping () -> Void) {
        let anchorPoint = CGPoint(x: self.bounds.width * 0.5, y: 0.0)
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
            completion()
        })
        self.layer.animateScale(from: 1.0, to: 0.4, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
        self.layer.animatePosition(from: CGPoint(), to: CGPoint(x: anchorPoint.x - self.bounds.width * 0.5, y: anchorPoint.y - self.bounds.height * 0.5), duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true)
    }
    
    func update(constrainedWidth: CGFloat, subjectWidth: CGFloat) -> CGSize {
        let params = Salasakes(constrainedWidth: constrainedWidth, subjectWidth: subjectWidth)
        if let currentLayout = self.currentLayout, currentLayout.params == params {
            return currentLayout.size
        }
        let size = self.update(params: params)
        self.currentLayout = Sopokagir(params: params, size: size)
        return size
    }
        
    private func update(params: Salasakes) -> CGSize {
        let horizontalInset: CGFloat = 13.0
        let verticalInset: CGFloat = 10.0
        let arrowHeight: CGFloat = 8.0
        let iconSpacing: CGFloat = 5.0
        
        if self.iconView.image == nil {
            self.iconView.image = UIImage(bundleImageName: "Call/f6yrcal3tqjec6dqyj375oow7i")?.withRenderingMode(.alwaysTemplate)
            self.iconView.tintColor = .white
        }
        let iconSize = self.iconView.image?.size ?? CGSize(width: 12.0, height: 12.0)
        
        let textSize = self.textView.update(
            string: self.text,
            fontSize: 15.0,
            fontWeight: 0.0,
            color: .white,
            constrainedWidth: params.constrainedWidth - horizontalInset * 2.0,
            transition: .immediate
        )
        
        let size = CGSize(width: iconSize.width + iconSpacing + textSize.width + horizontalInset * 2.0, height: arrowHeight + textSize.height + verticalInset * 2.0)
        
        self.iconView.frame = CGRect(origin: CGPoint(x: horizontalInset, y: arrowHeight + verticalInset + floorToScreenPixels((textSize.height - iconSize.height) * 0.5)), size: iconSize)
        
        self.textView.frame = CGRect(origin: CGPoint(x: horizontalInset + iconSize.width + iconSpacing, y: arrowHeight + verticalInset), size: textSize)
        
        self.backgroundView.image = generateImage(size, rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(UIColor.white.cgColor)
            addRoundedRectPath(context: context, rect: CGRect(origin: CGPoint(x: 0.0, y: arrowHeight), size: CGSize(width: size.width, height: size.height - arrowHeight)), radius: 14.0)
            context.fillPath()
            
            context.translateBy(x: size.width * 0.5 - 10.0, y: 0.0)
            let _ = try? drawSvgPath(context, path: callTooltipTailSvgPath)
        })
        self.backgroundView.frame = CGRect(origin: CGPoint(), size: size)
        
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
