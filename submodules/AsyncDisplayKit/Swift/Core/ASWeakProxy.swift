import Foundation
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): ASWeakProxy, the weak forwarder TKDisplayNode puts behind a layer-backed
// node's CALayer.delegate and the asyncdisplaykit_node associated objects. Same runtime name and selectors.
// Replaced: submodules/AsyncDisplayKit/Source/ASWeakProxy.mm at telenok-main 42591cffda.
@objc(Femakuma)
public final class TKRWeakProxy: NSProxy {
    @objc public private(set) weak var target: AnyObject?

    // NSProxy has no -init and Swift cannot call +alloc, so the instance comes from the runtime as +alloc makes it
    // (zero-filled: target starts nil).
    @objc(weakProxyWithTarget:)
    public static func asdkWeakProxy(target: AnyObject?) -> TKRWeakProxy {
        _ = asdkWeakProxyDudForwardingInstalled
        let proxy = class_createInstance(TKRWeakProxy.self, 0) as! TKRWeakProxy
        proxy.target = target
        return proxy
    }

    // NSProxy does not declare -forwardingTargetForSelector:, so this is a plain @objc method; the runtime calls it
    // before the full forwarding path, as with the stock.
    @objc(forwardingTargetForSelector:)
    public func asdkForwardingTarget(for selector: Selector) -> AnyObject? {
        return target
    }

    public override func responds(to aSelector: Selector!) -> Bool {
        return target?.responds(to: aSelector) ?? false
    }

    public override func conforms(to aProtocol: Protocol) -> Bool {
        return target?.conforms(to: aProtocol) ?? false
    }

    // Strangely, this method doesn't get forwarded by ObjC (the stock's note).
    public override func isKind(of aClass: AnyClass) -> Bool {
        return target?.isKind(of: aClass) ?? false
    }
}

// The stock's dud forwarding once the target is gone: -methodSignatureForSelector: returns a signature built from
// "@^v^c" and -forwardInvocation: does nothing, so a message to a dead target (CALayer caches what its delegate
// answers) is dropped instead of raising. Both are NS_SWIFT_UNAVAILABLE on NSProxy, so they are added through the
// runtime once, before the first proxy exists.
private typealias ASDKSignatureWithObjCTypesIMP = @convention(c) (AnyClass, Selector, UnsafePointer<CChar>) -> Unmanaged<AnyObject>?

private let asdkWeakProxyDudSignatureTypes = "@^v^c"

private let asdkWeakProxyDudForwardingInstalled: Bool = {
    let proxyClass: AnyClass = TKRWeakProxy.self
    let signatureBlock: @convention(block) (AnyObject, Selector) -> AnyObject? = { proxy, selector in
        assert((proxy as? TKRWeakProxy)?.target == nil, "ASWeakProxy got methodSignatureForSelector: when its target is still alive, which is unexpected.")
        guard let signatureClass = NSClassFromString(tlkLit("ub62gtftspvunexy353rignehjqa")) else {
            return nil
        }
        let factory = Selector((tlkLit("bvifklq6iqshmjdrk47yzqxmmdk7h5m3rdqtu")))
        guard let method = class_getClassMethod(signatureClass, factory) else {
            return nil
        }
        let implementation = unsafeBitCast(method_getImplementation(method), to: ASDKSignatureWithObjCTypesIMP.self)
        return asdkWeakProxyDudSignatureTypes.withCString { types in
            implementation(signatureClass, factory, types)?.takeUnretainedValue()
        }
    }
    let forwardBlock: @convention(block) (AnyObject, AnyObject?) -> Void = { proxy, _ in
        assert((proxy as? TKRWeakProxy)?.target == nil, "ASWeakProxy got forwardInvocation: when its target is still alive, which is unexpected.")
    }
    class_addMethod(proxyClass, Selector((tlkLit("6c6zdgr2uc5vdiyglyzdvi54r2tyzec442odk3xlvtta"))), imp_implementationWithBlock(signatureBlock), "@@::")
    class_addMethod(proxyClass, Selector((tlkLit("xpmb3mrlwos6epqpwxj5ptr5dyeue"))), imp_implementationWithBlock(forwardBlock), "v@:@")
    return true
}()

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
