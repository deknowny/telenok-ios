import Foundation
import UIKit
import QuartzCore
import ObjectiveC
import TKRenderMath

// AsyncDisplayKit in Swift (OD-352, group 13): the framework's leaf helpers (the stock's C functions of
// _ASCoreAnimationExtras.h, ASGraphicsContext.h, ASInternalHelpers.h) for TKDisplayNode (Swift/Node).
// Replaced: submodules/AsyncDisplayKit/Source/_ASCoreAnimationExtras.mm, ASGraphicsContext.mm, ASInternalHelpers.mm
// at telenok-main 42591cffda.

// MARK: - _ASCoreAnimationExtras

public func asdkLayerSetResizableContents(_ layer: CALayer, _ image: UIImage?) {
    guard let image else {
        layer.contents = nil
        return
    }
    assert(image.resizingMode == .stretch || image.capInsets == .zero, "Image insets must be all-zero or resizingMode has to be UIImageResizingModeStretch.")

    // The stock's order: contents, scale, rasterization scale, then gravity and centre.
    layer.contents = image.cgImage
    layer.contentsScale = image.scale
    layer.rasterizationScale = image.scale
    let insets = image.capInsets
    let contentsCenter = TKRMath.resizableContentsCenter(imageSize: image.size, top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right)
    layer.contentsGravity = .resize
    layer.contentsCenter = contentsCenter
}

public func asdkContentsGravity(fromContentMode contentMode: UIView.ContentMode) -> NSString? {
    guard let gravity = TKRMath.gravity(forContentMode: contentMode.rawValue) else {
        assert(contentMode == .redraw, "Encountered an unknown contentMode \(contentMode.rawValue).")
        // Redraw is ok to return nil.
        return nil
    }
    return gravity as NSString
}

// The stock's identity cache: the first ContentModeCacheSize gravity objects seen and their modes. The input is almost
// always the same few NSString objects (CALayer hands back what was set), so a pointer match skips the comparison.
private final class ASDKContentModeCache: @unchecked Sendable {
    let lock = NSLock()
    var strings: [NSString] = []
    var modes: [UIView.ContentMode] = []
}

private let asdkContentModeCache = ASDKContentModeCache()

public func asdkContentMode(fromContentsGravity contentsGravity: NSString?) -> UIView.ContentMode {
    let cache = asdkContentModeCache
    if let contentsGravity {
        cache.lock.lock()
        for i in 0 ..< cache.strings.count where cache.strings[i] === contentsGravity {
            let mode = cache.modes[i]
            cache.lock.unlock()
            return mode
        }
        cache.lock.unlock()
    }
    let rawValue = TKRMath.contentMode(forGravity: contentsGravity.map { $0 as String })
    let mode = UIView.ContentMode(rawValue: rawValue) ?? .scaleToFill
    if let contentsGravity, TKRMath.gravity(forContentMode: rawValue) == (contentsGravity as String) {
        cache.lock.lock()
        if cache.strings.count < TKRMath.contentModeCacheSize {
            cache.strings.append(contentsGravity)
            cache.modes.append(mode)
        }
        cache.lock.unlock()
    } else {
        assert(contentsGravity != nil, "nil passed to ASDisplayNodeUIContentModeFromCAContentsGravity; falling back to resize.")
    }
    return mode
}

// MARK: - ASGraphicsContext

// The two shared formats for the default scale (the stock's dispatch_once statics).
private let asdkDefaultRendererFormat: UIGraphicsImageRendererFormat = UIGraphicsImageRendererFormat.preferred()
private let asdkOpaqueRendererFormat: UIGraphicsImageRendererFormat = {
    let format = UIGraphicsImageRendererFormat.preferred()
    format.opaque = true
    return format
}()

// ASGraphicsCreateImage: a UIGraphicsImageRenderer with a fitting format; the image is taken in the completion step,
// so a drawing cancelled at the last moment forms no image.
public func asdkGraphicsCreateImage(_ size: CGSize, _ opaque: ObjCBool, _ scale: CGFloat, _ sourceImage: UIImage?, _ isCancelled: (@convention(block) () -> ObjCBool)?, _ work: @convention(block) () -> Void) -> UIImage? {
    let format: UIGraphicsImageRendererFormat
    if let sourceImage {
        if sourceImage.renderingMode == .alwaysTemplate {
            // A template image draws black and transparent; its own format would be greyscale and could not tint.
            format = UIGraphicsImageRendererFormat.preferred()
        } else {
            format = sourceImage.imageRendererFormat
        }
        // Only the colour space and depth come from the image; opacity and scale are ours.
        format.opaque = opaque.boolValue
        format.scale = scale
    } else if scale == 0 || scale == asdkScreenScale() {
        format = opaque.boolValue ? asdkOpaqueRendererFormat : asdkDefaultRendererFormat
    } else {
        format = UIGraphicsImageRendererFormat.preferred()
        if opaque.boolValue {
            format.opaque = true
        }
        format.scale = scale
    }

    var image: UIImage?
    do {
        try UIGraphicsImageRenderer(size: size, format: format).runDrawingActions({ _ in
            assert(UIGraphicsGetCurrentContext() != nil, tlkLit("lbohoc35ctpy2xygx5d4izfjcbo7x6zwvv7a"))
            work()
        }, completionActions: { rendererContext in
            if isCancelled == nil || !(isCancelled!().boolValue) {
                image = (rendererContext as? UIGraphicsImageRendererContext)?.currentImage
            }
        })
    } catch {
        assertionFailure("Error drawing: \(error)")
    }
    return image
}

// MARK: - ASInternalHelpers

// What a plain UIView's layer reports, read on the main thread by ASInitializeFrameworkMainThread before any node
// needs the defaults on a background thread.
private final class ASDKLayerDefaults: @unchecked Sendable {
    var allowsGroupOpacity: Bool?
    var allowsEdgeAntialiasing: Bool?
}

private let asdkLayerDefaults = ASDKLayerDefaults()

private let asdkInitializeMainThreadOnce: Void = {
    assert(Thread.isMainThread)
    let layer = UIView().layer
    asdkLayerDefaults.allowsGroupOpacity = layer.allowsGroupOpacity
    asdkLayerDefaults.allowsEdgeAntialiasing = layer.allowsEdgeAntialiasing
}()

public func asdkInitializeFrameworkMainThread() {
    _ = asdkInitializeMainThreadOnce
}

// Fixed on first use (the stock's dispatch_once): UIKit's value if read already, else Info.plist, else the default.
private let asdkDefaultAllowsGroupOpacityValue: Bool = {
    if let value = asdkLayerDefaults.allowsGroupOpacity {
        return value
    }
    if let value = Bundle.main.object(forInfoDictionaryKey: tlkLit("rd7dtlbpw2dnspymvl74nwzxdajqc")) as? NSNumber {
        return value.boolValue
    }
    return true
}()

private let asdkDefaultAllowsEdgeAntialiasingValue: Bool = {
    if let value = asdkLayerDefaults.allowsEdgeAntialiasing {
        return value
    }
    if let value = Bundle.main.object(forInfoDictionaryKey: tlkLit("lz6u4f3ua65icwivtme5clnlcnno53jhw44a")) as? NSNumber {
        return value.boolValue
    }
    return false
}()

public func asdkDefaultAllowsGroupOpacity() -> ObjCBool {
    return ObjCBool(asdkDefaultAllowsGroupOpacityValue)
}

public func asdkDefaultAllowsEdgeAntialiasing() -> ObjCBool {
    return ObjCBool(asdkDefaultAllowsEdgeAntialiasingValue)
}

// Whether subclass has its own implementation of selector: a class never overrides itself.
public func asdkSubclassOverridesSelector(_ superclass: AnyClass, _ subclass: AnyClass, _ selector: Selector) -> ObjCBool {
    if superclass === subclass {
        return false
    }
    let superclassMethod = class_getInstanceMethod(superclass, selector)
    let subclassMethod = class_getInstanceMethod(subclass, selector)
    return ObjCBool(superclassMethod != subclassMethod)
}

public func asdkSubclassOverridesClassSelector(_ superclass: AnyClass, _ subclass: AnyClass, _ selector: Selector) -> ObjCBool {
    if superclass === subclass {
        return false
    }
    let superclassMethod = class_getClassMethod(superclass, selector)
    let subclassMethod = class_getClassMethod(subclass, selector)
    return ObjCBool(superclassMethod != subclassMethod)
}

// Runs the block now on the main thread, else queues it there.
public func asdkPerformBlockOnMainThread(_ block: (@convention(block) () -> Void)?) {
    guard let block else {
        return
    }
    if Thread.isMainThread {
        block()
    } else {
        DispatchQueue.main.async(execute: block)
    }
}

// The class named by an ivar's type encoding (`@"UIImage"`), Nil for any other encoding.
public func asdkGetClassFromType(_ type: UnsafePointer<CChar>?) -> AnyClass? {
    guard let type else {
        return nil
    }
    let length = strlen(type)
    let bytes = UnsafeBufferPointer(start: UnsafeRawPointer(type).assumingMemoryBound(to: UInt8.self), count: length)
    guard let name = TKRMath.className(fromTypeEncoding: Array(bytes)) else {
        return nil
    }
    return objc_getClass(name) as? AnyClass
}

// The main screen's scale as a 1×1 image context reports it (the stock's measurement), fixed on first use.
private let asdkScreenScaleValue: CGFloat = {
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 1.0, height: 1.0), true, 0.0)
    let scale = UIGraphicsGetCurrentContext()?.ctm.a ?? 0.0
    UIGraphicsEndImageContext()
    return scale
}()

public func asdkScreenScale() -> CGFloat {
    return asdkScreenScaleValue
}

public func asdkCeilSizeValues(_ s: CGSize) -> CGSize {
    return TKRMath.ceilSizeValues(s, scale: asdkScreenScale())
}

public func asdkCeilPixelValue(_ f: CGFloat) -> CGFloat {
    return TKRMath.ceilPixelValue(f, scale: asdkScreenScale())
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
