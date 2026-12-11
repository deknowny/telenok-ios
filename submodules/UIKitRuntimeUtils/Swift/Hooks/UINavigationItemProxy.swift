import Foundation
import UIKit
import ObjectiveC
import UIKitRuntimeUtilsRuntime

// UINavigationItem (Proxy) and UITabBarItem (Proxy) in Swift: the item's changes reach the navigation bar and the tab
// bar through listeners (hooks on the UIKit setters), a source item mirrors itself into a target item, the
// navigation item's own badge and the tab item's animation name/offset/scale and ring selection. The Objective-C
// header UINavigationItem+Proxy.h stays the API (Display's NavigationBar, TabBarNode, ViewController); these @objc
// members implement it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UINavigationItem+Proxy.m@42591cffda.

private enum TlkNavigationItemKeys {
    static let sourceItem = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let targetItem = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setTitleListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setImageListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setSelectedImageListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setTitleViewListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setLeftBarButtonItemListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setRightBarButtonItemListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setMultipleRightBarButtonItemsListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setBackBarButtonItemListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let setBadgeListenerBag = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let badge = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let animationName = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let animationOffset = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let animationScale = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static let ringSelection = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    static var installed = false
}

private typealias TlkItemSetTitleListener = (String?, Bool) -> Void
private typealias TlkItemSetTitleViewListener = (UIView?) -> Void
private typealias TlkItemSetImageListener = (UIImage?) -> Void
private typealias TlkItemSetBarButtonItemListener = (UIBarButtonItem?, UIBarButtonItem?, Bool) -> Void
private typealias TlkItemSetMultipleBarButtonItemsListener = ([UIBarButtonItem]?, Bool) -> Void
private typealias TlkItemSetBadgeListener = (String?) -> Void

/// The listener list under `key`, made on the first add (the stock made the bag lazily the same way).
private func tlkListenerBag<Listener>(_ object: AnyObject, _ key: UnsafeMutableRawPointer) -> TlkBag<Listener> {
    if let current = objc_getAssociatedObject(object, key) as? TlkBag<Listener> {
        return current
    }
    let bag = TlkBag<Listener>()
    objc_setAssociatedObject(object, key, bag, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return bag
}

private func tlkExistingListenerBag<Listener>(_ object: AnyObject, _ key: UnsafeMutableRawPointer) -> TlkBag<Listener>? {
    return objc_getAssociatedObject(object, key) as? TlkBag<Listener>
}

extension UINavigationItem {
    static func tlkInstallProxyHooks() {
        if TlkNavigationItemKeys.installed {
            return
        }
        TlkNavigationItemKeys.installed = true
        let cls: AnyClass = UINavigationItem.self
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setTitle:"), #selector(UINavigationItem.tlkProxySetTitle(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setTitleView:"), #selector(UINavigationItem.tlkProxySetTitleView(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString(tlkLit("m65v4o3fqs3nexcn4fyp4el7k4khn2y5a4")), #selector(UINavigationItem.tlkProxySetLeftBarButtonItem(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setLeftBarButtonItem:animated:"), #selector(UINavigationItem.tlkProxySetLeftBarButtonItem(_:animated:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString(tlkLit("pbiwyldyc6lzc7arvas5amf6cbo4n2rlwrsq")), #selector(UINavigationItem.tlkProxySetRightBarButtonItem(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setRightBarButtonItem:animated:"), #selector(UINavigationItem.tlkProxySetRightBarButtonItem(_:animated:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString(tlkLit("bvoemeqwk44xaa2hjqezd6p2mx4o56eoqdqtu")), #selector(UINavigationItem.tlkProxySetRightBarButtonItems(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setRightBarButtonItems:animated:"), #selector(UINavigationItem.tlkProxySetRightBarButtonItems(_:animated:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString(tlkLit("m65v4nlbqgu5excn4fyp4el7k4khn2y5a4")), #selector(UINavigationItem.tlkProxySetBackBarButtonItem(_:)))
    }

    private var tlkTargetItem: UINavigationItem? {
        return objc_getAssociatedObject(self, TlkNavigationItemKeys.targetItem) as? UINavigationItem
    }

    // The original -setTitle: after the exchange.
    @objc(_ac91f40f_setTitle:)
    dynamic func tlkProxySetTitle(_ title: String?) {
        self.tlkProxySetTitle(title)
        if let targetItem = self.tlkTargetItem {
            targetItem.title = title
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>?)?.enumerate { listener in
                listener(title, false)
            }
        }
    }

    @objc(setTitle:animated:)
    func tlkSetTitle(_ title: String?, animated: Bool) {
        // The original -setTitle: (the hook's selector after the exchange), so the listeners hear `animated`.
        self.tlkProxySetTitle(title)
        if let targetItem = self.tlkTargetItem {
            targetItem.title = title
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>?)?.enumerate { listener in
                listener(title, animated)
            }
        }
    }

    // The original -setTitleView: after the exchange.
    @objc(_ac91f40f_setTitleView:)
    dynamic func tlkProxySetTitleView(_ titleView: UIView?) {
        self.tlkProxySetTitleView(titleView)
        if let targetItem = self.tlkTargetItem {
            targetItem.titleView = titleView
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleViewListenerBag) as TlkBag<TlkItemSetTitleViewListener>?)?.enumerate { listener in
                listener(titleView)
            }
        }
    }

    // Replaces -setLeftBarButtonItem: (the original stays under this selector, unused): goes through the animated
    // setter's hook, as the stock did.
    @objc(_ac91f40f_setLeftBarButtonItem:)
    dynamic func tlkProxySetLeftBarButtonItem(_ item: UIBarButtonItem?) {
        self.setLeftBarButton(item, animated: false)
    }

    // The original -setLeftBarButtonItem:animated: after the exchange.
    @objc(_ac91f40f_setLeftBarButtonItem:animated:)
    dynamic func tlkProxySetLeftBarButtonItem(_ item: UIBarButtonItem?, animated: Bool) {
        let previousItem = self.leftBarButtonItem
        self.tlkProxySetLeftBarButtonItem(item, animated: animated)
        if let targetItem = self.tlkTargetItem {
            targetItem.setLeftBarButton(item, animated: animated)
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setLeftBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.enumerate { listener in
                listener(previousItem, item, animated)
            }
        }
    }

    // Replaces -setRightBarButtonItem:, as the left one.
    @objc(_ac91f40f_setRightBarButtonItem:)
    dynamic func tlkProxySetRightBarButtonItem(_ item: UIBarButtonItem?) {
        self.setRightBarButton(item, animated: false)
    }

    // The original -setRightBarButtonItem:animated: after the exchange.
    @objc(_ac91f40f_setRightBarButtonItem:animated:)
    dynamic func tlkProxySetRightBarButtonItem(_ item: UIBarButtonItem?, animated: Bool) {
        let previousItem = self.rightBarButtonItem
        self.tlkProxySetRightBarButtonItem(item, animated: animated)
        if let targetItem = self.tlkTargetItem {
            targetItem.setRightBarButton(item, animated: animated)
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setRightBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.enumerate { listener in
                listener(previousItem, item, animated)
            }
        }
    }

    // Replaces -setRightBarButtonItems:, as the single one.
    @objc(_ac91f40f_setRightBarButtonItems:)
    dynamic func tlkProxySetRightBarButtonItems(_ items: [UIBarButtonItem]?) {
        self.setRightBarButtonItems(items, animated: false)
    }

    // The original -setRightBarButtonItems:animated: after the exchange.
    @objc(_ac91f40f_setRightBarButtonItems:animated:)
    dynamic func tlkProxySetRightBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        self.tlkProxySetRightBarButtonItems(items, animated: animated)
        if let targetItem = self.tlkTargetItem {
            targetItem.setRightBarButtonItems(items, animated: animated)
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setMultipleRightBarButtonItemsListenerBag) as TlkBag<TlkItemSetMultipleBarButtonItemsListener>?)?.enumerate { listener in
                listener(items, animated)
            }
        }
    }

    // The original -setBackBarButtonItem: after the exchange.
    @objc(_ac91f40f_setBackBarButtonItem:)
    dynamic func tlkProxySetBackBarButtonItem(_ item: UIBarButtonItem?) {
        let previousItem = self.backBarButtonItem
        self.tlkProxySetBackBarButtonItem(item)
        if let targetItem = self.tlkTargetItem {
            targetItem.backBarButtonItem = item
        } else {
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBackBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.enumerate { listener in
                listener(previousItem, item, false)
            }
        }
    }

    @objc(k19c26d32:)
    func tlkSetTargetItem(_ targetItem: UINavigationItem?) {
        guard let targetItem else {
            // The stock's messages to a nil target were no-ops: only the own link is dropped.
            objc_setAssociatedObject(self, TlkNavigationItemKeys.targetItem, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return
        }
        // The target's previous source stops mirroring into it.
        if let previousSourceItem = TlkWeakBox.value(of: objc_getAssociatedObject(targetItem, TlkNavigationItemKeys.sourceItem)) {
            objc_setAssociatedObject(previousSourceItem, TlkNavigationItemKeys.targetItem, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }

        objc_setAssociatedObject(self, TlkNavigationItemKeys.targetItem, targetItem, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(targetItem, TlkNavigationItemKeys.sourceItem, TlkWeakBox(self), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        if TlkTargetItemSync.titleNeedsCopy(target: targetItem.title, source: self.title) {
            targetItem.title = self.title
        }
        if targetItem.titleView !== self.titleView {
            targetItem.titleView = self.titleView
        }
        if targetItem.leftBarButtonItem !== self.leftBarButtonItem {
            targetItem.leftBarButtonItem = self.leftBarButtonItem
        }
        if targetItem.rightBarButtonItem !== self.rightBarButtonItem {
            targetItem.rightBarButtonItem = self.rightBarButtonItem
        }
        if targetItem.backBarButtonItem !== self.backBarButtonItem {
            targetItem.backBarButtonItem = self.backBarButtonItem
        }
    }

    @objc(k865ec54e)
    func tlkHasTargetItem() -> Bool {
        return objc_getAssociatedObject(self, TlkNavigationItemKeys.targetItem) != nil
    }

    @objc(keeea0a9c:)
    func tlkAddSetTitleListener(_ listener: @escaping (String?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>).add(listener)
    }

    @objc(k50f6855a:)
    func tlkRemoveSetTitleListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>?)?.remove(key)
    }

    @objc(kb126c2bf:)
    func tlkAddSetTitleViewListener(_ listener: @escaping (UIView?) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setTitleViewListenerBag) as TlkBag<TlkItemSetTitleViewListener>).add(listener)
    }

    @objc(k26b49d02:)
    func tlkRemoveSetTitleViewListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleViewListenerBag) as TlkBag<TlkItemSetTitleViewListener>?)?.remove(key)
    }

    @objc(kb17cf0a7:)
    func tlkAddSetLeftBarButtonItemListener(_ listener: @escaping (UIBarButtonItem?, UIBarButtonItem?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setLeftBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>).add(listener)
    }

    @objc(k23dd0afe:)
    func tlkRemoveSetLeftBarButtonItemListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setLeftBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.remove(key)
    }

    @objc(k4256b396:)
    func tlkAddSetRightBarButtonItemListener(_ listener: @escaping (UIBarButtonItem?, UIBarButtonItem?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setRightBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>).add(listener)
    }

    @objc(k9100beea:)
    func tlkRemoveSetRightBarButtonItemListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setRightBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.remove(key)
    }

    @objc(kd2fa3b13:)
    func tlkAddSetMultipleRightBarButtonItemsListener(_ listener: @escaping ([UIBarButtonItem]?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setMultipleRightBarButtonItemsListenerBag) as TlkBag<TlkItemSetMultipleBarButtonItemsListener>).add(listener)
    }

    @objc(kb8207b5d:)
    func tlkRemoveSetMultipleRightBarButtonItemsListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setMultipleRightBarButtonItemsListenerBag) as TlkBag<TlkItemSetMultipleBarButtonItemsListener>?)?.remove(key)
    }

    @objc(k35d13495:)
    func tlkAddSetBackBarButtonItemListener(_ listener: @escaping (UIBarButtonItem?, UIBarButtonItem?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setBackBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>).add(listener)
    }

    @objc(kbe0ab82b:)
    func tlkRemoveSetBackBarButtonItemListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBackBarButtonItemListenerBag) as TlkBag<TlkItemSetBarButtonItemListener>?)?.remove(key)
    }

    @objc(k470f69d6:)
    func tlkAddSetBadgeListener(_ listener: @escaping (String?) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>).add(listener)
    }

    @objc(k8139f42e:)
    func tlkRemoveSetBadgeListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>?)?.remove(key)
    }

    @objc(badge)
    var tlkBadge: String? {
        get {
            return objc_getAssociatedObject(self, TlkNavigationItemKeys.badge) as? String
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationItemKeys.badge, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>?)?.enumerate { listener in
                listener(newValue)
            }
        }
    }
}

extension UITabBarItem {
    static func tlkInstallProxyHooks() {
        if TlkTabBarItemHooks.installed {
            return
        }
        TlkTabBarItemHooks.installed = true
        // -setBadgeValue: is UITabBarItem's; -setTitle: and -setImage: are UIBarItem's (added to UITabBarItem itself by
        // the exchange); -setSelectedImage: is UITabBarItem's.
        let cls: AnyClass = UITabBarItem.self
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setBadgeValue:"), #selector(UITabBarItem.tlkProxySetBadgeValue(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setTitle:"), #selector(UITabBarItem.tlkProxySetTitle(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString("setImage:"), #selector(UITabBarItem.tlkProxySetImage(_:)))
        TlkRuntime.swizzleInstanceMethod(cls, NSSelectorFromString(tlkLit("tvfzu6vcs7qudnpu3ribqdfwfu7q")), #selector(UITabBarItem.tlkProxySetSelectedImage(_:)))
    }

    // The original -setBadgeValue: after the exchange.
    @objc(_ac91f40f_setBadgeValue:)
    dynamic func tlkProxySetBadgeValue(_ value: String?) {
        self.tlkProxySetBadgeValue(value)
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>?)?.enumerate { listener in
            listener(value)
        }
    }

    // The original -setTitle: after the exchange.
    @objc(_ac91f40f_setTitle:)
    dynamic func tlkProxySetTitle(_ value: String?) {
        self.tlkProxySetTitle(value)
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>?)?.enumerate { listener in
            listener(value, false)
        }
    }

    // The original -setImage: after the exchange.
    @objc(_ac91f40f_setImage:)
    dynamic func tlkProxySetImage(_ value: UIImage?) {
        self.tlkProxySetImage(value)
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setImageListenerBag) as TlkBag<TlkItemSetImageListener>?)?.enumerate { listener in
            listener(value)
        }
    }

    // The original -setSelectedImage: after the exchange.
    @objc(_ac91f40f_setSelectedImage:)
    dynamic func tlkProxySetSelectedImage(_ value: UIImage?) {
        self.tlkProxySetSelectedImage(value)
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setSelectedImageListenerBag) as TlkBag<TlkItemSetImageListener>?)?.enumerate { listener in
            listener(value)
        }
    }

    @objc(k8139f42e:)
    func tlkRemoveSetBadgeListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>?)?.remove(key)
    }

    @objc(keeea0a9c:)
    func tlkAddSetTitleListener(_ listener: @escaping (String?, Bool) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>).add(listener)
    }

    @objc(k50f6855a:)
    func tlkRemoveSetTitleListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setTitleListenerBag) as TlkBag<TlkItemSetTitleListener>?)?.remove(key)
    }

    @objc(k86a99ebf:)
    func tlkAddSetImageListener(_ listener: @escaping (UIImage?) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setImageListenerBag) as TlkBag<TlkItemSetImageListener>).add(listener)
    }

    @objc(kb44a9563:)
    func tlkRemoveSetImageListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setImageListenerBag) as TlkBag<TlkItemSetImageListener>?)?.remove(key)
    }

    @objc(k19124510:)
    func tlkAddSetSelectedImageListener(_ listener: @escaping (UIImage?) -> Void) -> Int {
        return (tlkListenerBag(self, TlkNavigationItemKeys.setSelectedImageListenerBag) as TlkBag<TlkItemSetImageListener>).add(listener)
    }

    @objc(kdad85bc8:)
    func tlkRemoveSetSelectedImageListener(_ key: Int) {
        (tlkExistingListenerBag(self, TlkNavigationItemKeys.setSelectedImageListenerBag) as TlkBag<TlkItemSetImageListener>?)?.remove(key)
    }

    @objc(animationName)
    var tlkAnimationName: String? {
        get {
            return objc_getAssociatedObject(self, TlkNavigationItemKeys.animationName) as? String
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationItemKeys.animationName, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    // Unset — .zero, as the stock's message to a nil NSValue.
    @objc(animationOffset)
    var tlkAnimationOffset: CGPoint {
        get {
            return (objc_getAssociatedObject(self, TlkNavigationItemKeys.animationOffset) as? NSValue)?.cgPointValue ?? .zero
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationItemKeys.animationOffset, NSValue(cgPoint: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    // Unset — 0, as the stock's message to a nil NSNumber.
    @objc(animationScale)
    var tlkAnimationScale: CGFloat {
        get {
            return CGFloat((objc_getAssociatedObject(self, TlkNavigationItemKeys.animationScale) as? NSNumber)?.doubleValue ?? 0.0)
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationItemKeys.animationScale, NSNumber(value: Double(newValue)), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    @objc(ringSelection)
    var tlkRingSelection: Bool {
        get {
            return (objc_getAssociatedObject(self, TlkNavigationItemKeys.ringSelection) as? NSNumber)?.boolValue ?? false
        }
        set {
            objc_setAssociatedObject(self, TlkNavigationItemKeys.ringSelection, NSNumber(value: newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

private enum TlkTabBarItemHooks {
    static var installed = false
}

@_cdecl("UITabBarItem_addSetBadgeListener")
public func tlkTabBarItemAddSetBadgeListener(_ item: UITabBarItem, _ listener: @escaping @convention(block) (String?) -> Void) -> Int {
    return (tlkListenerBag(item, TlkNavigationItemKeys.setBadgeListenerBag) as TlkBag<TlkItemSetBadgeListener>).add({ value in
        listener(value)
    })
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
