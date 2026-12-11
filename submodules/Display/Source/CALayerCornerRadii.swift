import Foundation
import UIKit

/// Four independent corner radii for a layer — what `CALayer.cornerRadius` cannot express, and what
/// a merged chat bubble needs (small radii where it meets its neighbour, full ones on the free side).
public struct Motuman: Equatable {
    public var topLeft: CGFloat
    public var topRight: CGFloat
    public var bottomLeft: CGFloat
    public var bottomRight: CGFloat

    public init(topLeft: CGFloat, topRight: CGFloat, bottomLeft: CGFloat, bottomRight: CGFloat) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomLeft = bottomLeft
        self.bottomRight = bottomRight
    }

    public init(uniform radius: CGFloat) {
        self.init(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius)
    }

    public var isUniform: Bool {
        return self.topLeft == self.topRight && self.topLeft == self.bottomLeft && self.topLeft == self.bottomRight
    }

    public func mapRadii(_ transform: (CGFloat) -> CGFloat) -> Motuman {
        return Motuman(
            topLeft: transform(self.topLeft),
            topRight: transform(self.topRight),
            bottomLeft: transform(self.bottomLeft),
            bottomRight: transform(self.bottomRight)
        )
    }

    /// For the screen's own corner radii (`Vilenilo.screenCornerRadii`): the radii a sheet that reaches the
    /// screen's bottom edge gives its bottom corners, `inset` inside each screen corner, where those corners differ
    /// (iPhone Duo's cover screen: 8pt on the hinge side, 59pt outside). Nil where they are uniform, so a sheet keeps
    /// its own rule (usually one radius derived from `screenCornerRadius`) everywhere else.
    public func sheetBottomCornerRadii(inset: CGFloat) -> (left: CGFloat, right: CGFloat)? {
        if self.isUniform {
            return nil
        }
        return (max(0.0, self.bottomLeft - inset), max(0.0, self.bottomRight - inset))
    }
}

/// PRIVATE API. `CALayer` carries an undocumented `cornerRadii` property alongside the public
/// `cornerRadius`; it is a real animatable Core Animation property, so it composites with the layer
/// and needs no mask (a mask forces an offscreen pass and does not animate with the layer).
///
/// The struct layout is taken from QuartzCore's own Objective-C type encoding, which names and orders
/// the fields — do NOT reorder these from memory:
///
///     {CACornerRadii = "minXMaxY"{CGSize} "maxXMaxY"{CGSize} "maxXMinY"{CGSize} "minXMinY"{CGSize}}
///
/// Two things that encoding settles and intuition gets wrong: each corner is a **CGSize**, not a
/// CGFloat (the radii are elliptical, like SwiftUI's `UnevenRoundedRectangle`), and the fields are
/// ordered bottom-left, bottom-right, top-right, top-left in UIKit terms — a layer's y grows
/// downward, so `minY` is the TOP edge.
///
/// Nothing here sends a private selector: the value is boxed with the public
/// `NSValue(bytes:objCType:)` using that encoding, and applied through KVC, which `CALayer` supports
/// for its animatable properties. Only the property *name* is private, so a future OS that drops it
/// degrades to `cornerRadiiSupported == false` rather than crashing.
private let cornerRadiiObjCType = tlkLit("oq7qatjvfya5b5xzlmrdijomlfev7kgrb5r6rf6xsdn3vs2hqexjh75cohohqqkcy5lfibndoh7kfrkxaztvnl6h6jtnryhb")

private let cornerRadiiKey = "cornerRadii"

public extension Motuman {
    /// Boxed in Core Animation's field order. Used for both the KVC set and the animation's
    /// from/to values, so the two cannot disagree about the layout.
    var boxedValue: NSValue {
        var fields: [CGSize] = [
            CGSize(width: self.bottomLeft, height: self.bottomLeft),    // minXMaxY
            CGSize(width: self.bottomRight, height: self.bottomRight),  // maxXMaxY
            CGSize(width: self.topRight, height: self.topRight),        // maxXMinY
            CGSize(width: self.topLeft, height: self.topLeft)           // minXMinY
        ]
        return NSValue(bytes: &fields, objCType: cornerRadiiObjCType)
    }

    /// Decodes a value read back off a layer. Returns nil when the box is not a `CACornerRadii` —
    /// checking the encoding rather than trusting it is what keeps a future layout change from being
    /// reinterpreted as four garbage doubles.
    init?(boxedValue value: NSValue) {
        guard strcmp(value.objCType, cornerRadiiObjCType) == 0 else {
            return nil
        }
        var fields = [CGSize](repeating: CGSize(), count: 4)
        value.getValue(&fields, size: MemoryLayout<CGSize>.stride * 4)
        // Field order per the encoding: minXMaxY, maxXMaxY, maxXMinY, minXMinY.
        self.init(
            topLeft: fields[3].width,
            topRight: fields[2].width,
            bottomLeft: fields[0].width,
            bottomRight: fields[1].width
        )
    }
}

public extension CALayer {
    /// Whether this OS exposes the private per-corner radii property. Probed once against `CALayer`
    /// itself rather than assumed from an OS version, since the property is not API and could be
    /// withdrawn independently of any version we could test for.
    static let cornerRadiiSupported: Bool = {
        return CALayer.instancesRespond(to: NSSelectorFromString("setCornerRadii:"))
    }()

    /// The layer's current four radii, read back through KVC — so an in-flight animation can be
    /// resumed from `presentation()?.cornerRadii` exactly like any ordinary layer property, rather
    /// than from a shadow copy the caller has to keep in sync.
    ///
    /// Not named to shadow anything: Swift cannot see the private ObjC property (it is in no header),
    /// so this is the only `cornerRadii` in scope and `value(forKey:)` reaches the real one.
    var cornerRadii: Motuman? {
        guard CALayer.cornerRadiiSupported, let value = self.value(forKey: cornerRadiiKey) as? NSValue else {
            return nil
        }
        return Motuman(boxedValue: value)
    }

    /// Applies four radii without animation. No-op when unsupported — callers that need a guaranteed
    /// clip must check `CALayer.cornerRadiiSupported` and fall back to a mask.
    func setCornerRadii(_ radii: Motuman) {
        guard CALayer.cornerRadiiSupported else {
            return
        }
        self.setValue(radii.boxedValue, forKey: cornerRadiiKey)
    }

    var cornerRadiiKeyPath: String {
        return cornerRadiiKey
    }

    /// Applies `radii` where given and the OS has per-corner radii, and returns true. Otherwise returns false, so the
    /// caller applies its single `cornerRadius` as before, after undoing any per-corner radii this layer still has
    /// (a posture change from iPhone Duo's cover screen to one with uniform corners).
    func applyCornerRadiiIfNeeded(_ radii: Motuman?) -> Bool {
        if let radii, CALayer.cornerRadiiSupported {
            self.setCornerRadii(radii)
            return true
        }
        if let current = self.cornerRadii, !current.isUniform {
            self.setCornerRadii(Motuman(uniform: self.cornerRadius))
        }
        return false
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
