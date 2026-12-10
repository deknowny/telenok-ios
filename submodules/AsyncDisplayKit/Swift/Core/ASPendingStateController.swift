import Foundation

// AsyncDisplayKit in Swift (OD-352, group 13): ASPendingStateController, the singleton that applies view/layer
// properties set on background threads to loaded nodes on main. Same runtime name and selectors, so
// TKDisplayNode+UIViewBridge.mm keeps calling it through Source/ASPendingStateController.h.
// Replaced: submodules/AsyncDisplayKit/Source/ASPendingStateController.mm at telenok-main 42591cffda.

// Weak, pointer identity: what the stock ASWeakSet held (ASWeakSet.mm@591d0d8f40).
private func asdkMakeDirtyNodes() -> NSHashTable<AnyObject> {
    return NSHashTable<AnyObject>(options: [.weakMemory, .objectPointerPersonality])
}

@objc(Zabekaku)
public final class TKRPendingStateController: NSObject, @unchecked Sendable {
    // The stock's AS::Mutex: registerNode: never re-enters, flush swaps the set under the lock and applies outside it.
    private let lock = NSLock()
    private var dirtyNodes = asdkMakeDirtyNodes()
    private var pendingFlush = false

    private static let shared = TKRPendingStateController()

    @objc(sharedInstance)
    public static func asdkSharedInstance() -> TKRPendingStateController {
        return shared
    }

    @objc(registerNode:)
    public func asdkRegister(node: AnyObject) {
        assert(asdkMessageBool(node, TKRNodeSelector.isNodeLoaded), "\(tlkLit("ewm77x5nqzpjr4jznxsff2t23soab4zof563numcaewbfcpamyyk2jr5q3xw6taybvgdtjnvnhss5w252jqpr2wmjrwdcvoxxg4ujephu7z3whtc7fz254twptkb4b42jjdfry2bwy5su5is7nlmg3offk5a"))\(node)")
        lock.lock()
        dirtyNodes.add(node)
        scheduleFlushIfNeeded()
        lock.unlock()
    }

    @objc(flush)
    public func asdkFlush() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        lock.lock()
        let nodes = dirtyNodes
        dirtyNodes = asdkMakeDirtyNodes()
        pendingFlush = false
        lock.unlock()

        for node in nodes.allObjects {
            asdkMessageVoid(node, TKRNodeSelector.applyPendingViewState)
        }
    }

    // Called with the lock held.
    private func scheduleFlushIfNeeded() {
        if pendingFlush {
            return
        }
        pendingFlush = true
        DispatchQueue.main.async {
            self.asdkFlush()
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
