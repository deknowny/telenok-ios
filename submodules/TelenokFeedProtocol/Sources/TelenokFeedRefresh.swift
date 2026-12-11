import Foundation
import CoreGraphics

/// The feed's pull to refresh (owner 01.12, hub 15274: as in iOS's own feeds): when a pull starts it, how the spinner
/// comes in, and which channels it asks for news. TelenokFeedScreen draws it.
public enum TelenokFeedRefresh {
    /// How far past the list's top a pull starts the refresh (UIRefreshControl's distance, about).
    public static let threshold: CGFloat = 88.0
    /// How much lower the list holds while the refresh runs: the spinner's room.
    public static let holdHeight: CGFloat = 48.0
    /// At most this many of the feed's channels are polled by one refresh.
    public static let channelLimit = 20

    /// A pull starts the refresh while the finger is still down, once past the threshold, as UIRefreshControl does;
    /// never a second one while one runs, and not before the feed has loaded.
    public static func shouldBegin(pull: CGFloat, isDragging: Bool, isRefreshing: Bool, isLoaded: Bool) -> Bool {
        return isLoaded && isDragging && !isRefreshing && pull >= TelenokFeedRefresh.threshold
    }

    /// The spinner's opacity for the gap over the title (`gap`, points) it sits in: none until it fits, full at 60 %
    /// of the threshold; while the refresh runs it shows whenever it fits.
    public static func indicatorAlpha(gap: CGFloat, indicatorHeight: CGFloat, isRefreshing: Bool) -> CGFloat {
        if isRefreshing {
            return gap > indicatorHeight ? 1.0 : 0.0
        }
        return max(0.0, min(1.0, (gap - indicatorHeight) / (TelenokFeedRefresh.threshold * 0.6)))
    }

    /// The channels a refresh polls: the feed's own, in the feed's order (newest posts first), each once, at most
    /// `channelLimit`.
    public static func channels<Id: Hashable>(of ids: [Id]) -> [Id] {
        var seen = Set<Id>()
        var result: [Id] = []
        for id in ids where !seen.contains(id) {
            seen.insert(id)
            result.append(id)
            if result.count == TelenokFeedRefresh.channelLimit {
                break
            }
        }
        return result
    }
}
