import Foundation
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): messages to TKDisplayNode and the asyncdisplaykit_node accessors from
// the Swift part. This module sits below AsyncDisplayKit (Swift/Node, which depends on it), so each message
// goes through the receiver's IMP, as objc_msgSend would; a receiver without the method answers nil/NO, as nil does.

private typealias ASDKObjectGetterIMP = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
private typealias ASDKBoolGetterIMP = @convention(c) (AnyObject, Selector) -> ObjCBool
private typealias ASDKVoidIMP = @convention(c) (AnyObject, Selector) -> Void

private func asdkImplementation(_ receiver: AnyObject, _ selector: Selector) -> IMP? {
    guard let method = class_getInstanceMethod(object_getClass(receiver), selector) else {
        return nil
    }
    return method_getImplementation(method)
}

func asdkMessageObject(_ receiver: AnyObject?, _ selector: Selector) -> AnyObject? {
    guard let receiver, let implementation = asdkImplementation(receiver, selector) else {
        return nil
    }
    return unsafeBitCast(implementation, to: ASDKObjectGetterIMP.self)(receiver, selector)?.takeUnretainedValue()
}

func asdkMessageBool(_ receiver: AnyObject?, _ selector: Selector) -> Bool {
    guard let receiver, let implementation = asdkImplementation(receiver, selector) else {
        return false
    }
    return unsafeBitCast(implementation, to: ASDKBoolGetterIMP.self)(receiver, selector).boolValue
}

func asdkMessageVoid(_ receiver: AnyObject?, _ selector: Selector) {
    guard let receiver, let implementation = asdkImplementation(receiver, selector) else {
        return
    }
    unsafeBitCast(implementation, to: ASDKVoidIMP.self)(receiver, selector)
}

enum TKRNodeSelector {
    static let isNodeLoaded = Selector(("isNodeLoaded"))
    static let applyPendingViewState = Selector((tlkLit("owxfug3zwkt74wkwzvrnyddvjyhhn3yela")))
    static let layer = Selector(("layer"))
    static let subnodes = Selector(("subnodes"))
    static let supernode = Selector(("supernode"))
    static let asyncdisplaykitNode = Selector((tlkLit("h3ekmz6uw3hrhx4wy7p5mzthw7iwqms4")))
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
