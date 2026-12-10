import Foundation
import UIKit
import TKRender
import TlkCanvas

private final class Popoba: NSObject {
    let color: UIColor
    let shadowColor: UIColor?
    let shadowBlur: CGFloat
    let filled: Bool
    let transition: CGFloat
    let reverse: Bool
    
    init(color: UIColor, shadowColor: UIColor?, shadowBlur: CGFloat, filled: Bool, transition: CGFloat, reverse: Bool) {
        self.color = color
        self.shadowColor = shadowColor
        self.shadowBlur = shadowBlur
        self.filled = filled
        self.transition = transition
        self.reverse = reverse
        
        super.init()
    }
}

public final class Gepifoko: TKDisplayNode {
    public class Bozemevek: Equatable {
        public let muted: Bool
        public let color: UIColor
        public let filled: Bool
        public let shadowColor: UIColor?
        public let shadowBlur: CGFloat
        
        public init(muted: Bool, filled: Bool, color: UIColor, shadowColor: UIColor? = nil, shadowBlur: CGFloat = 0.0) {
            self.muted = muted
            self.filled = filled
            self.color = color
            self.shadowColor = shadowColor
            self.shadowBlur = shadowBlur
        }
        
        public static func ==(lhs: Bozemevek, rhs: Bozemevek) -> Bool {
            if lhs.muted != rhs.muted {
                return false
            }
            if lhs.color.argb != rhs.color.argb {
                return false
            }
            if lhs.filled != rhs.filled {
                return false
            }
            if lhs.shadowColor != rhs.shadowColor {
                return false
            }
            if lhs.shadowBlur != rhs.shadowBlur {
                return false
            }
            return true
        }
    }
    
    private class TransitionContext {
        let startTime: Double
        let duration: Double
        let previousState: Bozemevek
        
        init(startTime: Double, duration: Double, previousState: Bozemevek) {
            self.startTime = startTime
            self.duration = duration
            self.previousState = previousState
        }
    }
    
    private var animator: Subizet?
    
    private var hasState = false
    private var state: Bozemevek = Bozemevek(muted: false, filled: false, color: .black)
    private var transitionContext: TransitionContext?
    
    override public init() {
        super.init()
        
        self.isOpaque = false
    }
    
    public func update(state: Bozemevek, animated: Bool) {
        var animated = animated
        if !self.hasState {
            self.hasState = true
            animated = false
        }
        
        if self.state != state {
            let previousState = self.state
            self.state = state
            
            if animated {
                self.transitionContext = TransitionContext(startTime: CACurrentMediaTime(), duration: 0.18, previousState: previousState)
            }
            
            self.updateAnimations()
            self.setNeedsDisplay()
        }
    }
    
    private func updateAnimations() {
        var animate = false
        let timestamp = CACurrentMediaTime()
        
        if let transitionContext = self.transitionContext {
            if transitionContext.startTime + transitionContext.duration < timestamp {
                self.transitionContext = nil
            } else {
                animate = true
            }
        }
        
        if animate {
            let animator: Subizet
            if let current = self.animator {
                animator = current
            } else {
                animator = Subizet(update: { [weak self] in
                    self?.updateAnimations()
                })
                self.animator = animator
            }
            animator.isPaused = false
        } else {
            self.animator?.isPaused = true
        }
        
        self.setNeedsDisplay()
    }
    
    override public func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        var transitionFraction: CGFloat = self.state.muted ? 1.0 : 0.0
        var color = self.state.color
        var shadowColor = self.state.shadowColor
        var shadowBlur = self.state.shadowBlur
        
        var reverse = false
        if let transitionContext = self.transitionContext {
            let timestamp = CACurrentMediaTime()
            var t = CGFloat((timestamp - transitionContext.startTime) / transitionContext.duration)
            t = min(1.0, max(0.0, t))
            
            if transitionContext.previousState.muted != self.state.muted {
                transitionFraction = self.state.muted ? t : 1.0 - t
                
                reverse = transitionContext.previousState.muted
            }
            
            if transitionContext.previousState.color.rgb != color.rgb {
                color = transitionContext.previousState.color.interpolateTo(color, fraction: t)!
            }
            
            if let previousShadowColor = transitionContext.previousState.shadowColor, let shadowColorValue = shadowColor, previousShadowColor.rgb != shadowColorValue.rgb {
                shadowColor = previousShadowColor.interpolateTo(shadowColorValue, fraction: t)!
            }
            
            if transitionContext.previousState.shadowBlur != shadowBlur {
                shadowBlur = transitionContext.previousState.shadowBlur * (1.0 - t) + shadowBlur * t
            }
        }
        
        return Popoba(color: color, shadowColor: shadowColor, shadowBlur: shadowBlur, filled: self.state.filled, transition: transitionFraction, reverse: reverse)
    }
    
    @objc override public class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        guard let parameters = parameters as? Popoba else {
            return
        }
        
        var bounds = bounds
        bounds = bounds.insetBy(dx: parameters.shadowBlur, dy: parameters.shadowBlur)
        
        context.translateBy(x: bounds.minX, y: bounds.minY)

        context.setFillColor(parameters.color.cgColor)
        
        if let shadowColor = parameters.shadowColor, parameters.shadowBlur != 0.0 {
            context.setShadow(offset: CGSize(), blur: parameters.shadowBlur, color: shadowColor.cgColor)
        }
        
        var clearLineWidth: CGFloat = 2.0
        var lineWidth: CGFloat = 1.0 + UIScreenPixel
        if bounds.size.width > 36.0 {
            context.scaleBy(x: 2.0, y: 2.0)
        } else if bounds.size.width < 30.0 {
            clearLineWidth = 2.0
            lineWidth = 1.0
        }
        
        if bounds.width < 30.0 {
            context.translateBy(x: 4.0, y: 3.0)
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bf5c9237cca74)
        } else {
            context.translateBy(x: 17.0, y: 18.0)
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b319e4ee8fbc5)
        }
        if bounds.width > 30.0 && !parameters.filled {
            context.setBlendMode(.clear)
        
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b6eb27d6cbf83)
            
            context.setBlendMode(.normal)
        }
        
        if bounds.width < 30.0 {
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bd8c411943dea)
            
            context.translateBy(x: -4.0, y: -3.0)
        } else {
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b3da057e46de5)
            
            context.translateBy(x: -18.0, y: -18.0)
        }
                
        if parameters.transition > 0.0 {
            let startPoint: CGPoint
            let endPoint: CGPoint
            
            let origin: CGPoint
            let length: CGFloat
            if bounds.width > 30.0 {
                origin = CGPoint(x: 9.0, y: 10.0 - UIScreenPixel)
                length = 17.0
            } else {
                origin = CGPoint(x: 5.0 + UIScreenPixel, y: 4.0 + UIScreenPixel)
                length = 15.0
            }
            
            if parameters.reverse {
                startPoint = CGPoint(x: origin.x + length * (1.0 - parameters.transition), y: origin.y + length * (1.0 - parameters.transition)).offsetBy(dx: UIScreenPixel, dy: -UIScreenPixel)
                endPoint = CGPoint(x: origin.x + length, y: origin.y + length).offsetBy(dx: UIScreenPixel, dy: -UIScreenPixel)
            } else {
                startPoint = origin.offsetBy(dx: UIScreenPixel, dy: -UIScreenPixel)
                endPoint = CGPoint(x: origin.x + length * parameters.transition, y: origin.y + length * parameters.transition).offsetBy(dx: UIScreenPixel, dy: -UIScreenPixel)
            }
            
        
            context.setBlendMode(.clear)
            context.setLineWidth(clearLineWidth)
            
            context.move(to: startPoint.offsetBy(dx: 0.0, dy: 1.0 + UIScreenPixel))
            context.addLine(to: endPoint.offsetBy(dx: 0.0, dy: 1.0 + UIScreenPixel))
            context.strokePath()
        
            context.setBlendMode(.normal)
            context.setStrokeColor(parameters.color.cgColor)
            context.setLineWidth(lineWidth)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            
            context.move(to: startPoint)
            context.addLine(to: endPoint)
            context.strokePath()
        }
    }
}
