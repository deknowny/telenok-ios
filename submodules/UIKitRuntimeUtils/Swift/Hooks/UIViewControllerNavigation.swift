import Foundation
import UIKit
import ObjectiveC
import UIKitRuntimeUtilsRuntime

// UIViewController (Navigation), UIApplication (Additions), UIView (Navigation), UIScrollView (FrameRateRangeOverride)
// and the small hooks of UIViewController+Navigation.m in Swift. The Objective-C header UIViewController+Navigation.h
// stays the API (Display, the screens); these @objc members and @_cdecl functions implement it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIViewController+Navigation.m@42591cffda — without
// what nothing calls (in uniq2; telenok-main called state_setNeedsStatusBarAppearanceUpdate only from LegacyUI, which
// is gone): -state_setNeedsStatusBarAppearanceUpdate: and its
// -setNeedsStatusBarAppearanceUpdate hook, -internalSetStatusBarStyle:animated:, -internalSetStatusBarHidden:animation:,
// -input_setInputAccessoryHeightProvider:/-input_getInputAccessoryHeight, snapshotViewByDrawingInContext; the
// pass-through hooks on -[UIWindow initWithFrame:] and -presentViewController:animated:completion:; the never-installed
// UIKeyboardImpl_65087dc8 / UIInputWindowController_65087dc8 classes.

private enum TlkNavigationKeys {
    static let ignoreAppearanceMethodInvocations = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let navigationController = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let presentingController = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let dismissStandIn = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let hintWillBePresentedInPreviewingContext = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let disablesInteractiveTransitionGestureRecognizer = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let disablesInteractiveKeyboardGestureRecognizer = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let disablesInteractiveTransitionGestureRecognizerNow = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let disablesInteractiveModalDismiss = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let disableAutomaticKeyboardHandling = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let interactiveTransitionGestureRecognizerTest = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let forceFullRefreshRate = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static var installed = false
}

private func tlkAssociatedBool(_ object: AnyObject, _ key: UnsafeMutableRawPointer) -> Bool {
    return (objc_getAssociatedObject(object, key) as? NSNumber)?.boolValue ?? false
}

private func tlkSetAssociatedBool(_ object: AnyObject, _ key: UnsafeMutableRawPointer, _ value: Bool) {
    objc_setAssociatedObject(object, key, NSNumber(value: value), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
}

private final class TlkClosureBox<T> {
    let value: T

    init(_ value: T) {
        self.value = value
    }
}

/// What `presentingViewController` answers for a controller shown by our own presentation contexts: asking it to
/// dismiss runs the context's dismiss block. It keeps the context's root controller alive while it is attached.
private final class TlkDismissStandIn: UIViewController {
    var onDismiss: (() -> Void)?
    var heldRoot: UIViewController?

    override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if let onDismiss = self.onDismiss {
            onDismiss()
        }
        if let completion {
            completion()
        }
    }
}

/// Installs the hooks of UIViewController+Navigation.m, once, at the moment its +load did.
func tlkInstallNavigationHooks() {
    if TlkNavigationKeys.installed {
        return
    }
    TlkNavigationKeys.installed = true
    let vc: AnyClass = UIViewController.self
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString("viewWillAppear:"), #selector(UIViewController.tlkNavigationViewWillAppear(_:)))
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString("viewDidAppear:"), #selector(UIViewController.tlkNavigationViewDidAppear(_:)))
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString(tlkLit("vppavmq5vcw4ofaqvhi4nsrrcakue")), #selector(UIViewController.tlkNavigationViewWillDisappear(_:)))
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString(tlkLit("tbdywxudslqgnkhc3fuqkcfqhi7q")), #selector(UIViewController.tlkNavigationViewDidDisappear(_:)))
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString(tlkLit("ghnksygqwpjatqeu4xe5g63bq7jwwm2l")), #selector(UIViewController.tlkNavigationNavigationController))
    TlkRuntime.swizzleInstanceMethod(vc, NSSelectorFromString(tlkLit("axepxwhb62b5jrizkoguzkuuwe5kccgfgmrpmta")), #selector(UIViewController.tlkNavigationPresentingViewController))

    if #available(iOS 16.0, *) {
    } else {
        TlkRuntime.swizzleInstanceMethod(CADisplayLink.self, NSSelectorFromString(tlkLit("526zdirhughf3nq2lirati5yuww2zisn56vto5hdxpta")), #selector(CADisplayLink.tlkSetPreferredFrameRateRange(_:)))
    }

    CALayer.tlkInstallSpringOverrideHook()

    TlkRuntime.swizzleInstanceMethod(UIFocusSystem.self, NSSelectorFromString(tlkLit("qkkjs5xtcimq7fyxplpfeppzrud2xwq")), #selector(UIFocusSystem.tlkUpdateFocusIfNeeded))

    TlkRuntime.swizzleInstanceMethod(Bundle.self, NSSelectorFromString(tlkLit("6k5i7fzwwcxfpnrbkeqcbfnqvo6jplcx5ofs6upbu7ta")), #selector(Bundle.tlkObjectForInfoDictionaryKey(_:)))

    if #available(iOS 26.0, *) {
        tlkRegisterGlassOverrides()
    }
}

extension UIViewController {
    @objc(k05b20e1e:)
    func tlkSetHintWillBePresentedInPreviewingContext(_ value: Bool) {
        tlkSetAssociatedBool(self, TlkNavigationKeys.hintWillBePresentedInPreviewingContext, value)
    }

    @objc(k18eaedad)
    func tlkIsPresentedInPreviewingContext() -> Bool {
        return tlkAssociatedBool(self, TlkNavigationKeys.hintWillBePresentedInPreviewingContext)
    }

    @objc(keb484a14:)
    func tlkSetIgnoreAppearanceMethodInvocations(_ value: Bool) {
        tlkSetAssociatedBool(self, TlkNavigationKeys.ignoreAppearanceMethodInvocations, value)
    }

    @objc(k9bf41989)
    func tlkIgnoreAppearanceMethodInvocations() -> Bool {
        return tlkAssociatedBool(self, TlkNavigationKeys.ignoreAppearanceMethodInvocations)
    }

    // The originals of -viewWillAppear: … -viewDidDisappear: after the exchange: skipped while the controller ignores
    // appearance calls (the presentation contexts send them themselves).
    @objc(_65087dc8_viewWillAppear:)
    dynamic func tlkNavigationViewWillAppear(_ animated: Bool) {
        if !self.tlkIgnoreAppearanceMethodInvocations() {
            self.tlkNavigationViewWillAppear(animated)
        }
    }

    @objc(_65087dc8_viewDidAppear:)
    dynamic func tlkNavigationViewDidAppear(_ animated: Bool) {
        if !self.tlkIgnoreAppearanceMethodInvocations() {
            self.tlkNavigationViewDidAppear(animated)
        }
    }

    @objc(_65087dc8_viewWillDisappear:)
    dynamic func tlkNavigationViewWillDisappear(_ animated: Bool) {
        if !self.tlkIgnoreAppearanceMethodInvocations() {
            self.tlkNavigationViewWillDisappear(animated)
        }
    }

    @objc(_65087dc8_viewDidDisappear:)
    dynamic func tlkNavigationViewDidDisappear(_ animated: Bool) {
        if !self.tlkIgnoreAppearanceMethodInvocations() {
            self.tlkNavigationViewDidDisappear(animated)
        }
    }

    @objc(k626062ca:)
    func tlkNavigationSetNavigationController(_ navigationController: UINavigationController?) {
        objc_setAssociatedObject(self, TlkNavigationKeys.navigationController, TlkWeakBox(navigationController), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    // The original -navigationController after the exchange: UIKit's own, else the parent's, else the one our
    // NavigationController set (weakly).
    @objc(_65087dc8_navigationController)
    dynamic func tlkNavigationNavigationController() -> UINavigationController? {
        if let navigationController = self.tlkNavigationNavigationController() {
            return navigationController
        }
        if let navigationController = self.parent?.navigationController {
            return navigationController
        }
        return TlkWeakBox.value(of: objc_getAssociatedObject(self, TlkNavigationKeys.navigationController)) as? UINavigationController
    }

    // AttachmentController hands the attachment menu's presenter to the screen it shows (weakly, as the stock's
    // NSWeakReference did).
    @objc(k30b6c4d6:)
    func tlkNavigationSetPresentingViewController(_ presentingViewController: UIViewController?) {
        objc_setAssociatedObject(self, TlkNavigationKeys.presentingController, TlkWeakBox(presentingViewController), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc(k5acfbd10:rootController:)
    func tlkNavigationSetDismiss(_ dismiss: (() -> Void)?, rootController: UIViewController?) {
        let standIn = TlkDismissStandIn()
        standIn.onDismiss = dismiss
        standIn.heldRoot = rootController
        objc_setAssociatedObject(self, TlkNavigationKeys.dismissStandIn, standIn, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    // The original -presentingViewController after the exchange: the navigation controller's presenter, else the
    // controller set by -navigation_setPresentingViewController:, else the dismiss stand-in of our presentation
    // context, else UIKit's own (the stock's order).
    @objc(_65087dc8_presentingViewController)
    dynamic func tlkNavigationPresentingViewController() -> UIViewController? {
        if let presenting = self.navigationController?.presentingViewController {
            return presenting
        }
        if let presenting = TlkWeakBox.value(of: objc_getAssociatedObject(self, TlkNavigationKeys.presentingController)) as? UIViewController {
            return presenting
        }
        if let standIn = objc_getAssociatedObject(self, TlkNavigationKeys.dismissStandIn) as? UIViewController {
            return standIn
        }
        return self.tlkNavigationPresentingViewController()
    }
}

// The keyboard lives in a UIRemoteKeyboardWindow that belongs to an internal keyboard scene, so it is absent from
// UIWindowScene.windows and from UIApplication.windows (both filter internal windows since iOS 16). It is reached
// through the window scene's keyboard scene delegate.
//
// Do NOT go back to +[UIRemoteKeyboardWindow remoteKeyboardWindowForScreen:create:]: as of iOS 27 that method traps
// (`brk #0`) when the calling binary is linked against the iOS 27 SDK or newer. The path below has no such guard.
extension UIApplication {
    @objc(k3fbd276e)
    func tlkInternalGetKeyboard() -> UIWindow? {
        var foundScene: UIWindowScene?
        for scene in self.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else {
                continue
            }
            if windowScene.activationState == .foregroundActive {
                foundScene = windowScene
                break
            }
            if foundScene == nil {
                foundScene = windowScene
            }
        }
        return self.tlkInternalGetKeyboard(for: foundScene)
    }

    @objc(kd23232f9:)
    func tlkInternalGetKeyboard(for scene: UIWindowScene?) -> UIWindow? {
        guard let scene else {
            return nil
        }
        let sceneDelegateSelector = NSSelectorFromString(tlkLit("p65vgflpqoypi3s4yzv66ilvku4gl3yela"))
        guard scene.responds(to: sceneDelegateSelector), let keyboardSceneDelegate = scene.perform(sceneDelegateSelector)?.takeUnretainedValue() as? NSObject else {
            return nil
        }
        let windowSelector = NSSelectorFromString("keyboardWindow")
        guard keyboardSceneDelegate.responds(to: windowSelector) else {
            return nil
        }
        // nil until the keyboard has been created for this scene, and also whenever the keyboard UI is hosted out of
        // process — in that configuration there is no in-process keyboard window at all.
        return keyboardSceneDelegate.perform(windowSelector)?.takeUnretainedValue() as? UIWindow
    }
}

extension UIView {
    @objc(disablesInteractiveTransitionGestureRecognizer)
    var tlkDisablesInteractiveTransitionGestureRecognizer: Bool {
        get {
            return tlkAssociatedBool(self, TlkNavigationKeys.disablesInteractiveTransitionGestureRecognizer)
        }
        set {
            tlkSetAssociatedBool(self, TlkNavigationKeys.disablesInteractiveTransitionGestureRecognizer, newValue)
        }
    }

    @objc(disablesInteractiveKeyboardGestureRecognizer)
    var tlkDisablesInteractiveKeyboardGestureRecognizer: Bool {
        get {
            return tlkAssociatedBool(self, TlkNavigationKeys.disablesInteractiveKeyboardGestureRecognizer)
        }
        set {
            tlkSetAssociatedBool(self, TlkNavigationKeys.disablesInteractiveKeyboardGestureRecognizer, newValue)
        }
    }

    // The stock's getter answered "was it ever set" (the object, not its boolValue); every caller sets true only.
    @objc(disablesInteractiveModalDismiss)
    var tlkDisablesInteractiveModalDismiss: Bool {
        get {
            return tlkAssociatedBool(self, TlkNavigationKeys.disablesInteractiveModalDismiss)
        }
        set {
            tlkSetAssociatedBool(self, TlkNavigationKeys.disablesInteractiveModalDismiss, newValue)
        }
    }

    @objc(disablesInteractiveTransitionGestureRecognizerNow)
    var tlkDisablesInteractiveTransitionGestureRecognizerNow: (() -> Bool)? {
        get {
            return (objc_getAssociatedObject(self, TlkNavigationKeys.disablesInteractiveTransitionGestureRecognizerNow) as? TlkClosureBox<() -> Bool>)?.value
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationKeys.disablesInteractiveTransitionGestureRecognizerNow, newValue.map(TlkClosureBox.init), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(interactiveTransitionGestureRecognizerTest)
    var tlkInteractiveTransitionGestureRecognizerTest: ((CGPoint) -> Bool)? {
        get {
            return (objc_getAssociatedObject(self, TlkNavigationKeys.interactiveTransitionGestureRecognizerTest) as? TlkClosureBox<(CGPoint) -> Bool>)?.value
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationKeys.interactiveTransitionGestureRecognizerTest, newValue.map(TlkClosureBox.init), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    // UIResponderDisableAutomaticKeyboardHandling (NS_OPTIONS NSUInteger) as its raw value.
    @objc(disableAutomaticKeyboardHandling)
    var tlkDisableAutomaticKeyboardHandling: UInt {
        get {
            return (objc_getAssociatedObject(self, TlkNavigationKeys.disableAutomaticKeyboardHandling) as? NSNumber)?.uintValue ?? 0
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationKeys.disableAutomaticKeyboardHandling, NSNumber(value: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

extension UIScrollView {
    // Before iOS 16 the scroll view's heartbeat display link ran at 60 Hz on ProMotion screens: it is pinned to the
    // screen's maximum (and kept there by the CADisplayLink hook below).
    @objc(kc7b8f0f2)
    func tlkFixScrollDisplayLink() {
        if #available(iOS 16.0, *) {
            return
        }
        let heartbeatKey = "_" + "scrollHeartbeat"
        guard let displayLink = self.value(forKey: heartbeatKey) as? CADisplayLink else {
            return
        }
        if objc_getAssociatedObject(displayLink, TlkNavigationKeys.forceFullRefreshRate) == nil {
            objc_setAssociatedObject(displayLink, TlkNavigationKeys.forceFullRefreshRate, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            let maxFps = Float(UIScreen.main.maximumFramesPerSecond)
            if maxFps > 61.0 {
                displayLink.preferredFrameRateRange = CAFrameRateRange(minimum: maxFps, maximum: maxFps, preferred: maxFps)
            }
        }
    }
}

extension CADisplayLink {
    // The original -setPreferredFrameRateRange: after the exchange (iOS 15 only).
    @objc(_65087dc8_setPreferredFrameRateRange:)
    dynamic func tlkSetPreferredFrameRateRange(_ range: CAFrameRateRange) {
        var range = range
        if objc_getAssociatedObject(self, TlkNavigationKeys.forceFullRefreshRate) != nil {
            let maxFps = Float(UIScreen.main.maximumFramesPerSecond)
            if maxFps > 61.0 {
                range = CAFrameRateRange(minimum: maxFps, maximum: maxFps, preferred: maxFps)
            }
        }
        self.tlkSetPreferredFrameRateRange(range)
    }
}

extension UIFocusSystem {
    // Replaces -updateFocusIfNeeded (the stock's "TODO: Re-enable"): the focus engine is not run.
    @objc(_65087dc8_updateFocusIfNeeded)
    dynamic func tlkUpdateFocusIfNeeded() {
    }
}

extension Bundle {
    // The original -objectForInfoDictionaryKey: after the exchange: `WKAppBoundDomains` is the trusted list while it
    // is not empty, else Info.plist's.
    @objc(_65087dc8_objectForInfoDictionaryKey:)
    dynamic func tlkObjectForInfoDictionaryKey(_ key: NSString) -> Any? {
        if key.isEqual(to: tlkLit("xfs26wnxxhvvpl7v7r3bqdfyez3a")) {
            let result = TlkWebAllowedDomains.shared.sorted()
            if !result.isEmpty {
                return result
            }
        }
        return self.tlkObjectForInfoDictionaryKey(key)
    }
}

@_cdecl("applyKeyboardAutocorrection")
public func tlkApplyKeyboardAutocorrection(_ textView: UITextView) {
    let rangeCopy = textView.selectedRange
    var fakeRange = rangeCopy
    if fakeRange.location != 0 {
        fakeRange.location -= 1
    }
    textView.unmarkText()
    textView.selectedRange = fakeRange
    textView.selectedRange = rangeCopy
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
