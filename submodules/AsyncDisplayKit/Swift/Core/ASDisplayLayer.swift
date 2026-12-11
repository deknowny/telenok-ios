import Foundation
import QuartzCore
import ObjectiveC
import TKRenderMath

// AsyncDisplayKit in Swift (OD-352, group 13): _TKDisplayLayer, the CALayer of every TKDisplayNode. Same runtime name,
// selectors and behaviour; the Swift screens see it as AsyncDisplayKit's `_TKDisplayLayer` (Swift/Node). The node and the async delegate are AnyObject here (this module
// cannot import AsyncDisplayKit); their methods go through IMPs.
// Replaced: submodules/AsyncDisplayKit/Source/_TKDisplayLayer.mm at telenok-main 42591cffda.

private typealias ASDKSetRectIMP = @convention(c) (AnyObject, Selector, CGRect) -> Void
private typealias ASDKDisplayAsyncLayerIMP = @convention(c) (AnyObject, Selector, CALayer, ObjCBool) -> Void
private typealias ASDKCancelDisplayAsyncLayerIMP = @convention(c) (AnyObject, Selector, CALayer) -> Void

private let asdkLayerDidChangeBoundsSelector = Selector(("layer:didChangeBoundsWithOldValue:newValue:"))
private let asdkSetThreadSafeBoundsSelector = Selector((tlkLit("ftpkwxo7udbqds5jy7anqtl4txiwgjid")))
private let asdkLayoutSelector = Selector(("__layout"))
private let asdkDisplayAsyncLayerSelector = Selector(("displayAsyncLayer:asynchronously:"))
private let asdkCancelDisplayAsyncLayerSelector = Selector((tlkLit("c3n7bshb6sz5jwaongcvbhfeu45lmnwleyv6cba")))

// ASCALayerExtendedDelegate, declared here for the message only: the delegate of a layer-backed node is an ASWeakProxy,
// so the call must go through objc_msgSend and its forwarding, as the stock's.
@objc private protocol ASDKLayerExtendedDelegate {
    @objc(layer:didChangeBoundsWithOldValue:newValue:)
    optional func asdkLayer(_ layer: CALayer, didChangeBoundsWithOldValue oldBounds: CGRect, newValue newBounds: CGRect)
}

private func asdkInstanceIMP(_ receiver: AnyObject, _ selector: Selector) -> IMP? {
    guard let method = class_getInstanceMethod(object_getClass(receiver), selector) else {
        return nil
    }
    return method_getImplementation(method)
}

// The stock's display queue: concurrent, targeting the high-priority global queue (UI rendering before other async
// work; DISPATCH_QUEUE_PRIORITY_HIGH is the user-initiated QoS queue). A Swift global is created once, lazily and thread-safely, as the stock's dispatch_once.
// The target goes in at creation: Swift's DispatchQueue is active once made, and libdispatch traps on
// setTarget(queue:) for an active concurrent queue (_dispatch_lane_set_target_queue).
private let asdkDisplayLayerDisplayQueue: DispatchQueue = DispatchQueue(
    label: tlkLit("sreaze7tzrqooa3yscylwcxvdwes7c74uvjygx7djq2rm2oezajttjp7h7j6vuvmi2s25nxvx5ua"),
    attributes: .concurrent,
    target: DispatchQueue.global(qos: .userInitiated)
)

@objc(_TKDisplayLayer)
open class TKRDisplayLayer: CALayer {
    private var attemptedDisplayWhileZeroSized = false
    private var delegateDidChangeBounds = false
    private var displaySuspendedValue = false

    // The header's real property over the CALayer category's associated object.
    @objc(asyncdisplaykit_node) public weak var asdkNode: AnyObject?

    // id<_ASDisplayLayerDelegate>, weak (the node).
    @objc(asyncDelegate) public weak var asdkAsyncDelegate: AnyObject?

    // @dynamic in the stock: Core Animation stores it, so it animates/copies like any layer property; default YES
    // (+defaultValueForKey: below).
    @NSManaged public var displaysAsynchronously: Bool

    public override init() {
        super.init()
    }

    // Presentation and model copies: Core Animation copies the layer's properties, not these flags, as with the
    // stock's Objective-C ivars.
    public override init(layer: Any) {
        super.init(layer: layer)
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // MARK: - Properties

    open override var delegate: CALayerDelegate? {
        get {
            return super.delegate
        }
        set {
            super.delegate = newValue
            delegateDidChangeBounds = newValue?.responds(to: asdkLayerDidChangeBoundsSelector) ?? false
        }
    }

    @objc public var displaySuspended: Bool {
        @objc(isDisplaySuspended) get {
            return displaySuspendedValue
        }
        @objc(setDisplaySuspended:) set {
            assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
            if displaySuspendedValue != newValue {
                displaySuspendedValue = newValue
                if !newValue {
                    // If resuming display, trigger a display now.
                    setNeedsDisplay()
                } else {
                    // If suspending display, cancel any current async display so that we don't have contents set on
                    // us when it's finished.
                    cancelAsyncDisplay()
                }
            }
        }
    }

    open override var bounds: CGRect {
        get {
            return super.bounds
        }
        set {
            let valid = TKRMath.rectValidForLayout(newValue)
            assert(valid, "Caught attempt to set invalid bounds \(NSCoder.string(for: newValue)) on \(self).")
            if !valid {
                return
            }
            if delegateDidChangeBounds {
                let oldBounds = super.bounds
                super.bounds = newValue
                setNodeThreadSafeBounds(newValue)
                if let delegate = super.delegate {
                    unsafeBitCast(delegate as AnyObject, to: ASDKLayerExtendedDelegate.self).asdkLayer?(self, didChangeBoundsWithOldValue: oldBounds, newValue: newValue)
                }
            } else {
                super.bounds = newValue
                setNodeThreadSafeBounds(newValue)
            }

            if attemptedDisplayWhileZeroSized && !newValue.isEmpty && !needsDisplayOnBoundsChange {
                attemptedDisplayWhileZeroSized = false
                setNeedsDisplay()
            }
        }
    }

    // self.asyncdisplaykit_node.threadSafeBounds = bounds
    private func setNodeThreadSafeBounds(_ bounds: CGRect) {
        guard let node = asdkNode, let implementation = asdkInstanceIMP(node, asdkSetThreadSafeBoundsSelector) else {
            return
        }
        unsafeBitCast(implementation, to: ASDKSetRectIMP.self)(node, asdkSetThreadSafeBoundsSelector, bounds)
    }

    #if DEBUG
    // These overrides only help detect application-level threading errors; the stock compiles them in debug only.
    open override var contents: Any? {
        get {
            return super.contents
        }
        set {
            assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
            super.contents = newValue
        }
    }

    open override func setNeedsLayout() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        super.setNeedsLayout()
    }
    #endif

    open override func layoutSublayers() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        super.layoutSublayers()

        asdkMessageVoid(asdkNode, asdkLayoutSelector)
    }

    open override func setNeedsDisplay() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))

        // FIXME (the stock's): Reconsider whether we should cancel a display in progress.
        // We should definitely cancel a display that is scheduled, but unstarted display.
        cancelAsyncDisplay()

        // Short circuit if display is suspended. When resumed, we will setNeedsDisplay at that time.
        if !displaySuspendedValue {
            super.setNeedsDisplay()
        }
    }

    // MARK: -

    @objc(displayQueue)
    public class var displayQueue: DispatchQueue {
        return asdkDisplayLayerDisplayQueue
    }

    open override class func defaultValue(forKey key: String) -> Any? {
        if key == tlkLit("n5owwdt5cgdjm7ydume4mlfycbo6b2z5wuta") {
            return NSNumber(value: true)
        } else if key == "opaque" {
            return NSNumber(value: true)
        } else {
            return super.defaultValue(forKey: key)
        }
    }

    // MARK: - Display

    // A low-level bypass that avoids touching CA, including any reset of the needsDisplay flag, until .contents is set
    // with the result. It blocks the caller and fully executes the display.
    @objc(displayImmediately)
    public func displayImmediately() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        display(asynchronously: false)
    }

    @objc(_hackResetNeedsDisplay)
    public func hackResetNeedsDisplay() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        // Don't listen to our subclasses crazy ideas about setContents by going through super.
        super.contents = super.contents
    }

    open override func display() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        hackResetNeedsDisplay()

        if displaySuspended {
            return
        }

        display(asynchronously: displaysAsynchronously)
    }

    @objc(display:)
    public func display(asynchronously: Bool) {
        if bounds.isEmpty {
            attemptedDisplayWhileZeroSized = true
        }

        guard let asyncDelegate = asdkAsyncDelegate, let implementation = asdkInstanceIMP(asyncDelegate, asdkDisplayAsyncLayerSelector) else {
            return
        }
        unsafeBitCast(implementation, to: ASDKDisplayAsyncLayerIMP.self)(asyncDelegate, asdkDisplayAsyncLayerSelector, self, ObjCBool(asynchronously))
    }

    @objc(cancelAsyncDisplay)
    public func cancelAsyncDisplay() {
        assert(Thread.isMainThread, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))

        guard let asyncDelegate = asdkAsyncDelegate, let implementation = asdkInstanceIMP(asyncDelegate, asdkCancelDisplayAsyncLayerSelector) else {
            return
        }
        unsafeBitCast(implementation, to: ASDKCancelDisplayAsyncLayerIMP.self)(asyncDelegate, asdkCancelDisplayAsyncLayerSelector, self)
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
