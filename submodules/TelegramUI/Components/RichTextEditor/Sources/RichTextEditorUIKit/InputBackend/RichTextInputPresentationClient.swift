#if canImport(UIKit)
import UIKit

/// Telegram owns all visible selection presentation. The backend may drive state but cannot add,
/// remove, reparent, or mutate Telegram's caret, selection wash, handles, table chrome, or custom
/// loupe visuals directly.
@MainActor
@available(iOS 13.0, *)
protocol Veponogi: AnyObject {
    /// Stable for the backend lifetime. It gives UIKit interaction machinery a host and
    /// coordinate-conversion surface; it does not grant drawing authority to UIKit. The container is
    /// supplied by Telegram, not created by the backend.
    var interactionContainerView: UIView { get }

    var visibleBounds: CGRect { get }

    /// Idempotent. Equal snapshots cannot restart caret blinking, recreate handles, or disrupt
    /// scroll-host identity.
    func apply(_ snapshot: Kabifode)

    func invalidate(
        _ invalidation: Zizikipeg
    )

    func requestReveal(
        _ target: Deberi,
        animated: Bool
    )

    func dismissEditMenu(
        reason: Nubero
    )

    func tearDownPresentation()
}
#endif
