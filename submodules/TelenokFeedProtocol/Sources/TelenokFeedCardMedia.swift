import Foundation

// Owner 30.11 (hub 14830, build 100032): an animation in a feed card (@garvislab's post 219, a GIF/mp4) was drawn as
// the chat draws it — a narrow bubble at three quarters of the card, pressed to the left, «GIF» and the time over it.
// A card's media is the card's picture, as a photo is (@theaftertimes): the card's width, nothing over it; the time
// and the views are in the card's own row under it.

/// A post's media as the feed card tells them apart.
public enum TelenokFeedCardMediaType: Equatable {
    case photo
    /// A video with sound (not a round video, not a sticker).
    case video
    /// A GIF (Telegram's silent looped mp4).
    case animation
    /// Everything else: round videos, stickers, voice, files, polls… — the chat's bubble draws them.
    case other

    /// A file's type from its flags (TelegramMediaFile's `isVideo`, `isAnimated`, `isInstantVideo`, sticker flags);
    /// a GIF is a silent video marked animated.
    public static func file(isVideo: Bool, isAnimated: Bool, isRoundVideo: Bool, isSticker: Bool) -> TelenokFeedCardMediaType {
        if isRoundVideo || isSticker {
            return .other
        }
        if !isVideo {
            // Not a video the player can loop (a document marked animated).
            return .other
        }
        return isAnimated ? .animation : .video
    }
}

/// How the feed card draws a post's media.
public struct TelenokFeedCardMediaDrawing: Equatable {
    /// The card draws it as its own picture (the card's width when wide, or its thumbnail), not the chat's bubble.
    public var isCardPicture: Bool
    /// The adaptive layout reads it as a photo (`TelenokFeedPostShape.Media.photo`), not as a video.
    public var laidOutAsPhoto: Bool
    /// Always the card's width above the text (`TelenokFeedPostShape.photoLead`), never a thumbnail beside a long
    /// text: a moving picture the size of a stamp shows nothing (hub 14830).
    public var alwaysWide: Bool
    /// The chat's play button and the duration over it: a video plays when opened.
    public var showsPlayButton: Bool
    /// Plays where it stands, muted and looped, while the card is on screen.
    public var playsInline: Bool
    /// The chat's media overlays — the type badge («GIF») and the time over the media. Never in a card: the time
    /// and the views are in the card's row.
    public var showsChatOverlays: Bool

    public init(isCardPicture: Bool, laidOutAsPhoto: Bool, alwaysWide: Bool, showsPlayButton: Bool, playsInline: Bool, showsChatOverlays: Bool) {
        self.isCardPicture = isCardPicture
        self.laidOutAsPhoto = laidOutAsPhoto
        self.alwaysWide = alwaysWide
        self.showsPlayButton = showsPlayButton
        self.playsInline = playsInline
        self.showsChatOverlays = showsChatOverlays
    }

    public static func of(_ type: TelenokFeedCardMediaType) -> TelenokFeedCardMediaDrawing {
        switch type {
        case .photo:
            return TelenokFeedCardMediaDrawing(isCardPicture: true, laidOutAsPhoto: true, alwaysWide: false, showsPlayButton: false, playsInline: false, showsChatOverlays: false)
        case .video:
            return TelenokFeedCardMediaDrawing(isCardPicture: true, laidOutAsPhoto: false, alwaysWide: false, showsPlayButton: true, playsInline: false, showsChatOverlays: false)
        case .animation:
            return TelenokFeedCardMediaDrawing(isCardPicture: true, laidOutAsPhoto: true, alwaysWide: true, showsPlayButton: false, playsInline: true, showsChatOverlays: false)
        case .other:
            return TelenokFeedCardMediaDrawing(isCardPicture: false, laidOutAsPhoto: false, alwaysWide: false, showsPlayButton: false, playsInline: false, showsChatOverlays: true)
        }
    }
}
