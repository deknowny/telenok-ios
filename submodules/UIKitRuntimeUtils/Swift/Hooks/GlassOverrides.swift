import Foundation
import UIKit
import ObjectiveC
import WebKit
import UIKitRuntimeUtilsRuntime

// The glass settings (iOS 26+) and the app-bound web domains of UIViewController+Navigation.m in Swift, as the
// @_cdecl functions of UIViewController+Navigation.h: a container view clamps the luma UIKit reports for the glass
// backdrops below it and can replace the glass filter's blur radius; the trusted web domains are what NSBundle
// answers for WKAppBoundDomains (Bundle hook in UIViewControllerNavigation.swift).
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIViewController+Navigation.m@42591cffda (lines
// 362–618, 953–973).

private final class TlkGlassContainerBox {
    let params: TlkGlassContainerParams

    init(_ params: TlkGlassContainerParams) {
        self.params = params
    }
}

private typealias TlkLumaIMP = @convention(c) (UIView, Selector, CALayer?, Double) -> Void
private typealias TlkSetFiltersIMP = @convention(c) (CALayer, Selector, NSArray?) -> Void
private typealias TlkDidMoveToWindowIMP = @convention(c) (UIView, Selector) -> Void
private typealias TlkSetValueForKeyIMP = @convention(c) (NSObject, Selector, AnyObject?, NSString?) -> Void

private enum TlkGlassState {
    static let containerParamsKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let filterBlurRadiusKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static var morphBlurRadius: Double = 0.0
    // Shifted in the binary as the stock kept them (TGEncodeText): "glassBackground", "inputBlurRadius",
    // "MorphAnimationContainerView".
    static var glassBackgroundFilterName: NSString = ""
    static var inputBlurRadiusKey: NSString = ""
    static var morphContainerClassSuffix: String = ""
    static var originalLuma: TlkLumaIMP?
    static var originalSetFilters: TlkSetFiltersIMP?
    static var originalDidMoveToWindow: TlkDidMoveToWindowIMP?
    static var originalSetValueForKey: TlkSetValueForKeyIMP?
}

private func tlkGlassContainerParams(_ view: UIView) -> TlkGlassContainerParams? {
    return (objc_getAssociatedObject(view, TlkGlassState.containerParamsKey) as? TlkGlassContainerBox)?.params
}

private func tlkNearestGlassContainerParams(_ view: UIView) -> TlkGlassContainerParams? {
    var current: UIView? = view
    var depth = 0
    while let view = current, depth <= TlkGlassContainerParams.lumaSearchDepth {
        if let params = tlkGlassContainerParams(view) {
            return params
        }
        current = view.superview
        depth += 1
    }
    return nil
}

private func tlkGlassBlurRadius(for view: UIView) -> Double {
    var current: UIView? = view
    var i = 0
    while let view = current, i < TlkGlassContainerParams.blurSearchViewCount {
        if let params = tlkGlassContainerParams(view) {
            return params.blurRadius
        }
        if TlkGlassState.morphBlurRadius > 0.0 && NSStringFromClass(type(of: view)).hasSuffix(TlkGlassState.morphContainerClassSuffix) {
            return TlkGlassState.morphBlurRadius
        }
        current = view.superview
        i += 1
    }
    return 0.0
}

private func tlkIsGlassFilter(_ filter: Any) -> Bool {
    guard let filter = filter as? NSObject else {
        return false
    }
    return (filter.value(forKey: "name") as? NSObject)?.isEqual(TlkGlassState.glassBackgroundFilterName) ?? false
}

private func tlkApplyGlassBlurRadiusToBackdropLayer(_ radius: Double, _ layer: CALayer) {
    guard let filters = layer.filters else {
        return
    }
    for case let filter as NSObject in filters {
        if !tlkIsGlassFilter(filter) {
            continue
        }
        objc_setAssociatedObject(filter, TlkGlassState.filterBlurRadiusKey, radius > 0.0 ? NSNumber(value: radius) : nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        if radius <= 0.0 {
            return
        }
        let current = filter.value(forKey: TlkGlassState.inputBlurRadiusKey as String) as? NSNumber
        if current == nil || current?.doubleValue != radius {
            layer.filters = []
            filter.setValue(NSNumber(value: radius), forKey: TlkGlassState.inputBlurRadiusKey as String)
            layer.filters = filters
        }
        return
    }
}

private func tlkApplyGlassBlurRadiusToLayerTree(_ radius: Double, _ layer: CALayer, _ depth: Int) {
    if depth > TlkGlassContainerParams.blurApplyLayerDepth {
        return
    }
    tlkApplyGlassBlurRadiusToBackdropLayer(radius, layer)
    for sublayer in layer.sublayers ?? [] {
        tlkApplyGlassBlurRadiusToLayerTree(radius, sublayer, depth + 1)
    }
}

private func tlkReplace(_ cls: AnyClass, _ selector: Selector, _ block: Any) -> IMP? {
    guard let method = class_getInstanceMethod(cls, selector) else {
        return nil
    }
    let original = method_getImplementation(method)
    class_replaceMethod(cls, selector, imp_implementationWithBlock(block), method_getTypeEncoding(method))
    return original
}

/// The glass hooks, iOS 26+ (installed from tlkInstallNavigationHooks).
func tlkRegisterGlassOverrides() {
    TlkGlassState.glassBackgroundFilterName = tlkShiftedText("hmbttCbdlhspvoe", -1) as NSString
    TlkGlassState.inputBlurRadiusKey = tlkShiftedText("joqvuCmvsSbejvt", -1) as NSString
    TlkGlassState.morphContainerClassSuffix = tlkShiftedText(tlkLit("2oujnaz4q2dvfkqkjiwd7pu5xctyxikt4wpsktpoxcsa"), -1)

    // The filter's -setValue:forKey: keeps our blur radius against UIKit's own updates.
    if let filterClass = NSClassFromString(tlkShiftedText("DBGjmufs", -1)) {
        let selector = #selector(NSObject.setValue(_:forKey:))
        let block: @convention(block) (NSObject, AnyObject?, NSString?) -> Void = { filter, value, key in
            var value = value
            if let key, key.isEqual(to: TlkGlassState.inputBlurRadiusKey as String), let radius = objc_getAssociatedObject(filter, TlkGlassState.filterBlurRadiusKey) as? NSNumber {
                value = radius
            }
            TlkGlassState.originalSetValueForKey?(filter, selector, value, key)
        }
        if let original = tlkReplace(filterClass, selector, block) {
            TlkGlassState.originalSetValueForKey = unsafeBitCast(original, to: TlkSetValueForKeyIMP.self)
        }
    }

    // The backdrop layer's -setFilters: tags a glass filter under a container with the container's radius.
    if let backdropClass = NSClassFromString(tlkShiftedText("DBCbdlespqMbzfs", -1)) {
        let selector = NSSelectorFromString("setFilters:")
        let block: @convention(block) (CALayer, NSArray?) -> Void = { layer, filters in
            if let filters, filters.count != 0, let view = layer.delegate as? UIView {
                let radius = tlkGlassBlurRadius(for: view)
                if radius > 0.0 {
                    for case let filter as NSObject in filters where tlkIsGlassFilter(filter) {
                        objc_setAssociatedObject(filter, TlkGlassState.filterBlurRadiusKey, NSNumber(value: radius), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                        filter.setValue(NSNumber(value: radius), forKey: TlkGlassState.inputBlurRadiusKey as String)
                    }
                }
            }
            TlkGlassState.originalSetFilters?(layer, selector, filters)
        }
        if let original = tlkReplace(backdropClass, selector, block) {
            TlkGlassState.originalSetFilters = unsafeBitCast(original, to: TlkSetFiltersIMP.self)
        }
    }

    let fileBackdropViewName = tlkLit("ggdxfgyhcp46i4tesskt43cdj45fprzjgwydcladem5p27l42ijpewy4baw3tvee6h54muj4cizff5wqwyej5lgxwwb4eacynpkj5wqz")
    if let backdropViewClass = NSClassFromString(fileBackdropViewName) {
        let selector = #selector(UIView.didMoveToWindow)
        let block: @convention(block) (UIView) -> Void = { view in
            TlkGlassState.originalDidMoveToWindow?(view, selector)
            if view.window != nil {
                let radius = tlkGlassBlurRadius(for: view)
                if radius > 0.0 {
                    tlkApplyGlassBlurRadiusToBackdropLayer(radius, view.layer)
                }
            }
        }
        if let original = tlkReplace(backdropViewClass, selector, block) {
            TlkGlassState.originalDidMoveToWindow = unsafeBitCast(original, to: TlkDidMoveToWindowIMP.self)
        }
    }

    // UIKit's SDF glass backdrop view is file-private on iOS 26 and module-level from iOS 27, where its old name
    // resolves to nil (which left the luma limits uninstalled there). The first name that resolves is the one hooked.
    let lumaSelector = NSSelectorFromString("backdropLayer" + ":didChangeLuma:")
    for name in [tlkLit("kdyjyn6qzvosnp3w5lgijk3k2w5d22faexlajwpx6qzedqi"), fileBackdropViewName] {
        guard let classValue = NSClassFromString(name) else {
            continue
        }
        if let method = class_getInstanceMethod(classValue, lumaSelector), let encoding = method_getTypeEncoding(method), strcmp(encoding, "v32@0:8@16d24") == 0 {
            TlkGlassState.originalLuma = unsafeBitCast(method_getImplementation(method), to: TlkLumaIMP.self)
            let block: @convention(block) (UIView, CALayer?, Double) -> Void = { view, layer, luma in
                var luma = luma
                if let params = tlkNearestGlassContainerParams(view) {
                    luma = params.clampLuma(luma)
                }
                TlkGlassState.originalLuma?(view, lumaSelector, layer, luma)
            }
            method_setImplementation(method, imp_implementationWithBlock(block))
        }
        break
    }
}

@_cdecl("TlkGlassContainerSet")
public func tlkGlassContainerSet(_ view: UIView, _ lumaMin: Double, _ lumaMax: Double, _ blurRadius: Double) {
    let params = TlkGlassContainerParams(lumaMin: lumaMin, lumaMax: lumaMax, blurRadius: blurRadius)
    objc_setAssociatedObject(view, TlkGlassState.containerParamsKey, TlkGlassContainerBox(params), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
}

@_cdecl("TlkGlassApplyBlurRadius")
public func tlkGlassApplyBlurRadius(_ radius: Double, _ layer: CALayer) {
    tlkApplyGlassBlurRadiusToLayerTree(radius, layer, 0)
}

@_cdecl("TlkGlassMorphBlurRadius")
public func tlkGlassMorphBlurRadius() -> Double {
    return TlkGlassState.morphBlurRadius
}

@_cdecl("TlkGlassSetMorphBlurRadius")
public func tlkGlassSetMorphBlurRadius(_ radius: Double) {
    TlkGlassState.morphBlurRadius = radius
}

@_cdecl("TlkWebAllowDomain")
public func tlkWebAllowDomain(_ domain: NSString) -> @convention(block) () -> Void {
    let release = TlkWebAllowedDomains.shared.allow(domain as String)
    return {
        release()
    }
}

private typealias TlkReinitializeAppBoundDomains = @convention(c) (UnsafeRawPointer) -> Void

private let tlkReinitializeAppBoundDomains: TlkReinitializeAppBoundDomains? = {
    // WebKit re-reads the app-bound domains only through this exported but undeclared function.
    let symbol = tlkLit("rl6dribiwkun6nj5xpcnp2jadykr2") + "ReinitializeAppBoundDomains"
    guard let pointer = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) else {
        return nil
    }
    return unsafeBitCast(pointer, to: TlkReinitializeAppBoundDomains.self)
}()

@_cdecl("TlkWebReloadAllowedDomains")
public func tlkWebReloadAllowedDomains(_ store: WKWebsiteDataStore) {
    if let reload = tlkReinitializeAppBoundDomains {
        reload(Unmanaged.passUnretained(store).toOpaque())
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
