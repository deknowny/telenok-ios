import Foundation
import CoreGraphics

/// «↑ Новые посты» (lead 01.12, owner: «делай как лучше»): new posts come in at the top of the feed live; a reader
/// who has scrolled down would not see them, so a pill at the top says so. A tap takes the feed to its top and the pill
/// goes; scrolling back to the top takes it away too. TelenokFeedScreen draws it.
public struct TelenokFeedNewPosts: Equatable {
    /// How far past the list's top (points) the reader has to be for new posts to be out of sight: closer, they come
    /// in on screen.
    public static let awayDistance: CGFloat = 160.0

    public private(set) var isShown = false

    public init() {
    }

    /// `offset`: how far the list's top is above the screen's (ListView's visibleContentOffset; nil when the top is
    /// so far up the list does not know).
    public static func isAway(offset: CGFloat?) -> Bool {
        guard let offset else {
            return true
        }
        return offset > TelenokFeedNewPosts.awayDistance
    }

    /// How many posts came in over the post that was first: none on the first load, when the first post went (hidden,
    /// left the channel) or when only older ones were added at the bottom.
    public static func newAbove<Id: Hashable>(previous: [Id], current: [Id]) -> Int {
        guard let first = previous.first, let index = current.firstIndex(of: first) else {
            return 0
        }
        let old = Set(previous)
        return current[..<index].filter { !old.contains($0) }.count
    }

    /// The feed's posts changed: the pill shows if new ones came in over the top while the reader is away from it.
    public mutating func postsChanged<Id: Hashable>(previous: [Id], current: [Id], offset: CGFloat?) {
        if TelenokFeedNewPosts.newAbove(previous: previous, current: current) > 0 && TelenokFeedNewPosts.isAway(offset: offset) {
            self.isShown = true
        }
    }

    /// The list moved: back at the top, the new posts are in sight and the pill goes.
    public mutating func scrolled(offset: CGFloat?) {
        if !TelenokFeedNewPosts.isAway(offset: offset) {
            self.isShown = false
        }
    }

    /// The pill was tapped: it goes, and the feed scrolls to its top.
    public mutating func tapped() {
        self.isShown = false
    }
}
