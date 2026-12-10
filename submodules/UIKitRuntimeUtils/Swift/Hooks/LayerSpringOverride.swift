import Foundation
import UIKit
import QuartzCore
import UIKitRuntimeUtilsRuntime

// CALayer (TelegramAddAnimation) and the CALayerSpringParametersOverride classes in Swift: ComponentFlow's Transition
// pushes an override around its layer changes, and the -addAnimation:forKey: hook swaps every spring animation added
// meanwhile for the override's spring, its custom curve, or the default curve. The Objective-C header
// UIViewController+Navigation.h stays the API; these @objc classes and members implement it under its names.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIViewController+Navigation.m@42591cffda (lines
// 115–287). Animations 1-to-1 (hub 15568): constants in TlkLayerAnimationOverride, held by TlkNavigationRuntimeTests.

@objc(Toburube)
public class TlkLayerSpringOverrideParameters: NSObject {
    @objc
    public override init() {
        super.init()
    }
}

@objc(Sadorenef)
public final class TlkLayerSpringOverrideParametersSpring: TlkLayerSpringOverrideParameters {
    @objc public let stiffness: CGFloat
    @objc public let damping: CGFloat
    @objc public let duration: Double

    @objc(initKb88937ff:damping:duration:)
    public init(stiffness: CGFloat, damping: CGFloat, duration: Double) {
        self.stiffness = stiffness
        self.damping = damping
        self.duration = duration
        super.init()
    }
}

@objc(Mofuvo)
public final class TlkLayerSpringOverrideParametersCustomCurve: TlkLayerSpringOverrideParameters {
    @objc public let cp1: CGPoint
    @objc public let cp2: CGPoint

    @objc(initKf816e9c0:cp2:)
    public init(cp1: CGPoint, cp2: CGPoint) {
        self.cp1 = cp1
        self.cp2 = cp2
        super.init()
    }
}

@objc(Sisatusuf)
public final class TlkLayerSpringOverride: NSObject {
    @objc public let parameters: TlkLayerSpringOverrideParameters?

    @objc(initWithParameters:)
    public init(parameters: TlkLayerSpringOverrideParameters?) {
        self.parameters = parameters
        super.init()
    }
}

private enum TlkLayerSpringOverrideStack {
    // Main thread only, as the stock's array (layer changes and Transition run there).
    static var stack: [TlkLayerSpringOverride] = []
    static var installed = false
}

/// The fields the stock copied from the source animation to the one it made, in its order.
private func tlkCopyTiming(from source: CABasicAnimation, to animation: CABasicAnimation, copyDuration: Bool) {
    animation.fromValue = source.fromValue
    animation.toValue = source.toValue
    animation.byValue = source.byValue
    animation.isAdditive = source.isAdditive
    if copyDuration {
        animation.duration = source.duration
    }
    animation.isRemovedOnCompletion = source.isRemovedOnCompletion
    animation.fillMode = source.fillMode
    animation.speed = source.speed
    animation.beginTime = source.beginTime
    animation.timeOffset = source.timeOffset
    animation.repeatCount = source.repeatCount
    animation.autoreverses = source.autoreverses
}

private func tlkCurveAnimation(from source: CABasicAnimation, cp1: CGPoint, cp2: CGPoint) -> CABasicAnimation {
    let animation = CABasicAnimation(keyPath: source.keyPath)
    tlkCopyTiming(from: source, to: animation, copyDuration: true)
    animation.timingFunction = CAMediaTimingFunction(controlPoints: Float(cp1.x), Float(cp1.y), Float(cp2.x), Float(cp2.y))
    let speed = TlkLayerAnimationOverride.speedFactor(durationFactor: Float(tlkAnimationDurationFactor()))
    animation.speed = speed * source.speed
    return animation
}

extension CALayer {
    static func tlkInstallSpringOverrideHook() {
        if TlkLayerSpringOverrideStack.installed {
            return
        }
        TlkLayerSpringOverrideStack.installed = true
        TlkRuntime.swizzleInstanceMethod(CALayer.self, NSSelectorFromString("addAnimation:forKey:"), #selector(CALayer.tlkSpringOverrideAddAnimation(_:forKey:)))
    }

    @objc(k9dbcbb7a:)
    public static func tlkPushSpringParametersOverride(_ springParametersOverride: TlkLayerSpringOverride) {
        TlkLayerSpringOverrideStack.stack.append(springParametersOverride)
    }

    @objc(ka9e67497)
    public static func tlkPopSpringParametersOverride() {
        if !TlkLayerSpringOverrideStack.stack.isEmpty {
            TlkLayerSpringOverrideStack.stack.removeLast()
        }
    }

    // The original -addAnimation:forKey: after the exchange. Every animation of the app passes through here: the
    // key stays an NSString (no bridging), the stack is checked first.
    @objc(_65087dc8_addAnimation:forKey:)
    dynamic func tlkSpringOverrideAddAnimation(_ anim: CAAnimation, forKey key: NSString?) {
        var updatedAnimation = anim
        if let overrideData = TlkLayerSpringOverrideStack.stack.last, let sourceAnimation = anim as? CASpringAnimation {
            if let parameters = overrideData.parameters as? TlkLayerSpringOverrideParametersSpring {
                let animation = tlkMakeSpringBounceAnimation((sourceAnimation.keyPath ?? "") as NSString, 0.0, parameters.damping)
                animation.stiffness = parameters.stiffness
                tlkCopyTiming(from: sourceAnimation, to: animation, copyDuration: false)
                animation.speed = TlkLayerAnimationOverride.springOverrideSpeed(sourceSpeed: sourceAnimation.speed, madeDuration: animation.duration, overrideDuration: parameters.duration)
                updatedAnimation = animation
            } else if let parameters = overrideData.parameters as? TlkLayerSpringOverrideParametersCustomCurve {
                updatedAnimation = tlkCurveAnimation(from: sourceAnimation, cp1: parameters.cp1, cp2: parameters.cp2)
            } else {
                var isNativeGlass = false
                if #available(iOS 26.0, *) {
                    isNativeGlass = true
                }
                if TlkLayerAnimationOverride.defaultCurveApplies(duration: anim.duration, isNativeGlass: isNativeGlass) {
                    let points = TlkLayerAnimationOverride.defaultCurveControlPoints
                    updatedAnimation = tlkCurveAnimation(from: sourceAnimation, cp1: CGPoint(x: CGFloat(points.0), y: CGFloat(points.1)), cp2: CGPoint(x: CGFloat(points.2), y: CGFloat(points.3)))
                }
            }
        }
        self.tlkSpringOverrideAddAnimation(updatedAnimation, forKey: key)
    }
}
