import Foundation
import UIKit
import ObjectiveC
import UIKitRuntimeUtilsRuntime

// UIBarButtonItem (Proxy) in Swift: the custom node, back-button look, own pill, Duo row placement, custom action and
// the title/enabled listeners the navigation bar keeps its buttons in sync with (hooks on -setTitle: / -setEnabled:).
// The Objective-C header UIBarButtonItem+Proxy.h stays the API (Display, the navigation bar, TabBar); these @objc
// members implement it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIBarButtonItem+Proxy.m@42591cffda (the
// customNodeObject typing from uniq 8cc386366f).

private enum TlkBarButtonItemKeys {
    static let setEnabledListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setTitleListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let customDisplayNode = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let backButtonAppearance = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let customAction = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let requiresOwnSection = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let staysInRow = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static var installed = false
}

private typealias TlkSetTitleListener = (String?) -> Void
private typealias TlkSetEnabledListener = (Bool) -> Void

private final class TlkCustomActionBox {
    let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }
}

extension UIBarButtonItem {
    static func tlkInstallProxyHooks() {
        if TlkBarButtonItemKeys.installed {
            return
        }
        TlkBarButtonItemKeys.installed = true
        // -setEnabled: and -setTitle: are UIBarItem's: the exchange adds the hooks to UIBarButtonItem itself.
        TlkRuntime.swizzleInstanceMethod(UIBarButtonItem.self, NSSelectorFromString("setEnabled:"), #selector(UIBarButtonItem.tlkProxySetEnabled(_:)))
        TlkRuntime.swizzleInstanceMethod(UIBarButtonItem.self, NSSelectorFromString("setTitle:"), #selector(UIBarButtonItem.tlkProxySetTitle(_:)))
    }

    @objc(initKcf3b2432:)
    convenience init(tlkCustomNodeObject customNodeObject: NSObject?) {
        self.init()
        objc_setAssociatedObject(self, TlkBarButtonItemKeys.customDisplayNode, customNodeObject, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc(initWithBackButtonAppearanceWithTitle:target:action:)
    convenience init(tlkBackButtonAppearanceWithTitle title: String?, target: Any?, action: Selector?) {
        self.init(title: title, style: .plain, target: target, action: action)
        objc_setAssociatedObject(self, TlkBarButtonItemKeys.backButtonAppearance, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc(customNodeObject)
    var tlkCustomNodeObject: NSObject? {
        return objc_getAssociatedObject(self, TlkBarButtonItemKeys.customDisplayNode) as? NSObject
    }

    @objc(backButtonAppearance)
    var tlkBackButtonAppearance: Bool {
        return (objc_getAssociatedObject(self, TlkBarButtonItemKeys.backButtonAppearance) as? NSNumber)?.boolValue ?? false
    }

    @objc(requiresOwnSection)
    var tlkRequiresOwnSection: Bool {
        get {
            return (objc_getAssociatedObject(self, TlkBarButtonItemKeys.requiresOwnSection) as? NSNumber)?.boolValue ?? false
        }
        set {
            objc_setAssociatedObject(self, TlkBarButtonItemKeys.requiresOwnSection, NSNumber(value: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(staysInRow)
    var tlkStaysInRow: Bool {
        get {
            return (objc_getAssociatedObject(self, TlkBarButtonItemKeys.staysInRow) as? NSNumber)?.boolValue ?? false
        }
        set {
            objc_setAssociatedObject(self, TlkBarButtonItemKeys.staysInRow, NSNumber(value: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(setCustomAction:)
    func tlkSetCustomAction(_ customAction: (() -> Void)?) {
        objc_setAssociatedObject(self, TlkBarButtonItemKeys.customAction, customAction.map(TlkCustomActionBox.init), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    // The original -setEnabled: after the exchange.
    @objc(_c1e56039_setEnabled:)
    dynamic func tlkProxySetEnabled(_ enabled: Bool) {
        self.tlkProxySetEnabled(enabled)
        (objc_getAssociatedObject(self, TlkBarButtonItemKeys.setEnabledListenerBag) as? TlkBag<TlkSetEnabledListener>)?.enumerate { listener in
            listener(enabled)
        }
    }

    // The original -setTitle: after the exchange.
    @objc(_c1e56039_setTitle:)
    dynamic func tlkProxySetTitle(_ title: String?) {
        self.tlkProxySetTitle(title)
        (objc_getAssociatedObject(self, TlkBarButtonItemKeys.setTitleListenerBag) as? TlkBag<TlkSetTitleListener>)?.enumerate { listener in
            listener(title)
        }
    }

    @objc(k8abf4743)
    func tlkPerformActionOnTarget() {
        if let box = objc_getAssociatedObject(self, TlkBarButtonItemKeys.customAction) as? TlkCustomActionBox {
            box.action()
            return
        }
        guard let target = self.target, let action = self.action else {
            return
        }
        _ = (target as AnyObject).perform(action)
    }

    @objc(keeea0a9c:)
    func tlkAddSetTitleListener(_ listener: @escaping (String?) -> Void) -> Int {
        let bag: TlkBag<TlkSetTitleListener>
        if let current = objc_getAssociatedObject(self, TlkBarButtonItemKeys.setTitleListenerBag) as? TlkBag<TlkSetTitleListener> {
            bag = current
        } else {
            bag = TlkBag<TlkSetTitleListener>()
            objc_setAssociatedObject(self, TlkBarButtonItemKeys.setTitleListenerBag, bag, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        return bag.add(listener)
    }

    @objc(k50f6855a:)
    func tlkRemoveSetTitleListener(_ key: Int) {
        (objc_getAssociatedObject(self, TlkBarButtonItemKeys.setTitleListenerBag) as? TlkBag<TlkSetTitleListener>)?.remove(key)
    }

    @objc(ke0ac081e:)
    func tlkAddSetEnabledListener(_ listener: @escaping (Bool) -> Void) -> Int {
        let bag: TlkBag<TlkSetEnabledListener>
        if let current = objc_getAssociatedObject(self, TlkBarButtonItemKeys.setEnabledListenerBag) as? TlkBag<TlkSetEnabledListener> {
            bag = current
        } else {
            bag = TlkBag<TlkSetEnabledListener>()
            objc_setAssociatedObject(self, TlkBarButtonItemKeys.setEnabledListenerBag, bag, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        return bag.add(listener)
    }

    @objc(ke26580b4:)
    func tlkRemoveSetEnabledListener(_ key: Int) {
        (objc_getAssociatedObject(self, TlkBarButtonItemKeys.setEnabledListenerBag) as? TlkBag<TlkSetEnabledListener>)?.remove(key)
    }
}
