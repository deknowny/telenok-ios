import Foundation
import ObjectiveC

// UIKitRuntimeUtils in Swift, file by file (as AsyncDisplayKit in group 13, OD-352): the method exchange the UIKit
// hooks install, Foundation and the Objective-C runtime only, so it is host-tested on the Mac
// (UIKitRuntimeUtilsRuntimeTests). Same steps as the private TlkRuntime.h (gone with the last Objective-C file), which
// replaced the stock RuntimeUtils class of ObjCRuntimeUtils
// (submodules/ObjCRuntimeUtils/Source/ObjCRuntimeUtils/RuntimeUtils.m@42591cffda).

public enum TlkRuntime {
    /// Makes `currentSelector` run `newSelector`'s implementation and `newSelector` run the original one.
    ///
    /// When `targetClass` only inherits `currentSelector`, the new implementation is added to `targetClass` itself and
    /// `newSelector` gets the inherited one, so the superclass and its other subclasses keep theirs. Either selector
    /// missing — nothing changes.
    public static func swizzleInstanceMethod(_ targetClass: AnyClass, _ currentSelector: Selector, _ newSelector: Selector) {
        guard let origMethod = class_getInstanceMethod(targetClass, currentSelector), let newMethod = class_getInstanceMethod(targetClass, newSelector) else {
            return
        }
        if class_addMethod(targetClass, currentSelector, method_getImplementation(newMethod), method_getTypeEncoding(newMethod)) {
            class_replaceMethod(targetClass, newSelector, method_getImplementation(origMethod), method_getTypeEncoding(origMethod))
        } else {
            method_exchangeImplementations(origMethod, newMethod)
        }
    }
}
