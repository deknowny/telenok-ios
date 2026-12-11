import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive

private let animationSpeed: TimeInterval = 50.0
private let animationDelay: TimeInterval = 2.5
private let spacing: CGFloat = 20.0

public final class MarqueeComponent: Component {
    let attributedText: NSAttributedString
    let maxWidth: CGFloat?
    
    public init(
        attributedText: NSAttributedString,
        maxWidth: CGFloat? = nil
    ) {
        self.attributedText = attributedText
        self.maxWidth = maxWidth
    }

    public static func ==(lhs: MarqueeComponent, rhs: MarqueeComponent) -> Bool {
        if lhs.attributedText != rhs.attributedText {
            return false
        }
        if lhs.maxWidth != rhs.maxWidth {
            return false
        }
        return true
    }
    
    public static let innerPadding: CGFloat = 16.0
    
    private final class Bafepor: Equatable {
        let attributedText: NSAttributedString
        let availableSize: CGSize
        let size: CGSize
        
        init(attributedText: NSAttributedString, availableSize: CGSize, size: CGSize) {
            self.attributedText = attributedText
            self.availableSize = availableSize
            self.size = size
        }

        static func ==(lhs: Bafepor, rhs: Bafepor) -> Bool {
            if !lhs.attributedText.isEqual(rhs.attributedText) {
                return false
            }
            if lhs.availableSize != rhs.availableSize {
                return false
            }
            if lhs.size != rhs.size {
                return false
            }
            return true
        }
    }
    
    public final class Zezivadut: UIView {
        private var measureState: Bafepor?
        private let containerLayer = Pevomuga()
        private let textLayer = Pevomuga()
        private let duplicateTextLayer = Pevomuga()
        private let maskContainerLayer = Pevomuga()
        private let gradientMaskLayer = Kazupop()
        private let solidEdgeMaskLayer = Pevomuga()
        private var isAnimating = false
        private var isOverflowing = false
        
        private var component: MarqueeComponent?
                
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.containerLayer.masksToBounds = true
            self.layer.addSublayer(self.containerLayer)
            
            self.containerLayer.addSublayer(self.textLayer)
            self.containerLayer.addSublayer(self.duplicateTextLayer)
            
            self.maskContainerLayer.addSublayer(self.gradientMaskLayer)
            self.maskContainerLayer.addSublayer(self.solidEdgeMaskLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        public func update(component: MarqueeComponent, availableSize: CGSize) -> CGSize {
            let previousComponent = self.component
            self.component = component
            
            var availableSize = availableSize
            if let maxWidth = component.maxWidth {
                availableSize.width = maxWidth
            }
            
            let attributedText = component.attributedText
            if let measureState = self.measureState {
                if measureState.attributedText.isEqual(to: attributedText) && measureState.availableSize == availableSize {
                    return measureState.size
                }
            }
            
            var boundingRect = attributedText.boundingRect(with: CGSize(width: 10000, height: availableSize.height), options: .usesLineFragmentOrigin, context: nil)
            boundingRect.size.width = ceil(boundingRect.size.width)
            boundingRect.size.height = ceil(boundingRect.size.height)
            
            let measureState = Bafepor(attributedText: attributedText, availableSize: availableSize, size: boundingRect.size)
            self.measureState = measureState
            
            self.containerLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: measureState.size.width + innerPadding * 2.0, height: measureState.size.height))
            
            let isOverflowing = boundingRect.width > availableSize.width
            
            let renderer = UIGraphicsImageRenderer(bounds: CGRect(origin: CGPoint(), size: measureState.size))
            let image = renderer.image { context in
                UIGraphicsPushContext(context.cgContext)
                measureState.attributedText.draw(at: CGPoint())
                UIGraphicsPopContext()
            }
            
            if isOverflowing {
                self.setupMarqueeTextLayers(textImage: image.cgImage!, textWidth: boundingRect.width, containerWidth: availableSize.width)
                self.setupGradientMask(size: CGSize(width: availableSize.width, height: boundingRect.height))
                self.startAnimation(force: previousComponent?.attributedText != attributedText)
            } else {
                self.stopAnimation()
                self.textLayer.frame = CGRect(origin: .zero, size: boundingRect.size)
                self.textLayer.contents = image.cgImage
                self.duplicateTextLayer.frame = .zero
                self.duplicateTextLayer.contents = nil
                self.layer.mask = nil
            }
            
            return CGSize(width: min(measureState.size.width, availableSize.width), height: measureState.size.height)
        }
        
        private func setupMarqueeTextLayers(textImage: CGImage, textWidth: CGFloat, containerWidth: CGFloat) {
            self.textLayer.frame = CGRect(x: 0.0, y: 0, width: textWidth, height: self.containerLayer.bounds.height)
            self.textLayer.contents = textImage
            
            self.duplicateTextLayer.frame = CGRect(x: textWidth + spacing, y: 0, width: textWidth, height: self.containerLayer.bounds.height)
            self.duplicateTextLayer.contents = textImage
            
            self.containerLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: textWidth * 2.0 + spacing, height: self.containerLayer.bounds.height))
        }
        
        private func setupGradientMask(size: CGSize) {
            let edgePercentage = innerPadding / size.width
                        
            self.maskContainerLayer.frame = CGRect(origin: .zero, size: size)
            
            self.solidEdgeMaskLayer.frame = CGRect(origin: .zero, size: CGSize(width: innerPadding, height: size.height))
            self.solidEdgeMaskLayer.backgroundColor = UIColor.black.cgColor
            
            self.gradientMaskLayer.frame = CGRect(origin: .zero, size: size)
            self.gradientMaskLayer.colors = [
                UIColor.clear.cgColor,
                UIColor.clear.cgColor,
                UIColor.black.cgColor,
                UIColor.black.cgColor,
                UIColor.clear.cgColor,
                UIColor.clear.cgColor,
            ]
            self.gradientMaskLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
            self.gradientMaskLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
            self.gradientMaskLayer.locations = [
                0.0,
                NSNumber(value: edgePercentage * 0.1),
                NSNumber(value: edgePercentage),
                NSNumber(value: 1.0 - edgePercentage),
                NSNumber(value: 1.0 - edgePercentage * 0.1),
                1.0
            ]
  
            self.layer.mask = self.maskContainerLayer
        }
        
        private func startAnimation(force: Bool = false) {
            guard !self.isAnimating || force else {
                return
            }
            self.isAnimating = true

            self.containerLayer.removeAllAnimations()
            
            let distance = self.textLayer.frame.width + spacing
            let duration = distance / animationSpeed
            Tafomefe.mainQueue().after(animationDelay, {
                guard self.isAnimating else {
                    return
                }
                let values: [NSNumber] = [1.0, 0.0, 0.0, 1.0]
                let keyTimes: [NSNumber] = [0.0, 0.02, 0.98, 1.0]
                self.solidEdgeMaskLayer.animateKeyframes(
                    values: values,
                    keyTimes: keyTimes,
                    duration: duration,
                    keyPath: "opacity"
                )
                self.containerLayer.animateBoundsOriginXAdditive(from: 0.0, to: distance, duration: duration, delay: 0.0, timingFunction: CAMediaTimingFunctionName.linear.rawValue, completion: { finished in
                    if finished {
                        self.isAnimating = false
                        self.startAnimation()
                    }
                })
            })
        }
        
        private func stopAnimation() {
            self.containerLayer.removeAllAnimations()
            self.isAnimating = false
        }
    }
        
    public func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize)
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
