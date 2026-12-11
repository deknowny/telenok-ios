import Foundation
import TlkModel

/// Where a place in the stories row comes from: the account's own set or one of the others (by its index in
/// `TlkStoryStrip.others`).
public enum TlkStoryStripSource: Equatable, Sendable {
    case account
    case other(Int)
}

/// The gradient a ring's unseen part is drawn with.
public enum TlkStoryRingTint: Equatable, Sendable {
    /// The theme's unseen colours.
    case regular
    /// The theme's close-friends colours (green).
    case closeFriends
    /// A live broadcast: pink to red (`TlkStoryRingLook.liveColors`).
    case live
}

/// What runs on a ring instead of its outline.
public enum TlkStoryRingActivity: Equatable, Sendable {
    /// A story uploads: the arc fills up (0…1).
    case progress(Float)
    /// The author's stories are being opened: a dashed ring turns.
    case loading
}

/// How one avatar's ring and name look in the stories row.
public struct TlkStoryRingLook: Equatable, Sendable {
    /// The live ring's top and bottom colours (0xRRGGBB).
    public static let liveColors: (top: UInt32, bottom: UInt32) = (0xFF3777, 0xFF2D55)

    public let tint: TlkStoryRingTint
    /// The ring is marked as close friends' (also for VoiceOver); never for the own avatar.
    public let isCloseFriends: Bool
    /// The set has stories to open (the own one may have none: then the avatar adds one).
    public let hasStories: Bool
    /// The arcs the ring is split into and how many of them are unseen (a live set is one whole unseen arc).
    public let arcCount: Int
    public let unseenArcCount: Int
    /// The name under the avatar is in the full text colour (otherwise at half its alpha).
    public let hasStrongTitle: Bool
    /// The own avatar with no stories: the "add" badge and its cutout in place of a ring.
    public let showsAddBadge: Bool
    public let activity: TlkStoryRingActivity?
    /// The set has unseen stories (a live set may have none): the unseen gradient, rather than the seen one, colours
    /// the ring's surroundings (the compose pull).
    public let usesUnseenColors: Bool

    public init(tint: TlkStoryRingTint, isCloseFriends: Bool, hasStories: Bool, arcCount: Int, unseenArcCount: Int, hasStrongTitle: Bool, showsAddBadge: Bool, activity: TlkStoryRingActivity?, usesUnseenColors: Bool) {
        self.tint = tint
        self.isCloseFriends = isCloseFriends
        self.hasStories = hasStories
        self.arcCount = arcCount
        self.unseenArcCount = unseenArcCount
        self.hasStrongTitle = hasStrongTitle
        self.showsAddBadge = showsAddBadge
        self.activity = activity
        self.usesUnseenColors = usesUnseenColors
    }
}

/// The stories row's rules: which avatars it shows in which order, which of them fold into the title when the list
/// scrolls, and how each ring looks.
public enum TlkStoryStripPlan {
    /// At most this many avatars fold into the title.
    public static let maximumCollapsedCount = 3

    /// The row's avatars, left to right: the account's own first (unless the row is the hidden list's, the archive),
    /// then the others in the server's order without the account.
    public static func order(_ strip: TlkStoryStrip?, account: TlkPeerID, isHiddenList: Bool) -> [TlkStoryStripSource] {
        guard let strip else {
            return []
        }
        var result: [TlkStoryStripSource] = []
        if !isHiddenList, strip.account != nil {
            result.append(.account)
        }
        for (index, set) in strip.others.enumerated() {
            if set.peer == account {
                continue
            }
            result.append(.other(index))
        }
        return result
    }

    /// The first of the row's avatars that folds into the title: the own avatar folds too when it has something new
    /// to show (unseen or uploading) and the row is long enough.
    public static func collapseStartIndex(_ strip: TlkStoryStrip?, itemCount: Int, isHiddenList: Bool) -> Int {
        if isHiddenList {
            return 0
        }
        guard let strip else {
            return 1
        }
        if itemCount < 3, let account = strip.account, account.storyCount != 0 {
            return 1
        } else if let account = strip.account, account.hasUnseen || account.hasPending {
            return 0
        } else {
            return 1
        }
    }

    /// How many avatars fold into the title.
    public static func collapsedCount(itemCount: Int, collapseStartIndex: Int) -> Int {
        return min(itemCount - collapseStartIndex, self.maximumCollapsedCount)
    }

    /// How the ring of `set` looks. `isAccount`: the set is the account's own (`accountStoryCount` is then the
    /// account's story count, nil when the strip has no own set); `uploadProgress`: the upload running for it;
    /// `isLoading`: its stories are being opened.
    public static func ringLook(_ set: TlkStoryPeerSet, isAccount: Bool, accountStoryCount: Int?, uploadProgress: Float?, isLoading: Bool) -> TlkStoryRingLook {
        var hasCloseFriends = set.hasUnseenCloseFriends
        var hasItems = true
        var activity: TlkStoryRingActivity?
        if isAccount {
            hasItems = (accountStoryCount ?? 0) != 0
            if let uploadProgress {
                activity = .progress(uploadProgress)
            }
            hasCloseFriends = false
        } else if let uploadProgress {
            activity = .progress(uploadProgress)
        } else if isLoading {
            activity = .loading
        }

        let arcs = self.arcCounts(storyCount: set.storyCount, unseenCount: set.unseenCount, hasLive: set.hasLive)
        return TlkStoryRingLook(
            tint: self.tint(hasLive: set.hasLive, isCloseFriends: hasCloseFriends),
            isCloseFriends: hasCloseFriends,
            hasStories: hasItems,
            arcCount: arcs.total,
            unseenArcCount: arcs.unseen,
            hasStrongTitle: self.hasStrongTitle(unseenCount: set.unseenCount, hasLive: set.hasLive, isAccount: isAccount),
            showsAddBadge: isAccount && !hasItems && activity == nil,
            activity: activity,
            usesUnseenColors: set.unseenCount > 0
        )
    }

    /// The unseen part's gradient: live wins over close friends.
    public static func tint(hasLive: Bool, isCloseFriends: Bool) -> TlkStoryRingTint {
        if hasLive {
            return .live
        } else if isCloseFriends {
            return .closeFriends
        } else {
            return .regular
        }
    }

    /// The arcs a ring is split into and how many are unseen: a live set is one whole unseen arc.
    public static func arcCounts(storyCount: Int, unseenCount: Int, hasLive: Bool) -> (total: Int, unseen: Int) {
        if hasLive {
            return (1, 1)
        }
        return (storyCount, unseenCount)
    }

    /// The name under the avatar is in the full text colour: something unseen or live, or the own avatar.
    public static func hasStrongTitle(unseenCount: Int, hasLive: Bool, isAccount: Bool) -> Bool {
        return unseenCount != 0 || hasLive || isAccount
    }
}
