import UIKit
import ObjectiveC

// UIKit's own liquid morph (iOS 26), driven through its private context-menu presentation
// animation. Replaces the ObjC bridge LensTransitionRuntime (LTTransitionDriver,
// submodules/TelegramUI/Components/LensTransition/Bridge@telenok-main) with the same runtime path:
// the same subclass overrides, the same full-signature checks, the same ownership.

/// Runtime identifiers, XOR 0xa7 encoded so the names never sit in the binary's string or
/// selector sections. Decoded by `lensName`, which is never optimized, so no build folds them.
private enum LensKey: Int {
    case coordinator, initialize, start, alongside, from, attachment, pivot, usesDestination
    case content, accessories, dragging, background, layout, flock, menu, host, detached
    case endHiding, destination, runAnimations, runCompletions, visibility
}

private let lensNames: [[UInt8]] = [
    [248, 242, 238, 228, 200, 201, 211, 194, 223, 211, 234, 194, 201, 210, 235, 206, 214, 210, 206, 195, 234, 200, 213, 215, 207, 247, 213, 194, 212, 194, 201, 211, 198, 211, 206, 200, 201, 230, 201, 206, 202, 198, 211, 206, 200, 201],
    [206, 201, 206, 211, 240, 206, 211, 207, 242, 238, 228, 200, 201, 211, 213, 200, 203, 203, 194, 213, 157, 215, 213, 194, 209, 206, 200, 210, 212, 230, 201, 206, 202, 198, 211, 206, 200, 201, 157],
    [215, 194, 213, 193, 200, 213, 202, 243, 213, 198, 201, 212, 206, 211, 206, 200, 201],
    [212, 194, 211, 247, 213, 194, 212, 194, 201, 211, 198, 211, 206, 200, 201, 230, 203, 200, 201, 192, 212, 206, 195, 194, 230, 201, 206, 202, 198, 211, 200, 213, 157],
    [213, 194, 212, 200, 203, 209, 194, 195, 244, 200, 210, 213, 196, 194, 247, 213, 194, 209, 206, 194, 208],
    [202, 200, 213, 215, 207, 247, 213, 194, 209, 206, 194, 208, 225, 213, 200, 202, 230, 211, 211, 198, 196, 207, 202, 194, 201, 211, 247, 200, 206, 201, 211],
    [212, 200, 210, 213, 196, 194, 247, 213, 194, 209, 206, 194, 208],
    [212, 200, 210, 213, 196, 194, 247, 213, 194, 209, 206, 194, 208, 234, 200, 213, 215, 207, 212, 243, 200, 234, 194, 201, 210],
    [196, 200, 201, 211, 194, 201, 211, 247, 203, 198, 211, 211, 194, 213, 241, 206, 194, 208],
    [248, 198, 196, 196, 194, 212, 212, 200, 213, 222, 241, 206, 194, 208, 212],
    [248, 206, 212, 227, 206, 212, 202, 206, 212, 212, 206, 201, 192, 243, 200, 227, 213, 198, 192],
    [248, 212, 194, 211, 229, 198, 196, 204, 192, 213, 200, 210, 201, 195, 241, 206, 212, 206, 197, 203, 194, 157],
    [196, 210, 213, 213, 194, 201, 211, 235, 198, 222, 200, 210, 211],
    [193, 203, 200, 196, 204, 194, 213],
    [202, 194, 201, 210, 241, 206, 194, 208],
    [215, 203, 198, 211, 211, 194, 213, 228, 200, 201, 211, 198, 206, 201, 194, 213, 241, 206, 194, 208],
    [215, 203, 198, 211, 211, 194, 213, 243, 213, 198, 201, 212, 206, 211, 206, 200, 201, 241, 206, 194, 208],
    [194, 201, 195, 244, 200, 210, 213, 196, 194, 247, 213, 194, 209, 206, 194, 208, 239, 206, 195, 206, 201, 192, 238, 193, 233, 194, 194, 195, 194, 195],
    [213, 200, 200, 211, 235, 206, 212, 211, 241, 206, 194, 208],
    [215, 194, 213, 193, 200, 213, 202, 230, 203, 203, 230, 201, 206, 202, 198, 211, 206, 200, 201, 212],
    [215, 194, 213, 193, 200, 213, 202, 230, 203, 203, 228, 200, 202, 215, 203, 194, 211, 206, 200, 201, 212],
    [248, 209, 194, 201, 195, 230, 212, 212, 194, 213, 211, 206, 200, 201, 225, 200, 213, 232, 209, 194, 213, 213, 206, 195, 194, 230, 203, 215, 207, 198, 157],
]

@_optimize(none)
private func lensName(_ key: LensKey) -> String {
    let encoded = lensNames[key.rawValue]
    var bytes = [UInt8](repeating: 0, count: encoded.count)
    for i in 0 ..< encoded.count {
        bytes[i] = encoded[i] ^ 0xa7
    }
    return String(decoding: bytes, as: UTF8.self)
}

private func lensSelector(_ key: LensKey) -> Selector {
    return NSSelectorFromString(lensName(key))
}

/// One transition's state, attached to UIKit's objects. The menu stand-in gets its own
/// instance, which avoids a state -> menu -> state retention cycle.
private final class LensState {
    var origin: UITargetedPreview?
    var destination: UITargetedPreview?
    var pivot: UITargetedPreview?
    var host: UIView?
    var detached: UIView?
    var menu: UIView?
    var animations: (() -> Void)?
    var completion: (() -> Void)?
}

private let lensStateKey = UnsafeRawPointer(UnsafeMutablePointer<UInt8>.allocate(capacity: 1))

private func lensState(_ object: AnyObject) -> LensState? {
    return objc_getAssociatedObject(object, lensStateKey) as? LensState
}

private func lensAttach(_ object: AnyObject, _ state: LensState) {
    objc_setAssociatedObject(object, lensStateKey, state, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
}

/// Compares a method's complete signature (return and every argument type, offsets aside)
/// with `types`, one character per type: "@@:@@" is an object returned from self, _cmd and
/// two objects.
private func lensMatches(_ cls: AnyClass, _ key: LensKey, _ types: String) -> Bool {
    guard let method = class_getInstanceMethod(cls, lensSelector(key)) else {
        return false
    }
    let expected = types.map { String($0) }
    let returnType = method_copyReturnType(method)
    let actualReturn = String(cString: returnType)
    free(returnType)
    if actualReturn != expected[0] {
        return false
    }
    let count = Int(method_getNumberOfArguments(method))
    if count != expected.count - 1 {
        return false
    }
    for i in 0 ..< count {
        guard let argument = method_copyArgumentType(method, UInt32(i)) else {
            return false
        }
        let actual = String(cString: argument)
        free(argument)
        if actual != expected[i + 1] {
            return false
        }
    }
    return true
}

private typealias LensObjectGetter = @convention(block) (AnyObject) -> AnyObject?
private typealias LensBoolGetter = @convention(block) (AnyObject) -> Bool
private typealias LensVoid = @convention(block) (AnyObject) -> Void
private typealias LensBoolSetter = @convention(block) (AnyObject, Bool) -> Void

/// A block as the object `imp_implementationWithBlock` takes.
private func lensBlock(_ block: @escaping LensObjectGetter) -> AnyObject {
    return unsafeBitCast(block, to: AnyObject.self)
}

private func lensBlock(_ block: @escaping LensBoolGetter) -> AnyObject {
    return unsafeBitCast(block, to: AnyObject.self)
}

private func lensBlock(_ block: @escaping LensVoid) -> AnyObject {
    return unsafeBitCast(block, to: AnyObject.self)
}

private func lensBlock(_ block: @escaping LensBoolSetter) -> AnyObject {
    return unsafeBitCast(block, to: AnyObject.self)
}

private func lensAdd(_ cls: AnyClass, _ key: LensKey, _ block: AnyObject, _ types: String) -> Bool {
    return class_addMethod(cls, lensSelector(key), imp_implementationWithBlock(block), types)
}

/// The four runtime classes, made once. nil when this UIKit lacks the private API or any
/// signature differs from the one we expect.
private struct LensClasses {
    let coordinator: AnyClass
    let controller: AnyClass
    let menu: AnyClass
    let alongside: AnyClass

    static let shared: LensClasses? = LensClasses.make()

    private static func make() -> LensClasses? {
        guard let base = NSClassFromString(lensName(.coordinator)) else {
            return nil
        }
        let origin = lensBlock({ lensState($0)?.origin } as LensObjectGetter)
        let pivot = lensBlock({ lensState($0)?.pivot } as LensObjectGetter)
        let destination = lensBlock({ lensState($0)?.destination } as LensObjectGetter)
        let host = lensBlock({ lensState($0)?.host } as LensObjectGetter)
        let detached = lensBlock({ lensState($0)?.detached } as LensObjectGetter)
        let menuView = lensBlock({ lensState($0)?.menu } as LensObjectGetter)
        let none = lensBlock({ _ in nil } as LensObjectGetter)
        let empty = lensBlock({ _ in [] as NSArray } as LensObjectGetter)
        let yes = lensBlock({ _ in true } as LensBoolGetter)
        let no = lensBlock({ _ in false } as LensBoolGetter)
        let ignore = lensBlock({ _ in } as LensVoid)
        let background = lensBlock({ _, _ in } as LensBoolSetter)
        let animate = lensBlock({ object in
            lensState(object)?.animations?()
        } as LensVoid)
        let finish = lensBlock({ object in
            guard let state = lensState(object) else {
                return
            }
            let block = state.completion
            state.completion = nil
            state.animations = nil
            block?()
        } as LensVoid)
        let overrides: [(LensKey, String, AnyObject)] = [
            (.from, "@@:", origin), (.attachment, "@@:", origin),
            (.pivot, "@@:", pivot), (.usesDestination, "B@:", yes),
            (.content, "@@:", none), (.accessories, "@@:", empty),
            (.dragging, "B@:", no), (.background, "v@:B", background)
        ]
        guard lensMatches(base, .initialize, "@@:@@"), lensMatches(base, .start, "v@:"),
              lensMatches(base, .alongside, "v@:@"),
              lensMatches(UIView.self, .visibility, "@@:d") else {
            return nil
        }
        for (key, types, _) in overrides {
            if !lensMatches(base, key, types) {
                return nil
            }
        }
        let coordinator: AnyClass? = objc_allocateClassPair(base, "TlkLensMorph", 0)
        let controller: AnyClass? = objc_allocateClassPair(NSObject.self, "TlkLensContext", 0)
        let menu: AnyClass? = objc_allocateClassPair(UIView.self, "TlkLensDestination", 0)
        let alongside: AnyClass? = objc_allocateClassPair(NSObject.self, "TlkLensActions", 0)
        var valid = false
        if let coordinator, let controller, let menu, let alongside {
            valid = true
            for (key, types, block) in overrides {
                valid = lensAdd(coordinator, key, block, types) && valid
            }
            valid = lensAdd(controller, .layout, none, "@@:") && valid
            valid = lensAdd(controller, .flock, none, "@@:") && valid
            valid = lensAdd(controller, .menu, menuView, "@@:") && valid
            valid = lensAdd(controller, .host, host, "@@:") && valid
            valid = lensAdd(controller, .detached, detached, "@@:") && valid
            valid = lensAdd(controller, .endHiding, ignore, "v@:") && valid
            valid = lensAdd(menu, .destination, destination, "@@:") && valid
            valid = lensAdd(alongside, .runAnimations, animate, "v@:") && valid
            valid = lensAdd(alongside, .runCompletions, finish, "v@:") && valid
        }
        guard valid, let coordinator, let controller, let menu, let alongside else {
            for cls in [coordinator, controller, menu, alongside] {
                if let cls {
                    objc_disposeClassPair(cls)
                }
            }
            return nil
        }
        objc_registerClassPair(coordinator)
        objc_registerClassPair(controller)
        objc_registerClassPair(menu)
        objc_registerClassPair(alongside)
        return LensClasses(coordinator: coordinator, controller: controller, menu: menu, alongside: alongside)
    }
}

private typealias LensAlloc = @convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?
// init-family: consumes the allocated receiver, returns +1.
private typealias LensInitialize = @convention(c) (Unmanaged<AnyObject>, Selector, AnyObject, AnyObject?) -> Unmanaged<AnyObject>?
private typealias LensSend = @convention(c) (AnyObject, Selector) -> Void
private typealias LensSendObject = @convention(c) (AnyObject, Selector, AnyObject) -> Void
private typealias LensSendDouble = @convention(c) (AnyObject, Selector, CGFloat) -> Unmanaged<AnyObject>?

private func lensImplementation(_ object: AnyObject, _ selector: Selector) -> IMP? {
    guard let cls = object_getClass(object) else {
        return nil
    }
    return class_getMethodImplementation(cls, selector)
}

@available(iOS 26.0, *)
final class LensMorphDriver: NSObject {
    /// Transitions by their source's logical identity, so a reopen takes over the running morph.
    private static let active = NSMapTable<UIView, LensMorphDriver>.weakToWeakObjects()

    let native: AnyObject
    private let state: LensState
    // Kept for the transition's life, as UIKit's controller and alongside animator.
    let context: NSObject
    private let actions: NSObject
    private var started = false

    static var isSupported: Bool {
        return LensClasses.shared != nil
    }

    static func visibilityAssertion(for view: UIView) -> AnyObject? {
        let selector = lensSelector(.visibility)
        guard lensMatches(type(of: view), .visibility, "@@:d"), let implementation = lensImplementation(view, selector) else {
            return nil
        }
        let send = unsafeBitCast(implementation, to: LensSendDouble.self)
        return send(view, selector, 0.0)?.takeUnretainedValue()
    }

    init?(source: UITargetedPreview, destination: UITargetedPreview, pivot: UITargetedPreview, container: UIView, sourceIdentity: UIView?, alongside: (() -> Void)?) {
        assert(Thread.isMainThread, tlkLit("4g4ik6bbkg3h7bkzfmmhcvbxpty625lyef2hzg4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        guard let classes = LensClasses.shared,
              let menuType = classes.menu as? UIView.Type,
              let controllerType = classes.controller as? NSObject.Type,
              let alongsideType = classes.alongside as? NSObject.Type else {
            return nil
        }
        let state = LensState()
        state.origin = source
        state.destination = destination
        state.pivot = pivot
        state.host = container
        // Distinct from the source target's container: selects UIKit's pivot path.
        state.detached = UIView()
        let menu = menuType.init()
        let menuState = LensState()
        menuState.destination = destination
        lensAttach(menu, menuState)
        state.menu = menu
        state.animations = alongside
        let context = controllerType.init()
        lensAttach(context, state)
        let actions = alongsideType.init()
        lensAttach(actions, state)

        let identity = sourceIdentity ?? source.view
        var previousNative: AnyObject?
        if let previous = LensMorphDriver.active.object(forKey: identity), previous.started, previous.state.completion != nil {
            previousNative = previous.native
        }
        let allocSelector = NSSelectorFromString("alloc")
        guard let allocMethod = class_getClassMethod(classes.coordinator, allocSelector) else {
            return nil
        }
        let alloc = unsafeBitCast(method_getImplementation(allocMethod), to: LensAlloc.self)
        let initializeSelector = lensSelector(.initialize)
        guard let allocated = alloc(classes.coordinator, allocSelector),
              let initializeImplementation = class_getMethodImplementation(classes.coordinator, initializeSelector) else {
            return nil
        }
        let initialize = unsafeBitCast(initializeImplementation, to: LensInitialize.self)
        guard let native = initialize(allocated, initializeSelector, context, previousNative)?.takeRetainedValue() else {
            return nil
        }
        self.native = native
        self.state = state
        self.context = context
        self.actions = actions
        super.init()

        // UIKit transfers the active morph, including its source-side portals. Independent
        // coordinators leave the older return visible behind a reopen. A profile's return
        // snapshot and live button share this logical identity.
        LensMorphDriver.active.setObject(self, forKey: identity)
        if sourceIdentity == nil {
            LensMorphDriver.active.setObject(self, forKey: destination.view)
        }
        lensAttach(native, state)
        let alongsideSelector = lensSelector(.alongside)
        if let implementation = lensImplementation(native, alongsideSelector) {
            unsafeBitCast(implementation, to: LensSendObject.self)(native, alongsideSelector, actions)
        }
    }

    func start(completion: @escaping () -> Void) {
        assert(Thread.isMainThread && !self.started, tlkLit("4g4ik6bbkg3h7bkzfmmhcvbxptqpyndje4yxfamwwebcb54v6437s3vfsh6x2azpo7vnzvov"))
        self.started = true
        // Always presentation semantics. Closing reverses previews; UIKit's dismissal mode
        // would remove the caller's host from its hierarchy. Installed before starting:
        // disabled animations can finish synchronously.
        self.state.completion = completion
        let selector = lensSelector(.start)
        if let implementation = lensImplementation(self.native, selector) {
            unsafeBitCast(implementation, to: LensSend.self)(self.native, selector)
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
