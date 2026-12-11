import Foundation
import UIKit
import ObjectiveC
import UIKitRuntimeUtilsRuntime

// UIWindow (OrientationChange) in Swift: the window's "is rotating" flag and UIWindow.isDeviceRotating, both set from
// the notification centre's post, which the hook wraps. The Objective-C header UIWindow+OrientationChange.h stays the
// API (Display's NativeWindowHostView and WindowContent call it); these @objc methods implement it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIWindow+OrientationChange.m@42591cffda.
// +addPostDeviceOrientationDidChangeBlock: (WindowContent) runs its blocks once, right after the next device
// orientation post; -_updateToInterfaceOrientation:duration:force: stays declared in the header for
// NativeWindowHostView's override (UIKit's private method, no implementation here).

private enum TlkRotationState {
    static var isDeviceRotating = false
    static var installed = false
    static var postDeviceOrientationBlocks: [() -> Void] = []
    static let isRotatingKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
}

private let tlkWindowWillRotateNotification: String = tlkLit("zrrxbrkgvtnekzqpuo26ysg76tnszmy2scsxbeazv2d4pqds")
private let tlkWindowDidRotateNotification: String = tlkLit("llw36hml7r5rvetlx6u35fsy4wmtczvxe7kb7vpg2yzexwa")

extension NotificationCenter {
    // The original -postNotificationName:object:userInfo: after the exchange. Objective-C types, not bridged Swift
    // ones: every post in the app passes through here.
    @objc(tlkRotationPostNotificationName:object:userInfo:)
    dynamic func tlkRotationPost(_ aName: NSString?, object anObject: AnyObject?, userInfo aUserInfo: NSDictionary?) {
        if Thread.isMainThread, let aName {
            if aName.isEqual(to: tlkWindowWillRotateNotification) {
                (anObject as? UIWindow)?.tlkSetRotating(true)
            } else if aName.isEqual(to: tlkWindowDidRotateNotification) {
                (anObject as? UIWindow)?.tlkSetRotating(false)
            } else if aName.isEqual(to: UIDevice.orientationDidChangeNotification.rawValue) {
                TlkRotationState.isDeviceRotating = true
                self.tlkRotationPost(aName, object: anObject, userInfo: aUserInfo)
                if !TlkRotationState.postDeviceOrientationBlocks.isEmpty {
                    let blocks = TlkRotationState.postDeviceOrientationBlocks
                    TlkRotationState.postDeviceOrientationBlocks.removeAll()
                    for block in blocks {
                        block()
                    }
                }
                TlkRotationState.isDeviceRotating = false
                return
            }
        }
        self.tlkRotationPost(aName, object: anObject, userInfo: aUserInfo)
    }
}

extension UIWindow {
    static func tlkInstallRotationHook() {
        if TlkRotationState.installed {
            return
        }
        TlkRotationState.installed = true
        TlkRuntime.swizzleInstanceMethod(NotificationCenter.self, #selector(NotificationCenter.post(name:object:userInfo:)), #selector(NotificationCenter.tlkRotationPost(_:object:userInfo:)))
    }

    fileprivate func tlkSetRotating(_ rotating: Bool) {
        objc_setAssociatedObject(self, TlkRotationState.isRotatingKey, NSNumber(value: rotating), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc(isRotating)
    func tlkIsRotating() -> Bool {
        return (objc_getAssociatedObject(self, TlkRotationState.isRotatingKey) as? NSNumber)?.boolValue ?? false
    }

    @objc(k6fe7a90a:)
    class func tlkAddPostDeviceOrientationDidChangeBlock(_ block: @escaping () -> Void) {
        TlkRotationState.postDeviceOrientationBlocks.append(block)
    }

    @objc(k950c03de)
    class func tlkIsDeviceRotating() -> Bool {
        return TlkRotationState.isDeviceRotating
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
