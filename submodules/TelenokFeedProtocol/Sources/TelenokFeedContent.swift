import Foundation

/// What the feed shows (OD-340): the reader's subscriptions alone, newest first, read on the device. There are no tabs,
/// no recommendations and no topics, so the screen decides only between the outlines of cards while the first posts
/// load, the posts, and the empty state when the reader follows no channel or none of them has posted.
public enum TelenokFeedContent {
    public enum Display: Equatable {
        /// The outlines of cards: nothing to show yet and the subscriptions are still being read.
        case loading
        case posts
        /// «Подпишитесь на каналы — их посты появятся здесь», a tap opens the channel search.
        case empty
    }

    /// `posts`: the cards the feed has now (hidden ones left out); `isLoading`: the subscriptions are still being read.
    /// Posts already in show at once, even while older ones load.
    public static func display(posts: Int, isLoading: Bool) -> Display {
        if posts > 0 {
            return .posts
        }
        return isLoading ? .loading : .empty
    }

    /// The empty state is a row of the list (with the line that opens the channel search), not a label over it: the
    /// list then has something to pull, so pull to refresh works on an empty feed too.
    public static func hasEmptyRow(_ display: Display) -> Bool {
        return display == .empty
    }

    /// Pull to refresh works once the feed has read the subscriptions: over posts (even while older ones load) and over
    /// the empty state; not over the outlines of the first load.
    public static func canRefresh(_ display: Display) -> Bool {
        return display != .loading
    }
}
