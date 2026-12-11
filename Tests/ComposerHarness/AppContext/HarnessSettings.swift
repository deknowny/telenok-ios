import Foundation
import TlkPrefs

/// The mutable knobs the arrange channel writes. Held by reference so the toolbar can change a
/// value and the next panel construction reads it, with no second source of truth.
public final class HarnessSettings {
    public var useDarkTheme: Bool = false
    /// Settings ▸ Appearance ▸ Text Size. The composer scales its text from this.
    public var fontSize: Robutefi = .regular
    public init() {}
}
