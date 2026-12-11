import Foundation
import UIKit
import QuartzCore
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): a node deallocated off the main thread hands its UIKit/Core Animation
// ivars to the main run loop, which releases them there. TKDisplayNode's -dealloc calls
// -scheduleIvarsForMainThreadDeallocation (declared in Source/ASMainThreadDeallocation.h).
// Replaced: submodules/AsyncDisplayKit/Source/ASMainThreadDeallocation.mm at telenok-main 42591cffda.

// The stock's main-thread queue: strong, ten objects per run loop turn, no handler (the queue only releases them).
private let asdkMainThreadDeallocationQueue = TKRRunLoopQueue(runLoop: CFRunLoopGetMain(), retainObjects: true, batchSize: 10, handler: nil)

// The stock's limit of collected ivars per class tree.
private let asdkMaxMainDeallocationIvarsPerClassTree = 64

// Per class: the ivars of it and its superclasses up to NSObject that may need main-thread deallocation.
private final class ASDKIvarCache: @unchecked Sendable {
    let lock = NSLock()
    var ivars: [ObjectIdentifier: [Ivar]] = [:]
}

private let asdkIvarCache = ASDKIvarCache()

// +needsMainThreadDeallocation of a class: the NSObject category below and its overrides; a class outside NSObject's
// tree (NSProxy, which proxies hold weakly and the stock answered NO for) does not.
private func asdkClassNeedsMainThreadDeallocation(_ cls: AnyClass) -> Bool {
    guard let objectClass = cls as? NSObject.Type else {
        return false
    }
    return objectClass.asdkNeedsMainThreadDeallocation
}

private func asdkIvarsThatMayNeedMainDeallocation(_ cls: AnyClass) -> [Ivar] {
    let key = ObjectIdentifier(cls)
    asdkIvarCache.lock.lock()
    if let cached = asdkIvarCache.ivars[key] {
        asdkIvarCache.lock.unlock()
        return cached
    }
    asdkIvarCache.lock.unlock()

    var result: [Ivar] = []
    // The superclass's first.
    if let superclass = class_getSuperclass(cls), superclass !== NSObject.self {
        result.append(contentsOf: asdkIvarsThatMayNeedMainDeallocation(superclass))
    }

    // Then this class's own. Weak ivars cannot be told apart (the ivar layout is private), so they are included too.
    var count: UInt32 = 0
    if let allIvars = class_copyIvarList(cls, &count) {
        for i in 0 ..< Int(count) {
            let ivar = allIvars[i]
            guard let type = ivar_getTypeEncoding(ivar) else {
                continue
            }
            if strcmp(type, "@") == 0 {
                // An untyped `id` is kept just in case.
                result.append(ivar)
            } else if let ivarClass = asdkGetClassFromType(type), asdkClassNeedsMainThreadDeallocation(ivarClass) {
                result.append(ivar)
            }
        }
        free(allIvars)
    }
    assert(result.count < asdkMaxMainDeallocationIvarsPerClassTree, "More than \(asdkMaxMainDeallocationIvarsPerClassTree) dealloc2main ivars are not supported. Count: \(result.count)")

    asdkIvarCache.lock.lock()
    asdkIvarCache.ivars[key] = result
    asdkIvarCache.lock.unlock()
    return result
}

/// TKDisplayNode's own view and layer (Swift stored properties, which the ivar walk below does not see): the
/// reference lets go and the object goes to the same main-thread queue, as the stock's walk did with `_view`/`_layer`.
public func asdkHandOffToMainThreadDeallocation(_ object: inout AnyObject?) {
    asdkMainThreadDeallocationQueue.enqueueAndClear(&object)
}

extension NSObject {
    // Called from -dealloc: off the main thread, every ivar holding an object that needs main-thread deallocation is
    // cleared and its object handed to the main run loop. On the main thread it does nothing.
    @objc(scheduleIvarsForMainThreadDeallocation)
    public func asdkScheduleIvarsForMainThreadDeallocation() {
        if Thread.isMainThread {
            return
        }
        let ivars = asdkIvarsThatMayNeedMainDeallocation(type(of: self))
        for ivar in ivars {
            guard let raw = object_getIvar(self, ivar) else {
                continue
            }
            let object = raw as AnyObject
            guard let valueClass = object_getClass(object) else {
                continue
            }
            if asdkClassNeedsMainThreadDeallocation(valueClass) {
                // The ivar lets go before the queue takes the object, so the ivar never outlives the queue's hold.
                object_setIvar(self, ivar, nil)
                var value: AnyObject? = object
                asdkMainThreadDeallocationQueue.enqueueAndClear(&value)
            }
        }
    }

    // YES for classes named AV*, UI* or CA*; overridden below for the common exceptions (the stock's category).
    @objc(needsMainThreadDeallocation)
    open class var asdkNeedsMainThreadDeallocation: Bool {
        let name = class_getName(self)
        if strncmp(name, "AV", 2) == 0 || strncmp(name, "UI", 2) == 0 || strncmp(name, "CA", 2) == 0 {
            return true
        }
        return false
    }
}

extension CALayer {
    @objc(needsMainThreadDeallocation)
    override open class var asdkNeedsMainThreadDeallocation: Bool {
        return true
    }
}

extension UIColor {
    @objc(needsMainThreadDeallocation)
    override open class var asdkNeedsMainThreadDeallocation: Bool {
        return false
    }
}

extension UIGestureRecognizer {
    @objc(needsMainThreadDeallocation)
    override open class var asdkNeedsMainThreadDeallocation: Bool {
        return true
    }
}

extension UIImage {
    @objc(needsMainThreadDeallocation)
    override open class var asdkNeedsMainThreadDeallocation: Bool {
        return false
    }
}

extension UIResponder {
    @objc(needsMainThreadDeallocation)
    override open class var asdkNeedsMainThreadDeallocation: Bool {
        return true
    }
}
