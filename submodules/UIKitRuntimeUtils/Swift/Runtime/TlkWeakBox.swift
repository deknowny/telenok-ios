import Foundation

/// A weak reference kept as an associated object (which can only retain): replaces TlkBag.h's
/// TlkWeakMake/TlkWeakValue, which replaced the stock NSWeakReference
/// (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/NSWeakReference.m@42591cffda). The box is retained, the
/// object is not: once it goes, `value` is nil.
public final class TlkWeakBox {
    public private(set) weak var value: AnyObject?

    public init(_ value: AnyObject?) {
        self.value = value
    }

    /// The object behind a box read back from an associated object; anything else (or nil) — nil.
    public static func value(of reference: Any?) -> AnyObject? {
        return (reference as? TlkWeakBox)?.value
    }
}
