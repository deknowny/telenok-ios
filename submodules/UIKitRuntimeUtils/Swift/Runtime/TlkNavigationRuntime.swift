import Foundation

// UIViewController (Navigation)'s logic that needs neither UIKit nor Core Animation, host-tested on the Mac
// (TlkNavigationRuntimeTests). Stock: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIViewController+Navigation.m@42591cffda.

/// The constants and rules of CALayer -addAnimation:forKey:'s spring override (ComponentFlow's Transition pushes an
/// override around its layer changes). Animations 1-to-1 (hub 15568): the values are the stock's exactly.
public enum TlkLayerAnimationOverride {
    /// The stock's default curve for spring animations under an override without parameters:
    /// `[[CAMediaTimingFunction alloc] initWithControlPoints:0.380 :0.700 :0.125 :1.000]`.
    public static let defaultCurveControlPoints: (Float, Float, Float, Float) = (0.380, 0.700, 0.125, 1.000)
    /// UIKit's own glass spring (iOS 26+): left as it is.
    public static let nativeGlassSpringDuration: Double = 0.3832
    /// The app's own springs (makeSpringAnimationImpl's 0.5 s): left as they are.
    public static let ownSpringDuration: Double = 0.5
    /// `ABS(anim.duration - x) <= 0.0001`.
    public static let durationTolerance: Double = 0.0001

    /// Whether an override without parameters swaps a spring of `duration` for the default curve.
    public static func defaultCurveApplies(duration: Double, isNativeGlass: Bool) -> Bool {
        if isNativeGlass && abs(duration - nativeGlassSpringDuration) <= durationTolerance {
            return false
        }
        if abs(duration - ownSpringDuration) <= durationTolerance {
            return false
        }
        return true
    }

    /// The speed factor the simulator's slow animations need: `1 / k`, unless `k` is 0 or 1.
    public static func speedFactor(durationFactor k: Float) -> Float {
        if k != 0.0 && k != 1.0 {
            return 1.0 / k
        }
        return 1.0
    }

    /// The speed of the spring made for a spring override: the source's speed scaled by the made spring's settling
    /// duration over the override's duration (the stock computed the simulator factor here and did not use it).
    public static func springOverrideSpeed(sourceSpeed: Float, madeDuration: Double, overrideDuration: Double) -> Float {
        return sourceSpeed * Float(madeDuration / overrideDuration)
    }
}

/// The stock's TGEncodeText: every UTF-16 unit shifted by `key` — the private class, filter and key names the glass
/// overrides look up are kept shifted in the binary, as the stock kept them.
public func tlkShiftedText(_ string: String, _ key: Int) -> String {
    let units = string.utf16.map { UInt16(truncatingIfNeeded: Int($0) + key) }
    return String(decoding: units, as: UTF16.self)
}

/// The glass container settings of UIViewController+Navigation.m's TlkGlassContainerParams: every luma UIKit reports
/// below the container is clamped to [lumaMin, lumaMax]; a blur radius above 0 replaces the glass filter's own.
public struct TlkGlassContainerParams: Equatable {
    public var lumaMin: Double
    public var lumaMax: Double
    public var blurRadius: Double

    public init(lumaMin: Double, lumaMax: Double, blurRadius: Double) {
        self.lumaMin = lumaMin
        self.lumaMax = lumaMax
        self.blurRadius = blurRadius
    }

    /// `MIN(MAX(luma, lumaMin), lumaMax)`.
    public func clampLuma(_ luma: Double) -> Double {
        return min(max(luma, self.lumaMin), self.lumaMax)
    }

    /// How far up from a backdrop view the luma hook looks for a container (levels 0...10).
    public static let lumaSearchDepth = 10
    /// How far up the blur radius is looked for (12 views), and how deep TlkGlassApplyBlurRadius walks layers (0...12).
    public static let blurSearchViewCount = 12
    public static let blurApplyLayerDepth = 12
}

/// App-bound domains a web view of ours currently trusts, counted per domain: each `allow` adds one hold and its
/// release drops that one hold (once, however often it is called); a domain leaves the list with its last hold.
/// The list is what NSBundle answers for `WKAppBoundDomains` (sorted), the hook reads it from any thread.
public final class TlkWebAllowedDomains {
    public static let shared = TlkWebAllowedDomains()

    private let lock = NSLock()
    private let holds = NSCountedSet()

    public init() {
    }

    public func allow(_ domain: String) -> () -> Void {
        let key = domain
        self.lock.lock()
        self.holds.add(key)
        self.lock.unlock()

        var released = false
        return { [self] in
            self.lock.lock()
            if !released {
                released = true
                self.holds.remove(key)
            }
            self.lock.unlock()
        }
    }

    public func sorted() -> [String] {
        self.lock.lock()
        let domains = self.holds.allObjects.compactMap { $0 as? String }
        self.lock.unlock()
        return domains.sorted { ($0 as NSString).compare($1) == .orderedAscending }
    }
}
