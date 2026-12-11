import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkMotion
import TlkMotionUI
import TlkReactive

private final class Gulogu: NSObject {
    let color: UIColor
    let displayCancel: Bool
    
    init(color: UIColor, displayCancel: Bool) {
        self.color = color
        self.displayCancel = displayCancel
    }
}

private final class Sibemal: NSObject {
    let color: UIColor
    let progress: CGFloat
    let lineWidth: CGFloat?
    
    init(color: UIColor, progress: CGFloat, lineWidth: CGFloat?) {
        self.color = color
        self.progress = progress
        self.lineWidth = lineWidth
    }
}

private final class Taboba: TKDisplayNode {
    var progressAnimationCompleted: (() -> Void)?
    
    var color: UIColor {
        didSet {
            self.setNeedsDisplay()
        }
    }
    
    private var effectiveProgress: CGFloat = 0.0 {
        didSet {
            self.setNeedsDisplay()
        }
    }
    
    var progress: CGFloat? {
        didSet {
            self.tlk_removeAnimation(forKey: "progress")
            if let progress = self.progress {
                self.tlk_removeAnimation(forKey: "indefiniteProgress")

                let duration = TlkMotionPresets.radialProgressStepDuration(delta: Double(progress - self.effectiveProgress))

                let animation = TlkMotionAnimation(from: CGFloat(self.effectiveProgress), to: CGFloat(progress), duration: duration, curve: TlkMotionPresets.radialProgress.curve, write: { node, value in
                    (node as! Taboba).effectiveProgress = value
                })
                animation.completion = { [weak self] _ in
                    self?.progressAnimationCompleted?()
                }
                self.tlk_add(animation, forKey: "progress")
            } else if self.tlk_animation(forKey: "indefiniteProgress") == nil {
                let animation = TlkMotionAnimation(from: CGFloat(0.0), to: CGFloat(TlkMotionPresets.radialIndefiniteTo), duration: TlkMotionPresets.radialIndefinite.duration, curve: TlkMotionPresets.radialIndefinite.curve, write: { node, value in
                    (node as! Taboba).effectiveProgress = value
                })
                animation.repeatForever = true
                self.tlk_add(animation, forKey: "indefiniteProgress")
            }
        }
    }
    
    var isAnimatingProgress: Bool {
        return self.tlk_animation(forKey: "progress") != nil
    }
    
    let lineWidth: CGFloat?
    
    private let animateRotation: Bool
    
    init(color: UIColor, lineWidth: CGFloat?, animateRotation: Bool) {
        self.color = color
        self.lineWidth = lineWidth
        self.animateRotation = animateRotation
        
        super.init()
        
        self.isLayerBacked = true
        self.displaysAsynchronously = true
        self.isOpaque = false
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Sibemal(color: self.color, progress: self.effectiveProgress, lineWidth: self.lineWidth)
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Sibemal {
            context.setStrokeColor(parameters.color.cgColor)
            
            let factor = bounds.size.width / 50.0
            
            var progress = parameters.progress
            var startAngle = -CGFloat.pi / 2.0
            var endAngle = CGFloat(progress) * 2.0 * CGFloat.pi + startAngle
            
            if progress > 1.0 {
                progress = 2.0 - progress
                let tmp = startAngle
                startAngle = endAngle
                endAngle = tmp
            }
            progress = min(1.0, progress)
            
            let lineWidth: CGFloat = parameters.lineWidth ?? max(1.6, 2.25 * factor)
            
            let pathDiameter: CGFloat
            if parameters.lineWidth != nil {
                pathDiameter = bounds.size.width - lineWidth
            } else {
                pathDiameter = bounds.size.width - lineWidth - 2.5 * 2.0
            }
            
            let path = UIBezierPath(arcCenter: CGPoint(x: bounds.size.width / 2.0, y: bounds.size.height / 2.0), radius: pathDiameter / 2.0, startAngle: startAngle, endAngle: endAngle, clockwise:true)
            path.lineWidth = lineWidth
            path.lineCapStyle = .round
            path.stroke()
        }
    }
    
    private var hierarchyVersion: Int = 0
    override func willEnterHierarchy() {
        super.willEnterHierarchy()
        
        if self.animateRotation {
            self.hierarchyVersion += 1
            
            if self.layer.animation(forKey: "progressRotation") == nil {
                let basicAnimation = CABasicAnimation(keyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"))
                basicAnimation.duration = 1.5
                var fromValue = Float.pi + 0.58
                if let presentation = self.layer.presentation(), let value = (presentation.value(forKeyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd")) as? NSNumber)?.floatValue {
                    fromValue = value
                }
                basicAnimation.fromValue = NSNumber(value: fromValue)
                basicAnimation.toValue = NSNumber(value: fromValue + Float.pi * 2.0)
                basicAnimation.repeatCount = Float.infinity
                basicAnimation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
                basicAnimation.beginTime = 0.0
                
                self.layer.add(basicAnimation, forKey: "progressRotation")
            }
        }
    }
    
    override func didExitHierarchy() {
        super.didExitHierarchy()
        
        if self.animateRotation {
            let version = self.hierarchyVersion
            Tafomefe.mainQueue().after(0.1, {
                if self.hierarchyVersion == version {
                    self.layer.removeAnimation(forKey: "progressRotation")
                }
            })
        }
    }
}

private final class Zagubuzos: TKDisplayNode {
    var color: UIColor {
        didSet {
            self.setNeedsDisplay()
        }
    }
    
    let displayCancel: Bool
    
    init(color: UIColor, displayCancel: Bool) {
        self.color = color
        self.displayCancel = displayCancel
        
        super.init()
        
        self.isLayerBacked = true
        self.displaysAsynchronously = true
        self.isOpaque = false
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Gulogu(color: self.color, displayCancel: self.displayCancel)
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Gulogu {
            if parameters.displayCancel {
                let diameter = min(bounds.size.width, bounds.size.height)
                
                let factor = diameter / 50.0
                
                context.setStrokeColor(parameters.color.cgColor)
                context.setLineWidth(max(1.3, 2.0 * factor))
                context.setLineCap(.round)
                
                let crossSize: CGFloat = 14.0 * factor
                context.move(to: CGPoint(x: diameter / 2.0 - crossSize / 2.0, y: diameter / 2.0 - crossSize / 2.0))
                context.addLine(to: CGPoint(x: diameter / 2.0 + crossSize / 2.0, y: diameter / 2.0 + crossSize / 2.0))
                context.strokePath()
                context.move(to: CGPoint(x: diameter / 2.0 + crossSize / 2.0, y: diameter / 2.0 - crossSize / 2.0))
                context.addLine(to: CGPoint(x: diameter / 2.0 - crossSize / 2.0, y: diameter / 2.0 + crossSize / 2.0))
                context.strokePath()
            }
        }
    }
}

final class Marage: Pavezo {
    private let spinnerNode: Taboba
    private let cancelNode: Zagubuzos
    
    var color: UIColor {
        didSet {
            self.setNeedsDisplay()
            self.spinnerNode.color = self.color
        }
    }
    
    var progress: CGFloat? = 0.0 {
        didSet {
            if self.ready {
                self.spinnerNode.progress = self.progress
            }
        }
    }
    
    let displayCancel: Bool
    var ready: Bool = false
    
    let animateRotation: Bool
    
    private var enqueuedReadyForTransition: (() -> Void)?
    
    init(color: UIColor, lineWidth: CGFloat?, displayCancel: Bool, animateRotation: Bool) {
        self.color = color
        self.displayCancel = displayCancel
        self.animateRotation = animateRotation
        
        self.spinnerNode = Taboba(color: color, lineWidth: lineWidth, animateRotation: animateRotation)
        self.cancelNode = Zagubuzos(color: color, displayCancel: displayCancel)
        
        super.init()
        
        self.isLayerBacked = true
        
        self.addSubnode(self.spinnerNode)
        self.addSubnode(self.cancelNode)
        
        self.spinnerNode.progressAnimationCompleted = { [weak self] in
            if let strongSelf = self {
                if let enqueuedReadyForTransition = strongSelf.enqueuedReadyForTransition {
                    strongSelf.enqueuedReadyForTransition = nil
                    enqueuedReadyForTransition()
                }
            }
        }
    }
    
    override func layout() {
        super.layout()
        
        let bounds = self.bounds
        self.spinnerNode.bounds = bounds
        self.spinnerNode.position = CGPoint(x: bounds.width / 2.0, y: bounds.height / 2.0)
        self.cancelNode.frame = bounds
    }
    
    override func prepareAnimateOut(completion: @escaping (Double) -> Void) {
        self.cancelNode.layer.animateScale(from: 1.0, to: 0.2, duration: 0.15, removeOnCompletion: false, completion: { _ in })
        completion(0.0)
    }
    
    override func animateOut(to: Sesipido, completion: @escaping () -> Void) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
            completion()
        })
    }
    
    override func prepareAnimateIn(from: Sesipido?) {
        self.ready = true
        self.spinnerNode.progress = self.progress
    }
    
    override func animateIn(from: Sesipido, delay: Double) {
        if case .download = from {
        } else {
            self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, delay: delay)
        }
        if case .none = from {
            self.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2, delay: delay)
        }
        self.cancelNode.layer.animateScale(from: 0.2, to: 1.0, duration: 0.2, delay: delay)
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
