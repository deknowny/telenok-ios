import Foundation

/// What one reaction chosen on a feed post does, as a chat message does it (ChatController's `updateMessageReaction`
/// and the context menu's `reactionSelected`): the one already chosen comes off, another goes on in its place (the
/// feed keeps one reaction per reader, as a chat does without Premium). A reaction the channel does not allow, or a
/// post that takes none, opens the post's menu instead (a double tap in a chat does the same). Generic over the
/// reaction, so it is tested on the host.
public enum TelenokReactionChoice {
    public struct Outcome<Reaction: Hashable>: Equatable {
        /// The reader's reactions after the choice (what is sent).
        public var updated: [Reaction]
        /// The reaction the choice took off (its button plays the chat's dismiss animation).
        public var removed: Reaction?
        /// The reaction goes on and the post had no button for it yet: the new button grows in as the chat's does
        /// (`dismissWithReaction`'s `animateTargetContainer`).
        public var isFirst: Bool
        /// Nothing is sent: the post's menu opens instead.
        public var opensMenu: Bool

        public init(updated: [Reaction], removed: Reaction?, isFirst: Bool, opensMenu: Bool) {
            self.updated = updated
            self.removed = removed
            self.isFirst = isFirst
            self.opensMenu = opensMenu
        }

        /// The reaction went on.
        public var added: Bool {
            return !self.opensMenu && self.removed == nil && !self.updated.isEmpty
        }
    }

    /// `selected`: the reader's reactions on the post now; `present`: every reaction the post shows (anyone's);
    /// `allowed`: the reactions the channel allows (nil: any); `canAdd`: the post takes reactions at all.
    public static func choose<Reaction: Hashable>(_ chosen: Reaction, selected: [Reaction], present: [Reaction], allowed: Set<Reaction>?, canAdd: Bool) -> Outcome<Reaction> {
        if selected.contains(chosen) {
            return Outcome(updated: selected.filter { $0 != chosen }, removed: chosen, isFirst: false, opensMenu: false)
        }
        if !canAdd {
            return Outcome(updated: selected, removed: nil, isFirst: false, opensMenu: true)
        }
        if let allowed, !allowed.contains(chosen) {
            return Outcome(updated: selected, removed: nil, isFirst: false, opensMenu: true)
        }
        return Outcome(updated: [chosen], removed: nil, isFirst: !present.contains(chosen), opensMenu: false)
    }

    /// The dismissed reaction's button goes with it when the reader's was its only count (the chat's `hideNode`).
    public static func hidesRemovedButton(count: Int) -> Bool {
        return count <= 1
    }
}
