import Foundation
import UIKit
import QuartzCore
import ObjectiveC
import UIKitRuntimeUtilsRuntime

// UIKitUtils in Swift: the C functions of UIKitUtils.h (springs, portal views, CAFilter, screenshot protection,
// contents mask mode, the monochromatic treatment), exported under their C names with @_cdecl so the header stays
// the API (Display, GlassBackgroundComponent and the rest call it unchanged). Private UIKit/Core Animation names are
// assembled at run time as in the stock.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIKitUtils.m@42591cffda.

#if targetEnvironment(simulator)
@_silgen_name("UIAnimationDragCoefficient")
private func tlkUIAnimationDragCoefficient() -> Float
#endif

@_cdecl("animationDurationFactorImpl")
public func tlkAnimationDurationFactor() -> Double {
    #if targetEnvironment(simulator)
    return Double(tlkUIAnimationDragCoefficient())
    #else
    return 1.0
    #endif
}

// MARK: - Springs

@_cdecl("makeSpringAnimationImpl")
public func tlkMakeSpringAnimation(_ keyPath: NSString, _ duration: Double) -> CABasicAnimation {
    if #available(iOS 26.0, *) {
        return tlkMake26SpringAnimation(keyPath, duration)
    }
    let springAnimation = CASpringAnimation(keyPath: keyPath as String)
    springAnimation.mass = TlkSpringPresets.legacy.mass
    springAnimation.stiffness = TlkSpringPresets.legacy.stiffness
    springAnimation.damping = TlkSpringPresets.legacy.damping
    springAnimation.duration = TlkSpringPresets.legacyDuration
    springAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
    return springAnimation
}

@_cdecl("make26SpringAnimationImpl")
public func tlkMake26SpringAnimation(_ keyPath: NSString, _ duration: Double) -> CABasicAnimation {
    let springAnimation = CASpringAnimation(keyPath: keyPath as String)
    springAnimation.mass = TlkSpringPresets.ios26.mass
    springAnimation.stiffness = TlkSpringPresets.ios26.stiffness
    springAnimation.damping = TlkSpringPresets.ios26.damping
    springAnimation.duration = duration
    springAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
    if #available(iOS 17.0, *) {
        springAnimation.allowsOverdamping = false
    }
    springAnimation.setValue(NSNumber(value: TlkSpringPresets.ios26HighFrameRateReason), forKey: "highFrameRateReason")
    springAnimation.preferredFrameRateRange = CAFrameRateRange(minimum: TlkSpringPresets.ios26FrameRateMinimum, maximum: TlkSpringPresets.ios26FrameRateMaximum, preferred: TlkSpringPresets.ios26FrameRatePreferred)
    return springAnimation
}

@_cdecl("makeSpringBounceAnimationImpl")
public func tlkMakeSpringBounceAnimation(_ keyPath: NSString, _ initialVelocity: CGFloat, _ damping: CGFloat) -> CASpringAnimation {
    let springAnimation = CASpringAnimation(keyPath: keyPath as String)
    springAnimation.mass = TlkSpringPresets.bounceMass
    springAnimation.stiffness = TlkSpringPresets.bounceStiffness
    springAnimation.damping = damping
    if springAnimation.responds(to: #selector(setter: CASpringAnimation.initialVelocity)) {
        springAnimation.initialVelocity = initialVelocity
        springAnimation.duration = springAnimation.settlingDuration
    } else {
        springAnimation.duration = TlkSpringPresets.bounceDurationWithoutInitialVelocity
    }
    springAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
    return springAnimation
}

private enum TlkSpringSolver {
    // CASpringAnimation's private -_solveForInput: takes and returns float or double depending on the OS; the stock
    // read the argument type once and kept the matching implementation.
    typealias FloatSolve = @convention(c) (AnyObject, Selector, Float) -> Float
    typealias DoubleSolve = @convention(c) (AnyObject, Selector, Double) -> Double

    static let selector = NSSelectorFromString("_" + "solveForInput:")
    static let solve: (float: FloatSolve?, double: DoubleSolve?) = {
        guard let method = class_getInstanceMethod(CASpringAnimation.self, selector) else {
            return (nil, nil)
        }
        var argumentType = [CChar](repeating: 0, count: 8)
        method_getArgumentType(method, 2, &argumentType, argumentType.count)
        let implementation = method_getImplementation(method)
        switch UInt8(bitPattern: argumentType[0]) {
        case UInt8(ascii: "f"):
            return (unsafeBitCast(implementation, to: FloatSolve.self), nil)
        case UInt8(ascii: "d"):
            return (nil, unsafeBitCast(implementation, to: DoubleSolve.self))
        default:
            return (nil, nil)
        }
    }()
}

@_cdecl("springAnimationValueAtImpl")
public func tlkSpringAnimationValueAt(_ animation: CABasicAnimation, _ t: CGFloat) -> CGFloat {
    if let solve = TlkSpringSolver.solve.float {
        return CGFloat(solve(animation, TlkSpringSolver.selector, Float(t)))
    } else if let solve = TlkSpringSolver.solve.double {
        return CGFloat(solve(animation, TlkSpringSolver.selector, Double(t)))
    }
    return t
}

// MARK: - Private setters (the stock's setBoolField / setLongLongField: skipped when the class lacks the method)

private func tlkSetBoolField(_ object: NSObject, _ name: String, _ value: Bool) {
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(type(of: object), selector) else {
        return
    }
    typealias Setter = @convention(c) (AnyObject, Selector, Bool) -> Void
    unsafeBitCast(method_getImplementation(method), to: Setter.self)(object, selector, value)
}

private func tlkSetLongLongField(_ object: NSObject, _ name: String, _ value: Int64) {
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(type(of: object), selector) else {
        return
    }
    typealias Setter = @convention(c) (AnyObject, Selector, Int64) -> Void
    unsafeBitCast(method_getImplementation(method), to: Setter.self)(object, selector, value)
}

@_cdecl("applySmoothRoundedCornersImpl")
public func tlkApplySmoothRoundedCorners(_ layer: CALayer) {
    layer.cornerCurve = .continuous
}

// MARK: - Portal views

private let tlkPortalViewClass: AnyClass? = NSClassFromString(["_", "UI", "Portal", "View"].joined())

@_cdecl("makePortalView")
public func tlkMakePortalView(_ matchPosition: Bool) -> UIView? {
    guard let portalViewClass = tlkPortalViewClass as? UIView.Type else {
        return nil
    }
    let view = portalViewClass.init()
    tlkSetBoolField(view, "setForwardsClientHitTestingToSourceView:", false)
    tlkSetBoolField(view, "setMatchesPosition:", matchPosition)
    tlkSetBoolField(view, "setMatchesTransform:", matchPosition)
    tlkSetBoolField(view, "setMatchesAlpha:", false)
    tlkSetBoolField(view, "setAllowsHitTesting:", false)
    return view
}

@_cdecl("isViewPortalView")
public func tlkIsViewPortalView(_ view: UIView) -> Bool {
    guard let portalViewClass = tlkPortalViewClass else {
        return false
    }
    return view.isKind(of: portalViewClass)
}

@_cdecl("getPortalViewSourceView")
public func tlkGetPortalViewSourceView(_ portalView: UIView) -> UIView? {
    if !tlkIsViewPortalView(portalView) {
        return nil
    }
    return portalView.perform(NSSelectorFromString("sourceView"))?.takeUnretainedValue() as? UIView
}

// MARK: - CAFilter

private func tlkMakeFilter(_ name: String) -> NSObject? {
    guard let filterClass = NSClassFromString("CAFilter") as? NSObject.Type else {
        return nil
    }
    return filterClass.perform(NSSelectorFromString("filterWithName:"), with: name)?.takeUnretainedValue() as? NSObject
}

@_cdecl("makeBlurFilter")
public func tlkMakeBlurFilter() -> NSObject? {
    return tlkMakeFilter("gaussianBlur")
}

@_cdecl("makeVariableBlurFilter")
public func tlkMakeVariableBlurFilter() -> NSObject? {
    return tlkMakeFilter("variableBlur")
}

@_cdecl("makeLuminanceToAlphaFilter")
public func tlkMakeLuminanceToAlphaFilter() -> NSObject? {
    return tlkMakeFilter(tlkLit("a2urgat4veju24kqyrdn5jw56a"))
}

@_cdecl("makeColorInvertFilter")
public func tlkMakeColorInvertFilter() -> NSObject? {
    return tlkMakeFilter("colorInvert")
}

@_cdecl("makeMonochromeFilter")
public func tlkMakeMonochromeFilter() -> NSObject? {
    return tlkMakeFilter("colorMonochrome")
}

@_cdecl("makeDisplacementMapFilter")
public func tlkMakeDisplacementMapFilter() -> NSObject? {
    if #available(iOS 26.0, *) {
        return tlkMakeFilter("displacementMap")
    } else {
        return nil
    }
}

@_cdecl("makeColorMatrixFilter")
public func tlkMakeColorMatrixFilter() -> NSObject? {
    return tlkMakeFilter("colorMatrix")
}

// MARK: - Screenshot protection

private enum TlkSecureLayer {
    // A secure text field's canvas view: its layer is swapped for the target while secureTextEntry toggles, which
    // marks the target layer as hidden from screenshots and recordings (or clears the mark).
    static let textField = UITextField()
    static let secureView: UIView? = {
        for subview in textField.subviews {
            if NSStringFromClass(type(of: subview)).contains(tlkLit("bppko7p3wppq7wuo4xd5g6lstpuw4m2o")) {
                return subview
            }
        }
        return nil
    }()
    static let disableScreenshotsKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
}

@_cdecl("setLayerDisableScreenshots")
public func tlkSetLayerDisableScreenshots(_ layer: CALayer, _ disableScreenshots: Bool) {
    guard let secureView = TlkSecureLayer.secureView else {
        return
    }
    let textField = TlkSecureLayer.textField
    let previousLayer = secureView.layer
    secureView.setValue(layer, forKey: "layer")
    if disableScreenshots {
        textField.isSecureTextEntry = false
        textField.isSecureTextEntry = true
    } else {
        textField.isSecureTextEntry = true
        textField.isSecureTextEntry = false
    }
    secureView.setValue(previousLayer, forKey: "layer")
    objc_setAssociatedObject(layer, TlkSecureLayer.disableScreenshotsKey, NSNumber(value: disableScreenshots), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
}

@_cdecl("getLayerDisableScreenshots")
public func tlkGetLayerDisableScreenshots(_ layer: CALayer) -> Bool {
    return (objc_getAssociatedObject(layer, TlkSecureLayer.disableScreenshotsKey) as? NSNumber)?.boolValue ?? false
}

// MARK: - Contents mask mode, monochromatic treatment

private let tlkContentsSwizzleKey = "contents" + "Swizzle"

@_cdecl("setLayerContentsMaskMode")
public func tlkSetLayerContentsMaskMode(_ layer: CALayer, _ maskMode: Bool) {
    layer.setValue(maskMode ? "AAAA" : "RGBA", forKey: tlkContentsSwizzleKey)
}

private let tlkMonochromaticAllowsKey = "_" + "setAllows" + tlkLit("gnlfyly4larwwlchjiripwp4n735hymoqptdu")
private let tlkMonochromaticEnableKey = "_" + "setEnable" + tlkLit("gnlfyly4larwwlchjiripwp4n735hymoqptdu")
private let tlkMonochromaticTreatmentKey = "_" + "set" + tlkLit("gnlfyly4larwwlchjiripwp4n735hymoqptdu")

@_cdecl("setMonochromaticEffectImpl")
public func tlkSetMonochromaticEffect(_ view: UIView, _ isEnabled: Bool) {
    if #available(iOS 26.0, *) {
        tlkSetBoolField(view, tlkMonochromaticAllowsKey, isEnabled)
        tlkSetBoolField(view, tlkMonochromaticEnableKey, isEnabled)
        tlkSetLongLongField(view, tlkMonochromaticTreatmentKey, isEnabled ? 2 : 0)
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
