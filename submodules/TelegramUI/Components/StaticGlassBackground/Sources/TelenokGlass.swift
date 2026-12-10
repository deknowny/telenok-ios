import Foundation

/// Telenok: the one switch between Telenok's solid plates and Telegram's own Liquid Glass (owner 24.11, hub 12946:
/// «переключатель, который возвращает нативный Liquid Glass Telegram»). Settings → Appearance → «Стекло Telegram»
/// writes UserDefaults `telenok.nativeGlass`; TELENOK_NATIVE_GLASS=1/0 at launch overrides it. Off by default: the
/// Telenok style's plates, capsule tab bar and flat edges (OD-278). On: every place that swaps glass for a plate —
/// GlassBackgroundView, Velalu, the liquid lens, EdgeEffectView, the tab bar — takes Telegram's path.
/// Only the glass follows it; the rest of the Telenok style (no Calls tab, the account picture tab, the compose glyph)
/// stays under `telenok.style`.
///
/// Every reader decides once at launch (views pick their glass when they are made), so a change applies after a
/// restart; the settings row says so. Liquid Glass exists from iOS 26; below it the switch is hidden and reads off.
public enum TelenokGlass {
    public static let nativeGlassKey = "telenok.nativeGlass"

    public static var isAvailable: Bool {
        if #available(iOS 26.0, *) {
            return true
        }
        return false
    }

    /// The stored choice, read live: what the next launch will use.
    public static var nativeGlassRequested: Bool {
        return TelenokGlass.isAvailable && UserDefaults.standard.bool(forKey: TelenokGlass.nativeGlassKey)
    }

    public static func setNativeGlassRequested(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: TelenokGlass.nativeGlassKey)
    }

    /// The Telenok style as a whole (`telenok.style`, TELENOK_STYLE=0 turns it off for comparisons).
    public static let styleOn: Bool = ProcessInfo.processInfo.environment["TELENOK_STYLE"] != "0" && (UserDefaults.standard.object(forKey: "telenok.style") as? Bool ?? true)

    /// Telegram's Liquid Glass in this launch.
    public static let nativeGlassAtLaunch: Bool = {
        guard TelenokGlass.isAvailable else {
            return false
        }
        if let value = ProcessInfo.processInfo.environment["TELENOK_NATIVE_GLASS"] {
            return value == "1"
        }
        return UserDefaults.standard.bool(forKey: TelenokGlass.nativeGlassKey)
    }()

    /// Telenok's plates stand in for glass in this launch: the style is on and the native glass is not chosen.
    public static let platesReplaceGlass: Bool = TelenokGlass.styleOn && !TelenokGlass.nativeGlassAtLaunch
}
