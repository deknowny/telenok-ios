import Foundation
import ObjectiveC
import Bidudu

/// Raise to listen: when the phone is raised to the ear (the system raise gesture, then the proximity sensor),
/// `activate` starts voice playback through the earpiece; moving it away calls `deactivate`.
public final class Tinidotir {
    private let activator: RaiseToListenActivator

    public var enabled: Bool = false {
        didSet {
            self.activator.enabled = self.enabled
        }
    }

    public init(shouldActivate: @escaping () -> Bool, activate: @escaping () -> Void, deactivate: @escaping () -> Void) {
        self.activator = RaiseToListenActivator(proximity: DeviceProximityManager.shared(), makeGestureSource: raiseGestureSource, shouldActivate: shouldActivate, activate: activate, deactivate: deactivate)
    }

    public func activateBasedOnProximity(delay: Double) {
        self.activator.activateBasedOnProximity(delay: delay)
    }

    public func applicationResignedActive() {
        self.activator.applicationResignedActive()
    }
}

/// A started raise gesture source; dropping it stops the gesture handler.
protocol RaiseGestureSource: AnyObject {
    func stop()
}

/// Same state machine as the removed RaiseToListenActivator.m: the raise gesture starts watching the proximity
/// sensor for a second; the phone at the ear in that time activates, leaving the ear deactivates.
final class RaiseToListenActivator {
    private let proximity: DeviceProximityManager
    private let makeGestureSource: (@escaping () -> Void) -> RaiseGestureSource?
    private let shouldActivate: () -> Bool
    private let activate: () -> Void
    private let deactivate: () -> Void

    private var gestureSource: RaiseGestureSource?
    private var proximityStateIndex: Int?
    private var proximityState: Bool = false
    private var timer: Timer?
    private var activationTimestamp: TimeInterval = 0.0
    private(set) var activated: Bool = false

    var enabled: Bool = false {
        didSet {
            if self.enabled == oldValue {
                return
            }
            if self.enabled {
                self.gestureSource = self.makeGestureSource({ [weak self] in
                    self?.startCheckingProximity()
                })
            } else {
                self.gestureSource?.stop()
                self.gestureSource = nil
                self.stopCheckingProximity()
                if self.activated {
                    self.activated = false
                    self.deactivate()
                }
            }
        }
    }

    init(proximity: DeviceProximityManager, makeGestureSource: @escaping (@escaping () -> Void) -> RaiseGestureSource?, shouldActivate: @escaping () -> Bool, activate: @escaping () -> Void, deactivate: @escaping () -> Void) {
        self.proximity = proximity
        self.makeGestureSource = makeGestureSource
        self.shouldActivate = shouldActivate
        self.activate = activate
        self.deactivate = deactivate
    }

    deinit {
        self.timer?.invalidate()
        self.gestureSource?.stop()
        if let index = self.proximityStateIndex {
            self.proximity.remove(index)
        }
        if self.activated {
            self.deactivate()
        }
    }

    func activateBasedOnProximity(delay: Double) {
        if self.proximity.currentValue() {
            self.startCheckingProximity()
        }
    }

    func applicationResignedActive() {
        if self.activated {
            let duration = ProcessInfo.processInfo.systemUptime - self.activationTimestamp
            if duration > 0.0 && duration < 1.0 {
                self.timer?.invalidate()
                self.timer = nil
                self.stopCheckingProximity()
                self.activated = false
                self.deactivate()
            }
        }
    }

    func startCheckingProximity() {
        guard self.enabled && self.shouldActivate() else {
            return
        }
        let previousIndex = self.proximityStateIndex
        self.proximityStateIndex = self.proximity.add({ [weak self] value in
            self?.proximityChanged(value)
        })
        if let previousIndex = previousIndex {
            self.proximity.remove(previousIndex)
        }

        if self.proximityState {
            self.markActivated()
            self.timer?.invalidate()
            self.timer = nil
        } else if self.timer == nil {
            let timer = Timer(timeInterval: 1.0, repeats: false, block: { [weak self] _ in
                guard let self = self else {
                    return
                }
                self.timer = nil
                self.stopCheckingProximity()
            })
            self.timer = timer
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func stopCheckingProximity() {
        if let index = self.proximityStateIndex {
            self.proximityStateIndex = nil
            self.proximity.remove(index)
        }
    }

    private func markActivated() {
        self.activated = true
        self.activationTimestamp = ProcessInfo.processInfo.systemUptime
        self.activate()
    }

    private func proximityChanged(_ proximityState: Bool) {
        let apply: () -> Void = { [weak self] in
            guard let self = self, self.proximityState != proximityState else {
                return
            }
            self.proximityState = proximityState
            if proximityState && self.timer != nil {
                self.timer?.invalidate()
                self.timer = nil
                self.markActivated()
            } else if !proximityState {
                self.timer?.invalidate()
                self.timer = nil
                self.stopCheckingProximity()
                self.activated = false
                self.deactivate()
            }
        }
        if Thread.isMainThread {
            apply()
        } else {
            DispatchQueue.main.async(execute: apply)
        }
    }
}

/// The private CoreMotion raise gesture (CMGestureManager), created through the runtime as the ObjC code did:
/// `[[CMGestureManager alloc] initWithPriority:2]`, then `setGestureHandler:` with `(int gesture, int arg)`;
/// gesture 0 is «raised». The class name is stored shifted by one character, as before.
private final class SystemRaiseGestureSource: RaiseGestureSource {
    private typealias GestureHandler = @convention(block) (Int32, Int32) -> Void
    private typealias AllocFunction = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer?
    private typealias InitFunction = @convention(c) (UnsafeMutableRawPointer, Selector, Int32) -> UnsafeMutableRawPointer?
    private typealias SetHandlerFunction = @convention(c) (AnyObject, Selector, GestureHandler?) -> Void

    private let manager: NSObject
    private let setHandler: SetHandlerFunction
    private let setHandlerSelector = NSSelectorFromString(tlkLit("v3jbxarpwk254iq4sli5rxrycqkue"))

    init?(raised: @escaping () -> Void) {
        guard let managerClass = NSClassFromString(shiftedString(tlkLit("f2jdmdlgxufv24skzfunbpwt4i"), by: -1)) else {
            return nil
        }
        let allocSelector = NSSelectorFromString("alloc")
        let initSelector = NSSelectorFromString(tlkLit("q5aioxmqslyevepd2f3aobffge7q"))
        guard let allocMethod = class_getClassMethod(managerClass, allocSelector), let initMethod = class_getInstanceMethod(managerClass, initSelector), let setHandlerMethod = class_getInstanceMethod(managerClass, self.setHandlerSelector) else {
            return nil
        }
        let alloc = unsafeBitCast(method_getImplementation(allocMethod), to: AllocFunction.self)
        let initialize = unsafeBitCast(method_getImplementation(initMethod), to: InitFunction.self)
        // alloc returns +1 and init consumes it and returns +1, so the result is taken retained.
        guard let allocated = alloc(managerClass, allocSelector), let initialized = initialize(allocated, initSelector, 0x2) else {
            return nil
        }
        guard let manager = Unmanaged<AnyObject>.fromOpaque(initialized).takeRetainedValue() as? NSObject else {
            return nil
        }
        self.manager = manager
        self.setHandler = unsafeBitCast(method_getImplementation(setHandlerMethod), to: SetHandlerFunction.self)

        let handler: GestureHandler = { gesture, _ in
            if gesture == 0 {
                if Thread.isMainThread {
                    raised()
                } else {
                    DispatchQueue.main.async(execute: raised)
                }
            }
        }
        self.setHandler(self.manager, self.setHandlerSelector, handler)
    }

    func stop() {
        self.setHandler(self.manager, self.setHandlerSelector, nil)
    }
}

private func raiseGestureSource(raised: @escaping () -> Void) -> RaiseGestureSource? {
    return SystemRaiseGestureSource(raised: raised)
}

/// Shifts every UTF-16 unit of `string` by `key` (the class name is not kept as a plain literal).
func shiftedString(_ string: String, by key: Int) -> String {
    let units = string.utf16.map { UInt16(truncatingIfNeeded: Int($0) + key) }
    return String(decoding: units, as: UTF16.self)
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
