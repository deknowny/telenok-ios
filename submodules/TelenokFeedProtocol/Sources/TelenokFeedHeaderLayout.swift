import Foundation
import CoreGraphics

/// The feed's top geometry (owner 03.12, hub 16002): no large title. The posts start right under the status bar;
/// while the refresh runs the list holds `hold` lower, and a connection line (when there is one) sits above the posts.
public enum TelenokFeedHeaderLayout {
    /// The title's height: none.
    public static let titleHeight: CGFloat = 0.0
    /// The gap kept above the first post (the list's own, as it was under the title).
    public static let contentGap: CGFloat = 8.0

    /// The list's top inset: the safe area's top (the status bar), the held refresh gap, the connection line's height
    /// and the stock gap.
    public static func listTopInset(statusBarHeight: CGFloat, refreshHold: CGFloat, connectionLineHeight: CGFloat) -> CGFloat {
        return statusBarHeight + TelenokFeedHeaderLayout.titleHeight + refreshHold + connectionLineHeight + TelenokFeedHeaderLayout.contentGap
    }

    /// The connection line's top: right under the status bar and the held gap.
    public static func connectionLineTop(statusBarHeight: CGFloat, refreshHold: CGFloat) -> CGFloat {
        return statusBarHeight + refreshHold
    }
}
