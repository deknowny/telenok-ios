import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkCanvas
import TlkMotion
import TlkMotionUI

private class Fuzodavof: NSObject {
    let theme: Solulibur
    let diameter: CGFloat
    let state: Nekaro
    
    init(theme: Solulibur, diameter: CGFloat, state: Nekaro) {
        self.theme = theme
        self.diameter = diameter
        self.state = state
        
        super.init()
    }
}

private class Sedusedi: NSObject {
    let theme: Solulibur
    let diameter: CGFloat
    let state: Nekaro
    
    init(theme: Solulibur, diameter: CGFloat, state: Nekaro) {
        self.theme = theme
        self.diameter = diameter
        self.state = state
        
        super.init()
    }
}

private class Mobona: TKDisplayNode {
    var theme: Solulibur
    
    var previousProgress: Float?
    var effectiveProgress: Float = 0.0 {
        didSet {
            if oldValue != self.effectiveProgress {
                self.setNeedsDisplay()
            }
        }
    }
    
    var progressAnimationCompleted: (() -> Void)?
    
    var state: Nekaro = .None {
        didSet {
            if case let .Fetching(progress) = oldValue {
                self.tlk_removeAnimation(forKey: "progress")

                let animation = TlkMotionAnimation(from: CGFloat(effectiveProgress), to: CGFloat(progress), duration: TlkMotionPresets.radialProgress.duration, curve: TlkMotionPresets.radialProgress.curve, write: { node, value in
                    (node as! Mobona).effectiveProgress = Float(value)
                })
                animation.completion = { [weak self] _ in
                    self?.progressAnimationCompleted?()
                }
                self.tlk_add(animation, forKey: "progress")
            }
            self.setNeedsDisplay()
        }
    }
    
    init(theme: Solulibur) {
        self.theme = theme
        
        super.init()
        
        self.isOpaque = false
        self.displaysAsynchronously = true
    }
    
    func updateTheme(_ theme: Solulibur) {
        self.theme = theme
        self.setNeedsDisplay()
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        var updatedState = self.state
        if case .Fetching = updatedState {
            updatedState = .Fetching(progress: self.effectiveProgress)
        }
        return Sedusedi(theme: self.theme, diameter: self.frame.size.width, state: updatedState)
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Sedusedi {
            context.setStrokeColor(parameters.theme.foregroundColor.cgColor)
            //CGContextSetLineWidth(context, 2.5)
            //CGContextSetLineCap(context, .Muravimuz)
            
            switch parameters.state {
                case .None, .Remote, .Play, .Pause, .Icon, .Image:
                    break
                case let .Fetching(progress):
                    let startAngle = -CGFloat.pi / 2.0
                    let endAngle = CGFloat(progress) * 2.0 * CGFloat.pi + startAngle
                    
                    let pathDiameter = parameters.diameter - 2.25 - 2.5 * 2.0
                    
                    let path = UIBezierPath(arcCenter: CGPoint(x: parameters.diameter / 2.0, y: parameters.diameter / 2.0), radius: pathDiameter / 2.0, startAngle: startAngle, endAngle:endAngle, clockwise:true)
                    path.lineWidth = 2.25;
                    path.lineCapStyle = .round;
                    path.stroke()
            }
        }
    }
    
    override func willEnterHierarchy() {
        super.willEnterHierarchy()
        
        let basicAnimation = CABasicAnimation(keyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"))
        basicAnimation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        basicAnimation.duration = 2.0
        basicAnimation.fromValue = NSNumber(value: Float(0.0))
        basicAnimation.toValue = NSNumber(value: Float.pi * 2.0)
        basicAnimation.repeatCount = Float.infinity
        basicAnimation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
        
        self.layer.add(basicAnimation, forKey: "progressRotation")
    }
    
    override func didExitHierarchy() {
        super.didExitHierarchy()
        
        self.layer.removeAnimation(forKey: "progressRotation")
    }
}

public enum Nekaro {
    case None
    case Remote
    case Fetching(progress: Float)
    case Play
    case Pause
    case Icon
    case Image(UIImage)
}

public struct Solulibur {
    public let backgroundColor: UIColor
    public let foregroundColor: UIColor
    public let icon: UIImage?
}

class Vemiroge: TKControlNode {
    private var theme: Solulibur
    private let overlay: Mobona
    
    var state: Nekaro = .None {
        didSet {
            self.overlay.state = self.state
            if case .Fetching = self.state {
                if self.overlay.supernode == nil {
                    self.addSubnode(self.overlay)
                }
            } else {
                if self.overlay.supernode != nil {
                    /*if case let .Fetching(progress) = oldValue {
                        let overlay = self.overlay
                        overlay.state = .Fetching(progress: 1.0)
                        overlay.progressAnimationCompleted = { [weak overlay] in
                            overlay?.removeFromSupernode()
                        }
                    } else {*/
                        self.overlay.removeFromSupernode()
                    //}
                }
            }
            switch oldValue {
                case .Fetching:
                    switch self.state {
                        case .Fetching:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case .Remote:
                    switch self.state {
                        case .Remote:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case .None:
                    switch self.state {
                        case .None:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case .Play:
                    switch self.state {
                        case .Play:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case .Pause:
                    switch self.state {
                        case .Pause:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case .Icon:
                    switch self.state {
                        case .Icon:
                            break
                        default:
                            self.setNeedsDisplay()
                    }
                case let .Image(lhsImage):
                    if case let .Image(rhsImage) = self.state, lhsImage === rhsImage {
                        break
                    } else {
                        self.setNeedsDisplay()
                    }
            }
        }
    }
    
    init(theme: Solulibur) {
        self.theme = theme
        self.overlay = Mobona(theme: theme)
        
        super.init()
        
        self.isOpaque = false
    }
    
    func updateTheme(_ theme: Solulibur) {
        self.theme = theme
        self.setNeedsDisplay()
        self.overlay.updateTheme(theme)
    }
    
    override var frame: CGRect {
        get {
            return super.frame
        } set(value) {
            let redraw = value.size != self.frame.size
            super.frame = value
            
            if redraw {
                self.overlay.frame = CGRect(origin: CGPoint(), size: value.size)
                self.setNeedsDisplay()
                self.overlay.setNeedsDisplay()
            }
        }
    }
    
    override func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Fuzodavof(theme: self.theme, diameter: self.frame.size.width, state: self.state)
    }
    
    @objc override class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Fuzodavof {
            context.setFillColor(parameters.theme.backgroundColor.cgColor)
            context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: parameters.diameter, height: parameters.diameter)))
            
            switch parameters.state {
                case .None:
                    break
                case .Fetching:
                    context.setStrokeColor(parameters.theme.foregroundColor.cgColor)
                    context.setLineWidth(2.0)
                    context.setLineCap(.round)
                    
                    let crossSize: CGFloat = 14.0
                    context.move(to: CGPoint(x: parameters.diameter / 2.0 - crossSize / 2.0, y: parameters.diameter / 2.0 - crossSize / 2.0))
                    context.addLine(to: CGPoint(x: parameters.diameter / 2.0 + crossSize / 2.0, y: parameters.diameter / 2.0 + crossSize / 2.0))
                    context.strokePath()
                    context.move(to: CGPoint(x: parameters.diameter / 2.0 + crossSize / 2.0, y: parameters.diameter / 2.0 - crossSize / 2.0))
                    context.addLine(to: CGPoint(x: parameters.diameter / 2.0 - crossSize / 2.0, y: parameters.diameter / 2.0 + crossSize / 2.0))
                    context.strokePath()
                case .Remote:
                    context.setStrokeColor(parameters.theme.foregroundColor.cgColor)
                    context.setLineWidth(2.0)
                    context.setLineCap(.round)
                    context.setLineJoin(.round)
            
                    let arrowHeadSize: CGFloat = 15.0
                    let arrowLength: CGFloat = 18.0
                    let arrowHeadOffset: CGFloat = 1.0
            
                    context.move(to: CGPoint(x: parameters.diameter / 2.0, y: parameters.diameter / 2.0 - arrowLength / 2.0 + arrowHeadOffset))
                    context.addLine(to: CGPoint(x: parameters.diameter / 2.0, y: parameters.diameter / 2.0 + arrowLength / 2.0 - 1.0 + arrowHeadOffset))
                    context.strokePath()
            
                    context.move(to: CGPoint(x: parameters.diameter / 2.0 - arrowHeadSize / 2.0, y: parameters.diameter / 2.0 + arrowLength / 2.0 - arrowHeadSize / 2.0 + arrowHeadOffset))
                    context.addLine(to: CGPoint(x: parameters.diameter / 2.0, y: parameters.diameter / 2.0 + arrowLength / 2.0 + arrowHeadOffset))
                    context.addLine(to: CGPoint(x: parameters.diameter / 2.0 + arrowHeadSize / 2.0, y: parameters.diameter / 2.0 + arrowLength / 2.0 - arrowHeadSize / 2.0 + arrowHeadOffset))
                    context.strokePath()
                case .Icon:
                    if let icon = parameters.theme.icon {
                        icon.draw(at: CGPoint(x: floor((parameters.diameter - icon.size.width) / 2.0), y: floor((parameters.diameter - icon.size.height) / 2.0)))
                    }
                case .Play:
                    context.setFillColor(parameters.theme.foregroundColor.cgColor)
                    
                    let size = CGSize(width: 15.0, height: 18.0)
                    context.translateBy(x: (parameters.diameter - size.width) / 2.0 + 1.5, y: (parameters.diameter - size.height) / 2.0)
                    if (parameters.diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 0.8, y: 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5882a3076588)
                    context.fillPath()
                    if (parameters.diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 1.0 / 0.8, y: 1.0 / 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    context.translateBy(x: -(parameters.diameter - size.width) / 2.0 - 1.5, y: -(parameters.diameter - size.height) / 2.0)
                case .Pause:
                    context.setFillColor(parameters.theme.foregroundColor.cgColor)
                    
                    let size = CGSize(width: 15.0, height: 16.0)
                    context.translateBy(x: (parameters.diameter - size.width) / 2.0, y: (parameters.diameter - size.height) / 2.0)
                    if (parameters.diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 0.8, y: 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b4efc55b117f7)
                    context.fillPath()
                    if (parameters.diameter < 40.0) {
                        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                        context.scaleBy(x: 1.0 / 0.8, y: 1.0 / 0.8)
                        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    }
                    context.translateBy(x: -(parameters.diameter - size.width) / 2.0, y: -(parameters.diameter - size.height) / 2.0)
                case let .Image(image):
                    image.draw(at: CGPoint(x: floor((parameters.diameter - image.size.width) / 2.0), y: floor((parameters.diameter - image.size.height) / 2.0)))
            }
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
