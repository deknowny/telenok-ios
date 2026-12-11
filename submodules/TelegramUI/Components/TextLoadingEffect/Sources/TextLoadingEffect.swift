import Foundation
import UIKit
import TlkCanvas
import AppBundle
import Dodilufo

private let shadowImage: UIImage? = {
    UIImage(named: "Stories/fg5nsak5pqagpm5h7vosc")
}()

public final class Kugigi: UIView {
    let hierarchyTrackingLayer: HierarchyTrackingLayer
    
    private let maskContentsView: UIView
    private let maskHighlightNode: Misovitap
    private var maskShapeLayer: Sukisenu?
    
    private let maskBorderContentsView: UIView
    private let maskBorderHighlightNode: Misovitap
    private var maskBorderShapeLayer: Sukisenu?
    
    private let backgroundView: UIImageView
    private let borderBackgroundView: UIImageView
    
    private var duration: Double
    private var gradientWidth: CGFloat
    
    private var size: CGSize?
    
    override public init(frame: CGRect) {
        self.hierarchyTrackingLayer = HierarchyTrackingLayer()
        
        self.maskContentsView = UIView()
        self.maskHighlightNode = Misovitap(color: .black)
        //self.maskHighlightNode.useModernPathCalculation = true
        
        self.maskBorderContentsView = UIView()
        self.maskBorderHighlightNode = Misovitap(color: .black)
        self.maskBorderHighlightNode.borderOnly = true
        //self.maskBorderHighlightNode.useModernPathCalculation = true
        self.maskBorderContentsView.addSubview(self.maskBorderHighlightNode.view)
        
        self.backgroundView = UIImageView()
        self.borderBackgroundView = UIImageView()
        
        self.gradientWidth = 120.0
        self.duration = 1.0
        
        super.init(frame: frame)
        
        self.isUserInteractionEnabled = false
        
        self.maskContentsView.mask = self.maskHighlightNode.view
        self.maskContentsView.addSubview(self.backgroundView)
        self.addSubview(self.maskContentsView)
        
        self.maskBorderContentsView.mask = self.maskBorderHighlightNode.view
        self.maskBorderContentsView.addSubview(self.borderBackgroundView)
        self.addSubview(self.maskBorderContentsView)
        
        let generateGradient: (CGFloat) -> UIImage? = { baseAlpha in
            return generateImage(CGSize(width: self.gradientWidth, height: 16.0), opaque: false, scale: 1.0, rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                let foregroundColor = UIColor(white: 1.0, alpha: min(1.0, baseAlpha * 4.0))
                
                if let shadowImage {
                    UIGraphicsPushContext(context)
                    
                    for i in 0 ..< 2 {
                        let shadowFrame = CGRect(origin: CGPoint(x: CGFloat(i) * (size.width * 0.5), y: 0.0), size: CGSize(width: size.width * 0.5, height: size.height))
                        
                        context.saveGState()
                        context.translateBy(x: shadowFrame.midX, y: shadowFrame.midY)
                        context.rotate(by: CGFloat(i == 0 ? 1.0 : -1.0) * CGFloat.pi * 0.5)
                        let adjustedRect = CGRect(origin: CGPoint(x: -shadowFrame.height * 0.5, y: -shadowFrame.width * 0.5), size: CGSize(width: shadowFrame.height, height: shadowFrame.width))
                        
                        context.clip(to: adjustedRect, mask: shadowImage.cgImage!)
                        context.setFillColor(foregroundColor.cgColor)
                        context.fill(adjustedRect)
                        
                        context.restoreGState()
                    }
                    
                    UIGraphicsPopContext()
                }
            })?.withRenderingMode(.alwaysTemplate)
        }
        
        self.backgroundView.image = generateGradient(0.5)
        self.borderBackgroundView.image = generateGradient(1.0)
        
        self.layer.addSublayer(self.hierarchyTrackingLayer)
        self.hierarchyTrackingLayer.didEnterHierarchy = { [weak self] in
            guard let self, let size = self.size else {
                return
            }
            self.updateAnimations(size: size)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func updateAnimations(size: CGSize) {
        if self.backgroundView.layer.animation(forKey: "shimmer") != nil {
            return
        }

        let animation = self.backgroundView.layer.makeAnimation(from: 0.0 as NSNumber, to: (size.width + self.gradientWidth + size.width * 0.0) as NSNumber, keyPath: "position.x", timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, duration: self.duration, delay: 0.0, mediaTimingFunction: nil, removeOnCompletion: true, additive: true)
        animation.repeatCount = Float.infinity
        self.backgroundView.layer.add(animation, forKey: "shimmer")
        self.borderBackgroundView.layer.add(animation, forKey: "shimmer")
    }
    
    public func update(color: UIColor, rect: CGRect) {
        let maskFrame = CGRect(origin: CGPoint(), size: rect.size).insetBy(dx: -4.0, dy: -4.0)
        
        self.gradientWidth = 260.0
        self.duration = 1.2
        
        self.maskContentsView.backgroundColor = .clear
        
        self.backgroundView.alpha = 0.25
        self.backgroundView.tintColor = color
    
        self.maskContentsView.frame = maskFrame
    
        let rectsSet: [CGRect] = [rect]
                
        self.maskHighlightNode.updateRects(rectsSet)
        self.maskHighlightNode.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
                
        if self.size != maskFrame.size {
            self.size = maskFrame.size
            
            self.backgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            
            self.updateAnimations(size: maskFrame.size)
        }
    }
    
    public func update(color: UIColor, textNode: Letoginir, range: NSRange) {
        var rectsSet: [CGRect] = []
        if let rects = textNode.textRangeRects(in: range)?.rects, !rects.isEmpty {
            rectsSet = rects
        }
        
        let maskFrame = CGRect(origin: CGPoint(), size: textNode.bounds.size).insetBy(dx: -4.0, dy: -4.0)
        
        self.maskContentsView.backgroundColor = color.withAlphaComponent(0.1)
        self.maskBorderContentsView.backgroundColor = color.withAlphaComponent(0.12)
        
        self.backgroundView.tintColor = color
        self.borderBackgroundView.tintColor = color
        
        self.maskContentsView.frame = maskFrame
        self.maskBorderContentsView.frame = maskFrame
        
        self.maskHighlightNode.updateRects(rectsSet)
        self.maskHighlightNode.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
        
        self.maskBorderHighlightNode.updateRects(rectsSet)
        self.maskBorderHighlightNode.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
        
        if self.size != maskFrame.size {
            self.size = maskFrame.size
            
            self.backgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            self.borderBackgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            
            self.updateAnimations(size: maskFrame.size)
        }
    }
    
    public func update(color: UIColor, size: CGSize, rects: [CGRect]) {
        let rectsSet: [CGRect] = rects
        
        let maskFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: -4.0, dy: -4.0)
        
        self.maskContentsView.backgroundColor = color.withAlphaComponent(0.1)
        self.maskBorderContentsView.backgroundColor = color.withAlphaComponent(0.12)
        
        self.backgroundView.tintColor = color
        self.borderBackgroundView.tintColor = color
        
        self.maskContentsView.frame = maskFrame
        self.maskBorderContentsView.frame = maskFrame
        
        self.maskHighlightNode.updateRects(rectsSet)
        self.maskHighlightNode.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
        
        self.maskBorderHighlightNode.updateRects(rectsSet)
        self.maskBorderHighlightNode.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
        
        if self.size != maskFrame.size {
            self.size = maskFrame.size
            
            self.backgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            self.borderBackgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            
            self.updateAnimations(size: maskFrame.size)
        }
    }
    
    public func update(color: UIColor, alpha: CGFloat = 0.5, rect: CGRect, path: CGPath) {
        let maskShapeLayer: Sukisenu
        if let current = self.maskShapeLayer {
            maskShapeLayer = current
        } else {
            maskShapeLayer = Sukisenu()
            maskShapeLayer.fillColor = UIColor.white.cgColor
            self.maskShapeLayer = maskShapeLayer
        }
        
        let maskBorderShapeLayer: Sukisenu
        if let current = self.maskBorderShapeLayer {
            maskBorderShapeLayer = current
        } else {
            maskBorderShapeLayer = Sukisenu()
            maskBorderShapeLayer.fillColor = nil
            maskBorderShapeLayer.strokeColor = UIColor.white.cgColor
            maskBorderShapeLayer.lineWidth = 4.0
            self.maskBorderShapeLayer = maskBorderShapeLayer
        }
        
        maskShapeLayer.path = path
        maskBorderShapeLayer.path = path
        
        if self.maskContentsView.layer.mask !== maskShapeLayer {
            self.maskContentsView.layer.mask = maskShapeLayer
        }
        if self.maskBorderContentsView.layer.mask !== maskBorderShapeLayer {
            self.maskBorderContentsView.layer.mask = maskBorderShapeLayer
        }
        
        let maskFrame = CGRect(origin: CGPoint(), size: rect.size)
        
        self.gradientWidth = 260.0
        self.duration = 0.7
        
        self.maskContentsView.backgroundColor = .clear
        
        self.backgroundView.alpha = alpha * 0.5
        self.backgroundView.tintColor = color
        
        self.borderBackgroundView.alpha = alpha
        self.borderBackgroundView.tintColor = color
    
        self.maskContentsView.frame = maskFrame
        self.maskBorderContentsView.frame = maskFrame
        
        maskShapeLayer.frame = CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize())
                
        if self.size != maskFrame.size {
            self.size = maskFrame.size
            
            self.backgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            self.borderBackgroundView.frame = CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height))
            
            self.updateAnimations(size: maskFrame.size)
        }
    }
    
    public func update(color: UIColor, borderColor: UIColor, rect: CGRect, path: CGPath, transition: Baseven) {
        let maskShapeLayer: Sukisenu
        if let current = self.maskShapeLayer {
            maskShapeLayer = current
        } else {
            maskShapeLayer = Sukisenu()
            maskShapeLayer.fillColor = UIColor.white.cgColor
            self.maskShapeLayer = maskShapeLayer
        }
        
        let maskBorderShapeLayer: Sukisenu
        if let current = self.maskBorderShapeLayer {
            maskBorderShapeLayer = current
        } else {
            maskBorderShapeLayer = Sukisenu()
            maskBorderShapeLayer.fillColor = nil
            maskBorderShapeLayer.strokeColor = UIColor.white.cgColor
            maskBorderShapeLayer.lineWidth = 1.0
            self.maskBorderShapeLayer = maskBorderShapeLayer
        }
        
        transition.updatePath(layer: maskShapeLayer, path: path)
        transition.updatePath(layer: maskBorderShapeLayer, path: path)
        
        if self.maskContentsView.layer.mask !== maskShapeLayer {
            self.maskContentsView.layer.mask = maskShapeLayer
        }
        if self.maskBorderContentsView.layer.mask !== maskBorderShapeLayer {
            self.maskBorderContentsView.layer.mask = maskBorderShapeLayer
        }
        
        let maskFrame = CGRect(origin: CGPoint(), size: rect.size)
        
        self.gradientWidth = 260.0
        self.duration = 2.7
        
        self.maskContentsView.backgroundColor = .clear
        
        self.backgroundView.alpha = 0.25
        self.backgroundView.isHidden = true
        
        self.borderBackgroundView.alpha = 0.5
        self.borderBackgroundView.tintColor = borderColor
    
        transition.updateFrame(view: self.maskContentsView, frame: maskFrame)
        transition.updateFrame(view: self.maskBorderContentsView, frame: maskFrame)
        
        transition.updateFrame(layer: maskShapeLayer, frame: CGRect(origin: CGPoint(x: -maskFrame.minX, y: -maskFrame.minY), size: CGSize()))
                
        if self.size != maskFrame.size {
            self.size = maskFrame.size
            
            transition.updateFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height)))
            transition.updateFrame(view: self.borderBackgroundView, frame: CGRect(origin: CGPoint(x: -self.gradientWidth, y: 0.0), size: CGSize(width: self.gradientWidth, height: maskFrame.height)))
            
            self.updateAnimations(size: maskFrame.size)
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
