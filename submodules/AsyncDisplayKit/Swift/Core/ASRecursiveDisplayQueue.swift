import Foundation
import CoreFoundation
import ObjectiveC

// AsyncDisplayKit in Swift (OD-352, group 13): the queue of +[TKDisplayNode scheduleNodeForRecursiveDisplay:], moved
// here with TKRRunLoopQueue. TKDisplayNode (Swift/Node) enqueues through asdkDisplayNodeEnqueueForRecursiveDisplay.
// Replaced: submodules/AsyncDisplayKit/Source/TKDisplayNode.mm (+scheduleNodeForRecursiveDisplay:) at telenok-main
// 42591cffda.

// -[TKDisplayNode _recursivelyTriggerDisplayAndBlock:], called through its IMP: this module sits below
// AsyncDisplayKit (Swift/Node depends on it).
private typealias ASDKRecursivelyTriggerDisplayIMP = @convention(c) (AnyObject, Selector, ObjCBool) -> Void
private let asdkRecursivelyTriggerDisplaySelector = Selector((tlkLit("bptgljzwquxt4bfd677tdcqthoxaxoc3td643whfhjckbadwbkeh2pgl")))

private func asdkRecursivelyTriggerDisplay(_ node: AnyObject) {
    guard let method = class_getInstanceMethod(object_getClass(node), asdkRecursivelyTriggerDisplaySelector) else {
        return
    }
    let implementation = unsafeBitCast(method_getImplementation(method), to: ASDKRecursivelyTriggerDisplayIMP.self)
    // The stock's `[dequeuedItem _recursivelyTriggerDisplayAndBlock:NO]`.
    implementation(node, asdkRecursivelyTriggerDisplaySelector, false)
}

// The stock's render queue: main run loop, weak (retainObjects:NO), one node per run loop turn. A Swift global is
// created once, lazily and thread-safely, as the stock's dispatch_once.
private let asdkRecursiveDisplayQueue = TKRRunLoopQueue(runLoop: CFRunLoopGetMain(), retainObjects: false, batchSize: 1, handler: { node in
    asdkRecursivelyTriggerDisplay(node)
})

public func asdkDisplayNodeEnqueueForRecursiveDisplay(_ node: AnyObject?) {
    asdkRecursiveDisplayQueue.enqueue(node)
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
