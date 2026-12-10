import Foundation

/// A tap on a feed card, as a tap on a message in a chat (ChatMessageBubbleItemNode's TapLongTapOrDoubleTapGestureRecognizer):
/// what opens on a single tap (a link in the text, the channel's face and name, a link preview) opens at once; anywhere
/// else — the text, the media, the card's empty space — the card waits for a second tap, and a double tap is the
/// reader's quick reaction.
///
/// The recogniser waits 0.16 s after the first lift. In a chat a second tap that comes later costs nothing (a single tap on
/// plain text does nothing there), but on a card a single tap opens the post, expands the text or opens the media: a
/// slightly slow double tap on the text left the feed for the channel (lead 30.11, ~1 in 3). So the card holds what a
/// single tap there does for `lateSecondTapWindow` more, and a touch beginning on the card within it is the second tap
/// of a double tap: the held action is dropped and the tap, once lifted, is the reaction. Foundation only, so it is
/// tested on the host.
public enum TelenokFeedCardTaps {
    /// Where on a card a touch lands.
    public enum Area: Equatable {
        /// The card's own buttons (comments, «Открыть в Telegram», join): they take their touches.
        case button
        /// The channel's avatar, name and subtitle.
        case header
        /// A link in the post's text.
        case textLink
        /// The link preview block.
        case linkPreview
        /// A photo, a video or a GIF the card draws.
        case media
        /// The post's text, without a link under the finger.
        case text
        /// The post's text, cut: a single tap shows the rest.
        case cutText
        /// Telegram's bubble the card hosts: it answers its own taps (play, a file, a place); its recogniser fails
        /// elsewhere and the card takes the touch.
        case bubble
        /// Anywhere else on the card.
        case card
    }

    /// What the card's recogniser waits for after a touch begins (TapLongTapOrDoubleTapGestureRecognizerAction).
    public enum Wait: Equatable {
        /// The touch is not the card's.
        case fail
        /// A single tap, at once on the lift.
        case singleTap
        /// A moment for a second tap.
        case doubleTap
    }

    /// What the recogniser reports.
    public enum Gesture: Equatable {
        case tap
        case doubleTap
    }

    /// What the card does.
    public enum Action: Equatable {
        case none
        case openChannel
        case openTextLink
        case openLinkPreview
        /// The picture opens in the viewer (a picture that is a link preview's opens the link).
        case openMedia
        case expandText
        case openPost
        /// The reader's default reaction.
        case react
    }

    /// How long after the recogniser's single tap the card still takes a touch as the second tap of a double tap.
    public static let lateSecondTapWindow: Double = 0.22
    /// How long a late second tap may stay down and still be a tap (the recogniser asks once on the touch and once on
    /// the lift).
    public static let secondTapTouchLimit: Double = 0.5

    /// What a touch in `area` waits for. `isFeed`: the feed's card (a thread's post has no double tap).
    public static func wait(area: Area, isFeed: Bool) -> Wait {
        switch area {
        case .button:
            return .fail
        case .header, .textLink, .linkPreview:
            return .singleTap
        case .media, .text, .cutText, .bubble, .card:
            return isFeed ? .doubleTap : .singleTap
        }
    }

    /// What `gesture` in `area` does.
    public static func action(_ gesture: Gesture, area: Area, isFeed: Bool) -> Action {
        if case .button = area {
            return .none
        }
        switch gesture {
        case .doubleTap:
            return isFeed ? .react : .none
        case .tap:
            switch area {
            case .button, .bubble:
                return .none
            case .header:
                return .openChannel
            case .textLink:
                return .openTextLink
            case .linkPreview:
                return .openLinkPreview
            case .media:
                return .openMedia
            case .cutText:
                return .expandText
            case .text, .card:
                return .openPost
            }
        }
    }

    /// Whether a single tap's `action` is held for a late second tap: what the card waited a double tap for.
    public static func holds(_ action: Action, area: Area, isFeed: Bool) -> Bool {
        if case .none = action {
            return false
        }
        return wait(area: area, isFeed: isFeed) == .doubleTap
    }

    /// A card's single tap held for a late second tap. Times are seconds on one clock (CACurrentMediaTime).
    public struct LateSecondTap: Equatable {
        /// When the held action was put off.
        public private(set) var heldAt: Double?
        /// When the late second tap began.
        public private(set) var secondTapAt: Double?

        public init() {
        }

        /// A single tap's action is held: it runs after `lateSecondTapWindow` unless a second tap comes. The value to
        /// hand to `release(heldAt:)` then.
        public mutating func hold(now: Double) -> Double {
            self.heldAt = now
            self.secondTapAt = nil
            return now
        }

        /// The held action's time came: whether it runs (no second tap took it, and it is still the one held at `heldAt`).
        public mutating func release(heldAt: Double) -> Bool {
            guard let current = self.heldAt, current == heldAt else {
                return false
            }
            self.heldAt = nil
            return true
        }

        /// A touch begins on the card (or the recogniser asks again on its lift) in `area`: what it waits for. Any touch
        /// drops a held action; one that could be a double tap's, within the window after the held tap, waits only for
        /// its own lift and is then the reaction.
        public mutating func touch(area: Area, isFeed: Bool, now: Double) -> Wait {
            let wait = TelenokFeedCardTaps.wait(area: area, isFeed: isFeed)
            if let heldAt = self.heldAt {
                // Any touch on the card drops the held action: a link or a button touched next is what the reader meant.
                self.heldAt = nil
                if wait == .doubleTap && now - heldAt <= TelenokFeedCardTaps.lateSecondTapWindow {
                    self.secondTapAt = now
                    return .singleTap
                }
            }
            guard wait == .doubleTap else {
                self.secondTapAt = nil
                return wait
            }
            if let secondTapAt = self.secondTapAt {
                if now - secondTapAt <= TelenokFeedCardTaps.secondTapTouchLimit {
                    return .singleTap
                }
                self.secondTapAt = nil
            }
            return wait
        }

        /// The recogniser reports `gesture` in `area`: what the card does. A single tap that is a late second tap is
        /// the reaction.
        public mutating func action(_ gesture: Gesture, area: Area, isFeed: Bool, now: Double) -> Action {
            if let secondTapAt = self.secondTapAt {
                self.secondTapAt = nil
                if case .tap = gesture, now - secondTapAt <= TelenokFeedCardTaps.secondTapTouchLimit, TelenokFeedCardTaps.wait(area: area, isFeed: isFeed) == .doubleTap {
                    return .react
                }
            }
            if case .doubleTap = gesture {
                self.heldAt = nil
            }
            return TelenokFeedCardTaps.action(gesture, area: area, isFeed: isFeed)
        }
    }
}
