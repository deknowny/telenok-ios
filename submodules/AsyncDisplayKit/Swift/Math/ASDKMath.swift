import Foundation
import CoreGraphics

// AsyncDisplayKit in Swift (OD-352, group 13): the arithmetic of the framework's leaf helpers on Foundation and Core
// Graphics only, so it runs as a Mac host test. AsyncDisplayKitCore applies it with UIKit.
// Stock: submodules/AsyncDisplayKit/Source at telenok-main
// 42591cffda (_ASCoreAnimationExtras.mm, ASInternalHelpers.mm).

public enum TKRMath {
    // FLT_EPSILON as the stock's CGFloat expression widened it: `f - FLT_EPSILON` with f a double.
    public static let floatEpsilon = CGFloat(Float.ulpOfOne)

    // ASCeilPixelValue: ceil((f - FLT_EPSILON) * scale) / scale (ASInternalHelpers.mm@42591cffda).
    public static func ceilPixelValue(_ f: CGFloat, scale: CGFloat) -> CGFloat {
        return ceil((f - floatEpsilon) * scale) / scale
    }

    // ASCeilSizeValues: both sides through ceilPixelValue.
    public static func ceilSizeValues(_ s: CGSize, scale: CGFloat) -> CGSize {
        return CGSize(width: ceilPixelValue(s.width, scale: scale), height: ceilPixelValue(s.height, scale: scale))
    }

    // UIViewContentMode raw values (UIView.h), so this file stays off UIKit.
    public enum ContentMode {
        public static let scaleToFill = 0
        public static let scaleAspectFit = 1
        public static let scaleAspectFill = 2
        public static let redraw = 3
        public static let center = 4
        public static let top = 5
        public static let bottom = 6
        public static let left = 7
        public static let right = 8
        public static let topLeft = 9
        public static let topRight = 10
        public static let bottomLeft = 11
        public static let bottomRight = 12
    }

    // The stock's UIContentModeCAGravityLUT in its order (_ASCoreAnimationExtras.mm@42591cffda); the strings are the
    // values of QuartzCore's kCAGravity* constants. Top and bottom swap: a layer's gravity is in flipped coordinates.
    public static let contentModeGravityTable: [(contentMode: Int, gravity: String)] = [
        (ContentMode.scaleToFill, "resize"),
        (ContentMode.scaleAspectFit, "resizeAspect"),
        (ContentMode.scaleAspectFill, tlkLit("dc4q2ativu6f2zdbzbz7jp6z7u")),
        (ContentMode.center, "center"),
        (ContentMode.top, "bottom"),
        (ContentMode.bottom, "top"),
        (ContentMode.left, "left"),
        (ContentMode.right, "right"),
        (ContentMode.topLeft, "bottomLeft"),
        (ContentMode.topRight, "bottomRight"),
        (ContentMode.bottomLeft, "topLeft"),
        (ContentMode.bottomRight, "topRight"),
    ]

    // ASDisplayNodeCAContentsGravityFromUIContentMode: nil for redraw (and for an unknown mode, as the stock with its
    // assertion off).
    public static func gravity(forContentMode contentMode: Int) -> String? {
        for entry in contentModeGravityTable where entry.contentMode == contentMode {
            return entry.gravity
        }
        return nil
    }

    // ASDisplayNodeUIContentModeFromCAContentsGravity without the identity cache: scaleToFill for an unknown or nil
    // gravity (the stock's fallback with assertions off).
    public static func contentMode(forGravity gravity: String?) -> Int {
        if let gravity {
            for entry in contentModeGravityTable where entry.gravity == gravity {
                return entry.contentMode
            }
        }
        return ContentMode.scaleToFill
    }

    // The stock's cache size in ASDisplayNodeUIContentModeFromCAContentsGravity (ContentModeCacheSize).
    public static let contentModeCacheSize = 10

    // ASLayerSetResizableContents' fudges, float literals (0.49f, 0.02f) widened to CGFloat with the float's rounding.
    public static let resizableHalfPixelFudge = CGFloat(Float(0.49))
    public static let resizableOtherPixelFudge = CGFloat(Float(0.02))

    // The stretched centre of a resizable image in unit coordinates (ASLayerSetResizableContents); a direction without
    // insets stays whole. Insets are (top, left, bottom, right) as UIEdgeInsets.
    public static func resizableContentsCenter(imageSize: CGSize, top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) -> CGRect {
        var contentsCenter = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
        if left > 0 || right > 0 {
            contentsCenter.origin.x = (left + resizableHalfPixelFudge) / imageSize.width
            contentsCenter.size.width = (imageSize.width - (left + right + 1.0) + resizableOtherPixelFudge) / imageSize.width
        }
        if top > 0 || bottom > 0 {
            contentsCenter.origin.y = (top + resizableHalfPixelFudge) / imageSize.height
            contentsCenter.size.height = (imageSize.height - (top + bottom + 1.0) + resizableOtherPixelFudge) / imageSize.height
        }
        return contentsCenter
    }

    // ASGetClassFromType: the class name inside an ivar's type encoding, `@"UIImage"` -> `UIImage`; nil for anything
    // that is not an object type with a class (`@`, `@?`, scalars) or is shorter than three bytes.
    public static func className(fromTypeEncoding type: [UInt8]) -> String? {
        guard type.count >= 2, type[0] == UInt8(ascii: "@"), type[1] == UInt8(ascii: "\"") else {
            return nil
        }
        guard type.count >= 3 else {
            return nil
        }
        // type[2..(end-1)]: the stock copies typeLength - 3 bytes from offset 2.
        return String(decoding: type[2 ..< type.count - 1], as: UTF8.self)
    }

    // ASMeasureMath.h@42591cffda: what a layer accepts as bounds (_TKDisplayLayer -setBounds:). Size sides normal or
    // zero, not negative, under CGFLOAT_MAX / 2; origin coordinates normal or zero and under 10 000 000 (negative ok).
    public static func pointsValidForLayout(_ points: CGFloat) -> Bool {
        return (points.isNormal || points == 0.0) && points >= 0.0 && points < (CGFloat.greatestFiniteMagnitude / 2.0)
    }

    public static func positionPointsValidForLayout(_ points: CGFloat) -> Bool {
        return (points.isNormal || points == 0.0) && points < 10000000.0
    }

    public static func rectValidForLayout(_ rect: CGRect) -> Bool {
        return positionPointsValidForLayout(rect.origin.x) && positionPointsValidForLayout(rect.origin.y) && pointsValidForLayout(rect.size.width) && pointsValidForLayout(rect.size.height)
    }

    // ASBoundsAndPositionForFrame (ASInternalHelpers.h@369927abcd): the bounds keep the layer's origin and take the
    // frame's size; the position is the frame's point under the anchor.
    public static func boundsAndPosition(forFrame rect: CGRect, origin: CGPoint, anchorPoint: CGPoint) -> (bounds: CGRect, position: CGPoint) {
        let bounds = CGRect(origin: origin, size: rect.size)
        let position = CGPoint(x: rect.origin.x + rect.size.width * anchorPoint.x,
                               y: rect.origin.y + rect.size.height * anchorPoint.y)
        return (bounds, position)
    }

    // _ASPendingState -setBounds: / -setPosition: (_ASPendingState.mm@369927abcd): a NaN component becomes 0 after the
    // assertion; anything else, infinities included, is kept.
    public static func zeroingNaN(_ value: CGFloat) -> CGFloat {
        return value.isNaN ? 0.0 : value
    }

    // _ASPendingState -init (_ASPendingState.mm@369927abcd): the CALayer/UIView defaults a pending state starts from.
    public enum PendingStateDefaults {
        // [UIColor colorWithRed:0.0 green:0.478 blue:1.0 alpha:1.0]
        public static let tintRGBA: (CGFloat, CGFloat, CGFloat, CGFloat) = (0.0, 0.478, 1.0, 1.0)
        // shadowColor and borderColor: CGColorCreate(device RGB, {0,0,0,1})
        public static let blackRGBA: [CGFloat] = [0.0, 0.0, 0.0, 1.0]
        public static let shadowOffset = CGSize(width: 0.0, height: -3.0)
        public static let shadowRadius: CGFloat = 3.0
        public static let shadowOpacity: CGFloat = 0.0
        public static let anchorPoint = CGPoint(x: 0.5, y: 0.5)
        public static let unitRect = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
        public static let alpha: CGFloat = 1.0
        public static let contentsScale: CGFloat = 1.0
        public static let rasterizationScale: CGFloat = 1.0
        public static let opaque = true
        public static let userInteractionEnabled = true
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
